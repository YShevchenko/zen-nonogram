import 'package:flutter/material.dart';
import '../../domain/entities/puzzle.dart';
import '../../domain/entities/puzzle_state.dart';
import '../../domain/entities/cell_state.dart';
import '../../core/theme/app_theme.dart';

class NonogramGridPainter extends CustomPainter {
  final Puzzle puzzle;
  final PuzzleState state;

  NonogramGridPainter({
    required this.puzzle,
    required this.state,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gridSize = puzzle.size;

    // Calculate sizes
    final clueAreaWidth = 60.0;
    final clueAreaHeight = 60.0;
    final availableWidth = size.width - clueAreaWidth;
    final availableHeight = size.height - clueAreaHeight;
    final cellSize = (availableWidth / gridSize).clamp(20.0, 60.0);

    // Draw column clues
    _drawColumnClues(canvas, cellSize, clueAreaWidth, clueAreaHeight);

    // Draw row clues
    _drawRowClues(canvas, cellSize, clueAreaWidth, clueAreaHeight);

    // Draw grid cells
    _drawGrid(canvas, cellSize, clueAreaWidth, clueAreaHeight);

    // Draw grid lines
    _drawGridLines(canvas, cellSize, clueAreaWidth, clueAreaHeight);
  }

  void _drawColumnClues(
    Canvas canvas,
    double cellSize,
    double clueAreaWidth,
    double clueAreaHeight,
  ) {
    final gridSize = puzzle.size;
    final textPaint = TextPainter(
      textDirection: TextDirection.ltr,
    );

    for (int col = 0; col < gridSize; col++) {
      final clues = puzzle.colClues[col];
      final x = clueAreaWidth + col * cellSize + cellSize / 2;

      for (int i = 0; i < clues.length; i++) {
        final clueY = clueAreaHeight - (clues.length - i) * 14 - 5;

        textPaint.text = TextSpan(
          text: '${clues[i]}',
          style: const TextStyle(
            color: AppTheme.clueActive,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        );

        textPaint.layout();
        textPaint.paint(
          canvas,
          Offset(x - textPaint.width / 2, clueY),
        );
      }
    }
  }

  void _drawRowClues(
    Canvas canvas,
    double cellSize,
    double clueAreaWidth,
    double clueAreaHeight,
  ) {
    final gridSize = puzzle.size;
    final textPaint = TextPainter(
      textDirection: TextDirection.ltr,
    );

    for (int row = 0; row < gridSize; row++) {
      final clues = puzzle.rowClues[row];
      final y = clueAreaHeight + row * cellSize + cellSize / 2;

      double x = clueAreaWidth - 10;
      for (int i = clues.length - 1; i >= 0; i--) {
        textPaint.text = TextSpan(
          text: '${clues[i]}',
          style: const TextStyle(
            color: AppTheme.clueActive,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        );

        textPaint.layout();
        x -= textPaint.width + 4;
        textPaint.paint(
          canvas,
          Offset(x, y - textPaint.height / 2),
        );
      }
    }
  }

  void _drawGrid(
    Canvas canvas,
    double cellSize,
    double clueAreaWidth,
    double clueAreaHeight,
  ) {
    final gridSize = puzzle.size;

    for (int row = 0; row < gridSize; row++) {
      for (int col = 0; col < gridSize; col++) {
        final x = clueAreaWidth + col * cellSize;
        final y = clueAreaHeight + row * cellSize;
        final cellState = state.grid[row][col];

        // Draw cell background
        final cellPaint = Paint();
        if (cellState == CellState.filled) {
          cellPaint.color = AppTheme.gridFilled;
        } else if (cellState == CellState.marked) {
          cellPaint.color = AppTheme.gridEmpty;
        } else {
          cellPaint.color = AppTheme.gridEmpty;
        }

        canvas.drawRect(
          Rect.fromLTWH(x, y, cellSize, cellSize),
          cellPaint,
        );

        // Draw X for marked cells
        if (cellState == CellState.marked) {
          final xPaint = Paint()
            ..color = AppTheme.gridMarked
            ..strokeWidth = 2.0
            ..style = PaintingStyle.stroke;

          final padding = cellSize * 0.2;
          canvas.drawLine(
            Offset(x + padding, y + padding),
            Offset(x + cellSize - padding, y + cellSize - padding),
            xPaint,
          );
          canvas.drawLine(
            Offset(x + cellSize - padding, y + padding),
            Offset(x + padding, y + cellSize - padding),
            xPaint,
          );
        }
      }
    }
  }

  void _drawGridLines(
    Canvas canvas,
    double cellSize,
    double clueAreaWidth,
    double clueAreaHeight,
  ) {
    final gridSize = puzzle.size;
    final gridWidth = gridSize * cellSize;
    final gridHeight = gridSize * cellSize;

    // Draw thin lines
    final thinPaint = Paint()
      ..color = AppTheme.gridLine
      ..strokeWidth = 1.0;

    for (int i = 0; i <= gridSize; i++) {
      // Vertical lines
      final x = clueAreaWidth + i * cellSize;
      canvas.drawLine(
        Offset(x, clueAreaHeight),
        Offset(x, clueAreaHeight + gridHeight),
        thinPaint,
      );

      // Horizontal lines
      final y = clueAreaHeight + i * cellSize;
      canvas.drawLine(
        Offset(clueAreaWidth, y),
        Offset(clueAreaWidth + gridWidth, y),
        thinPaint,
      );
    }

    // Draw bold lines every 5 cells
    final boldPaint = Paint()
      ..color = AppTheme.gridLineBold
      ..strokeWidth = 2.0;

    for (int i = 0; i <= gridSize; i += 5) {
      // Vertical lines
      final x = clueAreaWidth + i * cellSize;
      canvas.drawLine(
        Offset(x, clueAreaHeight),
        Offset(x, clueAreaHeight + gridHeight),
        boldPaint,
      );

      // Horizontal lines
      final y = clueAreaHeight + i * cellSize;
      canvas.drawLine(
        Offset(clueAreaWidth, y),
        Offset(clueAreaWidth + gridWidth, y),
        boldPaint,
      );
    }
  }

  @override
  bool shouldRepaint(NonogramGridPainter oldDelegate) {
    return state != oldDelegate.state;
  }
}
