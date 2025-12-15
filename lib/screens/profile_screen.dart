import 'package:flutter/material.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _name = TextEditingController(text: 'Seera Hemanth');
  final _dob = TextEditingController(text: '01-01-2000');
  final _pan = TextEditingController(text: 'ABCDE1234F');
  final _aadhaar = TextEditingController(text: '1234 5678 9012');
  final _bankAccount = TextEditingController(text: '123456789012');
  final _ifsc = TextEditingController(text: 'SBIN0000001');
  final _email = TextEditingController(text: 'seerhemanth@example.com');
  final _phone = TextEditingController(text: '9876543210');

  @override
  void dispose() {
    _name.dispose();
    _dob.dispose();
    _pan.dispose();
    _aadhaar.dispose();
    _bankAccount.dispose();
    _ifsc.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.96),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 18,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      'User Details',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    _field(_name, 'Full Name'),
                    const SizedBox(height: 12),
                    _field(_dob, 'Date of Birth'),
                    const SizedBox(height: 12),
                    _field(_pan, 'PAN Number'),
                    const SizedBox(height: 12),
                    _field(_aadhaar, 'Aadhaar Number'),
                    const SizedBox(height: 12),
                    _field(_bankAccount, 'Bank Account Number'),
                    const SizedBox(height: 12),
                    _field(_ifsc, 'IFSC Code'),
                    const SizedBox(height: 12),
                    _field(_email, 'Email'),
                    const SizedBox(height: 12),
                    _field(_phone, 'Phone Number'),

                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _saveProfile,
                        child: const Text('Save Changes'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  void _saveProfile() {
    // Later: call backend API to save
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile saved (local only for now)')),
    );
  }
}
