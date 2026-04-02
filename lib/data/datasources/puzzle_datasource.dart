import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/puzzle_model.dart';

/// Data source for loading puzzles from JSON bundle
class PuzzleDataSource {
  List<PuzzleModel>? _cachedPuzzles;

  /// Load all puzzles from bundled JSON
  Future<List<PuzzleModel>> loadAllPuzzles() async {
    if (_cachedPuzzles != null) {
      return _cachedPuzzles!;
    }

    try {
      final jsonString = await rootBundle.loadString('assets/puzzles.json');
      final jsonData = json.decode(jsonString) as Map<String, dynamic>;
      final puzzlesList = jsonData['puzzles'] as List;

      _cachedPuzzles = puzzlesList
          .map((p) => PuzzleModel.fromJson(p as Map<String, dynamic>))
          .toList();

      return _cachedPuzzles!;
    } catch (e) {
      throw Exception('Failed to load puzzles: $e');
    }
  }

  /// Get puzzle by ID
  Future<PuzzleModel?> getPuzzleById(int id) async {
    final puzzles = await loadAllPuzzles();
    try {
      return puzzles.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get puzzles by size
  Future<List<PuzzleModel>> getPuzzlesBySize(int size) async {
    final puzzles = await loadAllPuzzles();
    return puzzles.where((p) => p.size == size).toList();
  }

  /// Get puzzles by difficulty
  Future<List<PuzzleModel>> getPuzzlesByDifficulty(String difficulty) async {
    final puzzles = await loadAllPuzzles();
    return puzzles.where((p) => p.difficulty == difficulty).toList();
  }
}
