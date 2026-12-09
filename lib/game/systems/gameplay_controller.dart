import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../data/ingredient_data.dart';
import '../../models/ending.dart';
import '../../models/level.dart';
import '../../services/audio_service.dart';
import '../../utils/game_constants.dart';
import '../components/character/character_expression.dart';
import 'preservation_simulator.dart';
import 'quality_check_generator.dart';

/// Feedback banner severity for UI toast and Flame popups.
enum FeedbackType { info, success, warning, danger }

class FeedbackBanner {
  const FeedbackBanner({
    required this.message,
    required this.type,
    required this.timestamp,
  });

  final String message;
  final FeedbackType type;
  final DateTime timestamp;
}

/// Typed visual event emitted by [GameplayController] to Flame Engine.
class FlameVisualEvent {
  const FlameVisualEvent({
    required this.text,
    required this.isPositive,
  });

  final String text;
  final bool isPositive;
}

/// Pure game-logic controller driving all 10 curriculum levels, real-time
/// preservation simulators, randomized Quality Check queues, scoring, and timers.
/// Completely decoupled from rendering widgets so Flame and Flutter stay clean.
class GameplayController extends ChangeNotifier {
  GameplayController({
    required this.level,
    AudioService? audioService,
    Random? random,
  })  : _audio = audioService ?? AudioService.instance,
        _random = random ?? Random(),
        _qualityCheckQueue =
            QualityCheckGenerator(random: random).generateForLevel(level) {
    _initState();
  }

  final LevelModel level;
  final AudioService _audio;
  final Random _random;
  final List<QualityCheckItem> _qualityCheckQueue;

  late final List<MethodQuizOption> _shuffledMethodOptions;
  late final List<PrepTaskItem> _shuffledPrepItems;
  late final List<StepOrderItem> _shuffledStepItems;
  late final int _totalCorrectSteps;
  late final List<Map<String, dynamic>> _shuffledFermentationTasks;
  late final List<FifoItem> _shuffledFifoItems;
  late final Map<String, List<PackagingOption>> _shuffledPackagingContainers;

  final StreamController<FlameVisualEvent> _flameEventController =
      StreamController<FlameVisualEvent>.broadcast();
  final StreamController<CharacterGameEvent> _characterEventController =
      StreamController<CharacterGameEvent>.broadcast();

  Stream<FlameVisualEvent> get flameEvents => _flameEventController.stream;
  Stream<CharacterGameEvent> get characterEvents =>
      _characterEventController.stream;

  GameplayPhase _phase = GameplayPhase.methodChoice;
  int _score = 0;
  int _hearts = GameConstants.maxHearts;
  int _correctActions = 0;
  int _totalActions = 0;
  int _spoiledCaughtCount = 0;
  int? _remainingSeconds;
  bool _isPaused = false;
  bool _disposed = false;
  String? _failureReasonTh;
  GameOverReason? _failureReasonCategory;
  FeedbackBanner? _feedbackBanner;
  Timer? _countdownTimer;
  Timer? _minigameTickTimer;

  // Phase 2: Preparation tracking
  final Set<String> _completedPrepIds = {};
  String? _inspectedPrepHint;

  // Phase 3: Step ordering & domain simulators
  int _nextExpectedStepOrder = 1;
  final Set<String> _completedStepIds = {};

  final DehydrationSimulator dehydrationSim = DehydrationSimulator();
  final SunDryingSimulator sunDryingSim = SunDryingSimulator();
  final PicklingSimulator picklingSim = PicklingSimulator();
  final FermentationSimulator fermentationSim = FermentationSimulator();
  final ThermalProcessingSimulator thermalSim = ThermalProcessingSimulator();

  // Level 5: Fermentation hygiene checklist
  final Set<String> _fermentChecksDone = {};

  // Level 7: Packaging matching & manual non-overlapping labeling
  int _currentPackagingIndex = 0;
  PackagingStage _packagingStage = PackagingStage.dragFoodToContainer;
  String? _selectedContainerId;
  final Set<String> _checkedLabelFields = {};
  bool _labelsOverlapping = false;
  Timer? _sealTimer;
  final Set<String> _completedPackagingIds = {};

  // Level 8: FIFO ordering
  int _nextExpectedFifoOrder = 1;
  final Set<String> _completedFifoIds = {};

  // Phase 4: Quality check tracking
  final Set<String> _checkedQualityIds = {};
  int _currentQualityIndex = 0;

  // Getters
  GameplayPhase get phase => _phase;
  int get score => _score;
  int get hearts => _hearts;
  int get maxHearts => GameConstants.maxHearts;
  int get correctActions => _correctActions;
  int get totalActions => _totalActions;
  int get spoiledCaughtCount => _spoiledCaughtCount;
  int? get remainingSeconds => _remainingSeconds;
  bool get isPaused => _isPaused;
  bool get isDisposed => _disposed;
  String? get failureReasonTh => _failureReasonTh;
  GameOverReason? get failureReasonCategory => _failureReasonCategory;
  FeedbackBanner? get feedbackBanner => _feedbackBanner;

  /// Exposed for lifecycle verification tests to assert zero leaked timers.
  bool get hasActiveTimers =>
      (_countdownTimer?.isActive ?? false) ||
      (_minigameTickTimer?.isActive ?? false) ||
      (_sealTimer?.isActive ?? false);

  List<MethodQuizOption> get shuffledMethodOptions =>
      List.unmodifiable(_shuffledMethodOptions);

  List<PrepTaskItem> get shuffledPrepItems =>
      List.unmodifiable(_shuffledPrepItems);

  Set<String> get completedPrepIds => Set.unmodifiable(_completedPrepIds);
  String? get inspectedPrepHint => _inspectedPrepHint;
  List<PrepTaskItem> get remainingPrepItems => _shuffledPrepItems
      .where((item) => !_completedPrepIds.contains(item.id))
      .toList();

