import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viet_du_ky/database/database_helper.dart';
import 'package:viet_du_ky/models/destination_model.dart';
import 'package:viet_du_ky/models/order_model.dart';
import 'package:viet_du_ky/models/review_model.dart';
import 'package:viet_du_ky/models/user_model.dart';
import 'package:viet_du_ky/utils/app_constants.dart';
import 'package:viet_du_ky/providers/home_controller.dart';
import 'package:viet_du_ky/providers/auth_controller.dart';

class AdminController extends ChangeNotifier {
  static final AdminController instance = AdminController._internal();
  AdminController._internal();

  Map<String, dynamic> _dashboardStats = {};
  String _dashboardTimeFilter = 'Tháng 11';

  // UI12 Tour Management State
  List<DestinationModel> _allTours = [];
  String _tourSearchQuery = '';
  String _tourRegionFilter = 'ALL';
  bool _isTableViewMode = false;

  // UI13 Booking Management State
  List<OrderModel> _adminOrders = [];
  String _orderStatusFilter = 'all';
  String _orderSearchQuery = '';
  final Set<int> _selectedOrderIds = {};

  // UI14 System & RBAC Management State
  List<UserModel> _staffAdmins = [];
  List<ReviewModel> _moderationReviews = [];
  List<Map<String, dynamic>> _activityLogs = [];
  bool _twoFactorMandatory = true;
  String _lastBackupInfo = 'Hôm nay, 02:00 AM (2.4 GB)';

  bool _isLoading = false;

  Map<String, dynamic> get dashboardStats => _dashboardStats;
  String get dashboardTimeFilter => _dashboardTimeFilter;
  List<DestinationModel> get allTours => _allTours;
  String get tourSearchQuery => _tourSearchQuery;
  String get tourRegionFilter => _tourRegionFilter;
  bool get isTableViewMode => _isTableViewMode;

  List<OrderModel> get adminOrders => _adminOrders;
  String get orderStatusFilter => _orderStatusFilter;
  String get orderSearchQuery => _orderSearchQuery;
  Set<int> get selectedOrderIds => _selectedOrderIds;

  List<UserModel> get staffAdmins => _staffAdmins;
  List<ReviewModel> get moderationReviews => _moderationReviews;
  List<Map<String, dynamic>> get activityLogs => _activityLogs;
  bool get twoFactorMandatory => _twoFactorMandatory;
  String get lastBackupInfo => _lastBackupInfo;
  bool get isLoading => _isLoading;

  Future<void> loadAdminData() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      _twoFactorMandatory =
          prefs.getBool(AppConstants.prefTwoFactorEnabled) ?? true;
      final savedBackup = prefs.getString(AppConstants.prefLastBackupTime);
      if (savedBackup != null) {
        _lastBackupInfo = savedBackup;
      }

      _dashboardStats = await DatabaseHelper.instance.getAdminDashboardStats();
      await loadManagedTours();
      await loadManagedOrders();
      _staffAdmins = await DatabaseHelper.instance.getAllStaffAndAdmins();
      _moderationReviews =
          await DatabaseHelper.instance.getAllReviewsForModeration();
      _activityLogs = await DatabaseHelper.instance.getActivityLogs();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setDashboardTimeFilter(String filter) {
    _dashboardTimeFilter = filter;
    notifyListeners();
  }

  // --- UI12: QUẢN LÝ TOUR & DI SẢN ---
  Future<void> loadManagedTours() async {
    _allTours = await DatabaseHelper.instance.getDestinations(
      includeHidden: true,
      keyword: _tourSearchQuery,
      region: _tourRegionFilter == 'UNESCO' ? null : _tourRegionFilter,
      onlyUnesco: _tourRegionFilter == 'UNESCO',
    );
    notifyListeners();
  }

  void setTourSearchQuery(String query) {
    _tourSearchQuery = query;
    loadManagedTours();
  }

  void setTourRegionFilter(String regionCode) {
    _tourRegionFilter = regionCode;
    loadManagedTours();
  }

