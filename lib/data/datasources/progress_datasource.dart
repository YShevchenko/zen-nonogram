import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/entities/puzzle_state.dart';
import '../../domain/entities/cell_state.dart';

/// Data source for user progress using Hive
class ProgressDataSource {
  static const String _progressBoxName = 'puzzle_progress';
  static const String _statsBoxName = 'puzzle_stats';
  static const String _streakKey = 'daily_streak';
  // ignore: unused_field
  static const String _lastPlayedKey = 'last_played_date';

  late Box<Map> _progressBox;
  late Box<Map> _statsBox;

  /// Initialize Hive and open boxes
  Future<void> initialize() async {
    await Hive.initFlutter();

    _progressBox = await Hive.openBox<Map>(_progressBoxName);
    _statsBox = await Hive.openBox<Map>(_statsBoxName);
  }

  /// Save puzzle state
  Future<void> savePuzzleState(PuzzleState state) async {
    final data = {
      'puzzleId': state.puzzleId,
      'grid': state.grid
          .map((row) => row.map((cell) => cell.index).toList())
          .toList(),
      'hintsUsed': state.hintsUsed,
      'startTime': state.startTime.toIso8601String(),
      'completedTime': state.completedTime?.toIso8601String(),
      'isCompleted': state.isCompleted,
    };

    await _progressBox.put('puzzle_${state.puzzleId}', data);
  }

  /// Load puzzle state
  Future<PuzzleState?> loadPuzzleState(int puzzleId) async {
    final data = _progressBox.get('puzzle_$puzzleId');
    if (data == null) return null;

    try {
      return PuzzleState(
        puzzleId: data['puzzleId'] as int,
        grid: (data['grid'] as List)
            .map((row) => (row as List)
                .map((index) => CellState.values[index as int])
                .toList())
            .toList(),
        hintsUsed: data['hintsUsed'] as int,
        startTime: DateTime.parse(data['startTime'] as String),
        completedTime: data['completedTime'] != null
            ? DateTime.parse(data['completedTime'] as String)
            : null,
        isCompleted: data['isCompleted'] as bool,
      );
    } catch (e) {
      return null;
    }
  }

  /// Get all completed puzzle IDs
  Future<Set<int>> getCompletedPuzzleIds() async {
    final completedIds = <int>{};

    for (final key in _progressBox.keys) {
      final data = _progressBox.get(key);
      if (data != null && data['isCompleted'] == true) {
        completedIds.add(data['puzzleId'] as int);
      }
    }

    return completedIds;
  }

  /// Save completion stats for a puzzle
  Future<void> savePuzzleStats(
    int puzzleId,
    int stars,
    int timeSeconds,
    int hintsUsed,
  ) async {
    final existing = _statsBox.get('stats_$puzzleId');
    final bestTime = existing?['bestTime'] as int?;
    final bestStars = existing?['bestStars'] as int?;

    final data = {
      'puzzleId': puzzleId,
      'stars': stars,
      'bestStars': (bestStars == null || stars > bestStars) ? stars : bestStars,
      'timeSeconds': timeSeconds,
      'bestTime': (bestTime == null || timeSeconds < bestTime)
          ? timeSeconds
          : bestTime,
      'hintsUsed': hintsUsed,
      'completedAt': DateTime.now().toIso8601String(),
    };

    await _statsBox.put('stats_$puzzleId', data);
  }

  /// Get puzzle stats
  Future<Map<String, dynamic>> getPuzzleStats(int puzzleId) async {
    final data = _statsBox.get('stats_$puzzleId');
    if (data == null) {
      return {
        'puzzleId': puzzleId,
        'stars': 0,
        'bestStars': 0,
        'timeSeconds': 0,
        'bestTime': 0,
        'hintsUsed': 0,
      };
    }

    return Map<String, dynamic>.from(data);
  }

  /// Get daily streak
  Future<int> getDailyStreak() async {
    final streakData = _statsBox.get(_streakKey);
    if (streakData == null) return 0;

    final lastPlayed = streakData['lastPlayed'] as String?;
    if (lastPlayed == null) return 0;

    final lastDate = DateTime.parse(lastPlayed);
    final today = DateTime.now();
    final diff = today.difference(lastDate).inDays;

    if (diff > 1) {
      return 0; // Streak broken
    }

    return streakData['streak'] as int? ?? 0;
  }

  /// Update daily streak
  Future<void> updateDailyStreak(DateTime date) async {
    final currentStreak = await getDailyStreak();
    final streakData = _statsBox.get(_streakKey);
    final lastPlayed = streakData?['lastPlayed'] as String?;

    int newStreak = currentStreak;

    if (lastPlayed != null) {
      final lastDate = DateTime.parse(lastPlayed);
      final diff = date.difference(lastDate).inDays;

      if (diff == 1) {
        // Consecutive day
        newStreak = currentStreak + 1;
      } else if (diff == 0) {
        // Same day, no change
        return;
      } else {
        // Streak broken, restart
        newStreak = 1;
      }
    } else {
      newStreak = 1;
    }

    await _statsBox.put(_streakKey, {
      'streak': newStreak,
      'lastPlayed': date.toIso8601String(),
    });
  }

  /// Clear all progress
  Future<void> clearAllProgress() async {
    await _progressBox.clear();
    await _statsBox.clear();
  }
}
