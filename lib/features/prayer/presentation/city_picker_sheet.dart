import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/core/theme/app_theme.dart';
import 'package:istiqamati/features/prayer/domain/prayer_models.dart';
import 'package:istiqamati/features/prayer/presentation/prayer_providers.dart';
import 'package:istiqamati/features/settings/presentation/user_settings_provider.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// Opens the offline city picker & GPS auto-detect bottom sheet.
Future<void> showCityPickerSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _CityPickerSheet(),
  );
}

class _CityPickerSheet extends ConsumerStatefulWidget {
  const _CityPickerSheet();

  @override
  ConsumerState<_CityPickerSheet> createState() => _CityPickerSheetState();
}

class _CityPickerSheetState extends ConsumerState<_CityPickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  bool _isDetectingGps = false;
  String? _gpsError;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _selectCity(CityLocation city) async {
    final repo = ref.read(userSettingsRepositoryProvider);
    await repo.updateLocation(
      latitude: city.latitude,
      longitude: city.longitude,
      cityName: city.name,
    );
    final updated = await repo.getSettings();
    await ref
        .read(adhanNotificationServiceProvider)
        .scheduleRollingWindow(settings: updated);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _useGps() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _isDetectingGps = true;
      _gpsError = null;
    });

    final detected = await ref
        .read(locationServiceProvider)
        .detectCurrentLocation();
    if (!mounted) return;

    if (detected == null) {
      setState(() {
        _isDetectingGps = false;
        _gpsError = l10n.locationGpsUnavailable;
      });
      return;
    }

    await _selectCity(detected);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final localeCode = Localizations.localeOf(context).languageCode;
    final asyncCities = ref.watch(offlineCitiesProvider);
    final query = _searchController.text.trim().toLowerCase();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (_, scrollController) {
        return Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.xl,
            0,
            AppSpacing.xl,
            AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(l10n.locationSelectCity, style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.locationOfflineCitiesHint,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _isDetectingGps ? null : _useGps,
                  icon: _isDetectingGps
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location_rounded, size: 18),
                  label: Text(
                    _isDetectingGps ? l10n.locationDetecting : l10n.locationUseGps,
                  ),
                ),
              ),
              if (_gpsError != null) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _gpsError!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.secondary,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: l10n.locationSearchHint,
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: asyncCities.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (_, _) => Center(
                    child: Text(l10n.locationGpsUnavailable),
                  ),
                  data: (cities) {
                    final filtered = query.isEmpty
                        ? cities
                        : cities
                              .where(
                                (c) =>
                                    c.name.toLowerCase().contains(query) ||
                                    c.country.toLowerCase().contains(query) ||
                                    c.nameAr.contains(query),
                              )
                              .toList(growable: false);
                    return ListView.separated(
                      controller: scrollController,
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (_, index) {
                        final city = filtered[index];
                        return ListTile(
                          leading: Icon(
                            Icons.location_on_outlined,
                            color: colorScheme.primary,
                          ),
                          title: Text(
                            city.displayName(localeCode),
                            style: theme.textTheme.titleSmall,
                          ),
                          subtitle: Text(
                            city.country,
                            style: theme.textTheme.bodySmall,
                          ),
                          trailing: Text(
                            city.countryCode,
                            style: theme.textTheme.labelSmall,
                          ),
                          onTap: () => _selectCity(city),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
