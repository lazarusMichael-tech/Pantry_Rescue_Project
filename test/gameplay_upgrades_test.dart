import 'dart:math';

import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pantry_rescue/data/level_data.dart';
import 'package:pantry_rescue/game/components/ingredient_token_component.dart';
import 'package:pantry_rescue/game/components/sun_drying_components.dart';
import 'package:pantry_rescue/game/pantry_rescue_game.dart';
import 'package:pantry_rescue/game/systems/gameplay_controller.dart';
import 'package:pantry_rescue/game/systems/packaging_label_validator.dart';
import 'package:pantry_rescue/models/ingredient.dart';
import 'package:pantry_rescue/models/level.dart';
import 'package:pantry_rescue/screens/gameplay_screen.dart';
import 'package:pantry_rescue/services/save_service.dart';
import 'package:pantry_rescue/widgets/gameplay/gameplay_phase_panels.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SaveService.instance.init();
    await SaveService.instance.resetProgress();
  });

  group('Upgrade 1 & 3 & 4 & 7: Distractors, 4 Options, No Spoilers, Shuffling', () {
    test('Step ordering levels have 6 cards total (3 distractors on L1; 2 on L4, L9, L10) and distractors deduct a heart', () {
      for (final lvlNum in [1, 4, 9, 10]) {
        final level = LevelData.byNumber(lvlNum);
        final distractors = level.stepOrderItems.where((s) => s.isDistractor).toList();
        final expectedDistractors = lvlNum == 1 ? 3 : 2;
        expect(level.stepOrderItems.length, 6);
        expect(
          distractors.length,
          expectedDistractors,
          reason: 'Level $lvlNum must have $expectedDistractors step distractors (6 cards total)',
        );

        final c = GameplayController(level: level, random: Random(lvlNum));
        c.submitMethodChoiceById(
          c.shuffledMethodOptions.firstWhere((o) => o.isCorrect).id,
        );
        for (final prep in level.prepItems) {
          c.handlePrepAction(prep.id, discarded: prep.shouldDiscard);
        }
        expect(c.phase, GameplayPhase.minigame);

        final heartsBefore = c.hearts;
        c.submitStepOrder(distractors.first.id);
        expect(c.hearts, heartsBefore - 1);
        expect(c.feedbackBanner?.type, FeedbackType.danger);
        expect(c.feedbackBanner?.message.isNotEmpty, isTrue);
        c.dispose();
      }
      // Verify Fermentation Level 5 also caps at 6 total cards (4 safe + 2 distractors)
      expect(GameplayController.fermentationTasks.length, 6);
      expect(
        GameplayController.fermentationTasks.where((t) => t['safe'] == false).length,
        2,
      );
    });

    test('All choice lists shuffle across seeds rather than pinning correct answer at index 0', () {
      final level1 = LevelData.byNumber(1);
      final firstOptionIds = <String>{};
      final firstStepIds = <String>{};
      for (int seed = 1; seed <= 12; seed++) {
        final c = GameplayController(level: level1, random: Random(seed));
        firstOptionIds.add(c.shuffledMethodOptions.first.id);
        firstStepIds.add(c.shuffledStepItems.first.id);
        c.dispose();
      }
      expect(firstOptionIds.length, greaterThanOrEqualTo(2));
      expect(firstStepIds.length, greaterThanOrEqualTo(2));

      final level7 = LevelData.byNumber(7);
      final firstContainerIds = <String>{};
      for (int seed = 1; seed <= 12; seed++) {
        final c = GameplayController(level: level7, random: Random(seed));
        firstContainerIds.add(c.activeShuffledContainers.first.id);
        c.dispose();
      }
      expect(firstContainerIds.length, greaterThanOrEqualTo(2));

      final level8 = LevelData.byNumber(8);
      final firstFifoIds = <String>{};
      for (int seed = 1; seed <= 12; seed++) {
        final c = GameplayController(level: level8, random: Random(seed));
        firstFifoIds.add(c.shuffledFifoItems.first.id);
        c.dispose();
      }
      expect(firstFifoIds.length, greaterThanOrEqualTo(2));
    });

    testWidgets('No spoiler subtitles are shown on MethodChoice or StepOrdering cards before tap',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(640, 360);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final level1 = LevelData.byNumber(1);
      final controller = GameplayController(level: level1, random: Random(9));
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: controller,
              builder: (_, _) => GameplayPhasePanel(
                controller: controller,
                maxAvailableHeight: 310,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      // MethodChoice has 4 options and NONE of descriptionTh appear anywhere
      for (final opt in level1.methodOptions) {
        expect(find.text(opt.labelTh), findsOneWidget);
        expect(find.text(opt.descriptionTh), findsNothing);
      }

      controller.submitMethodChoiceById(
        controller.shuffledMethodOptions.firstWhere((o) => o.isCorrect).id,
      );
      for (final prep in level1.prepItems) {
        controller.handlePrepAction(prep.id, discarded: prep.shouldDiscard);
      }
      await tester.pump();

      // StepOrder has 6 options and NONE of detailTh appear before tapping
      expect(level1.stepOrderItems.length, 6);
      for (final step in level1.stepOrderItems) {
        expect(find.text(step.labelTh), findsOneWidget);
        expect(find.text(step.detailTh), findsNothing);
      }
    });
  });

  group('Upgrade 2: Quality Check Inertia Slide & Boundary Physics', () {
    test('Free-slide item does NOT snap back to home and clamps inside 4 bounds with bounce', () {
      const bounds = Rect.fromLTRB(20, 40, 620, 300);
      final token = IngredientTokenComponent(
        tokenId: 'test_qc',
        labelTh: 'กล้วยอบแห้ง',
        visualKey: 'banana',
        spoilageSign: SpoilageSign.none,
        homePosition: Vector2(320, 170),
        tokenSize: Vector2(100, 100),
        pureShapeStyle: true,
        freeSlidePhysics: true,
        playBounds: bounds,
        onTapToken: (_) {},
        onDropToken: (_, _) {},
      );

      // Move slightly left & impart release velocity toward top-left
      token.position.setValues(240, 140);
      token.applyReleaseVelocity(Vector2(-300, -180));

      for (int i = 0; i < 40; i++) {
        token.update(0.03);
      }

      // Should have slid away from homePosition and stayed where friction stopped it (NOT snapped back to 320,170!)
      expect(token.position.x, lessThan(220));
      expect(token.position.x, greaterThanOrEqualTo(bounds.left + 42 - 0.01));
      expect(token.position.y, greaterThanOrEqualTo(bounds.top + 42 - 0.01));

      // Strong launch against right/bottom edges must stay clamped inside playBounds
      token.applyReleaseVelocity(Vector2(1500, 1500));
      for (int i = 0; i < 60; i++) {
        token.update(0.02);
        expect(token.position.x, greaterThanOrEqualTo(bounds.left + 42 - 0.1));
        expect(token.position.x, lessThanOrEqualTo(bounds.right - 42 + 0.1));
        expect(token.position.y, greaterThanOrEqualTo(bounds.top + 42 - 0.1));
        expect(token.position.y, lessThanOrEqualTo(bounds.bottom - 42 + 0.1));
      }
    });
  });

  group('Upgrade 5 & 6: Moving Flies & No Redundant Bottom Action Buttons', () {
    test('MovingFlyComponent moves continuously along curved path and stays within bounds', () {
      const bounds = Rect.fromLTRB(30, 50, 500, 260);
      int swattedCount = 0;
      final fly = MovingFlyComponent(
        position: Vector2(200, 150),
        flightBounds: bounds,
        onSwat: () => swattedCount++,
        random: Random(42),
      );

      final startPos = fly.position.clone();
      final visited = <Vector2>[];
      for (int i = 0; i < 80; i++) {
        fly.update(0.025);
        visited.add(fly.position.clone());
        expect(fly.position.x, greaterThanOrEqualTo(bounds.left));
        expect(fly.position.x, lessThanOrEqualTo(bounds.right));
        expect(fly.position.y, greaterThanOrEqualTo(bounds.top));
        expect(fly.position.y, lessThanOrEqualTo(bounds.bottom));
      }

      expect((visited.last - startPos).length, greaterThan(15.0));
      expect(swattedCount, 0);
    });

    testWidgets('Level 3 Sun Drying & Level 6 Jam Stirring remove redundant bottom action buttons',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(640, 360);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      // Level 3 Sun Drying
      final lvl3 = LevelData.byNumber(3);
      final c3 = GameplayController(level: lvl3, random: Random(3));
      addTearDown(c3.dispose);
      c3.submitMethodChoiceById(
        c3.shuffledMethodOptions.firstWhere((o) => o.isCorrect).id,
      );
      for (final prep in lvl3.prepItems) {
        c3.handlePrepAction(prep.id, discarded: prep.shouldDiscard);
      }

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: c3,
              builder: (_, _) => GameplayPhasePanel(
                controller: c3,
                maxAvailableHeight: 310,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.textContaining('ปัดแมลงวัน'), findsNothing);
      expect(find.textContaining('กางมุ้งกันฝุ่น'), findsNothing);
      expect(find.textContaining('พลิกด้านรับแดด'), findsNothing);

      // Level 6 Jam Stirring
      final lvl6 = LevelData.byNumber(6);
      final c6 = GameplayController(level: lvl6, random: Random(6));
      addTearDown(c6.dispose);
      c6.submitMethodChoiceById(
        c6.shuffledMethodOptions.firstWhere((o) => o.isCorrect).id,
      );
      for (final prep in lvl6.prepItems) {
        c6.handlePrepAction(prep.id, discarded: prep.shouldDiscard);
      }

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: c6,
              builder: (_, _) => GameplayPhasePanel(
                controller: c6,
                maxAvailableHeight: 310,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('คนหม้อกวน!'), findsNothing);
      expect(find.textContaining('ความเหนียวได้ที่'), findsOneWidget);
    });
  });

  group('Upgrade 8: Level 7 Interactive Packaging & Non-Overlapping Sticker Rules', () {
    test('LabelPlacementValidator enforces container bounds and non-overlapping !rect1.overlaps(rect2)', () {
      const container = Rect.fromLTRB(100, 50, 300, 210);

      // 1) Both inside & separated -> valid
      const s1Valid = Rect.fromLTWH(120, 70, 82, 32);
      const s2Valid = Rect.fromLTWH(120, 120, 82, 32);
      final resValid = LabelPlacementValidator.validate(
        containerSurface: container,
        sticker1: s1Valid,
        sticker2: s2Valid,
      );
      expect(resValid.isValidToSeal, isTrue);
      expect(resValid.isOverlapping, isFalse);

      // 2) Overlapping stickers -> blocked!
      const s2Overlap = Rect.fromLTWH(140, 82, 82, 32);
      final resOverlap = LabelPlacementValidator.validate(
        containerSurface: container,
        sticker1: s1Valid,
        sticker2: s2Overlap,
      );
      expect(resOverlap.isOverlapping, isTrue);
      expect(resOverlap.isValidToSeal, isFalse);

      // 3) Sticker outside container -> blocked!
      const s2Outside = Rect.fromLTWH(20, 70, 82, 32);
      final resOutside = LabelPlacementValidator.validate(
        containerSurface: container,
        sticker1: s1Valid,
        sticker2: s2Outside,
      );
      expect(resOutside.sticker2Inside, isFalse);
      expect(resOutside.isValidToSeal, isFalse);
    });

    test('Level 7 GameplayController locks Seal until both non-overlapping stickers are placed', () {
      final lvl7 = LevelData.byNumber(7);
      final c = GameplayController(level: lvl7, random: Random(7));
      addTearDown(c.dispose);

      c.submitMethodChoiceById(
        c.shuffledMethodOptions.firstWhere((o) => o.isCorrect).id,
      );
      for (final prep in lvl7.prepItems) {
        c.handlePrepAction(prep.id, discarded: prep.shouldDiscard);
      }

      expect(c.packagingStage, PackagingStage.dragFoodToContainer);
      expect(c.canSealCurrentPackage, isFalse);

      // Wrong container loses heart and stays in Stage 1
      final wrongContainer = c.activeShuffledContainers
          .firstWhere((o) => o.id != c.activePackagingTask!.recommendedContainerId);
      c.selectContainerForCurrentTask(wrongContainer.id);
      expect(c.hearts, 2);
      expect(c.packagingStage, PackagingStage.dragFoodToContainer);

      // Correct container advances to Stage 2 Manual Labeling
      c.selectContainerForCurrentTask(c.activePackagingTask!.recommendedContainerId);
      expect(c.packagingStage, PackagingStage.manualLabeling);
      expect(c.canSealCurrentPackage, isFalse);

      // Overlapping placement shows warning and keeps Seal locked
      c.updateLabelPlacementState(
        foodNamePlaced: true,
        datePlaced: true,
        isOverlapping: true,
        notifyOverlapWarning: true,
      );
      expect(c.labelsOverlapping, isTrue);
      expect(c.canSealCurrentPackage, isFalse);
      expect(c.feedbackBanner?.type, FeedbackType.warning);

      // Separating labels inside container unlocks Seal!
      c.updateLabelPlacementState(
        foodNamePlaced: true,
        datePlaced: true,
        isOverlapping: false,
      );
      expect(c.canSealCurrentPackage, isTrue);

      c.sealAndFinishPackagingTask();
      expect(c.currentPackagingIndex, 1);
      expect(c.packagingStage, PackagingStage.dragFoodToContainer);
    });

    testWidgets('Level 7 Packaging renders cleanly on 844x390 without container shortcut buttons',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final lvl7 = LevelData.byNumber(7);
      await tester.pumpWidget(
        MaterialApp(home: GameplayScreen(level: lvl7)),
      );
      await tester.pump(const Duration(milliseconds: 180));

      // Verify all 4 choices appear without spoiler descriptions
      for (final opt in lvl7.methodOptions) {
        expect(find.text(opt.labelTh), findsOneWidget);
        expect(find.text(opt.descriptionTh), findsNothing);
      }

      // Tap correct choice to enter Prep
      final correctOpt = lvl7.methodOptions.firstWhere((o) => o.isCorrect);
      await tester.tap(find.text(correctOpt.labelTh));
      await tester.pump(const Duration(milliseconds: 120));
      expect(find.textContaining('ขั้นตอน 2/4'), findsOneWidget);
    });
  });

  group('Animation Continuity Regression Tests (No 1s Reset Loop)', () {
    testWidgets(
        'Repeated onGameResize with identical size does NOT recreate MovingFlyComponent instances',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final lvl3 = LevelData.byNumber(3);
      final controller = GameplayController(level: lvl3, random: Random(3));
      addTearDown(controller.dispose);
      controller.submitMethodChoiceById(
        controller.shuffledMethodOptions.firstWhere((o) => o.isCorrect).id,
      );
      for (final prep in lvl3.prepItems) {
        controller.handlePrepAction(prep.id, discarded: prep.shouldDiscard);
      }

      final game = PantryRescueGame(controller: controller);
      addTearDown(game.cleanup);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: GameWidget<PantryRescueGame>(game: game)),
        ),
      );
      await tester.pump(const Duration(milliseconds: 120));

      final initialFlies = game.children.whereType<MovingFlyComponent>().toList();
      expect(initialFlies.length, 3);
      final initialPositions = initialFlies.map((f) => f.position.clone()).toList();

      // Advance simulation, then call onGameResize with identical size
      for (int i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 150));
      }
      game.onGameResize(game.size.clone());
      await tester.pump(const Duration(milliseconds: 100));

      final afterFlies = game.children.whereType<MovingFlyComponent>().toList();
      expect(afterFlies.length, 3);
      for (int i = 0; i < 3; i++) {
        expect(identical(afterFlies[i], initialFlies[i]), isTrue);
        expect(
          (afterFlies[i].position - initialPositions[i]).length,
          greaterThan(10.0),
        );
      }
    });

    testWidgets(
        'Level 3 GameplayScreen periodic simulator ticks do NOT reset MovingFlyComponent animations over 1.8s',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final lvl3 = LevelData.byNumber(3);
      await tester.pumpWidget(MaterialApp(home: GameplayScreen(level: lvl3)));
      await tester.pump(const Duration(milliseconds: 150));

      final gameWidget = tester.widget<GameWidget<PantryRescueGame>>(
        find.byType(GameWidget<PantryRescueGame>),
      );
      final game = gameWidget.game!;
      final controller = game.controller;

      // Advance cleanly into Phase 3 Sun Drying (which runs 250ms periodic simulator ticks)
      controller.submitMethodChoiceById(
        controller.shuffledMethodOptions.firstWhere((o) => o.isCorrect).id,
      );
      for (final prep in lvl3.prepItems) {
        controller.handlePrepAction(prep.id, discarded: prep.shouldDiscard);
      }
      await tester.pump(const Duration(milliseconds: 120));

      final initialFlies = game.children.whereType<MovingFlyComponent>().toList();
      expect(initialFlies.length, 3);
      final startPositions = initialFlies.map((f) => f.position.clone()).toList();

      // Pump 1.8 seconds across multiple 250ms controller notifications
      for (int i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 150));
      }

      final afterFlies = game.children.whereType<MovingFlyComponent>().toList();
      expect(afterFlies.length, 3);
      for (int i = 0; i < 3; i++) {
        expect(
          identical(afterFlies[i], initialFlies[i]),
          isTrue,
          reason: 'Fly $i must not be recreated by periodic notifyListeners()',
        );
        expect(
          (afterFlies[i].position - startPositions[i]).length,
          greaterThan(20.0),
        );
      }
    });
  });

  group('Zero-Scroll Panel Fit Verification', () {
    testWidgets(
        'All choice, step-order, fermentation, and FIFO panels fit with zero vertical scrolling on 844x390 & 640x360',
        (WidgetTester tester) async {
      for (final viewport in const [Size(844, 390), Size(640, 360)]) {
        tester.view.physicalSize = viewport;
        tester.view.devicePixelRatio = 1.0;
        final maxAvailableHeight = viewport.height - 46.0;

        // 1) All 10 levels Phase 1 Method Choice
        for (final level in LevelData.levels) {
          final c = GameplayController(level: level, random: Random(level.levelNumber));
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: Align(
                  alignment: Alignment.bottomCenter,
                  child: GameplayPhasePanel(
                    controller: c,
                    maxAvailableHeight: maxAvailableHeight,
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
          final scrollable = tester.state<ScrollableState>(
            find.byType(Scrollable).first,
          );
          expect(
            scrollable.position.maxScrollExtent,
            0.0,
            reason:
                'Level ${level.levelNumber} Phase 1 must fit without scrolling on $viewport',
          );
          c.dispose();
        }

        // 2) Phase 3 card-grid levels: 1, 4, 5, 8, 9, 10
        for (final lvlNum in [1, 4, 5, 8, 9, 10]) {
          final level = LevelData.byNumber(lvlNum);
          final c = GameplayController(level: level, random: Random(lvlNum));
          c.submitMethodChoiceById(
            c.shuffledMethodOptions.firstWhere((o) => o.isCorrect).id,
          );
          for (final prep in level.prepItems) {
            c.handlePrepAction(prep.id, discarded: prep.shouldDiscard);
          }

          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: Align(
                  alignment: Alignment.bottomCenter,
                  child: GameplayPhasePanel(
                    controller: c,
                    maxAvailableHeight: maxAvailableHeight,
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
          final scrollable = tester.state<ScrollableState>(
            find.byType(Scrollable).first,
          );
          expect(
            scrollable.position.maxScrollExtent,
            0.0,
            reason:
                'Level $lvlNum Phase 3 must fit without scrolling on $viewport',
          );
          c.dispose();
        }
      }
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  });
}
