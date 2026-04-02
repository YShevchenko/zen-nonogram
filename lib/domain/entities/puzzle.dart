/// Nonogram puzzle entity (domain model)
class Puzzle {
  final int id;
  final int size;
  final List<List<bool>> solution;  // True = filled in solution
  final List<List<int>> rowClues;
  final List<List<int>> colClues;
  final String difficulty;
  final String category;

  const Puzzle({
    required this.id,
    required this.size,
    required this.solution,
    required this.rowClues,
    required this.colClues,
    required this.difficulty,
    required this.category,
  });
}
