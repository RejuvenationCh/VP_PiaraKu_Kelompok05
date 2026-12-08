import 'package:vp_afl3_group5/data/repositories/shop_repository.dart';
import 'package:vp_afl3_group5/data/services/shop_service.dart';
import 'package:vp_afl3_group5/domain/models/game_failure.dart';
import 'package:vp_afl3_group5/domain/models/item.dart';

/// Implementasi ShopRepository: memanggil service dan mengubah
/// error service menjadi GameFailure (NFR-TST-02).
class ShopRepositoryImpl implements ShopRepository {
  ShopRepositoryImpl({required ShopService shopService})
      : _service = shopService;

  final ShopService _service;

  @override
  Future<List<Item>> fetchCatalog() async {
    try {
      final catalog = await _service.fetchCatalog();
      return catalog.map((raw) {
        final known = ItemCatalog.byId(raw['id'] as String);
        return known.copyWith(
          name: raw['name'] as String?,
          price: raw['price'] as int?,
        );
      }).toList();
    } catch (_) {
      throw GameFailure.shopUnavailable;
    }
  }

  @override
  Future<void> purchase(String itemId, int quantity) async {
    try {
      await _service.purchase(itemId, quantity);
    } catch (_) {
      throw GameFailure.shopBusy;
    }
  }
}