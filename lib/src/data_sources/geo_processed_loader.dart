import '../models/admin_level1.dart';
import '../models/admin_level2.dart';
import '../models/city.dart';
import '../models/country.dart';
import '../models/postal_code.dart';

/// Loads processed geo datasets (JSON/NDJSON/chunked files).
///
/// This file only defines contracts; loading strategy is deferred.
abstract class GeoProcessedLoader {
  /// Loads all countries from processed assets.
  Future<List<Country>> loadCountries() => throw UnimplementedError();

  /// Loads states for a country.
  Future<List<AdminLevel1>> loadStates(String countryCode) =>
      throw UnimplementedError();

  /// Loads districts for a state.
  Future<List<AdminLevel2>> loadDistricts(
    String countryCode,
    String stateCode,
  ) =>
      throw UnimplementedError();

  /// Loads cities for a state.
  Future<List<City>> loadCities(
    String countryCode,
    String stateCode,
  ) =>
      throw UnimplementedError();

  /// Loads postal codes for a country.
  Future<List<PostalCode>> loadPostalCodes(String countryCode) =>
      throw UnimplementedError();
}
