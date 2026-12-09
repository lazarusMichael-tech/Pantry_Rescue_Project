import '../game/components/character/character_expression.dart';
import '../models/ending.dart';
import '../models/level.dart';

/// Complete Thai dialogue & expression script for guide character **MINT (มิ้น)**.
/// Personality: Tsundere-Sincere — sharp-tongued & proud on the outside,
/// deeply caring toward the player & disaster survivors, weaving memorable
/// food-science facts into every remark.
class CharacterData {
  CharacterData._();

  static const String characterNameTh = 'มิ้น (MINT)';
  static const String characterRoleTh = 'ผู้ช่วยประจำครัวกู้ภัย';

  static const List<CharacterDialogueLine> mainMenuGreetings = [
    CharacterDialogueLine(
      textTh:
          'อ้าว กลับมาแล้วเหรอ... มะ ไม่ได้ยืนรอนายอยู่หน้าครัวสักหน่อยนะ! แค่วัตถุดิบล็อตใหม่มันเพิ่งมาส่ง รีบมาช่วยกันจัดการก่อนมันจะเน่าเสียสิ!',
      expression: CharacterExpression.pout,
      mode: DialogueMode.auto,
    ),
    CharacterDialogueLine(
      textTh:
          'ถ้ายังไม่แม่นเรื่องค่า aw หรือวิธีสังเกตกระป๋องบวม ก็เปิดสารานุกรมอ่านซะก่อนสิ... ฉันอุตส่าห์จดไว้ให้เป็นระเบียบ ไม่อยากเห็นนายไปทำพลาดหน้าเตาน่ะ!',
      expression: CharacterExpression.talking,
      mode: DialogueMode.auto,
    ),
    CharacterDialogueLine(
      textTh:
          'เช็ดมือ ล้างอุปกรณ์ให้สะอาด แล้วค่อยกดเริ่มภารกิจล่ะ... กะ ก็ฉันไม่อยากเสียเวลามานั่งคัดของเสียทิ้งคนเดียวนี่นา!',
      expression: CharacterExpression.normal,
      mode: DialogueMode.auto,
    ),
    CharacterDialogueLine(
      textTh:
          'เหอะ จ้องหน้าฉันอยู่ได้... มีอะไรติดหมวกฉันเหรอ? รีบไปช่วยชุมชนกู้ภัยเสบียงได้แล้ว ฉันจะคอยคุมงานอยู่ข้างๆ เอง!',
      expression: CharacterExpression.pout,
      mode: DialogueMode.auto,
    ),
    CharacterDialogueLine(
      textTh:
          'อาหารที่เก็บรอดวันนี้ คือมื้อรอดชีวิตของชาวบ้านพรุ่งนี้นะ... นายเองก็ตั้งใจเข้าล่ะ เดี๋ยวฉันช่วยดูให้ไม่พลาดหรอก!',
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
            'เฮ้! ด่าน $tappedLockedLevel ยังล็อกอยู่นะเจ้าบื้อ... ผ่านด่าน ${tappedLockedLevel - 1} ให้เรียบร้อยก่อนสิ พื้นฐานยังไม่แน่นจะข้ามขั้นได้ไงเล่า!',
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
      textTh:
          'ฟังให้ดีนะ ฉันจะอธิบายแค่รอบเดียว... ทุกด่านมี 4 ขั้นตอน: เลือกวิธีถนอม -> คัดแยกเตรียมของ -> มินิเกม -> ปิดด้วย Quality Check ห้ามลักไก่เด็ดขาด!',
      expression: CharacterExpression.talking,
      mode: DialogueMode.tap,
    ),
    CharacterDialogueLine(
      textTh:
          'บนฉากเกมลากวัตถุดิบส่งเข้าเขียงซ้ายหรือถังทิ้งขวาได้เลย... อย่าซุ่มซ่ามทำของดีหล่นลงถังขยะล่ะ เสียดายของแย่!',
      expression: CharacterExpression.pout,
      mode: DialogueMode.tap,
    ),
    CharacterDialogueLine(
      textTh:
          'สำคัญที่สุด! ถ้าเจอเชื้อรา จุดดำ กลิ่นบูด น้ำขุ่นเป็นเมือก หรือกระป๋องบวมพอง ห้ามชิมและโยนทิ้งทันที ถ้านายท้องเสียขึ้นมาใครจะช่วยฉันดูแลครัวล่ะ!',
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
            textTh:
                'อะแฮ่ม! ยินดีต้อนรับสู่ครัวกู้ภัย... แค่ลดความชื้นและยับยั้งจุลินทรีย์ให้ถูกวิธี ฉันเชื่อว่านายพอไหวนะ!',
            expression: CharacterExpression.pout,
            mode: DialogueMode.tap,
          ),
          CharacterDialogueLine(
            textTh:
                'จำกฎเหล็กไว้: ล้างสะอาด คัดของเสียมีราออกก่อน แล้วค่อยเรียงขั้นตอนถนอมอาหาร อย่าปล่อยเชื้อราปะปนเด็ดขาดนะ!',
            expression: CharacterExpression.talking,
            mode: DialogueMode.tap,
          ),
        ];
      case 2:
        return const [
          CharacterDialogueLine(
            textTh:
                'ด่านนี้อบแห้งเพื่อลดค่ากิจกรรมของน้ำ (aw) ให้ต่ำกว่าจุดที่เชื้อราและแบคทีเรียโตได้... ตั้งใจฟังหน่อยล่ะ!',
            expression: CharacterExpression.talking,
            mode: DialogueMode.tap,
          ),
          CharacterDialogueLine(
            textTh:
                'คุมเข็มความร้อนให้อยู่ในโซนสีเขียว! ถ้าเร่งไฟแรงเกิน ผิวด้านนอกจะแข็งไหม้กักความชื้นไว้ข้างใน (Case Hardening) แล้วมันจะเน่าจากข้างใน!',
            expression: CharacterExpression.pout,
            mode: DialogueMode.tap,
          ),
        ];
      case 3:
        return const [
          CharacterDialogueLine(
            textTh:
                'ตากแดดกลางแจ้งมันดีตรงประหยัดพลังงานก็จริง... แต่อย่ามักง่ายปล่อยฝุ่นกับแมลงวันมาตอมเสบียงเชียวนะ!',
            expression: CharacterExpression.pout,
            mode: DialogueMode.tap,
          ),
          CharacterDialogueLine(
            textTh:
                'แตะม้วนมุ้งทางซ้ายกางคลุมตะแกรงก่อน แล้วไล่ตบแมลงวันให้หมด พลิกอาหารให้โดนแดดทั่วถึง จุลินทรีย์จะได้ไม่รอด!',
            expression: CharacterExpression.talking,
            mode: DialogueMode.tap,
          ),
        ];
      case 4:
        return const [
          CharacterDialogueLine(
            textTh:
                'การดองต้องอาศัยกรดและแรงดันออสโมซิสดึงน้ำออกจากจุลินทรีย์ร้าย... แต่ถ้าขวดโหลสกปรกก็จบเห่เหมือนกัน!',
            expression: CharacterExpression.talking,
            mode: DialogueMode.tap,
          ),
          CharacterDialogueLine(
            textTh:
                'ลวกโหลแก้วด้วยน้ำร้อนฆ่าเชื้อก่อน แล้วเติมน้ำดองให้ท่วมผักมิดชิดทุกชิ้น อย่าปล่อยให้ลอยสัมผัสอากาศจนขึ้นราเด็ดขาด!',
            expression: CharacterExpression.worried,
            mode: DialogueMode.tap,
            isSafetyCritical: true,
          ),
        ];
      case 5:
        return const [
          CharacterDialogueLine(
            textTh:
                'เห็นจุลินทรีย์แล้วอย่าเพิ่งเหมารวมว่าเป็นผู้ร้ายหมดสิ... จุลินทรีย์ดีอย่างแลคโตบาซิลลัสช่วยสร้างกรดแลคติกถนอมอาหารได้นะ!',
            expression: CharacterExpression.talking,
            mode: DialogueMode.tap,
          ),
          CharacterDialogueLine(
            textTh:
                'แต่ต้องคุมสุขาภิบาลเข้มงวดสุดๆ ไม่งั้นเชื้อก่อโรคจะแย่งพื้นที่แล้วเปลี่ยนถั่วหมักให้กลายเป็นพิษแทน!',
            expression: CharacterExpression.worried,
            mode: DialogueMode.tap,
          ),
        ];
      case 6:
        return const [
          CharacterDialogueLine(
            textTh:
                'ผลไม้สุกงอมพวกนี้อย่าเพิ่งโยนทิ้ง! เอามากวนด้วยความร้อนลด Food Loss ได้ตั้งเยอะ... อย่าทำตัวฟุ่มเฟือยเชียว!',
            expression: CharacterExpression.pout,
            mode: DialogueMode.tap,
          ),
          CharacterDialogueLine(
            textTh:
                'แตะหรือวนคนหม้อตลอดอย่าให้ก้นหม้อไหม้ น้ำตาลจะได้เข้มข้นยืดอายุเก็บ... แต่ลูกไหนมีราดำต้องคัดทิ้งก่อนนะ ห้ามชิมเด็ดขาด!',
            expression: CharacterExpression.talking,
            mode: DialogueMode.tap,
          ),
        ];
      case 7:
        return const [
          CharacterDialogueLine(
            textTh:
                'ถนอมอาหารมาแทบตาย ถ้าเลือกถุงหรือโหลไม่กันความชื้นก็เสียเปล่าหมด... มานี่ เดี๋ยวฉันดูเรื่องซีลปิดผนึกให้เอง!',
            expression: CharacterExpression.talking,
            mode: DialogueMode.tap,
          ),
          CharacterDialogueLine(
            textTh:
                'ลากอาหารใส่ภาชนะให้ถูกชนิด แปะป้ายชื่อกับวันผลิตห้ามซ้อนทับกัน และถ้าเจอกระป๋องบวมพองเสี่ยงโบทูลินัม ห้ามเสียดาย ทิ้งทันที!',
            expression: CharacterExpression.worried,
            mode: DialogueMode.tap,
            isSafetyCritical: true,
          ),
        ];
      case 8:
        return const [
          CharacterDialogueLine(
            textTh:
                'คลังเสบียงรกๆ แบบนี้ห้ามปล่อยไว้เด็ดขาด! ของที่ผลิตก่อนหรือใกล้หมดอายุต้องหยิบออกใช้ก่อนตามหลัก FIFO!',
            expression: CharacterExpression.pout,
            mode: DialogueMode.tap,
          ),
          CharacterDialogueLine(
            textTh:
                'ไล่ดูวันที่ผลิตกับวันหมดอายุให้แม่น... และถ้าเจอกระป๋องบวมผิดรูปต่อให้ยังไม่หมดอายุก็ห้ามส่งออกไปให้ชาวบ้านนะ!',
            expression: CharacterExpression.normal,
            mode: DialogueMode.tap,
          ),
        ];
      case 9:
        return const [
          CharacterDialogueLine(
            textTh:
                'สถานการณ์ฉุกเฉินแล้ว... ศูนย์พักพิงไม่มีไฟฟ้าหรือตู้เย็นนะ เราต้องจัดชุดเสบียงที่ทนทานและปลอดภัย 100% ภายในเวลาที่จำกัด!',
            expression: CharacterExpression.worried,
            mode: DialogueMode.tap,
          ),
          CharacterDialogueLine(
            textTh:
                'ตั้งสติหน่อย ฉันอยู่ตรงนี้ด้วยทั้งคน! ไล่ลำดับเตรียม-ถนอม-บรรจุ-ติดฉลากให้เป๊ะ ชาวบ้านรอเราอยู่นะ!',
            expression: CharacterExpression.talking,
            mode: DialogueMode.tap,
            isSafetyCritical: true,
          ),
        ];
      default:
        return const [
          CharacterDialogueLine(
            textTh:
                'มะ... ไม่คิดเลยว่าจะมาถึงภารกิจสุดท้ายด้วยกันได้... แค่เห็นนายขยันขึ้นมานิดนึง ฉันก็ไม่ได้จะชมหรอกนะ!',
            expression: CharacterExpression.pout,
            mode: DialogueMode.tap,
          ),
          CharacterDialogueLine(
            textTh:
                'รวมความรู้ทั้ง 6 วิธีถนอมอาหาร หลัก FIFO และความมั่นคงทางอาหาร 4 มิติให้ครบ แล้วปิดภารกิจให้สมบูรณ์แบบด้วยกันเถอะ!',
            expression: CharacterExpression.talking,
            mode: DialogueMode.tap,
          ),
        ];
    }
  }

  /// Concise non-blocking Auto Dialogue when replaying a previously seen level.
  static CharacterDialogueLine levelReplayGreeting(int levelNumber) {
    return CharacterDialogueLine(
      textTh:
          'กลับมาแก้มือด่าน $levelNumber เหรอ... หึ รอบนี้ฉันข้ามคำอธิบายยาวๆ ให้แล้ว ทำให้ดีกว่าเดิมให้ฉันดูหน่อยสิ!',
      expression: CharacterExpression.pout,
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
          textTh:
              'ดูไม่ออกก็แตะตรวจก่อนสิเจ้าบื้อ! ของดีลากลงเขียงซ้าย ของมีรา/กลิ่นเน่า/บวมพองลากทิ้งถังขวาเลย!',
          expression: CharacterExpression.pout,
          mode: DialogueMode.tap,
        );
      case GameplayPhase.minigame:
        return levelIntroLines(levelNumber).last;
      case GameplayPhase.qualityCheck:
        return const CharacterDialogueLine(
          textTh:
              'หยุดมือเช็กให้ละเอียดก่อน! ถ้าเห็นเชื้อรา สีคล้ำ หรือภาชนะบวมเสี่ยงพิษโบทูลินัม รีบลากทิ้งถังขวาเลย ถ้านายพลาดชาวบ้านแย่แน่!',
          expression: CharacterExpression.worried,
          mode: DialogueMode.tap,
          isSafetyCritical: true,
        );
      case GameplayPhase.completed:
      case GameplayPhase.failed:
        return const CharacterDialogueLine(
          textTh: 'มาดูผลลัพธ์จากสิ่งที่เราทำกันเลย!',
          expression: CharacterExpression.normal,
          mode: DialogueMode.auto,
        );
    }
  }

  static const List<String> _correctMessages = [
    'หึ... ก็ไม่เลวนี่นา รู้จักไล่ความชื้นลดค่า aw แบบนี้ ค่อยสมกับที่ฉันยอมเหนื่อยอธิบายให้ฟังหน่อย... กะ ก็ชมตามเนื้อผ้านั่นแหละ อย่าเหลิงเชียว!',
    'ชะ เชอะ... แม่นเกินคาดเลยแฮะ แบบนี้จุลินทรีย์ก่อโรคหมดสิทธิ์โตแน่นอน... กะ ก็เก่งอยู่นิดนึงนั่นแหละ!',
    'ถูกต้องเป๊ะ! รักษาสุขาภิบาลได้ดีขนาดนี้ ผู้ประสบภัยได้กินอาหารปลอดภัยแน่... ทะ ทำดีแล้วล่ะ!',
  ];

  static const List<String> _wrongMessages = [
    'เดี๋ยวสิเจ้าบื้อ! เลือกแบบนั้นจุลินทรีย์ก็ร่าเริงกันพอดีน่ะสิ! ...ฟังนะ ฉันไม่ได้ดุเพราะโกรธนาย แต่ถ้าเสบียงเสียขึ้นมา ชาวบ้านจะไม่มีอะไรกิน ลองคิดทบทวนเรื่องความสะอาดดูใหม่ซิ!',
    'นี่! ใจเย็นๆ แล้วอ่านสังเกตดีๆ ก่อนสิ! พลาดเรื่องความชื้นหรือสุขาภิบาลนิดเดียว อาหารก็บูดเสียยกชุดเลยนะ!',
    'ผิดแล้วนะเจ้าทึ่ม! ทำแบบนั้นเชื้อราได้ใจแน่... ฉันเป็นห่วงความปลอดภัยของทุกคนนะ คิดใหม่ซิ!',
  ];

  static CharacterDialogueLine correctReaction(
    int index, {
    String? customDetail,
  }) {
    final text = _correctMessages[index % _correctMessages.length];
    return CharacterDialogueLine(
      textTh: text,
      expression: CharacterExpression.normal,
      mode: DialogueMode.auto,
      autoDuration: const Duration(milliseconds: 3600),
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
        ? 'หยุดมือเดี๋ยวนี้เลยนะ!! ดูสภาพนั่นสิ ($detail) นั่นสัญญาณปนเปื้อนเชื้อราหรือพิษโบทูลินัมถึงชีวิตนะ! ห้ามเสียดายเด็ดขาด รีบทิ้งลงถังขยะขวาไปเลย ถ้านายเป็นอะไรไปใครจะมาช่วยฉันดูแลครัวล่ะ!'
        : 'หยุดมือเดี๋ยวนี้เลยนะ!! ดูถุง/อาหารนั่นสิ นั่นสัญญาณพิษโบทูลินัมหรือเชื้อราถึงชีวิตเชียวนะ! ห้ามเสียดายเด็ดขาด รีบโยนลงถังขยะขวาไปเลย ถ้านายเป็นอะไรไปใครจะมาช่วยฉันดูแลครัวล่ะ!';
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
          textTh:
              'ภารกิจสำเร็จ! ดะ ได้ตั้ง 3 ดาวเลยเรอะ... กะ ก็ฉันรู้อยู่แล้วว่าถ้านายตั้งใจคุมความสะอาดกับค่า aw ดีๆ ก็ทำได้สมบูรณ์แบบน่ะ! อะ... แอบดีใจด้วยนิดนึงก็ได้!',
          expression: CharacterExpression.normal,
          mode: DialogueMode.auto,
        );
      }
      return const CharacterDialogueLine(
        textTh:
            'ภารกิจสำเร็จ... เฮ้อ เหนื่อยชะมัด แต่ก็ส่งเสบียงรอดไปได้นะ! ถ้าอยากได้ครบ 3 ดาวก็กลับมาแก้ตัวอีกรอบล่ะ ฉันจะช่วยดูให้อีก!',
        expression: CharacterExpression.talking,
        mode: DialogueMode.auto,
      );
    }
    return CharacterDialogueLine(
      textTh: result.failureReasonTh ??
          'ยังไม่ผ่านนะ... อย่าเพิ่งทำหน้าจ๋อยสิ ลุกขึ้นมาทบทวนจุดพลาดแล้วลองใหม่อีกที!',
      expression: CharacterExpression.pout,
      mode: DialogueMode.auto,
    );
  }

  static CharacterDialogueLine gameOverEncouragement(GameOverReason reason) {
    return gameOverHeartfeltLines(reason).first;
  }

  /// Deep emotional Game Over dialogue beats showing MINT's genuine pain at failure
  /// alongside her unwavering trust that the player can return and fix it together.
  static List<CharacterDialogueLine> gameOverHeartfeltLines(
    GameOverReason reason,
  ) {
    switch (reason) {
      case GameOverReason.qualityCheckFailed:
        return const [
          CharacterDialogueLine(
            textTh:
                'แค่ก... พอเห็นแถบกั้นปิดครัวกู้ภัยแบบนี้ ใจฉันมันก็เจ็บแปลบขึ้นมาเหมือนกันนะ... เสบียงที่ปนเปื้อนทำให้ผู้ประสบภัยต้องล้มป่วย ทั้งที่พวกเราตั้งใจจะช่วยแท้ๆ...',
            expression: CharacterExpression.worried,
            mode: DialogueMode.tap,
            isSafetyCritical: true,
          ),
          CharacterDialogueLine(
            textTh:
                '...แต่ฉันไม่โทษนายคนเดียวหรอกนะ เจ้าบื้อ! ฉันเองก็ดูพลาดไปเหมือนกัน ย้อนเวลากลับไปเช็ก Quality Check ใหม่ให้เข้มข้นด้วยกันเถอะ ฉันยังเชื่อใจนายเสมอนะ!',
            expression: CharacterExpression.pout,
            mode: DialogueMode.tap,
            isSafetyCritical: true,
          ),
        ];
      case GameOverReason.preservationFailed:
        return const [
          CharacterDialogueLine(
            textTh:
                'เสบียงที่เราช่วยกันเตรียมมาเน่าเสียคามือหมดเลย... พอเห็นชั้นวางว่างเปล่าแล้วนึกถึงคนที่รออาหารอยู่ มันอดรู้สึกแย่ไม่ได้จริงๆ นะ...',
            expression: CharacterExpression.worried,
            mode: DialogueMode.tap,
          ),
          CharacterDialogueLine(
            textTh:
                'อย่าเพิ่งยอมแพ้เชียวนะ! พลาดเรื่องค่า aw ความร้อน หรือน้ำดองรอบนี้ ก็แค่จดจำไว้เป็นบทเรียนแล้วกลับไปคุมใหม่พร้อมฉัน... นายทำได้ดีกว่านี้แน่นอน!',
            expression: CharacterExpression.pout,
            mode: DialogueMode.tap,
          ),
        ];
      case GameOverReason.packagingOrStorageFailed:
        return const [
          CharacterDialogueLine(
            textTh:
                'ศูนย์กระจายเสบียงเงียบเชียบไปหมด... แค่บรรจุภัณฑ์รั่ว ซีลไม่สนิท หรือจัดคลัง FIFO ไม่ทันเวลา ความช่วยเหลือก็ไปไม่ถึงมือชาวบ้านแล้ว...',
            expression: CharacterExpression.worried,
            mode: DialogueMode.tap,
          ),
          CharacterDialogueLine(
            textTh:
                '...มือสั่นอยู่เหรอ? มานี่ ฉันยังยืนอยู่ข้างนายตรงนี้นะ ย้อนกลับไปเลือกภาชนะ แปะฉลาก แล้วเรียง FIFO ใหม่ด้วยกันอีกรอบ คราวนี้เราส่งเสบียงทันแน่นอน!',
            expression: CharacterExpression.pout,
            mode: DialogueMode.tap,
          ),
        ];
    }
  }

  static CharacterDialogueLine encyclopediaRemark(int topicIndex) {
    switch (topicIndex) {
      case 0:
        return const CharacterDialogueLine(
          textTh:
              'ฟังไว้เลยนะ! การอบแห้งต้องลดค่า aw อย่างสม่ำเสมอ ถ้าไฟแรงเกินผิวแห้งข้างในชื้น เดี๋ยวราขึ้นแล้วอย่ามางอแงทีหลังล่ะ!',
          expression: CharacterExpression.talking,
          mode: DialogueMode.auto,
        );
      case 1:
        return const CharacterDialogueLine(
          textTh:
              'ตากแดดกลางแจ้งอย่าขี้เกียจยกตะแกรงสูงกับกางมุ้งเชียวนะ แมลงวันตัวเดียวพาเชื้อโรคลงอาหารได้เป็นล้าน!',
          expression: CharacterExpression.pout,
          mode: DialogueMode.auto,
        );
      case 2:
        return const CharacterDialogueLine(
          textTh:
              'การดองน่ะต้องใช้น้ำดองสะอาดที่มีกรด-เกลือสมดุล และท่วมผักมิดชิดทุกชิ้น ไม่งั้นราขาวถามหาแน่!',
          expression: CharacterExpression.talking,
          mode: DialogueMode.auto,
        );
      case 3:
        return const CharacterDialogueLine(
          textTh:
              'การหมักคือการเลี้ยงจุลินทรีย์ดีในภาชนะปลอดเชื้อ... ถ้ามือสกปรกก็เท่ากับชวนเชื้อก่อโรคเข้างานปาร์ตี้นั่นแหละ!',
          expression: CharacterExpression.pout,
          mode: DialogueMode.auto,
        );
      case 4:
        return const CharacterDialogueLine(
          textTh:
              'ผลไม้สุกงอมอย่าทิ้งให้เป็น Food Loss เอามากวนด้วยความร้อนซะ... แต่ถ้ามีราเมื่อไรทิ้งทันที ไม่มียกเว้น!',
          expression: CharacterExpression.talking,
          mode: DialogueMode.auto,
        );
      case 5:
        return const CharacterDialogueLine(
          textTh:
              'ต่อให้ทำอาหารดีแค่ไหน ถ้าไม่ซีลกันชื้น ไม่ติดฉลากวันผลิต และไม่เรียง FIFO ก็เน่าคาคลังอยู่ดี จำไว้นะ!',
          expression: CharacterExpression.talking,
          mode: DialogueMode.auto,
        );
      case 6:
        return const CharacterDialogueLine(
          textTh:
              'หน้านี้สำคัญที่สุด! ถ้าเจอเชื้อรา น้ำขุ่นเป็นเมือก กลิ่นบูด หรือกระป๋องบวม ห้ามชิมแม้แต่คำเดียว เดี๋ยวพิษโบทูลินัมเล่นงานเอา!',
          expression: CharacterExpression.worried,
          mode: DialogueMode.auto,
          isSafetyCritical: true,
        );
      default:
        return const CharacterDialogueLine(
          textTh:
              'ข้อมูลในเกมนี้อิงจากหน่วยงานมาตรฐานทั้ง 4 แห่งจริงจังเลยนะ อ่านไว้เยอะๆ จะได้ไม่ต้องให้ฉันคอยบ่น!',
          expression: CharacterExpression.normal,
          mode: DialogueMode.auto,
        );
    }
  }

  static CharacterDialogueLine endingRemark(EndingTier tier) {
    return endingEpilogueBeats(tier).last;
  }

  /// Emotional multi-beat MINT Epilogue per EndingTier with live expression transition.
  static List<CharacterDialogueLine> endingEpilogueBeats(EndingTier tier) {
    switch (tier) {
      case EndingTier.normal:
        return const [
          CharacterDialogueLine(
            textTh:
                'เฮ้อ... รอดมาได้แบบเฉียดฉิวเล่นเอาหัวใจฉันแทบวายแน่ะ! นายรู้ไหมว่าตอนเสบียงเกือบไม่พอฉันลุ้นขนาดไหน เจ้าบื้อเอ๊ย!',
            expression: CharacterExpression.pout,
            mode: DialogueMode.tap,
          ),
          CharacterDialogueLine(
            textTh:
                '...แต่ก็ขอบคุณนะที่ไม่ยอมถอดใจกลางทาง ฉันรู้ว่านายทำได้ดีกว่านี้อีกเยอะ ย้อนกลับไปเก็บดาวให้ครบแล้วมาสร้างคลังเสบียงที่สมบูรณ์แบบให้ฉันดูหน่อยสิ!',
            expression: CharacterExpression.normal,
            mode: DialogueMode.tap,
          ),
        ];
      case EndingTier.good:
        return const [
          CharacterDialogueLine(
            textTh:
                'เห็นไหมล่ะ... เด็กๆ กับคุณยายในศูนย์พักพิงอิ่มท้องกันอย่างปลอดภัยแล้ว เพราะความใส่ใจเรื่องความสะอาดและการถนอมอาหารของนายนั่นแหละ!',
            expression: CharacterExpression.talking,
            mode: DialogueMode.tap,
          ),
          CharacterDialogueLine(
            textTh:
                'อะ... เอาเป็นว่าวันนี้ฉันยอมรับในฝีมือนายเต็มร้อยเลยก็ได้! ดีใจนะที่ได้ร่วมงานกัน... แต่ถ้าอยากเห็นฉากจบทองคำ 27+ ดาว ฉันก็จะรออยู่ตรงนี้แหละ!',
            expression: CharacterExpression.normal,
            mode: DialogueMode.tap,
          ),
        ];
      case EndingTier.trueGolden:
        return const [
          CharacterDialogueLine(
            textTh:
                'ดูแสงเช้าเหนือคลังเสบียงต้นแบบนั่นสิ... จากครัวกู้ภัยเล็กๆ ที่เราช่วยกันประคับประคอง วันนี้ทั้งชุมชนยืนหยัดได้ด้วยความมั่นคงทางอาหารอย่างยั่งยืนแล้วนะ...',
            expression: CharacterExpression.talking,
            mode: DialogueMode.tap,
          ),
          CharacterDialogueLine(
            textTh:
                'คราวนี้ไม่ปากแข็งแล้วก็ได้... ขอบคุณจากใจจริงนะที่ใส่ใจทุกหลักความปลอดภัยและไม่เคยปล่อยมือจากภารกิจนี้ ฉันสัญญาว่าจะอยู่ดูแลครัวต้นแบบแห่งนี้เคียงข้างนายตลอดไปเลย!',
            expression: CharacterExpression.normal,
            mode: DialogueMode.tap,
          ),
        ];
    }
  }
}
