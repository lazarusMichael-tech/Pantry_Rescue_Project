import '../models/ending.dart';
import '../models/level.dart';
import '../game/components/character/character_expression.dart';

/// Complete Thai dialogue & expression script for guide character **MINT (มิ้น)**.
/// Voice: Deadpan yet friendly, direct, scientific when warning about food safety,
/// with dry humor and clear mobile-friendly phrasing.
class CharacterData {
  CharacterData._();

  static const String characterNameTh = 'มิ้น (MINT)';
  static const String characterRoleTh = 'ผู้ช่วยประจำครัวกู้ภัย';

  static const List<CharacterDialogueLine> mainMenuGreetings = [
    CharacterDialogueLine(
      textTh: 'สวัสดี... ฉันชื่อมิ้น วันนี้ครัวกู้ภัยก็มีงานถนอมอาหารรออยู่เพียบเลยนะ',
      expression: CharacterExpression.normal,
      mode: DialogueMode.auto,
    ),
    CharacterDialogueLine(
      textTh: 'ถ้าไม่แน่ใจเรื่องเชื้อราหรือวิธีถนอม ลองเปิดสารานุกรมอ่านก่อนก็ได้นะ ฉันไม่หวงหรอก',
      expression: CharacterExpression.talking,
      mode: DialogueMode.auto,
    ),
    CharacterDialogueLine(
      textTh: 'พร้อมเมื่อไรก็กดเริ่มภารกิจได้เลย... ฉันจะคอยดูอยู่ข้างๆ เอง',
      expression: CharacterExpression.normal,
      mode: DialogueMode.auto,
    ),
  ];

  static CharacterDialogueLine levelSelectionTipFor(
    int highestUnlockedLevel, {
    int? tappedLockedLevel,
  }) {
    if (tappedLockedLevel != null) {
      return CharacterDialogueLine(
        textTh:
            'ด่าน $tappedLockedLevel ยังล็อกอยู่นะ... ผ่านด่าน ${tappedLockedLevel - 1} ให้เรียบร้อยก่อน ฉันยังไม่รีบไปไหนหรอก',
        expression: CharacterExpression.pout,
        mode: DialogueMode.auto,
      );
    }

    final guide = levelIntroLines(highestUnlockedLevel).first;
    return CharacterDialogueLine(
      textTh: 'ภารกิจถัดไป ด่าน $highestUnlockedLevel: ${guide.textTh}',
      expression: CharacterExpression.talking,
      mode: DialogueMode.auto,
    );
  }

  static const List<CharacterDialogueLine> tutorialRemarks = [
    CharacterDialogueLine(
      textTh: 'ทุกด่านมี 4 ขั้นตอนหลัก เริ่มจากเลือกวิธี เตรียมวัตถุดิบ ทำมินิเกม แล้วปิดท้ายด้วย Quality Check เสมอนะ',
      expression: CharacterExpression.talking,
      mode: DialogueMode.tap,
    ),
    CharacterDialogueLine(
      textTh: 'บนฉากเกมให้แตะหรือลากวัตถุดิบตรงๆ ได้เลย ไม่ต้องเกรงใจ... แต่อย่าทำของดีหล่นลงถังขยะล่ะ',
      expression: CharacterExpression.talking,
      mode: DialogueMode.tap,
    ),
    CharacterDialogueLine(
      textTh: 'เดี๋ยวก่อน จำไว้ให้ขึ้นใจเลยนะ ถ้าเจอรา สีชมพู-ดำ น้ำขุ่น หรือภาชนะบวมพอง ห้ามชิมและคัดทิ้งทันที',
      expression: CharacterExpression.worried,
      mode: DialogueMode.tap,
      isSafetyCritical: true,
    ),
  ];

