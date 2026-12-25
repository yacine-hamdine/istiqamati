import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/core/theme/app_theme.dart';
import 'package:istiqamati/features/qibla_map/data/overpass_service.dart';
import 'package:istiqamati/features/qibla_map/domain/qibla_map_models.dart';
import 'package:istiqamati/features/qibla_map/presentation/qibla_map_providers.dart';
import 'package:istiqamati/features/qibla_map/presentation/widgets/place_detail_sheet.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// Privacy-first OpenStreetMap view powered by Overpass API + Drift 7-day
/// caching (`CachedPlacesTable`) with zero Google Maps billing or tracking.
class NearbyMapView extends ConsumerStatefulWidget {
  const NearbyMapView({
    required this.userLatitude,
    required this.userLongitude,
    this.expanded = false,
    this.onOpenFullScreen,
    super.key,
  });

  final double userLatitude;
  final double userLongitude;
  final bool expanded;
  final VoidCallback? onOpenFullScreen;

  @override
  ConsumerState<NearbyMapView> createState() => _NearbyMapViewState();
}

class _NearbyMapViewState extends ConsumerState<NearbyMapView> {
  final MapController _mapController = MapController();
  late final NetworkTileProvider _tileProvider;
  late LatLng _currentCenter;
  bool _refreshing = false;
  String? _errorNotice;

  @override
  void initState() {
    super.initState();
    _currentCenter = LatLng(widget.userLatitude, widget.userLongitude);
    // Allocate tile provider once so rebuilds do not leak `http.Client` pools.
    _tileProvider = NetworkTileProvider(
      // Mutable map literal required by flutter_map 8.4.0.
      headers: <String, String>{
        'User-Agent': OverpassService.userAgent,
      },
      silenceExceptions: true,
    );
  }

