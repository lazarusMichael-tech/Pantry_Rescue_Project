/// Pure Dart physics & food-science simulators for PANTRY RESCUE minigames.
/// Decoupled from Flutter and Flame so simulation formulas can be unit-tested
/// independently and kept safe & curriculum-accurate.
library;

enum DehydrationPulseOutcome {
  success,
  tooCool,
  tooHot,
}

/// Level 2: Real-time moisture evaporation & Water Activity (aw) simulator.
class DehydrationSimulator {
  double moisturePercent = 85.0;
  double heatNeedle = 50.0;
  bool _goingUp = true;
  double scorchRiskPercent = 0.0;

  static const double targetMoisture = 15.0;
  static const double sweetMin = 32.0;
  static const double sweetMax = 72.0;

  bool get isInSweetZone => heatNeedle >= sweetMin && heatNeedle <= sweetMax;

  bool get isComplete => moisturePercent <= targetMoisture;

  /// Normalized completion ratio 0.0 .. 1.0 (from 85% -> 15% moisture).
  double get progressRatio =>
      ((85.0 - moisturePercent) / (85.0 - targetMoisture)).clamp(0.0, 1.0);

  int get progressPercent => (progressRatio * 100).round();

  /// Maps moisture (85% -> 15%) to realistic Water Activity aw (~0.95 -> ~0.52).
  double get waterActivityAw {
    final aw = 0.52 + ((moisturePercent - targetMoisture) / 70.0) * 0.43;
    return aw.clamp(0.50, 0.98);
  }

  /// Current evaporation speed (% moisture per second).
  double get evaporationRatePerSec {
    if (isInSweetZone) return 2.8;
    if (heatNeedle < sweetMin) return 0.5;
    return 1.0; // Too hot causes outer case-hardening, trapping inner moisture
  }

  void tick(double dtSeconds) {
    if (isComplete) return;
    final step = dtSeconds * 35.0;
    if (_goingUp) {
      heatNeedle += step;
      if (heatNeedle >= 95.0) {
        heatNeedle = 95.0;
        _goingUp = false;
      }
    } else {
      heatNeedle -= step;
      if (heatNeedle <= 5.0) {
        heatNeedle = 5.0;
        _goingUp = true;
      }
    }

    // Continuous real-time moisture evaporation while controlled heat is active
    moisturePercent =
        (moisturePercent - evaporationRatePerSec * dtSeconds).clamp(
      targetMoisture,
      85.0,
    );
    if (heatNeedle > sweetMax) {
      scorchRiskPercent = (scorchRiskPercent + dtSeconds * 6.0).clamp(0.0, 100.0);
    } else {
      scorchRiskPercent = (scorchRiskPercent - dtSeconds * 4.0).clamp(0.0, 100.0);
    }
  }

  DehydrationPulseOutcome applyControlledHeatPulse() {
    if (isInSweetZone) {
      moisturePercent = (moisturePercent - 17.5).clamp(targetMoisture, 85.0);
      scorchRiskPercent = (scorchRiskPercent - 12.0).clamp(0.0, 100.0);
      return DehydrationPulseOutcome.success;
    }
    if (heatNeedle < sweetMin) {
      return DehydrationPulseOutcome.tooCool;
    }
    scorchRiskPercent = (scorchRiskPercent + 18.0).clamp(0.0, 100.0);
    return DehydrationPulseOutcome.tooHot;
  }
}

/// Level 3: Solar & airflow drying simulator with hygiene net protection.
class SunDryingSimulator {
  double moisturePercent = 80.0;
  bool netCovered = false;
  int pestsCleared = 0;
  int flipsDone = 0;

  static const double targetMoisture = 15.0;
  static const int pestsTarget = 3;
  static const int flipsTarget = 2;

  bool get tasksDone =>
      netCovered && pestsCleared >= pestsTarget && flipsDone >= flipsTarget;

  bool get isComplete => tasksDone && moisturePercent <= targetMoisture;

  double get evaporationRatePerSec {
    if (!netCovered) return 0.6;
    return 1.6 + (pestsCleared * 0.4) + (flipsDone * 0.9);
  }

  double get progressRatio {
    final taskRatio =
        ((netCovered ? 1 : 0) + pestsCleared + flipsDone) / (1 + pestsTarget + flipsTarget);
    final moistureRatio =
        ((80.0 - moisturePercent) / (80.0 - targetMoisture)).clamp(0.0, 1.0);
    return ((taskRatio * 0.65) + (moistureRatio * 0.35)).clamp(0.0, 1.0);
  }

  void tick(double dtSeconds) {
    if (isComplete) return;
    final floorMoisture = tasksDone ? targetMoisture : 22.0;
    moisturePercent =
        (moisturePercent - evaporationRatePerSec * dtSeconds).clamp(
      floorMoisture,
      80.0,
    );
  }

  void coverNet() {
    netCovered = true;
    moisturePercent = (moisturePercent - 10.0).clamp(targetMoisture, 80.0);
  }

