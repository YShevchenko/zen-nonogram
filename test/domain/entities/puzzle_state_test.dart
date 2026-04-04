import 'package:flutter_test/flutter_test.dart';
import 'package:nonogram/domain/entities/cell_state.dart';
import 'package:nonogram/domain/entities/puzzle_state.dart';

void main() {
  group('PuzzleState', () {
    test('should create initial state for a puzzle', () {
      final state = PuzzleState.initial(1, 5);

      expect(state.puzzleId, 1);
      expect(state.grid.length, 5);
      expect(state.grid[0].length, 5);
      expect(state.grid[0][0], CellState.empty);
      expect(state.hintsUsed, 0);
      expect(state.isCompleted, false);
      expect(state.completedTime, isNull);
    });

    test('should copy with modifications', () {
      final state = PuzzleState.initial(1, 5);
      final now = DateTime.now();

      final newGrid = List.generate(
        5,
        (_) => List.filled(5, CellState.filled),
      );

      final updated = state.copyWith(
        grid: newGrid,
        hintsUsed: 2,
        completedTime: now,
        isCompleted: true,
      );

      expect(updated.puzzleId, 1); // Unchanged
      expect(updated.grid[0][0], CellState.filled);
      expect(updated.hintsUsed, 2);
      expect(updated.isCompleted, true);
      expect(updated.completedTime, now);
      expect(updated.startTime, state.startTime); // Unchanged
    });

    group('starRating', () {
      test('should return 3 stars for no hints used', () {
        final state = PuzzleState.initial(1, 5);
        expect(state.starRating, 3);
      });

      test('should return 2 stars for 1-2 hints used', () {
        final state1 = PuzzleState.initial(1, 5).copyWith(hintsUsed: 1);
        final state2 = PuzzleState.initial(1, 5).copyWith(hintsUsed: 2);

        expect(state1.starRating, 2);
        expect(state2.starRating, 2);
      });

      test('should return 1 star for 3+ hints used', () {
        final state1 = PuzzleState.initial(1, 5).copyWith(hintsUsed: 3);
        final state2 = PuzzleState.initial(1, 5).copyWith(hintsUsed: 5);

        expect(state1.starRating, 1);
        expect(state2.starRating, 1);
      });
    });

    group('completionTimeSeconds', () {
      test('should return null when not completed', () {
        final state = PuzzleState.initial(1, 5);
        expect(state.completionTimeSeconds, isNull);
      });

      test('should calculate completion time correctly', () {
        final startTime = DateTime.now();
        final completedTime = startTime.add(const Duration(seconds: 120));

        final state = PuzzleState(
          puzzleId: 1,
          grid: List.generate(5, (_) => List.filled(5, CellState.empty)),
          startTime: startTime,
          completedTime: completedTime,
          isCompleted: true,
        );

        expect(state.completionTimeSeconds, 120);
      });

      test('should handle different time durations', () {
        final startTime = DateTime.now();
        final completedTime1 = startTime.add(const Duration(seconds: 30));
        final completedTime2 = startTime.add(const Duration(minutes: 5));

        final state1 = PuzzleState(
          puzzleId: 1,
          grid: List.generate(5, (_) => List.filled(5, CellState.empty)),
          startTime: startTime,
          completedTime: completedTime1,
        );

        final state2 = PuzzleState(
          puzzleId: 2,
          grid: List.generate(5, (_) => List.filled(5, CellState.empty)),
          startTime: startTime,
          completedTime: completedTime2,
        );

        expect(state1.completionTimeSeconds, 30);
        expect(state2.completionTimeSeconds, 300);
      });
    });

    test('should maintain grid size when copying', () {
      final state = PuzzleState.initial(1, 5);
      final updated = state.copyWith(hintsUsed: 1);

      expect(updated.grid.length, 5);
      expect(updated.grid[0].length, 5);
    });

    test('should not mutate original when copying', () {
      final state = PuzzleState.initial(1, 5);
      final originalHints = state.hintsUsed;

      final updated = state.copyWith(hintsUsed: 5);

      expect(state.hintsUsed, originalHints);
      expect(updated.hintsUsed, 5);
    });
  });
}
