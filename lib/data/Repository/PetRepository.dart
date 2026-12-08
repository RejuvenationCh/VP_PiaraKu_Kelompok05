import 'package:flutter/foundation.dart';

import '../../domain/models/pet.dart';
import '../../domain/rules/game_rules.dart';
import '../repositories/PetRepository.dart' as module_c;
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

class PetRepositoryImpl extends ChangeNotifier
    implements PetRepository, module_c.PetRepository {
  PetRepositoryImpl(this._storage) {
    _restore();
  }

  final StorageService _storage;
  List<Pet> _pets = [];
  bool _started = false;
  int _nextId = 1;

  void _restore() {
    _started = _storage.getBool(StorageKeys.hasStarted) ?? false;
    final saved = _storage.getJsonList(StorageKeys.pets);
    if (saved == null) return;
    _pets = [for (final json in saved) Pet.fromJson(json)];
    if (_pets.isNotEmpty) {
      _started = true;
      var maxId = 0;
      for (final p in _pets) {
        final parsed = int.tryParse(p.id.replaceFirst('p', ''));
        if (parsed != null && parsed > maxId) maxId = parsed;
      }
      _nextId = maxId + 1;
    }
  }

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
    _storage.setBool(StorageKeys.hasStarted, _started);
    _storage.setJsonList(
      StorageKeys.pets,
      _pets.map((p) => p.toJson()).toList(),
    );
    notifyListeners();
  }
}
