import 'package:flutter/material.dart';

import 'achievement_view_model.dart';

class AchievementScreen extends StatelessWidget {
  const AchievementScreen({super.key, required this.viewModel});

  final AchievementViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, child) {
        final achievements = viewModel.achievements;
        return ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: achievements.length,
          separatorBuilder: (context, index) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final achievement = achievements[index];
            final hour = viewModel.unlockedAt(achievement);
            return ListTile(
              leading: Icon(
                hour == null ? Icons.lock_outline : Icons.emoji_events,
              ),
              title: Text(achievement.title),
              subtitle: Text(
                hour == null ? 'Terkunci' : 'Terbuka pada Jam $hour',
              ),
              trailing: Text('+${achievement.rewardCoins} koin'),
            );
          },
        );
      },
    );
  }
}
