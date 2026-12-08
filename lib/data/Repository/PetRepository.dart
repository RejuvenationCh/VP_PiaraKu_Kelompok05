import 'package:flutter/foundation.dart';
import '../../domain/models/pet.dart';

abstract class PetRepository implements Listenable {
  bool get hasStarted;
  List<Pet> get pets;
  Pet? byId(String id);
  Pet add(String name);
  void update(Pet pet);
  void updateAll(List<Pet> pets);
  void remove(String id);
}