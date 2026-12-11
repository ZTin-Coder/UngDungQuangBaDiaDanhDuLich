class ReviewModel {
  final int? reviewId;
  final int destinationId;
  final int userId;
  final int rating; // 1..5
  final String comment;
  final String? imagePath; // Danh sách URL cách nhau dấu phẩy
  final String? visitDate;
  final String status; // 'PENDING' | 'VISIBLE' | 'HIDDEN'
  final String? moderationNote;
  final String createdAt;
  final String updatedAt;

  // Extended columns for UI5 & UI16
  final int? orderId;
  final double sceneryRating;
  final double serviceRating;
  final double foodRating;
  final double safetyRating;
  final String tripType; // 'Gia đình' | 'Cặp đôi' | 'Đi một mình'
  final String reviewerLocation;
  final String badgeTag;
  final int helpfulCount;
  final int replyCount;
  final String? replyContent;
  final int isRewarded;

  // Joined user fields
  final String? userFullName;
  final String? userAvatar;
  final String? destinationName;

  const ReviewModel({
    this.reviewId,
    required this.destinationId,
    required this.userId,
    required this.rating,
    required this.comment,
    this.imagePath,
    this.visitDate,
    this.status = 'VISIBLE',
    this.moderationNote,
    required this.createdAt,
    required this.updatedAt,
    this.orderId,
    this.sceneryRating = 5.0,
    this.serviceRating = 5.0,
    this.foodRating = 5.0,
    this.safetyRating = 5.0,
    this.tripType = 'Cặp đôi',
    this.reviewerLocation = 'Hà Nội',
    this.badgeTag = 'Hành trình 3N2Đ',
    this.helpfulCount = 0,
    this.replyCount = 0,
    this.replyContent,
    this.isRewarded = 0,
    this.userFullName,
    this.userAvatar,
    this.destinationName,
  });

  List<String> get imageList {
    if (imagePath == null || imagePath!.trim().isEmpty) return [];
    return imagePath!
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  factory ReviewModel.fromMap(Map<String, dynamic> map) {
    return ReviewModel(
      reviewId: map['ReviewID'] as int?,
      destinationId: (map['DestinationID'] as num).toInt(),
      userId: (map['UserID'] as num).toInt(),
      rating: (map['Rating'] as num?)?.toInt() ?? 5,
      comment: (map['Comment'] ?? '') as String,
      imagePath: map['ImagePath'] as String?,
      visitDate: map['VisitDate'] as String?,
      status: (map['Status'] ?? 'VISIBLE') as String,
      moderationNote: map['ModerationNote'] as String?,
      createdAt: (map['CreatedAt'] ?? '') as String,
      updatedAt: (map['UpdatedAt'] ?? '') as String,
      orderId: map['OrderID'] as int?,
      sceneryRating: (map['SceneryRating'] as num?)?.toDouble() ?? 5.0,
      serviceRating: (map['ServiceRating'] as num?)?.toDouble() ?? 5.0,
      foodRating: (map['FoodRating'] as num?)?.toDouble() ?? 5.0,
      safetyRating: (map['SafetyRating'] as num?)?.toDouble() ?? 5.0,
      tripType: (map['TripType'] ?? 'Cặp đôi') as String,
      reviewerLocation: (map['ReviewerLocation'] ?? 'Hà Nội') as String,
      badgeTag: (map['BadgeTag'] ?? 'Hành trình 3N2Đ') as String,
      helpfulCount: (map['HelpfulCount'] as num?)?.toInt() ?? 0,
      replyCount: (map['ReplyCount'] as num?)?.toInt() ?? 0,
      replyContent: map['ReplyContent'] as String?,
      isRewarded: (map['IsRewarded'] as num?)?.toInt() ?? 0,
      userFullName: map['UserFullName'] as String?,
      userAvatar: map['UserAvatar'] as String?,
      destinationName: map['DestinationName'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (reviewId != null) 'ReviewID': reviewId,
      'DestinationID': destinationId,
      'UserID': userId,
      'Rating': rating,
      'Comment': comment,
      'ImagePath': imagePath,
      'VisitDate': visitDate,
      'Status': status,
      'ModerationNote': moderationNote,
      'CreatedAt': createdAt,
      'UpdatedAt': updatedAt,
      'OrderID': orderId,
      'SceneryRating': sceneryRating,
      'ServiceRating': serviceRating,
      'FoodRating': foodRating,
      'SafetyRating': safetyRating,
      'TripType': tripType,
      'ReviewerLocation': reviewerLocation,
      'BadgeTag': badgeTag,
      'HelpfulCount': helpfulCount,
      'ReplyCount': replyCount,
      'ReplyContent': replyContent,
      'IsRewarded': isRewarded,
    };
  }
}
