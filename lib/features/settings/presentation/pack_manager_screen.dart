import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/core/widgets/placeholder_feature_scaffold.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// Offline Data Pack Manager placeholder screen.
class PackManagerScreen extends StatelessWidget {
  const PackManagerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PlaceholderFeatureScaffold(
      title: l10n.routePackManager,
      subtitle: l10n.routePackManagerSubtitle,
      icon: Icons.download_for_offline_outlined,
      badgeText: l10n.offlineBadge,
    );
  }
}
