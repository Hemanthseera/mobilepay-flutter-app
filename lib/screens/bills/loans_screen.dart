import 'dart:math';
import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class LoansScreen extends StatefulWidget {
  const LoansScreen({super.key});

  @override
  State<LoansScreen> createState() => _LoansScreenState();
}

class _LoansScreenState extends State<LoansScreen> {
  // EMI calc controllers
  final _loanName = TextEditingController();
  final _principal = TextEditingController();
  final _rate = TextEditingController(); // yearly interest %
  final _tenureMonths = TextEditingController();

  // Payment controllers
  final _emiAmount = TextEditingController();
  final _upiHandle = TextEditingController();

  String _paymentSource = 'wallet'; // wallet / upi / bank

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
    final banks = await ApiService.getBankAccounts();
    setState(() {
      _bankAccounts = banks;
      if (banks.isNotEmpty) {
        _selectedBankId = banks[0]['id'] as int?;
      }
    });
  }

  @override
  void dispose() {
    _loanName.dispose();
    _principal.dispose();
    _rate.dispose();
    _tenureMonths.dispose();
    _emiAmount.dispose();
    _upiHandle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Loans & EMI')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'EMI Calculator',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _loanName,
              decoration: const InputDecoration(
                labelText: 'Loan name (e.g. Home Loan)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _principal,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Loan amount (₹)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _rate,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Interest rate (% per year)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _tenureMonths,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Tenure (months)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _calculateEmi,
                child: const Text('Calculate EMI'),
              ),
            ),

            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 16),

            const Text(
              'Pay EMI',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _emiAmount,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'EMI Amount (₹)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            const Text(
              'Pay using',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<String>(
                    value: 'wallet',
                    groupValue: _paymentSource,
                    title: const Text('Wallet'),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _paymentSource = val);
                      }
                    },
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    value: 'upi',
                    groupValue: _paymentSource,
                    title: const Text('UPI'),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _paymentSource = val);
                      }
                    },
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    value: 'bank',
                    groupValue: _paymentSource,
                    title: const Text('Bank'),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _paymentSource = val);
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Bank dropdown if bank selected
            if (_paymentSource == 'bank')
              DropdownButtonFormField<int>(
                value: _selectedBankId,
                items: _bankAccounts
                    .map<DropdownMenuItem<int>>((b) => DropdownMenuItem(
                          value: b['id'] as int,
                          child: Text(
                            '${b['bank_name']} - ${b['account_number']}',
                          ),
                        ))
                    .toList(),
                onChanged: (val) {
                  setState(() => _selectedBankId = val);
                },
                decoration: const InputDecoration(
                  labelText: 'Select bank account',
                  border: OutlineInputBorder(),
                ),
              ),

            if (_paymentSource == 'upi') ...[
              const SizedBox(height: 8),
              TextField(
                controller: _upiHandle,
                decoration: const InputDecoration(
                  labelText: 'UPI ID (e.g. name@upi)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],

            const SizedBox(height: 16),

            if (_message != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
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
                onPressed: _loading ? null : _payEmi,
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Pay EMI'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _calculateEmi() {
    final p = double.tryParse(_principal.text.trim());
    final rYear = double.tryParse(_rate.text.trim());
    final nMonths = int.tryParse(_tenureMonths.text.trim());

    if (p == null || p <= 0 || rYear == null || rYear <= 0 || nMonths == null || nMonths <= 0) {
      setState(() {
        _message = 'Please enter valid loan amount, rate and tenure';
      });
      return;
    }

    final rMonth = rYear / 12 / 100;
    final n = nMonths;

    final emi = p * rMonth * (pow(1 + rMonth, n)) / (pow(1 + rMonth, n) - 1);

    setState(() {
      _emiAmount.text = emi.toStringAsFixed(2);
      _message = 'Calculated EMI: ₹${emi.toStringAsFixed(2)} per month';
    });
  }

  Future<void> _payEmi() async {
    final loanName = _loanName.text.trim().isEmpty
        ? 'Loan'
        : _loanName.text.trim();

    final amount = double.tryParse(_emiAmount.text.trim());
    if (amount == null || amount <= 0) {
      setState(() {
        _message = 'Enter a valid EMI amount';
      });
      return;
    }

    if (_paymentSource == 'bank' && _selectedBankId == null) {
      setState(() {
        _message = 'Select a bank account';
      });
      return;
    }

    setState(() {
      _loading = true;
      _message = null;
    });

    final ok = await ApiService.payLoanEmi(
      loanName: loanName,
      amount: amount,
      paymentSource: _paymentSource,
      bankAccountId: _paymentSource == 'bank' ? _selectedBankId : null,
      upiHandle: _paymentSource == 'upi' ? _upiHandle.text.trim() : null,
    );

    setState(() {
      _loading = false;
      _message = ok
          ? 'Success! EMI paid for $loanName.'
          : 'Failed to pay EMI. Check balance / details.';
    });
  }
}
