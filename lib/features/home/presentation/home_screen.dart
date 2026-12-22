import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/core/router/app_router.dart';
import 'package:istiqamati/core/theme/app_theme.dart';
import 'package:istiqamati/core/widgets/placeholder_feature_scaffold.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// Home tab placeholder showcasing the Stitch hero card, localized prayer
/// times strip, and Uthmanic Quran typography helpers.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final appColors = context.appColors;
    final l10n = AppLocalizations.of(context);

    final samplePrayers = <(String, String)>[
      (l10n.prayerFajr, '06:18'),
      (l10n.prayerDhuhr, '12:51'),
      (l10n.prayerAsr, '15:34'),
      (l10n.prayerMaghrib, '17:58'),
      (l10n.prayerIsha, '19:22'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: <Widget>[
            Text(l10n.appTitle, style: theme.textTheme.headlineMedium),
            const SizedBox(width: AppSpacing.sm),
            Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: AppRadii.fullAll,
              ),
              child: Text(
                l10n.offlineBadge,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.routeSettings,
            onPressed: () => context.push(AppRoutes.settings),
            icon: const Icon(Icons.tune_rounded),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.xl,
            AppSpacing.sm,
            AppSpacing.xl,
            AppSpacing.xxl,
          ),
          children: <Widget>[
            // Deep Emerald Hero Card
            Container(
              padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
              decoration: BoxDecoration(
                borderRadius: AppRadii.lgAll,
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: <Color>[
                    appColors.heroGradientStart,
                    appColors.heroGradientEnd,
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.nextPrayer,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: appColors.onHeroMuted,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: <Widget>[
                      Text(
                        l10n.prayerMaghrib,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: appColors.onHero,
                        ),
                      ),
                      Text(
                        '17:58',
                        style: AppTheme.tabular(
                          theme.textTheme.displayLarge!.copyWith(
                            color: colorScheme.secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${l10n.timeRemaining} · 01:24:18',
                    style: AppTheme.tabular(
                      theme.textTheme.bodySmall!.copyWith(
                        color: appColors.onHeroMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Prayer Times Strip Card
            Card(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.prayerTimesTitle,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: samplePrayers.map((entry) {
                        final isHighlighted = entry.$1 == l10n.prayerMaghrib;
                        return Expanded(
                          child: Container(
                            padding: const EdgeInsetsDirectional.symmetric(
                              vertical: AppSpacing.sm,
                            ),
                            decoration: isHighlighted
                                ? BoxDecoration(
                                    color: colorScheme.primaryContainer,
                                    borderRadius: AppRadii.mdAll,
                                  )
                                : null,
                            child: Column(
                              children: <Widget>[
                                Text(
                                  entry.$1,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: isHighlighted
                                        ? colorScheme.onPrimaryContainer
                                        : colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  entry.$2,
                                  style: AppTheme.tabular(
                                    theme.textTheme.labelLarge!.copyWith(
                                      color: isHighlighted
                                          ? colorScheme.onPrimaryContainer
                                          : colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Verse of the Day Card (verifies UthmanicWarsh font)
            Card(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          l10n.verseOfTheDay,
                          style: theme.textTheme.titleSmall,
                        ),
                        Text(
                          '2:152',
                          style: AppTheme.tabular(theme.textTheme.labelSmall!),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Directionality(
                      textDirection: TextDirection.rtl,
                      child: SizedBox(
                        width: double.infinity,
                        child: Text(
                          'فَاذْكُرُونِي أَذْكُرْكُمْ وَاشْكُرُوا لِي وَلَا تَكْفُرُونِ',
                          textAlign: TextAlign.right,
                          style: AppTheme.uthmanicWarsh(
                            fontSize: 24,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      l10n.appTagline,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Quick link to Settings
            FeatureLinkCard(
              link: FeatureQuickLink(
                icon: Icons.settings_outlined,
                title: l10n.routeSettings,
                subtitle: l10n.routeSettingsSubtitle,
                route: AppRoutes.settings,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
