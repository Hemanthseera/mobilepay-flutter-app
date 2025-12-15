// lib/main.dart
import 'package:flutter/material.dart';
import 'theme/app_theme.dart';

import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/wallet_screen.dart';
import 'screens/send_money_screen.dart';
import 'screens/add_money_screen.dart';
import 'screens/transactions_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/bank_accounts_screen.dart';

// Tickets (new structure)
import 'screens/tickets/tickets_home_screen.dart';

// Bills & recharge
import 'screens/bills/bills_home_screen.dart';
import 'screens/bills/electricity_bill_screen.dart';
import 'screens/mobile_recharge_screen.dart';
import 'screens/bills/credit_card_bill_screen.dart';
import 'screens/bills/loans_screen.dart';
import 'screens/bills/insurance_screen.dart';

// Optional helper screens (if you added them)
import 'screens/route_selector_screen.dart';
import 'screens/airport_picker_screen.dart';

/// Global navigator key — useful to show dialogs or navigate from services.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // NOTE:
  // By default we *force* the Login screen to show first so the app never
  // opens Home automatically. If you later want auto-login (restore token
  // from secure storage/biometrics) you can run that async logic here and
  // decide to show Home instead. See commented example at the bottom of
  // this file for how to enable auto-restore.

  runApp(const MobilePayApp());
}

class MobilePayApp extends StatelessWidget {
  const MobilePayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MobilePay',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,

      // Theme provided by your AppTheme class
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,

      // FORCE the Login screen as the first page shown.
      // This prevents accidental auto-navigation to Home on startup.
      home: const LoginScreen(),

      // Keep the named routes for navigation inside the app.
      routes: {
        '/login': (_) => const LoginScreen(),
        '/signup': (_) => const SignupScreen(),
        '/home': (_) => const HomeScreen(),
        '/wallet': (_) => const WalletScreen(),
        '/send_money': (_) => const SendMoneyScreen(),
        '/add_money': (_) => const AddMoneyScreen(),
        '/transactions': (_) => const TransactionsScreen(),
        '/profile': (_) => const ProfileScreen(),

        // Tickets home (train/bus/flight)
        '/tickets': (_) => const TicketsHomeScreen(),

        // Bank & UPI
        '/bank_accounts': (_) => const BankAccountsScreen(),

        // Bills & Recharge
        '/bills': (_) => const BillsHomeScreen(),
        '/electricity': (_) => const ElectricityBillScreen(),
        '/mobile_recharge': (_) => const MobileRechargeScreen(),
        '/credit_card_bill': (_) => const CreditCardBillScreen(),
        '/loans': (_) => const LoansScreen(),
        '/insurance': (_) => const InsuranceScreen(),

        // Extra helper screens (route/airport pickers)
        '/route_selector': (_) => const RouteSelectorScreen(),
        '/airport_picker': (_) => const AirportPickerScreen(),
      },

      onUnknownRoute: (settings) => MaterialPageRoute(
        builder: (_) => const Scaffold(
          body: Center(child: Text('Page not found')),
        ),
      ),
    );
  }
}

/*
OPTIONAL: If you want to add "auto-login" later (restore a token from secure
storage and directly open Home), replace the call to runApp(...) in main()
with the pattern below:

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  String startupRoute = '/login';
  try {
    final token = await BiometricService.getToken(); // or another storage read
    if (token != null && token.isNotEmpty) {
      ApiService.setToken(token);
      // Optionally verify token with backend here
      startupRoute = '/home';
    }
  } catch (e) {
    // ignore / fallback to login
  }
  runApp(MobilePayApp(initialRoute: startupRoute));
}

Then adapt MobilePayApp to accept initialRoute and use initialRoute instead of home.
*/
