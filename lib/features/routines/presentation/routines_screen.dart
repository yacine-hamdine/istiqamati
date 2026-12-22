import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/core/widgets/placeholder_feature_scaffold.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// Routines tab placeholder for the Istiqama habit tracker.
class RoutinesScreen extends StatelessWidget {
  const RoutinesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PlaceholderFeatureScaffold(
      title: l10n.navRoutines,
      subtitle: l10n.appTagline,
      icon: Icons.check_circle_rounded,
    );
  }
}
