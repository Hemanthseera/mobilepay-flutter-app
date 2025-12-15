import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../services/api_service.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  bool _loading = true;
  String? _error;
  List<dynamic> _items = [];

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final data = await ApiService.getTransactions();
      setState(() {
        _items = data;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = 'Failed to load transactions';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transactions'),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _loadTransactions,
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

    if (_items.isEmpty) {
      return const Center(
        child: Text(
          'No transactions yet.\nDo a recharge, send money or book a ticket.',
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final tx = _items[index] as Map<String, dynamic>;
        return _buildTransactionTile(tx);
      },
    );
  }

  Widget _buildTransactionTile(Map<String, dynamic> tx) {
    final String type = (tx['type'] ?? '').toString();
    final String paymentSource = (tx['payment_source'] ?? 'wallet').toString();
    final double amount = (tx['amount'] ?? 0).toDouble();
    final String meta = (tx['meta'] ?? '').toString();

    // created_at formatting
    DateTime? createdAt;
    String createdAtText = '';
    try {
      if (tx['created_at'] != null) {
        createdAt = DateTime.parse(tx['created_at'].toString());
        createdAtText = DateFormat('dd MMM yyyy, hh:mm a').format(createdAt);
      }
    } catch (_) {
      createdAtText = '';
    }

    // choose icon based on type
    IconData leadingIcon;
    if (type.contains('recharge')) {
      leadingIcon = Icons.phone_android;
    } else if (type.contains('ticket')) {
      leadingIcon = Icons.confirmation_number_outlined;
    } else if (type == 'send') {
      leadingIcon = Icons.arrow_upward;
    } else if (type == 'receive') {
      leadingIcon = Icons.arrow_downward;
    } else {
      leadingIcon = Icons.account_balance_wallet_outlined;
    }

    // decide debit / credit color (simple rule: most are debits)
    final bool isDebit = type == 'send' || type.contains('recharge') || type.contains('ticket');
    final Color amountColor = isDebit ? Colors.red : Colors.green;
    final String amountPrefix = isDebit ? '- ₹' : '+ ₹';

    // pretty payment source
    String sourceLabel;
    switch (paymentSource) {
      case 'upi':
        sourceLabel = 'UPI';
        break;
      case 'bank':
        sourceLabel = 'Bank';
        break;
      default:
        sourceLabel = 'Wallet';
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
        leading: CircleAvatar(
          child: Icon(leadingIcon),
        ),
        title: Text(
          _titleFromType(type),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (meta.isNotEmpty)
              Text(
                meta,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.blue.withAlpha(30),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    sourceLabel,
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
                const SizedBox(width: 8),
                if (createdAtText.isNotEmpty)
                  Text(
                    createdAtText,
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
              ],
            ),
          ],
        ),
        trailing: Text(
          '$amountPrefix${amount.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: amountColor,
          ),
        ),
      ),
    );
  }

  String _titleFromType(String type) {
    if (type.contains('recharge')) return 'Mobile Recharge';
    if (type.contains('ticket')) return 'Ticket Booking';
    if (type == 'send') return 'Money Sent';
    if (type == 'receive') return 'Money Received';
    return 'Transaction';
  }
}
