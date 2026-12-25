import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/core/theme/app_theme.dart';
import 'package:istiqamati/features/prayer/domain/prayer_models.dart';
import 'package:istiqamati/features/prayer/presentation/city_picker_sheet.dart';
import 'package:istiqamati/features/qibla_map/presentation/widgets/qibla_compass_card.dart';
import 'package:istiqamati/features/settings/presentation/user_settings_provider.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// Standalone Qibla Compass screen reachable at `/tools/qibla`.
class QiblaScreen extends ConsumerWidget {
  const QiblaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final settings = ref.watch(userSettingsProvider).value;
    final lat = settings?.latitude ?? CityLocation.algiersDefault.latitude;
    final lng = settings?.longitude ?? CityLocation.algiersDefault.longitude;
    final cityName = settings?.cityName ?? CityLocation.algiersDefault.name;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.routeQibla,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              cityName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.toolsChangeLocation,
            icon: const Icon(Icons.location_on_outlined),
            onPressed: () => showCityPickerSheet(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        children: [
          QiblaCompassCard(
            latitude: lat,
            longitude: lng,
          ),
        ],
      ),
    );
  }
}
