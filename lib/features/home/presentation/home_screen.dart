import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import 'package:istiqamati/core/database/app_database.dart';
import 'package:istiqamati/core/database/database_provider.dart';
import 'package:istiqamati/core/router/app_router.dart';
import 'package:istiqamati/core/theme/app_theme.dart';
import 'package:istiqamati/core/widgets/istiqamati_logo.dart';
import 'package:istiqamati/features/calendar/presentation/calendar_providers.dart';
import 'package:istiqamati/features/home/data/daily_reflection_catalog.dart';
import 'package:istiqamati/features/home/presentation/home_dashboard_providers.dart';
import 'package:istiqamati/features/prayer/domain/prayer_models.dart';
import 'package:istiqamati/features/prayer/presentation/city_picker_sheet.dart';
import 'package:istiqamati/features/prayer/presentation/prayer_providers.dart';
import 'package:istiqamati/features/settings/presentation/user_settings_provider.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// Complete Home Dashboard matching Stitch Screen 1 (light & dark modes).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final localeCode = Localizations.localeOf(context).languageCode;

    final settings = ref.watch(userSettingsProvider).value;
    final todayTimes = ref.watch(todayPrayerTimesProvider);
    final countdown = ref.watch(nextPrayerCountdownProvider).value;
    final hijriToday = ref.watch(todayHijriDateProvider);
    final hijriService = ref.watch(hijriCalendarServiceProvider);
    final istiqamaAsync = ref.watch(homeIstiqamaControllerProvider);
    final reflection = ref.watch(dailyReflectionProvider);
    final isBookmarked =
        ref.watch(isReflectionBookmarkedProvider(reflection.refKey)).value ??
        false;

    final cityLabel = settings?.cityName ?? CityLocation.algiersDefault.name;
    final hijriMonthName = hijriService.monthName(hijriToday.month, localeCode);
    final gregDateLabel = DateFormat.yMMMd(localeCode).format(DateTime.now());
    final dualDateText =
        '${hijriToday.day} $hijriMonthName ${hijriToday.year} • $gregDateLabel';

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.xxl,
          ),
          children: <Widget>[
            // Top Bar: Brand Emblem, Location Pill, Dual Date, Settings Button
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          const IstiqamatiEmblem(size: 28),
                          const SizedBox(width: AppSpacing.sm),
                          Flexible(
                            child: Material(
                              color: colorScheme.surface,
                              borderRadius: AppRadii.fullAll,
                              child: InkWell(
                                onTap: () => showCityPickerSheet(context),
                                borderRadius: AppRadii.fullAll,
                                child: Container(
                                  padding:
                                      const EdgeInsetsDirectional.symmetric(
                                        horizontal: AppSpacing.md,
                                        vertical: AppSpacing.xs + 2,
                                      ),
                                  decoration: BoxDecoration(
                                    borderRadius: AppRadii.fullAll,
                                    border: Border.all(
                                      color: colorScheme.outlineVariant,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      Icon(
                                        Icons.location_on_rounded,
                                        size: 16,
                                        color: colorScheme.primary,
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      Flexible(
                                        child: Text(
                                          cityLabel,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.labelLarge,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: AppSpacing.xs,
                        ),
                        child: Text(
                          dualDateText,
                          style: AppTheme.tabular(theme.textTheme.bodySmall!),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Material(
                  color: colorScheme.surface,
                  shape: CircleBorder(
                    side: BorderSide(color: colorScheme.outlineVariant),
                  ),
                  child: IconButton(
                    tooltip: l10n.routeSettings,
                    onPressed: () => context.push(AppRoutes.settings),
                    icon: Icon(
                      Icons.tune_rounded,
                      size: 20,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // Hero Card: Next Prayer Countdown + Progress Arc
            _NextPrayerHeroCard(
              todayTimes: todayTimes,
              countdown: countdown,
              localeCode: localeCode,
            ),
            const SizedBox(height: AppSpacing.lg),

            // Today's 5 Prayers List + Sunnah Night Times
            _TodaysPrayersCard(
              times: todayTimes,
              settings: settings,
              nextPrayer: countdown?.nextPrayer,
              isTomorrowFajr: countdown?.isTomorrowFajr ?? false,
              localeCode: localeCode,
            ),
            const SizedBox(height: AppSpacing.lg),

            // Daily Istiqama Summary Card
            _DailyIstiqamaCard(summary: istiqamaAsync.value),
            const SizedBox(height: AppSpacing.lg),

            // Daily Verse / Hadith Card
            _DailyReflectionCard(
              reflection: reflection,
              preferredScript: settings?.preferredQuranScript ?? 'warsh',
              localeCode: localeCode,
              isBookmarked: isBookmarked,
              onBookmarkTap: () async {
                final db = ref.read(appDatabaseProvider);
                final saved = await toggleReflectionBookmark(
                  db: db,
                  reflection: reflection,
                  label: reflection.sourceFor(localeCode),
                );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        saved ? l10n.homeBookmarked : l10n.homeBookmarkRemoved,
                      ),
                    ),
                  );
                }
              },
              onShareTap: () {
                final text =
                    '${reflection.arabicText}\n\n'
                    '${reflection.translationFor(localeCode)}\n'
                    '— ${reflection.sourceFor(localeCode)}';
                SharePlus.instance.share(ShareParams(text: text));
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Hero Next Prayer Card with Geometric Mashrabiya Overlay & Progress Arc
// ---------------------------------------------------------------------------

class _NextPrayerHeroCard extends StatelessWidget {
  const _NextPrayerHeroCard({
    required this.todayTimes,
    required this.countdown,
    required this.localeCode,
  });

  final DailyPrayerTimes todayTimes;
  final NextPrayerSnapshot? countdown;
  final String localeCode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final l10n = AppLocalizations.of(context);

    final nextPrayer = countdown?.nextPrayer ?? PrayerType.fajr;
    final nextTime = countdown?.nextPrayerTime ?? todayTimes.fajr;
    final prevPrayer = countdown?.previousPrayer ?? PrayerType.isha;
    final prevTime = countdown?.previousPrayerTime ?? todayTimes.isha;
    final remaining = countdown?.remaining ?? Duration.zero;
    final fraction = countdown?.elapsedFraction ?? 0.0;

    return ClipRRect(
      borderRadius: AppRadii.lgAll,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: <Color>[
              appColors.heroGradientStart,
              appColors.heroGradientEnd,
            ],
          ),
        ),
        child: Stack(
          children: <Widget>[
            // Subtle 3% opacity geometric mashrabiya overlay
            const Positioned.fill(
              child: CustomPaint(painter: _MashrabiyaLatticePainter()),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              l10n.nextPrayer.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: appColors.onHeroMuted,
                                letterSpacing: localeCode == 'ar' ? 0 : 0.8,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: <Widget>[
                                Flexible(
                                  child: Text(
                                    _prayerLabel(l10n, nextPrayer),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.headlineMedium
                                        ?.copyWith(
                                          color: appColors.onHero,
                                        ),
                                  ),
                                ),
                                if (localeCode != 'ar') ...<Widget>[
                                  const SizedBox(width: AppSpacing.sm),
                                  Text(
                                    nextPrayer.arabicName,
                                    style: AppTheme.arabicUi(
                                      fontSize: 15,
                                      color: appColors.onHeroMuted,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          Text(
                            l10n.prayerAdhan,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: appColors.onHeroMuted,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            _formatTimeHm(nextTime),
                            style: AppTheme.tabular(
                              theme.textTheme.titleMedium!.copyWith(
                                color: AppColors.warmGold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            _formatDurationHms(remaining),
                            style: AppTheme.tabular(
                              theme.textTheme.displayLarge!.copyWith(
                                color: appColors.onHero,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Flexible(
                        child: Text(
                          l10n.prayerRemainingShort,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: appColors.onHeroMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    height: 26,
                    child: CustomPaint(
                      painter: _ProgressArcPainter(progress: fraction),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          '${_prayerLabel(l10n, prevPrayer)} ${_formatTimeHm(prevTime)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.tabular(
                            theme.textTheme.labelSmall!.copyWith(
                              color: appColors.onHeroMuted,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Flexible(
                        child: Text(
                          '${_prayerLabel(l10n, nextPrayer)} ${_formatTimeHm(nextTime)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: AppTheme.tabular(
                            theme.textTheme.labelSmall!.copyWith(
                              color: appColors.onHeroMuted,
                            ),
                          ),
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
    );
  }
}

class _MashrabiyaLatticePainter extends CustomPainter {
  const _MashrabiyaLatticePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.035)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    const tile = 48.0;
    for (var y = 0.0; y < size.height + tile; y += tile) {
      for (var x = 0.0; x < size.width + tile; x += tile) {
        final cx = x + tile / 2;
        final cy = y + tile / 2;
        final path = Path()
          ..moveTo(cx, y)
          ..lineTo(cx + 6, cy - 6)
          ..lineTo(x + tile, cy)
          ..lineTo(cx + 6, cy + 6)
          ..lineTo(cx, y + tile)
          ..lineTo(cx - 6, cy + 6)
          ..lineTo(x, cy)
          ..lineTo(cx - 6, cy - 6)
          ..close();
        canvas.drawPath(path, paint);
        canvas.drawCircle(Offset(cx, cy), 5, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ProgressArcPainter extends CustomPainter {
  const _ProgressArcPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final clamped = progress.clamp(0.0, 1.0);
    final p0 = Offset(4, size.height - 6);
    final p1 = Offset(size.width / 2, -2);
    final p2 = Offset(size.width - 4, size.height - 6);

    final trackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final trackPath = Path()
      ..moveTo(p0.dx, p0.dy)
      ..quadraticBezierTo(p1.dx, p1.dy, p2.dx, p2.dy);
    canvas.drawPath(trackPath, trackPaint);

    if (clamped <= 0) return;

    final activePaint = Paint()
      ..color = AppColors.warmGold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final activePath = Path()..moveTo(p0.dx, p0.dy);
    const steps = 32;
    final maxStep = (steps * clamped).round().clamp(1, steps);
    late Offset tip;
    for (var i = 1; i <= maxStep; i++) {
      final t = (i / steps) * (clamped / (maxStep / steps));
      final pt = _quadBezier(p0, p1, p2, t.clamp(0.0, clamped));
      activePath.lineTo(pt.dx, pt.dy);
      tip = pt;
    }
    canvas.drawPath(activePath, activePaint);
    canvas.drawCircle(tip, 4.0, Paint()..color = AppColors.warmGold);
  }

  Offset _quadBezier(Offset p0, Offset p1, Offset p2, double t) {
    final inv = 1 - t;
    return Offset(
      inv * inv * p0.dx + 2 * inv * t * p1.dx + t * t * p2.dx,
      inv * inv * p0.dy + 2 * inv * t * p1.dy + t * t * p2.dy,
    );
  }

  @override
  bool shouldRepaint(covariant _ProgressArcPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

// ---------------------------------------------------------------------------
// Today's 5 Prayers Card with Per-Prayer Notification Toggle
// ---------------------------------------------------------------------------

class _TodaysPrayersCard extends ConsumerWidget {
  const _TodaysPrayersCard({
    required this.times,
    required this.settings,
    required this.nextPrayer,
    required this.isTomorrowFajr,
    required this.localeCode,
  });

  final DailyPrayerTimes times;
  final UserSettingsRow? settings;
  final PrayerType? nextPrayer;
  final bool isTomorrowFajr;
  final String localeCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    bool isReminderOn(PrayerType prayer) {
      final s = settings;
      if (s == null) return true;
      return switch (prayer) {
        PrayerType.fajr => s.fajrReminder,
        PrayerType.dhuhr => s.dhuhrReminder,
        PrayerType.asr => s.asrReminder,
        PrayerType.maghrib => s.maghribReminder,
        PrayerType.isha => s.ishaReminder,
        PrayerType.sunrise => false,
      };
    }

    Future<void> toggleBell(PrayerType prayer) async {
      final repo = ref.read(userSettingsRepositoryProvider);
      final notifService = ref.read(adhanNotificationServiceProvider);
      final nextVal = !isReminderOn(prayer);
      await repo.updatePrayerReminder(prayerKey: prayer.key, enabled: nextVal);
      final updated = await repo.getSettings();
      try {
        await notifService.scheduleRollingWindow(settings: updated);
      } catch (_) {
        // Non-fatal if OS notification permissions are unavailable.
      }
    }

    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: AppSpacing.xs,
                end: AppSpacing.xs,
                bottom: AppSpacing.sm,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Flexible(
                    child: Text(
                      l10n.prayerTodaysPrayers,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(
                    child: Text(
                      '${_methodShortLabel(l10n, times.methodId)} • ${times.methodId.angleLabel}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: AppTheme.tabular(theme.textTheme.labelSmall!),
                    ),
                  ),
                ],
              ),
            ),
            ...List<Widget>.generate(PrayerType.obligatory.length, (index) {
              final prayer = PrayerType.obligatory[index];
              final isHighlighted =
                  !isTomorrowFajr && nextPrayer == prayer;
              final reminderEnabled = isReminderOn(prayer);

              return Column(
                children: <Widget>[
                  if (index > 0 && !isHighlighted) const Divider(height: 1),
                  Container(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs + 2,
                    ),
                    decoration: isHighlighted
                        ? BoxDecoration(
                            color: colorScheme.primaryContainer,
                            borderRadius: AppRadii.mdAll,
                          )
                        : null,
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: isHighlighted ? 8 : 6,
                          height: isHighlighted ? 8 : 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isHighlighted
                                ? colorScheme.secondary
                                : colorScheme.outline.withValues(alpha: 0.45),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Row(
                            children: <Widget>[
                              Flexible(
                                child: Text(
                                  _prayerLabel(l10n, prayer),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: isHighlighted
                                        ? colorScheme.onPrimaryContainer
                                        : colorScheme.onSurface,
                                  ),
                                ),
                              ),
                              if (localeCode != 'ar') ...<Widget>[
                                const SizedBox(width: AppSpacing.sm),
                                Flexible(
                                  child: Text(
                                    prayer.arabicName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.arabicUi(
                                      fontSize: 13,
                                      color: isHighlighted
                                          ? colorScheme.onPrimaryContainer
                                          : colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          _formatTimeHm(times.timeFor(prayer)),
                          style: AppTheme.tabular(
                            theme.textTheme.bodyMedium!.copyWith(
                              color: isHighlighted
                                  ? colorScheme.onPrimaryContainer
                                  : colorScheme.onSurfaceVariant,
                              fontWeight: isHighlighted
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () => toggleBell(prayer),
                          tooltip: _prayerLabel(l10n, prayer),
                          icon: Icon(
                            reminderEnabled
                                ? (isHighlighted
                                      ? Icons.notifications_active_rounded
                                      : Icons.notifications_outlined)
                                : Icons.notifications_off_outlined,
                            size: 19,
                            color: reminderEnabled
                                ? colorScheme.primary
                                : colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }),
            const SizedBox(height: AppSpacing.sm),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.sm),
            // Compact Sunrise / Midnight / Last Third summary row
            Row(
              children: <Widget>[
                Expanded(
                  child: _MiniAstroStat(
                    label: l10n.prayerSunrise,
                    value: _formatTimeHm(times.sunrise),
                  ),
                ),
                Expanded(
                  child: _MiniAstroStat(
                    label: l10n.prayerMidnight,
                    value: _formatTimeHm(times.midnight),
                  ),
                ),
                Expanded(
                  child: _MiniAstroStat(
                    label: l10n.prayerLastThird,
                    value: _formatTimeHm(times.lastThirdOfNight),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniAstroStat extends StatelessWidget {
  const _MiniAstroStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: <Widget>[
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(fontSize: 11),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTheme.tabular(theme.textTheme.labelLarge!),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Daily Istiqama Quick Summary Card
// ---------------------------------------------------------------------------

class _DailyIstiqamaCard extends ConsumerWidget {
  const _DailyIstiqamaCard({required this.summary});

  final HomeIstiqamaSummary? summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final current = summary;
    final completed = current?.completedCount ?? 0;
    final total = current?.totalCount ?? 4;
    final fraction = current?.fraction ?? 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.homeDailyIstiqama,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.homeCompletedToday(completed, total),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.tabular(theme.textTheme.bodySmall!),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                SizedBox(
                  width: 48,
                  height: 48,
                  child: Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      CustomPaint(
                        size: const Size.square(48),
                        painter: _CompletionRingPainter(
                          progress: fraction,
                          trackColor: context.appColors.surfaceContainer,
                          activeColor: colorScheme.primary,
                        ),
                      ),
                      Text(
                        '$completed/$total',
                        style: AppTheme.tabular(
                          theme.textTheme.labelSmall!.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (current != null && current.items.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: current.items.map((item) {
                  final selected = item.isCompleted;
                  return Material(
                    color: selected
                        ? colorScheme.primaryContainer
                        : colorScheme.surface,
                    borderRadius: AppRadii.mdAll,
                    child: InkWell(
                      onTap: () => ref
                          .read(homeIstiqamaControllerProvider.notifier)
                          .toggleRoutine(item),
                      borderRadius: AppRadii.mdAll,
                      child: Container(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: AppRadii.mdAll,
                          border: Border.all(
                            color: selected
                                ? colorScheme.primary
                                : colorScheme.outlineVariant,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              selected
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              size: 16,
                              color: selected
                                  ? colorScheme.onPrimaryContainer
                                  : colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Flexible(
                              child: Text(
                                _localizedRoutineTitle(l10n, item),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: selected
                                      ? colorScheme.onPrimaryContainer
                                      : colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _localizedRoutineTitle(
    AppLocalizations l10n,
    HomeRoutineChipItem item,
  ) {
    return switch (item.key) {
      'adhkar_sabah' => l10n.routineAdhkarSabah,
      'duha' => l10n.routineDuha,
      'rawatib' => l10n.routineRawatib,
      'witr' => l10n.routineWitr,
      'qiyam' => l10n.routineQiyam,
      'quran_wird' => l10n.routineQuranWird,
      'adhkar_masaa' => l10n.routineAdhkarMasaa,
      'mon_thu_fast' => l10n.routineMonThuFast,
      'white_days_fast' => l10n.routineWhiteDaysFast,
      'daily_sadaqah' => l10n.routineDailySadaqah,
      'silat_rahim' => l10n.routineSilatRahim,
      _ => item.title,
    };
  }
}

class _CompletionRingPainter extends CustomPainter {
  const _CompletionRingPainter({
    required this.progress,
    required this.trackColor,
    required this.activeColor,
  });

  final double progress;
  final Color trackColor;
  final Color activeColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 3.5;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - strokeWidth) / 2;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    if (progress <= 0) return;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      Paint()
        ..color = activeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _CompletionRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.activeColor != activeColor ||
      oldDelegate.trackColor != trackColor;
}

// ---------------------------------------------------------------------------
// Daily Verse / Hadith Card
// ---------------------------------------------------------------------------

class _DailyReflectionCard extends StatelessWidget {
  const _DailyReflectionCard({
    required this.reflection,
    required this.preferredScript,
    required this.localeCode,
    required this.isBookmarked,
    required this.onBookmarkTap,
    required this.onShareTap,
  });

  final DailyReflection reflection;
  final String preferredScript;
  final String localeCode;
  final bool isBookmarked;
  final VoidCallback onBookmarkTap;
  final VoidCallback onShareTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    final arabicStyle = preferredScript == 'hafs'
        ? AppTheme.uthmanicHafs(fontSize: 24, color: colorScheme.onSurface)
        : AppTheme.uthmanicWarsh(fontSize: 24, color: colorScheme.onSurface);

    return Card(
      color: context.appColors.surfaceContainer,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: colorScheme.secondary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Flexible(
                        child: Text(
                          l10n.verseOfTheDay,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    reflection.sourceFor(localeCode),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Directionality(
              textDirection: TextDirection.rtl,
              child: SizedBox(
                width: double.infinity,
                child: Text(
                  reflection.arabicText,
                  textAlign: TextAlign.right,
                  style: arabicStyle,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              reflection.translationFor(localeCode),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                IconButton(
                  tooltip: l10n.commonBookmark,
                  onPressed: onBookmarkTap,
                  icon: Icon(
                    isBookmarked
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_outline_rounded,
                    size: 20,
                    color: isBookmarked
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
                IconButton(
                  tooltip: l10n.commonShare,
                  onPressed: onShareTap,
                  icon: Icon(
                    Icons.share_outlined,
                    size: 20,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Formatting Helpers
// ---------------------------------------------------------------------------

String _prayerLabel(AppLocalizations l10n, PrayerType prayer) {
  return switch (prayer) {
    PrayerType.fajr => l10n.prayerFajr,
    PrayerType.sunrise => l10n.prayerSunrise,
    PrayerType.dhuhr => l10n.prayerDhuhr,
    PrayerType.asr => l10n.prayerAsr,
    PrayerType.maghrib => l10n.prayerMaghrib,
    PrayerType.isha => l10n.prayerIsha,
  };
}

String _methodShortLabel(
  AppLocalizations l10n,
  PrayerCalculationMethodId methodId,
) {
  return switch (methodId) {
    PrayerCalculationMethodId.algeria => 'Algeria',
    PrayerCalculationMethodId.mwl => l10n.methodMwl,
    PrayerCalculationMethodId.ummAlQura => l10n.methodUmmAlQura,
    PrayerCalculationMethodId.isna => l10n.methodIsna,
    PrayerCalculationMethodId.egyptian => l10n.methodEgyptian,
    PrayerCalculationMethodId.karachi => l10n.methodKarachi,
    PrayerCalculationMethodId.dubai => l10n.methodDubai,
    PrayerCalculationMethodId.turkey => l10n.methodTurkey,
    PrayerCalculationMethodId.custom => l10n.methodCustom,
  };
}

String _formatTimeHm(DateTime time) {
  final h = time.hour.toString().padLeft(2, '0');
  final m = time.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

String _formatDurationHms(Duration duration) {
  final safe = duration.isNegative ? Duration.zero : duration;
  final h = safe.inHours.toString().padLeft(2, '0');
  final m = (safe.inMinutes % 60).toString().padLeft(2, '0');
  final s = (safe.inSeconds % 60).toString().padLeft(2, '0');
  return '$h:$m:$s';
}
