import 'dart:convert';

/// Decodes a JSON object string and returns a typed map.
Map<String, dynamic> decodeJsonObject(String source) {
  final decoded = jsonDecode(source);
  if (decoded is! Map<String, dynamic>) {
    throw const FormatException('Expected JSON object.');
  }
  return decoded;
}

/// Decodes a JSON array string and returns a typed list.
List<dynamic> decodeJsonList(String source) {
  final decoded = jsonDecode(source);
  if (decoded is! List<dynamic>) {
    throw const FormatException('Expected JSON array.');
  }
  return decoded;
}

/// Returns a trimmed string value.
String asTrimmedString(dynamic value) {
  if (value == null) {
    return '';
  }
  return value.toString().trim();
}

/// Returns a nullable trimmed string, or `null` when empty.
String? asNullableString(dynamic value) {
  final text = asTrimmedString(value);
  return text.isEmpty ? null : text;
}

/// Returns an `int` value when possible.
int? asInt(dynamic value) {
  if (value == null) {
    return null;
  }
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return int.tryParse(value.toString().trim());
}

/// Returns a `double` value when possible.
double? asDouble(dynamic value) {
  if (value == null) {
    return null;
  }
  if (value is double) {
    return value;
  }
  if (value is num) {
    return value.toDouble();
  }
  return double.tryParse(value.toString().trim());
}
