import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';

const Set<String> _sampleCountries = <String>{'US', 'NG'};
const int _sampleMaxShardsPerType = 16;
const int _sampleMaxRowsPerShard = 500;

Future<void> main() async {
  final sampleMode =
      (Platform.environment['GEONAMES_SAMPLE'] ?? '').toLowerCase() == 'true';

  final rawRoot = Directory('assets/geonames/raw');
  final processedRoot = Directory('assets/geonames/processed');
  final cityShardDir = Directory('${processedRoot.path}/cities_by_admin1');
  final postalShardDir = Directory('${processedRoot.path}/postal_by_admin1');

  await _ensureRequiredRawFiles(rawRoot);
  await processedRoot.create(recursive: true);
  await cityShardDir.create(recursive: true);
  await postalShardDir.create(recursive: true);
  await _cleanShardDirectory(cityShardDir);
  await _cleanShardDirectory(postalShardDir);

  final data = _ProcessingState(sampleMode: sampleMode);

  await _parseCountries(File('${rawRoot.path}/countryInfo.txt'), state: data);
  await _parseAdmin1(File('${rawRoot.path}/admin1CodesASCII.txt'), state: data);
  await _parseAdmin2(File('${rawRoot.path}/admin2Codes.txt'), state: data);
  await _parseCities(File('${rawRoot.path}/cities1000.txt'), state: data);
  await _parsePostals(File('${rawRoot.path}/allCountries.txt'), state: data);

  _sortCollections(data);

  await _writeJsonFile(
    File('${processedRoot.path}/countries.json'),
    data.countries,
  );
  await _writeJsonFile(
    File('${processedRoot.path}/admin1_by_country.json'),
    _sortedGroupedMap(data.admin1ByCountry),
  );
  await _writeJsonFile(
    File('${processedRoot.path}/admin2_by_admin1.json'),
    _sortedGroupedMap(data.admin2ByAdmin1),
  );
  await _writeJsonFile(
    File('${processedRoot.path}/postal_regex_by_country.json'),
    SplayTreeMap<String, String>.from(data.postalRegexByCountry),
  );

  final cityShardSizes = await _writeShardFiles(
    directory: cityShardDir,
    data: data.citiesByAdmin1,
    sampleMode: sampleMode,
  );
  final postalShardSizes = await _writeShardFiles(
    directory: postalShardDir,
    data: data.postalsByAdmin1,
    sampleMode: sampleMode,
  );

  final writtenCityCount = _totalItemsFromShards(
    data.citiesByAdmin1,
    sampleMode: sampleMode,
  );
  final writtenPostalCount = _totalItemsFromShards(
    data.postalsByAdmin1,
    sampleMode: sampleMode,
  );

  stdout.writeln('GeoNames processing complete.');
  if (sampleMode) {
    stdout.writeln('Mode: SAMPLE (GEONAMES_SAMPLE=true)');
  }
  stdout.writeln('Countries: ${data.countries.length}');
  stdout.writeln('Admin1 total: ${data.admin1Total}');
  stdout.writeln('Admin2 total: ${data.admin2Total}');
  stdout.writeln(
    'City shards written: ${cityShardSizes.length} (total cities: $writtenCityCount)',
  );
  stdout.writeln(
    'Postal shards written: ${postalShardSizes.length} (total postals: $writtenPostalCount)',
  );
  _printLargestShards(
    title: 'Top 10 largest city shards',
    shardSizes: cityShardSizes,
  );
  _printLargestShards(
    title: 'Top 10 largest postal shards',
    shardSizes: postalShardSizes,
  );
}

class _ProcessingState {
  _ProcessingState({required this.sampleMode});

  final bool sampleMode;
  final Set<String> includedCountries = <String>{};
  final Set<String> admin1Codes = <String>{};

  final List<Map<String, dynamic>> countries = <Map<String, dynamic>>[];
  final Map<String, String> postalRegexByCountry = <String, String>{};
  final Map<String, List<Map<String, dynamic>>> admin1ByCountry =
      <String, List<Map<String, dynamic>>>{};
  final Map<String, List<Map<String, dynamic>>> admin2ByAdmin1 =
      <String, List<Map<String, dynamic>>>{};
  final Map<String, List<Map<String, dynamic>>> citiesByAdmin1 =
      <String, List<Map<String, dynamic>>>{};
  final Map<String, List<Map<String, dynamic>>> postalsByAdmin1 =
      <String, List<Map<String, dynamic>>>{};

