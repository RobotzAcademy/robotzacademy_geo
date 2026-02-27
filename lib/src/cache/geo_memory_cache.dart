import '../models/admin_level1.dart';
import '../models/admin_level2.dart';
import '../models/city.dart';
import '../models/country.dart';
import '../models/postal_code.dart';

/// In-memory cache container for frequently used geo records.
class GeoMemoryCache {
  /// Country records keyed by country code.
  final Map<String, Country> _countriesByCode = <String, Country>{};

  /// States grouped by country code.
  final Map<String, List<AdminLevel1>> _statesByCountry =
      <String, List<AdminLevel1>>{};

  /// Districts grouped by a state key.
  final Map<String, List<AdminLevel2>> _districtsByState =
      <String, List<AdminLevel2>>{};

  /// Cities grouped by a state key.
  final Map<String, List<City>> _citiesByState = <String, List<City>>{};

  /// Postal codes grouped by country code.
  final Map<String, List<PostalCode>> _postalCodesByCountry =
      <String, List<PostalCode>>{};

  /// Read access for cached countries.
  Map<String, Country> get countriesByCode => _countriesByCode;

  /// Read access for cached states.
  Map<String, List<AdminLevel1>> get statesByCountry => _statesByCountry;

  /// Read access for cached districts.
  Map<String, List<AdminLevel2>> get districtsByState => _districtsByState;

  /// Read access for cached cities.
  Map<String, List<City>> get citiesByState => _citiesByState;

  /// Read access for cached postal codes.
  Map<String, List<PostalCode>> get postalCodesByCountry =>
      _postalCodesByCountry;
}
