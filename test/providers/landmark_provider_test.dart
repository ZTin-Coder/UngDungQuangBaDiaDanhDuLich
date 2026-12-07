import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:viet_du_ky/models/landmark.dart';
import 'package:viet_du_ky/providers/landmark_provider.dart';
import 'package:viet_du_ky/services/api_service.dart';

void main() {
  test('adds and deletes landmarks through the API', () async {
    final client = MockClient((request) async {
      if (request.method == 'POST') {
        expect(request.url.path, '/api/landmarks');
        return http.Response(
          jsonEncode({
            'id': 5,
            'name': 'Vịnh Hạ Long',
            'description': 'Di sản',
            'address': 'Quảng Ninh',
          }),
          201,
        );
      }
      if (request.method == 'DELETE') {
        expect(request.url.path, '/api/landmarks/5');
        return http.Response('', 204);
      }
      throw StateError('Unexpected ${request.method} ${request.url}');
    });
    final provider = LandmarkProvider(
      ApiService(client: client, baseUrl: 'https://api.example.test'),
    );
    addTearDown(client.close);

    final created = await provider.addLandmark(
      const Landmark(
        name: 'Vịnh Hạ Long',
        description: 'Di sản',
        address: 'Quảng Ninh',
      ),
    );
    expect(created.id, 5);
    expect(provider.landmarks, hasLength(1));

    await provider.deleteLandmark(5);
    expect(provider.landmarks, isEmpty);
  });

  test('keeps the item when the delete request fails', () async {
    final client = MockClient((request) async {
      if (request.method == 'GET') {
        return http.Response(
          jsonEncode([
            {
              'id': 5,
              'name': 'Vịnh Hạ Long',
              'description': '',
              'address': 'Quảng Ninh',
            },
          ]),
          200,
        );
      }
      return http.Response('{"title":"Not found"}', 404);
    });
    final provider = LandmarkProvider(
      ApiService(client: client, baseUrl: 'https://api.example.test'),
    );
    addTearDown(client.close);

    await provider.loadLandmarks();
    await expectLater(
      provider.deleteLandmark(5),
      throwsA(isA<ApiException>()),
    );

    expect(provider.landmarks, hasLength(1));
    expect(provider.errorMessage, contains('404'));
  });
}