  /// First-play Tap Dialogue introduction lines for every one of the 10 levels.
  static List<CharacterDialogueLine> levelIntroLines(int levelNumber) {
    switch (levelNumber) {
      case 1:
        return const [
          CharacterDialogueLine(
            textTh: 'ยินดีต้อนรับสู่ครัวกู้ภัย! เรามาเรียนรู้วิธีเก็บรักษาอาหารไปด้วยกันนะ',
            expression: CharacterExpression.normal,
            mode: DialogueMode.tap,
          ),
          CharacterDialogueLine(
            textTh: 'จำง่ายๆ คือเริ่มจากล้างสะอาด คัดของเสียทิ้ง แล้วเลือกวิธีถนอมให้เหมาะกับอาหาร',
            expression: CharacterExpression.talking,
            mode: DialogueMode.tap,
          ),
        ];
      case 2:
        return const [
          CharacterDialogueLine(
            textTh: 'การอบแห้งช่วยลดความชื้นในอาหาร ทำให้เก็บรักษาได้นานขึ้น',
            expression: CharacterExpression.talking,
            mode: DialogueMode.tap,
          ),
          CharacterDialogueLine(
            textTh: 'คุมไฟให้อยู่ในโซนสีเขียวนะ ถ้าไฟแรงเกิน ผิวไหม้แต่ข้างในยังแฉะ เดี๋ยวราจะถามหา',
            expression: CharacterExpression.talking,
            mode: DialogueMode.tap,
          ),
        ];
      case 3:
        return const [
          CharacterDialogueLine(
            textTh: 'อย่าลืมป้องกันฝุ่นและแมลงด้วยนะ ความสะอาดสำคัญมาก',
            expression: CharacterExpression.talking,
            mode: DialogueMode.tap,
          ),
          CharacterDialogueLine(
            textTh: 'แตะม้วนมุ้งทางซ้ายเพื่อกางก่อน แล้วค่อยไล่แมลงวันกับพลิกอาหารบนตะแกรงนะ',
            expression: CharacterExpression.talking,
            mode: DialogueMode.tap,
          ),
        ];
      case 4:
        return const [
          CharacterDialogueLine(
            textTh: 'เดี๋ยวก่อนนะ เราต้องเลือกภาชนะที่สะอาดและเหมาะสมก่อน',
            expression: CharacterExpression.talking,
            mode: DialogueMode.tap,
          ),
          CharacterDialogueLine(
            textTh: 'ลวกโหลแก้วให้สะอาดแล้วเติมน้ำดองให้ท่วมผักมิดชิดทุกชิ้น อย่าปล่อยลอยสัมผัสอากาศเด็ดขาด',
            expression: CharacterExpression.worried,
            mode: DialogueMode.tap,
            isSafetyCritical: true,
          ),
        ];
      case 5:
        return const [
          CharacterDialogueLine(
            textTh: 'จุลินทรีย์บางชนิดมีประโยชน์ต่อกระบวนการหมักอาหารด้วยนะ',
            expression: CharacterExpression.talking,
            mode: DialogueMode.tap,
          ),
          CharacterDialogueLine(
            textTh: 'แต่ต้องรักษาความสะอาดเข้มงวด ไม่งั้นเชื้อก่อโรคจะแอบเข้ามาแทนที่ได้',
            expression: CharacterExpression.worried,
            mode: DialogueMode.tap,
          ),
        ];
      case 6:
        return const [
          CharacterDialogueLine(
            textTh: 'วัตถุดิบที่เหลืออยู่บางชนิดยังนำมาแปรรูปเพิ่มมูลค่าได้',
            expression: CharacterExpression.talking,
            mode: DialogueMode.tap,
          ),
          CharacterDialogueLine(
            textTh: 'ผลไม้สุกงอมยังไม่เสียเอามากวนได้... แต่ผลที่ขึ้นราดำต้องคัดทิ้งทันที อย่าเสียดายนะ',
            expression: CharacterExpression.talking,
            mode: DialogueMode.tap,
          ),
        ];
      case 7:
        return const [
          CharacterDialogueLine(
            textTh: 'อาหารที่ดีต้องมีบรรจุภัณฑ์เหมาะสมและฉลากชัดเจนด้วยนะ',
            expression: CharacterExpression.talking,
            mode: DialogueMode.tap,
          ),
          CharacterDialogueLine(
            textTh: 'ลากอาหารใส่ภาชนะแล้วแปะป้ายชื่อกับวันผลิตให้ครบโดยห้ามวางทับกัน... และระวังกระป๋องบวมด้วยล่ะ',
            expression: CharacterExpression.worried,
            mode: DialogueMode.tap,
            isSafetyCritical: true,
          ),
        ];
      case 8:
        return const [
          CharacterDialogueLine(
            textTh: 'ของที่เข้าคลังก่อนควรถูกนำออกไปใช้ก่อนนะ',
            expression: CharacterExpression.talking,
            mode: DialogueMode.tap,
          ),
          CharacterDialogueLine(
            textTh: 'เรียงตามหลัก FIFO จากวันผลิตเก่าสุดไปใหม่สุด จะได้ไม่มีเสบียงหมดอายุค้างคลัง',
            expression: CharacterExpression.normal,
            mode: DialogueMode.tap,
          ),
        ];
      case 9:
        return const [
          CharacterDialogueLine(
            textTh: 'เสบียงของเรามีจำกัด ต้องวางแผนให้ดีเพื่อช่วยทุกคนให้ได้',
            expression: CharacterExpression.worried,
            mode: DialogueMode.tap,
          ),
          CharacterDialogueLine(
            textTh: 'พื้นที่ประสบภัยไม่มีตู้เย็น เพราะฉะนั้นเสบียงทุกชิ้นต้องปิดผนึกทนทานและปลอดภัย 100%',
            expression: CharacterExpression.talking,
            mode: DialogueMode.tap,
            isSafetyCritical: true,
          ),
        ];
      default:
        return const [
          CharacterDialogueLine(
            textTh: 'เรามาถึงภารกิจสุดท้ายแล้ว มาช่วยกันสร้างความมั่นคงทางอาหารให้ชุมชนกันเถอะ!',
            expression: CharacterExpression.normal,
            mode: DialogueMode.tap,
          ),
          CharacterDialogueLine(
            textTh: 'ใช้ความรู้ทั้ง 6 วิธีถนอมอาหาร หลัก FIFO และความปลอดภัยอาหารให้ครบทั้ง 4 มิตินะ',
            expression: CharacterExpression.talking,
            mode: DialogueMode.tap,
          ),
        ];
    }
  }

