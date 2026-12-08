import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

/// Persists which levels have already shown MINT's full first-time intro
/// dialogue so replaying a level avoids forcing repetitive tap tutorials
/// (while critical food-safety warnings still always appear).
class CharacterDialogueService {
  CharacterDialogueService._();
  static final CharacterDialogueService instance = CharacterDialogueService._();

  static const String _keySeenIntros = 'pantry_mint_seen_level_intros';

  SharedPreferences? _prefs;
  Set<int> _seenLevelIntros = {};

  Future<void> init({SharedPreferences? prefs}) async {
    _prefs = prefs;
    final raw = _prefs?.getStringList(_keySeenIntros) ?? const <String>[];
    _seenLevelIntros = raw
        .map(int.tryParse)
        .whereType<int>()
        .where((n) => n >= 1 && n <= 10)
        .toSet();
  }

  bool hasSeenLevelIntro(int levelNumber) =>
      _seenLevelIntros.contains(levelNumber);

  Future<void> markLevelIntroSeen(int levelNumber) async {
    if (levelNumber < 1 || levelNumber > 10) return;
    if (_seenLevelIntros.contains(levelNumber)) return;
    _seenLevelIntros = {..._seenLevelIntros, levelNumber};
    try {
      final prefs = _prefs;
      if (prefs != null) {
        unawaited(
          prefs.setStringList(
            _keySeenIntros,
            _seenLevelIntros.map((e) => e.toString()).toList(),
          ),
        );
      }
    } catch (_) {}
  }

  Future<void> resetSeenIntros() async {
    _seenLevelIntros = {};
    try {
      final prefs = _prefs;
      if (prefs != null) {
        unawaited(prefs.remove(_keySeenIntros));
      }
    } catch (_) {}
  }
}
