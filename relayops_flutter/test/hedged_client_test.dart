import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:relayops/core/hedged_client.dart';

void main() {
  final read = Uri.parse('https://example.com/incident/getIncident');
  final write = Uri.parse('https://example.com/incident/addComment');

  test('when the first try is slow then the second answer is used', () async {
    var calls = 0;
    final client = HedgedClient(
      MockClient((request) async {
        final n = ++calls;
        await Future<void>.delayed(Duration(milliseconds: n == 1 ? 400 : 10));
        return http.Response('try $n', 200);
      }),
      after: const Duration(milliseconds: 50),
    );

    final response = await client.post(read, body: '{"a":1}');

    expect(response.body, 'try 2');
    expect(calls, 2);
    expect(client.hedges, 1);
  });

  test('when the first try is quick then no second try is made', () async {
    var calls = 0;
    final client = HedgedClient(
      MockClient((request) async {
        calls++;
        return http.Response('ok', 200);
      }),
      after: const Duration(milliseconds: 100),
    );

    await client.post(read, body: '{}');
    await Future<void>.delayed(const Duration(milliseconds: 200));

    expect(calls, 1);
  });

  test('when a call changes data then it is never repeated', () async {
    var calls = 0;
    final client = HedgedClient(
      MockClient((request) async {
        calls++;
        await Future<void>.delayed(const Duration(milliseconds: 200));
        return http.Response('done', 200);
      }),
      after: const Duration(milliseconds: 20),
    );

    await client.post(write, body: '{}');

    expect(calls, 1);
  });

  test('when the first try fails then it is tried once more', () async {
    var calls = 0;
    final client = HedgedClient(
      MockClient((request) async {
        if (++calls == 1) throw http.ClientException('offline');
        return http.Response('ok', 200);
      }),
      after: const Duration(seconds: 5),
    );

    final response = await client.post(read, body: '{}');

    expect(response.body, 'ok');
    expect(calls, 2);
  });

  test('when both tries fail then the error is thrown once', () async {
    final client = HedgedClient(
      MockClient((request) async => throw http.ClientException('offline')),
      after: const Duration(milliseconds: 20),
    );

    await expectLater(
      client.post(read, body: '{}'),
      throwsA(isA<http.ClientException>()),
    );
  });

  test(
    'when a retry is sent then it carries the same body and headers',
    () async {
      final seen = <String>[];
      final client = HedgedClient(
        MockClient((request) async {
          seen.add('${request.headers['authorization']}|${request.body}');
          await Future<void>.delayed(const Duration(milliseconds: 100));
          return http.Response('ok', 200);
        }),
        after: const Duration(milliseconds: 20),
      );

      await client.post(
        read,
        body: '{"incidentId":7}',
        headers: {'authorization': 'Bearer t'},
      );

      expect(seen, ['Bearer t|{"incidentId":7}', 'Bearer t|{"incidentId":7}']);
    },
  );
}
