import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pantry_rescue/data/level_data.dart';
import 'package:pantry_rescue/game/systems/gameplay_controller.dart';
import 'package:pantry_rescue/game/systems/preservation_simulator.dart';
import 'package:pantry_rescue/game/systems/quality_check_generator.dart';
import 'package:pantry_rescue/models/ingredient.dart';

void main() {
  group('Preservation Simulators', () {
    test('DehydrationSimulator reduces moisture & Water Activity (aw) in real time', () {
      final sim = DehydrationSimulator();
      final initialMoisture = sim.moisturePercent;
      final initialAw = sim.waterActivityAw;

      // In sweet zone (50.0), continuous ticks evaporate moisture
      sim.tick(2.0);
      expect(sim.moisturePercent, lessThan(initialMoisture));
      expect(sim.waterActivityAw, lessThan(initialAw));

      // Controlled heat pulses complete dehydration down to <= 15%
      sim.heatNeedle = 50.0;
      for (int i = 0; i < 4; i++) {
        expect(sim.applyControlledHeatPulse(), DehydrationPulseOutcome.success);
      }
      expect(sim.isComplete, isTrue);
      expect(sim.moisturePercent, lessThanOrEqualTo(15.0));
      expect(sim.waterActivityAw, lessThanOrEqualTo(0.55));
    });

    test('DehydrationSimulator detects tooCool and tooHot heat bands', () {
      final sim = DehydrationSimulator();
      sim.heatNeedle = 15.0;
      expect(sim.applyControlledHeatPulse(), DehydrationPulseOutcome.tooCool);

      sim.heatNeedle = 88.0;
      expect(sim.applyControlledHeatPulse(), DehydrationPulseOutcome.tooHot);
      expect(sim.scorchRiskPercent, greaterThan(0));
    });

    test('SunDryingSimulator accelerates evaporation after net cover and pest removal', () {
      final sim = SunDryingSimulator();
      final rawRate = sim.evaporationRatePerSec;
      sim.coverNet();
      expect(sim.evaporationRatePerSec, greaterThan(rawRate));

      sim.swatPest();
      sim.swatPest();
      sim.swatPest();
      expect(sim.flipFood(), isTrue);
      expect(sim.flipFood(), isTrue);
      expect(sim.isComplete, isTrue);
      expect(sim.moisturePercent, 15.0);
    });

    test('FermentationSimulator grows beneficial microbes and penalizes contamination', () {
      final sim = FermentationSimulator();
      final startMicrobes = sim.beneficialMicrobesPercent;
      sim.tick(1.0);
      expect(sim.beneficialMicrobesPercent, greaterThan(startMicrobes));

      sim.recordContaminationMistake();
      expect(sim.contaminationRiskPercent, greaterThan(20.0));

      for (int i = 0; i < 4; i++) {
        sim.completeHygieneCheck();
      }
      sim.stabilizeWarmth();
      expect(sim.isComplete, isTrue);
    });

    test('ThermalProcessingSimulator drifts heat up when unstirred and cools on stir', () {
      final sim = ThermalProcessingSimulator();
      final initialHeat = sim.heatLevel;
      sim.tick(3.0);
      expect(sim.heatLevel, greaterThan(initialHeat));

      final beforeStir = sim.heatLevel;
      sim.stir();
      expect(sim.heatLevel, lessThan(beforeStir));
      expect(sim.viscosityProgress, greaterThanOrEqualTo(25.0));
    });
  });

  group('QualityCheckGenerator & Lifecycle Timer Safety', () {
    test('Generates randomized safe + spoiled items for every one of the 10 levels', () {
      for (final level in LevelData.levels) {
        final gen = QualityCheckGenerator(random: Random(level.levelNumber));
        final queue = gen.generateForLevel(level);
        expect(queue.length, greaterThanOrEqualTo(3));
        expect(queue.any((q) => q.isSafe), isTrue);
        expect(queue.any((q) => !q.isSafe), isTrue);
        expect(
          queue.any((q) => !q.isSafe && q.spoilageSign != SpoilageSign.none),
          isTrue,
        );
      }
    });

    test('GameplayController cancels all timers on pause and dispose', () {
      final timedLevel = LevelData.byNumber(9); // Has 180s countdown timer
      final controller = GameplayController(
        level: timedLevel,
        random: Random(1),
      );
      expect(controller.hasActiveTimers, isTrue);

      controller.pause();
      expect(controller.hasActiveTimers, isFalse);

      controller.resume();
      expect(controller.hasActiveTimers, isTrue);

      controller.dispose();
      expect(controller.hasActiveTimers, isFalse);
      expect(controller.isDisposed, isTrue);
    });
  });
}
