import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

class IndiaState {
  final String state;
  final List<String> districts;
  IndiaState({required this.state, required this.districts});
  factory IndiaState.fromJson(Map<String,dynamic> j) => IndiaState(
    state: (j['state'] ?? '').toString(),
    districts: List<String>.from(j['districts'] ?? []),
  );
}

class Airport {
  final String iata;
  final String icao;
  final String name;
  final String city;
  final String country;
  final double? lat;
  final double? lon;

  Airport({
    required this.iata,
    required this.icao,
    required this.name,
    required this.city,
    required this.country,
    this.lat, this.lon
  });

  factory Airport.fromJson(Map<String,dynamic> j) => Airport(
    iata: (j['iata'] ?? '').toString(),
    icao: (j['icao'] ?? '').toString(),
    name: (j['name'] ?? '').toString(),
    city: (j['city'] ?? '').toString(),
    country: (j['country'] ?? '').toString(),
    lat: j['lat'] is num ? (j['lat'] as num).toDouble() : null,
    lon: j['lon'] is num ? (j['lon'] as num).toDouble() : null,
  );
}

class GeoDataService {
  static List<IndiaState>? _indiaStates;
  static List<Airport>? _airports;

  // load India states/districts (cached)
  static Future<List<IndiaState>> loadIndiaStates() async {
    if (_indiaStates != null) return _indiaStates!;
    final s = await rootBundle.loadString('assets/data/india_states_districts.json');
    final list = jsonDecode(s) as List<dynamic>;
    _indiaStates = list.map((e) => IndiaState.fromJson(e as Map<String,dynamic>)).toList();
    return _indiaStates!;
  }

  // load airports (cached)
  static Future<List<Airport>> loadAirports() async {
    if (_airports != null) return _airports!;
    final s = await rootBundle.loadString('assets/data/world_airports.json');
    final list = jsonDecode(s) as List<dynamic>;
    _airports = list.map((e) => Airport.fromJson(e as Map<String,dynamic>)).toList();
    return _airports!;
  }

  // quick airport search by prefix (IATA, name, city) - case insensitive
  static List<Airport> searchAirports(List<Airport> data, String query, {int limit = 20}) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];
    final results = <Airport>[];

    for (final a in data) {
      if (a.iata.toLowerCase().startsWith(q) ||
          a.name.toLowerCase().contains(q) ||
          a.city.toLowerCase().contains(q) ||
          a.country.toLowerCase().contains(q)) {
        results.add(a);
        if (results.length >= limit) break;
      }
    }
    return results;
  }
}
