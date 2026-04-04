import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/providers.dart';
import 'simple_puzzle_screen.dart';
import 'settings_screen.dart';

class SimpleMenuScreen extends ConsumerWidget {
  const SimpleMenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final puzzlesAsync = ref.watch(puzzlesListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('🧩 Zen Nonogram'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SettingsScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: puzzlesAsync.when(
        data: (puzzles) {
          if (puzzles.isEmpty) {
            return const Center(child: Text('No puzzles found'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: puzzles.length,
            itemBuilder: (context, index) {
              final puzzle = puzzles[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    child: Text(
                      '${puzzle.size}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text('Puzzle #${puzzle.id}'),
                  subtitle: Text(
                    '${puzzle.size}x${puzzle.size} - ${puzzle.difficulty}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (puzzle.isCompleted)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (int i = 0; i < (puzzle.bestStars ?? 0); i++)
                              const Icon(Icons.star, color: Colors.amber, size: 16),
                            const SizedBox(width: 8),
                          ],
                        ),
                      const Icon(Icons.play_arrow),
                    ],
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SimplePuzzleScreen(puzzleId: puzzle.id),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Error loading puzzles: $error'),
        ),
      ),
    );
  }
}
