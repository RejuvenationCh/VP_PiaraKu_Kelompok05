import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vp_afl3_group5/domain/models/achievement.dart';
import 'package:vp_afl3_group5/ui/achievements/achievement_screen.dart';
import 'package:vp_afl3_group5/ui/achievements/achievement_view_model.dart';

void main() {
  testWidgets(
    'Shows six locked achievements and displays an unlock at Hour 0',
    (tester) async {
      final viewModel = AchievementViewModel();
      addTearDown(viewModel.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AchievementScreen(viewModel: viewModel)),
        ),
      );

      for (final achievement in Achievement.values) {
        expect(find.text(achievement.title), findsOneWidget);
      }
      expect(find.text('Terkunci'), findsNWidgets(6));

      viewModel.updateUnlockHours({Achievement.sahabatPertama: 0});
      await tester.pump();

      expect(find.text('Terbuka pada Jam 0'), findsOneWidget);
      expect(find.text('Terkunci'), findsNWidgets(5));
    },
  );
}
