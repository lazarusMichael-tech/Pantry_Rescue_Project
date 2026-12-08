import '../models/ingredient.dart';
import '../models/recipe.dart';

/// Academic and food safety encyclopedia data extracted from
/// docs/03_Encyclopedia_References_and_Tasks.md.
class PreservationData {
  PreservationData._();

  static const List<PreservationGuide> guides = [
    PreservationGuide(
      id: 'guide_dehydration',
      number: 1,
      titleTh: 'การอบแห้ง',
      titleEn: 'Dehydration',
      methodType: PreservationMethodType.dehydration,
      visualKey: 'dehydrator',
      scientificPrinciple:
          'ใช้ความร้อนที่ควบคุมได้ไล่น้ำออกจากอาหารเพื่อลดค่ากิจกรรมของน้ำ (Water Activity: aw) ทำให้จุลินทรีย์และเอนไซม์หยุดทำงาน',
      examples: ['กล้วย', 'มะม่วง', 'เนื้อสัตว์', 'ผักใบเขียว'],
      precautionsAndSpoilage:
          'ต้องอบให้แห้งสม่ำเสมอถึงด้านใน หากเก็บในที่ชื้นจะเกิดเชื้อรา (จุดสีดำ เขียว หรือขาวมีเส้นใย) ห้ามรับประทานทันที',
      safeTips: [
        'หั่นวัตถุดิบให้หนาใกล้เคียงกันเพื่อให้แห้งสม่ำเสมอถึงด้านใน',
        'พักให้อาหารอบแห้งเย็นสนิทก่อนบรรจุใส่ภาชนะปิดมิดชิด',
        'หากพบเชื้อราหรือกลิ่นอับชื้น ต้องคัดทิ้งทั้งชิ้น ห้ามตัดเฉพาะส่วนที่มีราออกแล้วกินต่อ',
      ],
    ),
    PreservationGuide(
      id: 'guide_sun_drying',
      number: 2,
      titleTh: 'การตากแห้ง',
      titleEn: 'Sun Drying',
      methodType: PreservationMethodType.sunDrying,
      visualKey: 'sun_rack',
      scientificPrinciple:
          'อาศัยความร้อนจากแสงอาทิตย์และลมธรรมชาติช่วยระเหยความชื้นออกจากวัตถุดิบ',
      examples: ['ปลาเค็ม', 'พริกแห้ง', 'กล้วยตาก', 'ข้าวตาก'],
      precautionsAndSpoilage:
          'เสี่ยงต่อฝุ่นละออง แมลงวัน และความชื้นจากฝน ต้องมีมุ้งตาข่ายหรือฝาชีครอบ หากมีกลิ่นอับชื้นหรือหนอนแมลงต้องคัดทิ้ง',
      safeTips: [
        'วางตากบนตะแกรงสะอาดที่ยกสูงจากพื้นและมีมุ้งตาข่ายกันแมลงและฝุ่นละออง',
        'กลับด้านวัตถุดิบเป็นระยะเพื่อให้แสงแดดและลมระเหยความชื้นได้ทั่วถึง',
        'เก็บเข้าที่ร่มแห้งทันทีเมื่อฝนใกล้ตกหรือมีความชื้นสูง',
      ],
    ),
    PreservationGuide(
      id: 'guide_pickling',
      number: 3,
      titleTh: 'การดอง',
      titleEn: 'Pickling',
      methodType: PreservationMethodType.pickling,
      visualKey: 'pickle_jar',
      scientificPrinciple:
          'แช่อาหารในสารละลายเกลือเข้มข้น น้ำส้มสายชู หรือน้ำเชื่อม เพื่อสร้างสภาวะออสโมซิสและเพิ่มความเป็นกรด ยับยั้งแบคทีเรียก่อโรค',
      examples: ['ผักกาดดอง', 'แตงกวาดอง', 'มะม่วงดอง', 'ขิงดอง'],
      precautionsAndSpoilage:
          'ภาชนะต้องสะอาดและน้ำดองต้องท่วมวัตถุดิบเสมอ หากน้ำดองขุ่นเป็นเมือก มีราลอยหน้า หรือมีกลิ่นเน่าเหม็น ห้ามบริโภค',
      safeTips: [
        'ล้างผักผลไม้และลวกทำความสะอาดขวดโหลแก้วก่อนใช้งานทุกครั้ง',
        'จัดเรียงวัตถุดิบให้น้ำดองท่วมมิดชิดเพื่อป้องกันอากาศและการเกิดราบนผิวหน้า',
        'ใช้ช้อนสะอาดแห้งตักแบ่ง ไม่ใช้มือเปล่าหรือช้อนเปื้อนจุ่มลงในโหล',
      ],
    ),
    PreservationGuide(
      id: 'guide_fermentation',
      number: 4,
      titleTh: 'การหมัก',
      titleEn: 'Fermentation',
      methodType: PreservationMethodType.fermentation,
      visualKey: 'ferment_crock',
      scientificPrinciple:
          'ใช้จุลินทรีย์ที่มีประโยชน์ (เช่น แบคทีเรียกรดแลกติก) เปลี่ยนแป้งหรือน้ำตาลให้เป็นกรด ช่วยถนอมอาหารและเพิ่มคุณค่าทางโภชนาการ',
      examples: ['ผักเสี้ยนหมัก', 'ถั่วเน่า', 'กิมจิ', 'โยเกิร์ต'],
      precautionsAndSpoilage:
          'ต้องควบคุมความสะอาดเพื่อไม่ให้จุลินทรีย์ก่อโรคปนเปื้อน หากเกิดสีผิดปกติ (เช่น ชมพูหรือดำ) หรือมีกลิ่นเหม็นเน่าแทนกลิ่นเปรี้ยวหอม ต้องทิ้งทันที',
      safeTips: [
        'ล้างมือและอุปกรณ์ทุกชิ้นให้สะอาดเพื่อป้องกันการปนเปื้อนข้าม',
        'สังเกตกลิ่นและสีสม่ำเสมอ อาหารหมักที่ดีต้องมีกลิ่นเปรี้ยวหอมสะอาด',
        'หากพบสีชมพู ดำ เยิ้มเป็นเมือก หรือกลิ่นเหม็นเน่า ให้คัดทิ้งทันที',
      ],
    ),
    PreservationGuide(
      id: 'guide_processing',
      number: 5,
      titleTh: 'การแปรรูปด้วยความร้อน/กวน',
      titleEn: 'Processing',
      methodType: PreservationMethodType.heatProcessing,
      visualKey: 'cooking_pot',
      scientificPrinciple:
          'ใช้ความร้อนทำลายจุลินทรีย์และเอนไซม์ ร่วมกับการใส่น้ำตาลเพื่อลดปริมาณน้ำอิสระ ช่วยลดการสูญเสียอาหาร (Food Loss) จากผลไม้สุกงอม',
      examples: ['แยมผลไม้', 'กล้วยกวน', 'มะม่วงกวน', 'ซอสมะเขือเทศ'],
      precautionsAndSpoilage:
          'ต้องกวนจนเหนียวได้ที่และบรรจุขณะร้อนในภาชนะสะอาด หากพบรอยแยกของน้ำเชื่อมที่มีฟองก๊าซหรือกลิ่นบูดเปรี้ยว แสดงว่าเกิดการบูดเสีย',
      safeTips: [
        'คัดเฉพาะผลไม้สุกงอมที่ยังไม่เน่าเสียหรือขึ้นรามาแปรรูปเพื่อลด Food Loss',
        'กวนด้วยไฟสม่ำเสมอไม่ให้ไหม้ก้นหม้อ และบรรจุลงขวดสะอาดทันที',
        'ตรวจเช็กฟองก๊าซและการแยกชั้นผิดปกติก่อนแจกจ่าย',
      ],
    ),
    PreservationGuide(
      id: 'guide_packaging',
      number: 6,
      titleTh: 'บรรจุภัณฑ์และคลังเสบียง',
      titleEn: 'Packaging & Storage',
      methodType: PreservationMethodType.packagingStorage,
      visualKey: 'pantry_shelf',
      scientificPrinciple:
          'ป้องกันออกซิเจน ความชื้น แสงแดด และสัตว์พาหะ พร้อมใช้หลัก FIFO (First-In, First-Out) นำของที่ผลิตก่อนออกมาใช้ก่อน',
      examples: ['ถุงสุญญากาศ', 'ขวดแก้วต้มฆ่าเชื้อ', 'กล่องปิดสนิท'],
      precautionsAndSpoilage:
          'ต้องระบุชื่ออาหารและวันที่ผลิตบนฉลากเสมอ ห้ามรับประทานเด็ดขาดหากพบกระป๋องหรือถุงบวมพอง (เสี่ยงเชื้อ Clostridium botulinum ที่อันตรายถึงชีวิต) ฝาเปิดอ้า หรือมีรอยรั่วซึม',
      safeTips: [
        'ติดฉลากระบุชื่ออาหาร วิธีถนอม และวันที่ผลิต/ควรบริโภคก่อนทุกชิ้น',
        'จัดวางเรียงตามหลัก FIFO: ของผลิตก่อนวางด้านหน้าเพื่อส่งมอบก่อน',
        'คัดแยกกระป๋อง/ถุงบวมพอง ฝาเปิดอ้า หรือมีรอยรั่วซึมทิ้งทันที ห้ามชิมเด็ดขาด',
      ],
    ),
  ];

