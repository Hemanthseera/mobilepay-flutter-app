// lib/screens/tickets/tickets_seat_screen.dart
import 'package:flutter/material.dart';

class TicketsSeatScreen extends StatefulWidget {
  final String ticketType;
  final String source;
  final String destination;
  final DateTime journeyDate;
  final TimeOfDay journeyTime;
  final String travelClass;
  final int passengerCount;

  const TicketsSeatScreen({
    super.key,
    required this.ticketType,
    required this.source,
    required this.destination,
    required this.journeyDate,
    required this.journeyTime,
    required this.travelClass,
    this.passengerCount = 1,
  });

  @override
  State<TicketsSeatScreen> createState() => _TicketsSeatScreenState();
}

class _TicketsSeatScreenState extends State<TicketsSeatScreen> {
  // Example layout: 5 rows x 6 columns (A-F)
  final int rows = 8;
  final int cols = 4;
  final Map<String, bool> _selected = {}; // seatId -> selected

  @override
  void initState() {
    super.initState();
    // initialize all seats as unselected
    for (int r = 1; r <= rows; r++) {
      for (int c = 0; c < cols; c++) {
        final id = '${r}${String.fromCharCode(65 + c)}';
        _selected[id] = false;
      }
    }
  }

  void _toggleSeat(String seatId) {
    setState(() {
      _selected[seatId] = !(_selected[seatId] ?? false);
    });
  }

  List<String> get selectedSeats =>
      _selected.entries.where((e) => e.value).map((e) => e.key).toList();

  @override
  Widget build(BuildContext context) {
    final header =
        '${widget.ticketType} • ${widget.source} → ${widget.destination}';
    return Scaffold(
      appBar: AppBar(title: const Text('Choose Seat(s)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(header, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
                'Date: ${widget.journeyDate.day}/${widget.journeyDate.month}/${widget.journeyDate.year}  •  ${widget.journeyTime.format(context)}'),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 1.6,
                ),
                itemCount: rows * cols,
                itemBuilder: (context, index) {
                  final row = (index ~/ cols) + 1;
                  final col = index % cols;
                  final seatId = '$row${String.fromCharCode(65 + col)}';
                  final isSelected = _selected[seatId] ?? false;

                  // simple occupied logic (for demo) - mark some seats taken
                  final isOccupied = (row == 2 && (col == 1 || col == 2)) ||
                      (row == 5 && col == 0);

                  return GestureDetector(
                    onTap: isOccupied
                        ? null
                        : () {
                            _toggleSeat(seatId);
                          },
                    child: Container(
                      decoration: BoxDecoration(
                        color: isOccupied
                            ? Colors.grey.shade400
                            : (isSelected ? Colors.blue : Colors.white),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected ? Colors.blue.shade900 : Colors.grey,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            seatId,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isOccupied
                                  ? Colors.white70
                                  : (isSelected ? Colors.white : Colors.black87),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isOccupied ? 'Taken' : (isSelected ? 'Selected' : 'Free'),
                            style: TextStyle(
                              fontSize: 12,
                              color: isOccupied
                                  ? Colors.white70
                                  : (isSelected ? Colors.white70 : Colors.black54),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Text('Selected: ${selectedSeats.join(', ')}'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: selectedSeats.isEmpty
                        ? null
                        : () {
                            // navigate to payment and pass selected seats
                            Navigator.pushNamed(
                              context,
                              '/tickets/payment',
                              arguments: {
                                'ticketType': widget.ticketType,
                                'source': widget.source,
                                'destination': widget.destination,
                                'journeyDate': widget.journeyDate,
                                'journeyTime': widget.journeyTime,
                                'travelClass': widget.travelClass,
                                'seats': selectedSeats,
                              },
                            );
                          },
                    child: const Text('Proceed to Payment'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
