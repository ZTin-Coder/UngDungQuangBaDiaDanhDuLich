import 'package:flutter/foundation.dart';
import 'package:viet_du_ky/database/database_helper.dart';
import 'package:viet_du_ky/models/destination_model.dart';
import 'package:viet_du_ky/providers/auth_controller.dart';

class FavoriteController extends ChangeNotifier {
  static final FavoriteController instance = FavoriteController._internal();
  FavoriteController._internal();

  List<DestinationModel> _favoriteDestinations = [];
  final Set<int> _favoriteIds = {};

  List<DestinationModel> get favoriteDestinations => _favoriteDestinations;
  Set<int> get favoriteIds => _favoriteIds;

  bool isFavorite(int destinationId) => _favoriteIds.contains(destinationId);

  Future<void> loadFavorites() async {
    final userId = AuthController.instance.currentUser?.userId ?? 2;
    _favoriteDestinations =
        await DatabaseHelper.instance.getFavoriteDestinations(userId);
    _favoriteIds
      ..clear()
      ..addAll(
        _favoriteDestinations
            .where((d) => d.destinationId != null)
            .map((d) => d.destinationId!),
      );
    notifyListeners();
  }

  Future<bool> toggleFavorite(int destinationId) async {
    final userId = AuthController.instance.currentUser?.userId ?? 2;
    final isNowFav =
        await DatabaseHelper.instance.toggleFavorite(userId, destinationId);
    await loadFavorites();
    return isNowFav;
  }
}
