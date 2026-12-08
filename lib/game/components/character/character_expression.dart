/// Supported character expressions for **MINT (มิ้น)**.
/// Only [normal], [talking], [pout], and [worried] currently have dedicated
/// original PNG files supplied in `assets/images/character/`. The remaining four
/// expressions safely fall back to the closest original asset until provided.
enum CharacterExpression {
  normal,
  talking,
  pout,
  worried,
  happy,
  determined,
  thinking,
  relieved,
}

extension CharacterExpressionX on CharacterExpression {
  /// Resolves the PNG asset path using ONLY original user-supplied assets.
  String get assetPath {
    switch (this) {
      case CharacterExpression.normal:
        return 'assets/images/character/normal.png';
      case CharacterExpression.talking:
        return 'assets/images/character/talking.png';
      case CharacterExpression.pout:
        return 'assets/images/character/pout.png';
      case CharacterExpression.worried:
        return 'assets/images/character/worried.png';
      case CharacterExpression.happy:
        return 'assets/images/character/normal.png';
      case CharacterExpression.determined:
        return 'assets/images/character/talking.png';
      case CharacterExpression.thinking:
        return 'assets/images/character/pout.png';
      case CharacterExpression.relieved:
        return 'assets/images/character/normal.png';
    }
  }

  /// True only for the 4 original expressions currently bundled.
  bool get hasDedicatedAsset {
    switch (this) {
      case CharacterExpression.normal:
      case CharacterExpression.talking:
      case CharacterExpression.pout:
      case CharacterExpression.worried:
        return true;
      case CharacterExpression.happy:
      case CharacterExpression.determined:
      case CharacterExpression.thinking:
      case CharacterExpression.relieved:
        return false;
    }
  }

  String get labelTh {
    switch (this) {
      case CharacterExpression.normal:
        return 'ปกติ';
      case CharacterExpression.talking:
        return 'อธิบาย';
      case CharacterExpression.pout:
        return 'หน้ามุ่ย';
      case CharacterExpression.worried:
        return 'กังวล / เตือนภัย';
      case CharacterExpression.happy:
        return 'ดีใจ';
      case CharacterExpression.determined:
        return 'มุ่งมั่น';
      case CharacterExpression.thinking:
        return 'ครุ่นคิด';
      case CharacterExpression.relieved:
        return 'โล่งใจ';
    }
  }
}

/// Mixed dialogue delivery modes specified by Section 5.
enum DialogueMode {
  auto,
  tap,
}

/// A single dialogue utterance spoken by MINT.
class CharacterDialogueLine {
  const CharacterDialogueLine({
    required this.textTh,
    this.expression = CharacterExpression.talking,
    this.mode = DialogueMode.tap,
    this.autoDuration = const Duration(milliseconds: 4200),
    this.isSafetyCritical = false,
  });

  final String textTh;
  final CharacterExpression expression;
  final DialogueMode mode;
  final Duration autoDuration;
  final bool isSafetyCritical;
}

/// Event-driven notifications connecting game logic to MINT without coupling UI.
enum CharacterGameEventType {
  levelStart,
  tutorial,
  phasePreparation,
  phaseMinigame,
  phaseQualityCheck,
  correctAnswer,
  wrongAnswer,
  foodSafetyWarning,
  missionComplete,
  missionFailed,
  ending,
}

class CharacterGameEvent {
  const CharacterGameEvent({
    required this.type,
    required this.levelNumber,
    this.detailTh,
    this.isSafetyCritical = false,
  });

  final CharacterGameEventType type;
  final int levelNumber;
  final String? detailTh;
  final bool isSafetyCritical;
}
