enum AchievementId {
  sahabatPertama,
  dokterHewan,
  penjelajah,
  keluargaBesar,
  tumbuhDewasa,
  juragan,
}

abstract final class AchievementRules {
  static const int juraganBalance = 300;
  static const int keluargaBesarPets = 3;
  static const int penjelajahClaims = 3;
}

/// Immutable achievement model (NFR-ARS-11).
class Achievement {
  const Achievement({
    required this.id,
    required this.name,
    required this.description,
    required this.rewardCoins,
    this.unlockedHour,
  });

  final AchievementId id;
  final String name;
  final String description;
  final int rewardCoins;
  final int? unlockedHour;

  bool get isUnlocked => unlockedHour != null;

  Achievement copyWith({int? unlockedHour}) => Achievement(
    id: id,
    name: name,
    description: description,
    rewardCoins: rewardCoins,
    unlockedHour: unlockedHour ?? this.unlockedHour,
  );

  Map<String, dynamic> toJson() => {
    'id': id.name,
    'unlockedHour': unlockedHour,
  };
}

abstract final class AchievementCatalog {
  static const List<Achievement> defaults = [
    Achievement(
      id: AchievementId.sahabatPertama,
      name: 'Sahabat Pertama',
      description: 'Beri makan peliharaan untuk pertama kali.',
      rewardCoins: 10,
    ),
    Achievement(
      id: AchievementId.dokterHewan,
      name: 'Dokter Hewan',
      description: 'Beri Obat ke peliharaan yang Sakit hingga sembuh.',
      rewardCoins: 15,
    ),
    Achievement(
      id: AchievementId.penjelajah,
      name: 'Penjelajah',
      description: 'Klaim total 3 hadiah ekspedisi.',
      rewardCoins: 30,
    ),
    Achievement(
      id: AchievementId.keluargaBesar,
      name: 'Keluarga Besar',
      description: 'Miliki 3 peliharaan secara bersamaan.',
      rewardCoins: 50,
    ),
    Achievement(
      id: AchievementId.tumbuhDewasa,
      name: 'Tumbuh Dewasa',
      description: 'Seekor peliharaan mencapai tahap Dewasa.',
      rewardCoins: 40,
    ),
    Achievement(
      id: AchievementId.juragan,
      name: 'Juragan',
      description: 'Miliki saldo minimal 300 koin.',
      rewardCoins: 20,
    ),
  ];
}