  /// Spoilage sign quick-reference cards for Quality Check & Encyclopedia.
  static const List<Map<String, String>> spoilageWarningChecklist = [
    {
      'title': 'เชื้อราขึ้น (จุดสีดำ เขียว ขาวมีเส้นใย)',
      'detail':
          'พบได้บ่อยในอาหารอบแห้ง ตากแห้ง และแยมที่เก็บชื้น ต้องทิ้งทั้งชิ้น ห้ามตัดเฉพาะส่วนที่มีรากินต่อ',
    },
    {
      'title': 'สีเปลี่ยนผิดปกติ (ชมพู ดำ คล้ำ)',
      'detail':
          'สัญญาณการปนเปื้อนของจุลินทรีย์ก่อโรคในอาหารหมักหรือวัตถุดิบสดที่เสื่อมสภาพ',
    },
    {
      'title': 'กลิ่นเหม็นเน่า กลิ่นอับ หรือบูดเปรี้ยวผิดปกติ',
      'detail':
          'บ่งชี้การย่อยสลายโปรตีนและไขมันจากแบคทีเรียที่เป็นอันตราย ห้ามนำมาปรุงหรือแจกจ่าย',
    },
    {
      'title': 'น้ำดองขุ่นเป็นเมือก หรือมีฟองก๊าซผิดปกติ',
      'detail':
          'พบในของดองหรือแยมที่ภาชนะไม่สะอาดหรือกวนไม่ได้ที่ แสดงถึงการบูดเสียจากจุลินทรีย์',
    },
    {
      'title': 'ภาชนะบวมพอง ฝาเปิดอ้า หรือมีรอยรั่วซึม',
      'detail':
          'อันตรายร้ายแรง! กระป๋องหรือถุงสุญญากาศบวมพองเสี่ยงเชื้อ Clostridium botulinum ซึ่งสร้างสารพิษอันตรายถึงชีวิต',
    },
  ];

