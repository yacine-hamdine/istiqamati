import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/core/router/app_router.dart';
import 'package:istiqamati/core/theme/app_theme.dart';
import 'package:istiqamati/features/prayer/domain/prayer_models.dart';
import 'package:istiqamati/features/prayer/presentation/city_picker_sheet.dart';
import 'package:istiqamati/features/qibla_map/domain/qibla_map_models.dart';
import 'package:istiqamati/features/qibla_map/presentation/qibla_map_providers.dart';
import 'package:istiqamati/features/qibla_map/presentation/widgets/nearby_map_view.dart';
import 'package:istiqamati/features/qibla_map/presentation/widgets/qibla_compass_card.dart';
import 'package:istiqamati/features/settings/presentation/user_settings_provider.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

enum _ToolsTab { compass, map }

/// Tools tab matching Stitch Screen 4B
/// (`docs/design/istiqamati_qibla_compass_nearby_map/code.html`):
/// - Header with city/latitude pill & Hijri Calendar shortcut
/// - Segmented Switch: Qibla Compass | Mosques & Halal Map
/// - Compass view with compact cached-places preview card
/// - Interactive privacy-first OpenStreetMap / Overpass view
class ToolsScreen extends ConsumerStatefulWidget {
  const ToolsScreen({super.key});

  @override
  ConsumerState<ToolsScreen> createState() => _ToolsScreenState();
}

class _ToolsScreenState extends ConsumerState<ToolsScreen> {
  _ToolsTab _selectedTab = _ToolsTab.compass;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final settings = ref.watch(userSettingsProvider).value;

