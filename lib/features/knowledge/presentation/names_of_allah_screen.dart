import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/core/widgets/placeholder_feature_scaffold.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// 99 Names of Allah (Asma ul-Husna) placeholder screen.
class NamesOfAllahScreen extends StatelessWidget {
  const NamesOfAllahScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PlaceholderFeatureScaffold(
      title: l10n.routeNamesOfAllah,
      subtitle: l10n.routeNamesOfAllahSubtitle,
      icon: Icons.auto_awesome_outlined,
    );
  }
}
