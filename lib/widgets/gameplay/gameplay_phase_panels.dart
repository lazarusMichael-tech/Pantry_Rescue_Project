import 'package:material_ui/material_ui.dart';

import '../../game/systems/gameplay_controller.dart';
import '../../models/level.dart';
import '../../utils/game_constants.dart';
import '../game_button.dart';
import '../progress_bar.dart';

/// Responsive phase control deck docked over the lower half of the Flame scene.
/// Adapts proportionally to available Landscape height & width so no
/// RenderFlex overflow occurs on compact devices (640x360) or tablets.
class GameplayPhasePanel extends StatelessWidget {
  const GameplayPhasePanel({
    super.key,
    required this.controller,
    required this.maxAvailableHeight,
  });

  final GameplayController controller;
  final double maxAvailableHeight;

  @override
  Widget build(BuildContext context) {
    switch (controller.phase) {
      case GameplayPhase.methodChoice:
        return _buildMethodChoicePanel();
      case GameplayPhase.preparation:
        return _buildPrepPanel();
      case GameplayPhase.minigame:
        return _buildMinigamePanel();
      case GameplayPhase.qualityCheck:
        return _buildQualityCheckPanel();
      case GameplayPhase.completed:
      case GameplayPhase.failed:
        return const SizedBox.shrink();
    }
  }

