import '../entities/cell_state.dart';

/// Single-line puzzle solver for hint generation
/// Uses left-right overlap method (O(n)) as recommended by Gemini
class PuzzleSolver {
  /// Solve a single line (row or column) and return guaranteed cells
  /// Returns list of (index, CellState) tuples for cells that can be determined
  static List<(int, CellState)> solveLine(
    List<int> clues,
    List<CellState> currentLine,
  ) {
    final n = currentLine.length;
    final results = <(int, CellState)>[];

    // Handle empty line (clue = [0])
    if (clues.isEmpty || (clues.length == 1 && clues[0] == 0)) {
      for (int i = 0; i < n; i++) {
        if (currentLine[i] == CellState.empty) {
          results.add((i, CellState.marked));
        }
      }
      return results;
    }

    // Generate leftmost placement
    final leftmost = _generateLeftmost(clues, n, currentLine);
    if (leftmost == null) return results; // Invalid line

    // Generate rightmost placement
    final rightmost = _generateRightmost(clues, n, currentLine);
    if (rightmost == null) return results; // Invalid line

    // Find guaranteed cells (overlap in both placements)
    for (int i = 0; i < n; i++) {
      if (currentLine[i] != CellState.empty) continue; // Already set

      if (leftmost[i] && rightmost[i]) {
        results.add((i, CellState.filled));
      } else if (!leftmost[i] && !rightmost[i]) {
        results.add((i, CellState.marked));
      }
    }

    return results;
  }

  /// Generate leftmost valid placement of clues
  static List<bool>? _generateLeftmost(
    List<int> clues,
    int n,
    List<CellState> currentLine,
  ) {
    final result = List<bool>.filled(n, false);
    int pos = 0;

    for (int i = 0; i < clues.length; i++) {
      final clue = clues[i];

      // Skip empty cells at start
      while (pos < n && currentLine[pos] == CellState.marked) {
        pos++;
      }

      // Check if we can place this clue
      if (pos + clue > n) return null; // Can't fit

      // Check if placement conflicts with marked cells
      bool canPlace = true;
      for (int j = 0; j < clue; j++) {
        if (currentLine[pos + j] == CellState.marked) {
          canPlace = false;
          break;
        }
      }

      if (!canPlace) {
        // Try to advance position
        while (pos < n && currentLine[pos] != CellState.marked) {
          if (currentLine[pos] == CellState.filled) {
            // Must start this block here
            break;
          }
          pos++;
        }
        if (pos + clue > n) return null;
      }

      // Place the clue
      for (int j = 0; j < clue; j++) {
        result[pos + j] = true;
      }

      pos += clue;

      // Add mandatory gap after block (except last block)
      if (i < clues.length - 1) {
        if (pos >= n) return null; // Need space for gap
        pos++; // Mandatory gap
      }
    }

    // Verify placement matches filled cells
    for (int i = 0; i < n; i++) {
      if (currentLine[i] == CellState.filled && !result[i]) {
        return null; // Placement doesn't cover a filled cell
      }
    }

    return result;
  }

  /// Generate rightmost valid placement of clues
  static List<bool>? _generateRightmost(
    List<int> clues,
    int n,
    List<CellState> currentLine,
  ) {
    final result = List<bool>.filled(n, false);
    int pos = n - 1;

    for (int i = clues.length - 1; i >= 0; i--) {
      final clue = clues[i];

      // Skip empty cells at end
      while (pos >= 0 && currentLine[pos] == CellState.marked) {
        pos--;
      }

      // Check if we can place this clue
      if (pos - clue + 1 < 0) return null; // Can't fit

      // Check if placement conflicts with marked cells
      bool canPlace = true;
      for (int j = 0; j < clue; j++) {
        if (currentLine[pos - j] == CellState.marked) {
          canPlace = false;
          break;
        }
      }

      if (!canPlace) {
        // Try to move position back
        while (pos >= 0 && currentLine[pos] != CellState.marked) {
          if (currentLine[pos] == CellState.filled) {
            // Must end this block here
            break;
          }
          pos--;
        }
        if (pos - clue + 1 < 0) return null;
      }

      // Place the clue
      for (int j = 0; j < clue; j++) {
        result[pos - j] = true;
      }

      pos -= clue;

      // Add mandatory gap before block (except first block)
      if (i > 0) {
        if (pos < 0) return null; // Need space for gap
        pos--; // Mandatory gap
      }
    }

    // Verify placement matches filled cells
    for (int i = 0; i < n; i++) {
      if (currentLine[i] == CellState.filled && !result[i]) {
        return null; // Placement doesn't cover a filled cell
      }
    }

    return result;
  }

  /// Check if puzzle is complete and correct
  static bool isPuzzleComplete(
    List<List<CellState>> grid,
    List<List<bool>> solution,
  ) {
    final size = grid.length;

    for (int i = 0; i < size; i++) {
      for (int j = 0; j < size; j++) {
        final cellState = grid[i][j];
        final shouldBeFilled = solution[i][j];

        if (shouldBeFilled && cellState != CellState.filled) {
          return false;
        }
        if (!shouldBeFilled && cellState == CellState.filled) {
          return false;
        }
      }
    }

    return true;
  }

  /// Get best hint for current puzzle state
  /// Returns (row/col index, is_row, hint_cells) where hint_cells is list of (index, CellState)
  static (int, bool, List<(int, CellState)>)? getBestHint(
    List<List<CellState>> grid,
    List<List<int>> rowClues,
    List<List<int>> colClues,
  ) {
    final size = grid.length;
    int bestScore = 0;
    (int, bool, List<(int, CellState)>)? bestHint;

    // Check all rows
    for (int i = 0; i < size; i++) {
      final hints = solveLine(rowClues[i], grid[i]);
      if (hints.isNotEmpty && hints.length > bestScore) {
        bestScore = hints.length;
        bestHint = (i, true, hints);
      }
    }

    // Check all columns
    for (int j = 0; j < size; j++) {
      final col = [for (int i = 0; i < size; i++) grid[i][j]];
      final hints = solveLine(colClues[j], col);
      if (hints.isNotEmpty && hints.length > bestScore) {
        bestScore = hints.length;
        bestHint = (j, false, hints);
      }
    }

    return bestHint;
  }
}
