import 'package:flutter/material.dart';

import '../../services/api_service.dart';

class ElectricityBillScreen extends StatefulWidget {
  const ElectricityBillScreen({super.key});

  @override
  State<ElectricityBillScreen> createState() => _ElectricityBillScreenState();
}

class _ElectricityBillScreenState extends State<ElectricityBillScreen> {
  final _consumerNumber = TextEditingController();
  final _amount = TextEditingController();
  final _upiHandle = TextEditingController();

  String _selectedProvider = 'TSSPDCL';
  String _paymentSource = 'wallet'; // 'wallet' / 'upi' / 'bank'

  bool _loading = false;
  String? _message;

  List<dynamic> _bankAccounts = [];
  int? _selectedBankId;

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
        _selectedBankId = _bankAccounts.first['id'] as int?;
      }
    });
  }

  @override
  void dispose() {
    _consumerNumber.dispose();
    _amount.dispose();
    _upiHandle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Electricity Bill')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pay your electricity bill',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _consumerNumber,
              decoration: const InputDecoration(
                labelText: 'Consumer Number',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.numbers),
              ),
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              value: _selectedProvider,
              items: const [
                DropdownMenuItem(
                  value: 'TSSPDCL',
                  child: Text('TSSPDCL'),
                ),
                DropdownMenuItem(
                  value: 'TSSPDCL',
                  child: Text('TSNPDCL'),
                ),
                DropdownMenuItem(
                  value: 'APEPDCL',
                  child: Text('APEPDCL'),
                ),
                DropdownMenuItem(
                  value: 'APCPDCL',
                  child: Text('APCPDCL'),
                ),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _selectedProvider = val);
              },
              decoration: const InputDecoration(
                labelText: 'Provider',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            const Text(
              'Pay using',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Wallet'),
                    value: 'wallet',
                    groupValue: _paymentSource,
                    onChanged: (v) {
                      if (v != null) setState(() => _paymentSource = v);
                    },
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('UPI'),
                    value: 'upi',
                    groupValue: _paymentSource,
                    onChanged: (v) {
                      if (v != null) setState(() => _paymentSource = v);
                    },
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Bank'),
                    value: 'bank',
                    groupValue: _paymentSource,
                    onChanged: (v) {
                      if (v != null) setState(() => _paymentSource = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (_paymentSource == 'upi') ...[
              TextField(
                controller: _upiHandle,
                decoration: const InputDecoration(
                  labelText: 'UPI ID (name@bank)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.account_balance_wallet),
                ),
              ),
              const SizedBox(height: 12),
            ],

            if (_paymentSource == 'bank') ...[
              DropdownButtonFormField<int>(
                value: _selectedBankId,
                items: _bankAccounts
                    .map(
                      (acc) => DropdownMenuItem<int>(
                        value: acc['id'] as int?,
                        child: Text(
                          '${acc['bank_name']} - '
                          '****${acc['account_number'].toString().substring(acc['account_number'].toString().length - 4)}',
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  setState(() => _selectedBankId = v);
                },
                decoration: const InputDecoration(
                  labelText: 'Select bank account',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              if (_bankAccounts.isEmpty)
                const Text(
                  'No bank accounts found. Add one first.',
                  style: TextStyle(color: Colors.red, fontSize: 12),
                ),
            ],

            TextField(
              controller: _amount,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Amount (₹)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.currency_rupee),
              ),
            ),
            const SizedBox(height: 20),

            if (_message != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  _message!,
                  style: TextStyle(
                    color: _message!.startsWith('Success')
                        ? Colors.green
                        : Colors.red,
                  ),
                ),
              ),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _payBill,
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Pay Bill'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _payBill() async {
    final consumer = _consumerNumber.text.trim();
    final amountText = _amount.text.trim();

    if (consumer.isEmpty || amountText.isEmpty) {
      setState(() {
        _message = 'Please enter consumer number and amount';
      });
      return;
    }

    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      setState(() {
        _message = 'Please enter valid amount';
      });
      return;
    }

    if (_paymentSource == 'bank' &&
        (_selectedBankId == null || _bankAccounts.isEmpty)) {
      setState(() {
        _message = 'Please select a bank account';
      });
      return;
    }

    if (_paymentSource == 'upi' && _upiHandle.text.trim().isEmpty) {
      setState(() {
        _message = 'Please enter UPI ID';
      });
      return;
    }

    setState(() {
      _loading = true;
      _message = null;
    });

    final ok = await ApiService.payElectricityBill(
      consumerNumber: consumer,
      provider: _selectedProvider,
      amount: amount,
      paymentSource: _paymentSource,
      bankAccountId: _paymentSource == 'bank' ? _selectedBankId : null,
      upiHandle:
          _paymentSource == 'upi' ? _upiHandle.text.trim() : null,
    );

    setState(() {
      _loading = false;
      _message = ok
          ? 'Success! Electricity bill ₹$amount paid for $consumer via $_paymentSource.'
          : 'Failed to pay bill. Please check balance and try again.';
    });
  }
}
