// lib/screens/route_selector_screen.dart
import 'package:flutter/material.dart';
import '../services/local_geo_service.dart';

class RouteSelectorScreen extends StatefulWidget {
  const RouteSelectorScreen({super.key});

  @override
  State<RouteSelectorScreen> createState() => _RouteSelectorScreenState();
}

class _RouteSelectorScreenState extends State<RouteSelectorScreen> {
  List<String> _states = [];
  Map<String, List<String>> _map = {};
  String? _selectedState;
  String? _selectedDistrict;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final states = await LocalGeoService.loadStatesAndDistricts();
    setState(() {
      _map = { for (var s in states) s.state : s.districts };
      _states = _map.keys.toList()..sort();
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select route')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _loading ? const Center(child: CircularProgressIndicator()) : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('State'),
            DropdownButton<String>(
              isExpanded: true,
              value: _selectedState,
              hint: const Text('Choose state'),
              items: _states.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (v) {
                setState(() {
                  _selectedState = v;
                  _selectedDistrict = null;
                });
              },
            ),
            const SizedBox(height: 16),
            const Text('District'),
            DropdownButton<String>(
              isExpanded: true,
              value: _selectedDistrict,
              hint: const Text('Choose district'),
              items: _selectedState == null
                  ? []
                  : _map[_selectedState]!.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
              onChanged: (v) => setState(() => _selectedDistrict = v),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: (_selectedState != null && _selectedDistrict != null)
                  ? () {
                      // next step
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Selected $_selectedState / $_selectedDistrict'))
                      );
                    }
                  : null,
              child: const Text('Next'),
            ),
          ],
        ),
      ),
    );
  }
}
