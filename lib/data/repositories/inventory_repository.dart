import 'package:flutter/foundation.dart';

/// Kontrak antar modul: dipakai A (memberi makan), B, dan C (hadiah).
abstract class InventoryRepository implements Listenable {
  /// itemId -> jumlah (hanya yang jumlahnya > 0).
  Map<String, int> get items;

  /// Total semua barang, termasuk Bola (FR-TKO-02).
  int get totalCount;

  int countOf(String itemId);

  /// Melempar GameFailure.bagFull bila melebihi kapasitas.
  Future<void> add(String itemId, [int quantity = 1]);

  /// Mengurangi 1. Melempar GameFailure.outOfStock bila tidak ada.
  Future<void> remove(String itemId);

  /// TW-07: berapa barang ini sudah DIBELI pada hari tersebut.
  int purchasedOn(int day, String itemId);

  Future<void> recordPurchase(int day, String itemId, int quantity);
}