  /// Four standard references from docs/03_Encyclopedia_References_and_Tasks.md.
  static const List<ReferenceSource> references = [
    ReferenceSource(
      id: 'ref_doh',
      organization: 'กรมอนามัย กระทรวงสาธารณสุข (สำนักสุขาภิบาลอาหารและน้ำ)',
      details:
          'คู่มือหลักเกณฑ์สุขาภิบาลอาหาร การป้องกันการปนเปื้อนข้าม และการสังเกตลักษณะอาหารปลอดภัย',
    ),
    ReferenceSource(
      id: 'ref_fda',
      organization: 'สำนักงานคณะกรรมการอาหารและยา (อย. / FDA Thailand)',
      details:
          'ความรู้ผู้บริโภคเรื่องการถนอมอาหาร การอ่านฉลากอาหาร และอันตรายจากอาหารในภาชนะปิดสนิทที่บวมพอง (โรคโบทูลิซึม)',
    ),
    ReferenceSource(
      id: 'ref_ifrpd',
      organization: 'สถาบันค้นคว้าและพัฒนาผลิตภัณฑ์อาหาร มหาวิทยาลัยเกษตรศาสตร์ (IFRPD)',
      details:
          'หลักการแปรรูปและการถนอมอาหารเบื้องต้นระดับครัวเรือนและชุมชน (การอบแห้ง การดอง การหมัก และการเลือกบรรจุภัณฑ์)',
    ),
    ReferenceSource(
      id: 'ref_fao_who',
      organization: 'องค์การอาหารและเกษตรแห่งสหประชาชาติ (FAO) และองค์การอนามัยโลก (WHO)',
      details:
          'แนวคิดความมั่นคงทางอาหาร 4 มิติ (ความเพียงพอ การเข้าถึง การใช้ประโยชน์ และความมีเสถียรภาพ) และหลักปฏิบัติ Five Keys to Safer Food (กุญแจ 5 ประการสู่อาหารปลอดภัย)',
    ),
  ];

  /// Safe sample recipes linked to curriculum themes.
  static const List<RecipeModel> safeRecipes = [
    RecipeModel(
      id: 'recipe_dried_banana',
      titleTh: 'กล้วยอบแห้งลดความชื้น',
      methodType: PreservationMethodType.dehydration,
      ingredientIds: ['banana_fresh'],
      safeStepsTh: [
        'ล้างทำความสะอาดและปอกเปลือกด้วยอุปกรณ์สะอาด',
        'หั่นชิ้นความหนาเท่ากันเพื่ออบแห้งได้สม่ำเสมอ',
        'ควบคุมความร้อนให้แห้งสนิท พักให้เย็นแล้วปิดผนึก',
      ],
      safetyRuleTh: 'ตรวจดูว่าแห้งถึงด้านใน ไม่มีราหรือกลิ่นอับก่อนบรรจุ',
    ),
    RecipeModel(
      id: 'recipe_pickled_cucumber',
      titleTh: 'แตงกวาดองสะอาดปลอดภัย',
      methodType: PreservationMethodType.pickling,
      ingredientIds: ['cucumber_fresh'],
      safeStepsTh: [
        'ล้างแตงกวาและลวกโหลแก้วให้สะอาดปลอดเชื้อ',
        'บรรจุแตงกวาและเติมน้ำดองให้ท่วมวัตถุดิบมิดชิด',
        'ปิดฝาให้สนิทและติดฉลากวันที่ผลิต',
      ],
      safetyRuleTh: 'หากน้ำดองขุ่นเป็นเมือกหรือมีราลอยหน้า ห้ามรับประทานเด็ดขาด',
    ),
  ];
}
