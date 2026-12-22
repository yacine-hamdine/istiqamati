import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/core/providers/app_preferences_provider.dart';
import 'package:istiqamati/core/router/app_router.dart';
import 'package:istiqamati/core/theme/app_theme.dart';
import 'package:istiqamati/core/widgets/placeholder_feature_scaffold.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// Settings & Privacy control center wired to live persisted [appLocaleProvider]
/// and [appThemeModeProvider].
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final activeLocale = ref.watch(appLocaleProvider);
    final activeThemeMode = ref.watch(appThemeModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(l10n.routeSettings, style: theme.textTheme.titleMedium),
            Text(l10n.routeSettingsSubtitle, style: theme.textTheme.bodySmall),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: colorScheme.outlineVariant),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          children: <Widget>[
            // Privacy Pledge Banner
            Card(
              color: colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.verified_user_rounded,
                        color: colorScheme.onPrimary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            l10n.privacyPledgeTitle,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: colorScheme.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            l10n.privacyPledgeBody,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Language & Script Section
            _SectionLabel(text: l10n.settingsLanguageAndScript),
            const SizedBox(height: AppSpacing.sm),
            Card(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.translate_rounded,
                          size: 20,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          l10n.settingsAppLanguage,
                          style: theme.textTheme.titleSmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _SelectionChip(
                            label: l10n.languageArabic,
                            isSelected: activeLocale.languageCode == 'ar',
                            textStyle: AppTheme.arabicUi(fontSize: 13),
                            onTap: () => ref
                                .read(appLocaleProvider.notifier)
                                .setLocale(const Locale('ar')),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: _SelectionChip(
                            label: l10n.languageFrench,
                            isSelected: activeLocale.languageCode == 'fr',
                            onTap: () => ref
                                .read(appLocaleProvider.notifier)
                                .setLocale(const Locale('fr')),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: _SelectionChip(
                            label: l10n.languageEnglish,
                            isSelected: activeLocale.languageCode == 'en',
                            onTap: () => ref
                                .read(appLocaleProvider.notifier)
                                .setLocale(const Locale('en')),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Appearance Section
            _SectionLabel(text: l10n.settingsAppearance),
            const SizedBox(height: AppSpacing.sm),
            Card(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.palette_outlined,
                          size: 20,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          l10n.settingsThemeMode,
                          style: theme.textTheme.titleSmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _SelectionChip(
                            label: l10n.themeSystem,
                            isSelected: activeThemeMode == ThemeMode.system,
                            onTap: () => ref
                                .read(appThemeModeProvider.notifier)
                                .setThemeMode(ThemeMode.system),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: _SelectionChip(
                            label: l10n.themeLight,
                            isSelected: activeThemeMode == ThemeMode.light,
                            onTap: () => ref
                                .read(appThemeModeProvider.notifier)
                                .setThemeMode(ThemeMode.light),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: _SelectionChip(
                            label: l10n.themeDark,
                            isSelected: activeThemeMode == ThemeMode.dark,
                            onTap: () => ref
                                .read(appThemeModeProvider.notifier)
                                .setThemeMode(ThemeMode.dark),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Nested Settings Links
            _SectionLabel(text: l10n.commonManage),
            const SizedBox(height: AppSpacing.sm),
            FeatureLinkCard(
              link: FeatureQuickLink(
                icon: Icons.cloud_sync_outlined,
                title: l10n.routeBackup,
                subtitle: l10n.routeBackupSubtitle,
                route: AppRoutes.backup,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            FeatureLinkCard(
              link: FeatureQuickLink(
                icon: Icons.download_for_offline_outlined,
                title: l10n.routePackManager,
                subtitle: l10n.routePackManagerSubtitle,
                route: AppRoutes.packManager,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            FeatureLinkCard(
              link: FeatureQuickLink(
                icon: Icons.volunteer_activism_outlined,
                title: l10n.routeSupport,
                subtitle: l10n.routeSupportSubtitle,
                route: AppRoutes.support,
                accentColor: colorScheme.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.xs),
      child: Text(
        text,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _SelectionChip extends StatelessWidget {
  const _SelectionChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.textStyle,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bgColor = isSelected
        ? colorScheme.primary
        : context.appColors.surfaceContainer;
    final fgColor = isSelected
        ? colorScheme.onPrimary
        : colorScheme.onSurfaceVariant;

    return Material(
      color: bgColor,
      borderRadius: AppRadii.mdAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.mdAll,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.sm,
          ),
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: (textStyle ?? theme.textTheme.labelSmall)?.copyWith(
                color: fgColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