  void toggleTourViewMode(bool isTable) {
    _isTableViewMode = isTable;
    notifyListeners();
  }

  Future<void> toggleTourPublishStatus(DestinationModel tour) async {
    final nextStatus = tour.status == 'PUBLISHED' ? 'HIDDEN' : 'PUBLISHED';
    await DatabaseHelper.instance.updateDestination(
      tour.copyWith(
        status: nextStatus,
        updatedAt: DateTime.now().toIso8601String(),
      ),
    );
    await loadManagedTours();
    await HomeController.instance.loadHomeData();
  }

  Future<void> addMoreTourCapacity(
    DestinationModel tour,
    int additionalSlots,
  ) async {
    await DatabaseHelper.instance.updateDestination(
      tour.copyWith(
        maxCapacity: tour.maxCapacity + additionalSlots,
        status: 'PUBLISHED',
        updatedAt: DateTime.now().toIso8601String(),
      ),
    );
    await loadManagedTours();
    await HomeController.instance.loadHomeData();
  }

  Future<void> approveTourDiscountPrice(DestinationModel tour) async {
    await DatabaseHelper.instance.updateDestination(
      tour.copyWith(
        discountProposal: null,
        status: 'PUBLISHED',
        updatedAt: DateTime.now().toIso8601String(),
      ),
    );
    await loadManagedTours();
    await HomeController.instance.loadHomeData();
  }

  Future<void> updateTourDetails({
    required DestinationModel tour,
    required String newName,
    required double newPrice,
    required int newMaxCapacity,
    required String newGuideName,
  }) async {
    await DatabaseHelper.instance.updateDestination(
      tour.copyWith(
        name: newName,
        basePrice: newPrice,
        maxCapacity: newMaxCapacity,
        guideName: newGuideName,
        updatedAt: DateTime.now().toIso8601String(),
      ),
    );
    await loadManagedTours();
    await HomeController.instance.loadHomeData();
  }

  Future<void> deleteTour(DestinationModel tour) async {
    final id = tour.destinationId;
    if (id == null) throw ArgumentError('Tour must have an ID.');
    await DatabaseHelper.instance.deleteDestination(id);
    await loadManagedTours();
    await HomeController.instance.loadHomeData();
  }

  // --- UI13: QUẢN LÝ ĐƠN ĐẶT CHỖ ---
  Future<void> loadManagedOrders() async {
    _adminOrders = await DatabaseHelper.instance.getAllOrdersForAdmin(
      statusFilter: _orderStatusFilter,
      searchQuery: _orderSearchQuery,
    );
    _selectedOrderIds
        .removeWhere((id) => !_adminOrders.any((o) => o.orderId == id));
    notifyListeners();
  }

  void setOrderStatusFilter(String filter) {
    _orderStatusFilter = filter;
    loadManagedOrders();
  }

  void setOrderSearchQuery(String query) {
    _orderSearchQuery = query;
    loadManagedOrders();
  }

  void toggleSelectOrder(int orderId) {
    if (_selectedOrderIds.contains(orderId)) {
      _selectedOrderIds.remove(orderId);
    } else {
      _selectedOrderIds.add(orderId);
    }
    notifyListeners();
  }

  void toggleSelectAllOrders(bool selectAll) {
    if (selectAll) {
      _selectedOrderIds
        ..clear()
        ..addAll(
          _adminOrders
              .where((o) => o.orderId != null)
              .map((o) => o.orderId!),
        );
    } else {
      _selectedOrderIds.clear();
    }
    notifyListeners();
  }

  Future<void> approveSingleOrder(int orderId) async {
    await DatabaseHelper.instance.updateOrderStatusByAdmin(
      orderId: orderId,
      newStatus: 'PAID',
      newSubStatus: 'NONE',
    );
    _selectedOrderIds.remove(orderId);
    await loadAdminData();
  }

