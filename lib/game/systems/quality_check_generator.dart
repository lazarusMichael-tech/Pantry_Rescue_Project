import 'dart:math';

import '../../models/ingredient.dart';
import '../../models/level.dart';

/// Generates randomized yet food-safety-accurate Quality Check inspection queues.
/// Ensures each playthrough always includes both safe items and spoiled items
/// (mold, bulging containers, discoloration, foul smell, slimy brine, gas bubbles).
class QualityCheckGenerator {
  QualityCheckGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  static const List<QualityCheckItem> _extraSpoilagePool = [
    QualityCheckItem(
      id: 'pool_mold_dried',
      nameTh: 'ผลไม้อบแห้งที่มีจุดราขาวเขียว',
      visualKey: 'banana',
      isSafe: false,
      spoilageSign: SpoilageSign.mold,
      observationHintTh: 'พบเส้นใยราสีขาวเขียวตามขอบชิ้นผลไม้จากความชื้นสะสม',
      explanationTh:
          'ถูกต้อง! เชื้อรามีเส้นใยแทรกลึกในเนื้ออาหาร ต้องทิ้งทั้งชิ้นทันที',
    ),
    QualityCheckItem(
      id: 'pool_bulging_pouch',
      nameTh: 'ถุงสุญญากาศบวมพองมีฟองก๊าซ',
      visualKey: 'can_bulging',
      isSafe: false,
      spoilageSign: SpoilageSign.bulgingContainer,
      observationHintTh: 'ถุงซีลพองตึงผิดปกติและมีฟองก๊าซดันอยู่ด้านใน',
      explanationTh:
          'อันตรายถึงชีวิต! ภาชนะบวมพองเสี่ยงเชื้อ Clostridium botulinum ห้ามเปิดชิมเด็ดขาด',
    ),
    QualityCheckItem(
      id: 'pool_slimy_pickle',
      nameTh: 'ผักดองที่น้ำขุ่นเป็นเมือก',
      visualKey: 'leafy_green',
      isSafe: false,
      spoilageSign: SpoilageSign.slimyBrine,
      observationHintTh: 'น้ำดองขุ่นขาวเป็นเมือกเหนียวและมีฝ้าขาวลอยหน้า',
      explanationTh:
          'คัดทิ้งถูกต้อง! น้ำดองขุ่นเป็นเมือกแสดงว่าภาชนะไม่สะอาดหรือเกิดการบูดเสีย',
    ),
    QualityCheckItem(
      id: 'pool_discolor_ferment',
      nameTh: 'อาหารหมักเปลี่ยนเป็นสีชมพูคล้ำ',
      visualKey: 'cabbage',
      isSafe: false,
      spoilageSign: SpoilageSign.discoloration,
      observationHintTh: 'มีคราบสีชมพูคล้ำและกลิ่นเหม็นเน่าแทนกลิ่นเปรี้ยวหอม',
      explanationTh:
          'ยอดเยี่ยม! สีชมพู/ดำและกลิ่นเหม็นเน่าเป็นสัญญาณเชื้อก่อโรคปนเปื้อน',
    ),
    QualityCheckItem(
      id: 'pool_gas_jam',
      nameTh: 'แยมผลไม้แยกชั้นมีฟองปุด',
      visualKey: 'tomato',
      isSafe: false,
      spoilageSign: SpoilageSign.gasBubbles,
      observationHintTh: 'น้ำเชื่อมแยกชั้นและมีฟองก๊าซปุดขึ้นพร้อมกลิ่นบูดเปรี้ยว',
      explanationTh:
          'ถูกต้อง! ฟองก๊าซในแยมบ่งชี้การหมักบูดของจุลินทรีย์ ห้ามแจกจ่าย',
    ),
    QualityCheckItem(
      id: 'pool_foul_fish',
      nameTh: 'ปลาตากแห้งชื้นมีกลิ่นอับเน่า',
      visualKey: 'fish',
      isSafe: false,
      spoilageSign: SpoilageSign.foulSmell,
      observationHintTh: 'เนื้อนิ่มชื้น มีกลิ่นเหม็นอับและร่องรอยแมลงวันตอม',
      explanationTh:
          'ปลอดภัยไว้ก่อน! อาหารตากแห้งที่อับชื้นหรือแมลงตอมต้องคัดทิ้งทันที',
    ),
  ];

