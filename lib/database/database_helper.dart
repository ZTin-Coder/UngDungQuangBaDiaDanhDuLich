import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import 'package:viet_du_ky/models/category_model.dart';
import 'package:viet_du_ky/models/destination_image_model.dart';
import 'package:viet_du_ky/models/destination_model.dart';
import 'package:viet_du_ky/models/notification_model.dart';
import 'package:viet_du_ky/models/order_detail_model.dart';
import 'package:viet_du_ky/models/order_model.dart';
import 'package:viet_du_ky/models/payment_model.dart';
import 'package:viet_du_ky/models/province_model.dart';
import 'package:viet_du_ky/models/review_model.dart';
import 'package:viet_du_ky/models/ticket_model.dart';
import 'package:viet_du_ky/models/user_model.dart';
import 'package:viet_du_ky/services/api_service.dart';
import 'package:viet_du_ky/utils/app_constants.dart';
import 'package:viet_du_ky/utils/constants.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();
  late final Future<Database> _database = _openDatabase();
  static final String _seedDate = DateTime(2026, 11, 1).toIso8601String();

  final List<UserModel> _users = [
    const UserModel(
      userId: 1,
      email: 'tin@gmail.com',
      passwordHash: 'hash_123',
      fullName: 'Trần Văn Tín',
      phone: '0900000001',
      role: 'ADMIN',
      status: 'ACTIVE',
      createdAt: '2026-01-01T00:00:00',
      updatedAt: '2026-01-01T00:00:00',
      userCode: '#ADM-001',
      title: 'Điều phối viên di sản',
      memberTier: 'TINH HOA',
      subRole: 'TOUR_MANAGER',
    ),
    const UserModel(
      userId: 2,
      email: 'thinh@gmail.com',
      passwordHash: 'hash_123',
      fullName: 'Nguyễn Gia Thịnh',
      phone: '0988123410',
      role: 'TRAVELER',
      status: 'ACTIVE',
      createdAt: '2026-01-01T00:00:00',
      updatedAt: '2026-01-01T00:00:00',
      userCode: '#VDK-001',
      rewardPoints: 1250,
    ),
  ];

  final List<CategoryModel> _categories = const [
    CategoryModel(categoryId: 1, name: 'Vịnh đảo'),
    CategoryModel(categoryId: 2, name: 'Núi & Đèo'),
    CategoryModel(categoryId: 3, name: 'Ẩm thực phố'),
    CategoryModel(categoryId: 4, name: 'Sinh thái'),
    CategoryModel(categoryId: 5, name: 'Di sản UNESCO'),
  ];

  final List<ProvinceModel> _provinces = const [
    ProvinceModel(provinceId: 1, name: 'Quảng Ninh', region: 'BAC'),
    ProvinceModel(provinceId: 2, name: 'Ninh Bình', region: 'BAC'),
    ProvinceModel(provinceId: 3, name: 'Đà Nẵng', region: 'TRUNG'),
    ProvinceModel(provinceId: 4, name: 'Lâm Đồng', region: 'NAM'),
  ];

  final List<DestinationModel> _destinations = [
    DestinationModel(
      destinationId: 1,
      provinceId: 1,
      categoryId: 1,
      name: 'Vịnh Hạ Long',
      summary: 'Hạ Long Serenity Cruises 3N2Đ',
      description:
          'Khám phá di sản thiên nhiên thế giới trên du thuyền, chèo kayak và thăm các làng chài.',
      address: 'Vịnh Hạ Long, Quảng Ninh',
      latitude: 20.9101,
      longitude: 107.1839,
      avgRating: 4.9,
      reviewCount: 328,
      isFeatured: 1,
      createdAt: _seedDate,
      updatedAt: _seedDate,
      tourCode: 'VDK-HL01',
      basePrice: 3850000,
      duration: '3 ngày 2 đêm',
      maxCapacity: 20,
      bookedCount: 14,
      coverImagePath: AppConstants.haLongCardUrl,
      provinceName: 'Quảng Ninh',
      region: 'BAC',
      categoryName: 'Vịnh đảo',
    ),
    DestinationModel(
      destinationId: 2,
      provinceId: 2,
      categoryId: 5,
      name: 'Tràng An Bái Đính',
      summary: 'Non nước cố đô Hoa Lư',
      description:
          'Du ngoạn quần thể danh thắng Tràng An, khám phá hang động và di tích cố đô.',
      address: 'Tràng An, Ninh Bình',
      latitude: 20.2539,
      longitude: 105.9019,
      avgRating: 4.8,
      reviewCount: 214,
      isFeatured: 1,
      createdAt: _seedDate,
      updatedAt: _seedDate,
      tourCode: 'VDK-TA02',
      basePrice: 2250000,
      duration: '2 ngày 1 đêm',
      maxCapacity: 24,
      bookedCount: 9,
      isUnesco: 1,
      coverImagePath: AppConstants.trangAnCardUrl,
      provinceName: 'Ninh Bình',
      region: 'BAC',
      categoryName: 'Di sản UNESCO',
    ),
    DestinationModel(
      destinationId: 3,
      provinceId: 3,
      categoryId: 3,
      name: 'Phố cổ Hội An',
      summary: 'Sắc màu di sản miền Trung',
      description:
          'Tản bộ phố cổ, trải nghiệm ẩm thực địa phương và ngắm đèn lồng bên sông Hoài.',
      address: 'Phường Minh An, Hội An, Đà Nẵng',
      latitude: 15.8801,
      longitude: 108.338,
      avgRating: 4.7,
      reviewCount: 179,
      isFeatured: 0,
      createdAt: _seedDate,
      updatedAt: _seedDate,
      tourCode: 'VDK-HA03',
      basePrice: 2900000,
      duration: '3 ngày 2 đêm',
      maxCapacity: 18,
      bookedCount: 8,
      isUnesco: 1,
      coverImagePath: AppConstants.hoiAnCardUrl,
      provinceName: 'Đà Nẵng',
      region: 'TRUNG',
      categoryName: 'Ẩm thực phố',
    ),
    DestinationModel(
      destinationId: 4,
      provinceId: 4,
      categoryId: 2,
      name: 'Săn mây Đà Lạt',
      summary: 'Rừng thông và bình minh cao nguyên',
      description:
          'Trải nghiệm đồi chè, rừng thông và ngắm bình minh trên cao nguyên Lâm Viên.',
      address: 'Đà Lạt, Lâm Đồng',
      latitude: 11.9404,
      longitude: 108.4583,
      avgRating: 4.8,
      reviewCount: 96,
      isFeatured: 0,
      createdAt: _seedDate,
      updatedAt: _seedDate,
      tourCode: 'VDK-DL04',
      basePrice: 3150000,
      duration: '3 ngày 2 đêm',
      maxCapacity: 16,
      bookedCount: 5,
      isUnesco: 0,
      coverImagePath: AppConstants.fansipanCardUrl,
      provinceName: 'Lâm Đồng',
      region: 'NAM',
      categoryName: 'Núi & Đèo',
    ),
  ];

  final List<OrderModel> _orders = [
    const OrderModel(
      orderId: 1,
      userId: 2,
      totalAmount: 3850000,
      bookingDate: '20/12/2026',
      status: 'PAID',
      createdAt: '2026-11-15T10:00:00',
      updatedAt: '2026-11-15T10:00:00',
      orderCode: '#BK-9024',
      destinationId: 1,
      adultCount: 2,
      childCount: 0,
      contactName: 'Lê Nguyễn Hà Phương',
      contactPhone: '0988123410',
      contactEmail: 'phuong.traveler@vietduky.vn',
      destinationName: 'Vịnh Hạ Long',
      destinationImage: AppConstants.haLongCardUrl,
      destinationDuration: '3 ngày 2 đêm',
      provinceName: 'Quảng Ninh',
      paymentMethod: 'VNPAY',
      transactionId: '#VNP-9024',
      memberTier: 'VÀNG',
      guideName: 'Quân HDV',
    ),
  ];

  final List<ReviewModel> _reviews = [
    ReviewModel(
      reviewId: 1,
      destinationId: 1,
      userId: 2,
      rating: 5,
      comment: 'Cảnh đẹp, hướng dẫn viên nhiệt tình. Chuyến đi rất đáng nhớ!',
      createdAt: _seedDate,
      updatedAt: _seedDate,
      sceneryRating: 5,
      serviceRating: 5,
      foodRating: 4,
      safetyRating: 5,
      userFullName: 'Lê Nguyễn Hà Phương',
      userAvatar: AppConstants.profileMainAvatarUrl,
      destinationName: 'Vịnh Hạ Long',
      helpfulCount: 12,
    ),
    ReviewModel(
      reviewId: 2,
      destinationId: 2,
      userId: 2,
      rating: 5,
      comment: 'Tràng An yên bình, cảnh núi non và hang động rất tuyệt.',
      createdAt: _seedDate,
      updatedAt: _seedDate,
      userFullName: 'Lê Nguyễn Hà Phương',
      destinationName: 'Tràng An Bái Đính',
    ),
  ];

  final List<NotificationModel> _notifications = [
    NotificationModel(
      notificationId: 1,
      userId: 2,
      relatedDestinationId: 1,
      title: 'Vé điện tử đã sẵn sàng',
      content: 'Đơn #BK-9024 của bạn đã được xác nhận.',
      createdAt: _seedDate,
      category: 'tour',
      labelTag: 'Hành trình',
      relatedOrderId: 1,
      ticketCode: 'VDK-HL-9024',
    ),
    NotificationModel(
      notificationId: 2,
      userId: 2,
      title: 'Ưu đãi dành cho bạn',
      content: 'Sử dụng mã VIETDUKY20 cho chuyến đi tiếp theo.',
      isRead: 1,
      createdAt: _seedDate,
      category: 'promo',
      labelTag: 'Ưu đãi',
      voucherCode: 'VIETDUKY20',
    ),
  ];

  final Map<int, Set<int>> _favorites = {
    2: {2, 3},
  };
  final Map<int, List<DestinationImageModel>> _images = {
    1: [
      DestinationImageModel(
        imageId: 1,
        destinationId: 1,
        imagePath: AppConstants.haLongHeroUrl,
        sortOrder: 0,
      ),
      DestinationImageModel(
        imageId: 2,
        destinationId: 1,
        imagePath: AppConstants.haLongThumb1Url,
        sortOrder: 1,
      ),
    ],
  };
  final Map<int, List<TicketModel>> _tickets = {
    1: const [
      TicketModel(
        ticketId: 1,
        destinationId: 1,
        ticketName: 'Vé người lớn',
        price: 3850000,
        stockQuantity: 6,
      ),
      TicketModel(
        ticketId: 2,
        destinationId: 1,
        ticketName: 'Vé trẻ em',
        price: 2500000,
        stockQuantity: 6,
      ),
    ],
  };
  final List<Map<String, dynamic>> _activityLogs = [
    {
      'Action': 'Khởi tạo chế độ demo',
      'Detail': 'Dữ liệu mẫu trong bộ nhớ thiết bị.',
    },
  ];

  Future<Database> get database => _database;

  Future<Database> _openDatabase() async {
    final databasePath = path.join(
      await getDatabasesPath(),
      AppConstants.dbName,
    );
    final database = await openDatabase(
      databasePath,
      version: AppConstants.dbVersion,
      onCreate: (db, _) => _createUsersTable(db),
      onUpgrade: (db, _, __) => _createUsersTable(db),
    );
    await _createUsersTable(database);

    var users = await database.query('Users');
    if (users.isEmpty) {
      final batch = database.batch();
      for (final user in _users) {
        batch.insert(
          'Users',
          user.toMap(),
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
      await batch.commit(noResult: true);
      users = await database.query('Users');
    }

    _users
      ..clear()
      ..addAll(users.map(UserModel.fromMap));
    return database;
  }

  Future<void> _createUsersTable(Database database) async {
    await database.execute('''
      CREATE TABLE IF NOT EXISTS Users (
        UserID INTEGER PRIMARY KEY AUTOINCREMENT,
        Email TEXT NOT NULL COLLATE NOCASE UNIQUE,
        PasswordHash TEXT NOT NULL,
        FullName TEXT NOT NULL,
        Phone TEXT,
        AvatarPath TEXT,
        Role TEXT NOT NULL,
        Status TEXT NOT NULL,
        CreatedAt TEXT NOT NULL,
        UpdatedAt TEXT NOT NULL,
        UserCode TEXT NOT NULL,
        Title TEXT NOT NULL,
        MemberTier TEXT NOT NULL,
        RewardPoints INTEGER NOT NULL,
        WalletBalance REAL NOT NULL,
        SubRole TEXT NOT NULL
      )
    ''');
  }

  static String hashPassword(String value) =>
      sha256.convert(utf8.encode(value)).toString();

  static String normalizePhone(String value) {
    var normalized = value.trim().replaceAll(RegExp(r'[\s().-]'), '');
    if (normalized.startsWith('+84')) {
      normalized = '0${normalized.substring(3)}';
    } else if (normalized.startsWith('84')) {
      normalized = '0${normalized.substring(2)}';
    }
    return normalized;
  }

  Future<List<CategoryModel>> getCategories() async =>
      List.unmodifiable(_categories);

  Future<List<ProvinceModel>> getProvinces() async =>
      List.unmodifiable(_provinces);

  Future<List<DestinationModel>> getDestinations({
    String? keyword,
    String? region,
    bool onlyUnesco = false,
    bool includeHidden = false,
    double? maxPrice,
    String? duration,
    List<String>? travelStyles,
    int? categoryId,
  }) async {
    final destinations = AppConfig.useLocalDemoData
        ? _destinations
        : await _fetchRemoteDestinations();
    final normalizedKeyword = keyword?.trim().toLowerCase() ?? '';
    final normalizedRegion = region?.trim().toUpperCase();
    return destinations.where((destination) {
      if (!includeHidden &&
          (destination.status != 'PUBLISHED' || destination.isDraft == 1)) {
        return false;
      }
      if (onlyUnesco && destination.isUnesco != 1) return false;
      if (normalizedRegion != null &&
          normalizedRegion.isNotEmpty &&
          normalizedRegion != 'ALL' &&
          destination.region?.toUpperCase() != normalizedRegion) {
        return false;
      }
      if (categoryId != null && destination.categoryId != categoryId) {
        return false;
      }
      if (maxPrice != null && destination.basePrice > maxPrice) return false;
      if (duration != null &&
          duration.isNotEmpty &&
          !destination.duration
              .toLowerCase()
              .contains(duration.toLowerCase())) {
        return false;
      }
      if (travelStyles != null &&
          travelStyles.any(
            (style) => !destination.travelStyles
                .toLowerCase()
                .contains(style.toLowerCase()),
          )) {
        return false;
      }
      if (normalizedKeyword.isNotEmpty) {
        final searchText =
            '${destination.name} ${destination.summary} ${destination.address}'
                .toLowerCase();
        if (!searchText.contains(normalizedKeyword)) return false;
      }
      return true;
    }).map((destination) =>
        includeHidden ? destination : _withPublicReviewStats(destination))
        .toList(growable: false);
  }

  DestinationModel _withPublicReviewStats(DestinationModel destination) {
    final visible = _reviews.where((review) =>
        review.destinationId == destination.destinationId &&
        review.status == 'VISIBLE').toList();
    final total = visible.fold<int>(0, (sum, review) => sum + review.rating);
    return destination.copyWith(
      reviewCount: visible.length,
      avgRating: visible.isEmpty ? 0.0 : total / visible.length,
    );
  }

  Future<DestinationModel?> getDestinationById(int destinationId) async {
    if (!AppConfig.useLocalDemoData) {
      try {
        final response = await ApiService.instance.getJson(
          '${AppEndpoints.landmarks}/$destinationId',
        );
        if (response is! Map<String, dynamic>) {
          throw const FormatException(
            'Landmark API response must contain a JSON object.',
          );
        }
        return _withPublicReviewStats(_destinationFromApi(response));
      } on ApiException catch (error) {
        if (error.statusCode == 404) return null;
        rethrow;
      }
    }

    for (final destination in _destinations) {
      if (destination.destinationId == destinationId) {
        return _withPublicReviewStats(destination);
      }
    }
    return null;
  }

  Future<List<DestinationImageModel>> getDestinationImages(
    int destinationId,
  ) async {
    if (!AppConfig.useLocalDemoData) {
      final destination = await getDestinationById(destinationId);
      final imagePath = destination?.coverImagePath;
      if (imagePath == null || imagePath.isEmpty) return const [];
      return [
        DestinationImageModel(
          destinationId: destinationId,
          imagePath: imagePath,
        ),
      ];
    }
    return List.unmodifiable(_images[destinationId] ?? const []);
  }

  Future<List<TicketModel>> getTicketsForDestination(
    int destinationId,
  ) async {
    final tickets = _tickets[destinationId];
    if (tickets != null) return List.unmodifiable(tickets);
    final destination = await getDestinationById(destinationId);
    if (destination == null) return const [];
    return [
      TicketModel(
        ticketId: destinationId * 10 + 1,
        destinationId: destinationId,
        ticketName: 'Vé người lớn',
        price: destination.basePrice,
      ),
      TicketModel(
        ticketId: destinationId * 10 + 2,
        destinationId: destinationId,
        ticketName: 'Vé trẻ em',
        price: (destination.basePrice * 0.65).roundToDouble(),
      ),
    ];
  }

  Future<int> insertDestinationWithMedia({
    required DestinationModel destination,
    required List<String> galleryPaths,
  }) async {
    if (!AppConfig.useLocalDemoData) {
      final response = await ApiService.instance.postJson(
        AppEndpoints.landmarks,
        body: destination.toMap(),
      );
      if (response is! Map<String, dynamic>) {
        throw const FormatException(
          'Landmark API response must contain a JSON object.',
        );
      }
      final created = _destinationFromApi(response);
      final id = created.destinationId;
      if (id == null) {
        throw const FormatException(
          'Landmark API response did not contain an ID.',
        );
      }
      return id;
    }

    final id = _nextId(_destinations.map((item) => item.destinationId));
    _destinations.add(destination.copyWith(destinationId: id));
    _images[id] = [
      for (var index = 0; index < galleryPaths.length; index++)
        DestinationImageModel(
          destinationId: id,
          imagePath: galleryPaths[index],
          sortOrder: index,
        ),
    ];
    _activityLogs.insert(0, {
      'Action': 'Tạo điểm đến',
      'Detail': destination.name,
    });
    return id;
  }

  Future<void> updateDestination(DestinationModel destination) async {
    final id = destination.destinationId;
    if (id == null) throw ArgumentError('Destination must have an ID.');
    if (!AppConfig.useLocalDemoData) {
      await ApiService.instance.putJson(
        '${AppEndpoints.landmarks}/$id',
        body: destination.toMap(),
      );
      return;
    }

    final index = _destinations.indexWhere((item) => item.destinationId == id);
    if (index < 0) throw StateError('Destination $id does not exist.');
    _destinations[index] = destination;
  }

  Future<void> deleteDestination(int destinationId) async {
    if (!AppConfig.useLocalDemoData) {
      await ApiService.instance.deleteJson(
        '${AppEndpoints.landmarks}/$destinationId',
      );
      return;
    }

    final index = _destinations.indexWhere(
      (item) => item.destinationId == destinationId,
    );
    if (index < 0)
      throw StateError('Destination $destinationId does not exist.');
    _destinations.removeAt(index);
    _images.remove(destinationId);
    _tickets.remove(destinationId);
    for (final favorites in _favorites.values) {
      favorites.remove(destinationId);
    }
  }

  Future<UserModel?> getUserById(int userId) async {
    await database;
    for (final user in _users) {
      if (user.userId == userId) return user;
    }
    return null;
  }

  Future<UserModel?> getUserByIdentifier(String identifier) async {
    final normalized = identifier.trim().toLowerCase();
    final normalizedPhone = normalizePhone(identifier);
    await database;
    for (final user in _users) {
      if (user.email.toLowerCase() == normalized ||
          normalizePhone(user.phone ?? '') == normalizedPhone ||
          user.userCode.toLowerCase() == normalized) {
        return user;
      }
    }
    return null;
  }

  Future<bool> isEmailOrPhoneExists(
    String email,
    String phone, {
    int? excludingUserId,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final normalizedPhone = normalizePhone(phone);
    await database;
    return _users.any(
      (user) =>
          user.userId != excludingUserId &&
          (user.email.toLowerCase() == normalizedEmail ||
              normalizePhone(user.phone ?? '') == normalizedPhone),
    );
  }

  Future<int> insertUser(UserModel user) async {
    final db = await database;
    final normalizedUser = user.copyWith(
      email: user.email.trim().toLowerCase(),
      phone: user.phone == null ? null : normalizePhone(user.phone!),
    );
    if (await isEmailOrPhoneExists(
      normalizedUser.email,
      normalizedUser.phone ?? '',
    )) {
      throw StateError('Email or phone number is already registered.');
    }
    final values = normalizedUser.toMap()..remove('UserID');
    final id = await db.insert('Users', values);
    _users.add(normalizedUser.copyWith(userId: id));
    _activityLogs.insert(0, {
      'Action': 'Tạo tài khoản',
      'Detail': normalizedUser.email,
    });
    return id;
  }

  Future<void> updateUser(UserModel user) async {
    final db = await database;
    final id = user.userId;
    if (id == null) throw ArgumentError('User must have an ID.');
    final normalizedUser = user.copyWith(
      email: user.email.trim().toLowerCase(),
      phone: user.phone == null ? null : normalizePhone(user.phone!),
    );
    if (await isEmailOrPhoneExists(
      normalizedUser.email,
      normalizedUser.phone ?? '',
      excludingUserId: id,
    )) {
      throw StateError('Email or phone number is already registered.');
    }
    final values = normalizedUser.toMap()..remove('UserID');
    final rowsUpdated = await db.update(
      'Users',
      values,
      where: 'UserID = ?',
      whereArgs: [id],
    );
    if (rowsUpdated == 0) throw StateError('User $id does not exist.');
    final index = _users.indexWhere((item) => item.userId == id);
    if (index >= 0) _users[index] = normalizedUser;
  }

  Future<List<UserModel>> getAllStaffAndAdmins() async {
    await database;
    return _users
        .where((user) => user.role.toUpperCase() == 'ADMIN')
        .toList(growable: false);
  }

  Future<List<DestinationModel>> getFavoriteDestinations(int userId) async {
    final ids = _favorites[userId] ?? const <int>{};
    return _destinations
        .where((item) => ids.contains(item.destinationId))
        .map(_withPublicReviewStats)
        .toList(growable: false);
  }

  Future<bool> toggleFavorite(int userId, int destinationId) async {
    if (await getDestinationById(destinationId) == null) {
      throw StateError('Destination $destinationId does not exist.');
    }
    final favorites = _favorites.putIfAbsent(userId, () => <int>{});
    if (!favorites.add(destinationId)) {
      favorites.remove(destinationId);
      return false;
    }
    return true;
  }

  Future<Map<String, int>> getUserProfileStatistics(int userId) async {
    final userOrders = _orders.where((order) => order.userId == userId);
    final visited = userOrders
        .where((order) => order.status == 'COMPLETED')
        .map((order) => order.destinationId)
        .toSet();
    return {
      'provincesVisited': visited
          .map(
            (id) => _destinations
                .where((destination) => destination.destinationId == id)
                .map((destination) => destination.provinceId)
                .firstOrNull,
          )
          .whereType<int>()
          .toSet()
          .length,
      'tripsCount':
          userOrders.where((order) => order.status != 'CANCELLED').length,
      'reviewsCount':
          _reviews.where((review) => review.userId == userId).length,
      'activeOrdersCount': userOrders
          .where((order) => order.status == 'PENDING' || order.status == 'PAID')
          .length,
    };
  }

  Future<List<OrderModel>> getOrdersByUser(int userId) async => _orders
      .where((order) => order.userId == userId)
      .map(_withDestinationInfo)
      .toList(growable: false);

  Future<OrderModel> createOrderTransaction({
    required OrderModel order,
    required List<OrderDetailModel> details,
    required PaymentModel payment,
  }) async {
    final bookedDestination = await getDestinationById(order.destinationId);
    if (bookedDestination == null) {
      throw StateError('Destination ${order.destinationId} does not exist.');
    }
    final id = _nextId(_orders.map((item) => item.orderId));
    final createdOrder = _copyOrder(order, orderId: id);
    _orders.add(createdOrder);
    final destinationIndex = _destinations.indexWhere(
      (destination) => destination.destinationId == order.destinationId,
    );
    final updatedDestination = bookedDestination.copyWith(
      bookedCount: bookedDestination.bookedCount + order.totalGuests,
    );
    if (destinationIndex < 0) {
      _destinations.add(updatedDestination);
    } else {
      _destinations[destinationIndex] = updatedDestination;
    }
    _notifications.insert(
      0,
      NotificationModel(
        notificationId:
            _nextId(_notifications.map((item) => item.notificationId)),
        userId: order.userId,
        relatedDestinationId: order.destinationId,
        title: 'Đặt chỗ đã được ghi nhận',
        content: 'Đơn ${order.orderCode} đang được xử lý.',
        createdAt: DateTime.now().toIso8601String(),
        category: 'tour',
        labelTag: 'Hành trình',
        relatedOrderId: id,
      ),
    );
    _activityLogs.insert(0, {
      'Action': 'Tạo đơn đặt chỗ',
      'Detail': order.orderCode,
    });
    return _withDestinationInfo(createdOrder);
  }

  Future<List<OrderModel>> getAllOrdersForAdmin({
    String statusFilter = 'all',
    String searchQuery = '',
  }) async {
    final normalizedFilter = statusFilter.toLowerCase();
    final normalizedQuery = searchQuery.trim().toLowerCase();
    return _orders
        .where((order) {
          final matchesStatus = switch (normalizedFilter) {
            'pending' => order.status == 'PENDING',
            'paid' => order.status == 'PAID',
            'checkedin' => order.status == 'COMPLETED',
            'cancel' => order.status == 'CANCELLED',
            _ => true,
          };
          final destinationName = _destinations
                  .where((item) => item.destinationId == order.destinationId)
                  .map((item) => item.name)
                  .firstOrNull ??
              '';
          final matchesQuery = normalizedQuery.isEmpty ||
              '${order.orderCode} ${order.contactName} $destinationName'
                  .toLowerCase()
                  .contains(normalizedQuery);
          return matchesStatus && matchesQuery;
        })
        .map(_withDestinationInfo)
        .toList(growable: false);
  }

  Future<void> updateOrderStatusByAdmin({
    required int orderId,
    required String newStatus,
    String? newSubStatus,
    String? adminNote,
  }) async {
    final index = _orders.indexWhere((order) => order.orderId == orderId);
    if (index < 0) throw StateError('Order $orderId does not exist.');
    final order = _orders[index];
    _orders[index] = _copyOrder(
      order,
      status: newStatus,
      subStatus: newSubStatus,
      cancelReason: adminNote,
      updatedAt: DateTime.now().toIso8601String(),
    );
  }

  Future<Map<String, dynamic>> getAdminDashboardStats() async {
    final revenue = _orders
        .where((order) => order.status == 'PAID' || order.status == 'COMPLETED')
        .fold<double>(0, (total, order) => total + order.totalAmount);
    return {
      'totalRevenue': revenue,
      'totalOrders': _orders.length,
      'totalGuests': _orders.fold<int>(
        0,
        (total, order) => total + order.totalGuests,
      ),
      'pendingCount':
          _orders.where((order) => order.status == 'PENDING').length,
    };
  }

  Future<List<ReviewModel>> getAllReviewsForModeration() async =>
      List.unmodifiable(_reviews);

  Future<List<Map<String, dynamic>>> getActivityLogs() async =>
      List.unmodifiable(_activityLogs);

  Future<List<ReviewModel>> getReviewsForDestination(
    int destinationId, {
    String filter = 'Tất cả',
  }) async {
    final normalizedFilter = filter.toLowerCase();
    return _reviews.where((review) {
      if (review.destinationId != destinationId ||
          review.status.toUpperCase() != 'VISIBLE') {
        return false;
      }
      final rating = int.tryParse(normalizedFilter.replaceAll(
        RegExp(r'[^0-9]'),
        '',
      ));
      return rating == null || rating == review.rating;
    }).toList(growable: false);
  }

  Future<Set<int>> getReviewedDestinationIdsForUser(int userId) async =>
      _reviews
          .where((review) => review.userId == userId)
          .map((review) => review.destinationId)
          .toSet();

  Future<void> incrementReviewHelpful(int reviewId) async {
    final index = _reviews.indexWhere((review) => review.reviewId == reviewId);
    if (index < 0) throw StateError('Review $reviewId does not exist.');
    final old = _reviews[index];
    if (old.status != 'VISIBLE') {
      throw StateError('Đánh giá không còn hiển thị.');
    }
    _reviews[index] = _copyReview(old, helpfulCount: old.helpfulCount + 1);
  }

  Future<List<ReviewModel>> getReviewsForUser(int userId) async =>
      _reviews.where((review) => review.userId == userId).toList(growable: false);

  // Một đơn hoàn thành chỉ được đánh giá một lần, kể cả khi bài bị ẩn.
  Future<void> submitReviewTransaction(ReviewModel review) async {
    final user = _users.where((item) => item.userId == review.userId).firstOrNull;
    if (user == null || !user.isActive || user.isAdmin) {
      throw StateError('Chỉ lữ khách đang hoạt động mới được gửi đánh giá.');
    }
    final order = _orders.where((item) => item.orderId == review.orderId)
        .firstOrNull;
    if (review.orderId == null || order == null ||
        order.userId != review.userId ||
        order.destinationId != review.destinationId ||
        order.status != 'COMPLETED') {
      throw StateError('Chỉ được đánh giá chuyến đi đã hoàn thành của bạn.');
    }
    if (_reviews.any((item) => item.orderId == review.orderId)) {
      throw StateError('Chuyến đi này đã có đánh giá.');
    }
    final subRatings = [
      review.sceneryRating, review.serviceRating,
      review.foodRating, review.safetyRating,
    ];
    if (review.rating < 1 || review.rating > 5 ||
        subRatings.any((rating) => !rating.isFinite || rating < 1 || rating > 5) ||
        review.comment.trim().length < 10) {
      throw StateError('Vui lòng nhập đánh giá hợp lệ (1–5 sao, từ 10 ký tự).');
    }
    final id = _nextId(_reviews.map((item) => item.reviewId));
    // Không công khai, không tính điểm sao hay thưởng trước khi duyệt.
    _reviews.insert(0, _copyReview(
      review,
      reviewId: id,
      status: 'PENDING',
      clearModerationNote: true,
      isRewarded: 0,
      userFullName: user.fullName,
      userAvatar: user.avatarPath,
      destinationName: order.destinationName,
    ));
  }

  Future<void> updateReviewStatus(
    int reviewId,
    String status, {
    required int adminId,
    String? reason,
  }) async {
    final admin = _users.where((item) => item.userId == adminId).firstOrNull;
    if (admin == null || !admin.isActive || !admin.isAdmin) {
      throw StateError('Chỉ quản trị viên được kiểm duyệt đánh giá.');
    }
    if (status != 'VISIBLE' && status != 'HIDDEN') {
      throw StateError('Trạng thái kiểm duyệt không hợp lệ.');
    }
    final note = reason?.trim() ?? '';
    if (status == 'HIDDEN' && (note.isEmpty || note.length > 500)) {
      throw StateError('Lý do ẩn đánh giá phải có từ 1 đến 500 ký tự.');
    }
    final index = _reviews.indexWhere((review) => review.reviewId == reviewId);
    if (index < 0) throw StateError('Không tìm thấy đánh giá.');
    final old = _reviews[index];
    if (old.status == status) return; // Không gửi thông báo/thưởng lặp.
    final userIndex = _users.indexWhere((user) => user.userId == old.userId);
    final shouldReward = status == 'VISIBLE' &&
        old.orderId != null && old.isRewarded == 0 && userIndex >= 0;
    if (shouldReward) {
      final user = _users[userIndex];
      _users[userIndex] = user.copyWith(rewardPoints: user.rewardPoints + 100);
    }
    _reviews[index] = _copyReview(
      old,
      status: status,
      moderationNote: status == 'HIDDEN' ? note : null,
      clearModerationNote: status == 'VISIBLE',
      isRewarded: shouldReward ? 1 : old.isRewarded,
    );
    final order = _orders.where((item) => item.orderId == old.orderId)
        .firstOrNull;
    final trip = order?.orderCode ?? 'đánh giá #$reviewId';
    final destination = old.destinationName ??
        _destinations.where((item) => item.destinationId == old.destinationId)
            .map((item) => item.name).firstOrNull ?? 'chuyến đi';
    final hidden = status == 'HIDDEN';
    final content = hidden
        ? 'Đánh giá của bạn về $destination ($trip) đã bị ẩn. Lý do: $note'
        : 'Đánh giá của bạn về $destination ($trip) đã được '
            '${old.status == 'HIDDEN' ? 'hiển thị lại' : 'duyệt'}.'
            '${shouldReward ? ' Bạn nhận +100 điểm Ký Sự.' : ''}';
    _notifications.insert(0, NotificationModel(
      notificationId: _nextId(_notifications.map((item) => item.notificationId)),
      userId: old.userId,
      relatedDestinationId: old.destinationId,
      relatedOrderId: old.orderId,
      title: hidden ? 'Đánh giá bị ẩn' : 'Đánh giá đã được duyệt',
      content: content,
      createdAt: DateTime.now().toIso8601String(),
      category: 'system',
      labelTag: 'Kiểm duyệt',
    ));
    _activityLogs.insert(0, {
      'Action': hidden ? 'Ẩn đánh giá' : 'Duyệt đánh giá',
      'Detail': 'Review #$reviewId — Admin #$adminId'
          '${hidden ? ': $note' : ''}',
    });
  }

  Future<List<NotificationModel>> getNotificationsForUser(
    int userId, {
    String categoryFilter = 'all',
  }) async =>
      _notifications
          .where(
            (item) =>
                item.userId == userId &&
                (categoryFilter == 'all' || item.category == categoryFilter),
          )
          .toList(growable: false);

  Future<int> getUnreadNotificationCount(int userId) async => _notifications
      .where((item) => item.userId == userId && item.isRead == 0)
      .length;

  Future<void> markNotificationRead(int notificationId, {required int userId}) async {
    final index = _notifications.indexWhere(
      (item) => item.notificationId == notificationId && item.userId == userId,
    );
    if (index < 0)
      throw StateError('Notification $notificationId does not exist.');
    _notifications[index] = _copyNotification(_notifications[index], isRead: 1);
  }

  Future<void> markAllNotificationsRead(int userId) async {
    for (var i = 0; i < _notifications.length; i++) {
      if (_notifications[i].userId == userId) {
        _notifications[i] = _copyNotification(_notifications[i], isRead: 1);
      }
    }
  }

  Future<String> backupDatabaseLocally() async {
    throw UnsupportedError(
      'Local demo data is stored in memory and cannot be backed up.',
    );
  }

  OrderModel _withDestinationInfo(OrderModel order) {
    final destination = _destinations
        .where((item) => item.destinationId == order.destinationId)
        .firstOrNull;
    if (destination == null) return order;
    final user =
        _users.where((item) => item.userId == order.userId).firstOrNull;
    return OrderModel(
      orderId: order.orderId,
      userId: order.userId,
      totalAmount: order.totalAmount,
      bookingDate: order.bookingDate,
      status: order.status,
      createdAt: order.createdAt,
      updatedAt: order.updatedAt,
      orderCode: order.orderCode,
      destinationId: order.destinationId,
      adultCount: order.adultCount,
      childCount: order.childCount,
      cabinClass: order.cabinClass,
      pickupPoint: order.pickupPoint,
      contactName: order.contactName,
      contactPhone: order.contactPhone,
      contactEmail: order.contactEmail,
      specialRequest: order.specialRequest,
      voucherCode: order.voucherCode,
      discountAmount: order.discountAmount,
      pointsUsed: order.pointsUsed,
      taxAmount: order.taxAmount,
      subStatus: order.subStatus,
      cancelReason: order.cancelReason,
      destinationName: destination.name,
      destinationImage: destination.coverImagePath,
      destinationDuration: destination.duration,
      provinceName: destination.provinceName,
      paymentMethod: order.paymentMethod,
      transactionId: order.transactionId,
      memberTier: order.memberTier ?? user?.memberTier,
      guideName: destination.guideName,
      reviewRating: order.reviewRating,
    );
  }

  OrderModel _copyOrder(
    OrderModel order, {
    int? orderId,
    String? status,
    String? subStatus,
    String? cancelReason,
    String? updatedAt,
  }) =>
      OrderModel(
        orderId: orderId ?? order.orderId,
        userId: order.userId,
        totalAmount: order.totalAmount,
        bookingDate: order.bookingDate,
        status: status ?? order.status,
        createdAt: order.createdAt,
        updatedAt: updatedAt ?? order.updatedAt,
        orderCode: order.orderCode,
        destinationId: order.destinationId,
        adultCount: order.adultCount,
        childCount: order.childCount,
        cabinClass: order.cabinClass,
        pickupPoint: order.pickupPoint,
        contactName: order.contactName,
        contactPhone: order.contactPhone,
        contactEmail: order.contactEmail,
        specialRequest: order.specialRequest,
        voucherCode: order.voucherCode,
        discountAmount: order.discountAmount,
        pointsUsed: order.pointsUsed,
        taxAmount: order.taxAmount,
        subStatus: subStatus ?? order.subStatus,
        cancelReason: cancelReason ?? order.cancelReason,
        destinationName: order.destinationName,
        destinationImage: order.destinationImage,
        destinationDuration: order.destinationDuration,
        provinceName: order.provinceName,
        paymentMethod: order.paymentMethod,
        transactionId: order.transactionId,
        memberTier: order.memberTier,
        guideName: order.guideName,
        reviewRating: order.reviewRating,
      );

  ReviewModel _copyReview(
    ReviewModel review, {
    int? reviewId,
    int? helpfulCount,
    String? status,
    String? replyContent,
    int? replyCount,
    String? moderationNote,
    bool clearModerationNote = false,
    int? isRewarded,
    String? userFullName,
    String? userAvatar,
    String? destinationName,
  }) =>
      ReviewModel(
        reviewId: reviewId ?? review.reviewId,
        destinationId: review.destinationId,
        userId: review.userId,
        rating: review.rating,
        comment: review.comment,
        imagePath: review.imagePath,
        visitDate: review.visitDate,
        status: status ?? review.status,
        moderationNote: clearModerationNote ? null : moderationNote ?? review.moderationNote,
        createdAt: review.createdAt,
        updatedAt: DateTime.now().toIso8601String(),
        orderId: review.orderId,
        sceneryRating: review.sceneryRating,
        serviceRating: review.serviceRating,
        foodRating: review.foodRating,
        safetyRating: review.safetyRating,
        tripType: review.tripType,
        reviewerLocation: review.reviewerLocation,
        badgeTag: review.badgeTag,
        helpfulCount: helpfulCount ?? review.helpfulCount,
        replyCount: replyCount ?? review.replyCount,
        replyContent: replyContent ?? review.replyContent,
        isRewarded: isRewarded ?? review.isRewarded,
        userFullName: userFullName ?? review.userFullName,
        userAvatar: userAvatar ?? review.userAvatar,
        destinationName: destinationName ?? review.destinationName,
      );

  NotificationModel _copyNotification(
    NotificationModel item, {
    required int isRead,
  }) =>
      NotificationModel(
        notificationId: item.notificationId,
        userId: item.userId,
        relatedDestinationId: item.relatedDestinationId,
        title: item.title,
        content: item.content,
        isRead: isRead,
        createdAt: item.createdAt,
        category: item.category,
        labelTag: item.labelTag,
        relatedOrderId: item.relatedOrderId,
        ticketCode: item.ticketCode,
        seatInfo: item.seatInfo,
        voucherCode: item.voucherCode,
        rewardPoints: item.rewardPoints,
        timeGroup: item.timeGroup,
      );

  int _nextId(Iterable<int?> ids) =>
      ids.whereType<int>().fold<int>(0, (max, id) => id > max ? id : max) + 1;

  Future<List<DestinationModel>> _fetchRemoteDestinations() async {
    final response = await ApiService.instance.getJson(AppEndpoints.landmarks);
    final items = response is List
        ? response
        : response is Map<String, dynamic> &&
                (response['data'] ?? response['items']) is List
            ? (response['data'] ?? response['items']) as List
            : null;
    if (items == null) {
      throw const FormatException(
        'Landmark API response must be a JSON array or contain a data/items array.',
      );
    }
    return items.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Landmark item must be a JSON object.');
      }
      return _destinationFromApi(item);
    }).toList(growable: false);
  }

  DestinationModel _destinationFromApi(Map<String, dynamic> response) {
    final legacyMap = <String, dynamic>{
      for (final entry in response.entries)
        '${entry.key[0].toUpperCase()}${entry.key.substring(1)}': entry.value,
    };
    if (!legacyMap.containsKey('DestinationID') && response['id'] != null) {
      legacyMap['DestinationID'] = response['id'];
    }
    if (response['createdAtUtc'] != null) {
      legacyMap['CreatedAt'] = response['createdAtUtc'];
    }
    if (response['updatedAtUtc'] != null) {
      legacyMap['UpdatedAt'] = response['updatedAtUtc'];
    }
    if (response['coverImagePath'] == null && response['imageUrl'] != null) {
      legacyMap['CoverImagePath'] = response['imageUrl'];
    }
    return DestinationModel.fromMap(legacyMap);
  }
}

extension<T> on Iterable<T> {
  T? get firstOrNull {
    final iterator = this.iterator;
    return iterator.moveNext() ? iterator.current : null;
  }
}
