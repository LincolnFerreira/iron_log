import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iron_log/features/training_place/domain/entities/gym.dart';
import 'package:iron_log/features/training_place/presentation/widgets/gym_attach_sheet.dart';
import 'package:iron_log/features/training_place/training_place_providers.dart';

class GymContextChip extends ConsumerStatefulWidget {
  const GymContextChip({super.key});

  @override
  ConsumerState<GymContextChip> createState() => _GymContextChipState();
}

class _GymContextChipState extends ConsumerState<GymContextChip> {
  List<Gym> _gyms = const [];
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = ref.read(trainingPlaceRepositoryProvider);
    final gyms = await repo.listGyms();
    final selected = await repo.gymIdForWorkout();
    if (!mounted) return;
    setState(() {
      _gyms = gyms;
      _selectedId = selected;
    });
  }

  Future<void> _add() async {
    final nameController = TextEditingController();
    final attach = await showDialog<bool>(
      context: context,
      builder: (context) => GymAttachSheet(nameController: nameController),
    );
    final name = nameController.text.trim();
    nameController.dispose();
    if (attach == null || name.isEmpty) return;
    await ref.read(trainingPlaceRepositoryProvider).createGym(
          name,
          attachUnscopedStations: attach && _gyms.isEmpty,
        );
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_gyms.length < 2) {
      return _nameButton(
        context,
        label: _gyms.length == 1 ? _gyms.first.name : 'Academia',
        onPressed: _add,
      );
    }
    final selected = _gyms.where((g) => g.id == _selectedId).firstOrNull;
    return _nameButton(
            context,
            label: selected?.name ?? 'Academia',
            onPressed: () async {
              final picked = await showModalBottomSheet<String>(
                context: context,
                builder: (context) => SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final gym in _gyms)
                        ListTile(
                          title: Text(gym.name),
                          onTap: () => Navigator.pop(context, gym.id),
                        ),
                      ListTile(
                        leading: const Icon(Icons.add),
                        title: const Text('Nova academia'),
                        onTap: () => Navigator.pop(context, '__new__'),
                      ),
                    ],
                  ),
                ),
              );
              if (picked == '__new__') {
                await _add();
                return;
              }
              if (picked == null) return;
              await ref.read(trainingPlaceRepositoryProvider).touchGym(picked);
              await _load();
            },
    );
  }

  Widget _nameButton(
    BuildContext context, {
    required String label,
    required VoidCallback onPressed,
  }) {
    final style = Theme.of(context).textTheme.labelSmall?.copyWith(
      height: 1.1,
      color: Theme.of(context).colorScheme.primary,
    );
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        textStyle: style,
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style,
      ),
    );
  }
}
