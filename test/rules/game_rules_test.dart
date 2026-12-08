import 'package:flutter_test/flutter_test.dart';
import 'package:vp_afl3_group5/domain/rules/game_rules.dart';

void main() {
  group('GameRules helpers', () {
    test('clampStat clamps values to 0..100', () {
      expect(GameRules.clampStat(-10), 0);
      expect(GameRules.clampStat(0), 0);
      expect(GameRules.clampStat(55), 55);
      expect(GameRules.clampStat(100), 100);
      expect(GameRules.clampStat(150), 100);
    });

    test('dayOf maps 24-hour blocks to 1-based day numbers', () {
      expect(GameRules.dayOf(0), 1);
      expect(GameRules.dayOf(23), 1);
      expect(GameRules.dayOf(24), 2);
      expect(GameRules.dayOf(47), 2);
      expect(GameRules.dayOf(48), 3);
    });

    test('sellPrice returns 50% rounded down', () {
      expect(GameRules.sellPrice(10), 5);
      expect(GameRules.sellPrice(25), 12);
      expect(GameRules.sellPrice(35), 17);
      expect(GameRules.sellPrice(40), 20);
    });
  });

  test('shared initial state', () {
    expect(GameRules.initialHour, 0);
    expect(GameRules.initialCoins, 100);
    expect(GameRules.initialHunger, 20);
    expect(GameRules.initialHappiness, 80);
    expect(GameRules.initialEnergy, 80);
    expect(GameRules.maxInventoryCapacity, 10);
    expect(GameRules.sickHunger, 80);
    expect(GameRules.sickHappiness, 10);
    expect(GameRules.hungryHunger, 50);
    expect(GameRules.tiredEnergy, 20);
    expect(GameRules.teenAge, 24);
    expect(GameRules.adultAge, 72);
    expect(GameRules.adultCp, 30);
  });
}
