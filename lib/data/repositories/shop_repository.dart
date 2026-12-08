import '../../domain/models/item.dart';

abstract class ShopRepository {
  /// Melempar GameFailure.shopUnavailable bila server gagal.
  Future<List<Item>> fetchCatalog();

  /// Melempar GameFailure.shopBusy bila server gagal.
  Future<void> purchase(String itemId, int quantity);
}
