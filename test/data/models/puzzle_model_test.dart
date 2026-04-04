import 'package:flutter_test/flutter_test.dart';
import 'package:nonogram/data/models/puzzle_model.dart';

void main() {
  group('PuzzleModel', () {
    test('should create from JSON correctly', () {
      final json = {
        'id': 1,
        'size': 5,
        'grid': [
          [1, 0, 1, 0, 1],
          [0, 1, 0, 1, 0],
          [1, 0, 1, 0, 1],
          [0, 1, 0, 1, 0],
          [1, 0, 1, 0, 1],
        ],
        'rowClues': [
          [3],
          [2],
          [3],
          [2],
          [3],
        ],
        'colClues': [
          [3],
          [2],
          [3],
          [2],
          [3],
        ],
        'difficulty': 'easy',
        'category': 'patterns',
      };

      final model = PuzzleModel.fromJson(json);

      expect(model.id, 1);
      expect(model.size, 5);
      expect(model.grid.length, 5);
      expect(model.grid[0].length, 5);
      expect(model.grid[0][0], 1);
      expect(model.grid[0][1], 0);
      expect(model.rowClues.length, 5);
      expect(model.rowClues[0], [3]);
      expect(model.colClues.length, 5);
      expect(model.difficulty, 'easy');
      expect(model.category, 'patterns');
    });

    test('should handle missing category field', () {
      final json = {
        'id': 1,
        'size': 5,
        'grid': [
          [1, 0, 1, 0, 1],
          [0, 1, 0, 1, 0],
          [1, 0, 1, 0, 1],
          [0, 1, 0, 1, 0],
          [1, 0, 1, 0, 1],
        ],
        'rowClues': [
          [3],
          [2],
          [3],
          [2],
          [3],
        ],
        'colClues': [
          [3],
          [2],
          [3],
          [2],
          [3],
        ],
        'difficulty': 'easy',
      };

      final model = PuzzleModel.fromJson(json);

      expect(model.category, '');
    });

    test('should convert to domain entity correctly', () {
      final model = const PuzzleModel(
        id: 1,
        size: 3,
        grid: [
          [1, 0, 1],
          [0, 1, 0],
          [1, 0, 1],
        ],
        rowClues: [
          [1, 1],
          [1],
          [1, 1],
        ],
        colClues: [
          [1, 1],
          [1],
          [1, 1],
        ],
        difficulty: 'medium',
        category: 'test',
      );

      final domain = model.toDomain();

      expect(domain.id, 1);
      expect(domain.size, 3);
      expect(domain.solution.length, 3);
      expect(domain.solution[0].length, 3);
      expect(domain.solution[0][0], true);  // 1 -> true
      expect(domain.solution[0][1], false); // 0 -> false
      expect(domain.solution[0][2], true);  // 1 -> true
      expect(domain.rowClues, model.rowClues);
      expect(domain.colClues, model.colClues);
      expect(domain.difficulty, 'medium');
      expect(domain.category, 'test');
    });

    test('should handle complex clues', () {
      final json = {
        'id': 2,
        'size': 10,
        'grid': List.generate(10, (i) => List.filled(10, 1)),
        'rowClues': [
          [10],
          [5, 3],
          [2, 2, 2],
          [1, 1, 1, 1],
          [10],
          [10],
          [1, 1, 1, 1],
          [2, 2, 2],
          [5, 3],
          [10],
        ],
        'colClues': [
          [10],
          [5, 3],
          [2, 2, 2],
          [1, 1, 1, 1],
          [10],
          [10],
          [1, 1, 1, 1],
          [2, 2, 2],
          [5, 3],
          [10],
        ],
        'difficulty': 'hard',
        'category': 'complex',
      };

      final model = PuzzleModel.fromJson(json);

      expect(model.rowClues[1], [5, 3]);
      expect(model.rowClues[2], [2, 2, 2]);
      expect(model.rowClues[3], [1, 1, 1, 1]);
      expect(model.colClues[1], [5, 3]);
      expect(model.difficulty, 'hard');
    });

    test('should handle small puzzles', () {
      final json = {
        'id': 3,
        'size': 3,
        'grid': [
          [1, 0, 1],
          [0, 1, 0],
          [1, 0, 1],
        ],
        'rowClues': [
          [1, 1],
          [1],
          [1, 1],
        ],
        'colClues': [
          [1, 1],
          [1],
          [1, 1],
        ],
        'difficulty': 'easy',
        'category': 'beginner',
      };

      final model = PuzzleModel.fromJson(json);
      final domain = model.toDomain();

      expect(model.size, 3);
      expect(domain.size, 3);
      expect(domain.solution.length, 3);
      expect(domain.solution[0].length, 3);
    });

    test('should handle large puzzles', () {
      final json = {
        'id': 4,
        'size': 15,
        'grid': List.generate(15, (i) => List.filled(15, i % 2)),
        'rowClues': List.generate(15, (i) => [i + 1]),
        'colClues': List.generate(15, (i) => [i + 1]),
        'difficulty': 'expert',
        'category': 'large',
      };

      final model = PuzzleModel.fromJson(json);

      expect(model.size, 15);
      expect(model.grid.length, 15);
      expect(model.grid[0].length, 15);
      expect(model.rowClues.length, 15);
      expect(model.colClues.length, 15);
    });
  });
}
