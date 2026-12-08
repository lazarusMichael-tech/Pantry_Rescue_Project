import '../models/ending.dart';

/// Narrative epilogues for context-specific Game Over scenes (inspired by
/// Fallout 2 death/ending slides) and star-based multiple campaign endings.
class EndingNarrativeData {
  EndingNarrativeData._();

  static const Map<GameOverReason, GameOverNarrative> gameOvers = {
    GameOverReason.qualityCheckFailed: GameOverNarrative(
      reason: GameOverReason.qualityCheckFailed,
      codeTag: 'บันทึกเหตุการณ์ // ฝ่ายสุขาภิบาลอาหาร',
      headlineTh: 'ครัวกู้ภัยถูกสั่งปิดอย่างถาวร',
      subtitleEn: 'QUARANTINE & CLOSURE NOTICE',
      assetPath: 'assets/images/endings/gameover_quality.png',
      sceneKey: 'gameover_quality',
      narrationParagraphsTh: [
        'เสบียงที่ไม่ได้มาตรฐานและมีร่องรอยการปนเปื้อนถูกปล่อยหลุดรอดออกไปสู่ศูนย์พักพิงชั่วคราว เพียงไม่นานหลังการแจกจ่าย ผู้ประสบภัยหลายคนเริ่มมีอาการป่วยรุนแรงจากพิษอาหารและเชื้อก่อโรค...',
        'เจ้าหน้าที่สาธารณสุขจึงเข้าตรวจสอบและติดแถบกั้นระงับการดำเนินงานทันที โหลอาหารที่เสื่อมสภาพถูกทิ้งร้างไว้บนเคาน์เตอร์ท่ามกลางแสงอาทิตย์หม่นๆ ศูนย์ครัวกู้ภัยกลางที่เคยเป็นความหวังของชุมชนต้องปิดประตูลงตลอดกาล',
      ],
      lessonNoteTh:
          'บทเรียนสำคัญ: อาหารที่มีจุดเชื้อรา สีเปลี่ยนผิดปกติ กลิ่นเน่า หรือภาชนะบวมพอง (เสี่ยงเชื้อ Clostridium botulinum) ห้ามชิมและห้ามส่งมอบเด็ดขาด',
    ),
    GameOverReason.preservationFailed: GameOverNarrative(
      reason: GameOverReason.preservationFailed,
      codeTag: 'บันทึกเหตุการณ์ // คลังแปรรูปฉุกเฉิน',
      headlineTh: 'เสบียงชุมชนเน่าเสียก่อนถึงมือผู้รอคอย',
      subtitleEn: 'PRESERVATION FAILURE IN THE PANTRY',
      assetPath: 'assets/images/endings/gameover_preservation.png',
      sceneKey: 'gameover_preservation',
      narrationParagraphsTh: [
        'ความผิดพลาดในการควบคุมความชื้น อุณหภูมิ ความสะอาดของภาชนะ หรือระดับความเป็นกรด ทำให้อาหารที่ตั้งใจถนอมไว้ไม่อาจต้านทานการเจริญเติบโตของจุลินทรีย์ก่อโรคได้...',
        'เมื่อเปิดประตูคลังเสบียงในเช้าวันถัดมา วัตถุดิบอันมีค่าทั้งหมดกลับเน่าเสียจนไม่อาจนำไปแจกจ่ายได้ ท่ามกลางความมืดสลัวของชั้นวางที่ว่างเปล่า วิกฤตขาดแคลนอาหารของชุมชนจึงทวีความรุนแรงขึ้นอย่างไม่อาจย้อนคืน',
      ],
      lessonNoteTh:
          'บทเรียนสำคัญ: การอบแห้งต้องลดค่ากิจกรรมของน้ำ (aw) ให้สม่ำเสมอ การดองต้องใช้น้ำดองสะอาดท่วมมิด และการหมักต้องปลอดเชื้อเพื่อไม่ให้เชื้อก่อโรคปนเปื้อน',
    ),
    GameOverReason.packagingOrStorageFailed: GameOverNarrative(
      reason: GameOverReason.packagingOrStorageFailed,
      codeTag: 'บันทึกเหตุการณ์ // ศูนย์กระจายเสบียง',
      headlineTh: 'จุดแจกจ่ายรกร้าง... ความช่วยเหลือมาไม่ทันเวลา',
      subtitleEn: 'SUPPLY CHAIN COLLAPSE',
      assetPath: 'assets/images/endings/gameover_storage.png',
      sceneKey: 'gameover_storage',
      narrationParagraphsTh: [
        'การเลือกบรรจุภัณฑ์ที่ไม่กันความชื้น รอยซีลที่รั่วซึม การไม่ติดฉลากวันที่ผลิต หรือการบริหารคลังเสบียงที่ล่าช้าเกินกำหนดเวลา ทำให้เสบียงไม่สามารถส่งไปยังพื้นที่ประสบภัยได้ทันท่วงที...',
        'ณ จุดแจกจ่ายเสบียงกลางแจ้ง เหลือเพียงโต๊ะไม้ว่างเปล่าและกล่องกระดาษที่ล้มระเนระนาดท่ามกลางสายลมยามเย็น ความหวังของผู้ประสบภัยที่เฝ้ารอค่อยๆ เลือนหายไปพร้อมกับแสงตะวัน',
      ],
      lessonNoteTh:
          'บทเรียนสำคัญ: บรรจุภัณฑ์ต้องปิดมิดชิด ติดฉลากชื่ออาหารและวันผลิตครบถ้วน พร้อมจัดเรียงตามหลัก FIFO (ผลิตก่อนใช้ก่อน) เพื่อให้ส่งมอบได้ทันเวลาและปลอดภัย',
    ),
  };