  /// Concise non-blocking Auto Dialogue when replaying a previously seen level.
  static CharacterDialogueLine levelReplayGreeting(int levelNumber) {
    return CharacterDialogueLine(
      textTh: 'กลับมาด่าน $levelNumber อีกครั้งสินะ... รอบนี้ฉันข้ามคำอธิบายยาวๆ ให้แล้ว ลุยได้เลย',
      expression: CharacterExpression.normal,
      mode: DialogueMode.auto,
      autoDuration: const Duration(milliseconds: 3600),
    );
  }

  /// Contextual help when the player recalls MINT during gameplay.
  static CharacterDialogueLine phaseGuidanceLine(
    int levelNumber,
    GameplayPhase phase,
  ) {
    switch (phase) {
      case GameplayPhase.methodChoice:
        return levelIntroLines(levelNumber).last;
      case GameplayPhase.preparation:
        return const CharacterDialogueLine(
          textTh: 'แตะดูลักษณะอาหารบนถาดก่อนก็ได้นะ ถ้าดีลากไปเขียงซ้าย ถ้ามีราหรือกลิ่นเน่าลากทิ้งถังขวาเลย',
          expression: CharacterExpression.talking,
          mode: DialogueMode.tap,
        );
      case GameplayPhase.minigame:
        return levelIntroLines(levelNumber).last;
      case GameplayPhase.qualityCheck:
        return const CharacterDialogueLine(
          textTh: 'เดี๋ยวก่อน อาหารชิ้นนี้มีสัญญาณผิดปกติ อย่านำไปใช้เป็นเสบียงนะ — ดูให้ชัวร์ก่อนลากเข้าถาดหรือถังขยะล่ะ',
          expression: CharacterExpression.worried,
          mode: DialogueMode.tap,
          isSafetyCritical: true,
        );
      case GameplayPhase.completed:
      case GameplayPhase.failed:
        return const CharacterDialogueLine(
          textTh: 'สรุปผลภารกิจกันเลยนะ',
          expression: CharacterExpression.normal,
          mode: DialogueMode.auto,
        );
    }
  }

