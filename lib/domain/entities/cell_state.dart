/// Cell state in the puzzle grid
enum CellState {
  empty,   // User marked as empty (no fill)
  filled,  // User filled the cell
  marked,  // User marked with X (definitely empty)
}
