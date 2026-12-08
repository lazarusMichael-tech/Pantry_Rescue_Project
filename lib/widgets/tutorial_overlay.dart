import 'package:material_ui/material_ui.dart';

import '../data/character_data.dart';
import '../services/audio_service.dart';
import '../utils/game_constants.dart';
import 'character/character_portrait.dart';
import 'game_button.dart';

/// Interactive tutorial overlay explaining touch controls, the gameplay loop,
/// and mandatory food-safety inspection signs.
class TutorialOverlay extends StatefulWidget {
  const TutorialOverlay({
    super.key,
    required this.onClose,
  });

  final VoidCallback onClose;

  @override
  State<TutorialOverlay> createState() => _TutorialOverlayState();
}

class _TutorialOverlayState extends State<TutorialOverlay> {
  int _step = 0;

  static const List<Map<String, dynamic>> _slides = [
    {
      'title': '1. ลูปภารกิจครัวกู้ภัย (4 ขั้นตอนหลัก)',
      'icon': Icons.kitchen,
      'color': GameColors.greenPrimary,
      'body':
          'ในแต่ละด่านคุณจะได้:\n• เลือกวิธีถนอมอาหารที่เหมาะกับสถานการณ์\n• เตรียมวัตถุดิบ (ล้าง หั่น หรือคัดของเสียทิ้ง)\n• ทำมินิเกมแปรรูป / บรรจุภัณฑ์ / จัดคลัง FIFO\n• ตรวจคุณภาพ (Quality Check) ก่อนส่งมอบผู้ประสบภัย',
    },
    {
      'title': '2. การควบคุมแบบ Touch Screen',
      'icon': Icons.touch_app,
      'color': GameColors.orangePrimary,
      'body':
          '• แตะ (Tap): เลือกวิธีถนอมอาหาร เรียงลำดับขั้นตอน 1 → 2 → 3 หรือปัดไล่แมลงวัน\n• ลากและวาง (Drag & Drop): ลากวัตถุดิบในฉากครัวไปวางบนเขียงปลอดภัย หรือลากของเสียลงถังคัดทิ้ง\n• ปุ่มลัดด้านล่าง: กดเลือกได้สะดวกทุกขนาดหน้าจอ',
    },
    {
      'title': '3. กฎเหล็กความปลอดภัยทางอาหาร (Food Safety)',
      'icon': Icons.health_and_safety,
      'color': GameColors.dangerRed,
      'body':
          'ห้ามนำอาหารเหล่านี้ไปปรุงหรือแจกจ่ายเด็ดขาด:\n• มีเชื้อรา (จุดดำ เขียว หรือขาวมีเส้นใย)\n• สีเปลี่ยนผิดปกติ (ชมพู คล้ำ ดำ) หรือกลิ่นเหม็นเน่า\n• น้ำดองขุ่นเป็นเมือก หรือแยมแยกชั้นมีฟองก๊าซ\n• กระป๋องหรือถุงซีลบวมพอง (เสี่ยงเชื้อ Clostridium botulinum อันตรายถึงชีวิต)',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final slide = _slides[_step];
    final color = slide['color'] as Color;
    final isLast = _step == _slides.length - 1;
    final mintLine =
        CharacterData.tutorialRemarks[_step % CharacterData.tutorialRemarks.length];

    return Container(
      color: Colors.black.withValues(alpha: 0.65),
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 660, maxHeight: 340),
            child: Container(
              margin: const EdgeInsets.all(14),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: GameColors.creamCard,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: GameColors.woodBrown, width: 3),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: color.withValues(alpha: 0.16),
                        child: Icon(slide['icon'] as IconData, color: color),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          slide['title'] as String,
                          style: TextStyle(
                            color: color,
                            fontSize: 15.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: widget.onClose,
                        icon: const Icon(Icons.close, color: GameColors.textMuted),
                        tooltip: 'ปิดคู่มือ',
                      ),
                    ],
                  ),
                  const Divider(height: 12),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final showMintSide = constraints.maxWidth >= 460;
                        final bodyScroll = SingleChildScrollView(
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: Text(
                              slide['body'] as String,
                              style: const TextStyle(
                                color: GameColors.textDark,
                                fontSize: 13,
                                height: 1.42,
                              ),
                            ),
                          ),
                        );

                        if (!showMintSide) return bodyScroll;

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              width: 156,
                              margin: const EdgeInsets.only(right: 12),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: mintLine.isSafetyCritical
                                    ? GameColors.dangerSoft
                                    : GameColors.tealSoft,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: mintLine.isSafetyCritical
                                      ? GameColors.dangerRed
                                      : GameColors.cleanTeal,
                                  width: 1.5,
                                ),
                              ),
                              child: SingleChildScrollView(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    MintPortrait(
                                      expression: mintLine.expression,
                                      size: 72,
                                      isDangerTint: mintLine.isSafetyCritical,
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      mintLine.textTh,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: GameColors.textDark,
                                        fontSize: 10.8,
                                        fontWeight: FontWeight.w600,
                                        height: 1.3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Expanded(child: bodyScroll),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: List.generate(_slides.length, (i) {
                          return Container(
                            width: i == _step ? 22 : 8,
                            height: 8,
                            margin: const EdgeInsets.only(right: 6),
                            decoration: BoxDecoration(
                              color: i == _step
                                  ? color
                                  : GameColors.woodWarm,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        }),
                      ),
                      Row(
                        children: [
                          if (_step > 0) ...[
                            GameButton(
                              label: 'ย้อนกลับ',
                              compact: true,
                              backgroundColor: GameColors.woodLight,
                              onPressed: () {
                                AudioService.instance.playDialogueClick();
                                setState(() => _step--);
                              },
                            ),
                            const SizedBox(width: 8),
                          ],
                          GameButton(
                            label: isLast ? 'เข้าใจแล้ว เริ่มเลย!' : 'ถัดไป',
                            compact: true,
                            backgroundColor: color,
                            onPressed: () {
                              AudioService.instance.playDialogueClick();
                              if (isLast) {
                                widget.onClose();
                              } else {
                                setState(() => _step++);
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
