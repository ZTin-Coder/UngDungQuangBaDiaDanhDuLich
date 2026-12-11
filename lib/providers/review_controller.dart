import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viet_du_ky/database/database_helper.dart';
import 'package:viet_du_ky/models/review_model.dart';
import 'package:viet_du_ky/utils/app_constants.dart';
import 'package:viet_du_ky/providers/auth_controller.dart';

class ReviewController extends ChangeNotifier {
  static final ReviewController instance = ReviewController._internal();
  ReviewController._internal();

  List<ReviewModel> _reviews = [];
  List<ReviewModel> _allVisibleReviews = [];
  String _selectedFilter = 'Tất cả';
  bool _isLoading = false;
  int? _loadedDestinationId;
  int _loadRequest = 0;

  List<ReviewModel> get reviews => _reviews;
  List<ReviewModel> get allVisibleReviews => _allVisibleReviews;
  String get selectedFilter => _selectedFilter;
  bool get isLoading => _isLoading;

  Future<void> loadReviewsForDestination(
    int destinationId, {
    String? filter,
  }) async {
    final request = ++_loadRequest;
    if (_loadedDestinationId != destinationId) {
      _reviews = [];
      _allVisibleReviews = [];
      _loadedDestinationId = destinationId;
      _selectedFilter = 'Tất cả';
    }
    if (filter != null) _selectedFilter = filter;
    final selectedFilter = _selectedFilter;
    _isLoading = true;
    notifyListeners();

    try {
      final all = await DatabaseHelper.instance.getReviewsForDestination(destinationId);
      final filtered = selectedFilter == 'Tất cả' ? all :
          await DatabaseHelper.instance.getReviewsForDestination(
            destinationId, filter: selectedFilter);
      if (request != _loadRequest) return;
      _allVisibleReviews = all;
      _reviews = filtered;
    } finally {
      if (request == _loadRequest) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> toggleHelpful(int reviewId, int destinationId) async {
    await DatabaseHelper.instance.incrementReviewHelpful(reviewId);
    await loadReviewsForDestination(destinationId);
  }

  String _draftKey(int orderId) {
    final userId = AuthController.instance.currentUser?.userId;
    if (userId == null) throw StateError('Vui lòng đăng nhập.');
    return '${AppConstants.prefReviewDraft}_${userId}_$orderId';
  }

  Future<String> loadSavedDraft(int orderId) async {
    final key = _draftKey(orderId);
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key) ?? '';
  }

  Future<void> saveDraft(int orderId, String content) async {
    final key = _draftKey(orderId);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, content);
  }

  Future<void> clearDraft(int orderId) async {
    final key = _draftKey(orderId);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }

  Future<void> submitReview({
    required int destinationId,
    required int orderId,
    required int overallRating,
    required double sceneryRating,
    required double serviceRating,
    required double foodRating,
    required double safetyRating,
    required String comment,
    required List<String> imagePaths,
    required String tripType,
  }) async {
    final user = AuthController.instance.currentUser;
    if (user == null || user.userId == null) throw StateError('Vui lòng đăng nhập.');

    final now = DateTime.now().toIso8601String();
    final review = ReviewModel(
      destinationId: destinationId,
      userId: user.userId!,
      orderId: orderId,
      rating: overallRating,
      comment: comment.trim(),
      imagePath: imagePaths.join(','),
      visitDate: now.split('T').first,
      status: 'PENDING',
      createdAt: now,
      updatedAt: now,
      sceneryRating: sceneryRating,
      serviceRating: serviceRating,
      foodRating: foodRating,
      safetyRating: safetyRating,
      tripType: tripType,
      reviewerLocation: 'TP. Hồ Chí Minh • Đã đặt qua Việt Du Ký',
      badgeTag: 'Hành trình đã xác thực',
    );

    await DatabaseHelper.instance.submitReviewTransaction(review);
    try {
      await clearDraft(orderId);
    } catch (error) {
      debugPrint('Không thể xóa nháp: $error');
    }
  }
}