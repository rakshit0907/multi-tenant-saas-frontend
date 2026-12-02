import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:saas_app/services/timeout_client.dart';

void main() {
  test('a slow request fails with a TimeoutException', () async {
    final slow = MockClient((request) async {
      await Future.delayed(const Duration(milliseconds: 300));
      return http.Response('ok', 200);
    });
    final client = TimeoutClient(
      slow,
      timeout: const Duration(milliseconds: 50),
    );

    expect(
      client.get(Uri.parse('http://example.test/slow')),
      throwsA(isA<TimeoutException>()),
    );
  });

  test('a fast request passes through unchanged', () async {
    final fast = MockClient((request) async => http.Response('ok', 200));
    final client = TimeoutClient(fast);

    final response = await client.get(Uri.parse('http://example.test/fast'));

    expect(response.statusCode, 200);
    expect(response.body, 'ok');
  });
}
