class TicketModel {
  final int? ticketId;
  final int destinationId;
  final String ticketName;
  final String? description;
  final double price;
  final int stockQuantity;
  final String status; // 'AVAILABLE' | 'UNAVAILABLE'

  const TicketModel({
    this.ticketId,
    required this.destinationId,
    required this.ticketName,
    this.description,
    required this.price,
    this.stockQuantity = 1000,
    this.status = 'AVAILABLE',
  });

  bool get isAvailable => status.toUpperCase() == 'AVAILABLE' && stockQuantity > 0;

  factory TicketModel.fromMap(Map<String, dynamic> map) {
    return TicketModel(
      ticketId: map['TicketID'] as int?,
      destinationId: (map['DestinationID'] as num).toInt(),
      ticketName: (map['TicketName'] ?? '') as String,
      description: map['Description'] as String?,
      price: (map['Price'] as num?)?.toDouble() ?? 0.0,
      stockQuantity: (map['StockQuantity'] as num?)?.toInt() ?? 0,
      status: (map['Status'] ?? 'AVAILABLE') as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (ticketId != null) 'TicketID': ticketId,
      'DestinationID': destinationId,
      'TicketName': ticketName,
      'Description': description,
      'Price': price,
      'StockQuantity': stockQuantity,
      'Status': status,
    };
  }
}
