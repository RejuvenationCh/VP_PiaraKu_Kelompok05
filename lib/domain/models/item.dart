enum ItemType { food, medicine, supplement, toy }

/// Model barang yang immutable (NFR-ARS-11).
class Item {
  const Item({
    required this.id,
    required this.name,
    required this.price,
    required this.type,
    this.hungerDelta = 0,
    this.happinessDelta = 0,
    this.energyDelta = 0,
  });

  final String id;
  final String name;
  final int price;
  final ItemType type;
  final int hungerDelta;
  final int happinessDelta;
  final int energyDelta;

  Item copyWith({String? name, int? price, ItemType? type}) => Item(
    id: id,
    name: name ?? this.name,
    price: price ?? this.price,
    type: type ?? this.type,
    hungerDelta: hungerDelta,
    happinessDelta: happinessDelta,
    energyDelta: energyDelta,
  );
}

/// Tabel barang lokal. Dipakai saat server tidak boleh/tidak perlu dihubungi:
/// jual (FR-TKO-04), efek makan (FR-PET-06), hadiah saat tas penuh (FR-EKS-05).
abstract final class ItemCatalog {
  static const biskuit = Item(
    id: 'biskuit',
    name: 'Biskuit',
    price: 10,
    type: ItemType.food,
    hungerDelta: -15,
  );
  static const ikan = Item(
    id: 'ikan',
    name: 'Ikan Bakar',
    price: 25,
    type: ItemType.food,
    hungerDelta: -35,
  );
  static const obat = Item(
    id: 'obat',
    name: 'Obat',
    price: 40,
    type: ItemType.medicine,
    hungerDelta: -30,
    happinessDelta: 30,
  );
  static const vitamin = Item(
    id: 'vitamin',
    name: 'Vitamin',
    price: 35,
    type: ItemType.supplement,
    energyDelta: 40,
  );
  static const bola = Item(
    id: 'bola',
    name: 'Bola',
    price: 30,
    type: ItemType.toy,
  );

  static const all = [biskuit, ikan, obat, vitamin, bola];

  static Item byId(String id) => all.firstWhere((item) => item.id == id);
}
