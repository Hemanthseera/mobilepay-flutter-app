// lib/screens/tickets/ticket_passenger_screen.dart
import 'package:flutter/material.dart';

class TicketPassengerScreen extends StatefulWidget {
  final String ticketType;
  final String source;
  final String destination;
  final DateTime journeyDate;
  final TimeOfDay journeyTime;
  final String travelClass;

  const TicketPassengerScreen({
    super.key,
    required this.ticketType,
    required this.source,
    required this.destination,
    required this.journeyDate,
    required this.journeyTime,
    required this.travelClass,
  });

  @override
  State<TicketPassengerScreen> createState() => _TicketPassengerScreenState();
}

class _TicketPassengerScreenState extends State<TicketPassengerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _dobCtrl.dispose();
    _ageCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  void _onProceedToPayment() {
    if (!_formKey.currentState!.validate()) return;

    // collect passenger details and push to payment screen (not implemented here).
    // For now show a simple dialog:
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Passenger saved'),
        content: Text(
            'Passenger: ${_nameCtrl.text}\nJourney: ${widget.source} → ${widget.destination}\nDate: ${widget.journeyDate.day}/${widget.journeyDate.month}/${widget.journeyDate.year} ${widget.journeyTime.format(context)}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final header = '${widget.ticketType} • ${widget.source} → ${widget.destination}';
    return Scaffold(
      appBar: AppBar(title: Text('Passenger details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(header, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Date: ${widget.journeyDate.day}/${widget.journeyDate.month}/${widget.journeyDate.year}'),
            const SizedBox(height: 12),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(labelText: 'Full name'),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  TextFormField(
                    controller: _dobCtrl,
                    decoration: const InputDecoration(labelText: 'Date of birth (dd/mm/yyyy)'),
                  ),
                  TextFormField(
                    controller: _ageCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Age'),
                  ),
                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _onProceedToPayment,
                      child: const Text('Proceed to payment'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
