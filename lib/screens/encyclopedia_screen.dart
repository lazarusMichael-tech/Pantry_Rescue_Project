import 'package:material_ui/material_ui.dart';

import '../data/character_data.dart';
import '../data/preservation_data.dart';
import '../services/audio_service.dart';
import '../utils/game_constants.dart';
import '../widgets/cartoon_visuals.dart';
import '../widgets/character/character_portrait.dart';
import '../widgets/shimmer_card.dart';

/// Leather-bound Field Journal Split-View Encyclopedia featuring all 6
/// preservation methods, Food Spoilage Warning Guide, and 4 Academic References.
class EncyclopediaScreen extends StatefulWidget {
  const EncyclopediaScreen({super.key});

  @override
  State<EncyclopediaScreen> createState() => _EncyclopediaScreenState();
}

class _EncyclopediaScreenState extends State<EncyclopediaScreen> {
  // 0..5 = 6 methods, 6 = spoilage signs, 7 = academic references
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    AudioService.instance.playBgm(BgmTrack.menu);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6EDD9),
      body: SafeArea(
        child: Column(
          children: [
            // Stitched Leather Field-Journal Spine Header
            Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF5D4037), Color(0xFF3E2723)],
                ),
                border: Border(
                  bottom: BorderSide(color: Color(0xFFD7A86E), width: 2.2),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {
                      AudioService.instance.playButtonClick();
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.menu_book_rounded,
                    color: GameColors.yellowLight,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'สมุดบันทึกสารานุกรมการถนอมอาหารและความปลอดภัยทางอาหาร',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Split book layout: tabbed parchment bookmarks left, cream notebook paper right
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final railWidth =
                      (constraints.maxWidth * 0.28).clamp(170.0, 238.0);
                  return Row(
                    children: [
                      // Left parchment bookmark rail
                      Material(
                        color: const Color(0xFFF2E4C9),
                        child: SizedBox(
                          width: railWidth,
                          child: ListView(
                            padding: const EdgeInsets.all(8),
                            children: [
                              ...PreservationData.guides
                                  .asMap()
                                  .entries
                                  .map((entry) {
                                final idx = entry.key;
                                final guide = entry.value;
                                final selected = _selectedIndex == idx;
                                return _NavTopicTile(
                                  title: '${guide.number}. ${guide.titleTh}',
                                  subtitle: guide.titleEn,
                                  icon: Icons.eco_rounded,
                                  selected: selected,
                                  accentColor: GameColors.greenPrimary,
                                  onTap: () {
                                    AudioService.instance.playPageOrLabel();
                                    setState(() => _selectedIndex = idx);
                                  },
                                );
                              }),
                              const Divider(height: 10, color: Color(0xFFC5B191)),
                              _NavTopicTile(
                                title: 'สัญญาณอาหารเสื่อมสภาพ',
                                subtitle: 'Spoilage Checklist',
                                icon: Icons.warning_amber_rounded,
                                selected: _selectedIndex == 6,
                                accentColor: GameColors.dangerRed,
                                onTap: () {
                                  AudioService.instance.playPageOrLabel();
                                  setState(() => _selectedIndex = 6);
                                },
                              ),
                              _NavTopicTile(
                                title: 'แหล่งอ้างอิงมาตรฐาน',
                                subtitle: '4 หน่วยงานวิชาการ',
                                icon: Icons.school_rounded,
                                selected: _selectedIndex == 7,
                                accentColor: GameColors.orangePrimary,
                                onTap: () {
                                  AudioService.instance.playPageOrLabel();
                                  setState(() => _selectedIndex = 7);
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Stitched center book-spine divider
                      Container(
                        width: 4,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Color(0xFFBCAAA4),
                              Color(0xFF8D6E63),
                              Color(0xFFD7CCC8),
                            ],
                          ),
                        ),
                      ),
                      // Right eye-friendly notebook page
                      Expanded(
                        child: Container(
                          color: const Color(0xFFFFFDF5),
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _MintEncyclopediaStrip(
                                  topicIndex: _selectedIndex,
                                ),
                                const SizedBox(height: 10),
                                ShimmerCard(
                                  triggerKey: _selectedIndex,
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 240),
                                    child: KeyedSubtree(
                                      key: ValueKey<int>(_selectedIndex),
                                      child: _buildDetailContent(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailContent() {
    if (_selectedIndex < PreservationData.guides.length) {
      final guide = PreservationData.guides[_selectedIndex];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E7),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: GameColors.woodLight, width: 2.2),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      offset: Offset(0, 3),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: CartoonFoodIcon(visualKey: guide.visualKey, size: 62),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${guide.number}. ${guide.titleTh} (${guide.titleEn})',
                      style: const TextStyle(
                        color: GameColors.textDark,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: guide.examples
                          .map(
                            (ex) => Chip(
                              label: Text(
                                ex,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              backgroundColor: GameColors.yellowSoft,
                              side: const BorderSide(
                                color: GameColors.yellowPrimary,
                              ),
                              visualDensity: VisualDensity.compact,
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _InfoCard(
            title: 'หลักการทางวิทยาศาสตร์',
            icon: Icons.science_rounded,
            color: GameColors.cleanTeal,
            backgroundColor: GameColors.tealSoft,
            body: guide.scientificPrinciple,
          ),
          const SizedBox(height: 10),
          _InfoCard(
            title: 'ข้อควรระวังและสัญญาณอาหารเสื่อมสภาพ',
            icon: Icons.report_problem_rounded,
            color: GameColors.dangerRed,
            backgroundColor: GameColors.dangerSoft,
            body: guide.precautionsAndSpoilage,
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBF0),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: GameColors.woodWarm, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'แนวทางปฏิบัติที่ปลอดภัย',
                  style: TextStyle(
                    color: GameColors.greenPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                ...guide.safeTips.map(
                  (tip) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          color: GameColors.greenLight,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            tip,
                            style: const TextStyle(
                              color: GameColors.textDark,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    if (_selectedIndex == 6) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'คู่มือสังเกตอาหารเสื่อมสภาพ (Quality Check)',
            style: TextStyle(
              color: GameColors.dangerRed,
              fontSize: 19,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'อาหารที่ผ่านการถนอมอาหารแล้วก็ยังเสื่อมสภาพได้ หากพบสัญญาณเหล่านี้ต้องคัดทิ้งทันที ห้ามชิมหรือแจกจ่ายเด็ดขาด:',
            style: TextStyle(color: GameColors.textDark, fontSize: 13),
          ),
          const SizedBox(height: 12),
          ...PreservationData.spoilageWarningChecklist.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _InfoCard(
                title: item['title'] ?? '',
                icon: Icons.dangerous_rounded,
                color: GameColors.dangerRed,
                backgroundColor: GameColors.dangerSoft,
                body: item['detail'] ?? '',
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'แหล่งอ้างอิงมาตรฐานทางวิชาการ',
          style: TextStyle(
            color: GameColors.orangePrimary,
            fontSize: 19,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 10),
        ...PreservationData.references.map(
          (ref) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _InfoCard(
              title: ref.organization,
              icon: Icons.verified_rounded,
              color: GameColors.greenPrimary,
              backgroundColor: GameColors.greenSoft,
              body: ref.details,
            ),
          ),
        ),
      ],
    );
  }
}

class _NavTopicTile extends StatelessWidget {
  const _NavTopicTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.accentColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Material(
        color: selected ? const Color(0xFFFFFDF5) : const Color(0xFFFAF0DA),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: selected ? accentColor : const Color(0xFFD7C4A4),
            width: selected ? 2.0 : 1.2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          dense: true,
          visualDensity: VisualDensity.compact,
          onTap: onTap,
          leading:
              Icon(icon, color: selected ? accentColor : GameColors.textMuted),
          title: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: selected ? accentColor : GameColors.textDark,
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10.5, color: GameColors.textMuted),
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.backgroundColor,
    required this.body,
  });

  final String title;
  final IconData icon;
  final Color color;
  final Color backgroundColor;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 19),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: const TextStyle(
              color: GameColors.textDark,
              fontSize: 13.5,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _MintEncyclopediaStrip extends StatelessWidget {
  const _MintEncyclopediaStrip({required this.topicIndex});

  final int topicIndex;

  @override
  Widget build(BuildContext context) {
    final remark = CharacterData.encyclopediaRemark(topicIndex);
    final danger = remark.isSafetyCritical;
    final accent = danger ? GameColors.dangerRed : GameColors.cleanTeal;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: danger ? GameColors.dangerSoft : GameColors.tealSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent, width: 1.6),
      ),
      child: Row(
        children: [
          MintPortrait(
            expression: remark.expression,
            size: 58,
            showFrame: false,
            isDangerTint: danger,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'มิ้น: ${remark.textTh}',
              style: const TextStyle(
                color: GameColors.textDark,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                height: 1.32,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
