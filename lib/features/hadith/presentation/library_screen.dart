import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/core/router/app_router.dart';
import 'package:istiqamati/core/widgets/placeholder_feature_scaffold.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// Library tab placeholder linking to Adhkar, 99 Names of Allah, and History.
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return PlaceholderFeatureScaffold(
      title: l10n.navLibrary,
      subtitle: l10n.commonOffline,
      icon: Icons.auto_stories_rounded,
      quickLinks: <FeatureQuickLink>[
        FeatureQuickLink(
          icon: Icons.volunteer_activism_outlined,
          title: l10n.routeAdhkar,
          subtitle: l10n.routeAdhkarSubtitle,
          route: AppRoutes.adhkar,
        ),
        FeatureQuickLink(
          icon: Icons.auto_awesome_outlined,
          title: l10n.routeNamesOfAllah,
          subtitle: l10n.routeNamesOfAllahSubtitle,
          route: AppRoutes.namesOfAllah,
          accentColor: colorScheme.secondary,
        ),
        FeatureQuickLink(
          icon: Icons.history_edu_outlined,
          title: l10n.routeHistory,
          subtitle: l10n.routeHistorySubtitle,
          route: AppRoutes.history,
        ),
      ],
    );
  }
}
