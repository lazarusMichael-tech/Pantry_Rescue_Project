import 'package:material_ui/material_ui.dart';

import '../data/character_data.dart';
import '../data/level_data.dart';
import '../data/preservation_data.dart';
import '../services/audio_service.dart';
import '../services/save_service.dart';
import '../utils/game_constants.dart';
import '../widgets/cartoon_visuals.dart';
import '../widgets/character/character_portrait.dart';
import '../widgets/game_button.dart';
import '../widgets/shimmer_card.dart';
import '../widgets/tutorial_overlay.dart';
import 'encyclopedia_screen.dart';
import 'ending_cutscene_screen.dart';
import 'gameplay_screen.dart';
import 'level_selection_screen.dart';
import 'settings_screen.dart';

/// Main Menu Screen in Landscape 2-column layout with all 6 actions active:
/// เริ่มเกม, เลือกด่าน, คู่มือการเล่น, สารานุกรม, ตั้งค่า, เครดิต.
class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> {
  bool _showTutorial = false;
  int _greetingIndex = 0;

  @override
  void initState() {
    super.initState();
    SaveService.instance.loadProgress();
    AudioService.instance.startBgm();
  }

  Future<void> _startCurrentLevel(int levelNumber) async {
    final targetLevel = LevelData.byNumber(levelNumber);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameplayScreen(level: targetLevel),
      ),
    );
  }

  Future<void> _openLevelSelection() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const LevelSelectionScreen(),
      ),
    );
  }

  Future<void> _openEncyclopedia() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const EncyclopediaScreen(),
      ),
    );
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const SettingsScreen(),
      ),
    );
  }

  void _showCreditsDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: GameColors.creamCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: GameColors.woodBrown, width: 2.5),
        ),
        title: const Row(
          children: [
            Icon(Icons.verified, color: GameColors.greenPrimary),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'เครดิตและแหล่งอ้างอิงวิชาการ',
                style: TextStyle(
                  color: GameColors.textDark,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  '${GameConstants.appTitleEn} — ${GameConstants.appTitleTh}\n'
                  'เกมเพื่อการศึกษา หลักสูตร "อาหารกลุ่มที่ 3" การถนอมอาหารและความมั่นคงทางอาหาร (Food Security)',
                  style: TextStyle(
                    color: GameColors.textDark,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Divider(height: 16),
                const Text(
                  'แหล่งอ้างอิงมาตรฐาน:',
                  style: TextStyle(
                    color: GameColors.greenPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                ...PreservationData.references.map(
                  (ref) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      '• ${ref.organization}\n  ${ref.details}',
                      style: const TextStyle(
                        color: GameColors.textMuted,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          GameButton(
            label: 'ปิดหน้าต่าง',
            compact: true,
            backgroundColor: GameColors.greenPrimary,
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GameColors.creamBackground,
      body: ListenableBuilder(
        listenable: SaveService.instance,
        builder: (context, _) {
          final progress = SaveService.instance.progress;
          final greeting = CharacterData.mainMenuGreetings[
              _greetingIndex % CharacterData.mainMenuGreetings.length];
          return Stack(
            children: [
              // Soft cartoon kitchen wallpaper gradient
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      GameColors.creamBackground,
                      Color(0xFFFFF0D4),
                      Color(0xFFE8F5E9),
                    ],
                  ),
                ),
              ),
              SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxWidth < 700;
                    return Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: compact ? 12 : 20,
                        vertical: compact ? 10 : 14,
                      ),
                      child: Row(
                        children: [
                          // Left Hero Brand Panel with one-shot ShimmerCard
                          Expanded(
                            flex: 5,
                            child: ShimmerCard(
                              borderRadius: BorderRadius.circular(24),
                              child: Container(
                                padding: EdgeInsets.all(compact ? 12 : 16),
                                decoration: BoxDecoration(
                                  color: GameColors.creamCard,
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: GameColors.woodBrown,
                                    width: 3,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: GameColors.woodBrown
                                          .withValues(alpha: 0.14),
                                      offset: const Offset(0, 6),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                child: SingleChildScrollView(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: const [
                                            CartoonFoodIcon(
                                                visualKey: 'banana', size: 46),
                                            SizedBox(width: 8),
                                            CartoonFoodIcon(
                                                visualKey: 'pickle_jar',
                                                size: 54),
                                            SizedBox(width: 8),
                                            CartoonFoodIcon(
                                                visualKey: 'mango', size: 46),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          GameConstants.appTitleEn,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: GameColors.orangePrimary,
                                            fontSize: compact ? 24 : 28,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 1.5,
                                          ),
                                        ),
                                      ),
                                      const Text(
                                        GameConstants.appTitleTh,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: GameColors.woodBrown,
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: GameColors.greenSoft,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          border: Border.all(
                                              color: GameColors.greenLight),
                                        ),
                                        child: const Text(
                                          GameConstants.appTagline,
                                          style: TextStyle(
                                            color: GameColors.greenPrimary,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 1.1,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      // Reactive Progress badge
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 7,
                                        ),
                                        decoration: BoxDecoration(
                                          color: GameColors.yellowSoft,
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border: Border.all(
                                            color: GameColors.yellowPrimary,
                                            width: 1.5,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.star_rounded,
                                              color: GameColors.yellowPrimary,
                                              size: 20,
                                            ),
                                            const SizedBox(width: 6),
                                            Flexible(
                                              child: Text(
                                                'ปลดล็อกด่าน ${progress.highestUnlockedLevel}/${GameConstants.totalLevels} • ดาว ${progress.totalStars}/${progress.maxPossibleStars}',
                                                style: const TextStyle(
                                                  color: GameColors.textDark,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Material(
                                        color: GameColors.tealSoft,
                                        borderRadius: BorderRadius.circular(14),
                                        child: InkWell(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          onTap: () {
                                            AudioService.instance
                                                .playDialogueClick();
                                            setState(() => _greetingIndex++);
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 9,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                              border: Border.all(
                                                color: GameColors.cleanTeal
                                                    .withValues(alpha: 0.65),
                                                width: 1.5,
                                              ),
                                            ),
                                            child: Row(
                                              children: [
                                                MintPortrait(
                                                  expression:
                                                      greeting.expression,
                                                  size: compact ? 40 : 48,
                                                  showFrame: false,
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    'มิ้น: ${greeting.textTh}',
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      color:
                                                          GameColors.textDark,
                                                      fontSize: 11.2,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      height: 1.28,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: compact ? 10 : 16),
                          // Right Action Buttons Panel (6 real buttons)
                          Expanded(
                            flex: 5,
                            child: Center(
                              child: SingleChildScrollView(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    GameButton(
                                      label:
                                          'เริ่มเกม (ด่านที่ ${progress.highestUnlockedLevel})',
                                      icon: Icons.play_arrow_rounded,
                                      backgroundColor: GameColors.greenPrimary,
                                      expand: true,
                                      onPressed: () => _startCurrentLevel(
                                        progress.highestUnlockedLevel,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: GameButton(
                                            label: 'เลือกด่าน (10)',
                                            icon: Icons.map_rounded,
                                            backgroundColor:
                                                GameColors.orangePrimary,
                                            compact: compact,
                                            expand: true,
                                            onPressed: _openLevelSelection,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: GameButton(
                                            label: 'สารานุกรม',
                                            icon: Icons.menu_book_rounded,
                                            backgroundColor:
                                                GameColors.cleanTeal,
                                            compact: compact,
                                            expand: true,
                                            onPressed: _openEncyclopedia,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: GameButton(
                                            label: 'คู่มือการเล่น',
                                            icon: Icons.help_outline_rounded,
                                            backgroundColor:
                                                GameColors.yellowPrimary,
                                            foregroundColor:
                                                GameColors.textDark,
                                            compact: compact,
                                            expand: true,
                                            onPressed: () {
                                              setState(
                                                  () => _showTutorial = true);
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: GameButton(
                                            label: 'ตั้งค่า',
                                            icon: Icons.settings_rounded,
                                            backgroundColor:
                                                GameColors.woodLight,
                                            compact: compact,
                                            expand: true,
                                            onPressed: _openSettings,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: GameButton(
                                            label: 'เครดิตและแหล่งอ้างอิง',
                                            icon: Icons.info_outline_rounded,
                                            backgroundColor:
                                                GameColors.woodBrown,
                                            compact: true,
                                            expand: true,
                                            onPressed: _showCreditsDialog,
                                          ),
                                        ),
                                        if (progress.hasCompletedCampaign) ...[
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: GameButton(
                                              label: 'ชมฉากจบอีกครั้ง',
                                              icon: Icons.auto_awesome_rounded,
                                              backgroundColor:
                                                  GameColors.yellowPrimary,
                                              foregroundColor:
                                                  GameColors.textDark,
                                              compact: true,
                                              expand: true,
                                              onPressed: () {
                                                Navigator.of(context).push(
                                                  MaterialPageRoute<void>(
                                                    builder: (_) =>
                                                        EndingCutsceneScreen(
                                                      totalStars:
                                                          progress.totalStars,
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              if (_showTutorial)
                TutorialOverlay(
                  onClose: () {
                    SaveService.instance.setTutorialCompleted(true);
                    setState(() => _showTutorial = false);
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}
