import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nonogram/domain/entities/cell_state.dart';
import 'package:nonogram/domain/entities/puzzle.dart';
import 'package:nonogram/domain/repositories/puzzle_repository.dart';
import 'package:nonogram/domain/repositories/progress_repository.dart';
import 'package:nonogram/domain/services/puzzle_solver.dart';
import 'package:nonogram/presentation/providers/game_state_notifier.dart';
import 'package:nonogram/services/ad_service.dart';
import 'package:nonogram/audio_manager.dart';

// Mock repositories and services
class MockPuzzleRepository implements PuzzleRepository {
  final Map<int, Puzzle> _puzzles = {
    1: const Puzzle(
      id: 1,
      size: 3,
      solution: [
        [true, false, true],
        [false, true, false],
        [true, false, true],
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
      difficulty: 'easy',
      category: 'test',
    ),
  };

  @override
  Future<Puzzle?> getPuzzleById(int id) async {
    return _puzzles[id];
  }

  @override
  Future<List<Puzzle>> getAllPuzzles() async {
    return _puzzles.values.toList();
  }

  @override
  Future<List<Puzzle>> getPuzzlesByDifficulty(String difficulty) async {
    return _puzzles.values.where((p) => p.difficulty == difficulty).toList();
  }
}

class MockProgressRepository implements ProgressRepository {
  final Map<int, _SavedProgress> _progress = {};

  @override
  Future<_SavedProgress?> getProgress(int puzzleId) async {
    return _progress[puzzleId];
  }

  @override
  Future<void> saveProgress({
    required int puzzleId,
    required List<List<CellState>> grid,
    required int hintsUsed,
    required DateTime startTime,
    DateTime? completedTime,
    bool isCompleted = false,
    int stars = 0,
  }) async {
    _progress[puzzleId] = _SavedProgress(
      grid: grid,
      hintsUsed: hintsUsed,
      startTime: startTime,
      completedTime: completedTime,
      isCompleted: isCompleted,
    );
  }

  @override
  Future<void> clearProgress(int puzzleId) async {
    _progress.remove(puzzleId);
  }

  @override
  Future<List<int>> getCompletedPuzzleIds() async {
    return _progress.entries
        .where((e) => e.value.isCompleted)
        .map((e) => e.key)
        .toList();
  }
}

class _SavedProgress {
  final List<List<CellState>> grid;
  final int hintsUsed;
  final DateTime startTime;
  final DateTime? completedTime;
  final bool isCompleted;

  _SavedProgress({
    required this.grid,
    required this.hintsUsed,
    required this.startTime,
    this.completedTime,
    required this.isCompleted,
  });
}

class MockPuzzleSolver implements PuzzleSolver {
  @override
  (int, bool, List<(int, CellState)>)? getBestHint(
    List<List<CellState>> grid,
    List<List<int>> rowClues,
    List<List<int>> colClues,
  ) {
    // Return a simple hint: first empty cell should be filled
    for (var row = 0; row < grid.length; row++) {
      for (var col = 0; col < grid[row].length; col++) {
        if (grid[row][col] == CellState.empty) {
          return (row, true, [(col, CellState.filled)]);
        }
      }
    }
    return null;
  }

  @override
  bool isPuzzleComplete(
    List<List<CellState>> grid,
    List<List<bool>> solution,
  ) {
    for (var row = 0; row < grid.length; row++) {
      for (var col = 0; col < grid[row].length; col++) {
        final shouldBeFilled = solution[row][col];
        final isFilled = grid[row][col] == CellState.filled;
        if (shouldBeFilled != isFilled) return false;
      }
    }
    return true;
  }
}

class MockAdService implements AdService {
  @override
  Future<void> initialize() async {}

  @override
  void showInterstitialAd() {}

  @override
  Future<bool> showRewardedAd() async => true;

  @override
  void dispose() {}
}

class MockAudioManager implements AudioManager {
  @override
  Future<void> initialize() async {}

  @override
  void playSfx(SoundEffect effect) {}

