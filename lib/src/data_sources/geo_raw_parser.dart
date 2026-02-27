import '../models/admin_level1.dart';
import '../models/admin_level2.dart';
import '../models/city.dart';
import '../models/country.dart';
import '../models/postal_code.dart';

/// Parses raw GeoNames source files into typed models.
///
/// This is a placeholder abstraction; parsing logic is intentionally deferred.
abstract class GeoRawParser {
  /// Parses country rows from raw text.
  Future<List<Country>> parseCountries(String rawContent) =>
      throw UnimplementedError();

  /// Parses admin level-1 rows from raw text.
  Future<List<AdminLevel1>> parseStates(String rawContent) =>
      throw UnimplementedError();

  /// Parses admin level-2 rows from raw text.
  Future<List<AdminLevel2>> parseDistricts(String rawContent) =>
      throw UnimplementedError();

  /// Parses city rows from raw text.
  Future<List<City>> parseCities(String rawContent) =>
      throw UnimplementedError();

  /// Parses postal code rows from raw text.
  Future<List<PostalCode>> parsePostalCodes(String rawContent) =>
      throw UnimplementedError();
}
