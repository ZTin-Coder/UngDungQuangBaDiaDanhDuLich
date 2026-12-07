import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viet_du_ky/database/database_helper.dart';
import 'package:viet_du_ky/models/review_model.dart';
import 'package:viet_du_ky/utils/app_constants.dart';
import 'package:viet_du_ky/providers/auth_controller.dart';
import 'package:viet_du_ky/providers/destination_controller.dart';
import 'package:viet_du_ky/providers/home_controller.dart';

class ReviewController extends ChangeNotifier {
  static final ReviewController instance = ReviewController._internal();
  ReviewController._internal();

  List<ReviewModel> _reviews = [];
  String _selectedFilter = 'Tất cả';
  bool _isLoading = false;

  List<ReviewModel> get reviews => _reviews;
  String get selectedFilter => _selectedFilter;
  bool get isLoading => _isLoading;

  Future<void> loadReviewsForDestination(
    int destinationId, {
    String? filter,
  }) async {
    if (filter != null) {
      _selectedFilter = filter;
    }
    _isLoading = true;
    notifyListeners();

    try {
      _reviews = await DatabaseHelper.instance.getReviewsForDestination(
        destinationId,
        filter: _selectedFilter,
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleHelpful(int reviewId, int destinationId) async {
    await DatabaseHelper.instance.incrementReviewHelpful(reviewId);
    await loadReviewsForDestination(destinationId);
  }

  Future<String> loadSavedDraft() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.prefReviewDraft) ?? '';
  }

  Future<void> saveDraft(String content) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefReviewDraft, content);
  }

  Future<void> clearDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.prefReviewDraft);
  }

  Future<bool> submitReview({
    required int destinationId,
    int? orderId,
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
    if (user?.userId == null) return false;

    final now = DateTime.now().toIso8601String();
    final review = ReviewModel(
      destinationId: destinationId,
      userId: user!.userId!,
      orderId: orderId,
      rating: overallRating,
      comment: comment.trim(),
      imagePath: imagePaths.join(','),
      visitDate: now.split('T').first,
      status: 'VISIBLE',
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

    final rewarded =
        await DatabaseHelper.instance.submitReviewTransaction(review);
    await clearDraft();
    await AuthController.instance.refreshCurrentUser();
    await DestinationController.instance.openDestinationDetail(destinationId);
    await HomeController.instance.loadHomeData();
    await loadReviewsForDestination(destinationId);
    return rewarded;
  }
}