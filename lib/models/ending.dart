/// Specific failure causes driving Fallout 2-inspired context-aware Game Over scenes.
enum GameOverReason {
  qualityCheckFailed,
  preservationFailed,
  packagingOrStorageFailed,
}

/// Three campaign ending tiers calculated from total stars across all 10 levels (max 30).
enum EndingTier {
  normal,
  good,
  trueGolden;

  static EndingTier fromTotalStars(int totalStars) {
    if (totalStars >= 27) {
      return EndingTier.trueGolden;
    }
    if (totalStars >= 18) {
      return EndingTier.good;
    }
    return EndingTier.normal;
  }
}

/// Narrative data for a context-specific Game Over scene.
class GameOverNarrative {
  const GameOverNarrative({
    required this.reason,
    required this.codeTag,
    required this.headlineTh,
    required this.subtitleEn,
    required this.assetPath,
    required this.sceneKey,
    required this.narrationParagraphsTh,
    required this.lessonNoteTh,
  });

  final GameOverReason reason;
  final String codeTag;
  final String headlineTh;
  final String subtitleEn;
  final String assetPath;
  final String sceneKey;
  final List<String> narrationParagraphsTh;
  final String lessonNoteTh;
}

/// Narrative data for a star-based campaign ending cutscene.
class EndingNarrative {
  const EndingNarrative({
    required this.tier,
    required this.badgeTh,
    required this.titleTh,
    required this.subtitleEn,
    required this.starRangeLabelTh,
    required this.assetPath,
    required this.sceneKey,
    required this.slidesTh,
    required this.encouragementTh,
  });

  final EndingTier tier;
  final String badgeTh;
  final String titleTh;
  final String subtitleEn;
  final String starRangeLabelTh;
  final String assetPath;
  final String sceneKey;
  final List<String> slidesTh;
  final String encouragementTh;
}
