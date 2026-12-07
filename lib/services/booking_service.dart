import 'package:viet_du_ky/database/database_helper.dart';
import 'package:viet_du_ky/models/destination_model.dart';
import 'package:viet_du_ky/models/order_detail_model.dart';
import 'package:viet_du_ky/models/order_model.dart';
import 'package:viet_du_ky/models/payment_model.dart';
import 'package:viet_du_ky/models/ticket_model.dart';
import 'package:viet_du_ky/models/user_model.dart';

class PriceCalculationResult {
  final double adultUnitPrice;
  final double childUnitPrice;
  final double cabinSurchargePerAdult;
  final double adultTotal;
  final double childTotal;
  final double subTotalBeforeTax;
  final double taxAndServiceFee; // 8% VAT
  final double voucherDiscount;
  final double pointsDiscount;
  final double paymentMethodDiscount;
  final double totalDiscount;
  final double finalTotal;

  const PriceCalculationResult({
    required this.adultUnitPrice,
    required this.childUnitPrice,
    required this.cabinSurchargePerAdult,
    required this.adultTotal,
    required this.childTotal,
    required this.subTotalBeforeTax,
    required this.taxAndServiceFee,
    required this.voucherDiscount,
    required this.pointsDiscount,
    required this.paymentMethodDiscount,
    required this.totalDiscount,
    required this.finalTotal,
  });
}

class BookingService {
  static final BookingService instance = BookingService._internal();
  BookingService._internal();

  // Danh mục mã giảm giá hợp lệ trên hệ thống (UI3, UI10, UI15)
  static const Map<String, double> validVouchers = {
    'VIETDUKY20': 200000,
    'VDK-GOLD20': 250000,
    'MUAVANG20': 200000,
    'HALONG50': 150000,
  };

  double getCabinSurcharge(String cabinClass) {
    if (cabinClass.contains('Royal Suite') ||
        cabinClass.contains('Tổng Thống')) {
      return 650000;
    } else if (cabinClass.contains('Panorama') || cabinClass.contains('VIP')) {
      return 300000;
    }
    // Deluxe Ocean View là hạng tiêu chuẩn mặc định trên UI9/UI10 (phụ thu 0đ)
    return 0;
  }

  PriceCalculationResult calculatePrice({
    required DestinationModel destination,
    required List<TicketModel> tickets,
    required int adultCount,
    required int childCount,
    required String cabinClass,
    String? voucherCode,
    required bool useRewardPoints,
    required int availableUserPoints,
    required String paymentMethod,
  }) {
    double adultBase =
        destination.basePrice > 0 ? destination.basePrice : 1450000;
    double childBase = 950000;

    if (tickets.isNotEmpty) {
      adultBase = tickets.first.price;
      if (tickets.length > 1) {
        childBase = tickets[1].price;
      } else {
        childBase = (adultBase * 0.65).roundToDouble();
      }
    }

    final surcharge = getCabinSurcharge(cabinClass);
    final adultUnit = adultBase + surcharge;
    final adultTotal = adultUnit * adultCount;
    final childTotal = childBase * childCount;
    final subTotal = adultTotal + childTotal;

    // Thuế & Phí dịch vụ du lịch (8% VAT chuẩn theo UI10: 3.850.000 * 8% = 308.000đ)
    final taxFee = (subTotal * 0.08).roundToDouble();

    double voucherDisc = 0;
    if (voucherCode != null && voucherCode.trim().isNotEmpty) {
      final code = voucherCode.trim().toUpperCase();
      voucherDisc = validVouchers[code] ?? 0;
    }

    // 500 Điểm Ký Sự Gold = -100.000đ (theo đúng UI10)
    double pointsDisc = 0;
    if (useRewardPoints && availableUserPoints >= 500) {
      pointsDisc = 100000;
    }

    double methodDisc = 0;
    if (paymentMethod.toUpperCase() == 'VNPAY') {
      methodDisc = 50000;
    }

    final totalDisc = voucherDisc + pointsDisc + methodDisc;
    final finalAmount =
        (subTotal + taxFee - totalDisc).clamp(0.0, double.infinity);

    return PriceCalculationResult(
      adultUnitPrice: adultUnit,
      childUnitPrice: childBase,
      cabinSurchargePerAdult: surcharge,
      adultTotal: adultTotal,
      childTotal: childTotal,
      subTotalBeforeTax: subTotal,
      taxAndServiceFee: taxFee,
      voucherDiscount: voucherDisc,
      pointsDiscount: pointsDisc,
      paymentMethodDiscount: methodDisc,
      totalDiscount: totalDisc,
      finalTotal: finalAmount,
    );
  }