  int admin1Total = 0;
  int admin2Total = 0;
}

Future<void> _ensureRequiredRawFiles(Directory rawRoot) async {
  const required = <String>[
    'countryInfo.txt',
    'admin1CodesASCII.txt',
    'admin2Codes.txt',
    'cities1000.txt',
    'allCountries.txt',
  ];

  for (final fileName in required) {
    final file = File('${rawRoot.path}/$fileName');
    if (!await file.exists()) {
      throw StateError('Missing raw input file: ${file.path}');
    }
  }
}

Future<void> _parseCountries(
  File file, {
  required _ProcessingState state,
}) async {
  await _readLines(file, (line) {
    if (line.isEmpty || line.startsWith('#')) {
      return;
    }

    final parts = line.split('\t');
    if (parts.length < 16) {
      return;
    }

    final iso2 = _valueAt(parts, 0).toUpperCase();
    if (iso2.isEmpty) {
      return;
    }

    if (state.sampleMode && !_sampleCountries.contains(iso2)) {
      return;
    }

    final regex = _valueAt(parts, 14);
    state.countries.add(<String, dynamic>{
      'iso2': iso2,
      'iso3': _valueAt(parts, 1),
      'name': _valueAt(parts, 4),
      'phone': _valueAt(parts, 12),
      'currencyCode': _valueAt(parts, 10),
      'postalCodeRegex': regex.isEmpty ? null : regex,
      'languages': _valueAt(parts, 15)
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(growable: false),
    });

    if (regex.isNotEmpty) {
      state.postalRegexByCountry[iso2] = regex;
    }
    state.includedCountries.add(iso2);
  });
}

Future<void> _parseAdmin1(File file, {required _ProcessingState state}) async {
  await _readLines(file, (line) {
    if (line.isEmpty) {
      return;
    }
    final parts = line.split('\t');
    if (parts.length < 4) {
      return;
    }

    final fullCode = _valueAt(parts, 0).toUpperCase();
    final codeParts = fullCode.split('.');
    if (codeParts.length < 2) {
      return;
    }
    final country = codeParts[0];
    final admin1 = codeParts[1];

    if (!state.includedCountries.contains(country) || admin1.isEmpty) {
      return;
    }

    final entry = <String, dynamic>{
      'code': '$country.$admin1',
      'countryIso2': country,
      'admin1': admin1,
      'name': _valueAt(parts, 1),
      'asciiName': _valueAt(parts, 2),
      'geonameId': int.tryParse(_valueAt(parts, 3)),
    };
    state.admin1ByCountry.putIfAbsent(country, () => <Map<String, dynamic>>[]);
    state.admin1ByCountry[country]!.add(entry);
    state.admin1Codes.add(entry['code'] as String);
    state.admin1Total++;
  });
}

Future<void> _parseAdmin2(File file, {required _ProcessingState state}) async {
  await _readLines(file, (line) {
    if (line.isEmpty) {
      return;
    }
    final parts = line.split('\t');
    if (parts.length < 4) {
      return;
    }

    final fullCode = _valueAt(parts, 0).toUpperCase();
    final codeParts = fullCode.split('.');
    if (codeParts.length < 3) {
      return;
    }

    final country = codeParts[0];
    final admin1 = codeParts[1];
    final admin2 = codeParts.sublist(2).join('.');
    if (!state.includedCountries.contains(country) ||
        admin1.isEmpty ||
        admin2.isEmpty) {
      return;
    }

    final admin1Code = '$country.$admin1';
    if (state.sampleMode && !state.admin1Codes.contains(admin1Code)) {
      return;
    }

    state.admin2ByAdmin1.putIfAbsent(
      admin1Code,
      () => <Map<String, dynamic>>[],
    );
    state.admin2ByAdmin1[admin1Code]!.add(<String, dynamic>{
      'code': '$country.$admin1.$admin2',
      'countryIso2': country,
      'admin1Code': admin1Code,
      'admin2': admin2,
      'name': _valueAt(parts, 1),
      'asciiName': _valueAt(parts, 2),
      'geonameId': int.tryParse(_valueAt(parts, 3)),
    });
    state.admin2Total++;
  });
}

