import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/ending.dart';
import '../models/game_progress.dart';
import '../models/level.dart';
import '../utils/game_constants.dart';
import 'character_dialogue_service.dart';

/// Reactive local persistence service backed by [SharedPreferences].
///
/// Features:
/// - Extends [ChangeNotifier] so UI screens update reactively.
/// - Serializes disk writes through an async queue to avoid race conditions
///   and keep the UI thread responsive.
/// - Validates & clamps decoded values so malformed local data never crashes.
class SaveService extends ChangeNotifier {
  SaveService._();
  static final SaveService instance = SaveService._();

  static const int currentSchemaVersion = 1;
  static const String _keySchemaVersion = 'pantry_save_schema_version';
  static const String _keyUnlockedLevel = 'pantry_highest_unlocked_level';
  static const String _keyLevelStars = 'pantry_level_stars';
  static const String _keyLevelScores = 'pantry_level_scores';
  static const String _keyTutorialDone = 'pantry_tutorial_completed';
  static const String _keyUnlockedEndings = 'pantry_unlocked_endings';
  static const String _keyBgmEnabled = 'pantry_bgm_enabled';
  static const String _keySfxEnabled = 'pantry_sfx_enabled';
  static const String _keyBgmVolume = 'pantry_bgm_volume';
  static const String _keySfxVolume = 'pantry_sfx_volume';

  SharedPreferences? _prefs;
  GameProgress _cachedProgress = const GameProgress();
  AudioSettings _cachedAudio = const AudioSettings();
  Future<void> _writeQueue = Future<void>.value();
  Timer? _audioDebounceTimer;

  GameProgress get progress => _cachedProgress;
  AudioSettings get audioSettings => _cachedAudio;

  /// Initializes persistence. Optionally accepts [prefs] for isolated testing.
  Future<void> init({SharedPreferences? prefs}) async {
    try {
      _audioDebounceTimer?.cancel();
      _writeQueue = Future<void>.value();
      _prefs = prefs ?? await SharedPreferences.getInstance();
      final storedVersion = _prefs?.getInt(_keySchemaVersion) ?? 0;
      if (storedVersion < currentSchemaVersion) {
        await _prefs?.setInt(_keySchemaVersion, currentSchemaVersion);
      }
      _cachedProgress = _readProgress();
      _cachedAudio = _readAudioSettings();
      await CharacterDialogueService.instance.init(prefs: _prefs);
      notifyListeners();
    } catch (_) {
      _prefs = null;
    }
  }

  /// Waits for all queued async disk writes to complete.
  Future<void> flush() => _writeQueue;

  Future<void> _enqueueWrite(Future<void> Function(SharedPreferences prefs) op) {
    final next = _writeQueue.then((_) async {
      final prefs = _prefs;
      if (prefs == null) return;
      try {
        await op(prefs);
      } catch (_) {
        // Ignore storage write failure safely to keep gameplay uninterrupted.
      }
    });
    _writeQueue = next.catchError((_) {});
    return _writeQueue;
  }

  GameProgress _readProgress() {
    final prefs = _prefs;
    if (prefs == null) return _cachedProgress;

    final unlocked = (prefs.getInt(_keyUnlockedLevel) ?? 1)
        .clamp(1, GameConstants.totalLevels);
    final starsMap = _decodeIntMap(
      prefs.getString(_keyLevelStars),
      minValue: 0,
      maxValue: 3,
    );
    final scoresMap = _decodeIntMap(
      prefs.getString(_keyLevelScores),
      minValue: 0,
      maxValue: 999999,
    );
    final tutorialDone = prefs.getBool(_keyTutorialDone) ?? false;
    final unlockedEndings =
        (prefs.getStringList(_keyUnlockedEndings) ?? const <String>[]).toSet();

    return GameProgress(
      highestUnlockedLevel: unlocked,
      levelStars: Map.unmodifiable(starsMap),
      levelHighScores: Map.unmodifiable(scoresMap),
      tutorialCompleted: tutorialDone,
      unlockedEndingIds: Set.unmodifiable(unlockedEndings),
    );
  }

  AudioSettings _readAudioSettings() {
    final prefs = _prefs;
    if (prefs == null) return _cachedAudio;

    return AudioSettings(
      bgmEnabled: prefs.getBool(_keyBgmEnabled) ?? true,
      sfxEnabled: prefs.getBool(_keySfxEnabled) ?? true,
      bgmVolume: (prefs.getDouble(_keyBgmVolume) ?? 0.6).clamp(0.0, 1.0),
      sfxVolume: (prefs.getDouble(_keySfxVolume) ?? 0.8).clamp(0.0, 1.0),
    );
  }

  Future<GameProgress> loadProgress() async {
    await flush();
    if (_prefs == null) {
      await init();
    } else {
      _cachedProgress = _readProgress();
      notifyListeners();
    }
    return _cachedProgress;
  }

  Future<AudioSettings> loadAudioSettings() async {
    await flush();
    if (_prefs == null) {
      await init();
    } else {
      _cachedAudio = _readAudioSettings();
      notifyListeners();
    }
    return _cachedAudio;
  }

