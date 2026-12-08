/// Penolakan aturan permainan. Pesannya persis seperti di SRS.
class GameFailure implements Exception {
  const GameFailure(this.message);

  final String message;

  static const ballLimit = GameFailure('Bola maksimal 1');
  static const notEnoughCoins = GameFailure('Koin tidak cukup');
  static const bagFull = GameFailure('Tas penuh');
  static const outOfStock = GameFailure('Barang habis');
  static const medicineSoldOut = GameFailure('Stok Obat habis'); // TW-07
  static const shopUnavailable =
      GameFailure('Toko tidak bisa dibuka, coba lagi');
  static const shopBusy = GameFailure('Toko sedang sibuk, coba lagi');
  static const invalidQuantity = GameFailure('Jumlah harus 1 sampai 5');

  @override
  String toString() => message;
}
