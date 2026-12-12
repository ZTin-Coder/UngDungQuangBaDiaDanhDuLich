import 'package:flutter/foundation.dart';
import 'package:viet_du_ky/database/database_helper.dart';
import 'package:viet_du_ky/models/destination_model.dart';
import 'package:viet_du_ky/models/order_model.dart';
import 'package:viet_du_ky/models/review_model.dart';
import 'package:viet_du_ky/models/ticket_model.dart';
import 'package:viet_du_ky/services/booking_service.dart';
import 'package:viet_du_ky/providers/auth_controller.dart';

class BookingController extends ChangeNotifier {
  static final BookingController instance = BookingController._internal();
  BookingController._internal();

  DestinationModel? _bookingDestination;
  List<TicketModel> _destinationTickets = [];

  String _departureDate = '15/11/2026';
  String _returnDate = '17/11/2026';
  String _pickupPoint = '08:00 Sáng • Đón tại Nhà Hát Lớn Hà Nội';
  int _adultCount = 2;
  int _childCount = 1;
  String _cabinClass = 'Deluxe Ocean View';
  String _contactName = 'Lê Nguyễn Hà Phương';
  String _contactPhone = '0988 123 410';
  String _contactEmail = 'phuong.traveler@vietduky.vn';
  String _specialRequest = '';

  List<OrderModel> _myOrders = [];
  Map<int, ReviewModel> _myReviewsByOrder = {};
  int? _ordersOwnerId;
  bool _isLoadingOrders = false;

  DestinationModel? get bookingDestination => _bookingDestination;
  List<TicketModel> get destinationTickets => _destinationTickets;
  String get departureDate => _departureDate;
  String get returnDate => _returnDate;
  String get pickupPoint => _pickupPoint;
  int get adultCount => _adultCount;
  int get childCount => _childCount;
  String get cabinClass => _cabinClass;
  String get contactName => _contactName;
  String get contactPhone => _contactPhone;
  String get contactEmail => _contactEmail;
  String get specialRequest => _specialRequest;
  List<OrderModel> get myOrders =>
      _ordersOwnerId == AuthController.instance.currentUser?.userId
          ? _myOrders : const [];
  ReviewModel? reviewForOrder(int? orderId) =>
      _ordersOwnerId == AuthController.instance.currentUser?.userId
          ? _myReviewsByOrder[orderId] : null;
  bool get isLoadingOrders => _isLoadingOrders;

  Future<void> initBookingSession(DestinationModel destination) async {
    _bookingDestination = destination;
    if (destination.destinationId != null) {
      _destinationTickets = await DatabaseHelper.instance
          .getTicketsForDestination(destination.destinationId!);
    } else {
      _destinationTickets = [];
    }

    final user = AuthController.instance.currentUser;
    if (user != null) {
      _contactName = user.fullName;
      _contactPhone = user.phone ?? '0988 123 410';
      _contactEmail = user.email;
    }

    _adultCount = 2;
    _childCount = 1;
    _cabinClass = 'Deluxe Ocean View';
    _pickupPoint = '08:00 Sáng • Đón tại Nhà Hát Lớn Hà Nội';
    _specialRequest = '';
    notifyListeners();
  }

  void setDepartureDates(String start, String end) {
    _departureDate = start;
    _returnDate = end;
    notifyListeners();
  }

  void setPickupPoint(String pickup) {
    _pickupPoint = pickup;
    notifyListeners();
  }

  void updateAdultCount(int delta) {
    final maxSeats = _bookingDestination?.remainingSeats ?? 20;
    final next = _adultCount + delta;
    if (next < 1) return;
    if (next + _childCount > maxSeats) return;
    _adultCount = next;
    notifyListeners();
  }

  void updateChildCount(int delta) {
    final maxSeats = _bookingDestination?.remainingSeats ?? 20;
    final next = _childCount + delta;
    if (next < 0) return;
    if (_adultCount + next > maxSeats) return;
    _childCount = next;
    notifyListeners();
  }

  void setCabinClass(String cabin) {
    _cabinClass = cabin;
    notifyListeners();
  }

  void updateContactInfo({
    required String name,
    required String phone,
    required String email,
  }) {
    _contactName = name;
    _contactPhone = phone;
    _contactEmail = email;
    notifyListeners();
  }

  void setSpecialRequest(String request) {
    _specialRequest = request;
    notifyListeners();
  }

  PriceCalculationResult getEstimatedPrice({
    String? voucherCode,
    bool useRewardPoints = false,
    String paymentMethod = 'CASH',
  }) {
    final dest = _bookingDestination ??
        const DestinationModel(
          destinationId: 1,
          provinceId: 1,
          categoryId: 1,
          name: 'Vịnh Hạ Long',
          summary: '',
          description: '',
          address: '',
          createdAt: '',
          updatedAt: '',
          basePrice: 1450000,
        );
    final userPoints = AuthController.instance.currentUser?.rewardPoints ?? 1250;

    return BookingService.instance.calculatePrice(
      destination: dest,
      tickets: _destinationTickets,
      adultCount: _adultCount,
      childCount: _childCount,
      cabinClass: _cabinClass,
      voucherCode: voucherCode,
      useRewardPoints: useRewardPoints,
      availableUserPoints: userPoints,
      paymentMethod: paymentMethod,
    );
  }

  Future<void> loadMyOrders() async {
    final userId = AuthController.instance.currentUser?.userId;
    if (_ordersOwnerId != userId || userId == null) {
      _myOrders = [];
      _myReviewsByOrder = {};
      _ordersOwnerId = userId;
    }
    _isLoadingOrders = true;
    notifyListeners();

    try {
      if (userId == null) return;
      final orders = await DatabaseHelper.instance.getOrdersByUser(userId);
      final reviews = await DatabaseHelper.instance.getReviewsForUser(userId);
      if (AuthController.instance.currentUser?.userId != userId) return;
      _myOrders = orders;
      _myReviewsByOrder = {
        for (final review in reviews)
          if (review.orderId != null) review.orderId!: review,
      };
    } finally {
      _isLoadingOrders = false;
      notifyListeners();
    }
  }
}