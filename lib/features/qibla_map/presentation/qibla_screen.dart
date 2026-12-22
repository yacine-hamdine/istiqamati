import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/core/widgets/placeholder_feature_scaffold.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// Qibla Compass placeholder screen.
class QiblaScreen extends StatelessWidget {
  const QiblaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PlaceholderFeatureScaffold(
      title: l10n.routeQibla,
      subtitle: l10n.routeQiblaSubtitle,
      icon: Icons.explore_outlined,
    );
  }
}
