import 'package:flutter/material.dart';
import '../../domain/entities/puzzle.dart';
import '../../data/datasources/puzzle_datasource.dart';
import 'simple_puzzle_screen.dart';

class SimpleMenuScreen extends StatefulWidget {
  const SimpleMenuScreen({super.key});

  @override
  State<SimpleMenuScreen> createState() => _SimpleMenuScreenState();
}

class _SimpleMenuScreenState extends State<SimpleMenuScreen> {
  List<Puzzle>? _puzzles;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPuzzles();
  }

  Future<void> _loadPuzzles() async {
    final dataSource = PuzzleDataSource();
    final models = await dataSource.loadAllPuzzles();

    setState(() {
      _puzzles = models.map((m) => m.toDomain()).toList();
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🧩 Zen Nonogram'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _puzzles == null || _puzzles!.isEmpty
              ? const Center(child: Text('No puzzles found'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _puzzles!.length,
                  itemBuilder: (context, index) {
                    final puzzle = _puzzles![index];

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
                        trailing: const Icon(Icons.play_arrow),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  SimplePuzzleScreen(puzzleId: puzzle.id),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
    );
  }
}
