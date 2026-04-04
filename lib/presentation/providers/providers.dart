import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/datasources/progress_datasource.dart';
import '../../data/datasources/puzzle_datasource.dart';
import '../../data/repositories/progress_repository_impl.dart';
import '../../data/repositories/puzzle_repository_impl.dart';
import '../../domain/repositories/progress_repository.dart';
import '../../domain/repositories/puzzle_repository.dart';
import '../../domain/services/puzzle_solver.dart';
import '../../services/ad_service.dart';
import '../../services/iap_service.dart';
import '../../audio_manager.dart';
import 'game_state_notifier.dart';
import 'settings_notifier.dart';

// ============================================================================
// FOUNDATION PROVIDERS
// ============================================================================

/// Must be overridden in main() via ProviderScope(overrides: [...]).
final sharedPrefsProvider = Provider<SharedPreferences>((_) {
  throw UnimplementedError(
    'sharedPrefsProvider must be overridden with an actual SharedPreferences '
    'instance before the app starts.',
  );
});

/// Must be overridden in main() via ProviderScope(overrides: [...]).
final adServiceProvider = Provider<AdService>((_) {
  throw UnimplementedError(
    'adServiceProvider must be overridden with an actual AdService '
    'instance before the app starts.',
  );
});

/// Must be overridden in main() via ProviderScope(overrides: [...]).
final iapServiceProvider = Provider<IAPService>((_) {
  throw UnimplementedError(
    'iapServiceProvider must be overridden with an actual IAPService '
    'instance before the app starts.',
  );
});

/// Must be overridden in main() via ProviderScope(overrides: [...]).
final audioManagerProvider = Provider<AudioManager>((_) {
  throw UnimplementedError(
    'audioManagerProvider must be overridden with an actual AudioManager '
    'instance before the app starts.',
  );
});

// ============================================================================
// DATA SOURCES
// ============================================================================

final puzzleDataSourceProvider = Provider<PuzzleDataSource>((_) {
  return PuzzleDataSource();
});

final progressDataSourceProvider = Provider<ProgressDataSource>((_) {
  return ProgressDataSource();
});

// ============================================================================
// REPOSITORIES
// ============================================================================

final puzzleRepositoryProvider = Provider<PuzzleRepository>((ref) {
  return PuzzleRepositoryImpl(dataSource: ref.watch(puzzleDataSourceProvider));
});

final progressRepositoryProvider = Provider<ProgressRepository>((ref) {
  return ProgressRepositoryImpl(dataSource: ref.watch(progressDataSourceProvider));
});

// ============================================================================
// DOMAIN SERVICES
// ============================================================================

final puzzleSolverProvider = Provider<PuzzleSolver>((_) {
  return PuzzleSolver();
});

// ============================================================================
// STATE NOTIFIERS
// ============================================================================

final gameStateProvider = StateNotifierProvider.autoDispose<GameStateNotifier, GameStateData>((ref) {
  return GameStateNotifier(
    puzzleRepository: ref.watch(puzzleRepositoryProvider),
    progressRepository: ref.watch(progressRepositoryProvider),
    puzzleSolver: ref.watch(puzzleSolverProvider),
    adService: ref.watch(adServiceProvider),
    audioManager: ref.watch(audioManagerProvider),
  );
});

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier(
    sharedPreferences: ref.watch(sharedPrefsProvider),
    audioManager: ref.watch(audioManagerProvider),
  );
});

// ============================================================================
// UI-SPECIFIC PROVIDERS
// ============================================================================

/// Current tool selection (Fill, Mark, Erase)
final currentToolProvider = StateProvider.autoDispose<CellTool>((ref) => CellTool.fill);

/// Available puzzles list
final puzzlesListProvider = FutureProvider<List<PuzzleInfo>>((ref) async {
  final repository = ref.watch(puzzleRepositoryProvider);
  final progressRepo = ref.watch(progressRepositoryProvider);

  final puzzles = await repository.getAllPuzzles();
  final completedIds = await progressRepo.getCompletedPuzzleIds();

  return puzzles.map((puzzle) {
    final isCompleted = completedIds.contains(puzzle.id);
    return PuzzleInfo(
      id: puzzle.id,
      size: puzzle.size,
      difficulty: puzzle.difficulty,
      isCompleted: isCompleted,
      bestStars: isCompleted ? 3 : null, // TODO: Get actual best stars from stats
    );
  }).toList();
});

/// Track if ads are removed
final adsRemovedProvider = Provider<bool>((ref) {
  final iapService = ref.watch(iapServiceProvider);
  return iapService.adsRemoved;
});

// ============================================================================
// ENUMS & DATA CLASSES
// ============================================================================

enum CellTool { fill, mark, erase }

/// Lightweight puzzle info for menu display
class PuzzleInfo {
  final int id;
  final int size;
  final String difficulty;
  final bool isCompleted;
  final int? bestStars;

  const PuzzleInfo({
    required this.id,
    required this.size,
    required this.difficulty,
    this.isCompleted = false,
    this.bestStars,
  });
}
