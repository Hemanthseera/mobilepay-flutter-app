import 'package:flutter/material.dart';
import '../widgets/rounded_button.dart';

class SendMoneyScreen extends StatefulWidget {
  const SendMoneyScreen({super.key});

  @override
  State<SendMoneyScreen> createState() => _SendMoneyScreenState();
}

class _SendMoneyScreenState extends State<SendMoneyScreen> {
  final _to = TextEditingController();
  final _amount = TextEditingController();
  bool _sending = false;
  String? _msg;

  @override
  void dispose() {
    _to.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _send() async {
    setState(() { _sending = true; _msg = null; });
    await Future.delayed(const Duration(seconds: 1)); // simulate
    setState(() { _sending = false; _msg = 'Sent ₹${_amount.text} to ${_to.text}'; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Send Money'), backgroundColor: Colors.transparent, elevation: 0, foregroundColor: Colors.black87),
      backgroundColor: const Color(0xFFF6F9FF),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(controller: _to, decoration: const InputDecoration(labelText: 'Receiver (phone/email)')),
          const SizedBox(height: 12),
          TextField(controller: _amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount (₹)')),
          const SizedBox(height: 20),
          RoundedButton(label: 'Send', onPressed: _send, busy: _sending),
          if (_msg != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(_msg!, style: const TextStyle(color: Colors.green))),
        ]),
      ),
    );
  }
}
