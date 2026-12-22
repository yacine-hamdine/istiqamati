import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/core/theme/app_theme.dart';
import 'package:istiqamati/core/widgets/placeholder_feature_scaffold.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// Quran tab placeholder showcasing both registered Uthmanic scripts on the
/// warm reading-paper surface.
class QuranScreen extends StatelessWidget {
  const QuranScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final readingPaper = context.appColors.readingPaper;

    return PlaceholderFeatureScaffold(
      title: l10n.navQuran,
      subtitle: l10n.settingsQuranScript,
      icon: Icons.menu_book_rounded,
      extraChildren: <Widget>[
        _ScriptPreviewCard(
          label: l10n.scriptWarsh,
          backgroundColor: readingPaper,
          textStyle: AppTheme.uthmanicWarsh(
            fontSize: 26,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _ScriptPreviewCard(
          label: l10n.scriptHafs,
          backgroundColor: readingPaper,
          textStyle: AppTheme.uthmanicHafs(
            fontSize: 26,
            color: colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}

class _ScriptPreviewCard extends StatelessWidget {
  const _ScriptPreviewCard({
    required this.label,
    required this.backgroundColor,
    required this.textStyle,
  });

  final String label;
  final Color backgroundColor;
  final TextStyle textStyle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      color: backgroundColor,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Directionality(
              textDirection: TextDirection.rtl,
              child: SizedBox(
                width: double.infinity,
                child: Text(
                  'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                  textAlign: TextAlign.center,
                  style: textStyle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
