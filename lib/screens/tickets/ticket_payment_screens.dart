// lib/screens/tickets/ticket_payment_screen.dart
import 'package:flutter/material.dart';

class TicketPaymentsScreen extends StatefulWidget {
  const TicketPaymentsScreen({super.key});

  @override
  State<TicketPaymentsScreen> createState() => _TicketPaymentsScreenState();
}

class _TicketPaymentsScreenState extends State<TicketPaymentsScreen> {
  String _selectedMethod = 'wallet';
  final _pinCtrl = TextEditingController();

  @override
  void dispose() {
    _pinCtrl.dispose();
    super.dispose();
  }

  void _onPay(double amount) {
    if (_selectedMethod == 'wallet') {
      // show pin dialog
      _showPinDialog(amount);
    } else if (_selectedMethod == 'bank') {
      _showPinDialog(amount);
    } else {
      // upi
      _showPinDialog(amount);
    }
  }

  void _showPinDialog(double amount) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Enter PIN'),
        content: TextField(
          controller: _pinCtrl,
          obscureText: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: '4-digit PIN'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              // simple fake verification (pin '1234' passes)
              final pin = _pinCtrl.text.trim();
              Navigator.pop(context);
              if (pin == '1234') {
                Navigator.pushReplacementNamed(context, '/tickets/success', arguments: {
                  'status': 'success',
                  'amount': amount,
                  'method': _selectedMethod,
                });
              } else {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid PIN')));
              }
            },
            child: const Text('Pay'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // arguments passed from seat screen
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>? ?? {};
    final seats = (args['seats'] as List<dynamic>?)?.cast<String>() ?? [];
    final amount = 199.0 * (seats.isEmpty ? 1 : seats.length); // sample price logic

    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ListTile(
              title: Text('Seats: ${seats.join(', ')}'),
              subtitle: Text('Amount ₹${amount.toStringAsFixed(2)}'),
            ),
            const SizedBox(height: 12),
            const Align(alignment: Alignment.centerLeft, child: Text('Choose payment method')),
            RadioListTile<String>(
              value: 'wallet',
              groupValue: _selectedMethod,
              title: const Text('Wallet (MobilePay)'),
              onChanged: (v) => setState(() => _selectedMethod = v!),
            ),
            RadioListTile<String>(
              value: 'bank',
              groupValue: _selectedMethod,
              title: const Text('Bank account'),
              onChanged: (v) => setState(() => _selectedMethod = v!),
            ),
            RadioListTile<String>(
              value: 'upi',
              groupValue: _selectedMethod,
              title: const Text('UPI (e.g. pay@upi)'),
              onChanged: (v) => setState(() => _selectedMethod = v!),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _onPay(amount),
                    child: const Text('Pay Now'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text('Tip: use PIN 1234 for demo payments', style: TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
