import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pantry_rescue/data/character_data.dart';
import 'package:pantry_rescue/data/level_data.dart';
import 'package:pantry_rescue/game/components/character/character_controller.dart';
import 'package:pantry_rescue/game/components/character/character_expression.dart';
import 'package:pantry_rescue/game/systems/gameplay_controller.dart';
import 'package:pantry_rescue/models/ending.dart';
import 'package:pantry_rescue/models/game_progress.dart';
import 'package:pantry_rescue/models/level.dart';
import 'package:pantry_rescue/screens/encyclopedia_screen.dart';
import 'package:pantry_rescue/screens/ending_cutscene_screen.dart';
import 'package:pantry_rescue/screens/game_over_screen.dart';
import 'package:pantry_rescue/screens/gameplay_screen.dart';
import 'package:pantry_rescue/screens/level_selection_screen.dart';
import 'package:pantry_rescue/screens/main_menu_screen.dart';
import 'package:pantry_rescue/screens/result_screen.dart';
import 'package:pantry_rescue/services/audio_service.dart';
import 'package:pantry_rescue/services/character_dialogue_service.dart';
import 'package:pantry_rescue/services/save_service.dart';
import 'package:pantry_rescue/widgets/character/character_panel.dart';
import 'package:pantry_rescue/widgets/character/character_portrait.dart';
import 'package:pantry_rescue/widgets/character/character_tap_button.dart';
import 'package:pantry_rescue/widgets/tutorial_overlay.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SaveService.instance.init();
    await SaveService.instance.resetProgress();
    await CharacterDialogueService.instance.resetSeenIntros();
    AudioService.instance.updateSettings(const AudioSettings());
  });

  group('MINT Original Assets & Script Integrity', () {
    test('Original 4 PNG assets exist with exact bundled files and safe future fallbacks', () {
      const dedicated = [
        CharacterExpression.normal,
        CharacterExpression.talking,
        CharacterExpression.pout,
        CharacterExpression.worried,
      ];
      for (final expr in dedicated) {
        expect(expr.hasDedicatedAsset, isTrue);
        final file = File(expr.assetPath);
        expect(file.existsSync(), isTrue, reason: 'Missing ${expr.assetPath}');
        expect(file.lengthSync(), greaterThan(30000));
      }

      const future = [
        CharacterExpression.happy,
        CharacterExpression.determined,
        CharacterExpression.thinking,
        CharacterExpression.relieved,
      ];
      for (final expr in future) {
        expect(expr.hasDedicatedAsset, isFalse);
        expect(File(expr.assetPath).existsSync(), isTrue);
      }
    });

    test('CharacterData covers all 10 levels, phases, endings, and encyclopedia topics', () {
      for (int lvl = 1; lvl <= 10; lvl++) {
        final intro = CharacterData.levelIntroLines(lvl);
        expect(intro.length, 2);
        expect(intro.every((l) => l.textTh.isNotEmpty), isTrue);
        expect(intro.every((l) => l.mode == DialogueMode.tap), isTrue);
        expect(CharacterData.levelReplayGreeting(lvl).mode, DialogueMode.auto);
      }
      for (final phase in GameplayPhase.values) {
        expect(CharacterData.phaseGuidanceLine(1, phase).textTh.isNotEmpty, isTrue);
      }
      for (final tier in EndingTier.values) {
        expect(CharacterData.endingRemark(tier).textTh.isNotEmpty, isTrue);
      }
      for (int idx = 0; idx <= 7; idx++) {
        expect(CharacterData.encyclopediaRemark(idx).textTh.isNotEmpty, isTrue);
      }
    });
  });

  group('CharacterController Mixed Dialogue, Events & Timer Safety', () {
    test('Tap dialogue advances and marks intro seen for replay skip while preserving safety warnings', () {
      final lvl2 = LevelData.byNumber(2);
      final gameplay = GameplayController(level: lvl2, random: Random(2));
      final charCtrl = CharacterController();
      addTearDown(() {
        charCtrl.dispose();
        gameplay.dispose();
      });

      // First launch -> full Tap Dialogue intro expanded
      charCtrl.attachToGameplay(gameplay);
      expect(charCtrl.hasActiveDialogue, isTrue);
      expect(charCtrl.isTapMode, isTrue);
      expect(charCtrl.isPanelExpanded, isTrue);

      final firstText = charCtrl.currentLine!.textTh;
      charCtrl.advanceDialogue();
      expect(charCtrl.hasActiveDialogue, isTrue);
      expect(charCtrl.currentLine!.textTh, isNot(firstText));

      // Final tap completes intro and marks Level 2 seen
      charCtrl.advanceDialogue();
      expect(charCtrl.hasActiveDialogue, isFalse);
      expect(CharacterDialogueService.instance.hasSeenLevelIntro(2), isTrue);

      // Recall button summons contextual phase guidance
      charCtrl.expandPanel(levelNumber: 2, phase: GameplayPhase.minigame);
      expect(charCtrl.isPanelExpanded, isTrue);
      expect(charCtrl.hasActiveDialogue, isTrue);

      // Replay Level 2 -> brief non-blocking Auto greeting, not forced Tap sequence
      final gameplayReplay = GameplayController(level: lvl2, random: Random(3));
      final charReplay = CharacterController();
      addTearDown(() {
        charReplay.dispose();
        gameplayReplay.dispose();
      });
      charReplay.attachToGameplay(gameplayReplay);
      expect(charReplay.isAutoMode, isTrue);
      expect(charReplay.isPanelExpanded, isFalse);

      // Critical food-safety warning STILL triggers on Quality Check / spoiled mistakes
      charReplay.handleEvent(
        const CharacterGameEvent(
          type: CharacterGameEventType.foodSafetyWarning,
          levelNumber: 2,
          detailTh: 'พบจุดเชื้อรา',
          isSafetyCritical: true,
        ),
      );
      expect(charReplay.expression, CharacterExpression.worried);
      expect(charReplay.currentLine?.isSafetyCritical, isTrue);
    });

    test('Pause stops active Auto timer and Resume/Dispose manage timers cleanly', () async {
      final charCtrl = CharacterController();
      charCtrl.showDialogue(const [
        CharacterDialogueLine(
          textTh: 'ทดสอบข้อความอัตโนมัติ',
          expression: CharacterExpression.normal,
          mode: DialogueMode.auto,
          autoDuration: Duration(milliseconds: 500),
        ),
      ]);
      expect(charCtrl.hasActiveTimer, isTrue);

      // Pause cancels timer immediately
      charCtrl.setPaused(true);
      expect(charCtrl.hasActiveTimer, isFalse);
      expect(charCtrl.hasActiveDialogue, isTrue);

      // Resume schedules remaining auto duration and completes
      charCtrl.setPaused(false);
      expect(charCtrl.hasActiveTimer, isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 620));
      expect(charCtrl.hasActiveDialogue, isFalse);

      // Queue replacement never stacks
      charCtrl.showDialogue(const [
        CharacterDialogueLine(textTh: 'อันแรก', mode: DialogueMode.tap),
        CharacterDialogueLine(textTh: 'อันสอง', mode: DialogueMode.tap),
      ]);
      charCtrl.showDialogue(const [
        CharacterDialogueLine(textTh: 'แทนที่ทันที', mode: DialogueMode.auto),
      ]);
      expect(charCtrl.currentLine?.textTh, 'แทนที่ทันที');
      expect(charCtrl.hasNextLine, isFalse);

      charCtrl.dispose();
      expect(charCtrl.hasActiveTimer, isFalse);
      expect(charCtrl.isDisposed, isTrue);
    });

    test('Event-driven expressions switch accurately without coupling game rules', () {
      final charCtrl = CharacterController();
      addTearDown(charCtrl.dispose);

      charCtrl.handleEvent(
        const CharacterGameEvent(
          type: CharacterGameEventType.correctAnswer,
          levelNumber: 1,
        ),
      );
      expect(charCtrl.expression, CharacterExpression.normal);

      charCtrl.handleEvent(
        const CharacterGameEvent(
          type: CharacterGameEventType.wrongAnswer,
          levelNumber: 1,
          detailTh: 'ผิดลำดับ',
        ),
      );
      expect(charCtrl.expression, CharacterExpression.pout);

      charCtrl.handleEvent(
        const CharacterGameEvent(
          type: CharacterGameEventType.foodSafetyWarning,
          levelNumber: 7,
          detailTh: 'กระป๋องบวมพอง',
          isSafetyCritical: true,
        ),
      );
      expect(charCtrl.expression, CharacterExpression.worried);

      charCtrl.handleEvent(
        const CharacterGameEvent(
          type: CharacterGameEventType.missionComplete,
          levelNumber: 1,
        ),
      );
      expect(charCtrl.expression, CharacterExpression.normal);
      expect(charCtrl.currentLine?.textTh, contains('ภารกิจสำเร็จ'));
    });

    test('Dialogue SFX hooks safely handle disabled SFX and rapid calls', () async {
      AudioService.instance.updateSettings(const AudioSettings(sfxEnabled: false));
      await AudioService.instance.playDialoguePop();
      await AudioService.instance.playDialogueClick();
      await AudioService.instance.playDialogueCorrect();
      await AudioService.instance.playDialogueError();
      await AudioService.instance.playDialogueAlert();
      await AudioService.instance.playMissionCompleteFanfare();
    });
  });

  group('MINT UI Screen Integrations (Zero Overflow on 844x390 & 640x360)', () {
    Future<void> setSize(WidgetTester tester, Size size) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    }

    testWidgets('MainMenu, LevelSelection, Tutorial, and Encyclopedia display MINT cleanly',
        (WidgetTester tester) async {
      for (final size in const [Size(844, 390), Size(640, 360)]) {
        await setSize(tester, size);

        // MainMenu + tap greeting cycle
        await tester.pumpWidget(MaterialApp(key: UniqueKey(), home: const MainMenuScreen()));
        await tester.pumpAndSettle();
        expect(find.byType(MintPortrait), findsOneWidget);
        await tester.tap(find.textContaining('มิ้น:'));
        await tester.pumpAndSettle();

        // LevelSelection + locked level triggers pout reaction
        await tester.pumpWidget(MaterialApp(key: UniqueKey(), home: const LevelSelectionScreen()));
        await tester.pumpAndSettle();
        expect(find.byType(MintPortrait), findsOneWidget);
        await tester.tap(find.text('ด่าน 2'));
        await tester.pump(const Duration(milliseconds: 120));
        expect(find.textContaining('ยังล็อกอยู่นะ'), findsOneWidget);

        // TutorialOverlay slides
        await tester.pumpWidget(
          MaterialApp(
            key: UniqueKey(),
            home: Scaffold(body: TutorialOverlay(onClose: () {})),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(MintPortrait), findsOneWidget);
        await tester.tap(find.text('ถัดไป'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('ถัดไป'));
        await tester.pumpAndSettle();
        expect(find.textContaining('ห้ามชิม'), findsWidgets);

        // Encyclopedia
        await tester.pumpWidget(MaterialApp(key: UniqueKey(), home: const EncyclopediaScreen()));
        await tester.pumpAndSettle();
        expect(find.byType(MintPortrait), findsOneWidget);
      }
    });

    testWidgets('GameplayScreen Side Panel toggles, skips, and fits cleanly on 844x390 & 640x360',
        (WidgetTester tester) async {
      // Mark tutorial completed so Level 1 auto-opens MINT side intro cleanly
      await SaveService.instance.setTutorialCompleted(true);

      for (final size in const [Size(844, 390), Size(640, 360)]) {
        await CharacterDialogueService.instance.resetSeenIntros();
        await setSize(tester, size);
        await tester.pumpWidget(
          MaterialApp(
            key: UniqueKey(),
            home: GameplayScreen(
              key: ValueKey<Size>(size),
              level: LevelData.byNumber(1),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 180));

        expect(find.byType(CharacterTapButton), findsOneWidget);
        expect(find.byType(CharacterSidePanel), findsOneWidget);

        // Tap Skip to dismiss intro cleanly
        await tester.tap(find.text('ข้าม'));
        await tester.pump(const Duration(milliseconds: 120));
        expect(find.byType(CharacterSidePanel), findsNothing);

        // Recall MINT back via HUD CharacterTapButton
        await tester.tap(find.byType(CharacterTapButton));
        await tester.pump(const Duration(milliseconds: 120));
        expect(find.byType(CharacterSidePanel), findsOneWidget);
      }
    });

    testWidgets('Result, EndingCutscene, and GameOver display MINT without overflow',
        (WidgetTester tester) async {
      await setSize(tester, const Size(640, 360));

      const winResult = LevelResult(
        levelNumber: 4,
        levelTitleTh: 'การดอง',
        passed: true,
        score: 520,
        stars: 3,
        accuracyPercent: 100,
        heartsRemaining: 3,
        spoiledCaughtCount: 2,
        takeawayTh: 'สรุปความรู้การดอง',
      );
      await tester.pumpWidget(const MaterialApp(home: ResultScreen(result: winResult)));
      await tester.pumpAndSettle();
      expect(find.byType(MintPortrait), findsOneWidget);
      expect(find.textContaining('ภารกิจสำเร็จ'), findsWidgets);

      const failResult = LevelResult(
        levelNumber: 4,
        levelTitleTh: 'การดอง',
        passed: false,
        score: 120,
        stars: 0,
        accuracyPercent: 40,
        heartsRemaining: 0,
        spoiledCaughtCount: 0,
        takeawayTh: 'สรุป',
        failureReasonTh: 'น้ำดองขุ่น',
        gameOverReason: GameOverReason.qualityCheckFailed,
      );
      await tester.pumpWidget(const MaterialApp(home: GameOverScreen(result: failResult)));
      await tester.pump(const Duration(milliseconds: 120));
      expect(find.byType(MintPortrait), findsOneWidget);

      await tester.pumpWidget(
        const MaterialApp(home: EndingCutsceneScreen(totalStars: 28)),
      );
      await tester.pump(const Duration(milliseconds: 120));
      await tester.tap(find.text('ข้ามไปสรุป'));
      await tester.pumpAndSettle();
      expect(find.byType(MintPortrait), findsOneWidget);
    });
  });
}
