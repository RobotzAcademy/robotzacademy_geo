import 'geo_location.dart';

/// Second-level administrative division (district/county).
class AdminLevel2 {
  /// Country code this district belongs to.
  final String? countryCode;

  /// Parent state or province code.
  final String? stateCode;

  /// Administrative level-2 code.
  final String? districtCode;

  /// Display name.
  final String? name;

  /// ASCII-safe variant of [name].
  final String? asciiName;

  /// GeoNames identifier when available.
  final int? geonameId;

  /// Optional representative location.
  final GeoLocation? location;

  /// Creates an admin level-2 model.
  const AdminLevel2({
    this.countryCode,
    this.stateCode,
    this.districtCode,
    this.name,
    this.asciiName,
    this.geonameId,
    this.location,
  });

  /// Builds an [AdminLevel2] from a key-value map.
  factory AdminLevel2.fromMap(Map<String, dynamic> map) {
    return AdminLevel2(
      countryCode: map['countryCode'] as String?,
      stateCode: map['stateCode'] as String?,
      districtCode: map['districtCode'] as String?,
      name: map['name'] as String?,
      asciiName: map['asciiName'] as String?,
      geonameId: map['geonameId'] as int?,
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
      'location': location?.toMap(),
    };
  }
}
