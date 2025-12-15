// lib/screens/login_screen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/biometric_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _identifierController = TextEditingController(); // email or phone
  final _passwordController = TextEditingController();

  bool _loading = false;
  bool _biometricAvailable = false;
  bool _biometricEnabled = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initBiometrics();
  }

  Future<void> _initBiometrics() async {
    try {
      final can = await BiometricService.canCheckBiometrics();
      final enabled = await BiometricService.isBiometricEnabled();
      if (!mounted) return;
      setState(() {
        _biometricAvailable = can;
        _biometricEnabled = enabled;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _biometricAvailable = false;
        _biometricEnabled = false;
      });
    }
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // If identifier contains '@' treat as email, otherwise phone
  Map<String, String> _buildLoginPayload(String identifier, String password) {
    if (identifier.contains('@')) {
      return {'email': identifier, 'password': password};
    } else {
      return {'phone': identifier, 'password': password};
    }
  }

  Future<void> _loginWithPassword() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final identifier = _identifierController.text.trim();
    final password = _passwordController.text;

    if (identifier.isEmpty || password.isEmpty) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Please enter email/phone and password';
      });
      return;
    }

    final payload = _buildLoginPayload(identifier, password);

    final res = await ApiService.login(payload);

    if (!mounted) return;
    setState(() {
      _loading = false;
    });

    if (res['statusCode'] == 200) {
      // parse token
      String? token;
      try {
        final body = jsonDecode(res['body']);
        if (body is Map) {
          token = body['access_token']?.toString()
              ?? body['token']?.toString()
              ?? body['accessToken']?.toString()
              ?? body['jwt']?.toString();
        }
      } catch (_) {
        // ignore
      }

      if (token == null || token.isEmpty) {
        if (mounted) setState(() => _error = 'Login succeeded but server did not return a token.');
        return;
      }

      // set token in ApiService
      ApiService.setToken(token);

      // If device supports biometrics, ask user whether to enable it (so they can later login with fingerprint)
      if (_biometricAvailable) {
        final enable = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Enable biometric login?'),
            content:
                const Text('Allow using fingerprint/face to sign in next time without password.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('No')),
              TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Yes')),
            ],
          ),
        );

        if (enable == true) {
          await BiometricService.saveToken(token);
          await BiometricService.setBiometricEnabled(true);
          if (mounted) setState(() => _biometricEnabled = true);
        } else {
          await BiometricService.setBiometricEnabled(false);
          if (mounted) setState(() => _biometricEnabled = false);
        }
      }

      if (mounted) Navigator.pushReplacementNamed(context, '/home');
    } else {
      String msg = 'Login failed';
      try {
        final body = jsonDecode(res['body']);
        if (body is Map && body['detail'] != null) {
          msg = body['detail'].toString();
        } else {
          msg = res['body'].toString();
        }
      } catch (_) {
        msg = res['body'].toString();
      }
      if (mounted) setState(() => _error = msg);
    }
  }

  Future<void> _loginWithBiometric() async {
    try {
      final enabled = await BiometricService.isBiometricEnabled();
      final can = await BiometricService.canCheckBiometrics();
      if (!enabled || !can) {
        if (mounted) setState(() => _error = 'Biometric login not available.');
        return;
      }

      final ok = await BiometricService.authenticate();
      if (!ok) {
        if (mounted) setState(() => _error = 'Biometric authentication failed or canceled.');
        return;
      }

      final token = await BiometricService.getToken();
      if (token == null || token.isEmpty) {
        if (mounted) setState(() => _error = 'No saved biometric token. Please login with password once and enable biometrics.');
        return;
      }

      ApiService.setToken(token);
      if (mounted) Navigator.pushReplacementNamed(context, '/home');
    } catch (e) {
      if (mounted) setState(() => _error = 'Biometric login failed: ${e.toString()}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Label tells user this accepts email OR phone
              TextField(
                controller: _identifierController,
                decoration: const InputDecoration(
                  labelText: 'Email or phone',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),

              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(_error!, style: const TextStyle(color: Colors.red)),
                ),

              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _loginWithPassword,
                  child: _loading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text('Login'),
                ),
              ),

              // If biometrics supported but not enabled, show helper text so user understands
              if (_biometricAvailable && !_biometricEnabled) ...[
                const SizedBox(height: 8),
                const Text(
                  'Biometric login available on this device. Sign in once and you will be asked to enable it.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],

              // Show biometric login button only if available AND enabled
              if (_biometricAvailable && _biometricEnabled) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.fingerprint),
                    label: const Text('Login with Biometrics'),
                    onPressed: _loginWithBiometric,
                  ),
                ),
              ],

              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.pushNamed(context, '/signup'),
                child: const Text('Create account'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
