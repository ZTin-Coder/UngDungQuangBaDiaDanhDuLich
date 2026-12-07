class OrderDetailModel {
  final int? orderDetailId;
  final int orderId;
  final int ticketId;
  final int quantity;
  final double unitPrice;
  final double subTotal;
  final String? ticketName;

  const OrderDetailModel({
    this.orderDetailId,
    required this.orderId,
    required this.ticketId,
    required this.quantity,
    required this.unitPrice,
    required this.subTotal,
    this.ticketName,
  });

  factory OrderDetailModel.fromMap(Map<String, dynamic> map) {
    return OrderDetailModel(
      orderDetailId: map['OrderDetailID'] as int?,
      orderId: (map['OrderID'] as num).toInt(),
      ticketId: (map['TicketID'] as num).toInt(),
      quantity: (map['Quantity'] as num).toInt(),
      unitPrice: (map['UnitPrice'] as num).toDouble(),
      subTotal: (map['SubTotal'] as num).toDouble(),
      ticketName: map['TicketName'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (orderDetailId != null) 'OrderDetailID': orderDetailId,
      'OrderID': orderId,
      'TicketID': ticketId,
      'Quantity': quantity,
      'UnitPrice': unitPrice,
      'SubTotal': subTotal,
    };
  }
}
