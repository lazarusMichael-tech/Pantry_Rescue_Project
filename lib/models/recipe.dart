import 'ingredient.dart';

/// Model for a safe preservation recipe or rescue kit workflow.
class RecipeModel {
  const RecipeModel({
    required this.id,
    required this.titleTh,
    required this.methodType,
    required this.ingredientIds,
    required this.safeStepsTh,
    required this.safetyRuleTh,
  });

  final String id;
  final String titleTh;
  final PreservationMethodType methodType;
  final List<String> ingredientIds;
  final List<String> safeStepsTh;
  final String safetyRuleTh;
}

/// Educational encyclopedia entry derived from docs/03_Encyclopedia_References_and_Tasks.md.
class PreservationGuide {
  const PreservationGuide({
    required this.id,
    required this.number,
    required this.titleTh,
    required this.titleEn,
    required this.methodType,
    required this.visualKey,
    required this.scientificPrinciple,
    required this.examples,
    required this.precautionsAndSpoilage,
    required this.safeTips,
  });

  final String id;
  final int number;
  final String titleTh;
  final String titleEn;
  final PreservationMethodType methodType;
  final String visualKey;
  final String scientificPrinciple;
  final List<String> examples;
  final String precautionsAndSpoilage;
  final List<String> safeTips;
}

/// Academic / regulatory reference citation shown in Encyclopedia & Credits.
class ReferenceSource {
  const ReferenceSource({
    required this.id,
    required this.organization,
    required this.details,
  });

  final String id;
  final String organization;
  final String details;
}
