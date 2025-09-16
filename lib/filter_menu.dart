import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final minDurationProvider = StateProvider<Duration>((ref) => const Duration(minutes: 0));

class FilterMenu extends ConsumerWidget {
  const FilterMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final minDuration = ref.watch(minDurationProvider);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Mixtape Lab', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Text('Minimum song length: ${minDuration.inMinutes} min'),
          Slider(
            value: minDuration.inMinutes.toDouble(),
            min: 0,
            max: 15,
            divisions: 15,
            label: '${minDuration.inMinutes}m',
            onChanged: (v) => ref.read(minDurationProvider.notifier).state = Duration(minutes: v.toInt()),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                // In a later step: apply filtering to playlist once.
                Navigator.pop(context);
              },
              child: const Text('Apply Filter'),
            ),
          )
        ],
      ),
    );
  }
}