Future<void> _parseCities(File file, {required _ProcessingState state}) async {
  await _readLines(file, (line) {
    if (line.isEmpty) {
      return;
    }
    final parts = line.split('\t');
    if (parts.length < 19) {
      return;
    }

    final id = int.tryParse(_valueAt(parts, 0));
    final lat = double.tryParse(_valueAt(parts, 4));
    final lon = double.tryParse(_valueAt(parts, 5));
    final country = _valueAt(parts, 8).toUpperCase();
    final admin1 = _valueAt(parts, 10);
    final admin2 = _valueAt(parts, 11);
    if (id == null ||
        lat == null ||
        lon == null ||
        country.isEmpty ||
        admin1.isEmpty) {
      return;
    }

    if (!state.includedCountries.contains(country)) {
      return;
    }

    final admin1Code = '$country.$admin1';
    if (state.sampleMode && !state.admin1Codes.contains(admin1Code)) {
      return;
    }

    final admin2Code = admin2.isEmpty ? null : '$country.$admin1.$admin2';
    state.citiesByAdmin1.putIfAbsent(
      admin1Code,
      () => <Map<String, dynamic>>[],
    );
    state.citiesByAdmin1[admin1Code]!.add(<String, dynamic>{
      'id': id,
      'name': _valueAt(parts, 1),
      'lat': lat,
      'lon': lon,
      'countryIso2': country,
      'admin1Code': admin1Code,
      'admin2Code': admin2Code,
      'tz': _valueAt(parts, 17).isEmpty ? null : _valueAt(parts, 17),
    });
  });
}

Future<void> _parsePostals(File file, {required _ProcessingState state}) async {
  await _readLines(file, (line) {
    if (line.isEmpty) {
      return;
    }
    final parts = line.split('\t');
    if (parts.length < 11) {
      return;
    }

    final country = _valueAt(parts, 0).toUpperCase();
    final postalCode = _valueAt(parts, 1);
    final placeName = _valueAt(parts, 2);
    final admin1 = _valueAt(parts, 4);
    final admin2 = _valueAt(parts, 6);

    if (!state.includedCountries.contains(country) ||
        postalCode.isEmpty ||
        admin1.isEmpty) {
      return;
    }

    final admin1Code = '$country.$admin1';
    if (state.sampleMode && !state.admin1Codes.contains(admin1Code)) {
      return;
    }

    final admin2Code = admin2.isEmpty ? null : '$country.$admin1.$admin2';

    state.postalsByAdmin1.putIfAbsent(
      admin1Code,
      () => <Map<String, dynamic>>[],
    );
    state.postalsByAdmin1[admin1Code]!.add(<String, dynamic>{
      'countryIso2': country,
      'postalCode': postalCode,
      'placeName': placeName,
      'admin1Code': admin1Code,
      'admin2Code': admin2Code,
      'lat': double.tryParse(_valueAt(parts, 9)),
      'lon': double.tryParse(_valueAt(parts, 10)),
    });
  });
}

void _sortCollections(_ProcessingState state) {
  state.countries.sort((a, b) {
    final byName = _normalized(a['name']).compareTo(_normalized(b['name']));
    if (byName != 0) {
      return byName;
    }
    return _stringOf(a['iso2']).compareTo(_stringOf(b['iso2']));
  });

  _sortGroupedByName(state.admin1ByCountry, codeField: 'code');
  _sortGroupedByName(state.admin2ByAdmin1, codeField: 'code');

  for (final entries in state.citiesByAdmin1.values) {
    entries.sort((a, b) {
      final byName = _normalized(a['name']).compareTo(_normalized(b['name']));
      if (byName != 0) {
        return byName;
      }
      return (_intOf(a['id'])).compareTo(_intOf(b['id']));
    });
  }

  for (final entries in state.postalsByAdmin1.values) {
    entries.sort((a, b) {
      final byPostal = _stringOf(
        a['postalCode'],
      ).compareTo(_stringOf(b['postalCode']));
      if (byPostal != 0) {
        return byPostal;
      }
      return _normalized(a['placeName']).compareTo(_normalized(b['placeName']));
    });
  }
}

