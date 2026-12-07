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
  bool _isLoading = false;

  List<NotificationModel> get notifications => _notifications;
  String get selectedCategory => _selectedCategory;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;

  Future<void> loadNotifications({String? category}) async {
    if (category != null) {
      _selectedCategory = category;
    }
    final userId = AuthController.instance.currentUser?.userId ?? 2;

    _isLoading = true;
    notifyListeners();

    try {
      _notifications = await DatabaseHelper.instance.getNotificationsForUser(
        userId,
        categoryFilter: _selectedCategory,
      );
      _unreadCount =
          await DatabaseHelper.instance.getUnreadNotificationCount(userId);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAsRead(int notificationId) async {
    await DatabaseHelper.instance.markNotificationRead(notificationId);
    await loadNotifications();
  }

  Future<void> markAllAsRead() async {
    final userId = AuthController.instance.currentUser?.userId ?? 2;
    await DatabaseHelper.instance.markAllNotificationsRead(userId);
    await loadNotifications();
  }
}