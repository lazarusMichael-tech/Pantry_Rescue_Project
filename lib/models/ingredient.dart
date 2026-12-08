/// Categories for pantry rescue ingredients and containers.
enum IngredientCategory {
  fruit,
  vegetable,
  protein,
  dairy,
  packaged,
}

/// Freshness state affecting preparation & quality inspection.
enum FreshnessStatus {
  fresh,
  ripeRescue,
  unwashed,
  spoiled,
}

/// Visible or sensory spoilage indicators aligned with food safety curriculum.
enum SpoilageSign {
  none,
  mold,
  discoloration,
  foulSmell,
  slimyBrine,
  gasBubbles,
  bulgingContainer,
}

/// Six core preservation & storage topics from Curriculum Group 3.
enum PreservationMethodType {
  dehydration,
  sunDrying,
  pickling,
  fermentation,
  heatProcessing,
  packagingStorage,
}

extension PreservationMethodTypeX on PreservationMethodType {
  String get labelTh {
    switch (this) {
      case PreservationMethodType.dehydration:
        return 'การอบแห้ง';
      case PreservationMethodType.sunDrying:
        return 'การตากแห้ง';
      case PreservationMethodType.pickling:
        return 'การดอง';
      case PreservationMethodType.fermentation:
        return 'การหมัก';
      case PreservationMethodType.heatProcessing:
        return 'การแปรรูป/กวน';
      case PreservationMethodType.packagingStorage:
        return 'บรรจุภัณฑ์และคลังเสบียง';
    }
  }
}

/// Data model representing an ingredient or packaged food item.
class IngredientModel {
  const IngredientModel({
    required this.id,
    required this.nameTh,
    required this.category,
    required this.visualKey,
    this.assetPath,
    this.freshness = FreshnessStatus.fresh,
    this.spoilageSign = SpoilageSign.none,
    this.spoilageDescription = '',
    this.suitableMethods = const [],
  });

  final String id;
  final String nameTh;
  final IngredientCategory category;

  /// Key used by CustomPainter renderer (decoupled from game logic).
  final String visualKey;

  /// Optional future PNG sprite asset path (e.g., 'assets/images/banana.png').
  final String? assetPath;

  final FreshnessStatus freshness;
  final SpoilageSign spoilageSign;
  final String spoilageDescription;
  final List<PreservationMethodType> suitableMethods;

  bool get isSpoiled =>
      freshness == FreshnessStatus.spoiled || spoilageSign != SpoilageSign.none;

  /// Neutral food label shown on the prep tray so spoiled items don't give away
  /// the inspection answer in text.
  String get trayLabelTh {
    switch (id) {
      case 'banana_moldy':
        return 'กล้วยน้ำว้า';
      case 'fish_spoiled':
        return 'ปลา';
      case 'tomato_moldy':
        return 'มะเขือเทศ';
      case 'canned_bulging':
        return 'อาหารกระป๋อง';
      default:
        return nameTh;
    }
  }

  /// Sensory observation clue revealed when a player taps an item on the tray.
  String get inspectionClueTh {
    switch (spoilageSign) {
      case SpoilageSign.mold:
        return 'สังเกตผิวอาหาร: พบจุดสีดำ/เขียวและเส้นใยสีขาวขึ้นบนผิว';
      case SpoilageSign.foulSmell:
        return 'สังเกตลักษณะ: สีหม่นคล้ำ มีกลิ่นเหม็นผิดปกติและตาขุ่น';
      case SpoilageSign.bulgingContainer:
        return 'สังเกตภาชนะ: ตัวกระป๋อง/ถุงบวมพองผิดรูป ฝาโก่งตึง';
      case SpoilageSign.discoloration:
        return 'สังเกตสี: สีเปลี่ยนคล้ำผิดธรรมชาติจากปกติ';
      case SpoilageSign.slimyBrine:
        return 'สังเกตลักษณะ: ผิวและน้ำรอบๆ ขุ่นเป็นเมือกผิดปกติ';
      case SpoilageSign.gasBubbles:
        return 'สังเกตลักษณะ: มีฟองก๊าซผิดปกติและแยกชั้น';
      case SpoilageSign.none:
        return 'สังเกตลักษณะ: สีสดตามธรรมชาติ สะอาด ไม่มีรอยรา ไม่มีกลิ่นผิดปกติ';
    }
  }
}
