import '../entities/puzzle_state.dart';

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
}
