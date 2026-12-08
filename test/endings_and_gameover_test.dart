import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pantry_rescue/data/ending_narrative_data.dart';
import 'package:pantry_rescue/data/level_data.dart';
import 'package:pantry_rescue/game/systems/gameplay_controller.dart';
import 'package:pantry_rescue/main.dart';
import 'package:pantry_rescue/models/ending.dart';
import 'package:pantry_rescue/models/level.dart';
import 'package:pantry_rescue/screens/ending_cutscene_screen.dart';
import 'package:pantry_rescue/screens/game_over_screen.dart';
import 'package:pantry_rescue/screens/gameplay_screen.dart';
import 'package:pantry_rescue/services/save_service.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SaveService.instance.init();
    await SaveService.instance.resetProgress();
  });

  group('Ending Tiers & Narrative Data', () {
    test('Maps total stars to Normal (<18), Good (18-26), and True Golden (27-30)', () {
      expect(EndingTier.fromTotalStars(0), EndingTier.normal);
      expect(EndingTier.fromTotalStars(17), EndingTier.normal);
      expect(EndingTier.fromTotalStars(18), EndingTier.good);
      expect(EndingTier.fromTotalStars(26), EndingTier.good);
      expect(EndingTier.fromTotalStars(27), EndingTier.trueGolden);
      expect(EndingTier.fromTotalStars(30), EndingTier.trueGolden);
    });

    test('All 3 GameOverReasons and 3 EndingTiers have complete Thai narratives', () {
      for (final reason in GameOverReason.values) {
        final data = EndingNarrativeData.gameOverFor(reason);
        expect(data.headlineTh.isNotEmpty, isTrue);
        expect(data.narrationParagraphsTh, isNotEmpty);
        expect(data.lessonNoteTh.isNotEmpty, isTrue);
      }

      for (final tier in EndingTier.values) {
        final ending = EndingNarrativeData.endingForTier(tier);
        expect(ending.titleTh.isNotEmpty, isTrue);
        expect(ending.slidesTh.length, greaterThanOrEqualTo(2));
        expect(ending.encouragementTh.isNotEmpty, isTrue);
      }
    });
  });

  group('GameplayController Context-Specific GameOverReason', () {
    test('Emits qualityCheckFailed when failing Quality Check', () {
      final level1 = LevelData.byNumber(1);
      final c = GameplayController(level: level1, random: Random(5));

      c.submitMethodChoice(
        c.shuffledMethodOptions.indexWhere((o) => o.isCorrect),
      );
      for (final prep in level1.prepItems) {
        c.handlePrepAction(prep.id, discarded: prep.shouldDiscard);
      }
      final correctSteps = level1.stepOrderItems
          .where((s) => !s.isDistractor)
          .toList()
        ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
      for (final step in correctSteps) {
        c.submitStepOrder(step.id);
      }

      // Deliberately make 3 wrong Quality Check decisions
      final item = c.activeQualityItem!;
      for (int i = 0; i < 3; i++) {
        c.submitQualityCheck(item.id, markSafe: !item.isSafe);
      }

      expect(c.phase, GameplayPhase.failed);
      final result = c.buildResult();
      expect(result.gameOverReason, GameOverReason.qualityCheckFailed);
      c.dispose();
    });

    test('Emits preservationFailed when failing Dehydration heat control', () {
      final level2 = LevelData.byNumber(2);
      final c = GameplayController(level: level2, random: Random(5));

      c.submitMethodChoice(
        c.shuffledMethodOptions.indexWhere((o) => o.isCorrect),
      );
      for (final prep in level2.prepItems) {
        c.handlePrepAction(prep.id, discarded: prep.shouldDiscard);
      }

      c.dehydrationSim.heatNeedle = 90.0; // Too hot outside sweet zone
      for (int i = 0; i < 3; i++) {
        c.triggerDehydrationPulse();
      }

      expect(c.phase, GameplayPhase.failed);
      expect(
        c.buildResult().gameOverReason,
        GameOverReason.preservationFailed,
      );
      c.dispose();
    });

    test('Emits packagingOrStorageFailed when failing FIFO storage ordering', () {
      final level8 = LevelData.byNumber(8);
      final c = GameplayController(level: level8, random: Random(5));

      c.submitMethodChoice(
        c.shuffledMethodOptions.indexWhere((o) => o.isCorrect),
      );
      for (final prep in level8.prepItems) {
        c.handlePrepAction(prep.id, discarded: prep.shouldDiscard);
      }

      // Pick the newest FIFO item instead of order 1 three times
      final wrongItem = level8.fifoItems.firstWhere((f) => f.fifoOrder == 4);
      for (int i = 0; i < 3; i++) {
        c.selectFifoItem(wrongItem.id);
      }

      expect(c.phase, GameplayPhase.failed);
      expect(
        c.buildResult().gameOverReason,
        GameOverReason.packagingOrStorageFailed,
      );
      c.dispose();
    });
  });

  group('SaveService Ending Unlock & Widget Screens', () {
    Future<void> setLandscapeSize(WidgetTester tester, Size size) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    }

    test('Completing Level 10 persists ending tier and unlocks replay', () async {
      for (int lvl = 1; lvl <= 10; lvl++) {
        await SaveService.instance.saveLevelResult(
          LevelResult(
            levelNumber: lvl,
            levelTitleTh: 'ด่าน $lvl',
            passed: true,
            score: 500,
            stars: 3,
            accuracyPercent: 100,
            heartsRemaining: 3,
            spoiledCaughtCount: 2,
            takeawayTh: 'ok',
          ),
        );
      }
      final progress = await SaveService.instance.loadProgress();
      expect(progress.totalStars, 30);
      expect(progress.hasCompletedCampaign, isTrue);
      expect(progress.currentEndingTier, EndingTier.trueGolden);
      expect(progress.unlockedEndingIds, contains(EndingTier.trueGolden.name));
    });

    testWidgets(
        'GameOverScreen renders all 3 causes without overflow on 640x360 and replays level',
        (WidgetTester tester) async {
      await setLandscapeSize(tester, const Size(640, 360));

      for (final reason in GameOverReason.values) {
        final narrative = EndingNarrativeData.gameOverFor(reason);
        await tester.pumpWidget(
          MaterialApp(
            home: GameOverScreen(
              key: ValueKey<GameOverReason>(reason),
              result: LevelResult(
                levelNumber: 4,
                levelTitleTh: 'การดอง',
                passed: false,
                score: 120,
                stars: 0,
                accuracyPercent: 40,
                heartsRemaining: 0,
                spoiledCaughtCount: 0,
                takeawayTh: 'สรุป',
                failureReasonTh: 'พลาดในการทดสอบ',
                gameOverReason: reason,
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 150));

        // Tap screen to reveal full typewriter text immediately
        await tester.tap(find.byType(GameOverScreen));
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text(narrative.headlineTh), findsOneWidget);
        expect(
          find.text('ย้อนกลับไปแก้ไขภารกิจ (เล่นด่านนี้อีกครั้ง)'),
          findsOneWidget,
        );
      }

      // Tap Replay button and verify navigation to GameplayScreen
      await tester.tap(find.text('ย้อนกลับไปแก้ไขภารกิจ (เล่นด่านนี้อีกครั้ง)'));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byType(GameplayScreen), findsOneWidget);
    });

    testWidgets(
        'EndingCutsceneScreen renders all 3 star tiers without overflow and Main Menu shows replay',
        (WidgetTester tester) async {
      await setLandscapeSize(tester, const Size(844, 390));

      for (final stars in [14, 22, 29]) {
        final expected = EndingNarrativeData.endingForStars(stars);
        await tester.pumpWidget(
          MaterialApp(
            home: EndingCutsceneScreen(
              key: ValueKey<int>(stars),
              totalStars: stars,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 120));
        expect(find.text(expected.titleTh), findsOneWidget);
        expect(find.text('$stars/30 ดาว'), findsOneWidget);

        // Advance through slides cleanly
        await tester.tap(find.text('ข้ามไปสรุป'));
        await tester.pumpAndSettle();
        expect(find.text('เก็บดาวเพิ่ม'), findsOneWidget);
        expect(find.text('กลับเมนูหลัก'), findsOneWidget);
      }

      // After completing Level 10, MainMenuScreen displays "ชมฉากจบอีกครั้ง"
      await SaveService.instance.saveLevelResult(
        const LevelResult(
          levelNumber: 10,
          levelTitleTh: 'ภารกิจ Food Security',
          passed: true,
          score: 600,
          stars: 3,
          accuracyPercent: 100,
          heartsRemaining: 3,
          spoiledCaughtCount: 2,
          takeawayTh: 'สรุป',
        ),
      );

      await tester.pumpWidget(const PantryRescueApp());
      await tester.pumpAndSettle();
      expect(find.text('ชมฉากจบอีกครั้ง'), findsOneWidget);

      await tester.tap(find.text('ชมฉากจบอีกครั้ง'));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byType(EndingCutsceneScreen), findsOneWidget);
    });
  });
}
