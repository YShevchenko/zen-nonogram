import '../entities/puzzle_state.dart';
import '../entities/cell_state.dart';

/// Repository interface for user progress tracking
abstract class ProgressRepository {
  /// Save puzzle progress
  Future<void> savePuzzleState(PuzzleState state);

  /// Load puzzle progress
  Future<PuzzleState?> loadPuzzleState(int puzzleId);

  /// Get all completed puzzle IDs
  Future<Set<int>> getCompletedPuzzleIds();

  /// Get completion stats for a puzzle
  Future<Map<String, dynamic>> getPuzzleStats(int puzzleId);

  /// Get daily streak
  Future<int> getDailyStreak();

  /// Update daily streak
  Future<void> updateDailyStreak(DateTime date);

  /// Clear all progress (for reset)
  Future<void> clearAllProgress();

  /// Save progress with individual parameters (used by Riverpod notifier)
  Future<void> saveProgress({
    required int puzzleId,
    required List<List<CellState>> grid,
    required int hintsUsed,
    required DateTime startTime,
    DateTime? completedTime,
    required bool isCompleted,
    required int stars,
  });

  /// Get progress for a specific puzzle
  Future<PuzzleState?> getProgress(int puzzleId);
}
