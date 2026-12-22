import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/core/widgets/placeholder_feature_scaffold.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// Backup & Sync placeholder screen (local JSON + Google Drive AppData).
class BackupScreen extends StatelessWidget {
  const BackupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PlaceholderFeatureScaffold(
      title: l10n.routeBackup,
      subtitle: l10n.routeBackupSubtitle,
      icon: Icons.cloud_sync_outlined,
      badgeText: l10n.offlineBadge,
    );
  }
}
