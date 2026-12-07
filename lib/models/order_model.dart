class OrderModel {
  final int? orderId;
  final int userId;
  final double totalAmount;
  final String bookingDate;
  final String status; // 'PENDING' | 'PAID' | 'CANCELLED' | 'COMPLETED'
  final String createdAt;
  final String updatedAt;

  // Extended columns
  final String orderCode;
  final int destinationId;
  final int adultCount;
  final int childCount;
  final String cabinClass;
  final String pickupPoint;
  final String contactName;
  final String contactPhone;
  final String contactEmail;
  final String? specialRequest;
  final String? voucherCode;
  final double discountAmount;
  final int pointsUsed;
  final double taxAmount;
  final String subStatus; // 'NONE' | 'CHECKED_IN' | 'CANCEL_REQUESTED' | 'RESERVE_APPROVED'
  final String? cancelReason;

  // Joined fields for UI display
  final String? destinationName;
  final String? destinationImage;
  final String? destinationDuration;
  final String? provinceName;
  final String? paymentMethod;
  final String? transactionId;
  final String? memberTier;
  final String? guideName;
  final int? reviewRating;

  const OrderModel({
    this.orderId,
    required this.userId,
    required this.totalAmount,
    required this.bookingDate,
    this.status = 'PENDING',
    required this.createdAt,
    required this.updatedAt,
    required this.orderCode,
    required this.destinationId,
    this.adultCount = 2,
    this.childCount = 0,
    this.cabinClass = 'Deluxe Ocean View',
    this.pickupPoint = '08:00 Sáng • Đón tại Nhà Hát Lớn Hà Nội',
    required this.contactName,
    required this.contactPhone,
    required this.contactEmail,
    this.specialRequest,
    this.voucherCode,
    this.discountAmount = 0,
    this.pointsUsed = 0,
    this.taxAmount = 0,
    this.subStatus = 'NONE',
    this.cancelReason,
    this.destinationName,
    this.destinationImage,
    this.destinationDuration,
    this.provinceName,
    this.paymentMethod,
    this.transactionId,
    this.memberTier,
    this.guideName,
    this.reviewRating,
  });

  int get totalGuests => adultCount + childCount;

  String get guestSummaryText =>
      childCount > 0 ? '$adultCount Lớn, $childCount Trẻ em' : '$adultCount Người lớn';

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      orderId: map['OrderID'] as int?,
      userId: (map['UserID'] as num).toInt(),
      totalAmount: (map['TotalAmount'] as num?)?.toDouble() ?? 0.0,
      bookingDate: (map['BookingDate'] ?? '') as String,
      status: (map['Status'] ?? 'PENDING') as String,
      createdAt: (map['CreatedAt'] ?? '') as String,
      updatedAt: (map['UpdatedAt'] ?? '') as String,
      orderCode: (map['OrderCode'] ?? '#BK-9024') as String,
      destinationId: (map['DestinationID'] as num?)?.toInt() ?? 1,
      adultCount: (map['AdultCount'] as num?)?.toInt() ?? 2,
      childCount: (map['ChildCount'] as num?)?.toInt() ?? 0,
      cabinClass: (map['CabinClass'] ?? 'Deluxe Ocean View') as String,
      pickupPoint: (map['PickupPoint'] ?? '08:00 Sáng • Đón tại Nhà Hát Lớn Hà Nội') as String,
      contactName: (map['ContactName'] ?? '') as String,
      contactPhone: (map['ContactPhone'] ?? '') as String,
      contactEmail: (map['ContactEmail'] ?? '') as String,
      specialRequest: map['SpecialRequest'] as String?,
      voucherCode: map['VoucherCode'] as String?,
      discountAmount: (map['DiscountAmount'] as num?)?.toDouble() ?? 0.0,
      pointsUsed: (map['PointsUsed'] as num?)?.toInt() ?? 0,
      taxAmount: (map['TaxAmount'] as num?)?.toDouble() ?? 0.0,
      subStatus: (map['SubStatus'] ?? 'NONE') as String,
      cancelReason: map['CancelReason'] as String?,
      destinationName: map['DestinationName'] as String?,
      destinationImage: map['DestinationImage'] as String?,
      destinationDuration: map['DestinationDuration'] as String?,
      provinceName: map['ProvinceName'] as String?,
      paymentMethod: map['PaymentMethod'] as String?,
      transactionId: map['TransactionID'] as String?,
      memberTier: map['MemberTier'] as String?,
      guideName: map['GuideName'] as String?,
      reviewRating: (map['ReviewRating'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (orderId != null) 'OrderID': orderId,
      'UserID': userId,
      'TotalAmount': totalAmount,
      'BookingDate': bookingDate,
      'Status': status,
      'CreatedAt': createdAt,
      'UpdatedAt': updatedAt,
      'OrderCode': orderCode,
      'DestinationID': destinationId,
      'AdultCount': adultCount,
      'ChildCount': childCount,
      'CabinClass': cabinClass,
      'PickupPoint': pickupPoint,
      'ContactName': contactName,
      'ContactPhone': contactPhone,
      'ContactEmail': contactEmail,
      'SpecialRequest': specialRequest,
      'VoucherCode': voucherCode,
      'DiscountAmount': discountAmount,
      'PointsUsed': pointsUsed,
      'TaxAmount': taxAmount,
      'SubStatus': subStatus,
      'CancelReason': cancelReason,
    };
  }
}
