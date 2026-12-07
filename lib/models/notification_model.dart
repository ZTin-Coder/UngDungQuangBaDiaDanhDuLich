class NotificationModel {
  final int? notificationId;
  final int userId;
  final int? relatedDestinationId;
  final String title;
  final String content;
  final int isRead; // 0 | 1
  final String createdAt;

  // Extended columns for UI15
  final String category; // 'tour' | 'promo' | 'system'
  final String labelTag;
  final int? relatedOrderId;
  final String? ticketCode;
  final String? seatInfo;
  final String? voucherCode;
  final int rewardPoints;
  final String timeGroup; // 'today' | 'yesterday' | 'earlier'

  const NotificationModel({
    this.notificationId,
    required this.userId,
    this.relatedDestinationId,
    required this.title,
    required this.content,
    this.isRead = 0,
    required this.createdAt,
    this.category = 'tour',
    this.labelTag = 'Hành trình',
    this.relatedOrderId,
    this.ticketCode,
    this.seatInfo,
    this.voucherCode,
    this.rewardPoints = 0,
    this.timeGroup = 'today',
  });

  bool get unread => isRead == 0;

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      notificationId: map['NotificationID'] as int?,
      userId: (map['UserID'] as num).toInt(),
      relatedDestinationId: map['RelatedDestinationID'] as int?,
      title: (map['Title'] ?? '') as String,
      content: (map['Content'] ?? '') as String,
      isRead: (map['IsRead'] as num?)?.toInt() ?? 0,
      createdAt: (map['CreatedAt'] ?? '') as String,
      category: (map['Category'] ?? 'tour') as String,
      labelTag: (map['LabelTag'] ?? 'Hành trình') as String,
      relatedOrderId: map['RelatedOrderID'] as int?,
      ticketCode: map['TicketCode'] as String?,
      seatInfo: map['SeatInfo'] as String?,
      voucherCode: map['VoucherCode'] as String?,
      rewardPoints: (map['RewardPoints'] as num?)?.toInt() ?? 0,
      timeGroup: (map['TimeGroup'] ?? 'today') as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (notificationId != null) 'NotificationID': notificationId,
      'UserID': userId,
      'RelatedDestinationID': relatedDestinationId,
      'Title': title,
      'Content': content,
      'IsRead': isRead,
      'CreatedAt': createdAt,
      'Category': category,
      'LabelTag': labelTag,
      'RelatedOrderID': relatedOrderId,
      'TicketCode': ticketCode,
      'SeatInfo': seatInfo,
      'VoucherCode': voucherCode,
      'RewardPoints': rewardPoints,
      'TimeGroup': timeGroup,
    };
  }
}
