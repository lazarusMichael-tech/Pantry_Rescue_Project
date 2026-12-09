import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pantry_rescue/data/character_data.dart';
import 'package:pantry_rescue/data/food_asset_catalog.dart';
import 'package:pantry_rescue/data/ingredient_data.dart';
import 'package:pantry_rescue/data/level_data.dart';
import 'package:pantry_rescue/game/components/character/character_expression.dart';
import 'package:pantry_rescue/models/ending.dart';
import 'package:pantry_rescue/models/ingredient.dart';
import 'package:pantry_rescue/models/level.dart';
import 'package:pantry_rescue/screens/encyclopedia_screen.dart';
import 'package:pantry_rescue/screens/ending_cutscene_screen.dart';
import 'package:pantry_rescue/screens/game_over_screen.dart';
import 'package:pantry_rescue/screens/level_selection_screen.dart';
import 'package:pantry_rescue/screens/main_menu_screen.dart';
import 'package:pantry_rescue/services/character_dialogue_service.dart';
import 'package:pantry_rescue/services/save_service.dart';
import 'package:pantry_rescue/widgets/cartoon_visuals.dart';
import 'package:pantry_rescue/widgets/character/character_portrait.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SaveService.instance.init();
    await SaveService.instance.resetProgress();
    await CharacterDialogueService.instance.resetSeenIntros();
  });

  group('Real 2D Food & UI Asset Catalog Verification', () {
    test('All 26 transparent food/container PNGs and kitchen backdrop exist on disk', () {
      expect(FoodAssetCatalog.allFoodAssetPaths.length, 26);
      for (final path in FoodAssetCatalog.allFoodAssetPaths) {
        final f = File(path);
        expect(f.existsSync(), isTrue, reason: 'Missing asset: $path');
        expect(
          f.lengthSync(),
          greaterThan(2000),
          reason: 'Asset $path looks unexpectedly tiny',
        );
      }

      final bgFile = File(FoodAssetCatalog.mainMenuBackdropPath);
      expect(bgFile.existsSync(), isTrue);
      expect(bgFile.lengthSync(), greaterThan(10000));

      // Original 4 MINT sprites remain untouched (> 30KB each)
      for (final expr in [
        CharacterExpression.normal,
        CharacterExpression.talking,
        CharacterExpression.pout,
        CharacterExpression.worried,
      ]) {
        final mf = File(expr.assetPath);
        expect(mf.existsSync(), isTrue);
        expect(mf.lengthSync(), greaterThan(30000));
      }
    });

    test('Every IngredientData item and Level 7 container resolves to a bundled PNG path', () {
      for (final item in IngredientData.catalog) {
        final resolved = FoodAssetCatalog.assetPathFor(
          item.visualKey,
          spoilageSign: item.spoilageSign,
        );
        expect(
          resolved,
          isNotNull,
          reason: 'Missing PNG mapping for ${item.id} (${item.visualKey})',
        );
        expect(File(resolved!).existsSync(), isTrue);
      }

      for (final task in LevelData.byNumber(7).packagingTasks) {
        for (final opt in task.containerOptions) {
          final resolved = FoodAssetCatalog.assetPathFor(opt.visualKey);
          expect(
            resolved,
            isNotNull,
            reason: 'Missing container PNG mapping for ${opt.visualKey}',
          );
          expect(File(resolved!).existsSync(), isTrue);
        }
      }

      // Dynamic spoilage overlay turns off when dedicated spoiled PNG exists,
      // and turns on for containers/items that receive dynamic runtime spoilage.
      expect(
        FoodAssetCatalog.needsSpoilageOverlay('banana', SpoilageSign.mold),
        isFalse,
      );
      expect(
        FoodAssetCatalog.needsSpoilageOverlay('fish', SpoilageSign.foulSmell),
        isFalse,
      );
      expect(
        FoodAssetCatalog.needsSpoilageOverlay('sterile_jar', SpoilageSign.mold),
        isTrue,
      );
    });
  });

  group('Tsundere-Sincere MINT & Deep Emotional Epilogues', () {
    test('CharacterData provides heartfelt beats for all 3 GameOverReasons and 3 EndingTiers', () {
      for (final reason in GameOverReason.values) {
        final beats = CharacterData.gameOverHeartfeltLines(reason);
        expect(beats.length, 2);
        expect(beats.every((b) => b.textTh.isNotEmpty), isTrue);
      }

      for (final tier in EndingTier.values) {
        final beats = CharacterData.endingEpilogueBeats(tier);
        expect(beats.length, 2);
        expect(beats.every((b) => b.textTh.isNotEmpty), isTrue);
        expect(beats.last.expression, CharacterExpression.normal);
      }

      expect(CharacterData.mainMenuGreetings.length, greaterThanOrEqualTo(4));
      expect(
        CharacterData.correctReaction(0).textTh,
        contains('ลดค่า aw'),
      );
      expect(
        CharacterData.wrongReaction(0).textTh,
        contains('เจ้าบื้อ'),
      );
      expect(
        CharacterData.safetyWarningLine().textTh,
        contains('โบทูลินัม'),
      );
    });
  });

  group('Overhauled UI Screens Zero-Overflow Check (844x390 & 640x360)', () {
    Future<void> setSize(WidgetTester tester, Size size) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    }

    testWidgets('Overhauled MainMenu, LevelMap, Encyclopedia, GameOver & Ending fit cleanly',
        (WidgetTester tester) async {
      for (final size in const [Size(844, 390), Size(640, 360)]) {
        await setSize(tester, size);

        // MainMenu + tap MINT greeting cycle
        await tester.pumpWidget(
          MaterialApp(key: UniqueKey(), home: const MainMenuScreen()),
        );
        await tester.pumpAndSettle();
        expect(find.byType(MintPortrait), findsOneWidget);
        expect(find.byType(CartoonFoodIcon), findsWidgets);
        await tester.tap(find.textContaining('มิ้น:'));
        await tester.pumpAndSettle();

        // Mission Map Level Selection
        await tester.pumpWidget(
          MaterialApp(key: UniqueKey(), home: const LevelSelectionScreen()),
        );
        await tester.pumpAndSettle();
        expect(find.byType(MintPortrait), findsOneWidget);

        // Leather-journal Encyclopedia
        await tester.pumpWidget(
          MaterialApp(key: UniqueKey(), home: const EncyclopediaScreen()),
        );
        await tester.pumpAndSettle();
        expect(find.byType(MintPortrait), findsOneWidget);

        // GameOver with 2-column emotional MINT panel + beat switch
        await tester.pumpWidget(
          MaterialApp(
            key: UniqueKey(),
            home: const GameOverScreen(
              result: LevelResult(
                levelNumber: 4,
                levelTitleTh: 'การดอง',
                passed: false,
                score: 120,
                stars: 0,
                accuracyPercent: 45,
                heartsRemaining: 0,
                spoiledCaughtCount: 0,
                takeawayTh: 'สรุป',
                failureReasonTh: 'ลืมลวกโหล',
                gameOverReason: GameOverReason.qualityCheckFailed,
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 120));
        expect(find.byType(MintPortrait), findsOneWidget);
        await tester.tap(find.textContaining('ฟังความในใจมิ้นต่อ'));
        await tester.pump(const Duration(milliseconds: 120));
        expect(find.textContaining('(2/2)'), findsOneWidget);

        // EndingCutscene interactive MINT Epilogue beat shift
        await tester.pumpWidget(
          MaterialApp(
            key: UniqueKey(),
            home: const EndingCutsceneScreen(totalStars: 29),
          ),
        );
        await tester.pump(const Duration(milliseconds: 120));
        await tester.tap(find.text('ข้ามไปสรุป'));
        await tester.pumpAndSettle();
        expect(find.byType(MintPortrait), findsOneWidget);
        expect(find.textContaining('(1/2)'), findsOneWidget);
        await tester.tap(find.textContaining('ฟังคำพูดจากใจมิ้นต่อ'));
        await tester.pumpAndSettle();
        expect(find.textContaining('(2/2)'), findsOneWidget);
      }
    });
  });
}
