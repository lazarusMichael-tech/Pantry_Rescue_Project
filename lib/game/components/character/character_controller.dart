import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/character_data.dart';
import '../../../models/level.dart';
import '../../../services/audio_service.dart';
import '../../../services/character_dialogue_service.dart';
import '../../systems/gameplay_controller.dart';
import 'character_expression.dart';

/// Pure presentation controller for guide character **MINT (มิ้น)**.
/// Manages expressions, Mixed Dialogue (Auto + Tap), Pause/Resume timer state,
/// anti-stacking dialogue replacement, and replay skip/recall behavior cleanly
/// separated from game logic.
class CharacterController extends ChangeNotifier {
  CharacterController({
    AudioService? audioService,
    CharacterDialogueService? dialogueService,
  })  : _audio = audioService ?? AudioService.instance,
        _dialogueService = dialogueService ?? CharacterDialogueService.instance;

  final AudioService _audio;
  final CharacterDialogueService _dialogueService;

  CharacterExpression _expression = CharacterExpression.normal;
  List<CharacterDialogueLine> _queue = const [];
  int _currentIndex = 0;
  int? _attachedLevelNumber;
  bool _pendingMarkIntroSeen = false;

  bool _isPanelExpanded = false;
  bool _isHidden = false;
  bool _isPaused = false;
  bool _disposed = false;

  int _reactionSeq = 0;
  Timer? _autoTimer;
  DateTime? _autoStartedAt;
  Duration _remainingAutoDuration = Duration.zero;
  StreamSubscription<CharacterGameEvent>? _eventSub;

  CharacterExpression get expression => _expression;
  bool get isPanelExpanded => _isPanelExpanded && !_isHidden;
  bool get isHidden => _isHidden;
  bool get isPaused => _isPaused;
  bool get isDisposed => _disposed;
  bool get hasActiveTimer => _autoTimer?.isActive ?? false;

  CharacterDialogueLine? get currentLine {
    if (_queue.isEmpty || _currentIndex >= _queue.length) return null;
    return _queue[_currentIndex];
  }

  bool get hasActiveDialogue => currentLine != null;
  bool get isTapMode => currentLine?.mode == DialogueMode.tap;
  bool get isAutoMode => currentLine?.mode == DialogueMode.auto;
  bool get hasNextLine =>
      _queue.isNotEmpty && _currentIndex < _queue.length - 1;

  /// Connects event-driven reactions to [gameplay] without modifying gameplay rules.
  void attachToGameplay(
    GameplayController gameplay, {
    bool startExpandedOnFirstPlay = true,
  }) {
    _eventSub?.cancel();
    _attachedLevelNumber = gameplay.level.levelNumber;
    _isPaused = gameplay.isPaused;
    _eventSub = gameplay.characterEvents.listen(handleEvent);

    final seenBefore =
        _dialogueService.hasSeenLevelIntro(gameplay.level.levelNumber);
    if (!seenBefore) {
      _pendingMarkIntroSeen = true;
      showDialogue(
        CharacterData.levelIntroLines(gameplay.level.levelNumber),
        expandSidePanel: startExpandedOnFirstPlay,
        playSound: false,
      );
    } else {
      _pendingMarkIntroSeen = false;
      showDialogue(
        [CharacterData.levelReplayGreeting(gameplay.level.levelNumber)],
        expandSidePanel: false,
        playSound: false,
      );
    }
  }

  /// Replaces any currently playing dialogue (never stacks multiple dialogues).
  void showDialogue(
    List<CharacterDialogueLine> lines, {
    bool expandSidePanel = false,
    bool playSound = true,
  }) {
    if (_disposed || lines.isEmpty) return;
    _cancelAutoTimer();

    _queue = List<CharacterDialogueLine>.unmodifiable(lines);
    _currentIndex = 0;
    _isHidden = false;
    _isPanelExpanded = expandSidePanel;
    _expression = _queue.first.expression;

    if (playSound) {
      if (_queue.first.isSafetyCritical) {
        _audio.playDialogueAlert();
      } else {
        _audio.playDialoguePop();
      }
    }

    _scheduleAutoAdvanceIfNeeded();
    _safeNotify();
  }

  /// Advances a Tap or Auto line to the next line, or finishes the sequence.
  void advanceDialogue() {
    if (_disposed || _queue.isEmpty) return;
    _cancelAutoTimer();

    if (_currentIndex < _queue.length - 1) {
      _currentIndex++;
      _expression = _queue[_currentIndex].expression;
      _audio.playDialogueClick();
      _scheduleAutoAdvanceIfNeeded();
      _safeNotify();
      return;
    }

    _finishQueue();
  }

