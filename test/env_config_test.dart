// The stage/production build switch (env/*.json + --dart-define-from-file).
// A wrong value here does not fail the build: it points a store build at the wrong
// portal, so it is guarded here.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:washup_owner/core/network/api_client.dart';

/// Empty unless this run was given --dart-define-from-file; the default-is-stage test
/// only means anything without it, which is how CI and a plain `flutter test` run.
const _definedBaseUrl = String.fromEnvironment('API_BASE_URL');

Map<String, dynamic> _env(String name) =>
    jsonDecode(File('env/$name.json').readAsStringSync()) as Map<String, dynamic>;

void main() {
  final stage = _env('stage');
  final production = _env('production');

  test('both environments define API_BASE_URL and nothing else', () {
    for (final env in {'stage': stage, 'production': production}.entries) {
      expect(env.value.keys, unorderedEquals(['API_BASE_URL']),
          reason: '${env.key}.json: the app reads only API_BASE_URL');
      expect(env.value['API_BASE_URL'] as String, startsWith('https://'));
      expect(env.value['API_BASE_URL'] as String, endsWith('/api/v1'));
    }
    expect(stage['API_BASE_URL'], isNot(production['API_BASE_URL']));
  });

  test('stage is the default: no flag builds exactly what the store has today',
      skip: _definedBaseUrl.isEmpty ? null : 'this run passed --dart-define-from-file', () {
    expect(ApiClient.baseUrl, stage['API_BASE_URL']);
  });

  test('a --dart-define-from-file build reaches the client',
      skip: _definedBaseUrl.isEmpty ? 'run with --dart-define-from-file to check this' : null, () {
    // Proves the flag is not silently ignored: run the suite with env/production.json
    // and the client must be on the partner portal, not on stage.
    expect(ApiClient.baseUrl, _definedBaseUrl);
    expect(ApiClient.baseUrl, isNot(stage['API_BASE_URL']),
        reason: 'pass env/production.json: a stage value here means the flag did nothing');
    expect(ApiClient.baseUrl, production['API_BASE_URL']);
  });
}
