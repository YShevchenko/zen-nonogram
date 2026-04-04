import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/puzzle.dart';
import '../../domain/entities/cell_state.dart';
import '../../domain/repositories/puzzle_repository.dart';
import '../../domain/repositories/progress_repository.dart';
import '../../domain/services/puzzle_solver.dart';
import '../../services/ad_service.dart';
import '../../audio_manager.dart';

// ============================================================================
// GAME STATE DATA
// ============================================================================

class GameStateData {
  final int? puzzleId;
  final Puzzle? puzzle;
  final List<List<CellState>> grid;
  final int hintsUsed;
  final DateTime? startTime;
  final DateTime? completedTime;
  final bool isCompleted;
  final bool isLoading;
  final String? errorMessage;

  const GameStateData({
    this.puzzleId,
    this.puzzle,
    this.grid = const [],
    this.hintsUsed = 0,
    this.startTime,
    this.completedTime,
    this.isCompleted = false,
    this.isLoading = false,
    this.errorMessage,
  });

  /// Create initial empty state
  factory GameStateData.initial() {
    return const GameStateData();
  }

  /// Create loading state
  factory GameStateData.loading() {
    return const GameStateData(isLoading: true);
  }

  /// Create error state
  factory GameStateData.error(String message) {
    return GameStateData(errorMessage: message);
  }

  /// Copy with modifications
  GameStateData copyWith({
    int? puzzleId,
    Puzzle? puzzle,
    List<List<CellState>>? grid,
    int? hintsUsed,
    DateTime? startTime,
    DateTime? completedTime,
    bool? isCompleted,
    bool? isLoading,
    String? errorMessage,
  }) {
    return GameStateData(
      puzzleId: puzzleId ?? this.puzzleId,
      puzzle: puzzle ?? this.puzzle,
      grid: grid ?? this.grid,
      hintsUsed: hintsUsed ?? this.hintsUsed,
      startTime: startTime ?? this.startTime,
      completedTime: completedTime ?? this.completedTime,
      isCompleted: isCompleted ?? this.isCompleted,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  /// Calculate star rating based on hints used
  int get starRating {
    if (hintsUsed == 0) return 3;
    if (hintsUsed <= 2) return 2;
    return 1;
  }

  /// Get completion time in seconds
  int? get completionTimeSeconds {
    if (completedTime == null || startTime == null) return null;
    return completedTime!.difference(startTime!).inSeconds;
  }

  /// Check if game is ready to play
  bool get isReady => puzzle != null && !isLoading && errorMessage == null;
}

// ============================================================================
// GAME STATE NOTIFIER
// ============================================================================

class GameStateNotifier extends StateNotifier<GameStateData> {
  final PuzzleRepository puzzleRepository;
  final ProgressRepository progressRepository;
  final PuzzleSolver puzzleSolver;
  final AdService adService;
  final AudioManager audioManager;

  GameStateNotifier({
    required this.puzzleRepository,
    required this.progressRepository,
    required this.puzzleSolver,
    required this.adService,
    required this.audioManager,
  }) : super(GameStateData.initial());

  /// Load a puzzle by ID
  Future<void> loadPuzzle(int puzzleId) async {
    state = GameStateData.loading();

    try {
      final puzzle = await puzzleRepository.getPuzzleById(puzzleId);

      if (puzzle == null) {
        state = GameStateData.error('Puzzle not found');
        return;
      }

      // Try to load saved progress
      final savedProgress = await progressRepository.getProgress(puzzleId);

      final grid = savedProgress != null
          ? savedProgress.grid
          : _createEmptyGrid(puzzle.size);

      state = GameStateData(
        puzzleId: puzzleId,
        puzzle: puzzle,
        grid: grid,
        hintsUsed: savedProgress?.hintsUsed ?? 0,
        startTime: savedProgress?.startTime ?? DateTime.now(),
        isCompleted: savedProgress?.isCompleted ?? false,
        completedTime: savedProgress?.completedTime,
      );
    } catch (e) {
      state = GameStateData.error('Failed to load puzzle: $e');
    }
  }

  /// Update a single cell
  void updateCell(int row, int col, CellState newState) {
    if (state.puzzle == null || state.isCompleted) return;

    final newGrid = List.generate(
      state.grid.length,
      (i) => List<CellState>.from(state.grid[i]),
    );

    newGrid[row][col] = newState;

    state = state.copyWith(grid: newGrid);

    // Play sound effect
    audioManager.playSfx(SoundEffect.tap);

    // Auto-save progress
    _saveProgress();

    // Check if puzzle is complete
    _checkCompletion();
  }

  /// Use a hint
  Future<void> useHint() async {
    if (state.puzzle == null || state.isCompleted || state.hintsUsed >= 3) {
      return;
    }

    final hint = puzzleSolver.getBestHint(
      state.grid,
      state.puzzle!.rowClues,
      state.puzzle!.colClues,
    );

    if (hint != null) {
      final (lineIndex, isRow, cells) = hint;

      if (cells.isNotEmpty) {
        final (index, cellState) = cells.first;

        // Update the cell
        final row = isRow ? lineIndex : index;
        final col = isRow ? index : lineIndex;

        updateCell(row, col, cellState);

        // Increment hints used
        state = state.copyWith(hintsUsed: state.hintsUsed + 1);

        // Play sound
        audioManager.playSfx(SoundEffect.achievement);

        // Save progress
        await _saveProgress();
      }
    }
  }

  /// Reset current puzzle
  Future<void> resetPuzzle() async {
    if (state.puzzle == null) return;

    final emptyGrid = _createEmptyGrid(state.puzzle!.size);

    state = state.copyWith(
      grid: emptyGrid,
      hintsUsed: 0,
      startTime: DateTime.now(),
      isCompleted: false,
      completedTime: null,
    );

    await _saveProgress();
  }

  /// Check if puzzle is complete
  void _checkCompletion() {
    if (state.puzzle == null || state.isCompleted) return;

    final isComplete = puzzleSolver.isPuzzleComplete(
      state.grid,
      state.puzzle!.solution,
    );

    if (isComplete) {
      state = state.copyWith(
        isCompleted: true,
        completedTime: DateTime.now(),
      );

      // Play success sound
      audioManager.playSfx(SoundEffect.success);

      // Save completion
      _saveProgress();

      // Show interstitial ad
      adService.showInterstitialAd();
    }
  }

  /// Save current progress
  Future<void> _saveProgress() async {
    if (state.puzzleId == null) return;

    await progressRepository.saveProgress(
      puzzleId: state.puzzleId!,
      grid: state.grid,
      hintsUsed: state.hintsUsed,
      startTime: state.startTime ?? DateTime.now(),
      completedTime: state.completedTime,
      isCompleted: state.isCompleted,
      stars: state.starRating,
    );
  }

  /// Create an empty grid
  List<List<CellState>> _createEmptyGrid(int size) {
    return List.generate(
      size,
      (_) => List.filled(size, CellState.empty),
    );
  }

  /// Clear current game state
  void clearGame() {
    state = GameStateData.initial();
  }
}
