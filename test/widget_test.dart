import 'dart:math';

import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pantry_rescue/data/ingredient_data.dart';
import 'package:pantry_rescue/data/level_data.dart';
import 'package:pantry_rescue/data/preservation_data.dart';
import 'package:pantry_rescue/game/pantry_rescue_game.dart';
import 'package:pantry_rescue/game/systems/gameplay_controller.dart';
import 'package:pantry_rescue/main.dart';
import 'package:pantry_rescue/models/level.dart';
import 'package:pantry_rescue/screens/result_screen.dart';
import 'package:pantry_rescue/services/save_service.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SaveService.instance.init();
    await SaveService.instance.resetProgress();
  });

  group('Curriculum & Reference Data Integrity', () {
    test('Loads all 10 curriculum levels with quality checks and takeaways', () {
      expect(LevelData.levels.length, 10);
      for (int i = 0; i < 10; i++) {
        final level = LevelData.levels[i];
        expect(level.levelNumber, i + 1);
        expect(level.titleTh.isNotEmpty, isTrue);
        expect(
          level.methodOptions.length,
          4,
          reason: 'Level ${level.levelNumber} must have 4 options (1 correct + 3 distractors)',
        );
        expect(level.methodOptions.where((o) => o.isCorrect).length, 1);
        expect(level.qualityCheckItems.isNotEmpty, isTrue);
        expect(
          level.qualityCheckItems.any((q) => !q.isSafe),
          isTrue,
          reason: 'Level ${level.levelNumber} must test spoiled item rejection',
        );
        expect(level.knowledgeTakeawayTh.isNotEmpty, isTrue);
      }

      // Level 1 step ordering has 3 correct steps + 3 distractors = 6 options
      final level1Steps = LevelData.byNumber(1).stepOrderItems;
      expect(level1Steps.length, 6);
      expect(level1Steps.where((s) => !s.isDistractor).length, 3);
      expect(level1Steps.where((s) => s.isDistractor).length, 3);

      // Level 7 packaging tasks each have 4 container options
      for (final task in LevelData.byNumber(7).packagingTasks) {
        expect(task.containerOptions.length, 4);
      }
    });

    test('Loads all 6 preservation guides and 4 standard references', () {
      expect(PreservationData.guides.length, 6);
      expect(PreservationData.references.length, 4);
      expect(
        PreservationData.spoilageWarningChecklist.length,
        greaterThanOrEqualTo(5),
      );
      expect(IngredientData.catalog.any((e) => e.isSpoiled), isTrue);
    });
  });

  group('GameplayController & SaveService Progression', () {
    test('Completing Level 1 unlocks Level 2 and awards 3 stars on 100% accuracy', () async {
      final level1 = LevelData.byNumber(1);
      final controller = GameplayController(level: level1, random: Random(7));

      expect(controller.phase, GameplayPhase.methodChoice);
      final correctIdx =
          controller.shuffledMethodOptions.indexWhere((o) => o.isCorrect);
      controller.submitMethodChoice(correctIdx);

      expect(controller.phase, GameplayPhase.preparation);
      for (final prep in level1.prepItems) {
        controller.handlePrepAction(prep.id, discarded: prep.shouldDiscard);
      }

      expect(controller.phase, GameplayPhase.minigame);
      final correctSteps = level1.stepOrderItems
          .where((s) => !s.isDistractor)
          .toList()
        ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
      for (final step in correctSteps) {
        controller.submitStepOrder(step.id);
      }

      expect(controller.phase, GameplayPhase.qualityCheck);
      for (final qc in controller.qualityCheckQueue) {
        controller.submitQualityCheck(qc.id, markSafe: qc.isSafe);
      }

      expect(controller.phase, GameplayPhase.completed);
      final result = controller.buildResult();
      expect(result.passed, isTrue);
      expect(result.stars, 3);
      expect(result.spoiledCaughtCount, greaterThanOrEqualTo(2));

      final saved = await SaveService.instance.saveLevelResult(result);
      expect(saved.highestUnlockedLevel, 2);
      expect(saved.starsForLevel(1), 3);

      controller.dispose();
    });

    test('All 10 levels can be played end-to-end to completion without getting stuck', () {
      for (final level in LevelData.levels) {
        final c = GameplayController(
          level: level,
          random: Random(level.levelNumber),
        );

        // Phase 1: Method Choice (shuffled)
        final correctIdx =
            c.shuffledMethodOptions.indexWhere((o) => o.isCorrect);
        c.submitMethodChoice(correctIdx);

        // Phase 2: Preparation
        if (c.phase == GameplayPhase.preparation) {
          for (final prep in level.prepItems) {
            c.handlePrepAction(prep.id, discarded: prep.shouldDiscard);
          }
        }

        // Phase 3: Minigame
        expect(c.phase, GameplayPhase.minigame,
            reason: 'Level ${level.levelNumber} should enter minigame phase');
        switch (level.minigameType) {
          case LevelMinigameType.tutorialSort:
          case LevelMinigameType.picklingOrder:
          case LevelMinigameType.reliefKitPack:
          case LevelMinigameType.foodSecurityFinale:
            final ordered = level.stepOrderItems
                .where((s) => !s.isDistractor)
                .toList()
              ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
            for (final step in ordered) {
              c.submitStepOrder(step.id);
            }
            break;
          case LevelMinigameType.dehydrationHeat:
            for (int i = 0; i < 4; i++) {
              c.triggerDehydrationPulse();
            }
            break;
          case LevelMinigameType.sunDryingNet:
            c.coverSunNet();
            c.swatSunPest();
            c.swatSunPest();
            c.swatSunPest();
            c.flipSunFood();
            c.flipSunFood();
            break;
          case LevelMinigameType.fermentationControl:
            for (final t in GameplayController.fermentationTasks) {
              if (t['safe'] == true) {
                c.selectFermentationTask(t['id'] as String);
              }
            }
            break;
          case LevelMinigameType.jamStirring:
            for (int i = 0; i < 4; i++) {
              c.stirJamPot();
            }
            break;
          case LevelMinigameType.packagingLabel:
            for (final task in level.packagingTasks) {
              c.selectContainerForCurrentTask(task.recommendedContainerId);
              c.updateLabelPlacementState(
                foodNamePlaced: true,
                datePlaced: true,
                isOverlapping: false,
              );
              c.sealAndFinishPackagingTask();
            }
            break;
          case LevelMinigameType.fifoStorage:
            final ordered = [...level.fifoItems]
              ..sort((a, b) => a.fifoOrder.compareTo(b.fifoOrder));
            for (final item in ordered) {
              c.selectFifoItem(item.id);
            }
            break;
        }

        // Phase 4: Mandatory Quality Check (uses randomized queue)
        expect(c.phase, GameplayPhase.qualityCheck,
            reason: 'Level ${level.levelNumber} should enter quality check phase');
        for (final qc in c.qualityCheckQueue) {
          c.submitQualityCheck(qc.id, markSafe: qc.isSafe);
        }

        expect(c.phase, GameplayPhase.completed,
            reason: 'Level ${level.levelNumber} must complete cleanly');
        expect(c.buildResult().passed, isTrue);
        c.dispose();
      }
    });

    test('Failing 3 food-safety actions transitions to failed state', () {
      final level7 = LevelData.byNumber(7);
      final controller = GameplayController(level: level7, random: Random(3));
      final wrongIdx =
          controller.shuffledMethodOptions.indexWhere((o) => !o.isCorrect);

      controller.submitMethodChoice(wrongIdx);
      controller.submitMethodChoice(wrongIdx);
      controller.submitMethodChoice(wrongIdx);

      expect(controller.hearts, 0);
      expect(controller.phase, GameplayPhase.failed);
      expect(controller.buildResult().passed, isFalse);

      controller.dispose();
    });
  });

  group('Landscape Widget Smoke & Integration Tests', () {
    Future<void> setLandscapeSize(WidgetTester tester, Size size) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    }

    testWidgets(
        'MainMenu renders without overflow on 844x390 and compact 640x360 Landscape',
        (WidgetTester tester) async {
      await setLandscapeSize(tester, const Size(844, 390));
      await tester.pumpWidget(const PantryRescueApp());
      await tester.pumpAndSettle();

      expect(find.text('PANTRY RESCUE'), findsOneWidget);
      expect(find.text('เลือกด่าน (10)'), findsOneWidget);
      expect(find.text('สารานุกรม'), findsOneWidget);

      await setLandscapeSize(tester, const Size(640, 360));
      await tester.pumpAndSettle();
      expect(find.text('PANTRY RESCUE'), findsOneWidget);
    });

    testWidgets(
        'Navigates Main Menu -> Encyclopedia (Shimmer), Settings, Level Selection, and Timed Level 9',
        (WidgetTester tester) async {
      // Unlock all 10 levels so we can also test timed Level 9 HUD on compact 640x360
      await SaveService.instance.saveLevelResult(
        const LevelResult(
          levelNumber: 8,
          levelTitleTh: 'คลังเสบียง',
          passed: true,
          score: 500,
          stars: 3,
          accuracyPercent: 100,
          heartsRemaining: 3,
          spoiledCaughtCount: 2,
          takeawayTh: 'FIFO',
        ),
      );

      await setLandscapeSize(tester, const Size(640, 360));
      await tester.pumpWidget(const PantryRescueApp());
      await tester.pumpAndSettle();

      // Open Encyclopedia and switch topics
      await tester.tap(find.text('สารานุกรม'));
      await tester.pumpAndSettle();
      expect(find.text('1. การอบแห้ง'), findsOneWidget);
      final spoilageFinder = find.text('สัญญาณอาหารเสื่อมสภาพ');
      await tester.scrollUntilVisible(
        spoilageFinder,
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(spoilageFinder);
      await tester.pumpAndSettle();
      expect(find.textContaining('Quality Check'), findsWidgets);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      // Open Settings and toggle BGM
      await tester.tap(find.text('ตั้งค่า'));
      await tester.pumpAndSettle();
      expect(find.text('ระบบเสียง (Audio Settings)'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      // Open Level Selection -> launch Level 9 (with active countdown timer) on compact 640x360
      await tester.tap(find.text('เลือกด่าน (10)'));
      await tester.pumpAndSettle();
      final level9Tile = find.text('ภารกิจช่วยเหลือผู้ประสบภัย');
      await tester.scrollUntilVisible(
        level9Tile,
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(level9Tile);
      await tester.pumpAndSettle();
      await tester.tap(level9Tile);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('ด่าน 9'), findsWidgets);
      expect(find.text('180s'), findsOneWidget);

      // Pause and exit cleanly
      await tester.tap(find.byIcon(Icons.pause_circle_filled_rounded));
      await tester.pump(const Duration(milliseconds: 120));
      expect(find.text('พักครัวชั่วคราว (Paused)'), findsOneWidget);

      await tester.tap(find.text('ออกจากด่าน'));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('แผนที่ภารกิจครัวกู้ภัย (10 ด่าน)'), findsOneWidget);
    });

    testWidgets(
        'Full Gameplay Level 1 Win -> SaveService Persisted -> ResultScreen -> Level 2',
        (WidgetTester tester) async {
      await setLandscapeSize(tester, const Size(844, 390));
      await tester.pumpWidget(const PantryRescueApp());
      await tester.pumpAndSettle();

      // Start Level 1 from Main Menu
      await tester.tap(find.text('เริ่มเกม (ด่านที่ 1)'));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 200));

      // Close Level 1 auto-tutorial
      await tester.tap(find.byIcon(Icons.close));
      await tester.pump(const Duration(milliseconds: 120));

      // Phase 1: Choose correct method (no spoiler subtitle shown prior to tap)
      expect(
        find.text('ป้องกันการเน่าเสียและรักษาคุณค่าทางอาหารไว้ช่วยเหลือผู้ประสบภัย'),
        findsNothing,
      );
      final correctOptionFinder =
          find.text('ลดความชื้นและยับยั้งจุลินทรีย์เพื่อยืดอายุอาหารอย่างปลอดภัย');
      await tester.ensureVisible(correctOptionFinder);
      await tester.tap(correctOptionFinder);
      await tester.pump(const Duration(milliseconds: 120));

      // Phase 2: Tray-based Tap to inspect (works dynamically regardless of shuffle!)
      expect(find.text('ขั้นตอน 2/4 • เหลือ 3 ชิ้น'), findsOneWidget);
      final gameRect = tester.getRect(find.byType(GameWidget<PantryRescueGame>));
      final w = gameRect.width;
      final h = gameRect.height;
      final safeDrop = gameRect.topLeft + Offset(w * 0.15, h * 0.52);
      final dangerDrop = gameRect.topLeft + Offset(w * 0.85, h * 0.52);
      final trayWidth = (w * 0.44).clamp(240.0, 360.0);

      for (int rem = 3; rem >= 1; rem--) {
        final spacing = (trayWidth / (rem + 0.35)).clamp(78.0, 112.0);
        final startX = w * 0.50 - ((rem - 1) * spacing / 2);
        final slot0Pt = gameRect.topLeft + Offset(startX, h * 0.54 - 4);
        await tester.tapAt(slot0Pt);
        await tester.pump(const Duration(milliseconds: 100));

        final isSpoiled = find.textContaining('เส้นใยสีขาว').evaluate().isNotEmpty;
        final target = isSpoiled ? dangerDrop : safeDrop;
        await tester.timedDragFrom(
          slot0Pt,
          target - slot0Pt,
          const Duration(milliseconds: 250),
        );
        await tester.pump(const Duration(milliseconds: 140));
      }

      // Phase 3: Step ordering (shuffled 6 options = 3 correct + 3 distractors)
      for (final label in const [
        'ล้างทำความสะอาดวัตถุดิบและอุปกรณ์',
        'เลือกวิธีถนอมอาหารที่เหมาะกับวัตถุดิบ',
        'บรรจุปิดสนิทและติดฉลากวันที่ผลิต',
      ]) {
        final stepFinder = find.text(label);
        await tester.ensureVisible(stepFinder);
        await tester.tap(stepFinder);
        await tester.pump(const Duration(milliseconds: 110));
      }

      // Phase 4: Canvas Drag Quality Check (zero bottom action buttons!)
      expect(find.text('ปลอดภัย (ส่งมอบ)'), findsNothing);
      expect(find.text('เสื่อมเสีย (คัดทิ้ง)'), findsNothing);

      final qcPlayTop = 46.0;
      final qcPlayBottom = (h - 76).clamp(140.0, h - 12);
      final qcCenterY = (qcPlayTop + qcPlayBottom) * 0.5;
      final qcTokenPt = gameRect.topLeft + Offset(w * 0.50, qcCenterY);
      final qcSafeDrop = gameRect.topLeft + Offset(w * 0.16, qcCenterY);
      final qcDangerDrop = gameRect.topLeft + Offset(w * 0.84, qcCenterY);

      int safetyLimit = 0;
      while (find.byType(ResultScreen).evaluate().isEmpty && safetyLimit < 8) {
        safetyLimit++;
        final isSafeCard =
            find.text('กล้วยอบแห้งสะอาด ปิดถุงสนิท').evaluate().isNotEmpty ||
            find.text('ชุดอาหารแห้งซีลสุญญากาศมีฉลากชัด').evaluate().isNotEmpty ||
            find.text('กระป๋องเสบียงสภาพเรียบสมบูรณ์').evaluate().isNotEmpty;

        final target = isSafeCard ? qcSafeDrop : qcDangerDrop;
        await tester.timedDragFrom(
          qcTokenPt,
          target - qcTokenPt,
          const Duration(milliseconds: 260),
        );
        await tester.pump(const Duration(milliseconds: 220));
        await tester.pump(const Duration(milliseconds: 220));
      }

      // Verify ResultScreen and persisted SaveService unlock for Level 2
      expect(find.byType(ResultScreen), findsOneWidget);
      expect(find.text('ภารกิจสำเร็จ!'), findsOneWidget);
      expect(SaveService.instance.progress.highestUnlockedLevel, 2);
      expect(SaveService.instance.progress.starsForLevel(1), 3);

      // Navigate to Level 2 (Upgraded Dehydration simulator UI)
      await tester.tap(find.text('ไปด่านถัดไป (ด่าน 2)'));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('ด่าน 2'), findsOneWidget);
      expect(find.text('การอบแห้ง'), findsOneWidget);
    });
  });
}
