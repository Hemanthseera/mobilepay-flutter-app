// lib/screens/mobile_recharge_screen.dart
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class MobileRechargeScreen extends StatefulWidget {
  const MobileRechargeScreen({super.key});

  @override
  State<MobileRechargeScreen> createState() => _MobileRechargeScreenState();
}

class _MobileRechargeScreenState extends State<MobileRechargeScreen> {
  final _phone = TextEditingController();
  final _amount = TextEditingController();
  final _upiHandle = TextEditingController();

  String _selectedOperator = 'Jio';
  String _selectedType = 'Prepaid';
  String _selectedPaymentSource = 'wallet'; // 'wallet' / 'upi' / 'bank'

  String? _detectedOperator;

  bool _loading = false;
  String? _message;

  // bank accounts for "bank" payment
  List<dynamic> _bankAccounts = [];
  int? _selectedBankAccountId;

  final List<String> _recentNumbers = [];

  @override
  void initState() {
    super.initState();
    _loadBankAccounts();
  }

  Future<void> _loadBankAccounts() async {
    final data = await ApiService.getBankAccounts();
    setState(() {
      _bankAccounts = data;
      if (_bankAccounts.isNotEmpty) {
        _selectedBankAccountId = _bankAccounts.first['id'] as int?;
      }
    });
  }

  @override
  void dispose() {
    _phone.dispose();
    _amount.dispose();
    _upiHandle.dispose();
    super.dispose();
  }

  void _onPhoneChanged(String value) {
    final op = _guessOperator(value);
    setState(() {
      _detectedOperator = op.isEmpty ? null : op;
      if (op.isNotEmpty) {
        _selectedOperator = op;
      }
    });
  }

  String _guessOperator(String phone) {
    if (phone.length < 2) return '';
    if (phone.startsWith('98') || phone.startsWith('99')) return 'Airtel';
    if (phone.startsWith('97') || phone.startsWith('96')) return 'Jio';
    if (phone.startsWith('95')) return 'Vi';
    if (phone.startsWith('94')) return 'BSNL';
    return '';
  }

  Future<void> _recharge() async {
    final phone = _phone.text.trim();
    final amountText = _amount.text.trim();

    if (phone.length < 10 || amountText.isEmpty) {
      setState(() {
        _message = 'Please enter valid mobile number and amount';
      });
      return;
    }

    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      setState(() {
        _message = 'Please enter a valid amount';
      });
      return;
    }

    if (_selectedPaymentSource == 'bank' && (_selectedBankAccountId == null || _bankAccounts.isEmpty)) {
      setState(() {
        _message = 'Please select a bank account or add one first';
      });
      return;
    }

    if (_selectedPaymentSource == 'upi' && _upiHandle.text.trim().isEmpty) {
      setState(() {
        _message = 'Please enter UPI ID';
      });
      return;
    }

    setState(() {
      _loading = true;
      _message = null;
    });

    final ok = await ApiService.rechargeMobile(
      phone: phone,
      operatorName: _selectedOperator,
      rechargeType: _selectedType,
      amount: amount,
      paymentSource: _selectedPaymentSource,
      bankAccountId: _selectedPaymentSource == 'bank' ? _selectedBankAccountId : null,
      upiHandle: _selectedPaymentSource == 'upi' ? _upiHandle.text.trim() : null,
    );