    final lat = settings?.latitude ?? CityLocation.algiersDefault.latitude;
    final lng = settings?.longitude ?? CityLocation.algiersDefault.longitude;
    final cityName = settings?.cityName ?? CityLocation.algiersDefault.name;
    final latBadge = '${lat.abs().toStringAsFixed(2)}° ${lat >= 0 ? 'N' : 'S'}';
    final cachedCount =
        ref.watch(cachedPlacesProvider).value?.length ?? 0;
    final activeFilter = ref.watch(mapFilterProvider);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header & Segmented Switch
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.lg,
                  AppSpacing.xl,
                  AppSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.navTools,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Flexible(
                          child: InkWell(
                            onTap: () => showCityPickerSheet(context),
                            borderRadius: AppRadii.fullAll,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppSpacing.xs,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.location_on_outlined,
                                    size: 14,
                                    color: cs.primary,
                                  ),
                                  const SizedBox(width: 3),
                                  Flexible(
                                    child: Text(
                                      '$cityName • $latBadge',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTheme.tabular(
                                        Theme.of(context).textTheme.labelSmall!
                                            .copyWith(
                                              color: cs.onSurfaceVariant,
                                            ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Segmented Switch: Qibla Compass | Mosques & Halal Map
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainer,
                        borderRadius: AppRadii.mdAll,
                        border: Border.all(color: cs.outlineVariant),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _ToolsSegmentButton(
                              label: l10n.routeQibla,
                              selected: _selectedTab == _ToolsTab.compass,
                              onTap: () => setState(
                                () => _selectedTab = _ToolsTab.compass,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: _ToolsSegmentButton(
                              label: l10n.routeMap,
                              selected: _selectedTab == _ToolsTab.map,
                              onTap: () =>
                                  setState(() => _selectedTab = _ToolsTab.map),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Body content
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                0,
                AppSpacing.xl,
                AppSpacing.xxxl,
              ),
              sliver: SliverToBoxAdapter(
                child: _selectedTab == _ToolsTab.compass
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          QiblaCompassCard(
                            latitude: lat,
                            longitude: lng,
                          ),
                          const SizedBox(height: AppSpacing.lg),

                          // Compact Nearby Mosques & Halal preview card (Screen 4B)
                          _NearbyPreviewCard(
                            cachedCount: cachedCount,
                            activeFilter: activeFilter,
                            onSelectFilter: (f) {
                              ref.read(mapFilterProvider.notifier).select(f);
                              setState(() => _selectedTab = _ToolsTab.map);
                            },
                            onOpenMapTab: () =>
                                setState(() => _selectedTab = _ToolsTab.map),
                          ),
                          const SizedBox(height: AppSpacing.md),

                          // Quick link to Hijri Calendar
                          Material(
                            color: cs.surface,
                            borderRadius: AppRadii.lgAll,
                            child: InkWell(
                              onTap: () => context.push(AppRoutes.calendar),
                              borderRadius: AppRadii.lgAll,
                              child: Container(
                                padding: const EdgeInsets.all(AppSpacing.lg),
                                decoration: BoxDecoration(
                                  borderRadius: AppRadii.lgAll,
                                  border: Border.all(color: cs.outlineVariant),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: cs.primaryContainer,
                                        borderRadius: AppRadii.mdAll,
                                      ),
                                      child: Icon(
                                        Icons.calendar_month_outlined,
                                        size: 20,
                                        color: cs.onPrimaryContainer,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.md),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            l10n.routeCalendar,
                                            style: Theme.of(
                                              context,
                                            ).textTheme.titleSmall,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            l10n.routeCalendarSubtitle,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  color: cs.onSurfaceVariant,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : NearbyMapView(
                        userLatitude: lat,
                        userLongitude: lng,
                        onOpenFullScreen: () => context.push(AppRoutes.map),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToolsSegmentButton extends StatelessWidget {
  const _ToolsSegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: selected ? cs.surface : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadii.sm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.sm,
            horizontal: AppSpacing.sm,
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: selected ? cs.primary : cs.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _NearbyPreviewCard extends StatelessWidget {
  const _NearbyPreviewCard({
    required this.cachedCount,
    required this.activeFilter,
    required this.onSelectFilter,
    required this.onOpenMapTab,
  });

  final int cachedCount;
  final MapFilter activeFilter;
  final ValueChanged<MapFilter> onSelectFilter;
  final VoidCallback onOpenMapTab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final colors = context.appColors;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: AppRadii.lgAll,
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.routeMap,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceContainer,
                  borderRadius: AppRadii.fullAll,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.offline_pin_rounded,
                      size: 13,
                      color: cs.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      l10n.mapOfflineCachedArea,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontSize: 10,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs + 2,
            runSpacing: AppSpacing.xs,
            children: [
              for (final f in const <MapFilter>[
                MapFilter.mosques,
                MapFilter.halalFood,
                MapFilter.halalShops,
              ])
                ActionChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    switch (f) {
                      MapFilter.mosques => l10n.mapFilterMosques,
                      MapFilter.halalFood => l10n.mapFilterHalalFood,
                      MapFilter.halalShops => l10n.mapFilterHalalShops,
                      MapFilter.all => l10n.mapFilterAll,
                    },
                    style: TextStyle(
                      fontSize: 12,
                      color: activeFilter == f
                          ? cs.onPrimaryContainer
                          : cs.onSurfaceVariant,
                    ),
                  ),
                  backgroundColor: activeFilter == f
                      ? cs.primaryContainer
                      : cs.surface,
                  side: BorderSide(
                    color: activeFilter == f ? cs.primary : cs.outlineVariant,
                  ),
                  onPressed: () => onSelectFilter(f),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          InkWell(
            onTap: onOpenMapTab,
            borderRadius: AppRadii.mdAll,
            child: Container(
              constraints: const BoxConstraints(minHeight: 116),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.xl + AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: colors.surfaceContainer,
                borderRadius: AppRadii.mdAll,
                border: Border.all(color: cs.outlineVariant),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.map_outlined,
                          size: 30,
                          color: cs.primary,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          cachedCount > 0
                              ? l10n.mapPlacesFoundCount(cachedCount)
                              : l10n.mapEmptyAreaHint,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PositionedDirectional(
                    bottom: -AppSpacing.lg,
                    end: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: cs.surface,
                        borderRadius: BorderRadius.circular(AppRadii.sm),
                        border: Border.all(color: cs.outlineVariant),
                      ),
                      child: Text(
                        l10n.mapAttribution,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontSize: 10,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
