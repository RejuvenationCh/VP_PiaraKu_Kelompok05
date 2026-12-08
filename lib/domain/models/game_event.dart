/// Event dari Modul A yang didengarkan AchievementTracker (Modul C).
/// FR-PCP-02: pencapaian dievaluasi segera setelah event pemicunya.
sealed class GameEvent {
  const GameEvent();
}

/// Feed berhasil. Dipakai untuk "Sahabat Pertama" dan "Dokter Hewan".
class PetFed extends GameEvent {
  const PetFed({
    required this.petId,
    required this.itemId,
    required this.wasSick,
    required this.isSickAfter,
  });
  final String petId;
  final String itemId;
  final bool wasSick;
  final bool isSickAfter;
}

/// CP bertambah (Feed/Play). Dipakai untuk "Tumbuh Dewasa".
class CarePointsIncreased extends GameEvent {
  const CarePointsIncreased(this.petId);
  final String petId;
}

/// Adopsi berhasil. Dipakai untuk "Keluarga Besar".
class PetAdopted extends GameEvent {
  const PetAdopted(this.petCount);
  final int petCount;
}

/// Jam maju 1 (langkah 6 FR-WKT-02). Dipakai untuk "Tumbuh Dewasa", dll.
class ClockAdvanced extends GameEvent {
  const ClockAdvanced(this.hour);
  final int hour;
}