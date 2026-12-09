import 'package:material_ui/material_ui.dart';

import '../data/character_data.dart';
import '../data/food_asset_catalog.dart';
import '../data/level_data.dart';
import '../data/preservation_data.dart';
import '../game/components/character/character_expression.dart';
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

/// Main Menu Screen overhauled as a sunlit cozy rescue kitchen with carved
/// timber game signboard, embossed star seal, large interactive Tsundere MINT
/// companion portrait, and tactile 3D game buttons.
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
    AudioService.instance.playBgm(BgmTrack.menu);
  }

  Future<void> _startCurrentLevel(int levelNumber) async {
    final targetLevel = LevelData.byNumber(levelNumber);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameplayScreen(level: targetLevel),
      ),
    );
    if (mounted) {
      AudioService.instance.playBgm(BgmTrack.menu);
    }
  }

  Future<void> _openLevelSelection() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const LevelSelectionScreen(),
      ),
    );
    if (mounted) {
      AudioService.instance.playBgm(BgmTrack.menu);
    }
  }

  Future<void> _openEncyclopedia() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const EncyclopediaScreen(),
      ),
    );
    if (mounted) {
      AudioService.instance.playBgm(BgmTrack.menu);
    }
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const SettingsScreen(),
      ),
    );
    if (mounted) {
      AudioService.instance.playBgm(BgmTrack.menu);
    }
  }

  void _cycleMintGreeting() {
    AudioService.instance.playDialoguePop();
    setState(() => _greetingIndex++);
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
            fit: StackFit.expand,
            children: [
              // 1. Cozy illustrated wooden rescue kitchen scene backdrop
              Image.asset(
                FoodAssetCatalog.mainMenuBackdropPath,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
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
              ),
              // Subtle warm sunlit scrim for crisp foreground legibility
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFF3E2723).withValues(alpha: 0.14),
                      const Color(0xFF2B1A12).withValues(alpha: 0.34),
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
                        horizontal: compact ? 10 : 18,
                        vertical: compact ? 6 : 12,
                      ),
                      child: Row(
                        children: [
                          // LEFT HERO: Carved Wood Title Signboard + Large Interactive MINT Card
                          Expanded(
                            flex: 5,
                            child: Column(
                              children: [
                                // Carved Wooden Rescue Kitchen Signboard
                                Expanded(
                                  flex: compact ? 11 : 12,
                                  child: ShimmerCard(
                                    borderRadius: BorderRadius.circular(22),
                                    child: Container(
                                      width: double.infinity,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: compact ? 10 : 14,
                                        vertical: compact ? 7 : 10,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Color(0xFFFFFBF0),
                                            Color(0xFFFFF0D4),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(22),
                                        border: Border.all(
                                          color: GameColors.woodBrown,
                                          width: 3.4,
                                        ),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Color(0xFF3E2723),
                                            offset: Offset(0, 5),
                                            blurRadius: 0,
                                          ),
                                          BoxShadow(
                                            color: Colors.black38,
                                            offset: Offset(0, 8),
                                            blurRadius: 14,
                                          ),
                                        ],
                                      ),
                                      child: Stack(
                                        children: [
                                          // Corner brass rivets
                                          const Positioned(
                                            top: 0,
                                            left: 0,
                                            child: _BrassRivet(),
                                          ),
                                          const Positioned(
                                            top: 0,
                                            right: 0,
                                            child: _BrassRivet(),
                                          ),
                                          const Positioned(
                                            bottom: 0,
                                            left: 0,
                                            child: _BrassRivet(),
                                          ),
                                          const Positioned(
                                            bottom: 0,
                                            right: 0,
                                            child: _BrassRivet(),
                                          ),
                                          Center(
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: SizedBox(
                                                width: compact ? 290 : 340,
                                                child: Column(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    // Food & Jar showcase
                                                    const Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        CartoonFoodIcon(
                                                          visualKey: 'banana',
                                                          size: 38,
                                                        ),
                                                        SizedBox(width: 8),
                                                        CartoonFoodIcon(
                                                          visualKey:
                                                              'pickle_jar',
                                                          size: 46,
                                                        ),
                                                        SizedBox(width: 8),
                                                        CartoonFoodIcon(
                                                          visualKey: 'mango',
                                                          size: 38,
                                                        ),
                                                      ],
                                                    ),
                                                    const SizedBox(height: 2),
                                                    // Carved Wooden Title Crest
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 14,
                                                        vertical: 3,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        gradient:
                                                            const LinearGradient(
                                                          colors: [
                                                            Color(0xFF795548),
                                                            Color(0xFF4E342E),
                                                          ],
                                                        ),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(14),
                                                        border: Border.all(
                                                          color: const Color(
                                                              0xFFFFD54F),
                                                          width: 1.8,
                                                        ),
                                                      ),
                                                      child: Text(
                                                        GameConstants
                                                            .appTitleEn,
                                                        textAlign:
                                                            TextAlign.center,
                                                        style: TextStyle(
                                                          color: const Color(
                                                              0xFFFFE082),
                                                          fontSize:
                                                              compact ? 21 : 25,
                                                          fontWeight:
                                                              FontWeight.w900,
                                                          letterSpacing: 1.6,
                                                          shadows: const [
                                                            Shadow(
                                                              color:
                                                                  Colors.black87,
                                                              offset:
                                                                  Offset(0, 2),
                                                              blurRadius: 3,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(height: 3),
                                                    const Text(
                                                      GameConstants.appTitleTh,
                                                      textAlign:
                                                          TextAlign.center,
                                                      style: TextStyle(
                                                        color:
                                                            GameColors.woodBrown,
                                                        fontSize: 13.5,
                                                        fontWeight:
                                                            FontWeight.w900,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 4),
                                                    // Ribbon + Golden Star Stamp Row
                                                    Wrap(
                                                      alignment:
                                                          WrapAlignment.center,
                                                      spacing: 6,
                                                      runSpacing: 4,
                                                      children: [
                                                        Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                            horizontal: 9,
                                                            vertical: 3,
                                                          ),
                                                          decoration:
                                                              BoxDecoration(
                                                            color: GameColors
                                                                .greenSoft,
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        16),
                                                            border: Border.all(
                                                              color: GameColors
                                                                  .greenPrimary,
                                                            ),
                                                          ),
                                                          child: const Text(
                                                            GameConstants
                                                                .appTagline,
                                                            style: TextStyle(
                                                              color: GameColors
                                                                  .greenPrimary,
                                                              fontSize: 9.8,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w900,
                                                              letterSpacing: 0.7,
                                                            ),
                                                          ),
                                                        ),
                                                        Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                            horizontal: 9,
                                                            vertical: 3,
                                                          ),
                                                          decoration:
                                                              BoxDecoration(
                                                            gradient:
                                                                const LinearGradient(
                                                              colors: [
                                                                Color(
                                                                    0xFFFFF8E1),
                                                                Color(
                                                                    0xFFFFECB3),
                                                              ],
                                                            ),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        16),
                                                            border: Border.all(
                                                              color: GameColors
                                                                  .yellowPrimary,
                                                              width: 1.5,
                                                            ),
                                                          ),
                                                          child: FittedBox(
                                                            fit: BoxFit.scaleDown,
                                                            child: Row(
                                                              mainAxisSize:
                                                                  MainAxisSize
                                                                      .min,
                                                              children: [
                                                                const Icon(
                                                                  Icons
                                                                      .star_rounded,
                                                                  color: GameColors
                                                                      .orangePrimary,
                                                                  size: 15,
                                                                ),
                                                                const SizedBox(
                                                                    width: 3),
                                                                Text(
                                                                  'ปลดล็อกด่าน ${progress.highestUnlockedLevel}/${GameConstants.totalLevels} • ดาว ${progress.totalStars}/${progress.maxPossibleStars}',
                                                                  style:
                                                                      const TextStyle(
                                                                    color: GameColors
                                                                        .textDark,
                                                                    fontSize:
                                                                        10.5,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w900,
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ),
                                                      ],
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
                                SizedBox(height: compact ? 6 : 9),
                                // Featured Large MINT Companion Card (Tap to chat!)
                                Expanded(
                                  flex: compact ? 8 : 9,
                                  child: Material(
                                    color: Colors.transparent,
                                    borderRadius: BorderRadius.circular(18),
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(18),
                                      onTap: _cycleMintGreeting,
                                      child: Container(
                                        width: double.infinity,
                                        padding: EdgeInsets.symmetric(
                                          horizontal: compact ? 8 : 11,
                                          vertical: compact ? 6 : 8,
                                        ),
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [
                                              Color(0xFF4A3127),
                                              Color(0xFF2D1C15),
                                            ],
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(18),
                                          border: Border.all(
                                            color: greeting.expression ==
                                                    CharacterExpression.pout
                                                ? GameColors.orangeLight
                                                : GameColors.cleanTeal,
                                            width: 2.2,
                                          ),
                                          boxShadow: const [
                                            BoxShadow(
                                              color: Colors.black38,
                                              offset: Offset(0, 4),
                                              blurRadius: 8,
                                            ),
                                          ],
                                        ),
                                        child: Row(
                                          children: [
                                            FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: MintPortrait(
                                                expression: greeting.expression,
                                                size: compact ? 74 : 92,
                                                showFrame: true,
                                              ),
                                            ),
                                            const SizedBox(width: 9),
                                            Expanded(
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 9,
                                                  vertical: 6,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: GameColors.creamCard,
                                                  borderRadius:
                                                      BorderRadius.circular(13),
                                                  border: Border.all(
                                                    color: GameColors.woodWarm,
                                                  ),
                                                ),
                                                child: SingleChildScrollView(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          Flexible(
                                                            child: Container(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .symmetric(
                                                                horizontal: 6,
                                                                vertical: 1,
                                                              ),
                                                              decoration:
                                                                  BoxDecoration(
                                                                color: GameColors
                                                                    .cleanTeal,
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            8),
                                                              ),
                                                              child: const Text(
                                                                CharacterData
                                                                    .characterNameTh,
                                                                maxLines: 1,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                                style:
                                                                    TextStyle(
                                                                  color: Colors
                                                                      .white,
                                                                  fontSize: 9.5,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w900,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                              width: 4),
                                                          const Flexible(
                                                            child: Align(
                                                              alignment: Alignment
                                                                  .centerRight,
                                                              child: Text(
                                                                'แตะคุย',
                                                                maxLines: 1,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                                style:
                                                                    TextStyle(
                                                                  color: GameColors
                                                                      .textMuted,
                                                                  fontSize: 9.2,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      const SizedBox(height: 3),
                                                      Text(
                                                        'มิ้น: ${greeting.textTh}',
                                                        maxLines:
                                                            compact ? 3 : 4,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: const TextStyle(
                                                          color: GameColors
                                                              .textDark,
                                                          fontSize: 11.2,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          height: 1.28,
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
                              ],
                            ),
                          ),
                          SizedBox(width: compact ? 10 : 14),
                          // RIGHT ACTION PANEL: Framed kitchen board with 3D Hero Start & menu buttons
                          Expanded(
                            flex: 5,
                            child: Container(
                              padding: EdgeInsets.all(compact ? 10 : 14),
                              decoration: BoxDecoration(
                                color: GameColors.creamCard
                                    .withValues(alpha: 0.90),
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: GameColors.woodBrown,
                                  width: 2.8,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black38,
                                    offset: Offset(0, 5),
                                    blurRadius: 10,
                                  ),
                                ],
                              ),
                              child: Center(
                                child: SingleChildScrollView(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      GameButton(
                                        label:
                                            'เริ่มเกม (ด่านที่ ${progress.highestUnlockedLevel})',
                                        icon: Icons.play_arrow_rounded,
                                        backgroundColor:
                                            GameColors.greenPrimary,
                                        isPrimaryHero: true,
                                        expand: true,
                                        onPressed: () => _startCurrentLevel(
                                          progress.highestUnlockedLevel,
                                        ),
                                      ),
                                      SizedBox(height: compact ? 8 : 10),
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
                                          const SizedBox(width: 8),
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
                                      SizedBox(height: compact ? 8 : 10),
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
                                          const SizedBox(width: 8),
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
                                      SizedBox(height: compact ? 8 : 10),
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
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: GameButton(
                                                label: 'ชมฉากจบอีกครั้ง',
                                                icon:
                                                    Icons.auto_awesome_rounded,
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

class _BrassRivet extends StatelessWidget {
  const _BrassRivet();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 9,
      height: 9,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFD7A86E),
        border: Border.all(color: GameColors.woodBrown, width: 1.4),
      ),
    );
  }
}
