import 'package:flutter/material.dart';

import '../../domain/models/expedition.dart';
import '../../domain/models/pet.dart';
import 'expedition_view_model.dart';

class ExpeditionScreen extends StatefulWidget {
  const ExpeditionScreen({super.key, required this.viewModel});

  final ExpeditionViewModel viewModel;

  @override
  State<ExpeditionScreen> createState() => _ExpeditionScreenState();
}

class _ExpeditionScreenState extends State<ExpeditionScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(widget.viewModel.loadDestinationsIfNeeded);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final message = widget.viewModel.actionMessage;
        if (message != null) {
          widget.viewModel.clearActionMessage();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(message)));
          });
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _PetSelectorSection(viewModel: widget.viewModel),
            const SizedBox(height: 16),
            _DestinationsSection(viewModel: widget.viewModel),
            const SizedBox(height: 16),
            _RunningExpeditionsSection(viewModel: widget.viewModel),
            const SizedBox(height: 16),
            _PendingRewardsSection(viewModel: widget.viewModel),
          ],
        );
      },
    );
  }
}

class _PetSelectorSection extends StatelessWidget {
  const _PetSelectorSection({required this.viewModel});

  final ExpeditionViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final pets = viewModel.pets;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pilih Peliharaan',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (pets.isEmpty)
              const Text('Belum ada peliharaan.')
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final pet in pets)
                    ChoiceChip(
                      label: Text(
                        '${pet.name} (${pet.stage.label} • E:${pet.energy})',
                      ),
                      selected: viewModel.selectedPetId == pet.id,
                      onSelected: (_) => viewModel.selectPet(pet.id),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _DestinationsSection extends StatelessWidget {
  const _DestinationsSection({required this.viewModel});

  final ExpeditionViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Destinasi Ekspedisi',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (viewModel.isLoadingDestinations)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            ),
          )
        else if (viewModel.loadError != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(viewModel.loadError!),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: viewModel.loadDestinations,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          )
        else
          for (final dest in viewModel.destinations)
            _DestinationCard(
              destination: dest,
              onDepart: () => viewModel.depart(dest),
            ),
      ],
    );
  }
}

class _DestinationCard extends StatelessWidget {
  const _DestinationCard({
    required this.destination,
    required this.onDepart,
  });

  final ExpeditionDestination destination;
  final VoidCallback onDepart;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(destination.name),
        subtitle: Text(
          'Durasi: ${destination.hours} jam • Min: ${destination.minStage.label} • '
          'Energi min ${destination.minEnergy} (-${destination.energyCost}) • '
          'Hadiah: ${destination.coinMin}-${destination.coinMax} koin',
        ),
        trailing: FilledButton(
          onPressed: onDepart,
          child: const Text('Berangkat'),
        ),
      ),
    );
  }
}

class _RunningExpeditionsSection extends StatelessWidget {
  const _RunningExpeditionsSection({required this.viewModel});

  final ExpeditionViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final running = viewModel.activeExpeditions;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ekspedisi Berjalan (${running.length})',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (running.isEmpty)
          const Card(
            child: ListTile(title: Text('Tidak ada ekspedisi berjalan.')),
          )
        else
          for (final ActiveExpedition exp in running)
            Card(
              child: ListTile(
                leading: const Icon(Icons.explore),
                title: Text(
                  '${viewModel.petNameOf(exp.petId)} → ${exp.destinationName}',
                ),
                subtitle: Text(
                  'Sisa waktu: ${viewModel.remainingHours(exp)} jam (selesai Jam ${exp.endHour})',
                ),
              ),
            ),
      ],
    );
  }
}

class _PendingRewardsSection extends StatelessWidget {
  const _PendingRewardsSection({required this.viewModel});

  final ExpeditionViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final rewards = viewModel.pendingRewards;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hadiah Menunggu Klaim (${rewards.length})',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (rewards.isEmpty)
          const Card(
            child: ListTile(title: Text('Belum ada hadiah yang siap diklaim.')),
          )
        else
          for (final PendingReward reward in rewards)
            Card(
              child: ListTile(
                leading: const Icon(Icons.card_giftcard),
                title: Text('Hadiah ${reward.destinationName}'),
                subtitle: Text('Selesai pada Jam ${reward.completedHour}'),
                trailing: FilledButton(
                  onPressed: viewModel.claimingRewardId != null
                      ? null
                      : () => viewModel.claim(reward),
                  child: viewModel.isClaiming(reward.id)
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Klaim'),
                ),
              ),
            ),
      ],
    );
  }
}