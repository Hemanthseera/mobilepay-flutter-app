// lib/screens/tickets/tickets_screen.dart
import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class TicketsScreen extends StatefulWidget {
  const TicketsScreen({super.key});

  @override
  State<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends State<TicketsScreen> {
  final _providerController = TextEditingController();
  final _detailsController = TextEditingController();
  final _priceController = TextEditingController();

  bool _booking = false;
  bool _loading = false;
  List<dynamic> _tickets = [];

  @override
  void initState() {
    super.initState();
    _loadTickets();
  }

  @override
  void dispose() {
    _providerController.dispose();
    _detailsController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _loadTickets() async {
    setState(() => _loading = true);
    final list = await ApiService.getTickets();
    setState(() {
      _tickets = list;
      _loading = false;
    });
  }

  Future<void> _book() async {
    final provider = _providerController.text.trim();
    final details = _detailsController.text.trim();
    final priceText = _priceController.text.trim();

    if (provider.isEmpty || details.isEmpty || priceText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Fill all fields')));
      return;
    }

    final price = double.tryParse(priceText);
    if (price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter valid price')));
      return;
    }

    setState(() => _booking = true);
    final ok = await ApiService.bookTicket(provider: provider, details: details, price: price);
    setState(() => _booking = false);

    if (ok) {
      _providerController.clear();
      _detailsController.clear();
      _priceController.clear();
      await _loadTickets();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ticket booked')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to book ticket')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tickets'), centerTitle: true),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFF6A11CB), Color(0xFF2575FC)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // form card
              Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [BoxShadow(color: Color(0x26000000), blurRadius: 18, offset: Offset(0, 10))],
                  ),
                  child: Column(
                    children: [
                      TextField(
                        controller: _providerController,
                        decoration: InputDecoration(
                          labelText: 'Provider (e.g. IRCTC, TSRTC)',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _detailsController,
                        maxLines: 2,
                        decoration: InputDecoration(
                          labelText: 'Details (route, date, seat…)',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _priceController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Price (₹)',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _booking ? null : _book,
                          child: _booking
                              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : const Text('Book Ticket'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 8),

              Expanded(
                child: RefreshIndicator(
                  onRefresh: _loadTickets,
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : _tickets.isEmpty
                          ? const Center(child: Text('No tickets yet', style: TextStyle(color: Colors.white, fontSize: 16)))
                          : ListView.separated(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              itemCount: _tickets.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final t = _tickets[index] as Map<String, dynamic>;
                                final provider = (t['provider'] ?? '').toString();
                                final details = (t['details'] ?? '').toString();
                                final price = (t['price'] ?? '').toString();
                                final status = (t['status'] ?? '').toString();
                                final createdAt = (t['created_at'] ?? '').toString();

                                return Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: const [
                                    BoxShadow(color: Color(0x1F000000), blurRadius: 10, offset: Offset(0, 6))
                                  ]),
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Row(children: [
                                      const Icon(Icons.confirmation_number_outlined, color: Color(0xFF2575FC)),
                                      const SizedBox(width: 8),
                                      Expanded(child: Text(provider, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                                      Text('₹ $price', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                    ]),
                                    const SizedBox(height: 6),
                                    Text(details, style: const TextStyle(fontSize: 13, color: Colors.black87)),
                                    const SizedBox(height: 4),
                                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                      Text(createdAt, style: const TextStyle(fontSize: 11, color: Colors.black45)),
                                      Text(status, style: const TextStyle(fontSize: 12, color: Colors.green, fontWeight: FontWeight.w600)),
                                    ]),
                                  ]),
                                );
                              },
                            ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
