import 'package:flutter/services.dart';

import '../models/ending.dart';
import '../models/game_progress.dart';

/// Safe audio manager that uses lightweight platform sound/haptic fallbacks
/// when real audio asset files (assets/audio/*.mp3) are not yet bundled.
///
/// When adding real audio later, plug in flame_audio / audioplayers inside
/// the try/catch blocks below without changing any screen or gameplay calls.
class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();

  AudioSettings _settings = const AudioSettings();
  bool _bgmActive = false;
  DateTime? _lastSfxAt;

  AudioSettings get settings => _settings;
  bool get isBgmPlaying => _bgmActive && _settings.bgmEnabled;

  bool _canPlaySfx() {
    if (!_settings.sfxEnabled || _settings.sfxVolume <= 0) return false;
    final now = DateTime.now();
    if (_lastSfxAt != null &&
        now.difference(_lastSfxAt!) < const Duration(milliseconds: 90)) {
      return false;
    }
    _lastSfxAt = now;
    return true;
  }

  void updateSettings(AudioSettings settings) {
    _settings = settings;
    if (!settings.bgmEnabled) {
      _bgmActive = false;
    }
  }

  Future<void> startBgm() async {
    if (!_settings.bgmEnabled) return;
    try {
      // Placeholder hook for future assets/audio/bgm_kitchen.mp3 playback.
      _bgmActive = true;
    } catch (_) {
      _bgmActive = false;
    }
  }

  Future<void> stopBgm() async {
    try {
      _bgmActive = false;
    } catch (_) {}
  }

  Future<void> playButtonClick() async {
    if (!_settings.sfxEnabled || _settings.sfxVolume <= 0) return;
    try {
      await SystemSound.play(SystemSoundType.click);
    } catch (_) {}
  }

  Future<void> playSliceOrWash() async {
    if (!_settings.sfxEnabled || _settings.sfxVolume <= 0) return;
    try {
      await HapticFeedback.lightImpact();
    } catch (_) {}
  }

  Future<void> playSuccess() async {
    if (!_settings.sfxEnabled || _settings.sfxVolume <= 0) return;
    try {
      await SystemSound.play(SystemSoundType.click);
      await HapticFeedback.selectionClick();
    } catch (_) {}
  }

  Future<void> playError() async {
    if (!_settings.sfxEnabled || _settings.sfxVolume <= 0) return;
    try {
      await HapticFeedback.heavyImpact();
    } catch (_) {}
  }

  Future<void> playStarChime() async {
    if (!_settings.sfxEnabled || _settings.sfxVolume <= 0) return;
    try {
      await HapticFeedback.mediumImpact();
    } catch (_) {}
  }

  /// Somber low ambient cue for Fallout 2-inspired Game Over screen.
  Future<void> playGameOverTone() async {
    await stopBgm();
    if (!_settings.sfxEnabled || _settings.sfxVolume <= 0) return;
    try {
      // Placeholder hook for future assets/audio/sfx_gameover_drone.mp3.
      await HapticFeedback.heavyImpact();
    } catch (_) {}
  }

  /// Epilogue chime/fanfare for Star-Based Multiple Endings.
  Future<void> playEndingFanfare(EndingTier tier) async {
    if (!_settings.sfxEnabled || _settings.sfxVolume <= 0) return;
    try {
      // Placeholder hook for future assets/audio/bgm_ending_*.mp3.
      await SystemSound.play(SystemSoundType.click);
      if (tier == EndingTier.trueGolden) {
        await HapticFeedback.mediumImpact();
      } else {
        await HapticFeedback.selectionClick();
      }
    } catch (_) {}
  }

  /// Section 8 dialogue sound cues (lightweight platform cues, throttled to prevent overlap).
  Future<void> playDialoguePop() async {
    if (!_canPlaySfx()) return;
    try {
      await SystemSound.play(SystemSoundType.click);
    } catch (_) {}
  }

  Future<void> playDialogueClick() async {
    if (!_canPlaySfx()) return;
    try {
      await SystemSound.play(SystemSoundType.click);
    } catch (_) {}
  }

  Future<void> playDialogueCorrect() async {
    if (!_canPlaySfx()) return;
    try {
      await SystemSound.play(SystemSoundType.click);
      await HapticFeedback.selectionClick();
    } catch (_) {}
  }

  Future<void> playDialogueError() async {
    if (!_canPlaySfx()) return;
    try {
      await HapticFeedback.lightImpact();
    } catch (_) {}
  }

  Future<void> playDialogueAlert() async {
    if (!_canPlaySfx()) return;
    try {
      await HapticFeedback.mediumImpact();
    } catch (_) {}
  }

  Future<void> playMissionCompleteFanfare() async {
    if (!_canPlaySfx()) return;
    try {
      await SystemSound.play(SystemSoundType.click);
      await HapticFeedback.mediumImpact();
    } catch (_) {}
  }
}
