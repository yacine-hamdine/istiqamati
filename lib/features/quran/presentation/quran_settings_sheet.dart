import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/core/router/app_router.dart';
import 'package:istiqamati/core/theme/app_theme.dart';
import 'package:istiqamati/features/quran/domain/quran_models.dart';
import 'package:istiqamati/features/quran/presentation/quran_providers.dart';
import 'package:istiqamati/features/settings/presentation/user_settings_provider.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// Quick Reading Settings modal sheet matching Stitch Screen 2B.
Future<void> showQuranSettingsSheet(
  BuildContext context, {
  required QuranScript activeScript,
  required ValueChanged<QuranScript> onScriptChanged,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _QuranSettingsSheet(
      activeScript: activeScript,
      onScriptChanged: onScriptChanged,
    ),
  );
}

class _QuranSettingsSheet extends ConsumerWidget {
  const _QuranSettingsSheet({
    required this.activeScript,
    required this.onScriptChanged,
  });

  final QuranScript activeScript;
  final ValueChanged<QuranScript> onScriptChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    final prefs = ref.watch(quranReaderPreferencesProvider);
    final prefsNotifier = ref.read(quranReaderPreferencesProvider.notifier);
    final installedPacks =
        ref.watch(quranInstalledPackIdsProvider).value ?? const <String>{};
    final hasActivePack = installedPacks.contains(activeScript.packId);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.xl,
          AppSpacing.xs,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(l10n.quranReadingSettings, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.lg),

            // Script Switcher (Warsh / Hafs)
            Text(l10n.quranMushafScript, style: theme.textTheme.labelSmall),
            const SizedBox(height: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                color: context.appColors.surfaceContainer,
                borderRadius: AppRadii.mdAll,
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: Row(
                children: <Widget>[
                  _OptionButton(
                    label: QuranScript.warsh.displayLabel,
                    isSelected: activeScript == QuranScript.warsh,
                    onTap: () {
                      ref
                          .read(userSettingsRepositoryProvider)
                          .updatePreferredQuranScript(
                            QuranScript.warsh.dbValue,
                          );
                      onScriptChanged(QuranScript.warsh);
                      Navigator.of(context).pop();
                    },
                  ),
                  _OptionButton(
                    label: QuranScript.hafs.shortLabel,
                    isSelected: activeScript == QuranScript.hafs,
                    onTap: () {
                      ref
                          .read(userSettingsRepositoryProvider)
                          .updatePreferredQuranScript(QuranScript.hafs.dbValue);
                      onScriptChanged(QuranScript.hafs);
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
            ),
            if (!hasActivePack) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              InkWell(
                onTap: () {
                  Navigator.of(context).pop();
                  context.push(AppRoutes.packManager);
                },
                borderRadius: AppRadii.mdAll,
                child: Container(
                  padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: AppRadii.mdAll,
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.download_for_offline_outlined,
                        size: 18,
                        color: colorScheme.onPrimaryContainer,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          l10n.quranSwitchScriptDownloadHint(
                            activeScript.shortLabel,
                          ),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),

            // Reading Mode Switcher
            Text(l10n.quranReadingMode, style: theme.textTheme.labelSmall),
            const SizedBox(height: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                color: context.appColors.surfaceContainer,
                borderRadius: AppRadii.mdAll,
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: Row(
                children: <Widget>[
                  _OptionButton(
                    label: l10n.quranModeVerseByVerse,
                    isSelected:
                        prefs.readingMode == QuranReadingMode.verseByVerse,
                    onTap: () => prefsNotifier.setReadingMode(
                      QuranReadingMode.verseByVerse,
                    ),
                  ),
                  _OptionButton(
                    label: l10n.quranModeMushaf,
                    isSelected: prefs.readingMode == QuranReadingMode.mushaf,
                    onTap: () =>
                        prefsNotifier.setReadingMode(QuranReadingMode.mushaf),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Arabic Font Size Slider
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  l10n.quranArabicFontSize,
                  style: theme.textTheme.labelSmall,
                ),
                Text(
                  '${prefs.arabicFontSize.round()}px',
                  style: AppTheme.tabular(
                    theme.textTheme.labelSmall!.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            Row(
              children: <Widget>[
                Text('ع', style: AppTheme.arabicUi(fontSize: 14)),
                Expanded(
                  child: Slider(
                    min: 18,
                    max: 36,
                    divisions: 18,
                    value: prefs.arabicFontSize,
                    onChanged: prefsNotifier.setArabicFontSize,
                  ),
                ),
                Text(
                  'ع',
                  style: AppTheme.arabicUi(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),

            // Translation Selector (None / FR / EN / Both)
            Text(l10n.quranTranslation, style: theme.textTheme.labelSmall),
            const SizedBox(height: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                color: context.appColors.surfaceContainer,
                borderRadius: AppRadii.mdAll,
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: Row(
                children: <Widget>[
                  _OptionButton(
                    label: l10n.quranTranslationNone,
                    isSelected:
                        prefs.translationMode == QuranTranslationMode.none,
                    onTap: () => prefsNotifier.setTranslationMode(
                      QuranTranslationMode.none,
                    ),
                  ),
                  _OptionButton(
                    label: l10n.quranTranslationFr,
                    isSelected:
                        prefs.translationMode == QuranTranslationMode.fr,
                    onTap: () => prefsNotifier.setTranslationMode(
                      QuranTranslationMode.fr,
                    ),
                  ),
                  _OptionButton(
                    label: l10n.quranTranslationEn,
                    isSelected:
                        prefs.translationMode == QuranTranslationMode.en,
                    onTap: () => prefsNotifier.setTranslationMode(
                      QuranTranslationMode.en,
                    ),
                  ),
                  _OptionButton(
                    label: l10n.quranTranslationBoth,
                    isSelected:
                        prefs.translationMode == QuranTranslationMode.both,
                    onTap: () => prefsNotifier.setTranslationMode(
                      QuranTranslationMode.both,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Keep Screen Awake Toggle
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                l10n.quranKeepScreenAwake,
                style: theme.textTheme.titleSmall,
              ),
              subtitle: Text(
                l10n.quranKeepScreenAwakeHint,
                style: theme.textTheme.bodySmall,
              ),
              value: prefs.keepScreenAwake,
              onChanged: prefsNotifier.setKeepScreenAwake,
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionButton extends StatelessWidget {
  const _OptionButton({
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

    return Expanded(
      child: Material(
        color: isSelected ? colorScheme.surface : Colors.transparent,
        borderRadius: AppRadii.smAll,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.smAll,
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              vertical: AppSpacing.sm,
              horizontal: AppSpacing.xs,
            ),
            child: Center(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: isSelected
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
