/// App-wide constants
class AppConstants {
  // App metadata
  static const String appName = 'Zen Nonogram';
  static const String appVersion = '1.0.0';
  static const int buildNumber = 1;

  // Bundle ID
  static const String bundleId = 'top.heldig.zen.nonogram';

  // Puzzle sizes
  static const List<int> puzzleSizes = [5, 10, 15, 20, 25];

  // Free tier limits
  static const int freePuzzlesPerSize = 6;  // 6 per size = 30 total
  static const int maxFreePuzzles = 30;
  static const int freeHintsPerPuzzle = 3;
  static const int puzzlesBeforeAd = 3;  // Show ad every 3 puzzles
  static const int waitTimeSeconds = 1800;  // 30 minutes

  // IAP product IDs
  static const String productAdRemoval = 'ad_removal';
  static const String productPremiumBundle = 'premium_bundle';
  static const String productHintPack = 'hint_pack_20';

  // Grid rendering
  static const double minCellSize = 20.0;
  static const double maxCellSize = 60.0;
  static const double gridLineWidth = 1.0;
  static const double boldGridLineWidth = 2.0;
  static const int boldLineEvery = 5;

  // Gesture
  static const double tapHitAreaMultiplier = 1.2;

  // Hint display duration
  static const int hintAnimationDurationMs = 800;
}