  @override
  void didUpdateWidget(covariant NearbyMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userLatitude != widget.userLatitude ||
        oldWidget.userLongitude != widget.userLongitude) {
      _currentCenter = LatLng(widget.userLatitude, widget.userLongitude);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        try {
          _mapController.move(_currentCenter, 13.5);
        } catch (_) {
          // Ignore if FlutterMap has not completed its initial layout yet.
        }
      });
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _refreshArea() async {
    if (_refreshing) return;
    final l10n = AppLocalizations.of(context);
    final radiusKm = ref.read(mapRadiusKmProvider);

    setState(() {
      _refreshing = true;
      _errorNotice = null;
    });

    try {
      await ref
          .read(nearbyPlacesRepositoryProvider)
          .refreshArea(
            lat: _currentCenter.latitude,
            lng: _currentCenter.longitude,
            radiusMeters: radiusKm * 1000,
          );
    } catch (_) {
      if (mounted) {
        setState(() => _errorNotice = l10n.mapOverpassErrorNotice);
      }
    } finally {
      if (mounted) {
        setState(() => _refreshing = false);
      }
    }
  }

  void _recenter() {
    final target = LatLng(widget.userLatitude, widget.userLongitude);
    _mapController.move(target, 14);
    setState(() => _currentCenter = target);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final mathSvc = ref.watch(qiblaMathServiceProvider);
    final activeFilter = ref.watch(mapFilterProvider);
    final radiusKm = ref.watch(mapRadiusKmProvider);
    final cachedAsync = ref.watch(cachedPlacesProvider);

    final allPlaces = cachedAsync.value ?? const <NearbyPlace>[];
    final filteredPlaces = allPlaces
        .where((p) => activeFilter.matches(p.category))
        .toList(growable: false);

    // Sort by distance from current map center
    final sortedWithDistance = filteredPlaces
        .map(
          (p) => (
            place: p,
            distKm: mathSvc.haversineDistanceKm(
              _currentCenter.latitude,
              _currentCenter.longitude,
              p.lat,
              p.lng,
            ),
          ),
        )
        .toList(growable: false)
      ..sort((a, b) => a.distKm.compareTo(b.distKm));

    final mapHeight = widget.expanded ? 340.0 : 260.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Filter chips ("All", "Mosques", "Halal Food", "Halal Shops")
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final filter in MapFilter.values) ...[
                ChoiceChip(
                  label: Text(_filterLabel(l10n, filter)),
                  selected: activeFilter == filter,
                  onSelected: (_) =>
                      ref.read(mapFilterProvider.notifier).select(filter),
                  selectedColor: cs.primaryContainer,
                  backgroundColor: cs.surface,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: activeFilter == filter
                        ? cs.onPrimaryContainer
                        : cs.onSurfaceVariant,
                  ),
                  side: BorderSide(
                    color: activeFilter == filter
                        ? cs.primary
                        : cs.outlineVariant,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
                const SizedBox(width: AppSpacing.xs + 2),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        // Radius selector + Refresh Area button (wraps cleanly on narrow FR/AR screens)
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final km in const <int>[2, 5, 10]) ...[
                  InkWell(
                    onTap: () =>
                        ref.read(mapRadiusKmProvider.notifier).select(km),
                    borderRadius: AppRadii.fullAll,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm + 2,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: radiusKm == km
                            ? cs.primaryContainer
                            : colors.surfaceContainer,
                        borderRadius: AppRadii.fullAll,
                        border: Border.all(
                          color: radiusKm == km
                              ? cs.primary
                              : cs.outlineVariant,
                        ),
                      ),
                      child: Text(
                        l10n.mapRadiusKm(km),
                        style: AppTheme.tabular(
                          TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: radiusKm == km
                                ? cs.onPrimaryContainer
                                : cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (km != 10) const SizedBox(width: AppSpacing.xs),
                ],
              ],
            ),
            FilledButton.tonalIcon(
              onPressed: _refreshing ? null : _refreshArea,
              style: FilledButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              ),
              icon: _refreshing
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh_rounded, size: 16),
              label: Text(
                _refreshing ? l10n.mapRefreshingArea : l10n.mapRefreshArea,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),

        if (_errorNotice != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: cs.secondary.withValues(alpha: 0.14),
              borderRadius: AppRadii.mdAll,
              border: Border.all(color: cs.secondary.withValues(alpha: 0.45)),
            ),
            child: Row(
              children: [
                Icon(Icons.cloud_off_rounded, size: 16, color: cs.secondary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    _errorNotice!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: cs.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],

        // Interactive OpenStreetMap card
        ClipRRect(
          borderRadius: AppRadii.lgAll,
          child: Container(
            height: mapHeight,
            decoration: BoxDecoration(
              color: colors.surfaceContainer,
              border: Border.all(color: cs.outlineVariant),
              borderRadius: AppRadii.lgAll,
            ),
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _currentCenter,
                    initialZoom: 13.5,
                    minZoom: 4,
                    maxZoom: 18,
                    onPositionChanged: (camera, _) {
                      _currentCenter = camera.center;
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      tileProvider: _tileProvider,
                    ),
                    MarkerLayer(
                      markers: [
                        // User location dot
                        Marker(
                          point: LatLng(
                            widget.userLatitude,
                            widget.userLongitude,
                          ),
                          width: 24,
                          height: 24,
                          child: Container(
                            decoration: BoxDecoration(
                              color: cs.primary.withValues(alpha: 0.22),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Container(
                                width: 11,
                                height: 11,
                                decoration: BoxDecoration(
                                  color: cs.primary,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: cs.onPrimary,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        // Mosque & Halal place markers
                        for (final item in sortedWithDistance)
                          Marker(
                            point: LatLng(item.place.lat, item.place.lng),
                            width: 34,
                            height: 34,
                            child: GestureDetector(
                              onTap: () => showPlaceDetailSheet(
                                context: context,
                                place: item.place,
                                distanceKm: item.distKm,
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  color:
                                      item.place.category ==
                                          PlaceCategory.mosque
                                      ? cs.primary
                                      : cs.secondary,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 1.8,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 4,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  switch (item.place.category) {
                                    PlaceCategory.mosque =>
                                      Icons.mosque_rounded,
                                    PlaceCategory.halalFood =>
                                      Icons.restaurant_rounded,
                                    PlaceCategory.halalShop =>
                                      Icons.storefront_rounded,
                                  },
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),

                // Offline Cached Area top-left badge
                PositionedDirectional(
                  top: AppSpacing.sm,
                  start: AppSpacing.sm,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: cs.surface.withValues(alpha: 0.92),
                      borderRadius: AppRadii.fullAll,
                      border: Border.all(color: cs.outlineVariant),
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
                          l10n.mapPlacesFoundCount(filteredPlaces.length),
                          style: AppTheme.tabular(
                            Theme.of(context).textTheme.labelSmall!.copyWith(
                              fontSize: 11,
                              color: cs.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Top-right map action buttons (recenter + optional expand)
                PositionedDirectional(
                  top: AppSpacing.sm,
                  end: AppSpacing.sm,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.onOpenFullScreen != null) ...[
                        _MapOverlayIconButton(
                          icon: Icons.open_in_full_rounded,
                          tooltip: l10n.mapFullScreenButton,
                          onTap: widget.onOpenFullScreen!,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                      ],
                      _MapOverlayIconButton(
                        icon: Icons.my_location_rounded,
                        tooltip: l10n.mapRecenterTooltip,
                        onTap: _recenter,
                      ),
                    ],
                  ),
                ),

                // OpenStreetMap Attribution Pill (bottom-right)
                PositionedDirectional(
                  bottom: AppSpacing.sm,
                  end: AppSpacing.sm,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: cs.surface.withValues(alpha: 0.92),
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
        const SizedBox(height: AppSpacing.md),

        // Nearby Cached Places List (usable offline even without tiles)
        if (sortedWithDistance.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: AppRadii.lgAll,
              border: Border.all(color: cs.outlineVariant),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.map_outlined,
                  size: 28,
                  color: cs.onSurfaceVariant,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.mapEmptyAreaHint,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: AppRadii.lgAll,
              border: Border.all(color: cs.outlineVariant),
            ),
            child: Column(
              children: [
                for (var i = 0; i < sortedWithDistance.length && i < 20; i++) ...[
                  if (i > 0) Divider(height: 1, color: cs.outlineVariant),
                  _CachedPlaceTile(
                    place: sortedWithDistance[i].place,
                    distanceKm: sortedWithDistance[i].distKm,
                    onTap: () => showPlaceDetailSheet(
                      context: context,
                      place: sortedWithDistance[i].place,
                      distanceKm: sortedWithDistance[i].distKm,
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  String _filterLabel(AppLocalizations l10n, MapFilter filter) {
    return switch (filter) {
      MapFilter.all => l10n.mapFilterAll,
      MapFilter.mosques => l10n.mapFilterMosques,
      MapFilter.halalFood => l10n.mapFilterHalalFood,
      MapFilter.halalShops => l10n.mapFilterHalalShops,
    };
  }
}

class _MapOverlayIconButton extends StatelessWidget {
  const _MapOverlayIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surface.withValues(alpha: 0.92),
      shape: CircleBorder(side: BorderSide(color: cs.outlineVariant)),
      child: IconButton(
        visualDensity: VisualDensity.compact,
        iconSize: 18,
        tooltip: tooltip,
        onPressed: onTap,
        icon: Icon(icon, color: cs.primary),
      ),
    );
  }
}

class _CachedPlaceTile extends StatelessWidget {
  const _CachedPlaceTile({
    required this.place,
    required this.distanceKm,
    required this.onTap,
  });

  final NearbyPlace place;
  final double distanceKm;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isMosque = place.category == PlaceCategory.mosque;
    final accent = isMosque ? cs.primary : cs.secondary;
    final icon = switch (place.category) {
      PlaceCategory.mosque => Icons.mosque_rounded,
      PlaceCategory.halalFood => Icons.restaurant_rounded,
      PlaceCategory.halalShop => Icons.storefront_rounded,
    };
    final distText = distanceKm < 1.0
        ? '${(distanceKm * 1000).round()} m'
        : '${distanceKm.toStringAsFixed(1)} km';

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: accent),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (place.address != null || place.openingHours != null)
                    Text(
                      place.address ?? place.openingHours!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              distText,
              style: AppTheme.tabular(
                Theme.of(context).textTheme.labelSmall!.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: cs.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
