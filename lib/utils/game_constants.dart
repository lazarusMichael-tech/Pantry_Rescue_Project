import 'package:material_ui/material_ui.dart';

/// Shared visual, typography, and gameplay constants for PANTRY RESCUE.
class GameColors {
  GameColors._();

  // Core palette from 01_Project_Design_Document.md
  static const Color greenPrimary = Color(0xFF2E7D32);
  static const Color greenLight = Color(0xFF4CAF50);
  static const Color greenSoft = Color(0xFFE8F5E9);

  static const Color orangePrimary = Color(0xFFEF6C00);
  static const Color orangeLight = Color(0xFFFF9800);
  static const Color orangeSoft = Color(0xFFFFF3E0);

  static const Color yellowPrimary = Color(0xFFF9A825);
  static const Color yellowLight = Color(0xFFFFD54F);
  static const Color yellowSoft = Color(0xFFFFFDE7);

  static const Color creamBackground = Color(0xFFFFF8E7);
  static const Color creamCard = Color(0xFFFFFDF6);

  static const Color woodBrown = Color(0xFF5D4037);
  static const Color woodLight = Color(0xFF8D6E63);
  static const Color woodWarm = Color(0xFFD7CCC8);

  // Semantic colors
  static const Color dangerRed = Color(0xFFC62828);
  static const Color dangerSoft = Color(0xFFFFEBEE);
  static const Color cleanTeal = Color(0xFF00897B);
  static const Color tealSoft = Color(0xFFE0F2F1);
  static const Color textDark = Color(0xFF3E2723);
  static const Color textMuted = Color(0xFF6D4C41);
  static const Color lockGrey = Color(0xFF9E9E9E);
}

class GameConstants {
  GameConstants._();

  static const String appTitleEn = 'PANTRY RESCUE';
  static const String appTitleTh = 'ครัวกู้ภัย ภารกิจถนอมอาหาร';
  static const String appTagline = 'COOK • PRESERVE • SURVIVE';

  static const int totalLevels = 10;
  static const int maxHearts = 3;

  // Star thresholds
  static int calculateStars({
    required bool passed,
    required double accuracy,
    required int heartsRemaining,
  }) {
    if (!passed) return 0;
    if (accuracy >= 0.90 && heartsRemaining >= maxHearts) {
      return 3;
    }
    if (accuracy >= 0.70 && heartsRemaining >= 2) {
      return 2;
    }
    return 1;
  }
}
