import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/core/widgets/placeholder_feature_scaffold.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// Adhkar (daily supplications) placeholder screen.
class AdhkarScreen extends StatelessWidget {
  const AdhkarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PlaceholderFeatureScaffold(
      title: l10n.routeAdhkar,
      subtitle: l10n.routeAdhkarSubtitle,
      icon: Icons.volunteer_activism_outlined,
    );
  }
}
