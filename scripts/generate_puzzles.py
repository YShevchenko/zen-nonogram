#!/usr/bin/env python3
"""
Nonogram Puzzle Generator with Unique Solution Validation

Generates high-quality, line-solvable nonogram puzzles.
Based on Gemini's recommendation: Only ship puzzles that are fully
solvable by iterative single-line solving (no guessing required).
"""

import json
import random
from typing import List, Tuple, Optional
from enum import Enum
from dataclasses import dataclass

class CellState(Enum):
    UNKNOWN = 0
    FILLED = 1
    EMPTY = 2

@dataclass
class Puzzle:
    id: int
    size: int
    grid: List[List[bool]]  # Solution grid (True = filled)
    row_clues: List[List[int]]
    col_clues: List[List[int]]
    difficulty: str
    category: str = ""

# Pattern templates for 5x5 puzzles (recognizable shapes)
PATTERNS_5x5 = [
    # Heart
    [[0,1,0,1,0],
     [1,1,1,1,1],
     [1,1,1,1,1],
     [0,1,1,1,0],
     [0,0,1,0,0]],

    # Star
    [[0,0,1,0,0],
     [0,1,1,1,0],
     [1,1,1,1,1],
     [0,1,0,1,0],
     [1,0,0,0,1]],

    # Tree
    [[0,0,1,0,0],
     [0,1,1,1,0],
     [1,1,1,1,1],
     [0,0,1,0,0],
     [0,1,1,1,0]],

    # House
    [[0,0,1,0,0],
     [0,1,0,1,0],
     [1,1,1,1,1],
     [1,0,0,0,1],
     [1,0,0,0,1]],

    # Cat
    [[1,0,0,0,1],
     [1,0,0,0,1],
     [0,1,0,1,0],
     [0,1,1,1,0],
     [0,0,1,0,0]],

    # Arrow Up
    [[0,0,1,0,0],
     [0,1,1,1,0],
     [1,0,1,0,1],
     [0,0,1,0,0],
     [0,0,1,0,0]],

    # Diamond
    [[0,0,1,0,0],
     [0,1,0,1,0],
     [1,0,0,0,1],
     [0,1,0,1,0],
     [0,0,1,0,0]],

    # Cross
    [[0,0,1,0,0],
     [0,0,1,0,0],
     [1,1,1,1,1],
     [0,0,1,0,0],
     [0,0,1,0,0]],
]

def generate_clues(grid: List[List[bool]]) -> Tuple[List[List[int]], List[List[int]]]:
    """Generate row and column clues from solution grid"""
    size = len(grid)

    # Row clues
    row_clues = []
    for row in grid:
        clue = []
        count = 0
        for cell in row:
            if cell:
                count += 1
            elif count > 0:
                clue.append(count)
                count = 0
        if count > 0:
            clue.append(count)
        row_clues.append(clue if clue else [0])

    # Column clues
    col_clues = []
    for col_idx in range(size):
        clue = []
        count = 0
        for row_idx in range(size):
            if grid[row_idx][col_idx]:
                count += 1
            elif count > 0:
                clue.append(count)
                count = 0
        if count > 0:
            clue.append(count)
        col_clues.append(clue if clue else [0])

    return row_clues, col_clues

def solve_line_left_right(clues: List[int], known_line: List[CellState]) -> List[CellState]:
    """
    Single-line solver using left-right overlap method (O(n))
    Returns updated line with guaranteed cells filled.

    Algorithm:
    1. Compute leftmost valid placement
    2. Compute rightmost valid placement
    3. Intersect: cells filled in BOTH are guaranteed filled
    """
    n = len(known_line)
    if clues == [0]:  # Empty line
        return [CellState.EMPTY] * n

    # Generate leftmost placement
    leftmost = [False] * n
    pos = 0
    for clue_idx, clue in enumerate(clues):
        for i in range(clue):
            leftmost[pos + i] = True
        pos += clue + 1  # Block + mandatory gap

    # Generate rightmost placement
    rightmost = [False] * n
    pos = n - 1
    for clue in reversed(clues):
        for i in range(clue):
            rightmost[pos - i] = True
        pos -= clue + 1

    # Intersect with known constraints
    result = known_line.copy()
    for i in range(n):
        if known_line[i] == CellState.UNKNOWN:
            if leftmost[i] and rightmost[i]:
                result[i] = CellState.FILLED
            elif not leftmost[i] and not rightmost[i]:
                # Check if this position is impossible in ALL placements
                # For now, only mark as empty if clearly impossible
                # More sophisticated check would enumerate all valid placements
                pass

    return result

