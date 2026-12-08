import 'package:flutter/material.dart';

import '../../../domain/models/pet.dart';
import '../../../domain/rules/game_rules.dart';
import '../../../domain/rules/pet_rules.dart';
import '../../pets/viewmodels/pet_view_model.dart';

/// UI-01 + UI-02. View ini hanya mengenal SATU ViewModel dan tidak meng-import
/// repository / use-case / service (NFR-ARS-02). App bar (chip koin + Hour n)
/// disediakan shell navigasi bersama.
class PetScreen extends StatefulWidget {
  const PetScreen({super.key, required this.viewModel});

  final PetViewModel viewModel;

  @override
  State<PetScreen> createState() => _PetScreenState();
}

class _PetScreenState extends State<PetScreen> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_showMessage);
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_showMessage);
    super.dispose();
  }

  void _showMessage() {
    final message = widget.viewModel.message;
    if (message == null || !mounted) return;
    widget.viewModel.clearMessage();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openFeedSheet() async {
    final items = widget.viewModel.feedableItems;
    final itemId = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: items.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(24),
                child: Text('Tidak ada barang untuk diberikan. Beli dulu di Toko.'),
              )
            : ListView(
                shrinkWrap: true,
                children: [
                  for (final e in items.entries)
                    ListTile(
                      title: Text(FeedRules.labels[e.key] ?? e.key),
                      trailing: Text('×${e.value}'),
                      onTap: () => Navigator.pop(ctx, e.key),
                    ),
                ],
              ),
      ),
    );
    if (itemId != null) await widget.viewModel.feed(itemId);
  }

  Future<void> _openAdoptDialog() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Adopsi peliharaan baru'),
        content: TextField(
          controller: controller,
          maxLength: PetRules.maxNameLength,
          decoration: const InputDecoration(labelText: 'Nama peliharaan'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Adopsi'),
          ),
        ],
      ),
    );
    if (name != null) await widget.viewModel.adopt(name);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        final pet = vm.selectedPet;

        // UI-01 / FR-PET-08: belum punya pet -> minta nama, adopsi gratis.
        if (pet == null) {
          return _NameForm(
            title: vm.isFirstLaunch
                ? 'Beri nama peliharaan pertamamu'
                : 'Semua peliharaanmu pergi. Adopsi satu secara gratis!',
            buttonLabel: vm.isFirstLaunch ? 'Mulai' : 'Adopsi gratis',
            busy: vm.isBusy,
            onSubmit: vm.adopt,
          );
        }

        final busy = vm.isBusy;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              spacing: 8,
              children: [
                for (final p in vm.pets)
                  ChoiceChip(
                    label: Text(p.name),
                    selected: p.id == pet.id,
                    onSelected: busy ? null : (_) => vm.selectPet(p.id),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            _PetCard(pet: pet, activity: vm.activityOf(pet)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: busy ? null : _openFeedSheet,
                  icon: const Icon(Icons.restaurant),
                  label: const Text('Beri makan'),
                ),
                FilledButton.icon(
                  onPressed: busy ? null : vm.play,
                  icon: const Icon(Icons.sports_esports),
                  label: const Text('Main'),
                ),
                FilledButton.icon(
                  onPressed: busy ? null : vm.sleep,
                  icon: const Icon(Icons.bedtime),
                  label: const Text('Tidur'),
                ),
                OutlinedButton.icon(
                  onPressed: busy ? null : vm.skipHour,
                  icon: const Icon(Icons.skip_next),
                  label: const Text('Lewati 1 jam'),
                ),
                OutlinedButton.icon(
                  onPressed: busy ? null : _openAdoptDialog,
                  icon: const Icon(Icons.pets),
                  label: Text('Adopsi (${PetRules.adoptCost} koin)'),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _PetCard extends StatelessWidget {
  const _PetCard({required this.pet, required this.activity});

  final Pet pet;
  final String activity;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(pet.name, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text('${pet.stage.label} • Umur ${pet.age} jam • PP ${pet.cp}'),
            const SizedBox(height: 12),
            _StatBar(label: 'Lapar', value: pet.hunger),
            _StatBar(label: 'Senang', value: pet.happiness),
            _StatBar(label: 'Energi', value: pet.energy),
            const SizedBox(height: 8),
            Text('Status: ${pet.status.label}'),
            Text('Aktivitas: $activity'),
          ],
        ),
      ),
    );
  }
}

class _StatBar extends StatelessWidget {
  const _StatBar({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 64, child: Text(label)),
          Expanded(
            child: LinearProgressIndicator(
              value: value / GameRules.maxStat,
              minHeight: 10,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          SizedBox(
            width: 56,
            child: Text('$value/${GameRules.maxStat}', textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }
}

class _NameForm extends StatefulWidget {
  const _NameForm({
    required this.title,
    required this.buttonLabel,
    required this.busy,
    required this.onSubmit,
  });

  final String title;
  final String buttonLabel;
  final bool busy;
  final Future<void> Function(String name) onSubmit;

  @override
  State<_NameForm> createState() => _NameFormState();
}

class _NameFormState extends State<_NameForm> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.title,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              maxLength: PetRules.maxNameLength,
              decoration: const InputDecoration(labelText: 'Nama peliharaan'),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed:
                  widget.busy ? null : () => widget.onSubmit(_controller.text),
              child: Text(widget.buttonLabel),
            ),
          ],
        ),
      ),
    );
  }
}