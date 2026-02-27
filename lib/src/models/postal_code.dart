import 'geo_location.dart';

/// Postal code record scoped to a country.
class PostalCode {
  /// Country code this postal code belongs to.
  final String? countryCode;

  /// Postal code value.
  final String? code;

  /// Place or locality name for this postal code.
  final String? placeName;

  /// Parent state or province code.
  final String? stateCode;

  /// Parent district/county code.
  final String? districtCode;

  /// Optional representative location.
  final GeoLocation? location;

  /// Creates a postal code model.
  const PostalCode({
    this.countryCode,
    this.code,
    this.placeName,
    this.stateCode,
    this.districtCode,
    this.location,
  });

  /// Builds a [PostalCode] from a key-value map.
  factory PostalCode.fromMap(Map<String, dynamic> map) {
    return PostalCode(
      countryCode: map['countryCode'] as String?,
      code: map['code'] as String?,
      placeName: map['placeName'] as String?,
      stateCode: map['stateCode'] as String?,
      districtCode: map['districtCode'] as String?,
      location: map['location'] is Map<String, dynamic>
          ? GeoLocation.fromMap(map['location'] as Map<String, dynamic>)
          : null,
    );
  }

  /// Converts this model into a serializable map.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'countryCode': countryCode,
      'code': code,
      'placeName': placeName,
      'stateCode': stateCode,
      'districtCode': districtCode,
      'location': location?.toMap(),
    };
  }
}