    setState(() {
      _loading = false;
      if (ok) {
        _message = 'Success! ₹$amount recharge done for $phone ($_selectedOperator, $_selectedType) via $_selectedPaymentSource.';
        if (!_recentNumbers.contains(phone)) {
          _recentNumbers.insert(0, phone);
          if (_recentNumbers.length > 5) _recentNumbers.removeLast();
        }
      } else {
        _message = 'Recharge failed. Check wallet / bank / UPI and try again.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mobile Recharge')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Enter recharge details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),

          TextField(controller: _phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Mobile Number', border: OutlineInputBorder(), prefixIcon: Icon(Icons.phone_android)), onChanged: _onPhoneChanged),
          const SizedBox(height: 8),

          if (_recentNumbers.isNotEmpty) ...[
            const Text('Recent numbers', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Wrap(spacing: 8, children: _recentNumbers.map((num) => ActionChip(label: Text(num), onPressed: () {
                  setState(() {
                    _phone.text = num;
                    _onPhoneChanged(num);
                  });
                })).toList()),
            const SizedBox(height: 8),
          ],

          if (_detectedOperator != null) Text('Detected operator: $_detectedOperator', style: const TextStyle(color: Colors.green, fontSize: 14, fontWeight: FontWeight.w500)),
          const SizedBox(height: 12),

          DropdownButtonFormField<String>(value: _selectedOperator, items: const [
            DropdownMenuItem(value: 'Jio', child: Text('Jio')),
            DropdownMenuItem(value: 'Airtel', child: Text('Airtel')),
            DropdownMenuItem(value: 'Vi', child: Text('Vi')),
            DropdownMenuItem(value: 'BSNL', child: Text('BSNL')),
          ], onChanged: (val) {
            if (val != null) setState(() => _selectedOperator = val);
          }, decoration: const InputDecoration(labelText: 'Operator', border: OutlineInputBorder())),
          const SizedBox(height: 16),

          Row(children: [
            Expanded(child: RadioListTile<String>(title: const Text('Prepaid'), value: 'Prepaid', groupValue: _selectedType, onChanged: (val) { if (val != null) setState(() => _selectedType = val); })),
            Expanded(child: RadioListTile<String>(title: const Text('Postpaid'), value: 'Postpaid', groupValue: _selectedType, onChanged: (val) { if (val != null) setState(() => _selectedType = val); })),
          ]),
          const SizedBox(height: 8),

          const Text('Pay using', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          Row(children: [
            Expanded(child: RadioListTile<String>(title: const Text('Wallet'), value: 'wallet', groupValue: _selectedPaymentSource, onChanged: (val) { if (val != null) setState(() => _selectedPaymentSource = val); })),
            Expanded(child: RadioListTile<String>(title: const Text('UPI'), value: 'upi', groupValue: _selectedPaymentSource, onChanged: (val) { if (val != null) setState(() => _selectedPaymentSource = val); })),
            Expanded(child: RadioListTile<String>(title: const Text('Bank'), value: 'bank', groupValue: _selectedPaymentSource, onChanged: (val) { if (val != null) setState(() => _selectedPaymentSource = val); })),
          ]),
          const SizedBox(height: 8),

          if (_selectedPaymentSource == 'upi') ...[
            TextField(controller: _upiHandle, decoration: const InputDecoration(labelText: 'UPI ID (e.g. name@bank)', border: OutlineInputBorder(), prefixIcon: Icon(Icons.account_balance_wallet_outlined))),
            const SizedBox(height: 12),
          ],

          if (_selectedPaymentSource == 'bank') ...[
            DropdownButtonFormField<int>(value: _selectedBankAccountId, items: _bankAccounts.map((acc) => DropdownMenuItem<int>(value: acc['id'] as int?, child: Text('${acc['bank_name']} - ****${acc['account_number'].toString().substring(acc['account_number'].toString().length - 4)}'))).toList(), onChanged: (val) { setState(() => _selectedBankAccountId = val); }, decoration: const InputDecoration(labelText: 'Choose Bank Account', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            if (_bankAccounts.isEmpty) const Text('No bank accounts found. Add one in "Bank Accounts" screen.', style: TextStyle(color: Colors.red, fontSize: 12)),
          ],

          TextField(controller: _amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount (₹)', border: OutlineInputBorder(), prefixIcon: Icon(Icons.currency_rupee))),
          const SizedBox(height: 24),

          if (_message != null) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(_message!, style: TextStyle(color: _message!.startsWith('Success') ? Colors.green : Colors.red))),

          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _loading ? null : _recharge, child: _loading ? const CircularProgressIndicator(color: Colors.white) : const Text('Recharge Now'))),
        ]),
      ),
    );
  }
}
