import 'package:flutter/material.dart';

import '../../domain/models/achievement.dart';
import 'achievement_view_model.dart';

class AchievementScreen extends StatelessWidget {
  const AchievementScreen({super.key, required this.viewModel});

  final AchievementViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final achievements = viewModel.achievements;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Pencapaian (${viewModel.unlockedCount}/${viewModel.totalCount})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            for (final Achievement item in achievements)
              Card(
                child: ListTile(
                  leading: Icon(
                    item.isUnlocked ? Icons.emoji_events : Icons.lock_outline,
                    color: item.isUnlocked
                        ? Theme.of(context).colorScheme.primary
                        : null,
                  ),
                  title: Text(item.name),
                  subtitle: Text(
                    item.isUnlocked
                        ? '${item.description}\nTerbuka pada Jam ${item.unlockedHour}'
                        : '${item.description}\nTerkunci',
                  ),
                  isThreeLine: true,
                  trailing: Chip(label: Text('+${item.rewardCoins} koin')),
                ),
              ),
          ],
        );
      },
    );
  }
}