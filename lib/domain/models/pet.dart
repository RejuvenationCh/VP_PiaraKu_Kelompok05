import '../../rules/game_rules.dart';

enum PetStage { baby, teen, adult }

enum PetStatus { sick, hungry, tired, healthy }

extension PetStageLabel on PetStage {
  String get label => switch (this) {
        PetStage.baby => 'Bayi',
        PetStage.teen => 'Remaja',
        PetStage.adult => 'Dewasa',
      };
}

extension PetStatusLabel on PetStatus {
  String get label => switch (this) {
        PetStatus.sick => 'Sakit',
        PetStatus.hungry => 'Lapar',
        PetStatus.tired => 'Lelah',
        PetStatus.healthy => 'Sehat',
      };
}

/// Immutable (NFR-ARS-11). Stats are always clamped to 0-100.
/// Status and stage are derived, never stored (NFR-ARS-08).
class Pet {
  Pet({
    required this.id,
    required this.name,
    required int hunger,
    required int happiness,
    required int energy,
    this.age = 0,
    this.cp = 0,
    this.sickHours = 0,
    this.lastVitaminDay,
  })  : hunger = GameRules.clampStat(hunger),
        happiness = GameRules.clampStat(happiness),
        energy = GameRules.clampStat(energy);

  final String id;
  final String name;
  final int hunger;
  final int happiness;
  final int energy;
  final int age;
  final int cp;
  final int sickHours;
  final int? lastVitaminDay;

  PetStatus get status {
    if (hunger >= GameRules.sickHunger || happiness <= GameRules.sickHappiness) {
      return PetStatus.sick;
    }
    if (hunger >= GameRules.hungryHunger) return PetStatus.hungry;
    if (energy <= GameRules.tiredEnergy) return PetStatus.tired;
    return PetStatus.healthy;
  }

  PetStage get stage {
    if (age >= GameRules.adultAge && cp >= GameRules.adultCp) return PetStage.adult;
    if (age >= GameRules.teenAge) return PetStage.teen;
    return PetStage.baby;
  }

  Pet copyWith({
    String? name,
    int? hunger,
    int? happiness,
    int? energy,
    int? age,
    int? cp,
    int? sickHours,
    int? lastVitaminDay,
  }) =>
      Pet(
        id: id,
        name: name ?? this.name,
        hunger: hunger ?? this.hunger,
        happiness: happiness ?? this.happiness,
        energy: energy ?? this.energy,
        age: age ?? this.age,
        cp: cp ?? this.cp,
        sickHours: sickHours ?? this.sickHours,
        lastVitaminDay: lastVitaminDay ?? this.lastVitaminDay,
      );

  /// FR-WKT-03: stats after one simulated hour.
  Pet afterHour({required bool sleeping, required bool onExpedition}) {
    var h = hunger, ha = happiness, e = energy;
    if (onExpedition) {
      h += GameRules.expeditionHungerPerHour;
    } else if (sleeping) {
      e += GameRules.sleepEnergyPerHour;
      h += GameRules.sleepHungerPerHour;
    } else {
      h += GameRules.homeHungerPerHour;
      ha += GameRules.homeHappinessPerHour;
      e += GameRules.homeEnergyPerHour;
    }
    return copyWith(hunger: h, happiness: ha, energy: e, age: age + 1);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'hunger': hunger,
        'happiness': happiness,
        'energy': energy,
        'age': age,
        'cp': cp,
        'sickHours': sickHours,
        'lastVitaminDay': lastVitaminDay,
      };

  factory Pet.fromJson(Map<String, dynamic> j) => Pet(
        id: j['id'] as String,
        name: j['name'] as String,
        hunger: j['hunger'] as int,
        happiness: j['happiness'] as int,
        energy: j['energy'] as int,
        age: j['age'] as int,
        cp: j['cp'] as int,
        sickHours: j['sickHours'] as int,
        lastVitaminDay: j['lastVitaminDay'] as int?,
      );
}