  static const Map<EndingTier, EndingNarrative> endings = {
    EndingTier.normal: EndingNarrative(
      tier: EndingTier.normal,
      badgeTh: 'ฉากจบระดับพอใช้ • NORMAL ENDING',
      titleTh: 'รอดพ้นวิกฤต... ท่ามกลางรอยแผลและความหวังใหม่',
      subtitleEn: 'SURVIVAL BY A THREAD',
      starRangeLabelTh: 'คะแนนดาวสะสมน้อยกว่า 18 ดาว',
      assetPath: 'assets/images/endings/ending_normal.png',
      sceneKey: 'ending_normal',
      slidesTh: [
        'แสงอาทิตย์ยามเย็นสีส้มหม่นทาบลงบนหลังคาครัวกู้ภัย หลังผ่านช่วงเวลาที่ตึงเครียดและเต็มไปด้วยอุปสรรค ทีมครัวกู้ภัยประคับประคองส่งเสบียงให้ชุมชนผ่านพ้นวิกฤตภัยพิบัติมาได้อย่างหวุดหวิด',
        'แม้จะมีวัตถุดิบที่สูญเสียไปบ้างระหว่างทาง และชุมชนยังคงบอบช้ำจนต้องพึ่งพาความช่วยเหลือจากภายนอกต่อไปอีกระยะหนึ่ง แต่บทเรียนในครั้งนี้ได้จุดประกายให้ทุกคนตระหนักว่า "การถนอมอาหารอย่างปลอดภัย" คือกุญแจสำคัญของการอยู่รอดในวันข้างหน้า',
      ],
      encouragementTh:
          'เคล็ดลับ: ลองกลับไปทบทวนด่านที่ได้น้อยกว่า 3 ดาว เพื่อเก็บดาวสะสมให้ถึง 18 หรือ 27 ดาวขึ้นไป เพื่อปลดล็อกฉากจบรุ่งเรืองของชุมชน!',
    ),
    EndingTier.good: EndingNarrative(
      tier: EndingTier.good,
      badgeTh: 'ฉากจบระดับดี • GOOD ENDING',
      titleTh: 'แสงเช้าแห่งความหวัง และครัวกู้ภัยที่พึ่งพาได้',
      subtitleEn: 'STEADY RECOVERY & SAFE KITCHEN',
      starRangeLabelTh: 'คะแนนดาวสะสม 18 – 26 ดาว',
      assetPath: 'assets/images/endings/ending_good.png',
      sceneKey: 'ending_good',
      slidesTh: [
        'รุ่งเช้าวันใหม่สาดแสงสว่างสดใสเข้ามาในครัวกู้ภัยชุมชน กลิ่นหอมสะอาดของผลไม้อบแห้ง ปลาตากแห้งใต้ตาข่ายกันแมลง และโหลผักดองที่มีฉลากชัดเจน วางเรียงรายพร้อมส่งมอบให้ผู้ประสบภัยทุกคน',
        'ด้วยความใส่ใจในสุขาภิบาลอาหารและการคัดแยกของเสียอย่างเคร่งครัด ครัวกู้ภัยไม่เพียงลดการสูญเสียอาหาร (Food Loss) ได้อย่างชัดเจน แต่ยังกลายเป็นเสาหลักที่ทุกคนไว้วางใจ ช่วยให้ชุมชนฟื้นตัวกลับมายืนหยัดได้อย่างมั่นคงอีกครั้ง',
      ],
      encouragementTh:
          'ยอดเยี่ยมมาก! คุณช่วยชุมชนฟื้นตัวได้อย่างมั่นคง หากเก็บดาวรวมให้ถึง 27–30 ดาว จะได้พบกับฉากจบระดับสมบูรณ์แบบ (True Food Security Ending)!',
    ),
    EndingTier.trueGolden: EndingNarrative(
      tier: EndingTier.trueGolden,
      badgeTh: 'ฉากจบระดับสมบูรณ์แบบ • TRUE FOOD SECURITY ENDING',
      titleTh: 'ชุมชนมั่นคงทางอาหารอย่างยั่งยืน (ต้นแบบแห่งความหวัง)',
      subtitleEn: 'GOLDEN AGE OF FOOD SECURITY',
      starRangeLabelTh: 'คะแนนดาวสะสม 27 – 30 ดาว',
      assetPath: 'assets/images/endings/ending_golden.png',
      sceneKey: 'ending_golden',
      slidesTh: [
        'ละอองแสงสีทองยามเช้าส่องประกายเหนือศูนย์ความมั่นคงทางอาหารประจำชุมชน จากครัวกู้ภัยเล็กๆ ในยามวิกฤต วันนี้ได้เติบโตเป็นคลังเสบียงระบบ FIFO ต้นแบบที่อุดมสมบูรณ์และไร้ขยะอาหาร',
        'ชาวบ้านร่วมแรงร่วมใจกันแปรรูปผลผลิตตามฤดูกาล ทั้งอบแห้ง ตากแห้ง ดอง หมัก และกวนอย่างถูกหลักวิทยาศาสตร์อาหาร ทุกคนเข้าถึงอาหารที่สะอาด ปลอดภัย และเปี่ยมโภชนาการตลอดทั้งปีตามแนวคิด Food Security 4 มิติและ Five Keys to Safer Food',
        'ภารกิจ PANTRY RESCUE สำเร็จอย่างสมบูรณ์แบบ ชุมชนของคุณพึ่งพาตนเองได้เต็มภาคภูมิ และกลายเป็นศูนย์การเรียนรู้ต้นแบบส่งต่อแรงบันดาลใจไปยังพื้นที่อื่นๆ ทั่วประเทศ',
      ],
      encouragementTh:
          'ขอแสดงความยินดี! คุณพิชิตทักษะการถนอมอาหารและความปลอดภัยทางอาหารระดับสูงสุดครบถ้วนทุกมิติแล้ว',
    ),
  };

  static GameOverNarrative gameOverFor(GameOverReason reason) {
    return gameOvers[reason] ?? gameOvers[GameOverReason.preservationFailed]!;
  }

  static EndingNarrative endingForTier(EndingTier tier) {
    return endings[tier] ?? endings[EndingTier.normal]!;
  }

  static EndingNarrative endingForStars(int totalStars) {
    return endingForTier(EndingTier.fromTotalStars(totalStars));
  }
}
