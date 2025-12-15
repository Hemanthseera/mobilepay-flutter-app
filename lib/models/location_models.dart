// lib/models/location_models.dart
class StateDistrict {
  final String state;
  final List<String> districts;

  StateDistrict({required this.state, required this.districts});

  factory StateDistrict.fromMap(Map<String, dynamic> m) {
    return StateDistrict(
      state: m['state'] as String,
      districts: List<String>.from(m['districts'] ?? []),
    );
  }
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
    this.lat,
    this.lon,
  });

  factory Airport.fromMap(Map<String, dynamic> m) {
    return Airport(
      iata: (m['iata'] ?? '').toString(),
      icao: (m['icao'] ?? '').toString(),
      name: (m['name'] ?? '').toString(),
      city: (m['city'] ?? '').toString(),
      country: (m['country'] ?? '').toString(),
      lat: m['lat'] != null ? (m['lat'] as num).toDouble() : null,
      lon: m['lon'] != null ? (m['lon'] as num).toDouble() : null,
    );
  }

  String displayString() => '$name (${iata.isNotEmpty ? iata : icao}), $city';
}
