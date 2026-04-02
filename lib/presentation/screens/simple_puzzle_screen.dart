import 'package:flutter/material.dart';
import '../../domain/entities/puzzle.dart';
import '../../domain/entities/puzzle_state.dart';
import '../../domain/entities/cell_state.dart';
import '../../domain/services/puzzle_solver.dart';
import '../../data/datasources/puzzle_datasource.dart';
import '../widgets/nonogram_grid_painter.dart';

class SimplePuzzleScreen extends StatefulWidget {
  final int puzzleId;

  const SimplePuzzleScreen({super.key, required this.puzzleId});

  @override
  State<SimplePuzzleScreen> createState() => _SimplePuzzleScreenState();
}

class _SimplePuzzleScreenState extends State<SimplePuzzleScreen> {
  Puzzle? _puzzle;
  PuzzleState? _puzzleState;
  CellState _currentTool = CellState.filled;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPuzzle();
  }

  Future<void> _loadPuzzle() async {
    final dataSource = PuzzleDataSource();
    final puzzleModel = await dataSource.getPuzzleById(widget.puzzleId);

    if (puzzleModel != null) {
      setState(() {
        _puzzle = puzzleModel.toDomain();
        _puzzleState = PuzzleState.initial(widget.puzzleId, _puzzle!.size);
        _isLoading = false;
      });
    }
  }

  void _updateCell(int row, int col, CellState newState) {
    if (_puzzleState == null) return;

    final newGrid = List.generate(
      _puzzleState!.grid.length,
      (i) => List<CellState>.from(_puzzleState!.grid[i]),
    );

    newGrid[row][col] = newState;

    setState(() {
      _puzzleState = _puzzleState!.copyWith(grid: newGrid);
    });

    _checkCompletion();
  }

  void _checkCompletion() {
    if (_puzzle == null || _puzzleState == null) return;

    final isComplete = PuzzleSolver.isPuzzleComplete(
      _puzzleState!.grid,
      _puzzle!.solution,
    );

    if (isComplete && !_puzzleState!.isCompleted) {
      setState(() {
        _puzzleState = _puzzleState!.copyWith(
          isCompleted: true,
          completedTime: DateTime.now(),
        );
      });
    }
  }

  void _useHint() {
    if (_puzzle == null || _puzzleState == null) return;

    final hint = PuzzleSolver.getBestHint(
      _puzzleState!.grid,
      _puzzle!.rowClues,
      _puzzle!.colClues,
    );

    if (hint != null) {
      final (lineIndex, isRow, cells) = hint;
      if (cells.isNotEmpty) {
        final (index, cellState) = cells.first;
        if (isRow) {
          _updateCell(lineIndex, index, cellState);
        } else {
          _updateCell(index, lineIndex, cellState);
        }

        setState(() {
          _puzzleState = _puzzleState!.copyWith(
            hintsUsed: _puzzleState!.hintsUsed + 1,
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Loading...')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_puzzle == null || _puzzleState == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('Failed to load puzzle')),
      );
    }

    if (_puzzleState!.isCompleted) {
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
                '⭐ Rating: ${_puzzleState!.starRating} stars',
                style: const TextStyle(fontSize: 24),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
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
          IconButton(
            icon: const Icon(Icons.lightbulb_outline),
            tooltip: 'Hint (${3 - _puzzleState!.hintsUsed} left)',
            onPressed: _puzzleState!.hintsUsed < 3 ? _useHint : null,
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
                _buildToolButton('Fill', Icons.check_box, CellState.filled),
                const SizedBox(width: 16),
                _buildToolButton('Mark X', Icons.close, CellState.marked),
                const SizedBox(width: 16),
                _buildToolButton('Erase', Icons.clear, CellState.empty),
              ],
            ),
          ),
          // Grid
          Expanded(
            child: Center(
              child: GestureDetector(
                onTapDown: (details) => _handleTap(details.localPosition),
                child: CustomPaint(
                  size: const Size(400, 400),
                  painter: NonogramGridPainter(
                    puzzle: _puzzle!,
                    state: _puzzleState!,
                  ),
                ),
              ),
            ),
          ),
          // Stats
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Hints used: ${_puzzleState!.hintsUsed}/3'),
          ),
        ],
      ),
    );
  }

  Widget _buildToolButton(String label, IconData icon, CellState tool) {
    final isSelected = _currentTool == tool;
    return ElevatedButton.icon(
      icon: Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.surface,
      ),
      onPressed: () {
        setState(() {
          _currentTool = tool;
        });
      },
    );
  }

  void _handleTap(Offset position) {
    if (_puzzle == null) return;

    final cellSize = 400.0 / _puzzle!.size;
    final clueAreaSize = 60.0;

    final gridX = position.dx - clueAreaSize;
    final gridY = position.dy - clueAreaSize;

    if (gridX < 0 || gridY < 0) return;

    final col = (gridX / cellSize).floor();
    final row = (gridY / cellSize).floor();

    if (row >= 0 && row < _puzzle!.size && col >= 0 && col < _puzzle!.size) {
      _updateCell(row, col, _currentTool);
    }
  }
}