  @override
  void dispose() {}
}

void main() {
  group('GameStateNotifier', () {
    late MockPuzzleRepository mockPuzzleRepo;
    late MockProgressRepository mockProgressRepo;
    late MockPuzzleSolver mockSolver;
    late MockAdService mockAdService;
    late MockAudioManager mockAudioManager;

    setUp(() {
      mockPuzzleRepo = MockPuzzleRepository();
      mockProgressRepo = MockProgressRepository();
      mockSolver = MockPuzzleSolver();
      mockAdService = MockAdService();
      mockAudioManager = MockAudioManager();
    });

    GameStateNotifier createNotifier() {
      return GameStateNotifier(
        puzzleRepository: mockPuzzleRepo,
        progressRepository: mockProgressRepo,
        puzzleSolver: mockSolver,
        adService: mockAdService,
        audioManager: mockAudioManager,
      );
    }

    test('should initialize with empty state', () {
      final notifier = createNotifier();

      expect(notifier.state.puzzleId, isNull);
      expect(notifier.state.puzzle, isNull);
      expect(notifier.state.grid, isEmpty);
      expect(notifier.state.hintsUsed, 0);
      expect(notifier.state.isCompleted, false);
      expect(notifier.state.isLoading, false);
    });

    test('should load puzzle successfully', () async {
      final notifier = createNotifier();

      await notifier.loadPuzzle(1);

      expect(notifier.state.puzzleId, 1);
      expect(notifier.state.puzzle, isNotNull);
      expect(notifier.state.puzzle!.size, 3);
      expect(notifier.state.grid.length, 3);
      expect(notifier.state.grid[0].length, 3);
      expect(notifier.state.isLoading, false);
      expect(notifier.state.errorMessage, isNull);
    });

    test('should set loading state while loading puzzle', () async {
      final notifier = createNotifier();

      final future = notifier.loadPuzzle(1);

      // Check immediately - should be loading
      expect(notifier.state.isLoading, true);

      await future;

      expect(notifier.state.isLoading, false);
    });

    test('should handle puzzle not found error', () async {
      final notifier = createNotifier();

      await notifier.loadPuzzle(999);

      expect(notifier.state.errorMessage, 'Puzzle not found');
      expect(notifier.state.puzzle, isNull);
    });

    test('should update cell state', () async {
      final notifier = createNotifier();

      await notifier.loadPuzzle(1);

      notifier.updateCell(0, 0, CellState.filled);

      expect(notifier.state.grid[0][0], CellState.filled);
    });

    test('should not update cell when puzzle is completed', () async {
      final notifier = createNotifier();

      await notifier.loadPuzzle(1);

      // Mark as completed manually for test
      notifier.state = notifier.state.copyWith(isCompleted: true);

      final originalGrid = notifier.state.grid;
      notifier.updateCell(0, 0, CellState.filled);

      expect(notifier.state.grid, originalGrid);
    });

    test('should use hint correctly', () async {
      final notifier = createNotifier();

      await notifier.loadPuzzle(1);

      expect(notifier.state.hintsUsed, 0);

      await notifier.useHint();

      expect(notifier.state.hintsUsed, 1);
      expect(notifier.state.grid[0][0], CellState.filled); // First cell should be filled
    });

    test('should not use hint when limit reached', () async {
      final notifier = createNotifier();

      await notifier.loadPuzzle(1);

      // Use 3 hints
      await notifier.useHint();
      await notifier.useHint();
      await notifier.useHint();

      final gridBefore = notifier.state.grid;

      // Try to use 4th hint
      await notifier.useHint();

      expect(notifier.state.hintsUsed, 3);
      expect(notifier.state.grid, gridBefore);
    });

    test('should reset puzzle', () async {
      final notifier = createNotifier();

      await notifier.loadPuzzle(1);

      notifier.updateCell(0, 0, CellState.filled);
      notifier.updateCell(1, 1, CellState.marked);
      await notifier.useHint();

      await notifier.resetPuzzle();

      expect(notifier.state.grid[0][0], CellState.empty);
      expect(notifier.state.grid[1][1], CellState.empty);
      expect(notifier.state.hintsUsed, 0);
      expect(notifier.state.isCompleted, false);
    });

    test('should detect puzzle completion', () async {
      final notifier = createNotifier();

      await notifier.loadPuzzle(1);

      // Fill according to solution
      notifier.updateCell(0, 0, CellState.filled);
      notifier.updateCell(0, 2, CellState.filled);
      notifier.updateCell(1, 1, CellState.filled);
      notifier.updateCell(2, 0, CellState.filled);
      notifier.updateCell(2, 2, CellState.filled);

      expect(notifier.state.isCompleted, true);
      expect(notifier.state.completedTime, isNotNull);
    });

    test('should calculate star rating correctly', () async {
      final notifier = createNotifier();

      await notifier.loadPuzzle(1);

      expect(notifier.state.starRating, 3); // No hints

      await notifier.useHint();
      expect(notifier.state.starRating, 2); // 1 hint

      await notifier.useHint();
      expect(notifier.state.starRating, 2); // 2 hints

      await notifier.useHint();
      expect(notifier.state.starRating, 1); // 3 hints
    });

    test('should save progress automatically after update', () async {
      final notifier = createNotifier();

      await notifier.loadPuzzle(1);
      notifier.updateCell(0, 0, CellState.filled);

      // Give time for async save
      await Future.delayed(const Duration(milliseconds: 100));

      final savedProgress = await mockProgressRepo.getProgress(1);
      expect(savedProgress, isNotNull);
      expect(savedProgress!.grid[0][0], CellState.filled);
    });

    test('should load saved progress when available', () async {
      final notifier = createNotifier();

      // Save progress first
      final savedGrid = List.generate(
        3,
        (i) => List.generate(3, (j) => i == j ? CellState.filled : CellState.empty),
      );

      await mockProgressRepo.saveProgress(
        puzzleId: 1,
        grid: savedGrid,
        hintsUsed: 2,
        startTime: DateTime.now(),
        stars: 2,
      );

      // Load puzzle
      await notifier.loadPuzzle(1);

      expect(notifier.state.grid[0][0], CellState.filled);
      expect(notifier.state.grid[1][1], CellState.filled);
      expect(notifier.state.hintsUsed, 2);
    });

    test('should clear game state', () async {
      final notifier = createNotifier();

      await notifier.loadPuzzle(1);
      notifier.updateCell(0, 0, CellState.filled);

      notifier.clearGame();

      expect(notifier.state.puzzleId, isNull);
      expect(notifier.state.puzzle, isNull);
      expect(notifier.state.grid, isEmpty);
      expect(notifier.state.isLoading, false);
      expect(notifier.state.errorMessage, isNull);
    });

    test('should check if game is ready', () async {
      final notifier = createNotifier();

      expect(notifier.state.isReady, false);

      await notifier.loadPuzzle(1);

      expect(notifier.state.isReady, true);
    });
  });
}