  Future<int> bulkApproveSelectedOrders() async {
    int count = 0;
    final targets = List<int>.from(_selectedOrderIds);
    for (final orderId in targets) {
      final order = _adminOrders.where((o) => o.orderId == orderId);
      if (order.isNotEmpty && order.first.status == 'PENDING') {
        await DatabaseHelper.instance.updateOrderStatusByAdmin(
          orderId: orderId,
          newStatus: 'PAID',
          newSubStatus: 'NONE',
        );
        count++;
      }
    }
    _selectedOrderIds.clear();
    await loadAdminData();
    return count;
  }

  Future<void> rejectOrCancelOrder(int orderId, {String? note}) async {
    await DatabaseHelper.instance.updateOrderStatusByAdmin(
      orderId: orderId,
      newStatus: 'CANCELLED',
      adminNote: note,
    );
    _selectedOrderIds.remove(orderId);
    await loadAdminData();
  }

  Future<void> approveDepositReserve(int orderId) async {
    await DatabaseHelper.instance.updateOrderStatusByAdmin(
      orderId: orderId,
      newStatus: 'CANCELLED',
      newSubStatus: 'RESERVE_APPROVED',
      adminNote:
          'Đã cấp Phiếu bảo lưu cọc thời hạn 90 ngày cho hành trình tiếp theo.',
    );
    await loadAdminData();
  }

  Future<void> markOrderCompleted(int orderId) async {
    await DatabaseHelper.instance.updateOrderStatusByAdmin(
      orderId: orderId,
      newStatus: 'COMPLETED',
      newSubStatus: 'CHECKED_IN',
    );
    await loadAdminData();
  }

  // --- UI14: PHÂN QUYỀN, KIỂM DUYỆT & HỆ THỐNG ---
  Future<void> toggleTwoFactorMandatory(bool value) async {
    _twoFactorMandatory = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefTwoFactorEnabled, value);
    notifyListeners();
  }

  Future<String> triggerLocalBackup() async {
    final backupPath = await DatabaseHelper.instance.backupDatabaseLocally();
    final now = DateTime.now();
    _lastBackupInfo =
        'Vừa xong (${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')})';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefLastBackupTime, _lastBackupInfo);
    _activityLogs = await DatabaseHelper.instance.getActivityLogs();
    notifyListeners();
    return backupPath;
  }

  Future<void> addNewStaffAdmin({
    required String fullName,
    required String email,
    required String phone,
    required String subRoleTitle,
  }) async {
    final now = DateTime.now().toIso8601String();
    final newStaff = UserModel(
      email: email.trim(),
      passwordHash: DatabaseHelper.hashPassword('12345678'),
      fullName: fullName.trim(),
      phone: phone.trim(),
      avatarPath: AppConstants.adminAvatarUrl,
      role: 'ADMIN',
      status: 'ACTIVE',
      createdAt: now,
      updatedAt: now,
      userCode: '#ADM-0${_staffAdmins.length + 1}',
      title: subRoleTitle,
      memberTier: 'TINH HOA',
      rewardPoints: 1500,
      walletBalance: 5000000,
      subRole: 'OPERATOR',
    );
    await DatabaseHelper.instance.insertUser(newStaff);
    _staffAdmins = await DatabaseHelper.instance.getAllStaffAndAdmins();
    notifyListeners();
  }

  Future<void> moderateReview(
    int reviewId,
    String nextStatus, {
    String? reason,
  }) async {
    final admin = AuthController.instance.currentUser;
    if (admin == null || admin.userId == null || !admin.isAdmin || !admin.isActive) {
      throw StateError('Bạn không có quyền kiểm duyệt đánh giá.');
    }
    await DatabaseHelper.instance.updateReviewStatus(
      reviewId,
      nextStatus,
      adminId: admin.userId!,
      reason: reason,
    );
    _moderationReviews =
        await DatabaseHelper.instance.getAllReviewsForModeration();
    _activityLogs = await DatabaseHelper.instance.getActivityLogs();
    notifyListeners();
  }
}