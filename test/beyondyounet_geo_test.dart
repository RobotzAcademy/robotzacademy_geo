import 'package:flutter_test/flutter_test.dart';

import 'package:robotzacademy_geo/robotzacademy_geo.dart';

void main() {
  test('Country serializes to and from map', () {
    const country = Country(
      code: 'US',
      name: 'United States',
      iso3Code: 'USA',
    );

    final map = country.toMap();
    final restored = Country.fromMap(map);

    expect(restored.code, 'US');
    expect(restored.name, 'United States');
    expect(restored.iso3Code, 'USA');
  });
}
