class FavoriteModel {
  final int? favoriteId;
  final int userId;
  final int destinationId;
  final String createdAt;

  const FavoriteModel({
    this.favoriteId,
    required this.userId,
    required this.destinationId,
    required this.createdAt,
  });

  factory FavoriteModel.fromMap(Map<String, dynamic> map) {
    return FavoriteModel(
      favoriteId: map['FavoriteID'] as int?,
      userId: (map['UserID'] as num).toInt(),
      destinationId: (map['DestinationID'] as num).toInt(),
      createdAt: (map['CreatedAt'] ?? '') as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (favoriteId != null) 'FavoriteID': favoriteId,
      'UserID': userId,
      'DestinationID': destinationId,
      'CreatedAt': createdAt,
    };
  }
}