def solve_line_full(clues: List[int], known_line: List[CellState]) -> List[CellState]:
    """
    Full line solver: enumerate all valid placements and intersect.
    More accurate than left-right method but slower O(n^2).
    """
    n = len(known_line)
    if clues == [0]:
        return [CellState.EMPTY] * n

    # Generate all valid placements
    valid_placements = []

    def backtrack(pos: int, clue_idx: int, current: List[bool]):
        if clue_idx == len(clues):
            # All clues placed, check if valid
            if all(current[i] == (known_line[i] == CellState.FILLED) or known_line[i] == CellState.UNKNOWN
                   for i in range(n) if current[i] or known_line[i] != CellState.UNKNOWN):
                # Check that known EMPTY cells are not filled
                is_valid = True
                for i in range(n):
                    if known_line[i] == CellState.FILLED and not current[i]:
                        is_valid = False
                        break
                    if known_line[i] == CellState.EMPTY and current[i]:
                        is_valid = False
                        break
                if is_valid:
                    valid_placements.append(current.copy())
            return

        clue = clues[clue_idx]
        # Try placing this clue starting at each valid position
        for start in range(pos, n - sum(clues[clue_idx:]) - (len(clues) - clue_idx - 1) + 1):
            # Check if placement is compatible with known cells
            can_place = True
            for i in range(start, start + clue):
                if known_line[i] == CellState.EMPTY:
                    can_place = False
                    break

            # Check gaps before this clue
            if clue_idx > 0 and start > 0:
                if known_line[start - 1] == CellState.FILLED:
                    can_place = False

            if can_place:
                # Place the clue
                new_current = current.copy()
                for i in range(start, start + clue):
                    new_current[i] = True
                backtrack(start + clue + 1, clue_idx + 1, new_current)

    backtrack(0, 0, [False] * n)

    if not valid_placements:
        return known_line  # No valid placement, puzzle is invalid

    # Intersect all valid placements
    result = known_line.copy()
    for i in range(n):
        if known_line[i] == CellState.UNKNOWN:
            if all(placement[i] for placement in valid_placements):
                result[i] = CellState.FILLED
            elif all(not placement[i] for placement in valid_placements):
                result[i] = CellState.EMPTY

    return result

def is_line_solvable(row_clues: List[List[int]], col_clues: List[List[int]]) -> bool:
    """
    Check if puzzle is fully solvable by iterative single-line solving.
    Returns True if SLS completely determines the grid (no guessing needed).
    """
    size = len(row_clues)
    grid = [[CellState.UNKNOWN] * size for _ in range(size)]

    max_iterations = 100
    for iteration in range(max_iterations):
        changed = False

        # Solve rows
        for i in range(size):
            new_row = solve_line_full(row_clues[i], grid[i])
            if new_row != grid[i]:
                grid[i] = new_row
                changed = True

        # Solve columns
        for j in range(size):
            col = [grid[i][j] for i in range(size)]
            new_col = solve_line_full(col_clues[j], col)
            if new_col != col:
                for i in range(size):
                    grid[i][j] = new_col[i]
                changed = True

        if not changed:
            break

    # Check if fully solved
    is_complete = all(
        cell != CellState.UNKNOWN
        for row in grid
        for cell in row
    )

    return is_complete

def generate_random_grid(size: int, density: float = 0.5) -> List[List[bool]]:
    """Generate random grid with given density of filled cells"""
    return [
        [random.random() < density for _ in range(size)]
        for _ in range(size)
    ]

