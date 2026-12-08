import '../utils/game_constants.dart';
import 'ending.dart';

/// Persistent player progress stored via SharedPreferences.
class GameProgress {
  const GameProgress({
    this.highestUnlockedLevel = 1,
    this.levelStars = const {},
    this.levelHighScores = const {},
    this.tutorialCompleted = false,
    this.unlockedEndingIds = const {},
  });

  final int highestUnlockedLevel;
  final Map<int, int> levelStars;
  final Map<int, int> levelHighScores;
  final bool tutorialCompleted;
  final Set<String> unlockedEndingIds;

  int get totalStars =>
      levelStars.values.fold<int>(0, (sum, stars) => sum + stars);

  int get maxPossibleStars => GameConstants.totalLevels * 3;

  int starsForLevel(int levelNumber) => levelStars[levelNumber] ?? 0;

  int highScoreForLevel(int levelNumber) => levelHighScores[levelNumber] ?? 0;

  bool isLevelUnlocked(int levelNumber) => levelNumber <= highestUnlockedLevel;

  bool get hasCompletedCampaign =>
      starsForLevel(GameConstants.totalLevels) > 0 ||
      unlockedEndingIds.isNotEmpty;

  EndingTier get currentEndingTier => EndingTier.fromTotalStars(totalStars);

  GameProgress copyWith({
    int? highestUnlockedLevel,
    Map<int, int>? levelStars,
    Map<int, int>? levelHighScores,
    bool? tutorialCompleted,
    Set<String>? unlockedEndingIds,
  }) {
    return GameProgress(
      highestUnlockedLevel: highestUnlockedLevel ?? this.highestUnlockedLevel,
      levelStars: levelStars ?? this.levelStars,
      levelHighScores: levelHighScores ?? this.levelHighScores,
      tutorialCompleted: tutorialCompleted ?? this.tutorialCompleted,
      unlockedEndingIds: unlockedEndingIds ?? this.unlockedEndingIds,
    );
  }
}

/// Persistent audio preferences stored via SharedPreferences.
class AudioSettings {
  const AudioSettings({
    this.bgmEnabled = true,
    this.sfxEnabled = true,
    this.bgmVolume = 0.6,
    this.sfxVolume = 0.8,
  });

  final bool bgmEnabled;
  final bool sfxEnabled;
  final double bgmVolume;
  final double sfxVolume;

  AudioSettings copyWith({
    bool? bgmEnabled,
    bool? sfxEnabled,
    double? bgmVolume,
    double? sfxVolume,
  }) {
    return AudioSettings(
      bgmEnabled: bgmEnabled ?? this.bgmEnabled,
      sfxEnabled: sfxEnabled ?? this.sfxEnabled,
      bgmVolume: bgmVolume ?? this.bgmVolume,
      sfxVolume: sfxVolume ?? this.sfxVolume,
    );
  }
}