  static const List<String> _correctMessages = [
    'อืม... ถูกต้อง เก่งกว่าที่คิดนะ',
    'ดีมาก ทำตามขั้นตอนได้แม่นยำเลย',
    'ใช่เลย แบบนี้ปลอดภัยต่อผู้ประสบภัยแน่นอน',
  ];

  static const List<String> _wrongMessages = [
    'ยังไม่ถูกนะ ลองสังเกตอีกครั้งก็ได้ ฉันยังไม่รีบกลับบ้านหรอก',
    'ช้าลงอีกนิดแล้วอ่านสังเกตดีๆ ก่อนตัดสินใจนะ',
    'อันนั้นยังไม่ใช่นะ ลองคิดถึงหลักความปลอดภัยอาหารดูอีกที',
  ];

  static CharacterDialogueLine correctReaction(int index, {String? customDetail}) {
    final text = _correctMessages[index % _correctMessages.length];
    return CharacterDialogueLine(
      textTh: text,
      expression: CharacterExpression.normal,
      mode: DialogueMode.auto,
      autoDuration: const Duration(milliseconds: 3400),
    );
  }

  static CharacterDialogueLine wrongReaction(int index, {String? detail}) {
    final base = _wrongMessages[index % _wrongMessages.length];
    final text = (detail != null && detail.isNotEmpty) ? '$base ($detail)' : base;
    return CharacterDialogueLine(
      textTh: text,
      expression: CharacterExpression.pout,
      mode: DialogueMode.auto,
      autoDuration: const Duration(milliseconds: 4800),
    );
  }

  static CharacterDialogueLine safetyWarningLine({String? detail}) {
    final text = (detail != null && detail.isNotEmpty)
        ? 'เดี๋ยวก่อน อาหารชิ้นนี้มีสัญญาณผิดปกติ อย่านำไปใช้เป็นเสบียงนะ — $detail'
        : 'เดี๋ยวก่อน อาหารชิ้นนี้มีสัญญาณผิดปกติ อย่านำไปใช้เป็นเสบียงนะ';
    return CharacterDialogueLine(
      textTh: text,
      expression: CharacterExpression.worried,
      mode: DialogueMode.auto,
      autoDuration: const Duration(milliseconds: 5200),
      isSafetyCritical: true,
    );
  }

  static CharacterDialogueLine resultLine(LevelResult result) {
    if (result.passed) {
      if (result.stars == 3) {
        return const CharacterDialogueLine(
          textTh: 'ภารกิจสำเร็จ... วันนี้เราทำงานได้ดีเลยนะ ได้ตั้ง 3 ดาวแน่ะ',
          expression: CharacterExpression.normal,
          mode: DialogueMode.auto,
        );
      }
      return const CharacterDialogueLine(
        textTh: 'ภารกิจสำเร็จ... วันนี้เราทำงานได้ดีเลยนะ ถ้าอยากเก็บ 3 ดาวค่อยมาแก้มือก็ได้',
        expression: CharacterExpression.talking,
        mode: DialogueMode.auto,
      );
    }
    return CharacterDialogueLine(
      textTh: result.failureReasonTh ??
          'ยังไม่ผ่านนะ... ลองดูจุดที่พลาดแล้วกลับไปแก้มือกันใหม่',
      expression: CharacterExpression.pout,
      mode: DialogueMode.auto,
    );
  }

  static CharacterDialogueLine gameOverEncouragement(GameOverReason reason) {
    switch (reason) {
      case GameOverReason.qualityCheckFailed:
        return const CharacterDialogueLine(
          textTh: 'ความสะอาดและความปลอดภัยพลาดไม่ได้เลยนะ... รอบหน้าเราต้องตรวจ Quality Check ให้เข้มกว่าเดิม',
          expression: CharacterExpression.worried,
          mode: DialogueMode.auto,
          isSafetyCritical: true,
        );
      case GameOverReason.preservationFailed:
        return const CharacterDialogueLine(
          textTh: 'กระบวนการถนอมอาหารยังมีจุดพลาดอยู่... ค่อยๆ คุมความร้อน ความสะอาด และลำดับใหม่นะ',
          expression: CharacterExpression.worried,
          mode: DialogueMode.auto,
        );
      case GameOverReason.packagingOrStorageFailed:
        return const CharacterDialogueLine(
          textTh: 'การบรรจุ ฉลาก และการหมุนเวียน FIFO สำคัญพอๆ กับการปรุงเลยนะ กลับไปจัดระเบียบกันใหม่เถอะ',
          expression: CharacterExpression.worried,
          mode: DialogueMode.auto,
        );
    }
  }

