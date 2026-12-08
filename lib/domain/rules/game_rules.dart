abstract final class GameRules {
  static const int minStat = 0;
  static const int maxStat = 100;

  static const int initialHour = 0;
  static const int initialCoins = 100;
  static const int initialHunger = 20;
  static const int initialHappiness = 80;
  static const int initialEnergy = 80;

  static const int sickHunger = 80;
  static const int sickHappiness = 10;
  static const int hungryHunger = 50;
  static const int tiredEnergy = 20;
  static const int teenAge = 24;
  static const int adultAge = 72;
  static const int adultCp = 30;

  static const int hoursPerDay = 24;

  static const int homeHungerPerHour = 12;
  static const int homeHappinessPerHour = -5;
  static const int homeEnergyPerHour = -5;
  static const int sleepEnergyPerHour = 20;
  static const int sleepHungerPerHour = 5;
  static const int expeditionHungerPerHour = 5;

  static const int maxObatPerDay = 2;

  static const int maxInventoryCapacity = 10;

  static int clampStat(int value) => value.clamp(minStat, maxStat);

  static int dayOf(int hour) => (hour ~/ hoursPerDay) + 1;

  static int sellPrice(int purchasePrice) => purchasePrice ~/ 2;
}