  void swatPest() {
    if (pestsCleared < pestsTarget) {
      pestsCleared++;
      moisturePercent = (moisturePercent - 7.0).clamp(targetMoisture, 80.0);
    }
  }

  bool flipFood() {
    if (!netCovered) return false;
    if (flipsDone < flipsTarget) {
      flipsDone++;
      moisturePercent = (moisturePercent - 17.5).clamp(targetMoisture, 80.0);
    }
    if (tasksDone) {
      moisturePercent = targetMoisture;
    }
    return true;
  }
}

/// Level 4: Pickling osmosis, acidity & hygiene simulator.
class PicklingSimulator {
  int sterilityPercent = 25;
  int osmosisAcidityPercent = 20;
  int brineSubmersionPercent = 0;
  int pathogenRiskPercent = 75;

  void applyStep(int orderIndex) {
    switch (orderIndex) {
      case 1:
        sterilityPercent = 100;
        pathogenRiskPercent = 45;
        break;
      case 2:
        osmosisAcidityPercent = 55;
        pathogenRiskPercent = 30;
        break;
      case 3:
        brineSubmersionPercent = 100;
        osmosisAcidityPercent = 95;
        pathogenRiskPercent = 12;
        break;
      case 4:
        osmosisAcidityPercent = 100;
        pathogenRiskPercent = 5;
        break;
    }
  }
}

/// Level 5: Beneficial lactic-acid microbe & sanitation simulator.
class FermentationSimulator {
  double beneficialMicrobesPercent = 20.0;
  double contaminationRiskPercent = 10.0;
  double warmthLevel = 52.0; // Optimal band: 40..70
  int hygieneCompletedCount = 0;

  static const int hygieneTarget = 4;
  static const double optimalMin = 40.0;
  static const double optimalMax = 70.0;

  bool get isWarmthOptimal =>
      warmthLevel >= optimalMin && warmthLevel <= optimalMax;

  bool get isComplete =>
      hygieneCompletedCount >= hygieneTarget && isWarmthOptimal;

  double get progressRatio {
    final hygieneRatio = (hygieneCompletedCount / hygieneTarget).clamp(0.0, 1.0);
    final microbeRatio =
        ((beneficialMicrobesPercent - 20.0) / 80.0).clamp(0.0, 1.0);
    return ((hygieneRatio * 0.7) + (microbeRatio * 0.3)).clamp(0.0, 1.0);
  }

  void tick(double dtSeconds) {
    // Ambient warmth gently drifts upward toward warm kitchen air
    warmthLevel = (warmthLevel + dtSeconds * 2.2).clamp(25.0, 88.0);
    if (isWarmthOptimal && contaminationRiskPercent < 30.0) {
      beneficialMicrobesPercent =
          (beneficialMicrobesPercent + dtSeconds * 3.5).clamp(20.0, 100.0);
    } else if (!isWarmthOptimal) {
      contaminationRiskPercent =
          (contaminationRiskPercent + dtSeconds * 2.0).clamp(0.0, 100.0);
    }
  }

  void stabilizeWarmth() {
    warmthLevel = 54.0;
    beneficialMicrobesPercent =
        (beneficialMicrobesPercent + 8.0).clamp(20.0, 100.0);
    contaminationRiskPercent =
        (contaminationRiskPercent - 8.0).clamp(0.0, 100.0);
  }

  void completeHygieneCheck() {
    hygieneCompletedCount++;
    beneficialMicrobesPercent =
        (beneficialMicrobesPercent + 18.0).clamp(20.0, 100.0);
    contaminationRiskPercent =
        (contaminationRiskPercent - 5.0).clamp(0.0, 100.0);
  }

  void recordContaminationMistake() {
    contaminationRiskPercent =
        (contaminationRiskPercent + 25.0).clamp(0.0, 100.0);
    beneficialMicrobesPercent =
        (beneficialMicrobesPercent - 10.0).clamp(15.0, 100.0);
  }
}

/// Level 6: Thermal stirring & viscosity reduction simulator (Food Loss rescue).
class ThermalProcessingSimulator {
  double viscosityProgress = 0.0;
  double heatLevel = 54.0; // Safe band: 35..75

  bool get isHeatSafe => heatLevel >= 35.0 && heatLevel <= 75.0;
  bool get isComplete => viscosityProgress >= 100.0;

  void tick(double dtSeconds) {
    if (isComplete) return;
    // Pot bottom heats up slowly when player pauses stirring
    heatLevel = (heatLevel + dtSeconds * 5.0).clamp(30.0, 95.0);
    if (isHeatSafe) {
      viscosityProgress = (viscosityProgress + dtSeconds * 1.4).clamp(0.0, 100.0);
    }
  }

  void stir() {
    heatLevel = (heatLevel - 11.0).clamp(40.0, 72.0);
    viscosityProgress = (viscosityProgress + 25.0).clamp(0.0, 100.0);
  }
}
