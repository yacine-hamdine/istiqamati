import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/core/router/app_router.dart';
import 'package:istiqamati/core/widgets/placeholder_feature_scaffold.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// Tools tab placeholder linking to Qibla Compass, Nearby Map, and Calendar.
class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PlaceholderFeatureScaffold(
      title: l10n.navTools,
      subtitle: l10n.commonOffline,
      icon: Icons.explore_rounded,
      quickLinks: <FeatureQuickLink>[
        FeatureQuickLink(
          icon: Icons.explore_outlined,
          title: l10n.routeQibla,
          subtitle: l10n.routeQiblaSubtitle,
          route: AppRoutes.qibla,
        ),
        FeatureQuickLink(
          icon: Icons.map_outlined,
          title: l10n.routeMap,
          subtitle: l10n.routeMapSubtitle,
          route: AppRoutes.map,
        ),
        FeatureQuickLink(
          icon: Icons.calendar_month_outlined,
          title: l10n.routeCalendar,
          subtitle: l10n.routeCalendarSubtitle,
          route: AppRoutes.calendar,
        ),
      ],
    );
  }
}
