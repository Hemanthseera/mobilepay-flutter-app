import 'package:flutter/material.dart';

import '../services/api_service.dart';

class BankAccountsScreen extends StatefulWidget {
  const BankAccountsScreen({super.key});

  @override
  State<BankAccountsScreen> createState() => _BankAccountsScreenState();
}

class _BankAccountsScreenState extends State<BankAccountsScreen> {
  bool _loading = true;
  String? _error;
  List<dynamic> _accounts = [];

  @override
  void initState() {
    super.initState();
    _loadAccounts();
  }

  Future<void> _loadAccounts() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final data = await ApiService.getBankAccounts();
      setState(() {
        _accounts = data;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = 'Failed to load bank accounts';
      });
    }
  }

  Future<void> _showAddAccountDialog() async {
    final bankNameCtrl = TextEditingController();
    final accountCtrl = TextEditingController();
    final ifscCtrl = TextEditingController();
    final upiCtrl = TextEditingController();

    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Bank Account'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: bankNameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Bank Name',
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: accountCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Account Number',
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: ifscCtrl,
                    decoration: const InputDecoration(
                      labelText: 'IFSC Code',
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: upiCtrl,
                    decoration: const InputDecoration(
                      labelText: 'UPI ID (optional)',
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                final ok = await ApiService.addBankAccount(
                  bankName: bankNameCtrl.text.trim(),
                  accountNumber: accountCtrl.text.trim(),
                  ifsc: ifscCtrl.text.trim(),
                  upiId: upiCtrl.text.trim().isEmpty
                      ? null
                      : upiCtrl.text.trim(),
                );

                if (!context.mounted) return;

                if (ok) {
                  Navigator.pop(context, true);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Failed to add bank account'),
                    ),
                  );
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (result == true) {
      _loadAccounts();
    }
  }

  Future<void> _confirmDelete(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Bank Account'),
          content: const Text(
            'Are you sure you want to delete this bank account?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      final ok = await ApiService.deleteBankAccount(id);
      if (!mounted) return;
      if (ok) {
        _loadAccounts();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete bank account')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bank Accounts'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddAccountDialog,
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: _loadAccounts,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(child: Text(_error!));
    }

    if (_accounts.isEmpty) {
      return const Center(
        child: Text(
          'No bank accounts added yet.\nTap + to add one.',
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _accounts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final acc = _accounts[index] as Map<String, dynamic>;
        return _buildAccountTile(acc);
      },
    );
  }

  Widget _buildAccountTile(Map<String, dynamic> acc) {
    final id = acc['id'] as int?;
    final bankName = (acc['bank_name'] ?? '').toString();
    final accountNumber = (acc['account_number'] ?? '').toString();
    final ifsc = (acc['ifsc'] ?? '').toString();
    final upi = (acc['upi_id'] ?? '').toString();

    String accShort = accountNumber;
    if (accountNumber.length > 4) {
      accShort =
          'XXXX${accountNumber.substring(accountNumber.length - 4)}';
    }

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        leading: const CircleAvatar(
          child: Icon(Icons.account_balance),
        ),
        title: Text(
          bankName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('A/c: $accShort'),
            Text('IFSC: $ifsc'),
            if (upi.isNotEmpty) Text('UPI: $upi'),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: id == null ? null : () => _confirmDelete(id),
        ),
      ),
    );
  }
}
