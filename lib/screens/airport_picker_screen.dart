// lib/screens/airport_picker_screen.dart
import 'package:flutter/material.dart';
import '../models/location_models.dart';
import '../services/local_geo_service.dart';

class AirportPickerScreen extends StatefulWidget {
  const AirportPickerScreen({super.key});

  @override
  State<AirportPickerScreen> createState() => _AirportPickerScreenState();
}

class _AirportPickerScreenState extends State<AirportPickerScreen> {
  List<Airport> _airports = [];
  bool _loading = true;
  Airport? _selected;

  @override
  void initState() {
    super.initState();
    LocalGeoService.loadAirports().then((list) {
      list.sort((a,b)=> a.name.compareTo(b.name));
      setState(() { _airports = list; _loading = false; });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pick Airport')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _loading ? const Center(child: CircularProgressIndicator()) :
        Column(
          children: [
            Autocomplete<Airport>(
              optionsBuilder: (textEditingValue) {
                final q = textEditingValue.text.toLowerCase().trim();
                if (q.isEmpty) return const Iterable<Airport>.empty();
                return _airports.where((a) =>
                  a.name.toLowerCase().contains(q) ||
                  a.city.toLowerCase().contains(q) ||
                  a.iata.toLowerCase() == q ||
                  a.icao.toLowerCase() == q
                ).take(50);
              },
              displayStringForOption: (airport) => airport.displayString(),
              fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                return TextFormField(
                  controller: controller,
                  focusNode: focusNode,
                  decoration: const InputDecoration(
                    labelText: 'Search airport (name / city / IATA)',
                    border: OutlineInputBorder(),
                  ),
                );
              },
              onSelected: (airport) {
                setState(() => _selected = airport);
              },
              optionsViewBuilder: (context, onSelected, options) {
                return Material(
                  elevation: 4,
                  child: ListView(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    children: options.map((opt) {
                      return ListTile(
                        title: Text(opt.displayString()),
                        subtitle: Text('${opt.city}, ${opt.country}'),
                        onTap: () => onSelected(opt),
                      );
                    }).toList(),
                  ),
                );
              },
            ),

            const SizedBox(height: 16),
            if (_selected != null)
              Text('Chosen: ${_selected!.displayString()}'),
          ],
        ),
      ),
    );
  }
}