  static const List<QualityCheckItem> _extraSafePool = [
    QualityCheckItem(
      id: 'pool_safe_pouch',
      nameTh: 'ชุดอาหารแห้งซีลสุญญากาศมีฉลากชัด',
      visualKey: 'pouch_good',
      isSafe: true,
      spoilageSign: SpoilageSign.none,
      observationHintTh: 'ถุงแนบสนิท ไม่บวม ไม่รั่วซึม ระบุวันผลิตครบถ้วน',
      explanationTh: 'ผ่านเกณฑ์! สะอาด ปลอดภัย และพร้อมส่งมอบ',
    ),
    QualityCheckItem(
      id: 'pool_safe_can',
      nameTh: 'กระป๋องเสบียงสภาพเรียบสมบูรณ์',
      visualKey: 'can_good',
      isSafe: true,
      spoilageSign: SpoilageSign.none,
      observationHintTh: 'ตัวกระป๋องไม่บุบ ไม่บวม ไม่มีสนิม ฉลากวันหมดอายุชัดเจน',
      explanationTh: 'ผ่านเกณฑ์มาตรฐาน อย. พร้อมจัดเก็บตามหลัก FIFO',
    ),
  ];

  /// Builds a randomized inspection list for [level] while preserving every
  /// curriculum-specific item defined on the level.
  List<QualityCheckItem> generateForLevel(LevelModel level) {
    final result = List<QualityCheckItem>.from(level.qualityCheckItems);
    final desiredCount = level.levelNumber >= 9 ? 4 : 3;

    // Pick relevant spoiled/safe bonus items matching the level's preservation method
    final candidateSpoiled = _relevantSpoiledForMethod(level.primaryMethod)
        .where((item) => !result.any((existing) => existing.spoilageSign == item.spoilageSign))
        .toList();

    if (result.length < desiredCount && candidateSpoiled.isNotEmpty) {
      result.add(candidateSpoiled[_random.nextInt(candidateSpoiled.length)]);
    }

    while (result.length < desiredCount) {
      final pool = _random.nextBool() ? _extraSafePool : _extraSpoilagePool;
      final candidate = pool[_random.nextInt(pool.length)];
      if (!result.any((e) => e.id == candidate.id)) {
        result.add(candidate);
      } else {
        break;
      }
    }

    // Guarantee at least 1 safe and 1 spoiled item, then shuffle order
    if (!result.any((e) => e.isSafe)) {
      result.add(_extraSafePool.first);
    }
    if (!result.any((e) => !e.isSafe)) {
      result.add(_extraSpoilagePool.first);
    }

    result.shuffle(_random);
    return List.unmodifiable(result);
  }

  List<QualityCheckItem> _relevantSpoiledForMethod(PreservationMethodType method) {
    switch (method) {
      case PreservationMethodType.dehydration:
        return _extraSpoilagePool
            .where((e) =>
                e.spoilageSign == SpoilageSign.mold ||
                e.spoilageSign == SpoilageSign.bulgingContainer)
            .toList();
      case PreservationMethodType.sunDrying:
        return _extraSpoilagePool
            .where((e) =>
                e.spoilageSign == SpoilageSign.foulSmell ||
                e.spoilageSign == SpoilageSign.mold)
            .toList();
      case PreservationMethodType.pickling:
        return _extraSpoilagePool
            .where((e) =>
                e.spoilageSign == SpoilageSign.slimyBrine ||
                e.spoilageSign == SpoilageSign.mold)
            .toList();
      case PreservationMethodType.fermentation:
        return _extraSpoilagePool
            .where((e) =>
                e.spoilageSign == SpoilageSign.discoloration ||
                e.spoilageSign == SpoilageSign.gasBubbles)
            .toList();
      case PreservationMethodType.heatProcessing:
        return _extraSpoilagePool
            .where((e) =>
                e.spoilageSign == SpoilageSign.gasBubbles ||
                e.spoilageSign == SpoilageSign.mold)
            .toList();
      case PreservationMethodType.packagingStorage:
        return _extraSpoilagePool
            .where((e) =>
                e.spoilageSign == SpoilageSign.bulgingContainer ||
                e.spoilageSign == SpoilageSign.mold)
            .toList();
    }
  }
}
