import 'cell_state.dart';

/// User's current progress on a puzzle
class PuzzleState {
  final int puzzleId;
  final List<List<CellState>> grid;
  final int hintsUsed;
  final DateTime startTime;
  final DateTime? completedTime;
  final bool isCompleted;

  const PuzzleState({
    required this.puzzleId,
    required this.grid,
    this.hintsUsed = 0,
    required this.startTime,
    this.completedTime,
    this.isCompleted = false,
  });

  /// Create initial empty state for a puzzle
  factory PuzzleState.initial(int puzzleId, int gridSize) {
    return PuzzleState(
      puzzleId: puzzleId,
      grid: List.generate(
        gridSize,
        (_) => List.filled(gridSize, CellState.empty),
      ),
      startTime: DateTime.now(),
    );
  }

  /// Create a copy with modifications
  PuzzleState copyWith({
    List<List<CellState>>? grid,
    int? hintsUsed,
    DateTime? completedTime,
    bool? isCompleted,
  }) {
    return PuzzleState(
      puzzleId: puzzleId,
      grid: grid ?? this.grid,
      hintsUsed: hintsUsed ?? this.hintsUsed,
      startTime: startTime,
      completedTime: completedTime ?? this.completedTime,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  /// Calculate star rating based on hints used
  int get starRating {
    if (hintsUsed == 0) return 3;
    if (hintsUsed <= 2) return 2;
    return 1;
  }

  /// Get completion time in seconds
  int? get completionTimeSeconds {
    if (completedTime == null) return null;
    return completedTime!.difference(startTime).inSeconds;
  }
}
