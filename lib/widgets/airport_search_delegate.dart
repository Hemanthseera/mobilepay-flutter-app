import 'package:flutter/material.dart';
import '../services/geo_data_service.dart';

class AirportSearchDelegate extends SearchDelegate<Airport?> {
  final List<Airport> airports;
  AirportSearchDelegate(this.airports);

  @override
  String get searchFieldLabel => 'Search airport by IATA / name / city';

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [ if (query.isNotEmpty) IconButton(icon: Icon(Icons.clear), onPressed: () => query = '') ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(icon: Icon(Icons.arrow_back), onPressed: () => close(context, null));
  }

  @override
  Widget buildResults(BuildContext context) {
    final results = GeoDataService.searchAirports(airports, query, limit: 50);
    return _buildList(results);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final results = GeoDataService.searchAirports(airports, query, limit: 20);
    return _buildList(results);
  }

  Widget _buildList(List<Airport> results) {
    if (results.isEmpty) {
      return Center(child: Text('No airports found'));
    }
    return ListView.separated(
      itemBuilder: (context, index) {
        final a = results[index];
        return ListTile(
          title: Text('${a.name} (${a.iata})'),
          subtitle: Text('${a.city}, ${a.country}'),
          onTap: () => close(context, a),
        );
      },
      separatorBuilder: (_,__) => Divider(height: 1),
      itemCount: results.length,
    );
  }
}
