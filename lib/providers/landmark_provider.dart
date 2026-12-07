import 'package:flutter/foundation.dart';
import 'package:viet_du_ky/models/landmark.dart';
import 'package:viet_du_ky/services/api_service.dart';
import 'package:viet_du_ky/utils/constants.dart';

class LandmarkProvider extends ChangeNotifier {
  final ApiService _apiService;
  final String _endpoint;

  LandmarkProvider(
    this._apiService, {
    String endpoint = AppEndpoints.landmarks,
  }) : _endpoint = endpoint;

  List<Landmark> _landmarks = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Landmark> get landmarks => List.unmodifiable(_landmarks);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadLandmarks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final payload = await _apiService.getJson(_endpoint);
      final items = payload is List
          ? payload
          : payload is Map<String, dynamic> &&
                  (payload['data'] ?? payload['items']) is List
              ? (payload['data'] ?? payload['items']) as List
              : null;
      if (items == null) {
        throw const FormatException(
          'Landmark API response must be a JSON array or contain a data/items array.',
        );
      }

      _landmarks = items
          .map((item) {
            if (item is! Map<String, dynamic>) {
              throw const FormatException('Landmark item must be a JSON object.');
            }
            return Landmark.fromJson(item);
          })
          .toList(growable: false);
    } catch (error) {
      _errorMessage = error.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Landmark> addLandmark(Landmark landmark) async {
    return _performMutation(() async {
      final payload = await _apiService.postJson(
        _endpoint,
        body: landmark.toJson(),
      );
      final created = _parseLandmark(payload);
      _landmarks = [..._landmarks, created];
      return created;
    });
  }

  Future<void> updateLandmark(Landmark landmark) async {
    final id = landmark.id;
    if (id == null) {
      throw ArgumentError.value(id, 'landmark.id', 'An ID is required.');
    }

    await _performMutation(() async {
      await _apiService.putJson('$_endpoint/$id', body: landmark.toJson());
      _landmarks = _landmarks
          .map((item) => item.id == id ? landmark : item)
          .toList(growable: false);
    });
  }

  Future<void> deleteLandmark(int id) async {
    await _performMutation(() async {
      await _apiService.deleteJson('$_endpoint/$id');
      _landmarks = _landmarks
          .where((landmark) => landmark.id != id)
          .toList(growable: false);
    });
  }

  Future<T> _performMutation<T>(Future<T> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      return await action();
    } catch (error) {
      _errorMessage = error.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Landmark _parseLandmark(Object? payload) {
    if (payload is! Map<String, dynamic>) {
      throw const FormatException(
        'Landmark API response must contain a JSON object.',
      );
    }
    return Landmark.fromJson(payload);
  }
}
