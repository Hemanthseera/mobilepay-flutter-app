// lib/widgets/transaction_tile.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TransactionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final double amount;
  final bool incoming;
  final DateTime time;

  TransactionTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.amount,
    this.incoming = true,
    DateTime? time,
  }) : time = time ?? DateTime.now();

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat.yMMMd().add_jm();
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 6))],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: incoming ? Colors.green.shade50 : Colors.red.shade50,
            child: Icon(incoming ? Icons.call_received : Icons.call_made, color: incoming ? Colors.green : Colors.red),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(subtitle, style: const TextStyle(color: Colors.black54, fontSize: 12)),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('${incoming ? '+' : '-'}₹${amount.toStringAsFixed(2)}', style: TextStyle(fontWeight: FontWeight.w700, color: incoming ? Colors.green : Colors.red)),
            const SizedBox(height: 6),
            Text(fmt.format(time), style: const TextStyle(fontSize: 11, color: Colors.black45)),
          ]),
        ],
      ),
    );
  }
}
