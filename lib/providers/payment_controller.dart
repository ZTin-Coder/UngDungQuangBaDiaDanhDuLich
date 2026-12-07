import 'package:flutter/foundation.dart';
import 'package:viet_du_ky/models/destination_model.dart';
import 'package:viet_du_ky/models/order_model.dart';
import 'package:viet_du_ky/models/user_model.dart';
import 'package:viet_du_ky/services/booking_service.dart';
import 'package:viet_du_ky/providers/auth_controller.dart';
import 'package:viet_du_ky/providers/booking_controller.dart';
import 'package:viet_du_ky/providers/home_controller.dart';
import 'package:viet_du_ky/providers/notification_controller.dart';
import 'package:viet_du_ky/providers/profile_controller.dart';

class PaymentController extends ChangeNotifier {
  static final PaymentController instance = PaymentController._internal();
  PaymentController._internal();

  String? _appliedVoucherCode = 'VIETDUKY20';
  bool _useRewardPoints = true;
  String _selectedPaymentMethod = 'CASH'; // 'CASH' | 'VNPAY' | 'CREDIT_CARD' | 'MOMO'
  bool _isProcessing = false;
  String? _errorMessage;

  String? get appliedVoucherCode => _appliedVoucherCode;
  bool get useRewardPoints => _useRewardPoints;
  String get selectedPaymentMethod => _selectedPaymentMethod;
  bool get isProcessing => _isProcessing;
  String? get errorMessage => _errorMessage;

  PriceCalculationResult get currentBreakdown {
    return BookingController.instance.getEstimatedPrice(
      voucherCode: _appliedVoucherCode,
      useRewardPoints: _useRewardPoints,
      paymentMethod: _selectedPaymentMethod,
    );
  }

  bool applyVoucher(String code) {
    final normalized = code.trim().toUpperCase();
    if (BookingService.validVouchers.containsKey(normalized)) {
      _appliedVoucherCode = normalized;
      _errorMessage = null;
      notifyListeners();
      return true;
    }
    _errorMessage = 'Mã ưu đãi "$code" không hợp lệ hoặc đã hết hạn.';
    notifyListeners();
    return false;
  }

  void removeVoucher() {
    _appliedVoucherCode = null;
    notifyListeners();
  }

  void toggleRewardPoints(bool enabled) {
    _useRewardPoints = enabled;
    notifyListeners();
  }

  void selectPaymentMethod(String methodCode) {
    _selectedPaymentMethod = methodCode;
    notifyListeners();
  }

  Future<OrderModel?> confirmAndPay() async {
    _isProcessing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final bookingCtrl = BookingController.instance;
      final user = AuthController.instance.currentUser ??
          const UserModel(
            userId: 2,
            email: 'phuong.traveler@vietduky.vn',
            passwordHash: '',
            fullName: 'Lê Nguyễn Hà Phương',
            phone: '0988123410',
            createdAt: '',
            updatedAt: '',
            rewardPoints: 1250,
            walletBalance: 1500000,
          );

      final dest = bookingCtrl.bookingDestination ??
          const DestinationModel(
            destinationId: 1,
            provinceId: 1,
            categoryId: 1,
            name: 'Vịnh Hạ Long',
            summary: 'Hạ Long Serenity Cruises 3N2Đ',
            description: '',
            address: 'Vịnh Hạ Long, Quảng Ninh',
            createdAt: '',
            updatedAt: '',
            basePrice: 1450000,
            maxCapacity: 20,
            bookedCount: 14,
          );

      final createdOrder = await BookingService.instance.submitBooking(
        user: user,
        destination: dest,
        tickets: bookingCtrl.destinationTickets,
        bookingDate: bookingCtrl.departureDate,
        pickupPoint: bookingCtrl.pickupPoint,
        adultCount: bookingCtrl.adultCount,
        childCount: bookingCtrl.childCount,
        cabinClass: bookingCtrl.cabinClass,
        contactName: bookingCtrl.contactName,
        contactPhone: bookingCtrl.contactPhone,
        contactEmail: bookingCtrl.contactEmail,
        specialRequest: bookingCtrl.specialRequest,
        voucherCode: _appliedVoucherCode,
        useRewardPoints: _useRewardPoints,
        paymentMethod: _selectedPaymentMethod,
      );

      // Đồng bộ toàn bộ dữ liệu liên quan sau khi tạo đơn thành công
      await Future.wait([
        AuthController.instance.refreshCurrentUser(),
        bookingCtrl.loadMyOrders(),
        HomeController.instance.loadHomeData(),
        NotificationController.instance.loadNotifications(),
        ProfileController.instance.loadProfileStats(),
      ]);

      return createdOrder;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return null;
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }
}