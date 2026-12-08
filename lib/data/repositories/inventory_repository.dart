import 'package:flutter/foundation.dart';

abstract class InventoryRepository implements Listenable {
  Map<String, int> get items;
  int get totalCount;
  int countOf(String itemId);
  Future<void> add(String itemId, [int quantity = 1]);
  Future<void> remove(String itemId);
  int purchasedOn(int day, String itemId);
  Future<void> recordPurchase(int day, String itemId, int quantity);
}