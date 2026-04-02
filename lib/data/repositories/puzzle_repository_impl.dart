import '../../domain/entities/puzzle.dart';
import '../../domain/repositories/puzzle_repository.dart';
import '../datasources/puzzle_datasource.dart';

/// Implementation of PuzzleRepository
class PuzzleRepositoryImpl implements PuzzleRepository {
  final PuzzleDataSource dataSource;

  // Separate pool of puzzles for daily challenges (to avoid overlap with main progress)
  final List<int> _dailyChallengePuzzles = [
    // Medium difficulty puzzles (IDs 41-80 are good candidates)
    41, 42, 43, 44, 45, 46, 47, 48, 49, 50,
    51, 52, 53, 54, 55, 56, 57, 58, 59, 60,
    // ... more puzzle IDs for variety
  ];

  PuzzleRepositoryImpl({required this.dataSource});

  @override
  Future<List<Puzzle>> getAllPuzzles() async {
    final models = await dataSource.loadAllPuzzles();
    return models.map((m) => m.toDomain()).toList();
  }

  @override
  Future<Puzzle?> getPuzzleById(int id) async {
    final model = await dataSource.getPuzzleById(id);
    return model?.toDomain();
  }

  @override
  Future<List<Puzzle>> getPuzzlesBySize(int size) async {
    final models = await dataSource.getPuzzlesBySize(size);
    return models.map((m) => m.toDomain()).toList();
  }

  @override
  Future<List<Puzzle>> getPuzzlesByDifficulty(String difficulty) async {
    final models = await dataSource.getPuzzlesByDifficulty(difficulty);
    return models.map((m) => m.toDomain()).toList();
  }

  @override
  Future<Puzzle> getDailyChallenge(DateTime date) async {
    // Use deterministic puzzle selection based on date
    final daysSinceEpoch = date.difference(DateTime(2026, 1, 1)).inDays;

    // Hash the day count to get a puzzle index
    final hash = (daysSinceEpoch * 2654435761) % _dailyChallengePuzzles.length;
    final puzzleId = _dailyChallengePuzzles[hash];

    final puzzle = await getPuzzleById(puzzleId);
    if (puzzle == null) {
      throw Exception('Daily challenge puzzle not found');
    }

    return puzzle;
  }
}
