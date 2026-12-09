import 'dart:async';
import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/ingredient_data.dart';
import '../../models/level.dart';
import '../../utils/game_constants.dart';
import 'components/feedback_effect_component.dart';
import 'components/food_tray_component.dart';
import 'components/ingredient_token_component.dart';
import 'components/jam_pot_component.dart';
import 'components/kitchen_background_component.dart';
import 'components/packaging_minigame_components.dart';
import 'components/station_zone_component.dart';
import 'components/sun_drying_components.dart';
import 'systems/food_sprite_cache.dart';
import 'systems/gameplay_controller.dart';
import 'systems/packaging_label_validator.dart';

/// Main FlameEngine game canvas for PANTRY RESCUE.
/// Manages visual components cleanly and exposes an idempotent [cleanup]
/// method so leaving or pausing a level never leaks components, streams, or timers.
class PantryRescueGame extends FlameGame {
  PantryRescueGame({required this.controller});

  final GameplayController controller;

  KitchenBackgroundComponent? _background;
  final List<Component> _phaseComponents = [];
  final Set<FeedbackEffectComponent> _activeEffects = {};
  StreamSubscription<FlameVisualEvent>? _eventSub;

  StationZoneComponent? _safeZone;
  StationZoneComponent? _dangerZone;
  GameplayPhase? _renderedPhase;
  int _renderedTokenFingerprint = -1;
  Vector2? _lastLayoutSize;
  bool _isCleanedUp = false;

  @override
  Color backgroundColor() => GameColors.creamBackground;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    unawaited(FoodSpriteCache.instance.warmUpAll());
    _background = KitchenBackgroundComponent(
      themeKey: controller.level.themeKey,
      gameSize: size,
    );
    add(_background!);

