// KONTRAK ANTAR-MODUL (NFR-ARS-06) — bagian yang dipakai Modul A.
//
// Kelas-kelas di bawah ini HANYA bentuk abstrak yang Modul A butuhkan dari
// Modul B (Wallet, Inventory) dan Modul C (Expedition, AchievementTracker).
// Implementasinya dibuat pemilik modulnya. Samakan nama & signature dengan
// ADR kontrak antar-modul kelompokmu; setelah B/C selesai, pindahkan tiap
// kelas abstrak ke file repository masing-masing.

import 'package:flutter/foundation.dart';

import '../../domain/models/game_event.dart';

/// Modul B — pemilik koin & transaksi.
abstract class WalletRepository implements Listenable {
  int get balance;

  /// Mencatat satu transaksi (amount + / −). Mengembalikan false dan TIDAK
  /// mengubah apa pun bila saldo akan menjadi negatif (FR-TKO-07).
  Future<bool> record({
    required int hour,
    required int amount,
    required String description,
  });
}

/// Modul B — pemilik inventori (id barang -> jumlah).
abstract class InventoryRepository implements Listenable {
  Map<String, int> get items;
  int countOf(String itemId);

  /// Mengurangi barang. false bila stok tidak cukup.
  Future<bool> remove(String itemId, {int quantity = 1});
}

/// Modul C — pemilik ekspedisi.
abstract class ExpeditionRepository implements Listenable {
  bool isOnExpedition(String petId);

  /// Jam selesai ekspedisi pet, atau null bila sedang tidak berekspedisi.
  int? endHourOf(String petId);

  /// Langkah 5 FR-WKT-02: tandai ekspedisi yang end hour <= [currentHour]
  /// selesai (pet pulang, 1 hadiah pending dibuat).
  Future<void> markFinished(int currentHour);
}

/// Modul C — evaluasi pencapaian (langkah 6 FR-WKT-02, FR-PCP-02).
abstract class AchievementTracker {
  Future<void> onEvent(GameEvent event);
}