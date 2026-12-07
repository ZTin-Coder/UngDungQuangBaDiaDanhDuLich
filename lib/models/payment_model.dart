class PaymentModel {
  final int? paymentId;
  final int orderId;
  final String paymentMethod; // 'VNPAY' | 'MOMO' | 'CREDIT_CARD' | 'CASH'
  final double amount;
  final String? transactionId;
  final String status; // 'PENDING' | 'SUCCESS' | 'FAILED' | 'REFUNDED'
  final String? paymentDate;

  const PaymentModel({
    this.paymentId,
    required this.orderId,
    required this.paymentMethod,
    required this.amount,
    this.transactionId,
    this.status = 'PENDING',
    this.paymentDate,
  });

  String get displayMethodName {
    switch (paymentMethod.toUpperCase()) {
      case 'CASH':
        return 'Ví Du Ký Pay';
      case 'VNPAY':
        return 'VNPAY-QR / Thẻ ATM';
      case 'CREDIT_CARD':
        return 'Thẻ Visa, Master, JCB';
      case 'MOMO':
        return 'Ví MoMo / Apple Pay';
      default:
        return paymentMethod;
    }
  }

  factory PaymentModel.fromMap(Map<String, dynamic> map) {
    return PaymentModel(
      paymentId: map['PaymentID'] as int?,
      orderId: (map['OrderID'] as num).toInt(),
      paymentMethod: (map['PaymentMethod'] ?? 'CASH') as String,
      amount: (map['Amount'] as num).toDouble(),
      transactionId: map['TransactionID'] as String?,
      status: (map['Status'] ?? 'PENDING') as String,
      paymentDate: map['PaymentDate'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (paymentId != null) 'PaymentID': paymentId,
      'OrderID': orderId,
      'PaymentMethod': paymentMethod,
      'Amount': amount,
      'TransactionID': transactionId,
      'Status': status,
      'PaymentDate': paymentDate,
    };
  }
}
