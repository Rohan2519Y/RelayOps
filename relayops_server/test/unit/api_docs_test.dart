import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

import '../../tool/openapi.dart';

void main() {
  final built = buildOpenApi();
  final document = jsonDecode(built) as Map<String, dynamic>;
  final paths = document['paths'] as Map<String, dynamic>;

  test('the published API description is up to date', () {
    expect(
      File(openApiFile).readAsStringSync().replaceAll('\r\n', '\n'),
      built,
      reason: 'Run: dart run tool/openapi.dart',
    );
  });

  test('every method of the server is described', () {
    final generated = File(
      'lib/src/generated/protocol.yaml',
    ).readAsLinesSync();
    final methods = <String>{};
    var endpoint = '';
    for (final line in generated) {
      if (RegExp(r'^(\w+):').firstMatch(line) case final found?) {
        endpoint = found[1]!;
      } else if (RegExp(r'^  - (\w+):').firstMatch(line) case final found?) {
        methods.add('/$endpoint/${found[1]}');
      }
    }
    final streams = [
      for (final stream in document['x-streams'] as List) stream['name'],
    ];
    expect(methods, hasLength(greaterThan(40)));
    expect({...paths.keys, ...streams}, methods);
    for (final MapEntry(:key, :value) in paths.entries) {
      expect(value['post']['summary'], isNotEmpty, reason: key);
    }
  });

  test('every type that is mentioned is described', () {
    final schemas = document['components']['schemas'] as Map<String, dynamic>;
    final mentioned = {
      for (final found in RegExp(
        r'#/components/schemas/(\w+)',
      ).allMatches(built))
        found[1],
    };
    expect(schemas.keys.toSet(), mentioned);
  });

  test('only signing in and the email check work without a token', () {
    final open = {
      for (final MapEntry(:key, :value) in paths.entries)
        if (value['post']['security'] != null) key.split('/')[1],
    };
    expect(open, {'emailIdp', 'jwtRefresh', 'authCheck'});
  });
}
