import 'cell_state.dart';

/// Single cell change action for undo/redo
class CellAction {
  final int row;
  final int col;
  final CellState oldValue;
  final CellState newValue;

  const CellAction({
    required this.row,
    required this.col,
    required this.oldValue,
    required this.newValue,
  });
}

/// Compound action (multiple cells changed in one gesture)
class CompoundAction {
  final List<CellAction> actions;

  const CompoundAction(this.actions);
}
