// lib/screens/bills/bills_home_screen.dart
import 'package:flutter/material.dart';

class BillsHomeScreen extends StatelessWidget {
  const BillsHomeScreen({super.key});

  // Map tiles to routes that exist in your app. Use sensible fallbacks
  // for sections you haven't implemented yet.
  static const Map<String, String> _defaultRoutes = {
    'Electricity': '/electricity',
    'Mobile Recharge': '/mobile_recharge',
    'DTH': '/electricity', // placeholder - replace with real route when ready
    'Gas Bill': '/electricity', // placeholder
    'Broadband': '/electricity', // placeholder
    'Credit Card': '/credit_card_bill',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = [
      {"label": "Electricity", "icon": Icons.flash_on},
      {"label": "Mobile Recharge", "icon": Icons.phone_android},
      {"label": "DTH", "icon": Icons.tv},
      {"label": "Gas Bill", "icon": Icons.local_fire_department},
      {"label": "Broadband", "icon": Icons.wifi},
      {"label": "Credit Card", "icon": Icons.credit_card},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Bills & Recharges"),
        centerTitle: true,
        elevation: 0,
      ),
      body: LayoutBuilder(builder: (context, constraints) {
        // responsive columns
        final crossAxisCount = constraints.maxWidth > 800
            ? 4
            : constraints.maxWidth > 600
                ? 3
                : 2;

        return Container(
          color: theme.scaffoldBackgroundColor,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: GridView.builder(
            itemCount: items.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.05,
            ),
            itemBuilder: (context, i) {
              final item = items[i];
              final label = item['label'] as String;
              final icon = item['icon'] as IconData;
              final route = _defaultRoutes[label] ?? '/electricity';

              return Semantics(
                button: true,
                label: '$label button',
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    // If route exists in app routes, navigate. If not, show a helpful message.
                    final canNavigate =
                        ModalRoute.of(context)?.settings.name != route;
                    try {
                      Navigator.of(context).pushNamed(route);
                    } catch (e) {
                      // route not found - notify user and open a placeholder route if possible
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '$label screen is not implemented yet. Opening Electricity as a placeholder.',
                          ),
                        ),
                      );
                      // fallback navigation (safe)
                      if (route != '/electricity') {
                        Navigator.of(context).pushNamed('/electricity');
                      } else {
                        // final fallback — try push a simple page
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => Scaffold(
                              appBar: AppBar(title: Text(label)),
                              body: Center(child: Text('$label - Coming soon')),
                            ),
                          ),
                        );
                      }
                    }
                  },
                  child: Ink(
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(icon, size: 44, color: theme.colorScheme.primary),
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            label,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }
}
