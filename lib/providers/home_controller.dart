import 'package:flutter/foundation.dart';
import 'package:viet_du_ky/database/database_helper.dart';
import 'package:viet_du_ky/models/category_model.dart';
import 'package:viet_du_ky/models/destination_model.dart';

class HomeController extends ChangeNotifier {
  static final HomeController instance = HomeController._internal();
  HomeController._internal();

  List<CategoryModel> _categories = [];
  List<DestinationModel> _popularDestinations = [];
  String _selectedCategoryName = 'Tất cả';
  String _selectedLocationLabel = 'Việt Nam';
  bool _isLoading = false;

  List<CategoryModel> get categories => _categories;
  List<DestinationModel> get popularDestinations => _popularDestinations;
  String get selectedCategoryName => _selectedCategoryName;
  String get selectedLocationLabel => _selectedLocationLabel;
  bool get isLoading => _isLoading;

  Future<void> loadHomeData() async {
    _isLoading = true;
    notifyListeners();

    try {
      _categories = await DatabaseHelper.instance.getCategories();
      await filterByCategory(_selectedCategoryName);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> filterByCategory(String categoryName) async {
    _selectedCategoryName = categoryName;
    notifyListeners();

    String? regionFilter;
    if (_selectedLocationLabel == 'Miền Bắc') regionFilter = 'BAC';
    if (_selectedLocationLabel == 'Miền Trung') regionFilter = 'TRUNG';
    if (_selectedLocationLabel == 'Miền Nam') regionFilter = 'NAM';

    if (categoryName == 'Tất cả') {
      _popularDestinations = await DatabaseHelper.instance.getDestinations(
        region: regionFilter,
      );
    } else if (categoryName == 'Di sản UNESCO') {
      _popularDestinations = await DatabaseHelper.instance.getDestinations(
        onlyUnesco: true,
        region: regionFilter,
      );
    } else {
      final matched = _categories.where(
        (c) => c.name.toLowerCase() == categoryName.toLowerCase(),
      );
      if (matched.isNotEmpty) {
        _popularDestinations = await DatabaseHelper.instance.getDestinations(
          categoryId: matched.first.categoryId,
          region: regionFilter,
        );
      } else {
        _popularDestinations = await DatabaseHelper.instance.getDestinations(
          keyword: categoryName,
          region: regionFilter,
        );
      }
    }
    notifyListeners();
  }

  Future<void> setLocationFilter(String locationLabel) async {
    _selectedLocationLabel = locationLabel;
    await filterByCategory(_selectedCategoryName);
  }
}