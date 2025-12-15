// lib/screens/tickets/ticket_success_screen.dart
import 'package:flutter/material.dart';

class TicketSuccessScreen extends StatelessWidget {
  const TicketSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>? ?? {};
    final status = args['status'] as String? ?? 'success';
    final amount = (args['amount'] ?? 0).toString();
    final method = args['method'] ?? 'wallet';

    final success = status == 'success';

    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: Center(
        child: Card(
          margin: const EdgeInsets.all(24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(success ? Icons.check_circle_outline : Icons.error_outline,
                    size: 72, color: success ? Colors.green : Colors.red),
                const SizedBox(height: 12),
                Text(success ? 'Payment Successful' : 'Payment Failed',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Amount: ₹$amount'),
                Text('Method: $method'),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    // return to home
                    Navigator.popUntil(context, (r) => r.isFirst);
                    Navigator.pushReplacementNamed(context, '/home');
                  },
                  child: const Text('Back to Home'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
