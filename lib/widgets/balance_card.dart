// lib/widgets/balance_card.dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class BalanceCard extends StatelessWidget {
  final double balance;
  const BalanceCard({super.key, this.balance = 1245.50});

  @override
  Widget build(BuildContext context) {
    // NOTE: Hero should be added by the screen that navigates (HomeScreen).
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.gradient1,
            AppColors.gradient2,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            // replaced with withValues to avoid deprecation
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Total Balance', style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 6),
              Text(
                '₹ ${balance.toStringAsFixed(2)}',
                style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
              ),
            ]),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.visibility, color: Colors.white),
          )
        ],
      ),
    );
  }
}
