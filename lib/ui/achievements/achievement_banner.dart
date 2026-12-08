import 'package:flutter/material.dart';

import 'achievement_view_model.dart';

class AchievementBanner extends StatelessWidget {
  const AchievementBanner({
    super.key,
    required this.viewModel,
    required this.child,
  });

  final AchievementViewModel viewModel;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListenableBuilder(
          listenable: viewModel,
          builder: (context, _) {
            final banner = viewModel.currentBanner;
            if (banner == null) return const SizedBox.shrink();
            return Material(
              color: Theme.of(context).colorScheme.primaryContainer,
              elevation: 2,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    Icon(
                      Icons.emoji_events,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Pencapaian Terbuka: ${banner.name}',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          Text(
                            '+${banner.rewardCoins} koin (Jam ${banner.unlockedHour})',
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: viewModel.dismissBanner,
                      child: const Text('Tutup'),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        Expanded(child: child),
      ],
    );
  }
}