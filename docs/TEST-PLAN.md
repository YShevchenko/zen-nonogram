# Nonogram Test Plan

## Quality Strategy
Hyper-casual games live and die by their "feel". Testing focuses on framerate stability and ad network implementation.

## Scenarios
- **Ad Flow:** Verify game pauses completely when an ad opens and resumes gracefully when closed.
- **Memory Leaks:** For Puzzle games, ensure restarting a level 50 times does not crash the device.
- **Mechanic Logic:** Validate Binary matrix solver. Flutter CustomPaint with Skia/Impeller for high-performance grid rendering on 15x15+ grids.
