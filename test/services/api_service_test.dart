import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:viet_du_ky/services/api_service.dart';

void main() {
  test('sends JSON requests to the configured API base URL', () async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.toString(), 'https://api.example.test/api/landmarks');
      return http.Response(
        jsonEncode([
          {'id': 1, 'name': 'Vịnh Hạ Long'},
        ]),
        200,
      );
    });
    final api = ApiService(
      client: client,
      baseUrl: 'https://api.example.test',
    );

    final result = await api.getJson('/api/landmarks');

    expect(result, isA<List<dynamic>>());
    api.close();
  });

  test('reports an unconfigured API instead of returning mock success',
      () async {
    final api = ApiService(
      client: MockClient((_) async => http.Response('{}', 200)),
      baseUrl: '',
    );

    await expectLater(
      api.getJson('/api/landmarks'),
      throwsA(isA<ApiException>()),
    );
    api.close();
  });
}