  /// Skips any active dialogue immediately and collapses the side panel.
  void skipDialogue() {
    if (_disposed) return;
    _cancelAutoTimer();
    _markIntroSeenIfPending();
    _queue = const [];
    _currentIndex = 0;
    _isPanelExpanded = false;
    _expression = CharacterExpression.normal;
    _audio.playDialogueClick();
    _safeNotify();
  }

  void _finishQueue() {
    _cancelAutoTimer();
    _markIntroSeenIfPending();
    _queue = const [];
    _currentIndex = 0;
    _isPanelExpanded = false;
    _expression = CharacterExpression.normal;
    _safeNotify();
  }

  void _markIntroSeenIfPending() {
    if (_pendingMarkIntroSeen && _attachedLevelNumber != null) {
      _pendingMarkIntroSeen = false;
      _dialogueService.markLevelIntroSeen(_attachedLevelNumber!);
    }
  }

  /// Recalls MINT side guidance panel manually (or toggles open with context).
  void expandPanel({int? levelNumber, GameplayPhase? phase}) {
    if (_disposed) return;
    _isHidden = false;
    if (!hasActiveDialogue && levelNumber != null && phase != null) {
      showDialogue(
        [CharacterData.phaseGuidanceLine(levelNumber, phase)],
        expandSidePanel: true,
        playSound: true,
      );
      return;
    }
    _isPanelExpanded = true;
    _audio.playPanelToggle();
    _safeNotify();
  }

  void collapsePanel() {
    if (_disposed) return;
    _isPanelExpanded = false;
    _audio.playDialogueClick();
    _safeNotify();
  }

  void minimizeToButton() {
    if (_disposed) return;
    _isPanelExpanded = false;
    _isHidden = true;
    _audio.playDialogueClick();
    _safeNotify();
  }

  void togglePanel({int? levelNumber, GameplayPhase? phase}) {
    if (isPanelExpanded) {
      collapsePanel();
    } else {
      expandPanel(levelNumber: levelNumber, phase: phase);
    }
  }

  void setPaused(bool paused) {
    if (_disposed || _isPaused == paused) return;
    _isPaused = paused;
    if (_isPaused) {
      if (_autoTimer?.isActive ?? false) {
        final started = _autoStartedAt;
        if (started != null) {
          final elapsed = DateTime.now().difference(started);
          final left = _remainingAutoDuration - elapsed;
          _remainingAutoDuration = left > const Duration(milliseconds: 400)
              ? left
              : const Duration(milliseconds: 400);
        }
        _autoTimer?.cancel();
        _autoTimer = null;
      }
    } else {
      _resumeAutoAdvanceIfNeeded();
    }
    _safeNotify();
  }

