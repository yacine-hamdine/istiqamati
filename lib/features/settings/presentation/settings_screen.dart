import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/core/config/support_config.dart';
import 'package:istiqamati/core/providers/app_preferences_provider.dart';
import 'package:istiqamati/core/router/app_router.dart';
import 'package:istiqamati/core/theme/app_theme.dart';
import 'package:istiqamati/core/widgets/istiqamati_logo.dart';
import 'package:istiqamati/core/widgets/placeholder_feature_scaffold.dart';
import 'package:istiqamati/features/prayer/domain/prayer_models.dart';
import 'package:istiqamati/features/prayer/presentation/notification_reliability_sheet.dart';
import 'package:istiqamati/features/prayer/presentation/prayer_providers.dart';
import 'package:istiqamati/features/settings/presentation/user_settings_provider.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// Settings & Privacy control center wired to persisted theme, locale,
/// Quran script, prayer calculation parameters, Hijri offset, and the
/// Notification Reliability Check sheet.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final activeLocale = ref.watch(appLocaleProvider);
    final activeThemeMode = ref.watch(appThemeModeProvider);
    final settings = ref.watch(userSettingsProvider).value;

    final activeScript = settings?.preferredQuranScript ?? 'warsh';
    final activeMethod = PrayerCalculationMethodId.fromDbValue(
      settings?.calculationMethod ?? 'algeria',
    );
    final activeMadhab = PrayerMadhab.fromDbValue(settings?.madhab ?? 'shafi');
    final hijriOffset = settings?.hijriOffset ?? 0;
    final packsSummary =
        ref.watch(installedPacksSummaryProvider).value ??
        (totalBytes: 0, quranBytes: 0, hadithBytes: 0, count: 0);

    Future<void> updateMethod(String method) async {
      final repo = ref.read(userSettingsRepositoryProvider);
      final notif = ref.read(adhanNotificationServiceProvider);
      await repo.updateCalculationMethod(method);
      try {
        final updated = await repo.getSettings();
        await notif.scheduleRollingWindow(settings: updated);
      } catch (_) {
        // Non-fatal on unsupported platforms or missing notification permissions.
      }
    }

    Future<void> updateMadhab(String madhab) async {
      final repo = ref.read(userSettingsRepositoryProvider);
      final notif = ref.read(adhanNotificationServiceProvider);
      await repo.updateMadhab(madhab);
      try {
        final updated = await repo.getSettings();
        await notif.scheduleRollingWindow(settings: updated);
      } catch (_) {
        // Non-fatal on unsupported platforms or missing notification permissions.
      }
    }

    Future<void> changeLocale(String code) async {
      final localeNotifier = ref.read(appLocaleProvider.notifier);
      final notif = ref.read(adhanNotificationServiceProvider);
      await localeNotifier.setLocale(Locale(code));
      if (!context.mounted) return;
      try {
        final repo = ref.read(userSettingsRepositoryProvider);
        await repo.updateLocale(code);
        final updated = await repo.getSettings();
        await notif.scheduleRollingWindow(settings: updated);
      } catch (_) {
        // Non-fatal in widget tests or when OS permissions are unavailable.
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              l10n.routeSettings,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium,
            ),
            Text(
              l10n.routeSettingsSubtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: AppRadii.fullAll,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.lock_rounded,
                    size: 13,
                    color: colorScheme.onPrimaryContainer,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    l10n.offlineBadge,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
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
              child: Column(
                children: <Widget>[
                  Padding(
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
                            Expanded(
                              child: Text(
                                l10n.settingsAppLanguage,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall,
                              ),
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
                                onTap: () => changeLocale('ar'),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: _SelectionChip(
                                label: l10n.languageFrench,
                                isSelected: activeLocale.languageCode == 'fr',
                                onTap: () => changeLocale('fr'),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: _SelectionChip(
                                label: l10n.languageEnglish,
                                isSelected: activeLocale.languageCode == 'en',
                                onTap: () => changeLocale('en'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Icon(
                              Icons.menu_book_rounded,
                              size: 20,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                l10n.settingsQuranScript,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: _SelectionChip(
                                label: l10n.scriptWarsh,
                                isSelected: activeScript == 'warsh',
                                onTap: () => ref
                                    .read(userSettingsRepositoryProvider)
                                    .updatePreferredQuranScript('warsh'),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: _SelectionChip(
                                label: l10n.scriptHafs,
                                isSelected: activeScript == 'hafs',
                                onTap: () => ref
                                    .read(userSettingsRepositoryProvider)
                                    .updatePreferredQuranScript('hafs'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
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
                        Expanded(
                          child: Text(
                            l10n.settingsThemeMode,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall,
                          ),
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

            // Prayer & Alarms Section
            _SectionLabel(text: l10n.settingsPrayerAndAlarms),
            const SizedBox(height: AppSpacing.sm),
            Card(
              child: Column(
                children: <Widget>[
                  // Calculation Method
                  Padding(
                    padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Expanded(
                              child: Row(
                                children: <Widget>[
                                  Icon(
                                    Icons.schedule_rounded,
                                    size: 20,
                                    color: colorScheme.primary,
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Flexible(
                                    child: Text(
                                      l10n.settingsCalculationMethod,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleSmall,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              activeMethod.angleLabel,
                              style: AppTheme.tabular(
                                theme.textTheme.labelSmall!,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: <Widget>[
                            _CompactChip(
                              label: l10n.methodAlgeria,
                              isSelected:
                                  activeMethod ==
                                  PrayerCalculationMethodId.algeria,
                              onTap: () => updateMethod('algeria'),
                            ),
                            _CompactChip(
                              label: l10n.methodMwl,
                              isSelected:
                                  activeMethod == PrayerCalculationMethodId.mwl,
                              onTap: () => updateMethod('mwl'),
                            ),
                            _CompactChip(
                              label: l10n.methodUmmAlQura,
                              isSelected:
                                  activeMethod ==
                                  PrayerCalculationMethodId.ummAlQura,
                              onTap: () => updateMethod('umm_al_qura'),
                            ),
                            _CompactChip(
                              label: l10n.methodIsna,
                              isSelected:
                                  activeMethod ==
                                  PrayerCalculationMethodId.isna,
                              onTap: () => updateMethod('isna'),
                            ),
                            _CompactChip(
                              label: l10n.methodEgyptian,
                              isSelected:
                                  activeMethod ==
                                  PrayerCalculationMethodId.egyptian,
                              onTap: () => updateMethod('egyptian'),
                            ),
                            _CompactChip(
                              label: l10n.methodKarachi,
                              isSelected:
                                  activeMethod ==
                                  PrayerCalculationMethodId.karachi,
                              onTap: () => updateMethod('karachi'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  // Madhab
                  Padding(
                    padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.prayerMadhab,
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: _SelectionChip(
                                label: l10n.madhabShafi,
                                isSelected: activeMadhab == PrayerMadhab.shafi,
                                onTap: () => updateMadhab('shafi'),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: _SelectionChip(
                                label: l10n.madhabHanafi,
                                isSelected: activeMadhab == PrayerMadhab.hanafi,
                                onTap: () => updateMadhab('hanafi'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  // Hijri Date Adjustment (-2..+2)
                  Padding(
                    padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.calendar_month_outlined,
                          size: 20,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                l10n.settingsHijriAdjustment,
                                style: theme.textTheme.titleSmall,
                              ),
                              Text(
                                '(-2 to +2)',
                                style: AppTheme.tabular(
                                  theme.textTheme.bodySmall!,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsetsDirectional.all(
                            AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: context.appColors.surfaceContainer,
                            borderRadius: AppRadii.mdAll,
                            border: Border.all(
                              color: colorScheme.outlineVariant,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: hijriOffset > -2
                                    ? () => ref
                                          .read(userSettingsRepositoryProvider)
                                          .updateHijriOffset(hijriOffset - 1)
                                    : null,
                                icon: const Icon(Icons.remove, size: 18),
                              ),
                              SizedBox(
                                width: 32,
                                child: Text(
                                  '${hijriOffset > 0 ? '+' : ''}${hijriOffset}d',
                                  textAlign: TextAlign.center,
                                  style: AppTheme.tabular(
                                    theme.textTheme.labelLarge!,
                                  ),
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: hijriOffset < 2
                                    ? () => ref
                                          .read(userSettingsRepositoryProvider)
                                          .updateHijriOffset(hijriOffset + 1)
                                    : null,
                                icon: const Icon(Icons.add, size: 18),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  // Notification Reliability Check Sheet Trigger
                  InkWell(
                    onTap: () => showNotificationReliabilitySheet(context),
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(AppRadii.lg),
                    ),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.notifications_active_outlined,
                            size: 20,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  l10n.notifReliabilityTitle,
                                  style: theme.textTheme.titleSmall,
                                ),
                                Text(
                                  l10n.notifReliabilitySubtitle,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          const NotificationReliabilityStatusBadge(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Offline Data Packs Storage Breakdown (Screen 5)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Flexible(
                  child: _SectionLabel(text: l10n.settingsOfflinePacks),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  l10n.settingsStorageTotal(_formatMb(packsSummary.totalBytes)),
                  style: AppTheme.tabular(theme.textTheme.labelSmall!),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Card(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _PacksStorageBar(summary: packsSummary),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Wrap(
                            spacing: AppSpacing.md,
                            runSpacing: AppSpacing.xs,
                            children: <Widget>[
                              _LegendDot(
                                color: colorScheme.primary,
                                label: l10n.settingsStorageQuran(
                                  _formatMb(packsSummary.quranBytes),
                                ),
                              ),
                              _LegendDot(
                                color: colorScheme.secondary,
                                label: l10n.settingsStorageHadith(
                                  _formatMb(packsSummary.hadithBytes),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        TextButton(
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                          ),
                          onPressed: () => context.push(AppRoutes.packManager),
                          child: Text(l10n.commonManage),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Backup & Sync Link
            _SectionLabel(text: l10n.settingsBackupAndSync),
            const SizedBox(height: AppSpacing.sm),
            FeatureLinkCard(
              link: FeatureQuickLink(
                icon: Icons.cloud_sync_outlined,
                title: l10n.routeBackup,
                subtitle: l10n.routeBackupSubtitle,
                route: AppRoutes.backup,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // About & Voluntary Support Card (Screen 5)
            _SectionLabel(text: l10n.settingsAboutAndSupport),
            const SizedBox(height: AppSpacing.sm),
            Card(
              child: Column(
                children: <Widget>[
                  ListTile(
                    leading: Icon(Icons.code_rounded, color: colorScheme.primary),
                    title: Text(
                      l10n.settingsOpenSourceLicenses,
                      style: theme.textTheme.titleSmall,
                    ),
                    subtitle: Text(
                      l10n.settingsVersionLicense(
                        SupportConfig.appVersion,
                        SupportConfig.licenseName,
                      ),
                      style: AppTheme.tabular(theme.textTheme.bodySmall!),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => showLicensePage(
                      context: context,
                      applicationName: l10n.appTitle,
                      applicationVersion: SupportConfig.appVersion,
                      applicationIcon: const Padding(
                        padding: EdgeInsets.only(top: AppSpacing.md),
                        child: IstiqamatiEmblem(size: 48),
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(
                      Icons.volunteer_activism_outlined,
                      color: colorScheme.secondary,
                    ),
                    title: Text(
                      l10n.settingsSupportDevelopment,
                      style: theme.textTheme.titleSmall,
                    ),
                    subtitle: Text(
                      l10n.routeSupportSubtitle,
                      style: theme.textTheme.bodySmall,
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push(AppRoutes.support),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatMb(int bytes) {
    final mb = bytes / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} MB';
  }
}

class _PacksStorageBar extends StatelessWidget {
  const _PacksStorageBar({required this.summary});

  final InstalledPacksSummary summary;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final total = summary.totalBytes;
    final quranFlex = total > 0 ? ((summary.quranBytes / total) * 100).round() : 0;
    final hadithFlex = total > 0 ? 100 - quranFlex : 0;

    return ClipRRect(
      borderRadius: AppRadii.fullAll,
      child: Container(
        height: 10,
        color: context.appColors.surfaceContainer,
        child: total <= 0
            ? null
            : Row(
                children: <Widget>[
                  if (quranFlex > 0)
                    Expanded(
                      flex: quranFlex,
                      child: Container(color: colorScheme.primary),
                    ),
                  if (hadithFlex > 0)
                    Expanded(
                      flex: hadithFlex,
                      child: Container(color: colorScheme.secondary),
                    ),
                ],
              ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          label,
          style: AppTheme.tabular(Theme.of(context).textTheme.labelSmall!),
        ),
      ],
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

class _CompactChip extends StatelessWidget {
  const _CompactChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Material(
      color: isSelected
          ? colorScheme.primary
          : context.appColors.surfaceContainer,
      borderRadius: AppRadii.mdAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.mdAll,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: isSelected
                  ? colorScheme.onPrimary
                  : colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
