import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/cell_state.dart';
import '../providers/providers.dart';
import '../widgets/nonogram_grid_painter.dart';

class SimplePuzzleScreen extends ConsumerStatefulWidget {
  final int puzzleId;

  const SimplePuzzleScreen({super.key, required this.puzzleId});

  @override
  ConsumerState<SimplePuzzleScreen> createState() => _SimplePuzzleScreenState();
}

class _SimplePuzzleScreenState extends ConsumerState<SimplePuzzleScreen> {
  @override
  void initState() {
    super.initState();
    // Load puzzle when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(gameStateProvider.notifier).loadPuzzle(widget.puzzleId);
    });
  }

  void _updateCell(int row, int col) {
    final currentTool = ref.read(currentToolProvider);
    final cellState = _toolToCellState(currentTool);
    ref.read(gameStateProvider.notifier).updateCell(row, col, cellState);
  }

  CellState _toolToCellState(CellTool tool) {
    switch (tool) {
      case CellTool.fill:
        return CellState.filled;
      case CellTool.mark:
        return CellState.marked;
      case CellTool.erase:
        return CellState.empty;
    }
  }

  void _useHint() {
    ref.read(gameStateProvider.notifier).useHint();
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameStateProvider);
    final currentTool = ref.watch(currentToolProvider);
    final settings = ref.watch(settingsProvider);

    if (gameState.isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Loading...')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (gameState.errorMessage != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(child: Text(gameState.errorMessage!)),
      );
    }

    if (!gameState.isReady) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('Failed to load puzzle')),
      );
    }

    if (gameState.isCompleted) {
      return Scaffold(
        appBar: AppBar(title: Text('Puzzle #${widget.puzzleId}')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                '🎉 Puzzle Complete!',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              Text(
                '⭐ Rating: ${gameState.starRating} stars',
                style: const TextStyle(fontSize: 24),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () {
                  ref.read(gameStateProvider.notifier).clearGame();
                  Navigator.pop(context);
                },
                child: const Text('Back to Menu'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Puzzle #${widget.puzzleId}'),
        actions: [
          if (settings.showHints)
            IconButton(
              icon: const Icon(Icons.lightbulb_outline),
              tooltip: 'Hint (${3 - gameState.hintsUsed} left)',
              onPressed: gameState.hintsUsed < 3 ? _useHint : null,
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reset puzzle',
            onPressed: () {
              ref.read(gameStateProvider.notifier).resetPuzzle();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Tool selector
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildToolButton('Fill', Icons.check_box, CellTool.fill, currentTool),
                const SizedBox(width: 16),
                _buildToolButton('Mark X', Icons.close, CellTool.mark, currentTool),
                const SizedBox(width: 16),
                _buildToolButton('Erase', Icons.clear, CellTool.erase, currentTool),
              ],
            ),
          ),
          // Grid
          Expanded(
            child: Center(
              child: GestureDetector(
                onTapDown: (details) => _handleTap(details.localPosition, gameState),
                child: RepaintBoundary(
                  child: CustomPaint(
                    size: const Size(400, 400),
                    painter: NonogramGridPainter(
                      puzzle: gameState.puzzle!,
                      grid: gameState.grid,
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Stats
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Hints used: ${gameState.hintsUsed}/3'),
          ),
        ],
      ),
    );
  }

  Widget _buildToolButton(String label, IconData icon, CellTool tool, CellTool currentTool) {
    final isSelected = currentTool == tool;
    return ElevatedButton.icon(
      icon: Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.surface,
      ),
      onPressed: () {
        ref.read(currentToolProvider.notifier).state = tool;
      },
    );
  }

  void _handleTap(Offset position, gameState) {
    if (gameState.puzzle == null) return;

    final cellSize = 400.0 / gameState.puzzle!.size;
    final clueAreaSize = 60.0;

    final gridX = position.dx - clueAreaSize;
    final gridY = position.dy - clueAreaSize;

    if (gridX < 0 || gridY < 0) return;

    final col = (gridX / cellSize).floor();
    final row = (gridY / cellSize).floor();

    if (row >= 0 && row < gameState.puzzle!.size && col >= 0 && col < gameState.puzzle!.size) {
      _updateCell(row, col);
    }
  }
}
