import '../entities/puzzle.dart';

/// Repository interface for puzzle data access
abstract class PuzzleRepository {
  /// Load all puzzles from storage
  Future<List<Puzzle>> getAllPuzzles();

  /// Get puzzle by ID
  Future<Puzzle?> getPuzzleById(int id);

  /// Get puzzles filtered by size
  Future<List<Puzzle>> getPuzzlesBySize(int size);

  /// Get puzzles filtered by difficulty
  Future<List<Puzzle>> getPuzzlesByDifficulty(String difficulty);

  /// Get daily challenge puzzle for a given date
  Future<Puzzle> getDailyChallenge(DateTime date);
}
