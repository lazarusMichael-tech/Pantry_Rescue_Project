import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/ending.dart';
import '../models/game_progress.dart';

/// Semantic BGM tracks mapped to bundled CC0 assets in `assets/audio/bgm/`.
enum BgmTrack {
  menu,
  gameplay,
  crisis,
  gameOver,
  endingNormal,
  endingGolden,
}

/// Real CC0 audio manager powered by [AudioPlayer] (`audioplayers`) with
/// round-robin SFX pooling, live volume/toggle support, and safe test/headless
/// fallback so `flutter test` never hangs on missing platform channels.
class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();

  /// `AssetSource` uses `AudioCache.prefix` (`assets/`) by default.
  static const Map<BgmTrack, String> bgmAssets = {
    BgmTrack.menu: 'audio/bgm/bgm_main_menu_cozy_inn.mp3',
    BgmTrack.gameplay: 'audio/bgm/bgm_kitchen_gameplay_town.mp3',
    BgmTrack.crisis: 'audio/bgm/bgm_crisis_timed_mission.mp3',
    BgmTrack.gameOver: 'audio/bgm/bgm_gameover_fallout_ambient.mp3',
    BgmTrack.endingNormal: 'audio/bgm/bgm_ending_normal_aftermath.mp3',
    BgmTrack.endingGolden: 'audio/bgm/bgm_ending_golden_hope.mp3',
  };

  static const String sfxUiButtonClick = 'audio/sfx/sfx_ui_button_click.wav';
  static const String sfxMintDialoguePop =
      'audio/sfx/sfx_mint_dialogue_pop.wav';
  static const String sfxMintDialogueNext =
      'audio/sfx/sfx_mint_dialogue_next.wav';
  static const String sfxMintPanelOpen = 'audio/sfx/sfx_mint_panel_open.wav';
  static const String sfxMintSafetyAlert =
      'audio/sfx/sfx_mint_safety_alert.wav';
  static const String sfxAnswerCorrect = 'audio/sfx/sfx_answer_correct.wav';
  static const String sfxAnswerWrong = 'audio/sfx/sfx_answer_wrong.wav';
  static const String sfxLevelWinJingle = 'audio/sfx/sfx_level_win_jingle.mp3';
  static const String sfxGameOverDarkSting =
      'audio/sfx/sfx_gameover_dark_sting.mp3';
  static const String sfxTimerTick = 'audio/sfx/sfx_timer_tick.wav';
  static const String sfxPrepWoodDrop = 'audio/sfx/sfx_prep_wood_drop.wav';
  static const String sfxSunMeshNet = 'audio/sfx/sfx_sun_mesh_net.wav';
  static const String sfxFlySwat = 'audio/sfx/sfx_fly_swat.wav';
  static const String sfxJarBrineBottle =
      'audio/sfx/sfx_jar_brine_bottle.wav';
  static const String sfxGlassJarClink = 'audio/sfx/sfx_glass_jar_clink.wav';
  static const String sfxJamPotBoiling = 'audio/sfx/sfx_jam_pot_boiling.mp3';
  static const String sfxCanMetalCheck = 'audio/sfx/sfx_can_metal_check.wav';
  static const String sfxLabelStickerPage =
      'audio/sfx/sfx_label_sticker_page.wav';

  static const int _sfxPoolSize = 3;

  AudioSettings _settings = const AudioSettings();
  bool _bgmActive = false;
  BgmTrack? _currentBgmTrack;
  DateTime? _lastDialogueSfxAt;
  DateTime? _lastJamSimmerAt;

  AudioPlayer? _bgmPlayer;
  AudioPlayer? _foleyPlayer;
  final List<AudioPlayer> _sfxPool = <AudioPlayer>[];
  int _sfxPoolCursor = 0;
  bool _platformAudioBroken = false;

  String? _lastPlayedBgmAsset;
  String? _lastPlayedSfxAsset;
  final List<String> _playedSfxAssets = <String>[];

  AudioSettings get settings => _settings;
  bool get isBgmPlaying => _bgmActive && _settings.bgmEnabled;
  BgmTrack? get currentBgmTrack => _currentBgmTrack;

  @visibleForTesting
  String? get lastPlayedBgmAsset => _lastPlayedBgmAsset;

  @visibleForTesting
  String? get lastPlayedSfxAsset => _lastPlayedSfxAsset;

  @visibleForTesting
  List<String> get playedSfxAssets => List.unmodifiable(_playedSfxAssets);

  @visibleForTesting
  void clearPlayedHistoryForTest() {
    _lastPlayedBgmAsset = null;
    _lastPlayedSfxAsset = null;
    _playedSfxAssets.clear();
  }

  bool get _canUsePlatformAudio {
    if (_platformAudioBroken) return false;
    try {
      final bindingName = WidgetsBinding.instance.runtimeType.toString();
      return !bindingName.contains('TestWidgetsFlutterBinding');
    } catch (_) {
      return false;
    }
  }

  AudioPlayer? _ensureBgmPlayer() {
    if (!_canUsePlatformAudio) return null;
    return _bgmPlayer ??= AudioPlayer(playerId: 'pantry_bgm');
  }

  AudioPlayer? _ensureFoleyPlayer() {
    if (!_canUsePlatformAudio) return null;
    return _foleyPlayer ??= AudioPlayer(playerId: 'pantry_foley');
  }

  AudioPlayer? _nextSfxPlayer() {
    if (!_canUsePlatformAudio) return null;
    if (_sfxPool.length < _sfxPoolSize) {
      final player = AudioPlayer(playerId: 'pantry_sfx_${_sfxPool.length}');
      _sfxPool.add(player);
      return player;
    }
    final player = _sfxPool[_sfxPoolCursor % _sfxPool.length];
    _sfxPoolCursor = (_sfxPoolCursor + 1) % _sfxPool.length;
    return player;
  }

  bool _canPlayDialogueSfx() {
    if (!_settings.sfxEnabled || _settings.sfxVolume <= 0) return false;
    final now = DateTime.now();
    if (_lastDialogueSfxAt != null &&
        now.difference(_lastDialogueSfxAt!) < const Duration(milliseconds: 90)) {
      return false;
    }
    _lastDialogueSfxAt = now;
    return true;
  }

  double _scaledBgmVolume([double multiplier = 0.72]) =>
      (_settings.bgmVolume * multiplier).clamp(0.0, 1.0);

  double _scaledSfxVolume([double multiplier = 0.9]) =>
      (_settings.sfxVolume * multiplier).clamp(0.0, 1.0);

  Future<void> _playSfxAsset(
    String assetPath, {
    double volumeMultiplier = 0.9,
    bool hapticLight = false,
  }) async {
    if (!_settings.sfxEnabled || _settings.sfxVolume <= 0) return;

    _lastPlayedSfxAsset = assetPath;
    _playedSfxAssets.add(assetPath);
    if (_playedSfxAssets.length > 50) {
      _playedSfxAssets.removeAt(0);
    }

    try {
      final player = _nextSfxPlayer();
      if (player != null) {
        await player.stop();
        await player.setPlayerMode(PlayerMode.lowLatency);
        await player.setReleaseMode(ReleaseMode.stop);
        await player.setVolume(_scaledSfxVolume(volumeMultiplier));
        await player.play(AssetSource(assetPath));
      } else if (hapticLight) {
        await HapticFeedback.lightImpact();
      }
    } on MissingPluginException {
      _platformAudioBroken = true;
    } catch (_) {
      // Never block UI or gameplay on audio playback issues.
    }
  }

  Future<void> _playFoleyAsset(
    String assetPath, {
    double volumeMultiplier = 0.85,
  }) async {
    if (!_settings.sfxEnabled || _settings.sfxVolume <= 0) return;

    _lastPlayedSfxAsset = assetPath;
    _playedSfxAssets.add(assetPath);
    if (_playedSfxAssets.length > 50) {
      _playedSfxAssets.removeAt(0);
    }

    try {
      final player = _ensureFoleyPlayer();
      if (player != null) {
        await player.stop();
        await player.setReleaseMode(ReleaseMode.stop);
        await player.setVolume(_scaledSfxVolume(volumeMultiplier));
        await player.play(AssetSource(assetPath));
      }
    } on MissingPluginException {
      _platformAudioBroken = true;
    } catch (_) {}
  }

  void updateSettings(AudioSettings settings) {
    final prevBgmEnabled = _settings.bgmEnabled;
    final prevBgmTrack = _currentBgmTrack;
    _settings = settings;

    if (!settings.bgmEnabled) {
      _bgmActive = false;
      _bgmPlayer?.stop().catchError((_) {});
    } else {
      _bgmPlayer?.setVolume(_scaledBgmVolume()).catchError((_) {});
      if (!prevBgmEnabled && prevBgmTrack != null) {
        playBgm(prevBgmTrack);
      }
    }

    if (!settings.sfxEnabled || settings.sfxVolume <= 0) {
      _foleyPlayer?.stop().catchError((_) {});
    }
  }

  /// Plays looping BGM for the given [track], avoiding redundant restarts when
  /// the exact same track is already active.
  Future<void> playBgm(BgmTrack track, {bool forceRestart = false}) async {
    _currentBgmTrack = track;
    final assetPath = bgmAssets[track]!;
    if (!_settings.bgmEnabled || _settings.bgmVolume <= 0) {
      _bgmActive = false;
      return;
    }
    if (!forceRestart && _bgmActive && _lastPlayedBgmAsset == assetPath) {
      return;
    }

    _lastPlayedBgmAsset = assetPath;
    _bgmActive = true;

    try {
      final player = _ensureBgmPlayer();
      if (player != null) {
        await player.stop();
        await player.setReleaseMode(ReleaseMode.loop);
        await player.setVolume(_scaledBgmVolume());
        await player.play(AssetSource(assetPath));
      }
    } on MissingPluginException {
      _platformAudioBroken = true;
    } catch (_) {
      _bgmActive = false;
    }
  }

  Future<void> startBgm([BgmTrack track = BgmTrack.menu]) async {
    await playBgm(track);
  }

  Future<void> stopBgm() async {
    _bgmActive = false;
    try {
      await _bgmPlayer?.stop();
    } catch (_) {}
  }

  Future<void> pauseBgm() async {
    try {
      if (_bgmActive) {
        await _bgmPlayer?.pause();
      }
    } catch (_) {}
  }

  Future<void> resumeBgm() async {
    if (!_settings.bgmEnabled || _settings.bgmVolume <= 0) return;
    try {
      if (_bgmActive && _bgmPlayer != null) {
        await _bgmPlayer!.resume();
      } else if (_currentBgmTrack != null) {
        await playBgm(_currentBgmTrack!);
      }
    } catch (_) {}
  }

  Future<void> stopFoley() async {
    try {
      await _foleyPlayer?.stop();
    } catch (_) {}
  }

  // =========================================================================
  // UI & MINT Dialogue SFX
  // =========================================================================

  Future<void> playButtonClick() =>
      _playSfxAsset(sfxUiButtonClick, volumeMultiplier: 0.72);

  Future<void> playPanelToggle() =>
      _playSfxAsset(sfxMintPanelOpen, volumeMultiplier: 0.8);

  Future<void> playPageOrLabel() =>
      _playSfxAsset(sfxLabelStickerPage, volumeMultiplier: 0.88);

  Future<void> playDialoguePop() async {
    if (!_canPlayDialogueSfx()) return;
    await _playSfxAsset(sfxMintDialoguePop, volumeMultiplier: 0.78);
  }

  Future<void> playDialogueClick() async {
    if (!_canPlayDialogueSfx()) return;
    await _playSfxAsset(sfxMintDialogueNext, volumeMultiplier: 0.72);
  }

  Future<void> playDialogueCorrect() async {
    if (!_canPlayDialogueSfx()) return;
    await _playSfxAsset(sfxAnswerCorrect, volumeMultiplier: 0.85);
  }

  Future<void> playDialogueError() async {
    if (!_canPlayDialogueSfx()) return;
    await _playSfxAsset(
      sfxAnswerWrong,
      volumeMultiplier: 0.85,
      hapticLight: true,
    );
  }

  Future<void> playDialogueAlert() async {
    if (!_canPlayDialogueSfx()) return;
    await _playSfxAsset(sfxMintSafetyAlert, volumeMultiplier: 0.88);
  }

  // =========================================================================
  // Gameplay & Kitchen Minigame Foley SFX
  // =========================================================================

  Future<void> playSliceOrWash() => _playSfxAsset(
        sfxPrepWoodDrop,
        volumeMultiplier: 0.88,
        hapticLight: true,
      );

  Future<void> playSuccess() =>
      _playSfxAsset(sfxAnswerCorrect, volumeMultiplier: 0.9);

  Future<void> playError() =>
      _playSfxAsset(sfxAnswerWrong, volumeMultiplier: 0.9, hapticLight: true);

  Future<void> playTimerTick() =>
      _playSfxAsset(sfxTimerTick, volumeMultiplier: 0.75);

  Future<void> playSunMeshNet() =>
      _playSfxAsset(sfxSunMeshNet, volumeMultiplier: 0.88);

  Future<void> playFlySwat() =>
      _playSfxAsset(sfxFlySwat, volumeMultiplier: 0.88);

  Future<void> playBrineBottle() =>
      _playSfxAsset(sfxJarBrineBottle, volumeMultiplier: 0.85);

  Future<void> playGlassJarClink() =>
      _playSfxAsset(sfxGlassJarClink, volumeMultiplier: 0.88);

  Future<void> playCanMetalCheck() =>
      _playSfxAsset(sfxCanMetalCheck, volumeMultiplier: 0.88);

  Future<void> playJamPotStir() async {
    if (!_settings.sfxEnabled || _settings.sfxVolume <= 0) return;
    final now = DateTime.now();
    // Throttle boiling/simmer track so rapid stirring gestures sound smooth.
    if (_lastJamSimmerAt != null &&
        now.difference(_lastJamSimmerAt!) <
            const Duration(milliseconds: 2200)) {
      return;
    }
    _lastJamSimmerAt = now;
    await _playFoleyAsset(sfxJamPotBoiling, volumeMultiplier: 0.55);
  }

  // =========================================================================
  // Result, Game Over & Multiple Endings Audio
  // =========================================================================

  Future<void> playStarChime() async {
    await stopFoley();
    await _playSfxAsset(sfxGlassJarClink, volumeMultiplier: 0.85);
  }

  Future<void> playMissionCompleteFanfare() async {
    await stopFoley();
    await _playFoleyAsset(sfxLevelWinJingle, volumeMultiplier: 0.88);
  }

  /// Dark drum sting + Fallout-inspired wasteland ambient loop for Game Over.
  Future<void> playGameOverTone() async {
    await _playFoleyAsset(sfxGameOverDarkSting, volumeMultiplier: 0.82);
    await playBgm(BgmTrack.gameOver, forceRestart: true);
  }

  /// Ending celebration jingle + ending BGM tier for Multiple Endings cutscene.
  Future<void> playEndingFanfare(EndingTier tier) async {
    await stopFoley();
    if (tier == EndingTier.trueGolden || tier == EndingTier.good) {
      await _playFoleyAsset(sfxLevelWinJingle, volumeMultiplier: 0.72);
      await playBgm(BgmTrack.endingGolden, forceRestart: true);
    } else {
      await playBgm(BgmTrack.endingNormal, forceRestart: true);
    }
  }
}
