import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../cache/geo_cache.dart';
import '../models/admin1.dart';
import '../models/admin2.dart';
import '../models/city.dart';
import '../models/country.dart';
import '../models/postal_entry.dart';
import '../utils/geonames_parsing.dart';
import '../utils/string_normalize.dart';
import 'geo_repository.dart';

/// Default [GeoRepository] implementation backed by processed package assets.
class GeoRepositoryImpl implements GeoRepository {
  static const String _packageName = 'robotzacademy_geo';
  static const String _processedRoot = 'assets/geonames/processed';

  final AssetBundle _bundle;
  final GeoCache _cache;
  Future<Map<String, String>>? _postalRegexLoadFuture;

  /// Creates a repository instance.
  factory GeoRepositoryImpl({AssetBundle? bundle, GeoCache? cache}) {
    return GeoRepositoryImpl._(bundle ?? rootBundle, cache ?? GeoCache());
  }

  GeoRepositoryImpl._(this._bundle, this._cache) {
    _postalRegexLoadFuture = _loadPostalRegexByCountry();
    _postalRegexLoadFuture!.then(
      (value) => _cache.postalRegexByCountry = value,
      onError: (_) {},
    );
  }

  @override
  Future<List<Country>> getCountries() async {
    await _loadPostalRegexByCountry();

    if (_cache.countries != null) {
      return _cache.countries!;
    }

    final raw = await _loadRequiredAsset('$_processedRoot/countries.json');
    final list = decodeJsonList(raw)
        .whereType<Map<String, dynamic>>()
        .map(Country.fromMap)
        .toList(growable: false);
    _cache.countries = list;
    return list;
  }

  @override
  Future<List<Admin1>> getAdmin1OfCountry(String countryIso2) async {
    final map = await _loadAdmin1ByCountry();
    final key = countryIso2.trim().toUpperCase();
    return map[key] ?? const <Admin1>[];
  }

  @override
  Future<List<Admin2>> getAdmin2OfAdmin1(String admin1Code) async {
    final map = await _loadAdmin2ByAdmin1();
    final key = admin1Code.trim().toUpperCase();
    return map[key] ?? const <Admin2>[];
  }

  @override
  Future<List<City>> searchCities({
    required String admin1Code,
    required String query,
    int limit = 30,
  }) async {
    if (limit <= 0) {
      return const <City>[];
    }

    final normalizedQuery = StringNormalize.normalize(query);
    if (normalizedQuery.isEmpty) {
      return const <City>[];
    }

    final shard = await _loadCitiesShard(admin1Code.trim().toUpperCase());
    final results = shard
        .where((entry) {
          final normalizedName = StringNormalize.normalize(entry.name);
          return normalizedName.contains(normalizedQuery);
        })
        .take(limit)
        .toList(growable: false);

    return results;
  }

  @override
  bool validatePostalCode({
    required String countryIso2,
    required String postalCode,
  }) {
    final normalizedPostal = postalCode.trim();
    if (normalizedPostal.isEmpty) {
      return false;
    }

    final code = countryIso2.trim().toUpperCase();
    final regexMap = _cache.postalRegexByCountry;
    if (regexMap == null) {
      _postalRegexLoadFuture ??= _loadPostalRegexByCountry();
      return normalizedPostal.isNotEmpty;
    }

    final pattern = regexMap[code];
    if (pattern == null || pattern.trim().isEmpty) {
      return normalizedPostal.isNotEmpty;
    }

    try {
      return RegExp(pattern).hasMatch(normalizedPostal);
    } catch (_) {
      return normalizedPostal.isNotEmpty;
    }
  }

  @override
  Future<List<PostalEntry>> searchPostalCodes({
    required String admin1Code,
    required String query,
    int limit = 30,
  }) async {
    if (limit <= 0) {
      return const <PostalEntry>[];
    }

    final normalizedQuery = StringNormalize.normalize(query);
    if (normalizedQuery.isEmpty) {
      return const <PostalEntry>[];
    }

    final shard = await _loadPostalShard(admin1Code.trim().toUpperCase());
    final results = shard
        .where((entry) {
          final postal = StringNormalize.normalize(entry.postalCode);
          final place = StringNormalize.normalize(entry.placeName);
          return postal.contains(normalizedQuery) ||
              place.contains(normalizedQuery);
        })
        .take(limit)
        .toList(growable: false);

    return results;
  }

