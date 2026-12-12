import 'package:flutter/foundation.dart';
import 'package:viet_du_ky/database/database_helper.dart';
import 'package:viet_du_ky/models/notification_model.dart';
import 'package:viet_du_ky/providers/auth_controller.dart';

class NotificationController extends ChangeNotifier {
  static final NotificationController instance =
      NotificationController._internal();
  NotificationController._internal();

  List<NotificationModel> _notifications = [];
  String _selectedCategory = 'all'; // 'all' | 'tour' | 'promo' | 'system'
  int _unreadCount = 0;
  int? _loadedUserId;
  bool _isLoading = false;

  List<NotificationModel> get notifications =>
      _loadedUserId == AuthController.instance.currentUser?.userId
          ? _notifications : const [];
  String get selectedCategory => _selectedCategory;
  int get unreadCount =>
      _loadedUserId == AuthController.instance.currentUser?.userId
          ? _unreadCount : 0;
  bool get isLoading => _isLoading;

  Future<void> loadNotifications({String? category}) async {
    if (category != null) {
      _selectedCategory = category;
    }
    final userId = AuthController.instance.currentUser?.userId;
    if (userId != _loadedUserId || userId == null) {
      _notifications = [];
      _unreadCount = 0;
      _loadedUserId = userId;
      if (category == null) _selectedCategory = 'all';
    }

    _isLoading = true;
    notifyListeners();

    try {
      if (userId == null) return;
      final items = await DatabaseHelper.instance.getNotificationsForUser(
        userId, categoryFilter: _selectedCategory,
      );
      final unread = await DatabaseHelper.instance.getUnreadNotificationCount(userId);
      if (AuthController.instance.currentUser?.userId != userId) return;
      _notifications = items;
      _unreadCount = unread;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAsRead(int notificationId) async {
    final userId = AuthController.instance.currentUser?.userId;
    if (userId == null) return;
    await DatabaseHelper.instance.markNotificationRead(notificationId, userId: userId);
    await loadNotifications();
  }

  Future<void> markAllAsRead() async {
    final userId = AuthController.instance.currentUser?.userId;
    if (userId == null) return;
    await DatabaseHelper.instance.markAllNotificationsRead(userId);
    await loadNotifications();
  }
}