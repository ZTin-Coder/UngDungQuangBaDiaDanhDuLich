import 'package:flutter/foundation.dart';
import 'package:viet_du_ky/database/database_helper.dart';
import 'package:viet_du_ky/providers/auth_controller.dart';

class ProfileController extends ChangeNotifier {
  static final ProfileController instance = ProfileController._internal();
  ProfileController._internal();

  int _provincesCount = 18;
  int _tripsCount = 32;
  int _reviewsCount = 48;
  int _activeOrdersCount = 16;
  bool _isLoading = false;

  int get provincesCount => _provincesCount;
  int get tripsCount => _tripsCount;
  int get reviewsCount => _reviewsCount;
  int get activeOrdersCount => _activeOrdersCount;
  bool get isLoading => _isLoading;

  Future<void> loadProfileStats() async {
    final user = AuthController.instance.currentUser;
    if (user?.userId == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      await AuthController.instance.refreshCurrentUser();
      final stats =
          await DatabaseHelper.instance.getUserProfileStatistics(user!.userId!);
      _provincesCount = stats['provincesVisited'] ?? 18;
      _tripsCount = stats['tripsCount'] ?? 32;
      _reviewsCount = stats['reviewsCount'] ?? 48;
      _activeOrdersCount = stats['activeOrdersCount'] ?? 5;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfileInfo({
    required String fullName,
    required String title,
    required String phone,
    required String email,
  }) async {
    final current = AuthController.instance.currentUser;
    if (current == null) return false;

    final updated = current.copyWith(
      fullName: fullName.trim(),
      title: title.trim(),
      phone: phone.trim(),
      email: email.trim(),
      updatedAt: DateTime.now().toIso8601String(),
    );

    await DatabaseHelper.instance.updateUser(updated);
    await AuthController.instance.refreshCurrentUser();
    notifyListeners();
    return true;
  }
}