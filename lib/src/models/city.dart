import 'geo_location.dart';

/// City-level location record.
class City {
  /// Country code this city belongs to.
  final String? countryCode;

  /// Parent state or province code.
  final String? stateCode;

  /// Parent district/county code when available.
  final String? districtCode;

  /// City display name.
  final String? name;

  /// ASCII-safe variant of [name].
  final String? asciiName;

  /// GeoNames identifier when available.
  final int? geonameId;

  /// Population count.
  final int? population;

  /// City coordinates.
  final GeoLocation? location;

  /// Creates a city model.
  const City({
    this.countryCode,
    this.stateCode,
    this.districtCode,
    this.name,
    this.asciiName,
    this.geonameId,
    this.population,
    this.location,
  });

  /// Builds a [City] from a key-value map.
  factory City.fromMap(Map<String, dynamic> map) {
    return City(
      countryCode: map['countryCode'] as String?,
      stateCode: map['stateCode'] as String?,
      districtCode: map['districtCode'] as String?,
      name: map['name'] as String?,
      asciiName: map['asciiName'] as String?,
      geonameId: map['geonameId'] as int?,
      population: map['population'] as int?,
      location: map['location'] is Map<String, dynamic>
          ? GeoLocation.fromMap(map['location'] as Map<String, dynamic>)
          : null,
    );
  }

  /// Converts this model to a map.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'countryCode': countryCode,
      'stateCode': stateCode,
      'districtCode': districtCode,
      'name': name,
      'asciiName': asciiName,
      'geonameId': geonameId,
      'population': population,
      'location': location?.toMap(),
    };
  }
}
