import '../models/city.dart';
import '../models/postal_code.dart';

/// Placeholder for future geo search index structures.
class GeoIndex {
  /// Builds or refreshes index data.
  Future<void> build() => throw UnimplementedError();

  /// Searches indexed cities by query.
  List<City> searchCities(String query) => throw UnimplementedError();

  /// Finds a postal record from an index.
  PostalCode? findPostalCode({
    required String countryCode,
    required String postalCode,
  }) =>
      throw UnimplementedError();
}
