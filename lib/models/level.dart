import 'ending.dart';
import 'ingredient.dart';

/// Distinct minigame mechanics across the 10 curriculum levels.
enum LevelMinigameType {
  tutorialSort,
  dehydrationHeat,
  sunDryingNet,
  picklingOrder,
  fermentationControl,
  jamStirring,
  packagingLabel,
  fifoStorage,
  reliefKitPack,
  foodSecurityFinale,
}

/// Gameplay loop phases within every level.
enum GameplayPhase {
  methodChoice,
  preparation,
  minigame,
  qualityCheck,
  completed,
  failed,
}

/// Stages of the interactive Level 7 packaging & manual labeling minigame.
enum PackagingStage {
  dragFoodToContainer,
  manualLabeling,
  sealingAnimation,
}

/// Option for the level's preservation method decision step.
class MethodQuizOption {
  const MethodQuizOption({
    required this.id,
    required this.labelTh,
    required this.descriptionTh,
    required this.isCorrect,
    required this.feedbackTh,
  });

  final String id;
  final String labelTh;
  final String descriptionTh;
  final bool isCorrect;
  final String feedbackTh;
}

/// Prep item used in the preparation stage (wash, slice, or discard spoiled raw item).
class PrepTaskItem {
  const PrepTaskItem({
    required this.id,
    required this.ingredientId,
    required this.actionLabelTh,
    required this.shouldDiscard,
    required this.hintTh,
  });

  final String id;
  final String ingredientId;
  final String actionLabelTh;
  final bool shouldDiscard;
  final String hintTh;
}

/// Item inspected in the mandatory Quality Check stage.
class QualityCheckItem {
  const QualityCheckItem({
    required this.id,
    required this.nameTh,
    required this.visualKey,
    required this.isSafe,
    required this.spoilageSign,
    required this.observationHintTh,
    required this.explanationTh,
  });

  final String id;
  final String nameTh;
  final String visualKey;
  final bool isSafe;
  final SpoilageSign spoilageSign;
  final String observationHintTh;
  final String explanationTh;
}

/// Ordered step for step-sequencing minigames (e.g., Pickling, Fermentation).
class StepOrderItem {
  const StepOrderItem({
    required this.id,
    required this.orderIndex,
    required this.labelTh,
    required this.detailTh,
    this.isDistractor = false,
    this.feedbackTh = '',
  });

  final String id;
  final int orderIndex;
  final String labelTh;
  final String detailTh;
  final bool isDistractor;
  final String feedbackTh;
}

/// FIFO inventory crate with manufacture & expiry dates.
class FifoItem {
  const FifoItem({
    required this.id,
    required this.nameTh,
    required this.visualKey,
    required this.manufacturedDate,
    required this.expiryDate,
    required this.fifoOrder,
    this.isDamagedOrBulging = false,
  });

  final String id;
  final String nameTh;
  final String visualKey;
  final String manufacturedDate;
  final String expiryDate;
  final int fifoOrder;
  final bool isDamagedOrBulging;
}

/// Packaging task for Level 7 (and combined stages).
class PackagingTask {
  const PackagingTask({
    required this.id,
    required this.foodNameTh,
    required this.visualKey,
    required this.recommendedContainerId,
    required this.containerOptions,
    required this.requiredLabelFields,
  });

  final String id;
  final String foodNameTh;
  final String visualKey;
  final String recommendedContainerId;
  final List<PackagingOption> containerOptions;
  final List<String> requiredLabelFields;
}

class PackagingOption {
  const PackagingOption({
    required this.id,
    required this.labelTh,
    required this.visualKey,
    this.feedbackTh = '',
  });

  final String id;
  final String labelTh;
  final String visualKey;
  final String feedbackTh;
}

/// Complete definition of one of the 10 playable levels.
class LevelModel {
  const LevelModel({
    required this.levelNumber,
    required this.titleTh,
    required this.subtitleTh,
    required this.learningGoalTh,
    required this.missionBriefTh,
    required this.primaryMethod,
    required this.minigameType,
    required this.themeKey,
    required this.methodQuestionTh,
    required this.methodOptions,
    required this.prepItems,
    required this.stepOrderItems,
    required this.fifoItems,
    required this.packagingTasks,
    required this.qualityCheckItems,
    required this.knowledgeTakeawayTh,
    this.timeLimitSeconds,
    this.minigameInstructionTh = '',
  });

  final int levelNumber;
  final String titleTh;
  final String subtitleTh;
  final String learningGoalTh;
  final String missionBriefTh;
  final PreservationMethodType primaryMethod;
  final LevelMinigameType minigameType;
  final String themeKey;

  final String methodQuestionTh;
  final List<MethodQuizOption> methodOptions;
  final List<PrepTaskItem> prepItems;
  final List<StepOrderItem> stepOrderItems;
  final List<FifoItem> fifoItems;
  final List<PackagingTask> packagingTasks;
  final List<QualityCheckItem> qualityCheckItems;
  final String knowledgeTakeawayTh;
  final int? timeLimitSeconds;
  final String minigameInstructionTh;
}

/// Outcome generated when a level concludes.
class LevelResult {
  const LevelResult({
    required this.levelNumber,
    required this.levelTitleTh,
    required this.passed,
    required this.score,
    required this.stars,
    required this.accuracyPercent,
    required this.heartsRemaining,
    required this.spoiledCaughtCount,
    required this.takeawayTh,
    this.failureReasonTh,
    this.gameOverReason,
  });

  final int levelNumber;
  final String levelTitleTh;
  final bool passed;
  final int score;
  final int stars;
  final int accuracyPercent;
  final int heartsRemaining;
  final int spoiledCaughtCount;
  final String takeawayTh;
  final String? failureReasonTh;
  final GameOverReason? gameOverReason;
}
