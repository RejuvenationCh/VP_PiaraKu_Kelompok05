/// Shared game constants used across domain models and multiple modules (NFR-ARS-10).
/// Module-specific rules (e.g. play rewards, item effects, achievement thresholds)
/// can be added here by each module owner as they implement their use-cases.
abstract final class GameRules {
  static const int minStat = 0;
  static const int maxStat = 100;

  // Initial game state (Section 3.3)
  static const int initialHour = 0;
  static const int initialCoins = 100;
  static const int initialHunger = 20;
  static const int initialHappiness = 80;
  static const int initialEnergy = 80;

  // Pet derived status and stage thresholds (used by shared Pet model)
  static const int sickHunger = 80;
  static const int sickHappiness = 10;
  static const int hungryHunger = 50;
  static const int tiredEnergy = 20;
  static const int teenAge = 24;
  static const int adultAge = 72;
  static const int adultCp = 30;

  // Hourly stat changes (used by Pet.afterHour)
  static const int hoursPerDay = 24;
  static const int homeHungerPerHour = 12;
  static const int homeHappinessPerHour = -5;
  static const int homeEnergyPerHour = -5;
  static const int sleepEnergyPerHour = 20;
  static const int sleepHungerPerHour = 5;
  static const int expeditionHungerPerHour = 5;

  // Cross-module capacity and twist limits
  static const int maxObatPerDay = 2;
  static const int maxInventoryCapacity = 10;

  static int clampStat(int value) => value.clamp(minStat, maxStat);

  /// Day n covers Hour 24*(n-1) through Hour 24*n - 1 (Section 1.3).
  static int dayOf(int hour) => (hour ~/ hoursPerDay) + 1;

  /// 50% of purchase price, rounded down (FR-TKO-04, FR-EKS-05).
  static int sellPrice(int purchasePrice) => purchasePrice ~/ 2;
}

/// Aturan Modul B (Shop & Wallet).
abstract final class ShopRules {
  /// Kapasitas tas, memakai batas bersama dari GameRules.
  static const int bagCapacity = GameRules.maxInventoryCapacity;

  /// Jumlah maksimal bola di tas (FR-TKO-03).
  static const int maxBall = 1;

  /// Jumlah pembelian per transaksi (FR-TKO-03: 1-5).
  static const int maxBuyQuantity = 5;

  /// Batas pembelian obat per hari (TW-07).
  static const int medicinePerDay = GameRules.maxObatPerDay;
}
