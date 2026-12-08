import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vp_afl3_group5/main.dart';
import 'package:vp_afl3_group5/ui/achievements/achievement_screen.dart';
import 'package:vp_afl3_group5/ui/expeditions/expedition_screen.dart';
import 'package:vp_afl3_group5/ui/pets/views/pet_screen.dart';
import 'package:vp_afl3_group5/ui/shop/shop_screen.dart';
import 'package:vp_afl3_group5/ui/wallet/wallet_screen.dart';

void main() {
  testWidgets('Tabs and wallet open from the app shell', (tester) async {
    await tester.pumpWidget(const PiaraKuApp());

    expect(find.byType(PetScreen), findsOneWidget);

    await tester.tap(find.text('Toko'));
    await tester.pumpAndSettle();
    expect(find.byType(ShopScreen), findsOneWidget);

    await tester.tap(find.text('Ekspedisi'));
    await tester.pumpAndSettle();
    expect(find.byType(ExpeditionScreen), findsOneWidget);

    await tester.tap(find.text('Pencapaian'));
    await tester.pumpAndSettle();
    expect(find.byType(AchievementScreen), findsOneWidget);

    await tester.tap(find.byType(ActionChip));
    await tester.pumpAndSettle();
    expect(find.byType(WalletScreen), findsOneWidget);
    expect(find.text('Saldo: 100 koin'), findsOneWidget);
    expect(find.text('Jam 0'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(AchievementScreen), findsOneWidget);
    expect(find.text('100 koin'), findsOneWidget);
    expect(find.text('Jam 0'), findsOneWidget);
  });
}
