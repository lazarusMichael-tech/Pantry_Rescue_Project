import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pantry_rescue/data/level_data.dart';
import 'package:pantry_rescue/game/systems/gameplay_controller.dart';
import 'package:pantry_rescue/models/ending.dart';
import 'package:pantry_rescue/models/game_progress.dart';
import 'package:pantry_rescue/services/audio_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AudioService & CC0 Asset Bundle Verification', () {
    setUp(() {
      AudioService.instance.updateSettings(const AudioSettings());
      AudioService.instance.clearPlayedHistoryForTest();
    });

    test('All 6 BGM and 18 SFX assets declared in AudioService exist and are Apple-compatible', () {
      for (final relPath in AudioService.bgmAssets.values) {
        final file = File('assets/$relPath');
        expect(file.existsSync(), isTrue, reason: 'Missing BGM asset: $relPath');
        expect(file.lengthSync(), greaterThan(1024));
        expect(
          relPath.endsWith('.mp3') || relPath.endsWith('.wav'),
          isTrue,
          reason: 'Unsupported BGM format for iOS/macOS AVPlayer: $relPath',
        );
      }

      const sfxAssets = [
        AudioService.sfxUiButtonClick,
        AudioService.sfxMintDialoguePop,
        AudioService.sfxMintDialogueNext,
        AudioService.sfxMintPanelOpen,
        AudioService.sfxMintSafetyAlert,
        AudioService.sfxAnswerCorrect,
        AudioService.sfxAnswerWrong,
        AudioService.sfxLevelWinJingle,
        AudioService.sfxGameOverDarkSting,
        AudioService.sfxTimerTick,
        AudioService.sfxPrepWoodDrop,
        AudioService.sfxSunMeshNet,
        AudioService.sfxFlySwat,
        AudioService.sfxJarBrineBottle,
        AudioService.sfxGlassJarClink,
        AudioService.sfxJamPotBoiling,
        AudioService.sfxCanMetalCheck,
        AudioService.sfxLabelStickerPage,
      ];

      expect(sfxAssets.length, 18);
      for (final relPath in sfxAssets) {
        final file = File('assets/$relPath');
        expect(file.existsSync(), isTrue, reason: 'Missing SFX asset: $relPath');
        expect(file.lengthSync(), greaterThan(512));
        expect(
          relPath.endsWith('.mp3') || relPath.endsWith('.wav'),
          isTrue,
          reason: 'Unsupported SFX format for iOS/macOS AVPlayer: $relPath',
        );
      }

      final oggFiles = Directory('assets/audio')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.toLowerCase().endsWith('.ogg'))
          .toList();
      expect(oggFiles, isEmpty, reason: 'No .ogg files should remain under assets/audio');
    });

    test('BGM switches and mute settings behave cleanly', () async {
      final audio = AudioService.instance;
      await audio.playBgm(BgmTrack.menu);
      expect(audio.isBgmPlaying, isTrue);
      expect(audio.lastPlayedBgmAsset, AudioService.bgmAssets[BgmTrack.menu]);

      await audio.playBgm(BgmTrack.crisis);
      expect(audio.lastPlayedBgmAsset, AudioService.bgmAssets[BgmTrack.crisis]);

      audio.updateSettings(const AudioSettings(bgmEnabled: false));
      expect(audio.isBgmPlaying, isFalse);

      audio.updateSettings(const AudioSettings(bgmEnabled: true, bgmVolume: 0.7));
      expect(audio.isBgmPlaying, isTrue);
    });

    test('GameOver and Ending fanfare dispatch the matching CC0 tracks', () async {
      final audio = AudioService.instance;

      await audio.playGameOverTone();
      expect(audio.lastPlayedBgmAsset, AudioService.bgmAssets[BgmTrack.gameOver]);
      expect(
        audio.playedSfxAssets,
        contains(AudioService.sfxGameOverDarkSting),
      );

      audio.clearPlayedHistoryForTest();
      await audio.playEndingFanfare(EndingTier.normal);
      expect(
        audio.lastPlayedBgmAsset,
        AudioService.bgmAssets[BgmTrack.endingNormal],
      );

      await audio.playEndingFanfare(EndingTier.trueGolden);
      expect(
        audio.lastPlayedBgmAsset,
        AudioService.bgmAssets[BgmTrack.endingGolden],
      );
      expect(audio.playedSfxAssets, contains(AudioService.sfxLevelWinJingle));
    });

    test('GameplayController dispatches bespoke minigame SFX cleanly', () {
      final audio = AudioService.instance;
      final level3 = LevelData.byNumber(3);
      final controller = GameplayController(level: level3);

      final correctOpt = controller.shuffledMethodOptions.firstWhere((o) => o.isCorrect);
      controller.submitMethodChoiceById(correctOpt.id);
      for (final prep in List.of(controller.remainingPrepItems)) {
        controller.handlePrepAction(prep.id, discarded: prep.shouldDiscard);
      }

      audio.clearPlayedHistoryForTest();
      controller.coverSunNet();
      expect(audio.lastPlayedSfxAsset, AudioService.sfxSunMeshNet);

      controller.swatSunPest();
      expect(audio.lastPlayedSfxAsset, AudioService.sfxFlySwat);

      controller.dispose();
    });
  });
}
