// Flutter UI: place card with image, rating, map, and favorite actions.
import 'package:flutter/material.dart';

import '../core/app_language.dart';
import '../models/place.dart';
import 'venture_ui.dart';

class PlaceCard extends StatelessWidget {
  const PlaceCard({
    super.key,
    required this.place,
    required this.language,
    required this.mapButtonLabel,
    required this.isFavorite,
    required this.onToggleFavorite,
    this.favoriteReason,
    this.onEditFavoriteReason,
    this.onOpenMap,
  });

  final Place place;
  final AppLanguage language;
  final String mapButtonLabel;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final String? favoriteReason;
  final VoidCallback? onEditFavoriteReason;
  final VoidCallback? onOpenMap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tag = place.tag(language);
    final age = place.age(language);
    final summary = _userVisibleSummary(place.summary(language));
    final reviewCount = place.userRatingsTotal;
    final imageUrl = place.imageUrl?.trim();
    final hasImage = imageUrl != null && imageUrl.isNotEmpty;
    final reason = favoriteReason?.trim() ?? '';

    return VenturePanel(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasImage) ...[
            _PlaceImage(imageUrl: imageUrl),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        place.name(language),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -.2,
                        ),
                      ),
                    ),
                    if (tag != null && tag.isNotEmpty)
                      _StatusPill(label: tag, emphasized: true),
                    IconButton(
                      onPressed: onToggleFavorite,
                      icon: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: isFavorite
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                if (place.isFeatured) ...[
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (place.isFeatured)
                        _StatusPill(
                          label: language == AppLanguage.ar
                              ? 'مميز'
                              : 'Featured',
                        ),
                    ],
                  ),
                ],
                if (place.rating != null || age != null) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 16,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (place.rating != null) ...[
                        _MetaItem(
                          icon: Icons.star_rate_rounded,
                          iconColor: Colors.amber.shade600,
                          label: reviewCount == null || reviewCount == 0
                              ? place.rating!.toStringAsFixed(1)
                              : '${place.rating!.toStringAsFixed(1)} ($reviewCount)',
                        ),
                      ],
                      if (age != null) ...[
                        _MetaItem(
                          icon: Icons.schedule_rounded,
                          iconColor: theme.colorScheme.primary,
                          label: age,
                        ),
                      ],
                    ],
                  ),
                ],
                if (summary.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          summary,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
                if (reason.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: .06),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.favorite_rounded,
                              size: 16,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                language == AppLanguage.ar
                                    ? 'سبب الإعجاب'
                                    : 'Why you liked it',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (onEditFavoriteReason != null)
                              IconButton(
                                onPressed: onEditFavoriteReason,
                                icon: const Icon(Icons.edit_outlined, size: 18),
                                visualDensity: VisualDensity.compact,
                                tooltip: language == AppLanguage.ar
                                    ? 'تعديل السبب'
                                    : 'Edit reason',
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(reason, style: theme.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FilledButton.icon(
                    onPressed: onOpenMap,
                    icon: const Icon(Icons.map_outlined),
                    label: Text(mapButtonLabel),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _userVisibleSummary(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty || _looksLikeCoordinates(trimmed)) return '';
    return trimmed;
  }

  bool _looksLikeCoordinates(String value) {
    final compact = value.trim();
    final coordinatePair = RegExp(
      r'^-?\d{1,2}(\.\d+)?\s*,\s*-?\d{1,3}(\.\d+)?$',
    );
    return coordinatePair.hasMatch(compact);
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, this.emphasized = false});

  final String label;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = emphasized
        ? theme.colorScheme.primary
        : theme.colorScheme.secondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: 4),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _PlaceImage extends StatelessWidget {
  const _PlaceImage({required this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    final imageCacheSize = (92 * devicePixelRatio).round();

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 92,
        height: 92,
        color: theme.colorScheme.surfaceContainerHighest,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              imageUrl!,
              fit: BoxFit.cover,
              cacheWidth: imageCacheSize,
              cacheHeight: imageCacheSize,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => Container(
                color: theme.colorScheme.primary.withValues(alpha: .1),
                child: Icon(
                  Icons.landscape_rounded,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: .18),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