  void handleEvent(CharacterGameEvent event) {
    if (_disposed) return;
    _attachedLevelNumber = event.levelNumber;

    switch (event.type) {
      case CharacterGameEventType.levelStart:
        _expression = CharacterExpression.talking;
        final seen = _dialogueService.hasSeenLevelIntro(event.levelNumber);
        if (!seen) {
          _pendingMarkIntroSeen = true;
          showDialogue(
            CharacterData.levelIntroLines(event.levelNumber),
            expandSidePanel: true,
            playSound: false,
          );
        } else {
          showDialogue(
            [CharacterData.levelReplayGreeting(event.levelNumber)],
            expandSidePanel: false,
            playSound: false,
          );
        }
        break;

      case CharacterGameEventType.tutorial:
        showDialogue(
          CharacterData.tutorialRemarks,
          expandSidePanel: true,
        );
        break;

      case CharacterGameEventType.phasePreparation:
        _markIntroSeenIfPending();
        showDialogue(
          [
            CharacterData.phaseGuidanceLine(
              event.levelNumber,
              GameplayPhase.preparation,
            ).copyWithAuto(),
          ],
          expandSidePanel: false,
          playSound: false,
        );
        break;

      case CharacterGameEventType.phaseMinigame:
        _markIntroSeenIfPending();
        _isPanelExpanded = false;
        showDialogue(
          [
            CharacterData.levelIntroLines(event.levelNumber)
                .first
                .copyWithAuto(),
          ],
          expandSidePanel: false,
          playSound: false,
        );
        break;

      case CharacterGameEventType.phaseQualityCheck:
        _isPanelExpanded = false;
        showDialogue(
          [
            CharacterData.safetyWarningLine(
              detail: 'ตรวจสภาพอาหารให้ชัวร์ก่อนลากเข้าถาดหรือถังขยะนะ',
            ),
          ],
          expandSidePanel: false,
          playSound: true,
        );
        break;

      case CharacterGameEventType.correctAnswer:
        _reactionSeq++;
        _audio.playDialogueCorrect();
        // Keep side panel collapsed during hands-on phases; react via compact banner
        showDialogue(
          [CharacterData.correctReaction(_reactionSeq)],
          expandSidePanel: _isPanelExpanded,
          playSound: false,
        );
        break;

      case CharacterGameEventType.wrongAnswer:
        _reactionSeq++;
        _audio.playDialogueError();
        showDialogue(
          [CharacterData.wrongReaction(_reactionSeq, detail: event.detailTh)],
          expandSidePanel: _isPanelExpanded,
          playSound: false,
        );
        break;

      case CharacterGameEventType.foodSafetyWarning:
        _audio.playDialogueAlert();
        showDialogue(
          [CharacterData.safetyWarningLine(detail: event.detailTh)],
          expandSidePanel: _isPanelExpanded,
          playSound: false,
        );
        break;

      case CharacterGameEventType.missionComplete:
        _markIntroSeenIfPending();
        _audio.playMissionCompleteFanfare();
        showDialogue(
          const [
            CharacterDialogueLine(
              textTh:
                  'ภารกิจสำเร็จ... ฮึ ก็แค่ประคองมาตรฐานความปลอดภัยได้พอดีเป๊ะนั่นแหละ ทำดีแล้วล่ะ!',
              expression: CharacterExpression.normal,
              mode: DialogueMode.auto,
            ),
          ],
          expandSidePanel: false,
          playSound: false,
        );
        break;

      case CharacterGameEventType.missionFailed:
        _audio.playDialogueError();
        showDialogue(
          [
            CharacterDialogueLine(
              textTh: event.detailTh ??
                  'ยังไม่สำเร็จในรอบนี้... ลองทบทวนแล้วแก้มือใหม่อีกครั้งนะ',
              expression: CharacterExpression.worried,
              mode: DialogueMode.auto,
              isSafetyCritical: true,
            ),
          ],
          expandSidePanel: false,
          playSound: false,
        );
        break;

      case CharacterGameEventType.ending:
        showDialogue(
          const [
            CharacterDialogueLine(
              textTh: 'ยินดีด้วยนะ ที่ช่วยดูแลคลังเสบียงชุมชนมาจนสำเร็จ',
              expression: CharacterExpression.normal,
              mode: DialogueMode.auto,
            ),
          ],
          expandSidePanel: false,
          playSound: false,
        );
        break;
    }
  }

  void _scheduleAutoAdvanceIfNeeded() {
    _cancelAutoTimer();
    final line = currentLine;
    if (line == null || line.mode != DialogueMode.auto) {
      _remainingAutoDuration = Duration.zero;
      return;
    }
    _remainingAutoDuration = line.autoDuration;
    if (_isPaused) return;
    _startAutoTimer(_remainingAutoDuration);
  }

  void _resumeAutoAdvanceIfNeeded() {
    final line = currentLine;
    if (_isPaused || line == null || line.mode != DialogueMode.auto) return;
    final dur = _remainingAutoDuration > Duration.zero
        ? _remainingAutoDuration
        : line.autoDuration;
    _startAutoTimer(dur);
  }

  void _startAutoTimer(Duration duration) {
    _autoTimer?.cancel();
    _autoStartedAt = DateTime.now();
    _autoTimer = Timer(duration, () {
      _autoTimer = null;
      _remainingAutoDuration = Duration.zero;
      if (_disposed || _isPaused) return;
      advanceDialogue();
    });
  }

  void _cancelAutoTimer() {
    _autoTimer?.cancel();
    _autoTimer = null;
    _autoStartedAt = null;
  }

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _cancelAutoTimer();
    _eventSub?.cancel();
    _eventSub = null;
    super.dispose();
  }
}

extension on CharacterDialogueLine {
  CharacterDialogueLine copyWithAuto() {
    return CharacterDialogueLine(
      textTh: textTh,
      expression: expression,
      mode: DialogueMode.auto,
      autoDuration: const Duration(milliseconds: 4200),
      isSafetyCritical: isSafetyCritical,
    );
  }
}
