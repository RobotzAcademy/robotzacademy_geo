import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';

import 'package:robotzacademy_geo/robotzacademy_geo.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('countries.json contains expected volume', () async {
    final raw = await rootBundle.loadString(
      'packages/robotzacademy_geo/assets/geonames/processed/countries.json',
    );
    final decoded = jsonDecode(raw) as List<dynamic>;
    final sampleMode =
        (Platform.environment['GEONAMES_SAMPLE'] ?? '').toLowerCase() == 'true';
    if (sampleMode) {
      expect(decoded.length, greaterThanOrEqualTo(2));
    } else {
      expect(decoded.length, greaterThan(200));
    }
  });

  test('postal regex validation works for known countries', () async {
    final repo = GeoRepositoryImpl();
    final countries = await repo.getCountries();

    if (countries.any((country) => country.iso2 == 'US')) {
      expect(
        repo.validatePostalCode(countryIso2: 'US', postalCode: '90210'),
        isTrue,
      );
      expect(
        repo.validatePostalCode(countryIso2: 'US', postalCode: 'ABCDE'),
        isFalse,
      );
      return;
    }

    if (countries.any((country) => country.iso2 == 'AD')) {
      expect(
        repo.validatePostalCode(countryIso2: 'AD', postalCode: 'AD500'),
        isTrue,
      );
      expect(
        repo.validatePostalCode(countryIso2: 'AD', postalCode: '500'),
        isFalse,
      );
    }
  });
}
