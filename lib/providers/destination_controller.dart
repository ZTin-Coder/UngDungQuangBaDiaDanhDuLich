import 'package:flutter/foundation.dart';
import 'package:viet_du_ky/database/database_helper.dart';
import 'package:viet_du_ky/models/category_model.dart';
import 'package:viet_du_ky/models/destination_image_model.dart';
import 'package:viet_du_ky/models/destination_model.dart';
import 'package:viet_du_ky/models/province_model.dart';
import 'package:viet_du_ky/models/ticket_model.dart';
import 'package:viet_du_ky/providers/home_controller.dart';

class DestinationController extends ChangeNotifier {
  static final DestinationController instance =
      DestinationController._internal();
  DestinationController._internal();

  DestinationModel? _selectedDestination;
  List<DestinationImageModel> _galleryImages = [];
  List<TicketModel> _tickets = [];
  List<ProvinceModel> _provinces = [];
  List<CategoryModel> _categories = [];
  bool _isLoading = false;

  DestinationModel? get selectedDestination => _selectedDestination;
  List<DestinationImageModel> get galleryImages => _galleryImages;
  List<TicketModel> get tickets => _tickets;
  List<ProvinceModel> get provinces => _provinces;
  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;

  Future<void> openDestinationDetail(int destinationId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final dest =
          await DatabaseHelper.instance.getDestinationById(destinationId);
      if (dest != null) {
        _selectedDestination = dest;
        _galleryImages =
            await DatabaseHelper.instance.getDestinationImages(destinationId);
        _tickets = await DatabaseHelper.instance
            .getTicketsForDestination(destinationId);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadFormMetadata() async {
    _provinces = await DatabaseHelper.instance.getProvinces();
    _categories = await DatabaseHelper.instance.getCategories();
    notifyListeners();
  }

  Future<int> createNewDestination({
    required String name,
    required String categoryLabel,
    required String provinceName,
    required String regionLabel,
    required double latitude,
    required double longitude,
    required String description,
    required String coverImagePath,
    required List<String> galleryPaths,
    required List<String> selectedBadges,
    required String duration,
    required double basePrice,
    required int maxCapacity,
    required List<String> experienceTags,
    required String managerName,
    required String managerEmail,
    required bool isPublished,
    required bool isDraft,
  }) async {
    await loadFormMetadata();

    int provinceId = 1;
    final matchedProv = _provinces.where(
      (p) => p.name.toLowerCase() == provinceName.toLowerCase(),
    );
    if (matchedProv.isNotEmpty && matchedProv.first.provinceId != null) {
      provinceId = matchedProv.first.provinceId!;
    }

    int categoryId = 1;
    if (categoryLabel.contains('sinh thái')) {
      categoryId = 5;
    } else if (categoryLabel.contains('lịch sử') ||
        categoryLabel.contains('ẩm thực')) {
      categoryId = 4;
    }

    final now = DateTime.now().toIso8601String();
    final codeSuffix = (DateTime.now().millisecondsSinceEpoch % 90 + 10);
    final formattedPrice = 'Từ ${(basePrice / 1000).round()}.000₫';

    final newDest = DestinationModel(
      provinceId: provinceId,
      categoryId: categoryId,
      name: name.trim(),
      summary: '$provinceName • $duration',
      description: description.trim(),
      address: '$provinceName, $regionLabel',
      openingHours: '06:30 - 21:00',
      ticketPriceInfo: formattedPrice,
      latitude: latitude,
      longitude: longitude,
      avgRating: 5.0,
      reviewCount: 1,
      isFeatured: 1,
      status: (isPublished && !isDraft) ? 'PUBLISHED' : 'HIDDEN',
      createdAt: now,
      updatedAt: now,
      tourCode: 'VDK-NEW$codeSuffix',
      basePrice: basePrice,
      duration: duration,
      isUnesco: selectedBadges.contains('Di sản UNESCO') ? 1 : 0,
      badges: selectedBadges.join(','),
      highlights: experienceTags.join(','),
      travelStyles: 'Thiên nhiên hoang sơ,Văn hóa tâm linh',
      maxCapacity: maxCapacity,
      bookedCount: 0,
      guideName: 'Quân HDV',
      managerName: managerName,
      managerEmail: managerEmail,
      isDraft: isDraft ? 1 : 0,
      coverImagePath: coverImagePath,
    );

    final allMedia = <String>[coverImagePath, ...galleryPaths];
    final id = await DatabaseHelper.instance.insertDestinationWithMedia(
      destination: newDest,
      galleryPaths: allMedia,
    );

    // Đồng bộ ngay lập tức với màn hình Khám phá (UI3)
    await HomeController.instance.loadHomeData();
    notifyListeners();
    return id;
  }
}