import '../../domain/entities/puzzle_state.dart';
import '../../domain/entities/cell_state.dart';
import '../../domain/repositories/progress_repository.dart';
import '../datasources/progress_datasource.dart';

/// Implementation of ProgressRepository
class ProgressRepositoryImpl implements ProgressRepository {
  final ProgressDataSource dataSource;

  ProgressRepositoryImpl({required this.dataSource});

  @override
  Future<void> savePuzzleState(PuzzleState state) async {
    await dataSource.savePuzzleState(state);

    // If completed, save stats
    if (state.isCompleted) {
      await dataSource.savePuzzleStats(
        state.puzzleId,
        state.starRating,
        state.completionTimeSeconds ?? 0,
        state.hintsUsed,
      );

      // Update daily streak
      await updateDailyStreak(DateTime.now());
    }
  }

  @override
  Future<PuzzleState?> loadPuzzleState(int puzzleId) async {
    return await dataSource.loadPuzzleState(puzzleId);
  }

  @override
  Future<Set<int>> getCompletedPuzzleIds() async {
    return await dataSource.getCompletedPuzzleIds();
  }

  @override
  Future<Map<String, dynamic>> getPuzzleStats(int puzzleId) async {
    return await dataSource.getPuzzleStats(puzzleId);
  }

  @override
  Future<int> getDailyStreak() async {
    return await dataSource.getDailyStreak();
  }

  @override
  Future<void> updateDailyStreak(DateTime date) async {
    await dataSource.updateDailyStreak(date);
  }

  @override
  Future<void> clearAllProgress() async {
    await dataSource.clearAllProgress();
  }

  @override
  Future<void> saveProgress({
    required int puzzleId,
    required List<List<CellState>> grid,
    required int hintsUsed,
    required DateTime startTime,
    DateTime? completedTime,
    required bool isCompleted,
    required int stars,
  }) async {
    final puzzleState = PuzzleState(
      puzzleId: puzzleId,
      grid: grid,
      hintsUsed: hintsUsed,
      startTime: startTime,
      completedTime: completedTime,
      isCompleted: isCompleted,
    );

    await savePuzzleState(puzzleState);

    if (isCompleted) {
      await dataSource.savePuzzleStats(
        puzzleId,
        stars,
        completedTime?.difference(startTime).inSeconds ?? 0,
        hintsUsed,
      );
    }
  }

  @override
  Future<PuzzleState?> getProgress(int puzzleId) async {
    return await loadPuzzleState(puzzleId);
  }
}