  Widget _panelShell({
    required String stageBadge,
    required Color badgeColor,
    required Widget child,
    double preferredRatio = 0.56,
  }) {
    final adaptiveMaxHeight =
        (maxAvailableHeight * preferredRatio).clamp(135.0, 268.0);
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(maxHeight: adaptiveMaxHeight),
      margin: const EdgeInsets.fromLTRB(10, 0, 10, 8),
      padding: const EdgeInsets.fromLTRB(12, 7, 12, 8),
      decoration: BoxDecoration(
        color: GameColors.creamCard.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: GameColors.woodBrown, width: 2.2),
        boxShadow: const [
          BoxShadow(color: Colors.black26, offset: Offset(0, 3), blurRadius: 6),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              stageBadge,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Flexible(child: SingleChildScrollView(child: child)),
        ],
      ),
    );
  }

  // PHASE 1: Method Choice (4 shuffled options, zero spoiler subtitles)
  Widget _buildMethodChoicePanel() {
    final level = controller.level;
    final options = controller.shuffledMethodOptions;
    return _panelShell(
      stageBadge: 'ขั้นตอน 1/4: ภารกิจ & เลือกวิธีถนอมอาหาร',
      badgeColor: GameColors.orangePrimary,
      preferredRatio: 0.84,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            level.missionBriefTh,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: GameColors.textMuted,
              fontSize: 11,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            level.methodQuestionTh,
            style: const TextStyle(
              color: GameColors.textDark,
              fontSize: 12.2,
              fontWeight: FontWeight.bold,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 5),
          LayoutBuilder(
            builder: (context, constraints) {
              final twoCols = constraints.maxWidth >= 460;
              final cardWidth = twoCols
                  ? (constraints.maxWidth - 8) / 2
                  : constraints.maxWidth;
              return Wrap(
                spacing: 8,
                runSpacing: 5,
                children: options.map((opt) {
                  return SizedBox(
                    width: cardWidth,
                    child: Material(
                      color: GameColors.yellowSoft,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => controller.submitMethodChoiceById(opt.id),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: GameColors.orangeLight,
                              width: 1.8,
                            ),
                          ),
                          child: Text(
                            opt.labelTh,
                            style: const TextStyle(
                              color: GameColors.textDark,
                              fontSize: 11.2,
                              fontWeight: FontWeight.bold,
                              height: 1.2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  // PHASE 2: Preparation — Slim single-row bottom instruction pill
  // leaving the Flame tray & drag-drop zones completely unobstructed.
  Widget _buildPrepPanel() {
    final remaining = controller.remainingPrepItems.length;
    final hint = controller.inspectedPrepHint ??
        'สังเกตวัตถุดิบบนถาด แตะเพื่อดูรายละเอียด แล้วลากของดีไปเขียงฝั่งซ้าย หรือลากของเสียลงถังฝั่งขวา';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: GameColors.creamCard.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: GameColors.woodBrown, width: 2),
        boxShadow: const [
          BoxShadow(color: Colors.black26, offset: Offset(0, 2), blurRadius: 4),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: GameColors.cleanTeal,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'ขั้นตอน 2/4 • เหลือ $remaining ชิ้น',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              hint,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: GameColors.textDark,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // PHASE 3: Dispatches to all 10 curriculum minigames
  Widget _buildMinigamePanel() {
    switch (controller.level.minigameType) {
      case LevelMinigameType.tutorialSort:
      case LevelMinigameType.picklingOrder:
      case LevelMinigameType.reliefKitPack:
      case LevelMinigameType.foodSecurityFinale:
        return _buildStepOrderMinigame();
      case LevelMinigameType.dehydrationHeat:
        return _buildDehydrationMinigame();
      case LevelMinigameType.sunDryingNet:
        return _buildSunDryingMinigame();
      case LevelMinigameType.fermentationControl:
        return _buildFermentationMinigame();
      case LevelMinigameType.jamStirring:
        return _buildJamStirringMinigame();
      case LevelMinigameType.packagingLabel:
        return _buildPackagingMinigame();
      case LevelMinigameType.fifoStorage:
        return _buildFifoMinigame();
    }
  }

  Widget _buildStepOrderMinigame() {
    final level = controller.level;
    final steps = controller.shuffledStepItems;
    final isPickling =
        level.minigameType == LevelMinigameType.picklingOrder;
    return _panelShell(
      stageBadge:
          'ขั้นตอน 3/4: ${level.titleTh} (เลือกขั้นตอนที่ ${controller.nextExpectedStepOrder}/${controller.totalCorrectSteps})',
      badgeColor: GameColors.greenPrimary,
      preferredRatio: 0.84,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            level.minigameInstructionTh,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: GameColors.textMuted,
              fontSize: 11.2,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (isPickling) ...[
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                _MetricChip(
                  label:
                      'ความสะอาดโหล: ${controller.picklingSim.sterilityPercent}%',
                  color: GameColors.cleanTeal,
                ),
                _MetricChip(
                  label:
                      'ออสโมซิส/กรด: ${controller.picklingSim.osmosisAcidityPercent}%',
                  color: GameColors.greenPrimary,
                ),
                _MetricChip(
                  label:
                      'ความเสี่ยงจุลินทรีย์: ${controller.picklingSim.pathogenRiskPercent}%',
                  color: controller.picklingSim.pathogenRiskPercent <= 20
                      ? GameColors.greenPrimary
                      : GameColors.dangerRed,
                ),
              ],
            ),
          ],
          const SizedBox(height: 6),
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 520 ? 3 : 2;
              final cardWidth = (constraints.maxWidth - (cols - 1) * 6) / cols;
              return Wrap(
                spacing: 6,
                runSpacing: 6,
                children: steps.map((step) {
                  final done = controller.completedStepIds.contains(step.id);
                  return SizedBox(
                    width: cardWidth,
                    child: Material(
                      color:
                          done ? GameColors.greenSoft : GameColors.yellowSoft,
                      borderRadius: BorderRadius.circular(11),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(11),
                        onTap: done
                            ? null
                            : () => controller.submitStepOrder(step.id),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(
                              color: done
                                  ? GameColors.greenPrimary
                                  : GameColors.orangeLight,
                              width: 1.6,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                done
                                    ? Icons.check_circle_rounded
                                    : Icons.touch_app_rounded,
                                color: done
                                    ? GameColors.greenPrimary
                                    : GameColors.orangePrimary,
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  done
                                      ? '${step.orderIndex}. ${step.labelTh}'
                                      : step.labelTh,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: GameColors.textDark,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    height: 1.2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDehydrationMinigame() {
    final needle = controller.heatNeedle;
    final inZone = controller.isHeatInSweetZone;
    final moisture = controller.dehydrationMoisture.toStringAsFixed(0);
    final aw = controller.dehydrationWaterActivity.toStringAsFixed(2);
    final rate = controller.dehydrationSim.evaporationRatePerSec.toStringAsFixed(1);

    return _panelShell(
      stageBadge: 'ขั้นตอน 3/4: มินิเกมคุมความร้อนเตาอบแห้ง (ลด Water Activity)',
      badgeColor: GameColors.orangePrimary,
      preferredRatio: 0.56,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            controller.level.minigameInstructionTh,
            style: const TextStyle(color: GameColors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              _MetricChip(
                label: 'ความชื้นคงเหลือ: $moisture% (เป้า <= 15%)',
                color: GameColors.orangePrimary,
              ),
              _MetricChip(
                label: 'ค่า aw ≈ $aw',
                color: GameColors.cleanTeal,
              ),
              _MetricChip(
                label: 'อัตราระเหย: $rate%/วิ',
                color: GameColors.greenPrimary,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GameProgressBar(
                      value: controller.dehydrationProgress / 100,
                      label:
                          'ความแห้งสม่ำเสมอ: ${controller.dehydrationProgress}%',
                      fillColor: GameColors.orangeLight,
                    ),
                    const SizedBox(height: 8),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final barW = constraints.maxWidth;
                        final needleX =
                            (needle / 100) * (barW - 14).clamp(1.0, barW);
                        return Container(
                          height: 22,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(11),
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF81D4FA),
                                GameColors.greenLight,
                                GameColors.greenLight,
                                Color(0xFFEF5350),
                              ],
                              stops: [0.0, 0.32, 0.72, 1.0],
                            ),
                            border: Border.all(color: GameColors.woodBrown),
                          ),
                          child: Stack(
                            children: [
                              Positioned(
                                left: needleX,
                                top: 2,
                                bottom: 2,
                                child: Container(
                                  width: 14,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: GameColors.textDark,
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              GameButton(
                label: inZone ? 'อบลมร้อนพอดี!' : 'รอโซนสีเขียว...',
                icon: Icons.whatshot_rounded,
                backgroundColor:
                    inZone ? GameColors.greenPrimary : GameColors.woodLight,
                onPressed: controller.triggerDehydrationPulse,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _slimBottomBar({
    required String badge,
    required Color badgeColor,
    required Widget content,
    Widget? trailing,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: GameColors.creamCard.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: GameColors.woodBrown, width: 2),
        boxShadow: const [
          BoxShadow(color: Colors.black26, offset: Offset(0, 2), blurRadius: 4),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              badge,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: content),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing,
          ],
        ],
      ),
    );
  }

  /// Level 3 Sun Drying: slim HUD bar only — player taps net, flying flies & rack directly on Flame canvas.
  Widget _buildSunDryingMinigame() {
    final moisture = controller.sunDryingMoisture.toStringAsFixed(0);
    return _slimBottomBar(
      badge: 'ขั้นตอน 3/4 • ตากแห้ง',
      badgeColor: GameColors.yellowPrimary,
      content: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _MetricChip(
              label: controller.sunNetCovered ? 'มุ้ง: กางแล้ว ✓' : 'มุ้ง: แตะกางบนฉาก',
              color: controller.sunNetCovered
                  ? GameColors.greenPrimary
                  : GameColors.orangePrimary,
            ),
            const SizedBox(width: 6),
            _MetricChip(
              label: 'แมลงวัน: ${controller.pestsCleared}/${controller.pestsTarget}',
              color: controller.pestsCleared >= controller.pestsTarget
                  ? GameColors.greenPrimary
                  : GameColors.dangerRed,
            ),
            const SizedBox(width: 6),
            _MetricChip(
              label: 'พลิก: ${controller.sunFlips}/${controller.sunFlipsTarget}',
              color: controller.sunFlips >= controller.sunFlipsTarget
                  ? GameColors.greenPrimary
                  : GameColors.cleanTeal,
            ),
            const SizedBox(width: 6),
            _MetricChip(
              label: 'ชื้น $moisture%',
              color: GameColors.woodBrown,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFermentationMinigame() {
    final microbes = controller.beneficialMicrobesPercent.round();
    final risk = controller.contaminationRiskPercent.round();
    final optimal = controller.isFermentationWarmthOptimal;
    final tasks = controller.shuffledFermentationTasks;

    return _panelShell(
      stageBadge:
          'ขั้นตอน 3/4: ควบคุมสุขาภิบาลและจุลินทรีย์ดี (${controller.fermentChecksDone.length}/4)',
      badgeColor: GameColors.greenPrimary,
      preferredRatio: 0.84,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _MetricChip(
                label: 'แบคทีเรียกรดแลกติก: $microbes%',
                color: GameColors.greenPrimary,
              ),
              _MetricChip(
                label: 'ความเสี่ยงปนเปื้อน: $risk%',
                color: risk <= 25 ? GameColors.cleanTeal : GameColors.dangerRed,
              ),
              GameButton(
                label: optimal
                    ? 'อุณหภูมิหมักพอดี ✓'
                    : 'ปรับที่ร่มเย็นพอดี!',
                icon: Icons.thermostat_rounded,
                compact: true,
                backgroundColor:
                    optimal ? GameColors.greenLight : GameColors.orangePrimary,
                onPressed: controller.stabilizeFermentationWarmth,
              ),
            ],
          ),
          const SizedBox(height: 6),
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 520 ? 3 : 2;
              final cardWidth = (constraints.maxWidth - (cols - 1) * 6) / cols;
              return Wrap(
                spacing: 6,
                runSpacing: 6,
                children: tasks.map((task) {
                  final id = task['id'] as String;
                  final label = task['label'] as String;
                  final done = controller.fermentChecksDone.contains(id);
                  return SizedBox(
                    width: cardWidth,
                    child: Material(
                      color:
                          done ? GameColors.greenSoft : GameColors.yellowSoft,
                      borderRadius: BorderRadius.circular(11),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(11),
                        onTap: done
                            ? null
                            : () => controller.selectFermentationTask(id),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(
                              color: done
                                  ? GameColors.greenPrimary
                                  : GameColors.cleanTeal,
                              width: 1.6,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                done
                                    ? Icons.check_circle_rounded
                                    : Icons.touch_app_rounded,
                                color: done
                                    ? GameColors.greenPrimary
                                    : GameColors.cleanTeal,
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  done ? '$label ✓' : label,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: GameColors.textDark,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    height: 1.2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  /// Level 6 Jam Stirring: slim telemetry bar — player taps/swirls pot directly on Flame canvas.
  Widget _buildJamStirringMinigame() {
    final safeHeat = controller.isJamHeatSafe;
    return _slimBottomBar(
      badge: 'ขั้นตอน 3/4 • คนหม้อบนฉาก',
      badgeColor: GameColors.orangePrimary,
      content: Row(
        children: [
          _MetricChip(
            label: safeHeat
                ? 'ความร้อน: ปกติ (${controller.jamHeatLevel})'
                : 'ร้อนจัด! รีบคน (${controller.jamHeatLevel})',
            color: safeHeat ? GameColors.greenPrimary : GameColors.dangerRed,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GameProgressBar(
              value: controller.jamStirProgress / 100,
              label: 'ความเหนียวได้ที่: ${controller.jamStirProgress}%',
              fillColor: GameColors.orangeLight,
            ),
          ),
        ],
      ),
    );
  }

  /// Level 7 Packaging: Stage 1 drags food into container; Stage 2 drags non-overlapping stickers & unlocks [ซีลปิดผนึก!].
  Widget _buildPackagingMinigame() {
    final task = controller.activePackagingTask;
    if (task == null) return const SizedBox.shrink();

    final idx = controller.currentPackagingIndex + 1;
    final total = controller.level.packagingTasks.length;

    if (controller.packagingStage == PackagingStage.dragFoodToContainer) {
      return _slimBottomBar(
        badge: 'ขั้นตอน 3/4 ($idx/$total)',
        badgeColor: GameColors.cleanTeal,
        content: Text(
          'ลาก "${task.foodNameTh}" ไปหย่อนใส่ภาชนะที่เหมาะสมด้านล่าง',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: GameColors.textDark,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    final hasName = controller.checkedLabelFields.contains('ชื่ออาหาร');
    final hasDate = controller.checkedLabelFields.contains('วันที่ผลิต');
    final overlapping = controller.labelsOverlapping;
    final canSeal = controller.canSealCurrentPackage;

    return _slimBottomBar(
      badge: 'ติดฉลาก ($idx/$total)',
      badgeColor: GameColors.cleanTeal,
      content: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _MetricChip(
              label: hasName ? 'ชื่ออาหาร ✓' : 'ลาก: ชื่ออาหาร',
              color: hasName ? GameColors.greenPrimary : GameColors.orangePrimary,
            ),
            const SizedBox(width: 6),
            _MetricChip(
              label: hasDate ? 'วันที่ผลิต ✓' : 'ลาก: วันที่ผลิต',
              color: hasDate ? GameColors.greenPrimary : GameColors.orangePrimary,
            ),
            if (overlapping) ...[
              const SizedBox(width: 6),
              const _MetricChip(
                label: 'ฉลากทับกัน! ขยับแยก',
                color: GameColors.dangerRed,
              ),
            ],
          ],
        ),
      ),
      trailing: GameButton(
        label: 'ซีลปิดผนึก!',
        icon: Icons.verified_rounded,
        compact: true,
        backgroundColor: canSeal ? GameColors.greenPrimary : GameColors.woodLight,
        onPressed: canSeal ? controller.beginSealPackagingTask : null,
      ),
    );
  }

  Widget _buildFifoMinigame() {
    final level = controller.level;
    return _panelShell(
      stageBadge:
          'ขั้นตอน 3/4: จัดเรียงคลังเสบียงตามหลัก FIFO (เลือกลำดับที่ ${controller.nextExpectedFifoOrder}/${level.fifoItems.length})',
      badgeColor: GameColors.greenPrimary,
      preferredRatio: 0.72,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            level.minigameInstructionTh,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: GameColors.textMuted, fontSize: 11.5),
          ),
          const SizedBox(height: 6),
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 620 ? 4 : 2;
              final cardWidth = (constraints.maxWidth - (cols - 1) * 6) / cols;
              return Wrap(
                spacing: 6,
                runSpacing: 6,
                children: controller.shuffledFifoItems.map((item) {
                  final done = controller.completedFifoIds.contains(item.id);
                  return SizedBox(
                    width: cardWidth,
                    child: Material(
                      color:
                          done ? GameColors.greenSoft : GameColors.yellowSoft,
                      borderRadius: BorderRadius.circular(11),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(11),
                        onTap: done
                            ? null
                            : () => controller.selectFifoItem(item.id),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(
                              color: done
                                  ? GameColors.greenPrimary
                                  : GameColors.orangeLight,
                              width: 1.6,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.nameTh,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: GameColors.textDark,
                                ),
                              ),
                              Text(
                                'ผลิต: ${item.manufacturedDate}',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: GameColors.textMuted,
                                ),
                              ),
                              Text(
                                'หมดอายุ: ${item.expiryDate}',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: GameColors.dangerRed,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  // PHASE 4: Quality Check — Slim info bar ONLY (zero safe/discard buttons; players drag on Flame canvas)
  Widget _buildQualityCheckPanel() {
    final item = controller.activeQualityItem;
    if (item == null) return const SizedBox.shrink();
    final totalQc = controller.qualityCheckQueue.length;

    return _slimBottomBar(
      badge: 'ขั้นตอน 4/4 • ${controller.checkedQualityIds.length + 1}/$totalQc',
      badgeColor: GameColors.dangerRed,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.nameTh,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: GameColors.textDark,
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'ข้อสังเกต: ${item.observationHintTh}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: GameColors.textMuted,
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
