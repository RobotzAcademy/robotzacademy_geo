import '../models/admin1.dart';
import '../models/admin2.dart';
import '../models/city.dart';
import '../models/country.dart';
import '../models/postal_entry.dart';

/// Public query contract for processed GeoNames datasets.
abstract class GeoRepository {
  /// Returns all countries.
  Future<List<Country>> getCountries();

  /// Returns first-level admin regions for [countryIso2].
  Future<List<Admin1>> getAdmin1OfCountry(String countryIso2);

  /// Returns second-level admin regions for [admin1Code].
  Future<List<Admin2>> getAdmin2OfAdmin1(String admin1Code);

  /// Searches cities by [query] inside a specific admin1 shard.
  Future<List<City>> searchCities({
    required String admin1Code,
    required String query,
    int limit = 30,
  });

  /// Validates [postalCode] against country-level postal regex when available.
  bool validatePostalCode({
    required String countryIso2,
    required String postalCode,
  });

  /// Searches postal entries by [query] inside a specific admin1 shard.
  Future<List<PostalEntry>> searchPostalCodes({
    required String admin1Code,
    required String query,
    int limit = 30,
  });
}
