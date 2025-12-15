// lib/screens/tickets/ticket_search_screen.dart
import 'package:flutter/material.dart';
import 'ticket_passenger_screen.dart';

class TicketSearchScreen extends StatefulWidget {
  final String ticketType; // 'Train' / 'Bus' / 'Flight'

  const TicketSearchScreen({super.key, required this.ticketType});

  @override
  State<TicketSearchScreen> createState() => _TicketSearchScreenState();
}

class _TicketSearchScreenState extends State<TicketSearchScreen> {
  final _formKey = GlobalKey<FormState>();

  final List<String> _cities = [
    'Hyderabad',
    'Vijayawada',
    'Bengaluru',
    'Chennai',
    'Mumbai',
    'Delhi',
  ];

  String? _source;
  String? _destination;
  DateTime? _journeyDate;
  TimeOfDay? _journeyTime;
  String _travelClass = 'Economy';

  // ---------- IMAGE PICKER BASED ON ticketType ----------
  String get _headerImagePath {
    switch (widget.ticketType) {
      case 'Train':
        return 'assets/images/train_header.png';
      case 'Bus':
        return 'assets/images/bus_header.png';
      case 'Flight':
        return 'assets/images/flight_header.png';
      default:
        return 'assets/images/travel_header.png'; // fallback
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 180)),
    );
    if (picked != null) {
      setState(() => _journeyDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null) {
      setState(() => _journeyTime = picked);
    }
  }

  void _goNext() {
    // validate form fields
    if (!_formKey.currentState!.validate()) return;

    if (_journeyDate == null || _journeyTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select journey date & time')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TicketPassengerScreen(
          ticketType: widget.ticketType,
          source: _source!,
          destination: _destination!,
          journeyDate: _journeyDate!,
          journeyTime: _journeyTime!,
          travelClass: _travelClass,
        ),
      ),
    );
  }

  // ---------- FANCY GRADIENT BUTTON (returns a Widget) ----------
  Widget _primaryButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    // simplified to an ElevatedButton for better platform consistency
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, color: Colors.white),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final type = widget.ticketType;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      appBar: AppBar(
        title: Text('$type – Search'),
        centerTitle: true,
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
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 24 + bottomInset),
            child: Column(
              children: [
                // ---------- HEADER CARD WITH DYNAMIC IMAGE ----------
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    image: DecorationImage(
                      image: AssetImage(_headerImagePath),
                      fit: BoxFit.cover,
                      colorFilter: const ColorFilter.mode(
                        Colors.black45,
                        BlendMode.darken,
                      ),
                    ),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        height: 60,
                        width: 60,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Icon(
                          type == 'Train'
                              ? Icons.train_outlined
                              : type == 'Bus'
                                  ? Icons.directions_bus_outlined
                                  : Icons.flight_takeoff_outlined,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$type Tickets',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Search routes, pick date & class,\nthen add passenger details.',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ---------- WHITE CARD WITH FORM ----------
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Route',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Source
                        DropdownButtonFormField<String>(
                          value: _source,
                          items: _cities
                              .map(
                                (c) => DropdownMenuItem(
                                  value: c,
                                  child: Text(c),
                                ),
                              )
                              .toList(),
                          decoration: const InputDecoration(
                            labelText: 'Source',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (val) => setState(() => _source = val),
                          validator: (val) => val == null ? 'Please select source city' : null,
                        ),
                        const SizedBox(height: 12),

                        // Destination
                        DropdownButtonFormField<String>(
                          value: _destination,
                          items: _cities
                              .map(
                                (c) => DropdownMenuItem(
                                  value: c,
                                  child: Text(c),
                                ),
                              )
                              .toList(),
                          decoration: const InputDecoration(
                            labelText: 'Destination',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (val) => setState(() => _destination = val),
                          validator: (val) => val == null ? 'Please select destination city' : null,
                        ),
                        const SizedBox(height: 16),

                        const Text(
                          'Journey date & time',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),

                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _pickDate,
                                icon: const Icon(Icons.calendar_today_outlined),
                                label: Text(
                                  _journeyDate == null
                                      ? 'Select Date'
                                      : '${_journeyDate!.day}/${_journeyDate!.month}/${_journeyDate!.year}',
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _pickTime,
                                icon: const Icon(Icons.access_time),
                                label: Text(
                                  _journeyTime == null ? 'Select Time' : _journeyTime!.format(context),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        const Text(
                          'Class / Coach',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),

                        DropdownButtonFormField<String>(
                          value: _travelClass,
                          items: const [
                            DropdownMenuItem(
                              value: 'Economy',
                              child: Text('Economy / Sleeper'),
                            ),
                            DropdownMenuItem(
                              value: 'Business',
                              child: Text('Business / 2AC'),
                            ),
                            DropdownMenuItem(
                              value: 'First',
                              child: Text('First Class / 1AC'),
                            ),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Class',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (val) {
                            if (val != null) setState(() => _travelClass = val);
                          },
                        ),

                        const SizedBox(height: 12),
                        // put a small hint so users know to scroll if needed
                        const Text(
                          'Tip: If you do not see the Search button, scroll down or use the device back key to hide the keyboard.',
                          style: TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      // Make the search button sticky at bottom so it is always visible
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: SizedBox(
          height: 56,
          child: _primaryButton(
            label: 'Search $type options',
            icon: Icons.search,
            onTap: _goNext,
          ),
        ),
      ),
    );
  }
}
