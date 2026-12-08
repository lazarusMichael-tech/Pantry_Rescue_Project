import 'package:material_ui/material_ui.dart';

import '../data/character_data.dart';
import '../data/preservation_data.dart';
import '../services/audio_service.dart';
import '../utils/game_constants.dart';
import '../widgets/cartoon_visuals.dart';
import '../widgets/character/character_portrait.dart';
import '../widgets/shimmer_card.dart';

/// Landscape Split-View Encyclopedia featuring all 6 preservation methods,
/// the Food Spoilage Warning Guide, and the 4 Academic References from docs/03.
class EncyclopediaScreen extends StatefulWidget {
  const EncyclopediaScreen({super.key});

  @override
  State<EncyclopediaScreen> createState() => _EncyclopediaScreenState();
}

class _EncyclopediaScreenState extends State<EncyclopediaScreen> {
  // 0..5 = 6 methods, 6 = spoilage signs, 7 = academic references
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GameColors.creamBackground,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              color: GameColors.cleanTeal,
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {
                      AudioService.instance.playButtonClick();
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 6),
                  const Expanded(
                    child: Text(
                      'สารานุกรมการถนอมอาหารและความปลอดภัยทางอาหาร',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Split body with responsive rail width + shimmer light reflection
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final railWidth =
                      (constraints.maxWidth * 0.28).clamp(170.0, 235.0);
                  return Row(
                    children: [
                      // Left navigation rail
                      Material(
                        color: GameColors.creamCard,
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
                                    AudioService.instance.playButtonClick();
                                    setState(() => _selectedIndex = idx);
                                  },
                                );
                              }),
                              const Divider(height: 10),
                              _NavTopicTile(
                                title: 'สัญญาณอาหารเสื่อมสภาพ',
                                subtitle: 'Spoilage Checklist',
                                icon: Icons.warning_amber_rounded,
                                selected: _selectedIndex == 6,
                                accentColor: GameColors.dangerRed,
                                onTap: () {
                                  AudioService.instance.playButtonClick();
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
                                  AudioService.instance.playButtonClick();
                                  setState(() => _selectedIndex = 7);
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                      const VerticalDivider(
                          width: 1, color: GameColors.woodWarm),
                      // Right detail pane with MINT study guide + Shimmer light reflection
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _MintEncyclopediaStrip(topicIndex: _selectedIndex),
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
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: GameColors.greenSoft,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: GameColors.greenLight, width: 2),
                ),
                child: CartoonFoodIcon(visualKey: guide.visualKey, size: 54),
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
              color: GameColors.creamCard,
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
        color: selected
            ? accentColor.withValues(alpha: 0.14)
            : GameColors.creamCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: selected ? accentColor : Colors.transparent,
            width: 1.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          dense: true,
          visualDensity: VisualDensity.compact,
          onTap: onTap,
          leading: Icon(icon, color: selected ? accentColor : GameColors.textMuted),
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
        border: Border.all(color: accent, width: 1.5),
      ),
      child: Row(
        children: [
          MintPortrait(
            expression: remark.expression,
            size: 46,
            showFrame: false,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'มิ้น: ${remark.textTh}',
              style: const TextStyle(
                color: GameColors.textDark,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
