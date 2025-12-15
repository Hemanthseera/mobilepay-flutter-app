// lib/services/local_geo_service.dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/location_models.dart';

/// parse helpers for compute()
List<StateDistrict> _parseStates(String jsonStr) {
  final List data = jsonDecode(jsonStr) as List;
  return data.map((e) => StateDistrict.fromMap(e as Map<String, dynamic>)).toList();
}

List<Airport> _parseAirports(String jsonStr) {
  final List data = jsonDecode(jsonStr) as List;
  return data.map((e) => Airport.fromMap(e as Map<String, dynamic>)).toList();
}

class LocalGeoService {
  static Future<List<StateDistrict>> loadStatesAndDistricts() async {
    final s = await rootBundle.loadString('assets/data/india_states_districts.json');
    // use compute to parse on background isolate
    return compute(_parseStates, s);
  }

  static Future<List<Airport>> loadAirports() async {
    final s = await rootBundle.loadString('assets/data/world_airports.json');
    // use compute to parse on background isolate
    return compute(_parseAirports, s);
  }
}