void _sortGroupedByName(
  Map<String, List<Map<String, dynamic>>> source, {
  required String codeField,
}) {
  for (final entries in source.values) {
    entries.sort((a, b) {
      final byName = _normalized(a['name']).compareTo(_normalized(b['name']));
      if (byName != 0) {
        return byName;
      }
      return _stringOf(a[codeField]).compareTo(_stringOf(b[codeField]));
    });
  }
}

SplayTreeMap<String, List<Map<String, dynamic>>> _sortedGroupedMap(
  Map<String, List<Map<String, dynamic>>> source,
) {
  return SplayTreeMap<String, List<Map<String, dynamic>>>.from(source);
}

Future<Map<String, int>> _writeShardFiles({
  required Directory directory,
  required Map<String, List<Map<String, dynamic>>> data,
  required bool sampleMode,
}) async {
  final keys = data.keys.toList()..sort();
  final selectedKeys = sampleMode
      ? keys.take(_sampleMaxShardsPerType).toList(growable: false)
      : keys;
  final shardSizes = <String, int>{};

  for (final key in selectedKeys) {
    final entries = data[key] ?? const <Map<String, dynamic>>[];
    final rows = sampleMode
        ? entries.take(_sampleMaxRowsPerShard).toList(growable: false)
        : entries;
    final output = File('${directory.path}/$key.json');
    final bytes = await _writeJsonFile(output, rows);
    shardSizes[key] = bytes;
  }

  return shardSizes;
}

int _totalItemsFromShards(
  Map<String, List<Map<String, dynamic>>> data, {
  required bool sampleMode,
}) {
  final keys = data.keys.toList()..sort();
  final selectedKeys = sampleMode ? keys.take(_sampleMaxShardsPerType) : keys;
  var total = 0;
  for (final key in selectedKeys) {
    final entries = data[key] ?? const <Map<String, dynamic>>[];
    total += sampleMode
        ? entries.take(_sampleMaxRowsPerShard).length
        : entries.length;
  }
  return total;
}

Future<void> _readLines(File file, void Function(String line) onLine) async {
  final stream = file
      .openRead()
      .transform(utf8.decoder)
      .transform(const LineSplitter());
  await for (final line in stream) {
    onLine(line);
  }
}

Future<int> _writeJsonFile(File file, Object data) async {
  final encoded = jsonEncode(data);
  await file.create(recursive: true);
  await file.writeAsString(encoded);
  return utf8.encode(encoded).length;
}

Future<void> _cleanShardDirectory(Directory directory) async {
  if (!await directory.exists()) {
    return;
  }
  await for (final entity in directory.list(followLinks: false)) {
    if (entity is File && entity.path.endsWith('.json')) {
      await entity.delete();
    }
  }
}

void _printLargestShards({
  required String title,
  required Map<String, int> shardSizes,
}) {
  stdout.writeln('$title:');
  final sorted = shardSizes.entries.toList()
    ..sort((a, b) {
      final bySize = b.value.compareTo(a.value);
      if (bySize != 0) {
        return bySize;
      }
      return a.key.compareTo(b.key);
    });

  if (sorted.isEmpty) {
    stdout.writeln('  - none');
    return;
  }

  final limit = sorted.length < 10 ? sorted.length : 10;
  for (var i = 0; i < limit; i++) {
    final entry = sorted[i];
    stdout.writeln('  ${i + 1}. ${entry.key}.json (${entry.value} bytes)');
  }
}

String _valueAt(List<String> parts, int index) {
  if (index < 0 || index >= parts.length) {
    return '';
  }
  return parts[index].trim();
}

String _normalized(Object? value) => _stringOf(value).toLowerCase();

String _stringOf(Object? value) => value?.toString() ?? '';

int _intOf(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return int.tryParse(value?.toString() ?? '') ?? 0;
}
