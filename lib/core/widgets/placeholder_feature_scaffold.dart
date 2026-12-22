import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/core/theme/app_theme.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// Descriptor for a navigation shortcut card displayed inside placeholder hubs.
class FeatureQuickLink {
  const FeatureQuickLink({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.route,
    this.accentColor,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String route;
  final Color? accentColor;
}

/// Reusable, RTL-safe placeholder scaffold styled strictly with the Istiqamati
/// Material 3 design tokens.
class PlaceholderFeatureScaffold extends StatelessWidget {
  const PlaceholderFeatureScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.badgeText,
    this.appBarActions,
    this.quickLinks = const <FeatureQuickLink>[],
    this.extraChildren = const <Widget>[],
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String? badgeText;
  final List<Widget>? appBarActions;
  final List<FeatureQuickLink> quickLinks;
  final List<Widget> extraChildren;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: appBarActions,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: colorScheme.outlineVariant,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.xxl,
          ),
          children: <Widget>[
            Card(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            icon,
                            color: colorScheme.onPrimaryContainer,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(title, style: theme.textTheme.titleMedium),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                subtitle,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Container(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: context.appColors.surfaceContainer,
                        borderRadius: AppRadii.fullAll,
                        border: Border.all(color: colorScheme.outlineVariant),
                      ),
                      child: Text(
                        badgeText ?? l10n.commonComingSoon,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      l10n.commonPlaceholderDescription,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (extraChildren.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.lg),
              ...extraChildren,
            ],
            if (quickLinks.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.xl),
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: AppSpacing.xs,
                  bottom: AppSpacing.sm,
                ),
                child: Text(
                  l10n.commonQuickLinks,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              ...quickLinks.map(
                (link) => Padding(
                  padding: const EdgeInsetsDirectional.only(
                    bottom: AppSpacing.sm,
                  ),
                  child: FeatureLinkCard(link: link),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Hairline-bordered navigational row card matching the Stitch visual language.
class FeatureLinkCard extends StatelessWidget {
  const FeatureLinkCard({super.key, required this.link});

  final FeatureQuickLink link;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final iconColor = link.accentColor ?? colorScheme.primary;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(link.route),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          child: Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: AppRadii.mdAll,
                ),
                child: Icon(link.icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(link.title, style: theme.textTheme.titleSmall),
                    const SizedBox(height: AppSpacing.xs),
                    Text(link.subtitle, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(
                Icons.chevron_right_rounded,
                color: colorScheme.onSurfaceVariant,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
