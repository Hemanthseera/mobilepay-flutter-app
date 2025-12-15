// lib/screens/home_screen.dart
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MobilePay'),
        centerTitle: true,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF7F00FF), Color(0xFFE100FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  'Welcome!',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Choose an action below',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Balance card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Total Balance',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '₹ 0.00',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'This can be updated from wallet API later',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.black45,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Grid buttons
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.0,
                    children: [
                      _HomeTile(
                        icon: Icons.account_balance_wallet_outlined,
                        label: 'Wallet',
                        onTap: () =>
                            Navigator.pushNamed(context, '/wallet'),
                      ),
                      _HomeTile(
                        icon: Icons.send_outlined,
                        label: 'Send Money',
                        onTap: () =>
                            Navigator.pushNamed(context, '/send_money'),
                      ),
                      _HomeTile(
                        icon: Icons.add_box_outlined,
                        label: 'Add Money',
                        onTap: () =>
                            Navigator.pushNamed(context, '/add_money'),
                      ),
                      _HomeTile(
                        icon: Icons.list_alt_outlined,
                        label: 'Transactions',
                        onTap: () =>
                            Navigator.pushNamed(context, '/transactions'),
                      ),
                      _HomeTile(
                        icon: Icons.receipt_long_outlined,
                        label: 'Bills',
                        onTap: () => Navigator.pushNamed(context, '/bills'),
                      ),
                      _HomeTile(
                        icon: Icons.phone_android_outlined,
                        label: 'Mobile Recharge',
                        onTap: () =>
                            Navigator.pushNamed(context, '/mobile_recharge'),
                      ),
                      _HomeTile(
                        icon: Icons.account_balance_outlined,
                        label: 'Bank Accounts',            // 👈 NEW
                        onTap: () =>
                            Navigator.pushNamed(context, '/bank_accounts'),
                      ),
                      _HomeTile(
                        icon: Icons.account_balance_rounded,
                        label: 'Loans',
                        onTap: () => Navigator.pushNamed(context, '/loans'),
                      ),
                      _HomeTile(
                        icon: Icons.shield_outlined,
                        label: 'Insurance',
                        onTap: () =>
                            Navigator.pushNamed(context, '/insurance'),
                      ),
                      _HomeTile(
                        icon: Icons.confirmation_number_outlined,
                        label: 'Tickets',
                        onTap: () => Navigator.pushNamed(context, '/tickets'),
                      ),
                      _HomeTile(
                        icon: Icons.person_outline,
                        label: 'Profile',
                        onTap: () => Navigator.pushNamed(context, '/profile'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _HomeTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 36, color: Colors.blue),
              const SizedBox(height: 12),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