  Future<Map<String, List<Admin1>>> _loadAdmin1ByCountry() async {
    if (_cache.admin1ByCountry != null) {
      return _cache.admin1ByCountry!;
    }

    final raw = await _loadRequiredAsset(
      '$_processedRoot/admin1_by_country.json',
    );
    final decoded = decodeJsonObject(raw);
    final map = SplayTreeMap<String, List<Admin1>>();
    decoded.forEach((key, value) {
      final list = value is List
          ? value
                .whereType<Map<String, dynamic>>()
                .map(Admin1.fromMap)
                .toList(growable: false)
          : const <Admin1>[];
      map[key.toUpperCase()] = list;
    });
    _cache.admin1ByCountry = UnmodifiableMapView<String, List<Admin1>>(map);
    return _cache.admin1ByCountry!;
  }

  Future<Map<String, List<Admin2>>> _loadAdmin2ByAdmin1() async {
    if (_cache.admin2ByAdmin1 != null) {
      return _cache.admin2ByAdmin1!;
    }

    final raw = await _loadRequiredAsset(
      '$_processedRoot/admin2_by_admin1.json',
    );
    final decoded = decodeJsonObject(raw);
    final map = SplayTreeMap<String, List<Admin2>>();
    decoded.forEach((key, value) {
      final list = value is List
          ? value
                .whereType<Map<String, dynamic>>()
                .map(Admin2.fromMap)
                .toList(growable: false)
          : const <Admin2>[];
      map[key.toUpperCase()] = list;
    });
    _cache.admin2ByAdmin1 = UnmodifiableMapView<String, List<Admin2>>(map);
    return _cache.admin2ByAdmin1!;
  }

  Future<Map<String, String>> _loadPostalRegexByCountry() async {
    if (_cache.postalRegexByCountry != null) {
      return _cache.postalRegexByCountry!;
    }

    final raw = await _loadRequiredAsset(
      '$_processedRoot/postal_regex_by_country.json',
    );
    final decoded = decodeJsonObject(raw);
    final map = SplayTreeMap<String, String>();
    decoded.forEach((key, value) {
      final text = asNullableString(value);
      if (text != null) {
        map[key.toUpperCase()] = text;
      }
    });
    _cache.postalRegexByCountry = UnmodifiableMapView<String, String>(map);
    return _cache.postalRegexByCountry!;
  }

  Future<List<City>> _loadCitiesShard(String admin1Code) async {
    final existing = _cache.citiesByAdmin1[admin1Code];
    if (existing != null) {
      return existing;
    }

    final raw = await _loadOptionalAsset(
      '$_processedRoot/cities_by_admin1/$admin1Code.json',
    );
    if (raw == null) {
      _cache.citiesByAdmin1[admin1Code] = const <City>[];
      return _cache.citiesByAdmin1[admin1Code]!;
    }

    final list = decodeJsonList(raw)
        .whereType<Map<String, dynamic>>()
        .map(City.fromMap)
        .toList(growable: false);
    _cache.citiesByAdmin1[admin1Code] = list;
    return list;
  }

  Future<List<PostalEntry>> _loadPostalShard(String admin1Code) async {
    final existing = _cache.postalByAdmin1[admin1Code];
    if (existing != null) {
      return existing;
    }

    final raw = await _loadOptionalAsset(
      '$_processedRoot/postal_by_admin1/$admin1Code.json',
    );
    if (raw == null) {
      _cache.postalByAdmin1[admin1Code] = const <PostalEntry>[];
      return _cache.postalByAdmin1[admin1Code]!;
    }

    final list = decodeJsonList(raw)
        .whereType<Map<String, dynamic>>()
        .map(PostalEntry.fromMap)
        .toList(growable: false);
    _cache.postalByAdmin1[admin1Code] = list;
    return list;
  }

  Future<String> _loadRequiredAsset(String relativePath) {
    final assetPath = _assetPath(relativePath);
    return _bundle.loadString(assetPath, cache: true);
  }

  Future<String?> _loadOptionalAsset(String relativePath) async {
    final assetPath = _assetPath(relativePath);
    try {
      return await _bundle.loadString(assetPath, cache: true);
    } on FlutterError catch (error) {
      if (error.message.contains('Unable to load asset')) {
        return null;
      }
      rethrow;
    }
  }

  String _assetPath(String relativePath) {
    return 'packages/$_packageName/$relativePath';
  }
}
