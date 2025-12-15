import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class InsuranceScreen extends StatefulWidget {
  const InsuranceScreen({super.key});

  @override
  State<InsuranceScreen> createState() => _InsuranceScreenState();
}

class _InsuranceScreenState extends State<InsuranceScreen> {
  final _policyNumber = TextEditingController();
  final _provider = TextEditingController();
  final _amount = TextEditingController();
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
    _policyNumber.dispose();
    _provider.dispose();
    _amount.dispose();
    _upiHandle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Insurance Premium')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Policy Details',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _policyNumber,
              decoration: const InputDecoration(
                labelText: 'Policy Number',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _provider,
              decoration: const InputDecoration(
                labelText: 'Provider (e.g. LIC, HDFC Life)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _amount,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Premium Amount (₹)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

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
                onPressed: _loading ? null : _payPremium,
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Pay Premium'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _payPremium() async {
    final policy = _policyNumber.text.trim();
    final provider = _provider.text.trim();
    final amountText = _amount.text.trim();

    if (policy.isEmpty || provider.isEmpty || amountText.isEmpty) {
      setState(() {
        _message = 'Please fill all fields';
      });
      return;
    }

    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      setState(() {
        _message = 'Enter a valid amount';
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

    final ok = await ApiService.payInsurancePremium(
      policyNumber: policy,
      provider: provider,
      amount: amount,
      paymentSource: _paymentSource,
      bankAccountId: _paymentSource == 'bank' ? _selectedBankId : null,
      upiHandle: _paymentSource == 'upi' ? _upiHandle.text.trim() : null,
    );

    setState(() {
      _loading = false;
      _message = ok
          ? 'Success! Premium paid for policy $policy.'
          : 'Failed to pay premium. Check balance / details.';
    });
  }
}