    _eventSub = controller.flameEvents.listen((event) {
      _spawnFeedback(event.text, event.isPositive);
    });
    controller.addListener(_onControllerChanged);
    _rebuildPhaseVisuals();
  }

  @override
  void onGameResize(Vector2 size) {
    final sizeChanged = _lastLayoutSize == null ||
        (_lastLayoutSize!.x - size.x).abs() > 0.5 ||
        (_lastLayoutSize!.y - size.y).abs() > 0.5;
    _lastLayoutSize = size.clone();
    super.onGameResize(size);
    _background?.size = size;
    if (isLoaded && !_isCleanedUp && sizeChanged) {
      _rebuildPhaseVisuals(force: true);
    }
  }

  void _onControllerChanged() {
    if (!isLoaded || isRemoving || _isCleanedUp) return;
    if (controller.isPaused) {
      pauseEngine();
    } else {
      resumeEngine();
    }
    _rebuildPhaseVisuals();
  }

  int _computeFingerprint() {
    return Object.hash(
      controller.phase,
      controller.completedPrepIds.length,
      controller.activeQualityItem?.id,
      controller.level.minigameType,
      controller.currentPackagingIndex,
      controller.packagingStage == PackagingStage.dragFoodToContainer,
    );
  }

  void _rebuildPhaseVisuals({bool force = false}) {
    if (_isCleanedUp) return;
    final fingerprint = _computeFingerprint();
    if (!force &&
        _renderedPhase == controller.phase &&
        _renderedTokenFingerprint == fingerprint) {
      return;
    }

    _renderedPhase = controller.phase;
    _renderedTokenFingerprint = fingerprint;

    for (final c in _phaseComponents) {
      c.removeFromParent();
    }
    _phaseComponents.clear();
    _safeZone = null;
    _dangerZone = null;

    if (size.x <= 0 || size.y <= 0) return;

    switch (controller.phase) {
      case GameplayPhase.preparation:
        _buildPrepScene();
        break;
      case GameplayPhase.minigame:
        _buildMinigameScene();
        break;
      case GameplayPhase.qualityCheck:
        _buildQualityCheckScene();
        break;
      case GameplayPhase.methodChoice:
      case GameplayPhase.completed:
      case GameplayPhase.failed:
        break;
    }
  }

  void _buildPrepScene() {
    final w = size.x;
    final h = size.y;

    final trayCenter = Vector2(w * 0.50, h * 0.54);
    final traySize = Vector2(
      (w * 0.44).clamp(240.0, 360.0),
      (h * 0.44).clamp(112.0, 148.0),
    );
    final zoneSize = Vector2(
      (w * 0.22).clamp(124.0, 174.0),
      (h * 0.46).clamp(112.0, 146.0),
    );

    _addPhaseComponent(
      FoodTrayComponent(position: trayCenter, size: traySize),
    );

    _safeZone = StationZoneComponent(
      zoneId: 'prep_board',
      labelTh: 'เขียงเตรียมอาหาร\n(ลากของดีมาวาง)',
      accentColor: GameColors.cleanTeal,
      isDangerZone: false,
      position: Vector2(w * 0.15, h * 0.52),
      size: zoneSize,
    );
    _dangerZone = StationZoneComponent(
      zoneId: 'waste_bin',
      labelTh: 'ถังคัดทิ้งของเสีย\n(ลากของเสียมาทิ้ง)',
      accentColor: GameColors.dangerRed,
      isDangerZone: true,
      position: Vector2(w * 0.85, h * 0.52),
      size: zoneSize,
    );
    _addPhaseComponent(_safeZone!);
    _addPhaseComponent(_dangerZone!);

    final items = controller.remainingPrepItems;
    final spacing =
        (traySize.x / (items.length + 0.35)).clamp(78.0, 112.0);
    for (int i = 0; i < items.length; i++) {
      final prep = items[i];
      final ing = IngredientData.byId(prep.ingredientId);
      final startX = trayCenter.x - ((items.length - 1) * spacing / 2);
      final home = Vector2(startX + i * spacing, trayCenter.y - 4);

      late final IngredientTokenComponent token;
      token = IngredientTokenComponent(
        tokenId: prep.id,
        labelTh: ing.trayLabelTh,
        visualKey: ing.visualKey,
        spoilageSign: ing.spoilageSign,
        homePosition: home,
        onTrayStyle: true,
        onTapToken: controller.inspectPrepItem,
        onDragMove: (dragCenter) {
          _safeZone?.isHighlighted = _zoneHitContains(_safeZone, dragCenter);
          _dangerZone?.isHighlighted =
              _zoneHitContains(_dangerZone, dragCenter);
        },
        onDropToken: (id, dropCenter) {
          final inSafe = _zoneHitContains(_safeZone, dropCenter);
          final inDanger = _zoneHitContains(_dangerZone, dropCenter);
          _safeZone?.isHighlighted = false;
          _dangerZone?.isHighlighted = false;

          if (inSafe) {
            controller.handlePrepAction(id, discarded: false);
            if (controller.remainingPrepItems.any((p) => p.id == id)) {
              token.returnHome();
            }
          } else if (inDanger) {
            controller.handlePrepAction(id, discarded: true);
            if (controller.remainingPrepItems.any((p) => p.id == id)) {
              token.returnHome();
            }
          } else {
            token.returnHome();
          }
        },
      );
      _addPhaseComponent(token);
    }
  }

  bool _zoneHitContains(StationZoneComponent? zone, Vector2 point) {
    if (zone == null) return false;
    final halfW = zone.size.x / 2 + 18;
    final halfH = zone.size.y / 2 + 18;
    return (point.x - zone.position.x).abs() <= halfW &&
        (point.y - zone.position.y).abs() <= halfH;
  }

  void _buildMinigameScene() {
    final w = size.x;
    final h = size.y;
    final playBounds = Rect.fromLTRB(
      24,
      46,
      math.max(48.0, w - 24),
      (h - 76).clamp(140.0, h - 12),
    );
    final playCenterY = (playBounds.top + playBounds.bottom) * 0.5;

    switch (controller.level.minigameType) {
      case LevelMinigameType.sunDryingNet:
        _addPhaseComponent(
          MeshNetControlComponent(
            controller: controller,
            position: Vector2(w * 0.15, playCenterY),
          ),
        );
        _addPhaseComponent(
          SunDryingRackComponent(
            controller: controller,
            position: Vector2(w * 0.57, playCenterY),
            size: Vector2(
              (w * 0.56).clamp(240.0, 410.0),
              (playBounds.height * 0.72).clamp(116.0, 152.0),
            ),
          ),
        );
        final remainingPests =
            (controller.pestsTarget - controller.pestsCleared).clamp(0, 3);
        for (int i = 0; i < remainingPests; i++) {
          final pest = MovingFlyComponent(
            position: Vector2(
              w * (0.35 + i * 0.18),
              playBounds.top + 36 + (i % 2) * 44,
            ),
            flightBounds: playBounds,
            onSwat: controller.swatSunPest,
            random: math.Random(),
          );
          _addPhaseComponent(pest);
        }
        break;

      case LevelMinigameType.jamStirring:
        _addPhaseComponent(
          JamPotComponent(
            controller: controller,
            position: Vector2(w * 0.50, playCenterY),
            potSize: Vector2(220, (playBounds.height * 0.82).clamp(148.0, 178.0)),
          ),
        );
        break;

      case LevelMinigameType.packagingLabel:
        _buildPackagingScene(w, h, playBounds, playCenterY);
        break;

      default:
        break;
    }
  }

  void _buildPackagingScene(
    double w,
    double h,
    Rect playBounds,
    double playCenterY,
  ) {
    final task = controller.activePackagingTask;
    if (task == null) return;

    if (controller.packagingStage == PackagingStage.dragFoodToContainer) {
      final containers = controller.activeShuffledContainers;
      final count = containers.length;
      final cardW = ((w - 44) / math.max(1, count) - 8).clamp(108.0, 166.0);
      final cardH = (playBounds.height * 0.48).clamp(96.0, 122.0);
      final spacing = (w - 32) / math.max(1, count);
      final rowY = playBounds.bottom - cardH * 0.5 - 2;

      final dropZones = <PackagingContainerDropComponent>[];
      for (int i = 0; i < count; i++) {
        final opt = containers[i];
        final cx = 16 + spacing * (i + 0.5);
        final zone = PackagingContainerDropComponent(
          option: opt,
          position: Vector2(cx, rowY),
          size: Vector2(cardW, cardH),
        );
        dropZones.add(zone);
        _addPhaseComponent(zone);
      }

      late final PackagingFoodTokenComponent foodToken;
      foodToken = PackagingFoodTokenComponent(
        visualKey: task.visualKey,
        foodNameTh: task.foodNameTh,
        homePosition: Vector2(w * 0.50, playBounds.top + 46),
        playBounds: playBounds,
        onDragMove: (center) {
          for (final z in dropZones) {
            z.isHighlighted = _rectContainsPoint(
              z.position,
              z.size,
              center,
              padding: 12,
            );
          }
        },
        onDrop: (dropCenter) {
          PackagingContainerDropComponent? hitZone;
          for (final z in dropZones) {
            z.isHighlighted = false;
            if (_rectContainsPoint(
              z.position,
              z.size,
              dropCenter,
              padding: 12,
            )) {
              hitZone = z;
              break;
            }
          }
          if (hitZone != null) {
            controller.selectContainerForCurrentTask(hitZone.option.id);
            if (controller.packagingStage == PackagingStage.dragFoodToContainer) {
              foodToken.returnHome();
            }
          } else {
            foodToken.returnHome();
          }
        },
      );
      _addPhaseComponent(foodToken);
      return;
    }

    // Stage 2: Manual non-overlapping adhesive sticker placement & sealing
    final containerVisual = task.containerOptions
        .firstWhere(
          (o) => o.id == task.recommendedContainerId,
          orElse: () => task.containerOptions.first,
        )
        .visualKey;

    final largeContainer = LargePackagingContainerComponent(
      controller: controller,
      containerVisualKey: containerVisual,
      foodVisualKey: task.visualKey,
      position: Vector2(w * 0.50, playCenterY),
      size: Vector2(
        (w * 0.30).clamp(176.0, 224.0),
        (playBounds.height * 0.74).clamp(132.0, 162.0),
      ),
    );
    _addPhaseComponent(largeContainer);

    late final DraggableLabelStickerComponent foodNameSticker;
    late final DraggableLabelStickerComponent dateSticker;

    void syncLabels({required bool isFinalDrop}) {
      final res = LabelPlacementValidator.validate(
        containerSurface: largeContainer.surfaceRectInGame,
        sticker1: foodNameSticker.stickerRectInGame,
        sticker2: dateSticker.stickerRectInGame,
      );
      foodNameSticker.isInsideContainer = res.sticker1Inside;
      foodNameSticker.isOverlapping = res.isOverlapping;
      dateSticker.isInsideContainer = res.sticker2Inside;
      dateSticker.isOverlapping = res.isOverlapping;

      controller.updateLabelPlacementState(
        foodNamePlaced: res.sticker1Inside,
        datePlaced: res.sticker2Inside,
        isOverlapping: res.isOverlapping,
        notifyOverlapWarning: isFinalDrop && res.isOverlapping,
      );
    }

    foodNameSticker = DraggableLabelStickerComponent(
      fieldKey: 'ชื่ออาหาร',
      displayText: 'ชื่ออาหาร',
      position: Vector2(w * 0.19, playCenterY),
      playBounds: playBounds,
      lockedCheck: () =>
          controller.packagingStage == PackagingStage.sealingAnimation,
      onMoved: syncLabels,
    );
    dateSticker = DraggableLabelStickerComponent(
      fieldKey: 'วันที่ผลิต',
      displayText: 'วันที่ผลิต',
      position: Vector2(w * 0.81, playCenterY),
      playBounds: playBounds,
      lockedCheck: () =>
          controller.packagingStage == PackagingStage.sealingAnimation,
      onMoved: syncLabels,
    );
    _addPhaseComponent(foodNameSticker);
    _addPhaseComponent(dateSticker);
  }

  bool _rectContainsPoint(
    Vector2 center,
    Vector2 rectSize,
    Vector2 point, {
    double padding = 0,
  }) {
    final halfW = rectSize.x / 2 + padding;
    final halfH = rectSize.y / 2 + padding;
    return (point.x - center.x).abs() <= halfW &&
        (point.y - center.y).abs() <= halfH;
  }

  void _buildQualityCheckScene() {
    final w = size.x;
    final h = size.y;
    final item = controller.activeQualityItem;
    if (item == null) return;

    final playBounds = Rect.fromLTRB(
      12,
      46,
      math.max(48.0, w - 12),
      (h - 76).clamp(140.0, h - 12),
    );
    final playCenterY = (playBounds.top + playBounds.bottom) * 0.5;
    final zoneSize = Vector2(
      (w * 0.22).clamp(124.0, 174.0),
      (playBounds.height * 0.68).clamp(108.0, 146.0),
    );

    _safeZone = StationZoneComponent(
      zoneId: 'qc_safe',
      labelTh: 'ถาดเก็บเสบียงปลอดภัย\n(ลากของดีมาวาง)',
      accentColor: GameColors.greenPrimary,
      isDangerZone: false,
      visualStyle: StationVisualStyle.safeSupplyTray,
      position: Vector2(w * 0.16, playCenterY),
      size: zoneSize,
    );
    _dangerZone = StationZoneComponent(
      zoneId: 'qc_discard',
      labelTh: 'ถังขยะคัดทิ้งของเสีย\n(ลากของเสียมาทิ้ง)',
      accentColor: GameColors.dangerRed,
      isDangerZone: true,
      visualStyle: StationVisualStyle.wasteBin,
      position: Vector2(w * 0.84, playCenterY),
      size: zoneSize,
    );
    _addPhaseComponent(_safeZone!);
    _addPhaseComponent(_dangerZone!);

    late final IngredientTokenComponent token;
    void evaluateQualityZone(String id, Vector2 center) {
      final inSafe = _zoneHitContains(_safeZone, center);
      final inDanger = _zoneHitContains(_dangerZone, center);
      if (!inSafe && !inDanger) return;

      _safeZone?.isHighlighted = false;
      _dangerZone?.isHighlighted = false;
      final hitZone = inSafe ? _safeZone! : _dangerZone!;

      controller.submitQualityCheck(id, markSafe: inSafe);
      if (controller.activeQualityItem?.id == id) {
        // Reject wrong sorting without snapping back to screen center
        token.bounceAwayFrom(hitZone.position);
      }
    }

    token = IngredientTokenComponent(
      tokenId: item.id,
      labelTh: item.nameTh,
      visualKey: item.visualKey,
      spoilageSign: item.spoilageSign,
      homePosition: Vector2(w * 0.50, playCenterY),
      tokenSize: Vector2(110, 110),
      onTrayStyle: false,
      pureShapeStyle: true,
      freeSlidePhysics: true,
      playBounds: playBounds,
      onTapToken: (_) {},
      onDragMove: (dragCenter) {
        _safeZone?.isHighlighted = _zoneHitContains(_safeZone, dragCenter);
        _dangerZone?.isHighlighted = _zoneHitContains(_dangerZone, dragCenter);
      },
      onSlideCheckZone: evaluateQualityZone,
      onDropToken: (id, dropCenter) {
        // If dropped before reaching either drop zone, DO NOT snap back to center;
        // inertia + friction slide physics handles the rest smoothly.
        evaluateQualityZone(id, dropCenter);
      },
    );
    _addPhaseComponent(token);
  }

  void _addPhaseComponent(Component c) {
    _phaseComponents.add(c);
    add(c);
  }

  void _spawnFeedback(String text, bool isPositive) {
    if (!isLoaded || isRemoving || _isCleanedUp || size.x <= 0 || size.y <= 0) {
      return;
    }
    late final FeedbackEffectComponent effect;
    effect = FeedbackEffectComponent(
      text: text,
      isPositive: isPositive,
      startPosition: Vector2(size.x * 0.5, size.y * 0.26),
      onFinished: () => _activeEffects.remove(effect),
    );
    _activeEffects.add(effect);
    add(effect);
  }

  /// Idempotent teardown invoked on Screen dispose and Flame [onRemove]
  /// to guarantee zero leaked subscriptions, listeners, or components.
  void cleanup() {
    if (_isCleanedUp) return;
    _isCleanedUp = true;
    pauseEngine();

    _eventSub?.cancel();
    _eventSub = null;
    controller.removeListener(_onControllerChanged);

    for (final c in _phaseComponents) {
      c.removeFromParent();
    }
    _phaseComponents.clear();

    for (final e in _activeEffects.toList()) {
      e.removeFromParent();
    }
    _activeEffects.clear();

    _safeZone = null;
    _dangerZone = null;
    _lastLayoutSize = null;
    _background?.removeFromParent();
    _background = null;

    if (children.isNotEmpty) {
      removeAll(children.toList());
    }
  }

  @override
  void onRemove() {
    cleanup();
    super.onRemove();
  }
}
