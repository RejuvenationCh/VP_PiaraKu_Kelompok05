
/// Aturan khusus Modul A (Pets & Time). Aturan bersama ada di game_rules.dart.
abstract final class PetRules {
  // FR-PET-04, FR-WKT-04
  static const int sleepHours = 3;
  static const int sleepRejectEnergy = 90; // Energy >= 90 -> "Belum mengantuk"
  static const int allowance = 20;
  static const String allowanceDescription = 'Uang saku';

  // FR-PET-03
  static const int playHappiness = 15;
  static const int playHappinessWithBola = 25;
  static const int playEnergyCost = 10;
  static const int playHunger = 5;
  static const int playMinEnergy = 15;
  static const int playCoinsBaby = 3;
  static const int playCoinsTeen = 5;
  static const int playCoinsAdult = 8;
  static const String playDescription = 'Main';

  // FR-PET-01, 05, 07, 09
  static const int maxPets = 3;
  static const int adoptCost = 150;
  static const int maxNameLength = 12;
  static const int sickHoursToRunAway = 24;
  static const int fullHunger = 10; // makanan ditolak jika Hunger < 10
}

class ItemIds {
  const ItemIds._();
  static const String biskuit = 'biskuit';
  static const String ikan = 'ikan';
  static const String obat = 'obat';
  static const String vitamin = 'vitamin';
  static const String bola = 'bola';
}

/// Efek barang lewat Feed (FR-PET-06). Nilai negatif = berkurang.
class FeedEffect {
  const FeedEffect({
    this.hunger = 0,
    this.happiness = 0,
    this.energy = 0,
    this.isFood = false,
  });
  final int hunger;
  final int happiness;
  final int energy;
  final bool isFood;
}

abstract final class FeedRules {
  static const Map<String, FeedEffect> effects = {
    ItemIds.biskuit: FeedEffect(hunger: -15, isFood: true),
    ItemIds.ikan: FeedEffect(hunger: -35, isFood: true),
    ItemIds.obat: FeedEffect(hunger: -30, happiness: 30),
    ItemIds.vitamin: FeedEffect(energy: 40),
  };

  static const Map<String, String> labels = {
    ItemIds.biskuit: 'Biskuit',
    ItemIds.ikan: 'Ikan Bakar',
    ItemIds.obat: 'Obat',
    ItemIds.vitamin: 'Vitamin',
  };
}

/// Pesan penolakan persis seperti di SRS.
abstract final class Msg {
  static const String onExpedition = 'Sedang berekspedisi';
  static const String sick = 'Sedang sakit';
  static const String tooTired = 'Terlalu lelah';
  static const String notSleepy = 'Belum mengantuk';
  static const String itemOut = 'Barang habis';
  static const String sickGiveMedicine = 'Sedang sakit, beri Obat dulu';
  static const String notSick = 'Tidak sedang sakit';
  static const String stillFull = 'Masih kenyang';
  static const String vitaminDone = 'Sudah minum vitamin hari ini';
  static const String maxPets = 'Maksimal 3 peliharaan';
  static const String needTeen = 'Butuh peliharaan Remaja';
  static const String notEnoughCoins = 'Koin tidak cukup';
  // Tidak ditentukan SRS -> keputusan kelompok (catat di ADR):
  static const String nameInvalid = 'Nama harus 1–12 karakter';
  static const String nameTaken = 'Nama sudah dipakai';
  static const String petNotFound = 'Peliharaan tidak ditemukan';
  static const String notFeedable = 'Barang ini tidak bisa diberikan';
  static String ranAway(String name) => '$name kabur karena tidak dirawat';
}