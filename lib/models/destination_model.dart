class DestinationModel {
  final int? destinationId;
  final int provinceId;
  final int categoryId;
  final String name;
  final String summary;
  final String description;
  final String address;
  final String? openingHours;
  final String? ticketPriceInfo;
  final double? latitude;
  final double? longitude;
  final double avgRating;
  final int reviewCount;
  final int isFeatured; // 0 | 1
  final String status; // 'PUBLISHED' | 'HIDDEN'
  final String createdAt;
  final String updatedAt;

  // Extended columns for UI3, UI4, UI6, UI12, UI17
  final String tourCode;
  final double basePrice;
  final String duration;
  final int isUnesco;
  final String badges;
  final String highlights;
  final String travelStyles;
  final int maxCapacity;
  final int bookedCount;
  final String guideName;
  final String managerName;
  final String managerEmail;
  final String? discountProposal;
  final double? originalPrice;
  final int isDraft;
  final String? coverImagePath;
  final String? provinceName;
  final String? region;
  final String? categoryName;

  const DestinationModel({
    this.destinationId,
    required this.provinceId,
    required this.categoryId,
    required this.name,
    required this.summary,
    required this.description,
    required this.address,
    this.openingHours,
    this.ticketPriceInfo,
    this.latitude,
    this.longitude,
    this.avgRating = 5.0,
    this.reviewCount = 0,
    this.isFeatured = 0,
    this.status = 'PUBLISHED',
    required this.createdAt,
    required this.updatedAt,
    this.tourCode = 'VDK-HL01',
    this.basePrice = 1450000,
    this.duration = '3 ngày 2 đêm',
    this.isUnesco = 1,
    this.badges = 'Di sản UNESCO,Cảnh quan 5 sao',
    this.highlights = 'Chèo Kayak Hang Luồn,Du thuyền 5 Sao,Câu mực đêm,Làng chài Cửa Vạn',
    this.travelStyles = 'Thiên nhiên hoang sơ,Nghỉ dưỡng sang trọng',
    this.maxCapacity = 20,
    this.bookedCount = 0,
    this.guideName = 'Quân HDV',
    this.managerName = 'Vũ Khánh An',
    this.managerEmail = 'khanhan.vu@vietduky.vn',
    this.discountProposal,
    this.originalPrice,
    this.isDraft = 0,
    this.coverImagePath,
    this.provinceName,
    this.region,
    this.categoryName,
  });

  List<String> get highlightList =>
      highlights.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

  List<String> get badgeList =>
      badges.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

  int get remainingSeats => (maxCapacity - bookedCount).clamp(0, maxCapacity);
  bool get isSoldOut => remainingSeats <= 0;
  double get occupancyRatio =>
      maxCapacity > 0 ? (bookedCount / maxCapacity).clamp(0.0, 1.0) : 0.0;

  factory DestinationModel.fromMap(Map<String, dynamic> map) {
    return DestinationModel(
      destinationId: map['DestinationID'] as int?,
      provinceId: (map['ProvinceID'] as num?)?.toInt() ?? 1,
      categoryId: (map['CategoryID'] as num?)?.toInt() ?? 1,
      name: (map['Name'] ?? '') as String,
      summary: (map['Summary'] ?? '') as String,
      description: (map['Description'] ?? '') as String,
      address: (map['Address'] ?? '') as String,
      openingHours: map['OpeningHours'] as String?,
      ticketPriceInfo: map['TicketPriceInfo'] as String?,
      latitude: (map['Latitude'] as num?)?.toDouble(),
      longitude: (map['Longitude'] as num?)?.toDouble(),
      avgRating: (map['AvgRating'] as num?)?.toDouble() ?? 5.0,
      reviewCount: (map['ReviewCount'] as num?)?.toInt() ?? 0,
      isFeatured: (map['IsFeatured'] as num?)?.toInt() ?? 0,
      status: (map['Status'] ?? 'PUBLISHED') as String,
      createdAt: (map['CreatedAt'] ?? '') as String,
      updatedAt: (map['UpdatedAt'] ?? '') as String,
      tourCode: (map['TourCode'] ?? 'VDK-HL01') as String,
      basePrice: (map['BasePrice'] as num?)?.toDouble() ?? 1450000.0,
      duration: (map['Duration'] ?? '3 ngày 2 đêm') as String,
      isUnesco: (map['IsUnesco'] as num?)?.toInt() ?? 1,
      badges: (map['Badges'] ?? 'Di sản UNESCO') as String,
      highlights: (map['Highlights'] ?? '') as String,
      travelStyles: (map['TravelStyles'] ?? '') as String,
      maxCapacity: (map['MaxCapacity'] as num?)?.toInt() ?? 20,
      bookedCount: (map['BookedCount'] as num?)?.toInt() ?? 0,
      guideName: (map['GuideName'] ?? 'Quân HDV') as String,
      managerName: (map['ManagerName'] ?? 'Vũ Khánh An') as String,
      managerEmail: (map['ManagerEmail'] ?? 'khanhan.vu@vietduky.vn') as String,
      discountProposal: map['DiscountProposal'] as String?,
      originalPrice: (map['OriginalPrice'] as num?)?.toDouble(),
      isDraft: (map['IsDraft'] as num?)?.toInt() ?? 0,
      coverImagePath: map['CoverImagePath'] as String?,
      provinceName: map['ProvinceName'] as String?,
      region: map['Region'] as String?,
      categoryName: map['CategoryName'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (destinationId != null) 'DestinationID': destinationId,
      'ProvinceID': provinceId,
      'CategoryID': categoryId,
      'Name': name,
      'Summary': summary,
      'Description': description,
      'Address': address,
      'OpeningHours': openingHours,
      'TicketPriceInfo': ticketPriceInfo,
      'Latitude': latitude,
      'Longitude': longitude,
      'AvgRating': avgRating,
      'ReviewCount': reviewCount,
      'IsFeatured': isFeatured,
      'Status': status,
      'CreatedAt': createdAt,
      'UpdatedAt': updatedAt,
      'TourCode': tourCode,
      'BasePrice': basePrice,
      'Duration': duration,
      'IsUnesco': isUnesco,
      'Badges': badges,
      'Highlights': highlights,
      'TravelStyles': travelStyles,
      'MaxCapacity': maxCapacity,
      'BookedCount': bookedCount,
      'GuideName': guideName,
      'ManagerName': managerName,
      'ManagerEmail': managerEmail,
      'DiscountProposal': discountProposal,
      'OriginalPrice': originalPrice,
      'IsDraft': isDraft,
      'CoverImagePath': coverImagePath,
    };
  }

  DestinationModel copyWith({
    int? destinationId,
    int? provinceId,
    int? categoryId,
    String? name,
    String? summary,
    String? description,
    String? address,
    String? openingHours,
    String? ticketPriceInfo,
    double? latitude,
    double? longitude,
    double? avgRating,
    int? reviewCount,
    int? isFeatured,
    String? status,
    String? createdAt,
    String? updatedAt,
    String? tourCode,
    double? basePrice,
    String? duration,
    int? isUnesco,
    String? badges,
    String? highlights,
    String? travelStyles,
    int? maxCapacity,
    int? bookedCount,
    String? guideName,
    String? managerName,
    String? managerEmail,
    String? discountProposal,
    double? originalPrice,
    int? isDraft,
    String? coverImagePath,
    String? provinceName,
    String? region,
    String? categoryName,
  }) {
    return DestinationModel(
      destinationId: destinationId ?? this.destinationId,
      provinceId: provinceId ?? this.provinceId,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      summary: summary ?? this.summary,
      description: description ?? this.description,
      address: address ?? this.address,
      openingHours: openingHours ?? this.openingHours,
      ticketPriceInfo: ticketPriceInfo ?? this.ticketPriceInfo,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      avgRating: avgRating ?? this.avgRating,
      reviewCount: reviewCount ?? this.reviewCount,
      isFeatured: isFeatured ?? this.isFeatured,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      tourCode: tourCode ?? this.tourCode,
      basePrice: basePrice ?? this.basePrice,
      duration: duration ?? this.duration,
      isUnesco: isUnesco ?? this.isUnesco,
      badges: badges ?? this.badges,
      highlights: highlights ?? this.highlights,
      travelStyles: travelStyles ?? this.travelStyles,
      maxCapacity: maxCapacity ?? this.maxCapacity,
      bookedCount: bookedCount ?? this.bookedCount,
      guideName: guideName ?? this.guideName,
      managerName: managerName ?? this.managerName,
      managerEmail: managerEmail ?? this.managerEmail,
      discountProposal: discountProposal ?? this.discountProposal,
      originalPrice: originalPrice ?? this.originalPrice,
      isDraft: isDraft ?? this.isDraft,
      coverImagePath: coverImagePath ?? this.coverImagePath,
      provinceName: provinceName ?? this.provinceName,
      region: region ?? this.region,
      categoryName: categoryName ?? this.categoryName,
    );
  }
}
