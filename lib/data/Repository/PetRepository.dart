import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/models/pet.dart';
import '../../domain/rules/game_rules.dart';
import '../services/storage_service.dart';

abstract class PetRepository implements Listenable {
  bool get hasStarted;
  List<Pet> get pets;
  Pet? byId(String id);
  Pet add(String name);
  void update(Pet pet);

  /// Memperbarui pet yang id-nya ada di [pets]; pet lain tidak disentuh.
  void updateAll(List<Pet> pets);
  void remove(String id);
}

class PetRepositoryImpl extends ChangeNotifier implements PetRepository {
  PetRepositoryImpl(this._storage);

  static const _key = 'pets';

  final StorageService _storage;
  List<Pet> _pets = [];
  bool _started = false;
  int _nextId = 1;

  @override
  bool get hasStarted => _started;

  @override
  List<Pet> get pets => List.unmodifiable(_pets);

  @override
  Pet? byId(String id) {
    for (final p in _pets) {
      if (p.id == id) return p;
    }
    return null;
  }

  @override
  Pet add(String name) {
    final pet = Pet(
      id: 'p${_nextId++}',
      name: name,
      hunger: GameRules.initialHunger,
      happiness: GameRules.initialHappiness,
      energy: GameRules.initialEnergy,
    );
    _pets = [..._pets, pet];
    _started = true;
    _commit();
    return pet;
  }

  @override
  void update(Pet pet) {
    _pets = [for (final p in _pets) p.id == pet.id ? pet : p];
    _commit();
  }

  @override
  void updateAll(List<Pet> pets) {
    final updated = {for (final p in pets) p.id: p};
    _pets = [for (final p in _pets) updated[p.id] ?? p];
    _commit();
  }

  @override
  void remove(String id) {
    _pets = _pets.where((p) => p.id != id).toList();
    _commit();
  }

  /// State di memori berubah sinkron; penyimpanan berjalan di belakang.
  void _commit() {
    notifyListeners();
  }
}
