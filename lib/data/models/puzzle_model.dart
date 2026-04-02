import '../../domain/entities/puzzle.dart';

/// Data model for Puzzle (with JSON serialization)
class PuzzleModel {
  final int id;
  final int size;
  final List<List<int>> grid;  // 0 or 1
  final List<List<int>> rowClues;
  final List<List<int>> colClues;
  final String difficulty;
  final String category;

  const PuzzleModel({
    required this.id,
    required this.size,
    required this.grid,
    required this.rowClues,
    required this.colClues,
    required this.difficulty,
    required this.category,
  });

  /// From JSON
  factory PuzzleModel.fromJson(Map<String, dynamic> json) {
    return PuzzleModel(
      id: json['id'] as int,
      size: json['size'] as int,
      grid: (json['grid'] as List)
          .map((row) => (row as List).map((cell) => cell as int).toList())
          .toList(),
      rowClues: (json['rowClues'] as List)
          .map((clues) => (clues as List).map((c) => c as int).toList())
          .toList(),
      colClues: (json['colClues'] as List)
          .map((clues) => (clues as List).map((c) => c as int).toList())
          .toList(),
      difficulty: json['difficulty'] as String,
      category: json['category'] as String? ?? '',
    );
  }

  /// Convert to domain entity
  Puzzle toDomain() {
    return Puzzle(
      id: id,
      size: size,
      solution: grid.map((row) => row.map((cell) => cell == 1).toList()).toList(),
      rowClues: rowClues,
      colClues: colClues,
      difficulty: difficulty,
      category: category,
    );
  }
}
