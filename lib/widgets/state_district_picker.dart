import 'package:flutter/material.dart';
import '../services/geo_data_service.dart';

class StateDistrictPicker extends StatefulWidget {
  final String? initialState;
  final String? initialDistrict;
  final void Function(String state, String district)? onChanged;

  const StateDistrictPicker({super.key, this.initialState, this.initialDistrict, this.onChanged});

  @override
  State<StateDistrictPicker> createState() => _StateDistrictPickerState();
}

class _StateDistrictPickerState extends State<StateDistrictPicker> {
  List<IndiaState> _states = [];
  String? _selectedState;
  String? _selectedDistrict;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _states = await GeoDataService.loadIndiaStates();
    setState(() {
      _selectedState = widget.initialState ?? (_states.isNotEmpty ? _states.first.state : null);
      final stateObj = _states.firstWhere((s) => s.state == _selectedState, orElse: () => _states.isNotEmpty ? _states.first : IndiaState(state: '', districts: []));
      _selectedDistrict = widget.initialDistrict ?? (stateObj.districts.isNotEmpty ? stateObj.districts.first : null);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          value: _selectedState,
          items: _states.map((s) => DropdownMenuItem(value: s.state, child: Text(s.state))).toList(),
          onChanged: (v) {
            setState(() {
              _selectedState = v;
              final stateObj = _states.firstWhere((s) => s.state == v, orElse: () => IndiaState(state: '', districts: []));
              _selectedDistrict = stateObj.districts.isNotEmpty ? stateObj.districts.first : null;
            });
            _notify();
          },
          decoration: const InputDecoration(labelText: 'State', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _selectedDistrict,
          items: (_states.firstWhere((s) => s.state == _selectedState, orElse: () => IndiaState(state: '', districts: [])).districts)
              .map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
          onChanged: (v) {
            setState(() => _selectedDistrict = v);
            _notify();
          },
          decoration: const InputDecoration(labelText: 'District', border: OutlineInputBorder()),
        ),
      ],
    );
  }

  void _notify() {
    if (widget.onChanged != null && _selectedState != null && _selectedDistrict != null) {
      widget.onChanged!(_selectedState!, _selectedDistrict!);
    }
  }
}