def apply_symmetry(grid: List[List[bool]], symmetry_type: str = "none") -> List[List[bool]]:
    """Apply symmetry to make puzzle more aesthetically pleasing"""
    size = len(grid)

    if symmetry_type == "vertical":
        return [
            [grid[i][j] if j < size // 2 else grid[i][size - 1 - j]
             for j in range(size)]
            for i in range(size)
        ]
    elif symmetry_type == "horizontal":
        return [
            grid[i] if i < size // 2 else grid[size - 1 - i]
            for i in range(size)
        ]
    elif symmetry_type == "both":
        result = [[False] * size for _ in range(size)]
        for i in range((size + 1) // 2):
            for j in range((size + 1) // 2):
                val = grid[i][j]
                result[i][j] = val
                result[i][size - 1 - j] = val
                result[size - 1 - i][j] = val
                result[size - 1 - i][size - 1 - j] = val
        return result

    return grid

def generate_puzzle(puzzle_id: int, size: int, difficulty: str) -> Optional[Puzzle]:
    """Generate a single high-quality puzzle"""

    # For 5x5, use template patterns
    if size == 5 and PATTERNS_5x5:
        grid_data = random.choice(PATTERNS_5x5)
        grid = [[bool(cell) for cell in row] for row in grid_data]
        category = "pattern"
    else:
        # Generate procedural grid
        density = {"easy": 0.4, "medium": 0.5, "hard": 0.6, "expert": 0.65}.get(difficulty, 0.5)
        grid = generate_random_grid(size, density)

        # Apply random symmetry for larger puzzles (makes them prettier)
        if size >= 15:
            symmetry = random.choice(["none", "vertical", "horizontal", "both"])
            grid = apply_symmetry(grid, symmetry)

        category = "procedural"

    row_clues, col_clues = generate_clues(grid)

    # Validate: is it line-solvable?
    if not is_line_solvable(row_clues, col_clues):
        return None  # Reject if not line-solvable

    return Puzzle(
        id=puzzle_id,
        size=size,
        grid=grid,
        row_clues=row_clues,
        col_clues=col_clues,
        difficulty=difficulty,
        category=category
    )

def main():
    """Generate 200 high-quality puzzles"""

    # Distribution: 40 per size (5x5, 10x10, 15x15, 20x20, 25x25)
    # Difficulty distribution per size: 10 easy, 15 medium, 10 hard, 5 expert

    puzzles = []
    puzzle_id = 1

    sizes = [5, 10, 15, 20, 25]
    difficulties = {
        "easy": 10,
        "medium": 15,
        "hard": 10,
        "expert": 5
    }

    print("Generating 200 nonogram puzzles...")
    print("This may take a few minutes for larger puzzles...\n")

    for size in sizes:
        print(f"Generating {size}x{size} puzzles...")
        size_count = 0

        for difficulty, count in difficulties.items():
            diff_count = 0
            attempts = 0
            max_attempts = count * 50  # Give up after 50x attempts

            while diff_count < count and attempts < max_attempts:
                attempts += 1
                puzzle = generate_puzzle(puzzle_id, size, difficulty)

                if puzzle:
                    puzzles.append(puzzle)
                    puzzle_id += 1
                    diff_count += 1
                    size_count += 1
                    print(f"  ✓ {difficulty}: {diff_count}/{count}")

                if attempts % 10 == 0 and attempts > 0:
                    success_rate = (diff_count / attempts) * 100
                    print(f"    (Attempt {attempts}, success rate: {success_rate:.1f}%)")

            if diff_count < count:
                print(f"  ⚠️  Warning: Only generated {diff_count}/{count} {difficulty} puzzles after {attempts} attempts")

        print(f"Completed {size}x{size}: {size_count} puzzles\n")

    # Convert to JSON
    puzzles_json = {
        "puzzles": [
            {
                "id": p.id,
                "size": p.size,
                "grid": [[1 if cell else 0 for cell in row] for row in p.grid],
                "rowClues": p.row_clues,
                "colClues": p.col_clues,
                "difficulty": p.difficulty,
                "category": p.category
            }
            for p in puzzles
        ]
    }

    # Save to file
    output_path = "/Users/yts/lab/planned-games/nonogram/assets/puzzles.json"
    with open(output_path, 'w') as f:
        json.dump(puzzles_json, f, indent=2)

    print(f"\n✅ Successfully generated {len(puzzles)} puzzles")
    print(f"📝 Saved to: {output_path}")
    print(f"\nDistribution:")
    for size in sizes:
        count = sum(1 for p in puzzles if p.size == size)
        print(f"  {size}x{size}: {count} puzzles")

if __name__ == "__main__":
    random.seed(42)  # Reproducible puzzles
    main()
