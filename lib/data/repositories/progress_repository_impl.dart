import '../../domain/entities/puzzle_state.dart';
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
      final stats = await getPuzzleStats(state.puzzleId);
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
}
