import '../models/admin1.dart';
import '../models/admin2.dart';
import '../models/city.dart';
import '../models/country.dart';
import '../models/postal_entry.dart';

/// In-memory cache for processed GeoNames assets.
class GeoCache {
  /// Countries loaded from `countries.json`.
  List<Country>? countries;

  /// Admin1 map loaded from `admin1_by_country.json`.
  Map<String, List<Admin1>>? admin1ByCountry;

  /// Admin2 map loaded from `admin2_by_admin1.json`.
  Map<String, List<Admin2>>? admin2ByAdmin1;

  /// Postal regex map loaded from `postal_regex_by_country.json`.
  Map<String, String>? postalRegexByCountry;

  /// Lazy-loaded city shards keyed by full admin1 code.
  final Map<String, List<City>> citiesByAdmin1 = <String, List<City>>{};

  /// Lazy-loaded postal shards keyed by full admin1 code.
  final Map<String, List<PostalEntry>> postalByAdmin1 =
      <String, List<PostalEntry>>{};
}
