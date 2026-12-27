import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/cosmos_colors.dart';
import 'jwst_hex_badge.dart';

class CosmicImageBanner extends StatelessWidget {
  const CosmicImageBanner({
    super.key,
    required this.imageUrl,
    this.height = 140,
    this.badgeText,
    this.accentColor = CosmosColors.jwstGold,
    this.onTap,
  });

  final String? imageUrl;
  final double height;
  final String? badgeText;
  final Color accentColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.1,
          colors: [
            accentColor.withValues(alpha: 0.16),
            CosmosColors.deepVoid,
          ],
        ),
      ),
      alignment: Alignment.center,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.satellite_alt_rounded,
            size: 16,
            color: accentColor.withValues(alpha: 0.7),
          ),
          const SizedBox(width: 8),
          const Text(
            'Archivo NASA',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: CosmosColors.textSecondary,
            ),
          ),
        ],
      ),
    );

    final content = ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (imageUrl != null && imageUrl!.isNotEmpty)
              CachedNetworkImage(
                imageUrl: imageUrl!,
                fit: BoxFit.cover,
                placeholder: (_, _) => Container(
                  color: CosmosColors.observatorySurface,
                  alignment: Alignment.center,
                  child: const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: CosmosColors.jwstGold,
                    ),
                  ),
                ),
                errorWidget: (_, _, _) => fallback,
              )
            else
              fallback,
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    CosmosColors.deepVoid.withValues(alpha: 0.65),
                  ],
                ),
              ),
            ),
            if (badgeText != null)
              Positioned(
                top: 8,
                right: 8,
                child: JwstHexBadge(
                  label: badgeText!,
                  color: accentColor,
                ),
              ),
          ],
        ),
      ),
    );

    if (onTap == null) return content;
    return GestureDetector(onTap: onTap, child: content);
  }
}