  static CharacterDialogueLine encyclopediaRemark(int topicIndex) {
    switch (topicIndex) {
      case 0:
        return const CharacterDialogueLine(
          textTh: 'หัวใจของการอบแห้งคือลดค่า aw ด้วยความร้อนสม่ำเสมอ เพื่อไม่ให้จุลินทรีย์เติบโต',
          expression: CharacterExpression.talking,
          mode: DialogueMode.auto,
        );
      case 1:
        return const CharacterDialogueLine(
          textTh: 'ตากแดดกลางแจ้งอย่าลืมยกตะแกรงสูงและกางมุ้งกันฝุ่นกับแมลงวันด้วยล่ะ',
          expression: CharacterExpression.talking,
          mode: DialogueMode.auto,
        );
      case 2:
        return const CharacterDialogueLine(
          textTh: 'การดองต้องให้เกลือ/กรดทำงาน และน้ำดองต้องท่วมวัตถุดิบมิดชิดเสมอ',
          expression: CharacterExpression.talking,
          mode: DialogueMode.auto,
        );
      case 3:
        return const CharacterDialogueLine(
          textTh: 'การหมักที่ดีต้องเลี้ยงจุลินทรีย์ที่มีประโยชน์ในภาชนะสะอาดปลอดเชื้อนะ',
          expression: CharacterExpression.talking,
          mode: DialogueMode.auto,
        );
      case 4:
        return const CharacterDialogueLine(
          textTh: 'แปรรูปผลไม้สุกงอมช่วยลด Food Loss ได้ดี แต่อย่าเผลอเอาผลมีราลงหม้อเชียว',
          expression: CharacterExpression.talking,
          mode: DialogueMode.auto,
        );
      case 5:
        return const CharacterDialogueLine(
          textTh: 'บรรจุปิดสนิท ติดฉลากวันผลิตให้ชัด และหมุนเวียนเสบียงแบบ FIFO เสมอ',
          expression: CharacterExpression.talking,
          mode: DialogueMode.auto,
        );
      case 6:
        return const CharacterDialogueLine(
          textTh: 'หน้านี้สำคัญมาก... ถ้าเจอรา น้ำดองเป็นเมือก สีชมพู-ดำ หรือกระป๋องบวม ต้องทิ้งทันทีห้ามชิม',
          expression: CharacterExpression.worried,
          mode: DialogueMode.auto,
          isSafetyCritical: true,
        );
      default:
        return const CharacterDialogueLine(
          textTh: 'ข้อมูลในเกมนี้อ้างอิงตามหลักสูตรและหน่วยงานมาตรฐานด้านอาหารทั้ง 4 แห่งนี้เลย',
          expression: CharacterExpression.normal,
          mode: DialogueMode.auto,
        );
    }
  }

  static CharacterDialogueLine endingRemark(EndingTier tier) {
    switch (tier) {
      case EndingTier.trueGolden:
        return const CharacterDialogueLine(
          textTh: 'ทำได้สมบูรณ์แบบจริงๆ... ฉันรู้อยู่แล้วว่าเธอพึ่งพาได้',
          expression: CharacterExpression.normal,
          mode: DialogueMode.auto,
        );
      case EndingTier.good:
        return const CharacterDialogueLine(
          textTh: 'ผ่านครบทุกด่านแล้วนะ ถือว่าเก่งมาก... ถ้าว่างลองกลับไปเก็บ 3 ดาวให้ครบดูสิ',
          expression: CharacterExpression.talking,
          mode: DialogueMode.auto,
        );
      case EndingTier.normal:
        return const CharacterDialogueLine(
          textTh: 'รอดมาจนจบภารกิจได้ก็ดีแล้วล่ะ... รอบหน้าลองลดความผิดพลาดแล้วมาเก็บดาวเพิ่มกันนะ',
          expression: CharacterExpression.pout,
          mode: DialogueMode.auto,
        );
    }
  }
}
