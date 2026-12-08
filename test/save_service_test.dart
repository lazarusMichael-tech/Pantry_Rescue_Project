import 'package:flutter_test/flutter_test.dart';
import 'package:pantry_rescue/models/game_progress.dart';
import 'package:pantry_rescue/models/level.dart';
import 'package:pantry_rescue/services/save_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('SaveService Reactive Persistence & Serialization', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await SaveService.instance.init();
      await SaveService.instance.resetProgress();
    });

    test('Notifies listeners and keeps highest stars/scores across saves', () async {
      int notifications = 0;
      void listener() => notifications++;
      SaveService.instance.addListener(listener);
      addTearDown(() => SaveService.instance.removeListener(listener));

      await SaveService.instance.saveLevelResult(
        const LevelResult(
          levelNumber: 1,
          levelTitleTh: 'รู้จักการถนอมอาหาร',
          passed: true,
          score: 520,
          stars: 3,
          accuracyPercent: 100,
          heartsRemaining: 3,
          spoiledCaughtCount: 2,
          takeawayTh: 'สรุป',
        ),
      );

      // Replaying with lower stars & score should NOT overwrite best record
      await SaveService.instance.saveLevelResult(
        const LevelResult(
          levelNumber: 1,
          levelTitleTh: 'รู้จักการถนอมอาหาร',
          passed: true,
          score: 300,
          stars: 1,
          accuracyPercent: 75,
          heartsRemaining: 2,
          spoiledCaughtCount: 1,
          takeawayTh: 'สรุป',
        ),
      );

      final progress = await SaveService.instance.loadProgress();
      expect(progress.highestUnlockedLevel, 2);
      expect(progress.starsForLevel(1), 3);
      expect(progress.highScoreForLevel(1), 520);
      expect(notifications, greaterThanOrEqualTo(2));
    });

    test('Recovers safely from corrupted JSON or out-of-range values', () async {
      SharedPreferences.setMockInitialValues({
        'pantry_highest_unlocked_level': 999,
        'pantry_level_stars': '{bad_json',
        'pantry_level_scores': '{"1": 450, "99": 9999}',
      });
      await SaveService.instance.init();
      final p = SaveService.instance.progress;

      expect(p.highestUnlockedLevel, 10); // Clamped to totalLevels
      expect(p.levelStars, isEmpty);
      expect(p.highScoreForLevel(1), 450);
      expect(p.highScoreForLevel(99), 0); // Invalid level ignored
    });

    test('Serializes audio settings updates cleanly without losing final state', () async {
      await SaveService.instance.saveAudioSettings(
        const AudioSettings(
          bgmEnabled: false,
          sfxEnabled: true,
          bgmVolume: 0.25,
          sfxVolume: 0.90,
        ),
      );
      await SaveService.instance.flush();
      final loaded = await SaveService.instance.loadAudioSettings();

      expect(loaded.bgmEnabled, isFalse);
      expect(loaded.sfxEnabled, isTrue);
      expect(loaded.bgmVolume, closeTo(0.25, 0.001));
      expect(loaded.sfxVolume, closeTo(0.90, 0.001));
    });
  });
}