  Future<OrderModel> submitBooking({
    required UserModel user,
    required DestinationModel destination,
    required List<TicketModel> tickets,
    required String bookingDate,
    required String pickupPoint,
    required int adultCount,
    required int childCount,
    required String cabinClass,
    required String contactName,
    required String contactPhone,
    required String contactEmail,
    String? specialRequest,
    String? voucherCode,
    required bool useRewardPoints,
    required String paymentMethod, // 'CASH' | 'VNPAY' | 'CREDIT_CARD' | 'MOMO'
  }) async {
    if (user.userId == null) {
      throw Exception('Phiên đăng nhập không hợp lệ. Vui lòng đăng nhập lại.');
    }

    final totalGuests = adultCount + childCount;
    if (totalGuests <= 0) {
      throw Exception('Số lượng hành khách phải lớn hơn 0.');
    }

    if (destination.remainingSeats < totalGuests) {
      throw Exception(
        'Tour hiện chỉ còn ${destination.remainingSeats} chỗ trống, không đủ cho $totalGuests khách.',
      );
    }

    final calc = calculatePrice(
      destination: destination,
      tickets: tickets,
      adultCount: adultCount,
      childCount: childCount,
      cabinClass: cabinClass,
      voucherCode: voucherCode,
      useRewardPoints: useRewardPoints,
      availableUserPoints: user.rewardPoints,
      paymentMethod: paymentMethod,
    );

    final nowIso = DateTime.now().toIso8601String();
    final uniqueOrderCode =
        '#BK-${(DateTime.now().millisecondsSinceEpoch % 9000 + 1000)}';

    final adultTicketId =
        tickets.isNotEmpty ? (tickets.first.ticketId ?? 1) : 1;
    final childTicketId = tickets.length > 1
        ? (tickets[1].ticketId ?? adultTicketId)
        : adultTicketId;

    final details = <OrderDetailModel>[
      OrderDetailModel(
        orderId: 0,
        ticketId: adultTicketId,
        quantity: adultCount,
        unitPrice: calc.adultUnitPrice,
        subTotal: calc.adultTotal,
      ),
      if (childCount > 0)
        OrderDetailModel(
          orderId: 0,
          ticketId: childTicketId,
          quantity: childCount,
          unitPrice: calc.childUnitPrice,
          subTotal: calc.childTotal,
        ),
    ];

    final initialOrderStatus =
        paymentMethod == 'CASH' ? 'PENDING' : 'PAID';

    final order = OrderModel(
      userId: user.userId!,
      totalAmount: calc.finalTotal,
      bookingDate: bookingDate,
      status: initialOrderStatus,
      createdAt: nowIso,
      updatedAt: nowIso,
      orderCode: uniqueOrderCode,
      destinationId: destination.destinationId ?? 1,
      adultCount: adultCount,
      childCount: childCount,
      cabinClass: cabinClass,
      pickupPoint: pickupPoint,
      contactName: contactName.trim(),
      contactPhone: contactPhone.trim(),
      contactEmail: contactEmail.trim(),
      specialRequest: specialRequest?.trim(),
      voucherCode: voucherCode,
      discountAmount: calc.totalDiscount,
      pointsUsed: (useRewardPoints && user.rewardPoints >= 500) ? 500 : 0,
      taxAmount: calc.taxAndServiceFee,
      subStatus: 'NONE',
    );

    final txPrefix = paymentMethod == 'VNPAY'
        ? '#VNP-'
        : paymentMethod == 'MOMO'
            ? '#MOMO-'
            : paymentMethod == 'CREDIT_CARD'
                ? '#VISA-'
                : '#DKPAY-';

    final payment = PaymentModel(
      orderId: 0,
      paymentMethod: paymentMethod,
      amount: calc.finalTotal,
      transactionId:
          '$txPrefix${DateTime.now().millisecondsSinceEpoch % 100000}',
      status: 'SUCCESS',
      paymentDate: nowIso,
    );

    return DatabaseHelper.instance.createOrderTransaction(
      order: order,
      details: details,
      payment: payment,
    );
  }
}