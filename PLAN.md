# Nonogram (Picross) - Implementation Plan

## Market Research Summary

### Competitor Analysis
**Top Apps:**
- [Nonogram.com](https://play.google.com/store/apps/details?id=com.easybrain.nonogram) - Polished but ad-heavy
- [Nonograms Katana](https://play.google.com/store/apps/details?id=com.ucdevs.jcross) - 1001 puzzles, cloud save
- [Pixelogic](https://pixelogic.app/) - Zoom feature for large puzzles
- [Nonogram.com reviews](https://justuseapp.com/en/app/1452992954/nonogram-com-number-puzzle/reviews)

### Critical User Pain Points (MUST FIX)
1. **Excessive ads** - Ads between every puzzle kills flow state
2. **Poor tap precision** - Hard to tap correct square, accidental marks cause lives loss
3. **Frustrating lives system** - Penalizes exploration and learning
4. **Poor color contrast** - Clue numbers hard to read
5. **Locked selections** - Can't undo first tap, frustrating for corrections
6. **Repetitive puzzles** - Many identical or very similar puzzles
7. **Migraine-inducing banner ads** - Rapidly moving GIFs

### Features Users Love
✅ Cloud save for progress
✅ Daily challenges with rewards
✅ Multiple difficulty levels (5x5 to 25x25)
✅ Zoom for large puzzles
✅ Auto-save
✅ Achievements and leaderboards
✅ Puzzle creator/sharing

### Algorithm Insights
- Single-line solving is most common technique ([Wikipedia](https://en.wikipedia.org/wiki/Nonogram))
- NP-complete problem ([ScienceDirect paper](https://www.sciencedirect.com/science/article/pii/S0166218X14000080))
- Priority queue for efficient line solving
- Need quality puzzle generation (not random noise)

---

## Product Differentiation

### Core Value Proposition
**"Zen Nonogram - Pure puzzle flow without interruptions"**

**What Makes This Different:**
1. **Zero interruptions** - No ads between puzzles, only rewarded video for hints
2. **Forgiving gameplay** - No lives system, unlimited undo, encourage exploration
3. **High-contrast UI** - Bold clue numbers, clear visual feedback
4. **Smart tap zones** - Generous hit areas, haptic feedback on correct taps
5. **Quality puzzle library** - 500 handcrafted puzzles, never repetitive
6. **Progressive difficulty** - Smooth learning curve from 5x5 to 25x25
7. **Daily Challenge** - Viral mechanic like Wordle for retention
8. **Offline-first** - 100% works without internet

---

## Technical Architecture

### Clean Architecture (3 Layers)
```
Domain Layer (Pure Dart)
  ↓ depends on abstractions
Data Layer (SQLite + Hive)
  ↓ provides implementations
Presentation Layer (Riverpod + Flutter)
```

### Key Technologies
- Flutter 3.x (Dart 3.x)
- sqflite (prepopulated puzzles database)
- hive (progress tracking)
- flutter_riverpod (state + DI)
- vibration (haptic feedback)
- share_plus (Daily Challenge sharing)

### Core Entities
```dart
class Puzzle {
  final int id;
  final int size;              // 5, 10, 15, 20, 25
  final List<List<bool>> grid; // Solution grid
  final List<List<int>> rowClues;
  final List<List<int>> colClues;
  final String difficulty;     // easy, medium, hard, expert
  final String? imageName;     // Optional descriptive name
}

class PuzzleState {
  final int puzzleId;
  final List<List<CellState>> grid;
  final int hintsUsed;
  final DateTime startTime;
  final bool completed;
}

enum CellState { empty, filled, marked }
```

### Puzzle Generation Strategy

**NOT random generation** - Random grids produce ugly, ambiguous puzzles.

**Instead: Pre-generate 500 quality puzzles**
1. Start with simple recognizable patterns (heart, star, tree, etc.)
2. Use pattern templates + variations
3. Validate each puzzle:
   - Has unique solution (no ambiguity)
   - Solvable with pure logic (no guessing)
   - Aesthetically pleasing result
4. Store in SQLite database bundled with app

### Puzzle Solving Algorithm (for hints)
```
function solveRow(clues, currentState):
  Generate all possible placements of clues
  Filter placements that match currentState
  Intersect all valid placements
  Return guaranteed cells
```

---

## Core Features

### FR-001: Main Menu
- Current puzzle progress display
- Play button (resume or start new)
- Puzzle gallery (browse by difficulty)
- Daily Challenge button
- Settings button

### FR-002: Puzzle Gallery
- Grid view of all puzzles grouped by size (5x5, 10x10, etc.)
- Visual preview of completed puzzles (unlocked after solving)
- Lock icons for uncompleted puzzles (show size only)
- Filter by difficulty, size
- Progress indicator (X/500 completed)

### FR-003: Puzzle Player
**Generous Tap Zones:**
- Each cell has 120% hit area (overlapping boundaries)
- Haptic feedback on every tap (light for mark, medium for fill)
- Visual ripple effect on tap
- Tap modes: Fill, Mark X, Erase (cycle with mode button or long-press)

**Smart Controls:**
- Drag to paint multiple cells (fill or mark)
- Pinch to zoom (for 20x25 puzzles)
- Auto-scroll when dragging near edges
- Undo/Redo buttons (unlimited history)
- No lives system - explore freely!

**Visual Clarity:**
- High contrast clue numbers (#FFFFFF on #131313 background)
- Completed clues strikethrough (visual progress)
- Grid lines: Bold every 5 cells, thin between
- Color-coded cells: Filled (#FF5722), Marked X (#757575), Empty (#2A2A2A)
- Zoom minimap in corner (always shows full puzzle)

**Hint System:**
- 3 free hints per puzzle
- Hints reveal guaranteed cells from single-line solving
- Highlight revealed cells with animation
- Watch rewarded video for +3 hints (no limit)
- Clear feedback: "This cell must be filled/empty based on Row 3"

### FR-004: Daily Challenge
- One puzzle per day (deterministic based on date)
- Same puzzle for all users globally
- Share result as text grid (like Wordle):
  ```
  Zen Nonogram #127
  ⬛⬜⬛⬜⬛
  ⬜⬛⬜⬛⬜
  ⬛⬜⬛⬜⬛
  Solved in 4:23 ⏱️
  ```
- Streak tracking (consecutive days played)
- Leaderboard for completion time (local only, no server)

### FR-005: Puzzle Completion
- Satisfying animation (cells flip/reveal full image)
- Star rating: 3 stars (no hints), 2 stars (1-2 hints), 1 star (3+ hints)
- Time display
- Share button (image of completed puzzle)
- Next puzzle button (auto-advance to next unsolved)

### FR-006: Settings
- Sound effects toggle
- Haptic feedback toggle
- Color scheme (Dark only for v1.0)
- Language (English only for v1.0)
- Reset progress (with confirmation)
- About page (credits, version, contact)

---

## Monetization

**Model:** Freemium with IAP

**Free Tier:**
- First 50 puzzles (10 each: 5x5, 10x10, 15x15, 20x20, 25x25)
- Daily Challenge (always free)
- 3 hints per puzzle
- Rewarded video ads for extra hints

**Premium Unlock ($4.99 one-time):**
- All 500 puzzles
- No ads (remove rewarded video requirement)
- Unlimited hints
- Early access to new puzzle packs

**Why $4.99:**
- Competitors charge $3-7 for ad removal
- Nonogram.com shows excessive ads, users pay to remove
- Our premium includes more value (all puzzles + unlimited hints)

---

## Implementation Phases

### Phase 1: Core Puzzle Engine (Day 1-2)
1. Domain entities (Puzzle, PuzzleState, CellState)
2. Single-line solving algorithm (for hints)
3. Puzzle validation (unique solution checker)
4. SQLite schema + migration
5. Generate 50 starter puzzles (10 per size)
6. Unit tests for solver

### Phase 2: Puzzle Player UI (Day 3-4)
1. Grid rendering with CustomPainter
2. Tap detection with generous hit areas
3. Drag to paint multiple cells
4. Undo/Redo stack
5. Clue display (row/column numbers)
6. Strikethrough completed clues
7. Zoom and pan for large puzzles
8. Haptic feedback integration

### Phase 3: Hint System & Validation (Day 5)
1. Implement single-line solver for hints
2. Hint UI (button, counter, animation)
3. Puzzle completion detection
4. Completion animation
5. Star rating calculation
6. Win screen with stats

### Phase 4: Puzzle Gallery & Navigation (Day 6)
1. Gallery grid view
2. Filter by size/difficulty
3. Progress tracking (completed puzzles)
4. Puzzle preview (locked/unlocked)
5. Main menu UI
6. Navigation flow

### Phase 5: Daily Challenge (Day 7)
1. Deterministic puzzle selection
2. Share functionality (text grid)
3. Streak tracking (Hive)
4. Completion stats
5. Leaderboard UI (local only)

### Phase 6: Polish & Monetization (Day 8-9)
1. Premium IAP integration (RevenueCat)
2. Rewarded video ads (AdMob)
3. Settings screen
4. Sound effects
5. All 500 puzzles generation (Python script)
6. Visual polish (animations, transitions)

### Phase 7: Testing & Release (Day 10)
1. Full test suite
2. Device testing (iPhone 13 Pro Max, Pixel 7)
3. APK + iOS builds
4. GitHub repo + release
5. Slack notification

---

## Puzzle Generation Script

```python
import json
import random

# Pattern templates for recognizable images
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
    # ... (more patterns)
]

def generate_clues(grid):
    """Generate row and column clues from solution grid"""
    rows = []
    for row in grid:
        clue = []
        count = 0
        for cell in row:
            if cell == 1:
                count += 1
            elif count > 0:
                clue.append(count)
                count = 0
        if count > 0:
            clue.append(count)
        rows.append(clue if clue else [0])

    # Same for columns
    cols = []
    for col_idx in range(len(grid[0])):
        clue = []
        count = 0
        for row_idx in range(len(grid)):
            if grid[row_idx][col_idx] == 1:
                count += 1
            elif count > 0:
                clue.append(count)
                count = 0
        if count > 0:
            clue.append(count)
        cols.append(clue if clue else [0])

    return rows, cols

def has_unique_solution(grid, row_clues, col_clues):
    """Validate puzzle has exactly one solution (using line solver)"""
    # Implement single-line solver
    # If solver finds multiple solutions, return False
    return True  # Placeholder

# Generate 500 puzzles
puzzles = []
for i in range(500):
    size = [5, 10, 15, 20, 25][i // 100]  # 100 per size
    # Use pattern or generate procedurally
    grid = random.choice(PATTERNS_5x5) if size == 5 else generate_procedural(size)
    row_clues, col_clues = generate_clues(grid)

    if has_unique_solution(grid, row_clues, col_clues):
        puzzles.append({
            "id": i + 1,
            "size": size,
            "grid": grid,
            "rowClues": row_clues,
            "colClues": col_clues,
            "difficulty": difficulty_for_size(size)
        })

with open('puzzles.json', 'w') as f:
    json.dump({"puzzles": puzzles}, f)
```

---

## Critical Success Metrics

### Quality Benchmarks
- ✅ Tap precision: 95%+ accuracy (users tap intended square)
- ✅ UI contrast: WCAG AAA compliance for clue numbers
- ✅ Performance: 60 FPS grid rendering (even 25x25 puzzles)
- ✅ Puzzle quality: 0% ambiguous puzzles (all have unique solution)
- ✅ No ads between puzzles (only rewarded video for hints)

### User Experience
- ✅ Average session: 15+ minutes (flow state)
- ✅ Daily Challenge completion: 40%+ of DAU
- ✅ Free-to-premium conversion: 5%+ (industry standard 2-3%)

---

## Questions for Consultation Agents

### For Grok (Harsh Market Reality)
1. Is 500 pre-generated puzzles enough, or will users burn through in a week?
2. Is $4.99 IAP too expensive for a nonogram app?
3. Will "zero ads between puzzles" actually drive conversions, or do I need more premium features?
4. Is Daily Challenge enough for viral growth, or do I need social features?
5. What's the real competitive moat here vs. Nonogram.com (which is polished)?

### For Gemini (Technical Deep Dive)
1. Is CustomPainter the right approach for grid rendering, or should I use GridView?
2. Should I implement full constraint propagation solver, or is single-line solving sufficient for hints?
3. How do I ensure puzzles have unique solutions programmatically?
4. What's the optimal data structure for undo/redo (List vs LinkedList)?
5. Should I use Isolates for puzzle generation/validation (heavy computation)?

---

## Timeline: 10 Days

- **Days 1-2:** Domain layer + puzzle generation
- **Days 3-4:** Puzzle player UI
- **Days 5:** Hint system + validation
- **Days 6:** Gallery + navigation
- **Days 7:** Daily Challenge
- **Days 8-9:** Monetization + polish
- **Day 10:** Testing + release

---

## Sources
- [Nonogram.com reviews](https://justuseapp.com/en/app/1452992954/nonogram-com-number-puzzle/reviews)
- [Best Nonogram apps guide](https://sumplete.com/blog/best-free-nonogram-games)
- [Nonogram algorithms (Wikipedia)](https://en.wikipedia.org/wiki/Nonogram)
- [Solving nonograms paper](https://www.sciencedirect.com/science/article/pii/S0166218X14000080)
- [Efficient nonogram algorithm](https://link.springer.com/article/10.1007/s10489-009-0200-0)
