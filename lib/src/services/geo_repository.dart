import '../models/admin_level1.dart';
import '../models/admin_level2.dart';
import '../models/city.dart';
import '../models/country.dart';

/// Public package facade for geo dataset access operations.
class GeoRepository {
  /// Creates a repository instance.
  const GeoRepository();

  /// Returns all supported countries.
  Future<List<Country>> getCountries() => throw UnimplementedError();

  /// Returns states for a country code.
  Future<List<AdminLevel1>> getStates(String countryCode) =>
      throw UnimplementedError();

  /// Returns districts for a state.
  Future<List<AdminLevel2>> getDistricts(
    String countryCode,
    String stateCode,
  ) =>
      throw UnimplementedError();

  /// Searches cities within a state by query text.
  Future<List<City>> searchCities({
    required String countryCode,
    required String stateCode,
    required String query,
  }) =>
      throw UnimplementedError();

  /// Validates whether a postal code exists within a country.
  Future<bool> validatePostalCode({
    required String countryCode,
    required String postalCode,
  }) =>
      throw UnimplementedError();
}