  List<StepOrderItem> get shuffledStepItems =>
      List.unmodifiable(_shuffledStepItems);
  int get totalCorrectSteps => _totalCorrectSteps;
  int get nextExpectedStepOrder => _nextExpectedStepOrder;
  Set<String> get completedStepIds => Set.unmodifiable(_completedStepIds);

  // Level 2 getters (backed by DehydrationSimulator)
  int get dehydrationProgress => dehydrationSim.progressPercent;
  double get heatNeedle => dehydrationSim.heatNeedle;
  bool get isHeatInSweetZone => dehydrationSim.isInSweetZone;
  double get dehydrationMoisture => dehydrationSim.moisturePercent;
  double get dehydrationWaterActivity => dehydrationSim.waterActivityAw;

  // Level 3 getters (backed by SunDryingSimulator)
  bool get sunNetCovered => sunDryingSim.netCovered;
  int get pestsCleared => sunDryingSim.pestsCleared;
  int get pestsTarget => SunDryingSimulator.pestsTarget;
  int get sunFlips => sunDryingSim.flipsDone;
  int get sunFlipsTarget => SunDryingSimulator.flipsTarget;
  double get sunDryingMoisture => sunDryingSim.moisturePercent;

  // Level 5 getters (backed by FermentationSimulator)
  List<Map<String, dynamic>> get shuffledFermentationTasks =>
      List.unmodifiable(_shuffledFermentationTasks);
  Set<String> get fermentChecksDone => Set.unmodifiable(_fermentChecksDone);
  double get beneficialMicrobesPercent =>
      fermentationSim.beneficialMicrobesPercent;
  double get contaminationRiskPercent =>
      fermentationSim.contaminationRiskPercent;
  double get fermentationWarmth => fermentationSim.warmthLevel;
  bool get isFermentationWarmthOptimal => fermentationSim.isWarmthOptimal;

  // Level 6 getters (backed by ThermalProcessingSimulator)
  int get jamStirProgress => thermalSim.viscosityProgress.round();
  int get jamHeatLevel => thermalSim.heatLevel.round();
  bool get isJamHeatSafe => thermalSim.isHeatSafe;

  // Level 7 getters
  int get currentPackagingIndex => _currentPackagingIndex;
  PackagingStage get packagingStage => _packagingStage;
  String? get selectedContainerId => _selectedContainerId;
  Set<String> get checkedLabelFields => Set.unmodifiable(_checkedLabelFields);
  bool get labelsOverlapping => _labelsOverlapping;
  PackagingTask? get activePackagingTask {
    if (level.packagingTasks.isEmpty ||
        _currentPackagingIndex >= level.packagingTasks.length) {
      return null;
    }
    return level.packagingTasks[_currentPackagingIndex];
  }

  List<PackagingOption> get activeShuffledContainers {
    final task = activePackagingTask;
    if (task == null) return const [];
    return List.unmodifiable(
      _shuffledPackagingContainers[task.id] ?? task.containerOptions,
    );
  }

  bool get canSealCurrentPackage {
    final task = activePackagingTask;
    if (task == null) return false;
    return _packagingStage == PackagingStage.manualLabeling &&
        _selectedContainerId == task.recommendedContainerId &&
        !_labelsOverlapping &&
        task.requiredLabelFields.every(_checkedLabelFields.contains);
  }

  // Level 8 getters
  List<FifoItem> get shuffledFifoItems =>
      List.unmodifiable(_shuffledFifoItems);
  int get nextExpectedFifoOrder => _nextExpectedFifoOrder;
  Set<String> get completedFifoIds => Set.unmodifiable(_completedFifoIds);

  // Phase 4 getters (randomized Quality Check queue)
  List<QualityCheckItem> get qualityCheckQueue => _qualityCheckQueue;
  Set<String> get checkedQualityIds => Set.unmodifiable(_checkedQualityIds);
  QualityCheckItem? get activeQualityItem {
    if (_currentQualityIndex >= _qualityCheckQueue.length) {
      return null;
    }
    return _qualityCheckQueue[_currentQualityIndex];
  }

  double get accuracyRatio {
    if (_totalActions == 0) return 1.0;
    return (_correctActions / _totalActions).clamp(0.0, 1.0);
  }

  int get accuracyPercent => (accuracyRatio * 100).round();

  double get overallProgress {
    switch (_phase) {
      case GameplayPhase.methodChoice:
        return 0.15;
      case GameplayPhase.preparation:
        final prepTotal = level.prepItems.isEmpty ? 1 : level.prepItems.length;
        return 0.25 + 0.25 * (_completedPrepIds.length / prepTotal);
      case GameplayPhase.minigame:
        return 0.50 + 0.25 * _minigameProgressRatio();
      case GameplayPhase.qualityCheck:
        final qcTotal =
            _qualityCheckQueue.isEmpty ? 1 : _qualityCheckQueue.length;
        return 0.75 + 0.25 * (_checkedQualityIds.length / qcTotal);
      case GameplayPhase.completed:
        return 1.0;
      case GameplayPhase.failed:
        return 0.0;
    }
  }

  double _minigameProgressRatio() {
    switch (level.minigameType) {
      case LevelMinigameType.tutorialSort:
      case LevelMinigameType.picklingOrder:
      case LevelMinigameType.reliefKitPack:
      case LevelMinigameType.foodSecurityFinale:
        final total = _totalCorrectSteps <= 0 ? 1 : _totalCorrectSteps;
        return (_completedStepIds.length / total).clamp(0.0, 1.0);
      case LevelMinigameType.dehydrationHeat:
        return dehydrationSim.progressRatio;
      case LevelMinigameType.sunDryingNet:
        return sunDryingSim.progressRatio;
      case LevelMinigameType.fermentationControl:
        return fermentationSim.progressRatio;
      case LevelMinigameType.jamStirring:
        return (thermalSim.viscosityProgress / 100.0).clamp(0.0, 1.0);
      case LevelMinigameType.packagingLabel:
        final total =
            level.packagingTasks.isEmpty ? 1 : level.packagingTasks.length;
        return (_completedPackagingIds.length / total).clamp(0.0, 1.0);
      case LevelMinigameType.fifoStorage:
        final total = level.fifoItems.isEmpty ? 1 : level.fifoItems.length;
        return (_completedFifoIds.length / total).clamp(0.0, 1.0);
    }
  }

