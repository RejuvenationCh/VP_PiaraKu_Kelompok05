import 'pet.dart';

class ExpeditionDestination {
  const ExpeditionDestination({
    required this.id,
    required this.name,
    required this.hours,
    required this.minEnergy,
    required this.energyCost,
    required this.minStage,
    required this.coinMin,
    required this.coinMax,
  });

  final String id;
  final String name;
  final int hours;
  final int minEnergy;
  final int energyCost;
  final PetStage minStage;
  final int coinMin;
  final int coinMax;

  factory ExpeditionDestination.fromServiceMap(Map<String, dynamic> map) {
    final stageRaw = (map['minStage'] as String).toLowerCase();
    final minStage = switch (stageRaw) {
      'dewasa' => PetStage.adult,
      'remaja' => PetStage.teen,
      _ => PetStage.baby,
    };
    return ExpeditionDestination(
      id: map['id'] as String,
      name: map['name'] as String,
      hours: map['hours'] as int,
      minEnergy: map['minEnergy'] as int,
      energyCost: map['energyCost'] as int,
      minStage: minStage,
      coinMin: map['coinMin'] as int,
      coinMax: map['coinMax'] as int,
    );
  }

  ExpeditionDestination copyWith({
    String? name,
    int? hours,
    int? minEnergy,
    int? energyCost,
    PetStage? minStage,
    int? coinMin,
    int? coinMax,
  }) =>
      ExpeditionDestination(
        id: id,
        name: name ?? this.name,
        hours: hours ?? this.hours,
        minEnergy: minEnergy ?? this.minEnergy,
        energyCost: energyCost ?? this.energyCost,
        minStage: minStage ?? this.minStage,
        coinMin: coinMin ?? this.coinMin,
        coinMax: coinMax ?? this.coinMax,
      );
}

class ActiveExpedition {
  const ActiveExpedition({
    required this.petId,
    required this.destinationId,
    required this.destinationName,
    required this.startHour,
    required this.endHour,
  });

  final String petId;
  final String destinationId;
  final String destinationName;
  final int startHour;
  final int endHour;

  int remainingHours(int currentHour) {
    final diff = endHour - currentHour;
    return diff > 0 ? diff : 0;
  }

  ActiveExpedition copyWith({
    String? destinationId,
    String? destinationName,
    int? startHour,
    int? endHour,
  }) =>
      ActiveExpedition(
        petId: petId,
        destinationId: destinationId ?? this.destinationId,
        destinationName: destinationName ?? this.destinationName,
        startHour: startHour ?? this.startHour,
        endHour: endHour ?? this.endHour,
      );

  Map<String, dynamic> toJson() => {
        'petId': petId,
        'destinationId': destinationId,
        'destinationName': destinationName,
        'startHour': startHour,
        'endHour': endHour,
      };

  factory ActiveExpedition.fromJson(Map<String, dynamic> json) =>
      ActiveExpedition(
        petId: json['petId'] as String,
        destinationId: json['destinationId'] as String,
        destinationName: json['destinationName'] as String,
        startHour: json['startHour'] as int,
        endHour: json['endHour'] as int,
      );
}

class PendingReward {
  const PendingReward({
    required this.id,
    required this.destinationId,
    required this.destinationName,
    required this.completedHour,
  });

  final String id;
  final String destinationId;
  final String destinationName;
  final int completedHour;

  PendingReward copyWith({
    String? destinationId,
    String? destinationName,
    int? completedHour,
  }) =>
      PendingReward(
        id: id,
        destinationId: destinationId ?? this.destinationId,
        destinationName: destinationName ?? this.destinationName,
        completedHour: completedHour ?? this.completedHour,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'destinationId': destinationId,
        'destinationName': destinationName,
        'completedHour': completedHour,
      };

  factory PendingReward.fromJson(Map<String, dynamic> json) => PendingReward(
        id: json['id'] as String,
        destinationId: json['destinationId'] as String,
        destinationName: json['destinationName'] as String,
        completedHour: json['completedHour'] as int,
      );
}

class ExpeditionRewardResult {
  const ExpeditionRewardResult({
    required this.coins,
    this.itemId,
  });

  final int coins;
  final String? itemId;

  factory ExpeditionRewardResult.fromServiceMap(Map<String, dynamic> map) =>
      ExpeditionRewardResult(
        coins: map['coins'] as int,
        itemId: map['item'] as String?,
      );

  ExpeditionRewardResult copyWith({
    int? coins,
    String? itemId,
  }) =>
      ExpeditionRewardResult(
        coins: coins ?? this.coins,
        itemId: itemId ?? this.itemId,
      );
}