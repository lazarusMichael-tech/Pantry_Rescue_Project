import 'package:material_ui/material_ui.dart';

import '../models/ingredient.dart';
import '../utils/game_constants.dart';
import 'cartoon_visuals.dart';

/// Reusable cartoon card displaying an ingredient icon, Thai name, and optional tag.
class IngredientCard extends StatelessWidget {
  const IngredientCard({
    super.key,
    required this.nameTh,
    required this.visualKey,
    this.assetPath,
    this.spoilageSign = SpoilageSign.none,
    this.subtitle,
    this.badgeText,
    this.badgeColor = GameColors.greenPrimary,
    this.isSelected = false,
    this.onTap,
  });

  final String nameTh;
  final String visualKey;
  final String? assetPath;
  final SpoilageSign spoilageSign;
  final String? subtitle;
  final String? badgeText;
  final Color badgeColor;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isSelected ? GameColors.yellowSoft : GameColors.creamCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? GameColors.orangePrimary : GameColors.woodWarm,
              width: isSelected ? 2.5 : 1.5,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CartoonFoodIcon(
                visualKey: visualKey,
                assetPath: assetPath,
                spoilageSign: spoilageSign,
                size: 46,
              ),
              const SizedBox(height: 4),
              Text(
                nameTh,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: GameColors.textDark,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (subtitle != null && subtitle!.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: GameColors.textMuted,
                    fontSize: 10,
                  ),
                ),
              ],
              if (badgeText != null) ...[
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    badgeText!,
                    style: TextStyle(
                      color: badgeColor,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