  void _initState() {
    _shuffledMethodOptions = List<MethodQuizOption>.from(level.methodOptions)
      ..shuffle(_random);
    _shuffledPrepItems = List<PrepTaskItem>.from(level.prepItems)
      ..shuffle(_random);
    _shuffledStepItems = List<StepOrderItem>.from(level.stepOrderItems)
      ..shuffle(_random);
    _totalCorrectSteps =
        level.stepOrderItems.where((s) => !s.isDistractor).length;
    _shuffledFermentationTasks =
        List<Map<String, dynamic>>.from(fermentationTasks)..shuffle(_random);
    _shuffledFifoItems = List<FifoItem>.from(level.fifoItems)
      ..shuffle(_random);
    _shuffledPackagingContainers = {
      for (final task in level.packagingTasks)
        task.id: (List<PackagingOption>.from(task.containerOptions)
          ..shuffle(_random)),
    };

    _remainingSeconds = level.timeLimitSeconds;
    _setFeedback(
      'ภารกิจด่าน ${level.levelNumber}: ${level.titleTh}',
      FeedbackType.info,
    );
    if (_remainingSeconds != null) {
      _startLevelTimer();
    }
  }

  void _startLevelTimer() {
    _countdownTimer?.cancel();
    if (_disposed ||
        _isPaused ||
        _remainingSeconds == null ||
        _phase == GameplayPhase.completed ||
        _phase == GameplayPhase.failed) {
      return;
    }
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_disposed || _isPaused) return;
      if (_phase == GameplayPhase.completed || _phase == GameplayPhase.failed) {
        _countdownTimer?.cancel();
        _countdownTimer = null;
        return;
      }
      final current = _remainingSeconds;
      if (current == null) return;
      if (current <= 1) {
        _remainingSeconds = 0;
        _failLevel(
          'หมดเวลาส่งมอบเสบียง! ลองจัดสรรเวลาและขั้นตอนใหม่อีกครั้ง',
          cause: GameOverReason.packagingOrStorageFailed,
        );
      } else {
        final nextSeconds = current - 1;
        _remainingSeconds = nextSeconds;
        if (nextSeconds <= 15) {
          _audio.playTimerTick();
        }
        _safeNotify();
      }
    });
  }

  void _startMinigameLoopIfNeeded() {
    _minigameTickTimer?.cancel();
    _minigameTickTimer = null;
    if (_disposed || _isPaused || _phase != GameplayPhase.minigame) return;

    const tickDuration = Duration(milliseconds: 100);
    const dt = 0.1;

    switch (level.minigameType) {
      case LevelMinigameType.dehydrationHeat:
        _minigameTickTimer = Timer.periodic(tickDuration, (_) {
          if (_disposed || _isPaused || _phase != GameplayPhase.minigame) {
            return;
          }
          dehydrationSim.tick(dt);
          if (dehydrationSim.isComplete) {
            _score += 60;
            _audio.playSuccess();
            _emitFlameEvent('ความชื้น <= 15% แล้ว!', true);
            _advanceToQualityCheck();
          } else {
            _safeNotify();
          }
        });
        break;
      case LevelMinigameType.sunDryingNet:
        _minigameTickTimer = Timer.periodic(const Duration(milliseconds: 250), (_) {
          if (_disposed || _isPaused || _phase != GameplayPhase.minigame) {
            return;
          }
          sunDryingSim.tick(0.25);
          if (sunDryingSim.isComplete) {
            _advanceToQualityCheck();
          } else {
            _safeNotify();
          }
        });
        break;
      case LevelMinigameType.fermentationControl:
        _minigameTickTimer = Timer.periodic(const Duration(milliseconds: 250), (_) {
          if (_disposed || _isPaused || _phase != GameplayPhase.minigame) {
            return;
          }
          fermentationSim.tick(0.25);
          _safeNotify();
        });
        break;
      case LevelMinigameType.jamStirring:
        _minigameTickTimer = Timer.periodic(const Duration(milliseconds: 200), (_) {
          if (_disposed || _isPaused || _phase != GameplayPhase.minigame) {
            return;
          }
          thermalSim.tick(0.2);
          if (thermalSim.isComplete) {
            _advanceToQualityCheck();
          } else {
            _safeNotify();
          }
        });
        break;
      default:
        break;
    }
  }

  void pause() {
    if (_isPaused || _disposed) return;
    _isPaused = true;
    _audio.stopFoley();
    // Cancel active timers immediately while paused so zero background ticks leak
    _countdownTimer?.cancel();
    _countdownTimer = null;
    _minigameTickTimer?.cancel();
    _minigameTickTimer = null;
    _sealTimer?.cancel();
    _sealTimer = null;
    _safeNotify();
  }

  void resume() {
    if (!_isPaused || _disposed) return;
    _isPaused = false;
    if (_remainingSeconds != null) {
      _startLevelTimer();
    }
    if (_phase == GameplayPhase.minigame) {
      _startMinigameLoopIfNeeded();
      if (_packagingStage == PackagingStage.sealingAnimation) {
        _sealTimer = Timer(
          const Duration(milliseconds: 500),
          _completeCurrentPackagingTask,
        );
      }
    }
    _safeNotify();
  }

  // =========================================================================
  // PHASE 1: Method Choice
  // =========================================================================

  void submitMethodChoiceById(String optionId) {
    final idx = _shuffledMethodOptions.indexWhere((o) => o.id == optionId);
    if (idx != -1) {
      submitMethodChoice(idx);
    }
  }

  void submitMethodChoice(int optionIndex) {
    if (_phase != GameplayPhase.methodChoice || _isPaused) return;
    if (optionIndex < 0 || optionIndex >= _shuffledMethodOptions.length) return;

    final option = _shuffledMethodOptions[optionIndex];
    _totalActions++;
    if (option.isCorrect) {
      _correctActions++;
      _score += 100;
      _audio.playSuccess();
      _setFeedback(option.feedbackTh, FeedbackType.success);
      _emitFlameEvent('+100 เลือกวิธีถูกต้อง!', true);
      _emitCharacterEvent(
        CharacterGameEventType.correctAnswer,
        detailTh: option.feedbackTh,
      );
      _advanceToPreparation();
    } else {
      _loseHeart(option.feedbackTh, cause: _methodQuizFailureCause());
    }
  }

  GameOverReason _methodQuizFailureCause() {
    if (level.levelNumber == 1 || level.levelNumber == 7) {
      return GameOverReason.qualityCheckFailed;
    }
    if (level.levelNumber >= 8) {
      return GameOverReason.packagingOrStorageFailed;
    }
    return GameOverReason.preservationFailed;
  }

  void _advanceToPreparation() {
    if (level.prepItems.isEmpty) {
      _advanceToMinigame();
    } else {
      _phase = GameplayPhase.preparation;
      _emitCharacterEvent(CharacterGameEventType.phasePreparation);
      _safeNotify();
    }
  }

  // =========================================================================
  // PHASE 2: Preparation (Wash / Slice / Discard spoiled raw material)
  // =========================================================================

  /// Reveals a sensory clue when the player taps an ingredient on the tray.
  void inspectPrepItem(String prepItemId) {
    if (_phase != GameplayPhase.preparation || _isPaused) return;
    if (_completedPrepIds.contains(prepItemId)) return;

    final item = level.prepItems.firstWhere(
      (e) => e.id == prepItemId,
      orElse: () => level.prepItems.first,
    );
    final ing = IngredientData.byId(item.ingredientId);
    _inspectedPrepHint = '${ing.trayLabelTh}: ${ing.inspectionClueTh}';
    _audio.playButtonClick();
    _safeNotify();
  }

  void handlePrepAction(String prepItemId, {required bool discarded}) {
    if (_phase != GameplayPhase.preparation || _isPaused) return;
    if (_completedPrepIds.contains(prepItemId)) return;

    _inspectedPrepHint = null;
    final item = level.prepItems.firstWhere(
      (e) => e.id == prepItemId,
      orElse: () => level.prepItems.first,
    );

    _totalActions++;
    if (item.shouldDiscard == discarded) {
      _correctActions++;
      _completedPrepIds.add(item.id);
      _score += discarded ? 90 : 80;
      if (discarded) {
        _spoiledCaughtCount++;
        _emitCharacterEvent(
          CharacterGameEventType.correctAnswer,
          detailTh: 'คัดวัตถุดิบเสียออกทันเวลา',
        );
      }
      _audio.playSliceOrWash();
      _setFeedback(
        discarded ? 'คัดวัตถุดิบเสียทิ้งเรียบร้อย! +90' : '${item.actionLabelTh}สำเร็จ! +80',
        FeedbackType.success,
      );
      _emitFlameEvent(discarded ? '+90 คัดทิ้งปลอดภัย' : '+80 เตรียมพร้อม', true);

      if (_completedPrepIds.length >= level.prepItems.length) {
        _advanceToMinigame();
      } else {
        _safeNotify();
      }
    } else {
      final warning = item.shouldDiscard
          ? 'อันตราย! ${item.hintTh}'
          : 'วัตถุดิบนี้ยังสดดีอยู่! ${item.hintTh}';
      final cause = item.shouldDiscard
          ? GameOverReason.qualityCheckFailed
          : (level.levelNumber >= 7
              ? GameOverReason.packagingOrStorageFailed
              : GameOverReason.preservationFailed);
      _loseHeart(warning, cause: cause);
    }
  }

  void _advanceToMinigame() {
    _inspectedPrepHint = null;
    _phase = GameplayPhase.minigame;
    _startMinigameLoopIfNeeded();
    _emitCharacterEvent(CharacterGameEventType.phaseMinigame);
    _safeNotify();
  }

  // =========================================================================
  // PHASE 3: Level-Specific Minigames
  // =========================================================================

  /// Used by Levels 1, 4, 9, 10 (Step ordering with distractors).
  void submitStepOrder(String stepId) {
    if (_phase != GameplayPhase.minigame || _isPaused) return;
    if (_completedStepIds.contains(stepId)) return;

    final step = level.stepOrderItems.firstWhere(
      (s) => s.id == stepId,
      orElse: () => level.stepOrderItems.first,
    );

    final stepCause = (level.minigameType == LevelMinigameType.reliefKitPack ||
            level.minigameType == LevelMinigameType.foodSecurityFinale)
        ? GameOverReason.packagingOrStorageFailed
        : GameOverReason.preservationFailed;

    _totalActions++;
    if (step.isDistractor) {
      _loseHeart(
        step.feedbackTh.isNotEmpty
            ? step.feedbackTh
            : 'ขั้นตอนนี้ไม่ถูกต้องและเสี่ยงทำให้อาหารเสื่อมเสีย!',
        cause: stepCause,
      );
      return;
    }

    if (step.orderIndex == _nextExpectedStepOrder) {
      _correctActions++;
      _completedStepIds.add(step.id);
      _nextExpectedStepOrder++;
      _score += 90;

      if (level.minigameType == LevelMinigameType.picklingOrder) {
        picklingSim.applyStep(step.orderIndex);
        if (step.orderIndex == 1) {
          _audio.playGlassJarClink();
        } else if (step.orderIndex <= 3) {
          _audio.playBrineBottle();
        } else {
          _audio.playSuccess();
        }
      } else {
        _audio.playSuccess();
      }
      _setFeedback(
        'ขั้นตอนที่ ${step.orderIndex} ถูกต้อง! ${step.detailTh}',
        FeedbackType.success,
      );
      _emitFlameEvent('+90 ขั้นตอนที่ ${step.orderIndex}', true);

      if (_completedStepIds.length >= _totalCorrectSteps) {
        _advanceToQualityCheck();
      } else {
        _safeNotify();
      }
    } else {
      _loseHeart(
        'ลำดับยังไม่ถูกต้อง! ควรทำขั้นตอนที่ $_nextExpectedStepOrder ก่อน',
        cause: stepCause,
      );
    }
  }

  /// Used by Level 2 (Dehydration Heat Control with real-time evaporation).
  void triggerDehydrationPulse() {
    if (_phase != GameplayPhase.minigame ||
        level.minigameType != LevelMinigameType.dehydrationHeat ||
        _isPaused) {
      return;
    }

    _totalActions++;
    final outcome = dehydrationSim.applyControlledHeatPulse();
    switch (outcome) {
      case DehydrationPulseOutcome.success:
        _correctActions++;
        _score += 80;
        _audio.playSuccess();
        final m = dehydrationSim.moisturePercent.toStringAsFixed(0);
        final aw = dehydrationSim.waterActivityAw.toStringAsFixed(2);
        _setFeedback(
          'ความร้อนพอดี! ความชื้นลดเหลือ $m% (aw ≈ $aw)',
          FeedbackType.success,
        );
        _emitFlameEvent('+80 ไล่ความชื้น ${dehydrationSim.progressPercent}%', true);

        if (dehydrationSim.isComplete) {
          _advanceToQualityCheck();
        } else {
          _safeNotify();
        }
        break;
      case DehydrationPulseOutcome.tooCool:
        _loseHeart(
          'ความร้อนต่ำเกินไป! ความชื้นระเหยไม่ทัน รอเข็มเข้าช่วงสีเขียว',
          cause: GameOverReason.preservationFailed,
        );
        break;
      case DehydrationPulseOutcome.tooHot:
        _loseHeart(
          'ร้อนเกินไป! ผิวอาหารอาจไหม้แต่ด้านในยังชื้น รอเข้าช่วงสีเขียว',
          cause: GameOverReason.preservationFailed,
        );
        break;
    }
  }

  /// Used by Level 3 (Sun Drying: Cover Net, Swat Pests, Flip Food).
  void coverSunNet() {
    if (_phase != GameplayPhase.minigame ||
        level.minigameType != LevelMinigameType.sunDryingNet ||
        _isPaused ||
        sunDryingSim.netCovered) {
      return;
    }
    _totalActions++;
    _correctActions++;
    sunDryingSim.coverNet();
    _score += 80;
    _audio.playSunMeshNet();
    _setFeedback('กางมุ้งตาข่ายกันฝุ่นและแมลงวันเรียบร้อย! +80', FeedbackType.success);
    _emitFlameEvent('+80 กางมุ้งปลอดภัย', true);
    _checkSunDryingComplete();
  }

  void swatSunPest() {
    if (_phase != GameplayPhase.minigame ||
        level.minigameType != LevelMinigameType.sunDryingNet ||
        _isPaused ||
        sunDryingSim.pestsCleared >= SunDryingSimulator.pestsTarget) {
      return;
    }
    _totalActions++;
    _correctActions++;
    sunDryingSim.swatPest();
    _score += 50;
    _audio.playFlySwat();
    _setFeedback(
      'ไล่แมลงวันและฝุ่นออกแล้ว ($pestsCleared/$pestsTarget)',
      FeedbackType.success,
    );
    _emitFlameEvent('+50 ป้องกันปนเปื้อน', true);
    _checkSunDryingComplete();
  }

  void flipSunFood() {
    if (_phase != GameplayPhase.minigame ||
        level.minigameType != LevelMinigameType.sunDryingNet ||
        _isPaused ||
        sunDryingSim.flipsDone >= SunDryingSimulator.flipsTarget) {
      return;
    }
    _totalActions++;
    if (!sunDryingSim.flipFood()) {
      _loseHeart(
        'ควรกางมุ้งตาข่ายป้องกันแมลงและฝุ่นก่อนตากและพลิกอาหาร!',
        cause: GameOverReason.preservationFailed,
      );
      return;
    }
    _correctActions++;
    _score += 70;
    _audio.playSunMeshNet();
    _setFeedback(
      'พลิกด้านรับแสงแดดและลมทั่วถึง ($sunFlips/$sunFlipsTarget)',
      FeedbackType.success,
    );
    _emitFlameEvent('+70 ตากแห้งทั่วถึง', true);
    _checkSunDryingComplete();
  }

  void _checkSunDryingComplete() {
    if (sunDryingSim.isComplete) {
      _advanceToQualityCheck();
    } else {
      _safeNotify();
    }
  }

  /// Used by Level 5 (Fermentation Hygiene & Microbe Control).
  static const List<Map<String, dynamic>> fermentationTasks = [
    {
      'id': 'ferm_wash',
      'label': 'ล้างมือและลวกภาชนะด้วยน้ำสะอาด',
      'safe': true,
      'feedback': 'สะอาดปลอดเชื้อ พร้อมให้จุลินทรีย์ดีทำงาน! +75',
    },
    {
      'id': 'ferm_cover',
      'label': 'ปิดฝาให้มิดชิด ป้องกันแมลงและอากาศปนเปื้อน',
      'safe': true,
      'feedback': 'ป้องกันการปนเปื้อนเชื้อราและแบคทีเรียก่อโรค! +75',
    },
    {
      'id': 'ferm_dirty_spoon',
      'label': 'ใช้มือเปล่าหรือช้อนเปียกจุ่มคนโดยไม่ล้าง',
      'safe': false,
      'feedback': 'อันตราย! เสี่ยงปนเปื้อนเชื้อก่อโรคทำให้อาหารหมักเน่าเสีย',
    },
    {
      'id': 'ferm_clean_utensil',
      'label': 'ใช้ช้อนสะอาดแห้งและสังเกตกลิ่นเปรี้ยวหอมสม่ำเสมอ',
      'safe': true,
      'feedback': 'เยี่ยม! แบคทีเรียกรดแลกติกเจริญได้ดีไม่มีเชื้อแปลกปลอม +75',
    },
    {
      'id': 'ferm_label',
      'label': 'ติดป้ายวันที่เริ่มหมักและติดตามผลในที่ร่มสะอาด',
      'safe': true,
      'feedback': 'ครบถ้วนตามมาตรฐานสุขาภิบาล! +75',
    },
    {
      'id': 'ferm_hot_sun',
      'label': 'นำโหลหมักไปตั้งตากแดดจัดตลอดวัน',
      'safe': false,
      'feedback': 'อันตราย! อุณหภูมิร้อนจัดฆ่าจุลินทรีย์ดีและทำให้เชื้อรา/เชื้อเน่าเสียเติบโต',
    },
  ];

  void stabilizeFermentationWarmth() {
    if (_phase != GameplayPhase.minigame ||
        level.minigameType != LevelMinigameType.fermentationControl ||
        _isPaused) {
      return;
    }
    _totalActions++;
    _correctActions++;
    fermentationSim.stabilizeWarmth();
    _score += 35;
    _audio.playBrineBottle();
    _setFeedback('ปรับสภาพแวดล้อมให้อยู่ในจุดร่มสะอาดเหมาะสมสำหรับจุลินทรีย์ดี!', FeedbackType.success);
    _emitFlameEvent('+35 คุมอุณหภูมิหมัก', true);
    if (fermentationSim.isComplete) {
      _advanceToQualityCheck();
    } else {
      _safeNotify();
    }
  }

  void selectFermentationTask(String taskId) {
    if (_phase != GameplayPhase.minigame ||
        level.minigameType != LevelMinigameType.fermentationControl ||
        _isPaused ||
        _fermentChecksDone.contains(taskId)) {
      return;
    }

    final task = fermentationTasks.firstWhere(
      (t) => t['id'] == taskId,
      orElse: () => fermentationTasks.first,
    );

    _totalActions++;
    if (task['safe'] == true) {
      _correctActions++;
      _fermentChecksDone.add(taskId);
      fermentationSim.completeHygieneCheck();
      _score += 75;
      _audio.playSuccess();
      _setFeedback(task['feedback'] as String, FeedbackType.success);
      _emitFlameEvent('+75 สุขาภิบาลดีเยี่ยม', true);

      if (_fermentChecksDone.length >= FermentationSimulator.hygieneTarget) {
        if (!fermentationSim.isWarmthOptimal) {
          fermentationSim.stabilizeWarmth();
        }
        _advanceToQualityCheck();
      } else {
        _safeNotify();
      }
    } else {
      fermentationSim.recordContaminationMistake();
      _loseHeart(
        task['feedback'] as String,
        cause: GameOverReason.preservationFailed,
      );
    }
  }

  /// Used by Level 6 (Jam / Fruit Processing Stirring).
  void stirJamPot() {
    if (_phase != GameplayPhase.minigame ||
        level.minigameType != LevelMinigameType.jamStirring ||
        _isPaused) {
      return;
    }
    _totalActions++;
    _correctActions++;
    thermalSim.stir();
    _score += 70;
    _audio.playJamPotStir();
    _setFeedback(
      'กวนสม่ำเสมอไม่ให้ไหม้ก้นหม้อ ($jamStirProgress%)',
      FeedbackType.success,
    );
    _emitFlameEvent('+70 กวน $jamStirProgress%', true);

    if (thermalSim.isComplete) {
      _advanceToQualityCheck();
    } else {
      _safeNotify();
    }
  }

  /// Used by Level 7 (Packaging drag-to-container & manual non-overlapping labeling).
  void selectContainerForCurrentTask(String containerId) {
    if (_phase != GameplayPhase.minigame ||
        level.minigameType != LevelMinigameType.packagingLabel ||
        _isPaused ||
        _packagingStage != PackagingStage.dragFoodToContainer) {
      return;
    }
    final task = activePackagingTask;
    if (task == null) return;

    final chosenOpt = task.containerOptions.firstWhere(
      (o) => o.id == containerId,
      orElse: () => task.containerOptions.first,
    );

    _totalActions++;
    if (containerId == task.recommendedContainerId) {
      _correctActions++;
      _selectedContainerId = containerId;
      _checkedLabelFields.clear();
      _labelsOverlapping = false;
      _packagingStage = PackagingStage.manualLabeling;
      _score += 70;
      if (containerId.contains('jar')) {
        _audio.playGlassJarClink();
      } else if (containerId.contains('can')) {
        _audio.playCanMetalCheck();
      } else {
        _audio.playSuccess();
      }
      _emitFlameEvent('+70 เลือกภาชนะถูก!', true);
      _setFeedback(
        chosenOpt.feedbackTh.isNotEmpty
            ? chosenOpt.feedbackTh
            : 'เลือกภาชนะเหมาะสม! ลากสติกเกอร์ฉลาก 2 แผ่นไปแปะบนภาชนะโดยไม่ทับซ้อนกัน',
        FeedbackType.success,
      );
      _safeNotify();
    } else {
      _loseHeart(
        chosenOpt.feedbackTh.isNotEmpty
            ? chosenOpt.feedbackTh
            : 'ภาชนะนี้กันอากาศและความชื้นได้ไม่ดีพอ ลองเลือกใหม่!',
        cause: GameOverReason.packagingOrStorageFailed,
      );
    }
  }

  /// Called by Flame Stage 2 manual sticker placement when stickers move or drop.
  void updateLabelPlacementState({
    required bool foodNamePlaced,
    required bool datePlaced,
    required bool isOverlapping,
    bool notifyOverlapWarning = false,
  }) {
    if (_phase != GameplayPhase.minigame ||
        level.minigameType != LevelMinigameType.packagingLabel ||
        _packagingStage != PackagingStage.manualLabeling ||
        _isPaused) {
      return;
    }

    final wasFoodPlaced = _checkedLabelFields.contains('ชื่ออาหาร');
    final wasDatePlaced = _checkedLabelFields.contains('วันที่ผลิต');
    _checkedLabelFields.clear();
    if (foodNamePlaced) _checkedLabelFields.add('ชื่ออาหาร');
    if (datePlaced) _checkedLabelFields.add('วันที่ผลิต');
    _labelsOverlapping = isOverlapping;

    final newlyPlaced = (!wasFoodPlaced && foodNamePlaced) ||
        (!wasDatePlaced && datePlaced);

    if (notifyOverlapWarning && isOverlapping) {
      _audio.playError();
      _setFeedback(
        'ฉลากซ้อนทับกันทำให้อ่านไม่ออก! กรุณาขยับแยกป้ายทั้ง 2 ออกจากกัน',
        FeedbackType.warning,
      );
      _emitFlameEvent('ฉลากทับกัน! ขยับแยกหน่อย', false);
      _safeNotify();
    } else if (canSealCurrentPackage) {
      if (newlyPlaced) {
        _audio.playPageOrLabel();
      }
      _setFeedback(
        'แปะฉลากครบถ้วนและชัดเจนแล้ว! กดปุ่ม [ซีลปิดผนึก!] เพื่อปิดผนึกได้เลย',
        FeedbackType.success,
      );
      _safeNotify();
    } else {
      if (newlyPlaced) {
        _audio.playPageOrLabel();
      }
      _safeNotify();
    }
  }

  void toggleLabelField(String field) {
    if (_phase != GameplayPhase.minigame ||
        level.minigameType != LevelMinigameType.packagingLabel ||
        _isPaused) {
      return;
    }
    if (_checkedLabelFields.contains(field)) {
      _checkedLabelFields.remove(field);
    } else {
      _checkedLabelFields.add(field);
      _audio.playPageOrLabel();
    }
    _safeNotify();
  }

  /// Starts the 0.75s visual sealing animation once container & non-overlapping labels are valid.
  void beginSealPackagingTask() {
    if (!canSealCurrentPackage || _isPaused || _disposed) return;
    _packagingStage = PackagingStage.sealingAnimation;
    _audio.playGlassJarClink();
    _setFeedback(
      'กำลังซีลปิดผนึกและตรวจสอบรอยต่อภาชนะ...',
      FeedbackType.info,
    );
    _emitFlameEvent('ซีลปิดผนึก!', true);
    _safeNotify();

    _sealTimer?.cancel();
    _sealTimer = Timer(
      const Duration(milliseconds: 750),
      _completeCurrentPackagingTask,
    );
  }

  /// Synchronous completion (also used in headless controller unit tests).
  void sealAndFinishPackagingTask() {
    if (_phase != GameplayPhase.minigame ||
        level.minigameType != LevelMinigameType.packagingLabel ||
        _isPaused) {
      return;
    }
    final task = activePackagingTask;
    if (task == null) return;

    final hasContainer = _selectedContainerId == task.recommendedContainerId;
    final hasAllLabels =
        task.requiredLabelFields.every(_checkedLabelFields.contains);

    if (!hasContainer) {
      _totalActions++;
      _loseHeart(
        'กรุณาลากอาหารใส่ภาชนะที่เหมาะสมก่อนปิดผนึก',
        cause: GameOverReason.packagingOrStorageFailed,
      );
      return;
    }
    if (_labelsOverlapping) {
      _setFeedback(
        'ฉลากซ้อนทับกันทำให้อ่านไม่ออก! กรุณาขยับแยกป้ายออกจากกันก่อนซีล',
        FeedbackType.warning,
      );
      _safeNotify();
      return;
    }
    if (!hasAllLabels) {
      _totalActions++;
      _loseHeart(
        'ต้องแปะสติกเกอร์ "ชื่ออาหาร" และ "วันที่ผลิต" ลงบนภาชนะให้ครบก่อนปิดผนึก',
        cause: GameOverReason.packagingOrStorageFailed,
      );
      return;
    }

    _completeCurrentPackagingTask();
  }

  void _completeCurrentPackagingTask() {
    _sealTimer?.cancel();
    _sealTimer = null;
    if (_disposed || _phase != GameplayPhase.minigame) return;
    final task = activePackagingTask;
    if (task == null) return;

    _totalActions++;
    _correctActions++;
    _completedPackagingIds.add(task.id);
    _score += 100;
    _audio.playSuccess();
    _emitFlameEvent('+100 ซีลและติดฉลากครบ!', true);

    _selectedContainerId = null;
    _checkedLabelFields.clear();
    _labelsOverlapping = false;
    _packagingStage = PackagingStage.dragFoodToContainer;
    _currentPackagingIndex++;

    if (_currentPackagingIndex >= level.packagingTasks.length) {
      _advanceToQualityCheck();
    } else {
      _setFeedback(
        'บรรจุชุดที่ 1 สำเร็จ! ลากอาหารชุดถัดไปใส่ภาชนะได้เลย',
        FeedbackType.success,
      );
      _safeNotify();
    }
  }

  /// Used by Level 8 (FIFO Storage).
  void selectFifoItem(String fifoId) {
    if (_phase != GameplayPhase.minigame ||
        level.minigameType != LevelMinigameType.fifoStorage ||
        _isPaused ||
        _completedFifoIds.contains(fifoId)) {
      return;
    }

    final item = level.fifoItems.firstWhere(
      (f) => f.id == fifoId,
      orElse: () => level.fifoItems.first,
    );

    _totalActions++;
    if (item.fifoOrder == _nextExpectedFifoOrder) {
      _correctActions++;
      _completedFifoIds.add(item.id);
      _nextExpectedFifoOrder++;
      _score += 90;
      _audio.playCanMetalCheck();
      _setFeedback(
        'จัดเรียง FIFO ลำดับที่ ${item.fifoOrder}: ${item.nameTh} (${item.manufacturedDate})',
        FeedbackType.success,
      );
      _emitFlameEvent('+90 FIFO ลำดับ ${item.fifoOrder}', true);

      if (_completedFifoIds.length >= level.fifoItems.length) {
        _advanceToQualityCheck();
      } else {
        _safeNotify();
      }
    } else {
      _loseHeart(
        'ยังไม่ตรงหลัก FIFO! ให้เลือกล็อตที่ผลิตเก่าที่สุดที่เหลืออยู่ก่อน',
        cause: GameOverReason.packagingOrStorageFailed,
      );
    }
  }

  void _advanceToQualityCheck() {
    _minigameTickTimer?.cancel();
    _minigameTickTimer = null;
    _audio.stopFoley();
    _phase = GameplayPhase.qualityCheck;
    _setFeedback(
      'ขั้นตอนสำคัญ: ตรวจคัดแยกอาหารปลอดภัย vs อาหารเสื่อมสภาพ (Quality Check)',
      FeedbackType.info,
    );
    _emitCharacterEvent(
      CharacterGameEventType.phaseQualityCheck,
      isSafetyCritical: true,
    );
    _safeNotify();
  }

  // =========================================================================
  // PHASE 4: Mandatory Quality Check (Spoiled Food Rejection)
  // =========================================================================

  void submitQualityCheck(String itemId, {required bool markSafe}) {
    if (_phase != GameplayPhase.qualityCheck || _isPaused) return;
    final currentItem = activeQualityItem;
    if (currentItem == null || currentItem.id != itemId) return;

    _totalActions++;
    if (currentItem.isSafe == markSafe) {
      _correctActions++;
      _checkedQualityIds.add(itemId);
      if (!currentItem.isSafe) {
        _spoiledCaughtCount++;
        _score += 130;
      } else {
        _score += 100;
      }
      if (currentItem.visualKey.contains('can')) {
        _audio.playCanMetalCheck();
      } else if (currentItem.visualKey.contains('jar')) {
        _audio.playGlassJarClink();
      } else {
        _audio.playSuccess();
      }
      _setFeedback(currentItem.explanationTh, FeedbackType.success);
      _emitFlameEvent(
        currentItem.isSafe ? '+100 ผ่านเกณฑ์ปลอดภัย' : '+130 คัดของเสียทิ้งทัน!',
        true,
      );
      _emitCharacterEvent(
        CharacterGameEventType.correctAnswer,
        detailTh: currentItem.explanationTh,
      );

      _currentQualityIndex++;
      if (_currentQualityIndex >= _qualityCheckQueue.length) {
        _completeLevel();
      } else {
        _safeNotify();
      }
    } else {
      final msg = currentItem.isSafe
          ? 'ชิ้นนี้ยังปลอดภัยดีนะ! สังเกตดูใหม่: ${currentItem.observationHintTh}'
          : 'อันตรายด้านอาหาร! ${currentItem.observationHintTh} ห้ามปล่อยผ่านเด็ดขาด!';
      _loseHeart(msg, cause: GameOverReason.qualityCheckFailed);
    }
  }

  void _completeLevel() {
    _cancelAllTimers();
    _score += _hearts * 50;
    _phase = GameplayPhase.completed;
    _audio.playMissionCompleteFanfare();
    _emitCharacterEvent(CharacterGameEventType.missionComplete);
    _safeNotify();
  }

  void _loseHeart(String reason, {required GameOverReason cause}) {
    _hearts = (_hearts - 1).clamp(0, GameConstants.maxHearts);
    _audio.playError();
    _setFeedback(reason, FeedbackType.danger);
    _emitFlameEvent('ระวังความปลอดภัย! -1 หัวใจ', false);

    if (cause == GameOverReason.qualityCheckFailed) {
      _emitCharacterEvent(
        CharacterGameEventType.foodSafetyWarning,
        detailTh: reason,
        isSafetyCritical: true,
      );
    } else {
      _emitCharacterEvent(
        CharacterGameEventType.wrongAnswer,
        detailTh: reason,
      );
    }

    if (_hearts <= 0) {
      _failLevel(reason, cause: cause);
    } else {
      _safeNotify();
    }
  }

  void _failLevel(String reason, {required GameOverReason cause}) {
    _cancelAllTimers();
    _failureReasonTh = reason;
    _failureReasonCategory = cause;
    _phase = GameplayPhase.failed;
    _audio.playError();
    _emitCharacterEvent(
      CharacterGameEventType.missionFailed,
      detailTh: reason,
      isSafetyCritical: cause == GameOverReason.qualityCheckFailed,
    );
    _safeNotify();
  }

  LevelResult buildResult() {
    final passed = _phase == GameplayPhase.completed;
    final stars = GameConstants.calculateStars(
      passed: passed,
      accuracy: accuracyRatio,
      heartsRemaining: _hearts,
    );
    return LevelResult(
      levelNumber: level.levelNumber,
      levelTitleTh: level.titleTh,
      passed: passed,
      score: _score,
      stars: stars,
      accuracyPercent: accuracyPercent,
      heartsRemaining: _hearts,
      spoiledCaughtCount: _spoiledCaughtCount,
      takeawayTh: level.knowledgeTakeawayTh,
      failureReasonTh: _failureReasonTh,
      gameOverReason: passed
          ? null
          : (_failureReasonCategory ?? GameOverReason.preservationFailed),
    );
  }

  void _emitFlameEvent(String text, bool isPositive) {
    if (!_disposed && !_flameEventController.isClosed) {
      _flameEventController.add(
        FlameVisualEvent(text: text, isPositive: isPositive),
      );
    }
  }

  void _emitCharacterEvent(
    CharacterGameEventType type, {
    String? detailTh,
    bool isSafetyCritical = false,
  }) {
    if (!_disposed && !_characterEventController.isClosed) {
      _characterEventController.add(
        CharacterGameEvent(
          type: type,
          levelNumber: level.levelNumber,
          detailTh: detailTh,
          isSafetyCritical: isSafetyCritical,
        ),
      );
    }
  }

  void _setFeedback(String message, FeedbackType type) {
    _feedbackBanner = FeedbackBanner(
      message: message,
      type: type,
      timestamp: DateTime.now(),
    );
  }

  void _cancelAllTimers() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    _minigameTickTimer?.cancel();
    _minigameTickTimer = null;
    _sealTimer?.cancel();
    _sealTimer = null;
  }

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _cancelAllTimers();
    if (!_flameEventController.isClosed) {
      _flameEventController.close();
    }
    if (!_characterEventController.isClosed) {
      _characterEventController.close();
    }
    super.dispose();
  }
}