  Future<GameProgress> saveLevelResult(LevelResult result) async {
    if (!result.passed) {
      return _cachedProgress;
    }

    final levelNum =
        result.levelNumber.clamp(1, GameConstants.totalLevels);
    final clampedStars = result.stars.clamp(1, 3);
    final clampedScore = result.score.clamp(0, 999999);

    final nextStars = Map<int, int>.from(_cachedProgress.levelStars);
    final prevStars = nextStars[levelNum] ?? 0;
    if (clampedStars > prevStars) {
      nextStars[levelNum] = clampedStars;
    }

    final nextScores = Map<int, int>.from(_cachedProgress.levelHighScores);
    final prevScore = nextScores[levelNum] ?? 0;
    if (clampedScore > prevScore) {
      nextScores[levelNum] = clampedScore;
    }

    final nextUnlocked = levelNum >= _cachedProgress.highestUnlockedLevel
        ? (levelNum + 1).clamp(1, GameConstants.totalLevels)
        : _cachedProgress.highestUnlockedLevel;

    final nextEndings = Set<String>.from(_cachedProgress.unlockedEndingIds);
    if (levelNum == GameConstants.totalLevels) {
      final totalAfterSave =
          nextStars.values.fold<int>(0, (sum, stars) => sum + stars);
      nextEndings.add(EndingTier.fromTotalStars(totalAfterSave).name);
    }

    _cachedProgress = _cachedProgress.copyWith(
      highestUnlockedLevel: nextUnlocked,
      levelStars: Map.unmodifiable(nextStars),
      levelHighScores: Map.unmodifiable(nextScores),
      unlockedEndingIds: Set.unmodifiable(nextEndings),
    );
    notifyListeners();

    // Queue disk write asynchronously so UI transitions never block on I/O.
    unawaited(_enqueueWrite((prefs) async {
      await Future.wait([
        prefs.setInt(_keySchemaVersion, currentSchemaVersion),
        prefs.setInt(_keyUnlockedLevel, _cachedProgress.highestUnlockedLevel),
        prefs.setString(_keyLevelStars, _encodeIntMap(nextStars)),
        prefs.setString(_keyLevelScores, _encodeIntMap(nextScores)),
        prefs.setStringList(_keyUnlockedEndings, nextEndings.toList()),
      ]);
    }));

    return _cachedProgress;
  }

  Future<void> unlockEnding(EndingTier tier) async {
    if (_cachedProgress.unlockedEndingIds.contains(tier.name)) return;
    final nextEndings = Set<String>.from(_cachedProgress.unlockedEndingIds)
      ..add(tier.name);
    _cachedProgress = _cachedProgress.copyWith(
      unlockedEndingIds: Set.unmodifiable(nextEndings),
    );
    notifyListeners();
    await _enqueueWrite(
      (prefs) => prefs.setStringList(_keyUnlockedEndings, nextEndings.toList()),
    );
  }

  Future<void> setTutorialCompleted(bool completed) async {
    if (_cachedProgress.tutorialCompleted == completed) return;
    _cachedProgress = _cachedProgress.copyWith(tutorialCompleted: completed);
    notifyListeners();
    unawaited(
      _enqueueWrite((prefs) => prefs.setBool(_keyTutorialDone, completed)),
    );
  }

  /// Updates audio settings immediately in memory and serializes persistence
  /// (optionally debounced during rapid slider drags).
  Future<void> saveAudioSettings(
    AudioSettings settings, {
    bool debounce = false,
  }) async {
    final normalized = settings.copyWith(
      bgmVolume: settings.bgmVolume.clamp(0.0, 1.0),
      sfxVolume: settings.sfxVolume.clamp(0.0, 1.0),
    );
    _cachedAudio = normalized;
    notifyListeners();

    Future<void> persist() => _enqueueWrite((prefs) async {
          await Future.wait([
            prefs.setBool(_keyBgmEnabled, normalized.bgmEnabled),
            prefs.setBool(_keySfxEnabled, normalized.sfxEnabled),
            prefs.setDouble(_keyBgmVolume, normalized.bgmVolume),
            prefs.setDouble(_keySfxVolume, normalized.sfxVolume),
          ]);
        });

    _audioDebounceTimer?.cancel();
    if (debounce) {
      _audioDebounceTimer = Timer(const Duration(milliseconds: 180), () {
        persist();
      });
    } else {
      await persist();
    }
  }

  Future<GameProgress> resetProgress() async {
    _cachedProgress = const GameProgress();
    await CharacterDialogueService.instance.resetSeenIntros();
    notifyListeners();
    await _enqueueWrite((prefs) async {
      await Future.wait([
        prefs.remove(_keyUnlockedLevel),
        prefs.remove(_keyLevelStars),
        prefs.remove(_keyLevelScores),
        prefs.remove(_keyTutorialDone),
        prefs.remove(_keyUnlockedEndings),
      ]);
    });
    return _cachedProgress;
  }

  Map<int, int> _decodeIntMap(
    String? raw, {
    required int minValue,
    required int maxValue,
  }) {
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return {};
      final result = <int, int>{};
      decoded.forEach((key, value) {
        final k = int.tryParse(key);
        final v = value is int ? value : int.tryParse(value.toString());
        if (k != null &&
            v != null &&
            k >= 1 &&
            k <= GameConstants.totalLevels) {
          result[k] = v.clamp(minValue, maxValue);
        }
      });
      return result;
    } catch (_) {
      return {};
    }
  }

  String _encodeIntMap(Map<int, int> map) {
    final stringKeyMap = <String, int>{};
    map.forEach((key, value) {
      stringKeyMap[key.toString()] = value;
    });
    return jsonEncode(stringKeyMap);
  }
}
