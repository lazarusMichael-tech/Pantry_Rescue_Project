import '../models/ingredient.dart';

/// Master ingredient catalog aligned with Curriculum Group 3 and docs/03.
class IngredientData {
  IngredientData._();

  static const List<IngredientModel> catalog = [
    IngredientModel(
      id: 'banana_fresh',
      nameTh: 'กล้วยน้ำว้าสด',
      category: IngredientCategory.fruit,
      visualKey: 'banana',
      freshness: FreshnessStatus.fresh,
      suitableMethods: [
        PreservationMethodType.dehydration,
        PreservationMethodType.sunDrying,
        PreservationMethodType.heatProcessing,
      ],
    ),
    IngredientModel(
      id: 'banana_ripe',
      nameTh: 'กล้วยสุกงอม',
      category: IngredientCategory.fruit,
      visualKey: 'banana_ripe',
      freshness: FreshnessStatus.ripeRescue,
      suitableMethods: [
        PreservationMethodType.heatProcessing,
        PreservationMethodType.sunDrying,
      ],
    ),
    IngredientModel(
      id: 'banana_moldy',
      nameTh: 'กล้วยมีเชื้อรา',
      category: IngredientCategory.fruit,
      visualKey: 'banana',
      freshness: FreshnessStatus.spoiled,
      spoilageSign: SpoilageSign.mold,
      spoilageDescription: 'มีจุดเชื้อราสีดำและขาวขึ้นตามผิว ต้องคัดทิ้งทันที',
    ),
    IngredientModel(
      id: 'mango_fresh',
      nameTh: 'มะม่วงสุกพอดี',
      category: IngredientCategory.fruit,
      visualKey: 'mango',
      freshness: FreshnessStatus.fresh,
      suitableMethods: [
        PreservationMethodType.dehydration,
        PreservationMethodType.pickling,
        PreservationMethodType.heatProcessing,
      ],
    ),
    IngredientModel(
      id: 'mango_ripe',
      nameTh: 'มะม่วงสุกงอม',
      category: IngredientCategory.fruit,
      visualKey: 'mango_ripe',
      freshness: FreshnessStatus.ripeRescue,
      suitableMethods: [
        PreservationMethodType.heatProcessing,
        PreservationMethodType.dehydration,
      ],
    ),
    IngredientModel(
      id: 'fish_fresh',
      nameTh: 'ปลาสดสะอาด',
      category: IngredientCategory.protein,
      visualKey: 'fish',
      freshness: FreshnessStatus.fresh,
      suitableMethods: [
        PreservationMethodType.sunDrying,
        PreservationMethodType.dehydration,
      ],
    ),
    IngredientModel(
      id: 'fish_spoiled',
      nameTh: 'ปลามีกลิ่นเน่า',
      category: IngredientCategory.protein,
      visualKey: 'fish',
      freshness: FreshnessStatus.spoiled,
      spoilageSign: SpoilageSign.foulSmell,
      spoilageDescription: 'ตาขุ่น เนื้อเละ และมีกลิ่นเหม็นเน่า ห้ามนำมาแปรรูป',
    ),
    IngredientModel(
      id: 'chili_fresh',
      nameTh: 'พริกแดงสด',
      category: IngredientCategory.vegetable,
      visualKey: 'chili',
      freshness: FreshnessStatus.fresh,
      suitableMethods: [
        PreservationMethodType.sunDrying,
        PreservationMethodType.dehydration,
      ],
    ),
    IngredientModel(
      id: 'cucumber_fresh',
      nameTh: 'แตงกวาสด',
      category: IngredientCategory.vegetable,
      visualKey: 'cucumber',
      freshness: FreshnessStatus.fresh,
      suitableMethods: [PreservationMethodType.pickling],
    ),
    IngredientModel(
      id: 'mustard_green',
      nameTh: 'ผักกาดเขียวสด',
      category: IngredientCategory.vegetable,
      visualKey: 'leafy_green',
      freshness: FreshnessStatus.fresh,
      suitableMethods: [
        PreservationMethodType.pickling,
        PreservationMethodType.dehydration,
      ],
    ),
    IngredientModel(
      id: 'ginger_fresh',
      nameTh: 'ขิงอ่อนสด',
      category: IngredientCategory.vegetable,
      visualKey: 'ginger',
      freshness: FreshnessStatus.fresh,
      suitableMethods: [PreservationMethodType.pickling],
    ),
    IngredientModel(
      id: 'spider_flower',
      nameTh: 'ผักเสี้ยนสด',
      category: IngredientCategory.vegetable,
      visualKey: 'spider_flower',
      freshness: FreshnessStatus.fresh,
      suitableMethods: [PreservationMethodType.fermentation],
    ),
    IngredientModel(
      id: 'cabbage_fresh',
      nameTh: 'กะหล่ำปลีสด',
      category: IngredientCategory.vegetable,
      visualKey: 'cabbage',
      freshness: FreshnessStatus.fresh,
      suitableMethods: [PreservationMethodType.fermentation],
    ),
    IngredientModel(
      id: 'soybean_clean',
      nameTh: 'ถั่วเหลืองคัดสะอาด',
      category: IngredientCategory.protein,
      visualKey: 'soybean',
      freshness: FreshnessStatus.fresh,
      suitableMethods: [PreservationMethodType.fermentation],
    ),
    IngredientModel(
      id: 'tomato_ripe',
      nameTh: 'มะเขือเทศสุกจัด',
      category: IngredientCategory.vegetable,
      visualKey: 'tomato',
      freshness: FreshnessStatus.ripeRescue,
      suitableMethods: [PreservationMethodType.heatProcessing],
    ),
    IngredientModel(
      id: 'tomato_moldy',
      nameTh: 'มะเขือเทศช้ำขึ้นรา',
      category: IngredientCategory.vegetable,
      visualKey: 'tomato',
      freshness: FreshnessStatus.spoiled,
      spoilageSign: SpoilageSign.mold,
      spoilageDescription: 'ผิวแตกช้ำและมีราขาวขึ้น ต้องคัดทิ้งทันที',
    ),
    IngredientModel(
      id: 'milk_fresh',
      nameTh: 'นมพาสเจอร์ไรส์สะอาด',
      category: IngredientCategory.dairy,
      visualKey: 'milk',
      freshness: FreshnessStatus.fresh,
      suitableMethods: [PreservationMethodType.fermentation],
    ),
    IngredientModel(
      id: 'canned_good',
      nameTh: 'อาหารกระป๋องสภาพสมบูรณ์',
      category: IngredientCategory.packaged,
      visualKey: 'can_good',
      freshness: FreshnessStatus.fresh,
      suitableMethods: [PreservationMethodType.packagingStorage],
    ),
    IngredientModel(
      id: 'canned_bulging',
      nameTh: 'กระป๋องบวมพองผิดรูป',
      category: IngredientCategory.packaged,
      visualKey: 'can_bulging',
      freshness: FreshnessStatus.spoiled,
      spoilageSign: SpoilageSign.bulgingContainer,
      spoilageDescription:
          'ภาชนะบวมพองและมีก๊าซดัน เสี่ยงเชื้อ Clostridium botulinum อันตรายถึงชีวิต',
    ),
    IngredientModel(
      id: 'vacuum_pouch_good',
      nameTh: 'ถุงสุญญากาศปิดสนิทมีฉลาก',
      category: IngredientCategory.packaged,
      visualKey: 'pouch_good',
      freshness: FreshnessStatus.fresh,
      suitableMethods: [PreservationMethodType.packagingStorage],
    ),
  ];

  static IngredientModel byId(String id) {
    return catalog.firstWhere(
      (item) => item.id == id,
      orElse: () => catalog.first,
    );
  }
}
