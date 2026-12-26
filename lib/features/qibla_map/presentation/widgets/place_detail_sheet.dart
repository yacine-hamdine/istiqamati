import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:istiqamati/core/theme/app_theme.dart';
import 'package:istiqamati/features/qibla_map/domain/qibla_map_models.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// Opens a modal bottom sheet displaying mosque / halal place details with
/// external Maps / Navigation handoff via `geo:` URI.
Future<void> showPlaceDetailSheet({
  required BuildContext context,
  required NearbyPlace place,
  required double distanceKm,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
    ),
    builder: (ctx) => _PlaceDetailSheet(
      place: place,
      distanceKm: distanceKm,
    ),
  );
}

class _PlaceDetailSheet extends StatelessWidget {
  const _PlaceDetailSheet({
    required this.place,
    required this.distanceKm,
  });

  final NearbyPlace place;
  final double distanceKm;

  Future<void> _openExternalMaps(BuildContext context) async {
    final encodedLabel = Uri.encodeQueryComponent(place.name);
    final geoUri = Uri.parse(
      'geo:${place.lat},${place.lng}?q=${place.lat},${place.lng}($encodedLabel)',
    );
    final osmFallback = Uri.parse(
      'https://www.openstreetmap.org/?mlat=${place.lat}&mlon=${place.lng}#map=17/${place.lat}/${place.lng}',
    );

    try {
      final launched = await launchUrl(
        geoUri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        await launchUrl(osmFallback, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      try {
        await launchUrl(osmFallback, mode: LaunchMode.externalApplication);
      } catch (_) {
        // Ignore if no handler exists.
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final colors = context.appColors;

    final isMosque = place.category == PlaceCategory.mosque;
    final badgeColor = isMosque ? cs.primary : cs.secondary;
    final typeLabel = switch (place.category) {
      PlaceCategory.mosque => l10n.mapPlaceTypeMosque,
      PlaceCategory.halalFood => l10n.mapPlaceTypeHalalFood,
      PlaceCategory.halalShop => l10n.mapPlaceTypeHalalShop,
    };
    final typeIcon = switch (place.category) {
      PlaceCategory.mosque => Icons.mosque_rounded,
      PlaceCategory.halalFood => Icons.restaurant_rounded,
      PlaceCategory.halalShop => Icons.storefront_rounded,
    };

    final distanceLabel = distanceKm < 1.0
        ? l10n.mapDistanceAwayMeters((distanceKm * 1000).round())
        : l10n.mapDistanceAwayKm(distanceKm.toStringAsFixed(1));

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          0,
          AppSpacing.xl,
          AppSpacing.xxl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: badgeColor.withValues(alpha: 0.14),
                      borderRadius: AppRadii.fullAll,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(typeIcon, size: 14, color: badgeColor),
                        const SizedBox(width: AppSpacing.xs),
                        Flexible(
                          child: Text(
                            typeLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: badgeColor,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  distanceLabel,
                  style: AppTheme.tabular(
                    Theme.of(context).textTheme.labelSmall!.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              place.name,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            if (place.address != null || place.openingHours != null) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: colors.surfaceContainer,
                  borderRadius: AppRadii.mdAll,
                  border: Border.all(color: cs.outlineVariant),
                ),
                child: Column(
                  children: [
                    if (place.address != null)
                      _DetailInfoRow(
                        icon: Icons.location_on_outlined,
                        label: l10n.mapAddressLabel,
                        value: place.address!,
                      ),
                    if (place.address != null && place.openingHours != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Divider(height: 1, color: cs.outlineVariant),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    if (place.openingHours != null)
                      _DetailInfoRow(
                        icon: Icons.schedule_rounded,
                        label: l10n.mapOpeningHoursLabel,
                        value: place.openingHours!,
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: () => _openExternalMaps(context),
              icon: const Icon(Icons.directions_rounded, size: 18),
              label: Text(l10n.mapOpenInExternalMaps),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailInfoRow extends StatelessWidget {
  const _DetailInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: cs.primary),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
