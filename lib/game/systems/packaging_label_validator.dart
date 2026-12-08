import 'package:material_ui/material_ui.dart';

/// Result of validating manual adhesive label sticker placement on a container.
class LabelPlacementResult {
  const LabelPlacementResult({
    required this.sticker1Inside,
    required this.sticker2Inside,
    required this.isOverlapping,
  });

  final bool sticker1Inside;
  final bool sticker2Inside;
  final bool isOverlapping;

  /// Only true when both stickers lie completely within the container surface
  /// bounds AND do not overlap one another (!rect1.overlaps(rect2)).
  bool get isValidToSeal =>
      sticker1Inside && sticker2Inside && !isOverlapping;
}

/// Pure boundary and overlap validator for Level 7 manual sticker labeling.
class LabelPlacementValidator {
  LabelPlacementValidator._();

  /// Returns true when every edge of [sticker] lies inside [containerSurface].
  static bool isInside(Rect sticker, Rect containerSurface) {
    return sticker.left >= containerSurface.left &&
        sticker.right <= containerSurface.right &&
        sticker.top >= containerSurface.top &&
        sticker.bottom <= containerSurface.bottom;
  }

  /// Validates both stickers against [containerSurface] and checks for overlap.
  static LabelPlacementResult validate({
    required Rect containerSurface,
    required Rect sticker1,
    required Rect sticker2,
  }) {
    return LabelPlacementResult(
      sticker1Inside: isInside(sticker1, containerSurface),
      sticker2Inside: isInside(sticker2, containerSurface),
      isOverlapping: sticker1.overlaps(sticker2),
    );
  }
}
