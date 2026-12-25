import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/core/database/app_database.dart';
import 'package:istiqamati/core/theme/app_theme.dart';
import 'package:istiqamati/features/calendar/data/hijri_calendar_service.dart';
import 'package:istiqamati/features/home/presentation/home_dashboard_providers.dart';
import 'package:istiqamati/features/prayer/presentation/prayer_providers.dart';
import 'package:istiqamati/features/routines/data/default_sunnah_routines.dart';
import 'package:istiqamati/features/routines/domain/routine_models.dart';
import 'package:istiqamati/features/routines/presentation/routine_editor_sheet.dart';
import 'package:istiqamati/features/routines/presentation/routines_providers.dart';
import 'package:istiqamati/features/settings/presentation/user_settings_provider.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// Istiqama Routine & Progression Tracker strictly matching Stitch Screen 3A
/// (`docs/design/istiqamati_istiqama_routine_habit_tracker/code.html`).
class RoutinesScreen extends ConsumerStatefulWidget {
  const RoutinesScreen({super.key});

  @override
  ConsumerState<RoutinesScreen> createState() => _RoutinesScreenState();
}

class _RoutinesScreenState extends ConsumerState<RoutinesScreen> {
  bool _showArchived = false;
  int _weekOffset = 0; // 0 = current week, -1 = last week, etc.

  static const HijriCalendarService _hijriService = HijriCalendarService();

  Future<void> _setRoutineCount(
    RoutineItemView item,
    DateTime selectedDate,
    int nextCount,
  ) async {
    final safeNext = nextCount.clamp(0, item.definition.targetCount);
    final dateKey = formatRoutineDateKey(selectedDate);
    final wasDone = item.isCompleted;
    final isNowDone = safeNext >= item.definition.targetCount;

    if (isNowDone && !wasDone) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.lightImpact();
    }

    await ref
        .read(routinesRepositoryProvider)
        .setCompletedCount(
          routineId: item.definition.id,
          dateKey: dateKey,
          count: safeNext,
        );

    if (!mounted) return;
    final today = normalizeRoutineDate(DateTime.now());
    if (normalizeRoutineDate(selectedDate) == today) {
      ref.invalidate(homeIstiqamaControllerProvider);
    }
  }

  Future<void> _toggleFastingEveReminder(bool enabled) async {
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(userSettingsRepositoryProvider);
    final notif = ref.read(adhanNotificationServiceProvider);
    await repo.updateAdhkarReminders(fasting: enabled);
    final updated = await repo.getSettings();
    try {
      await notif.scheduleRollingWindow(settings: updated);
    } catch (_) {
      // Safe no-op on non-mobile / widget test platforms.
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          enabled
              ? l10n.fastingReminderEnabledToast
              : l10n.fastingReminderDisabledToast,
        ),
      ),
    );
  }

  void _selectDate(DateTime date) {
    final norm = normalizeRoutineDate(date);
    final today = normalizeRoutineDate(DateTime.now());
    if (norm.isAfter(today)) return;

    ref.read(selectedRoutineDateProvider.notifier).select(norm);
    final todayMonday = DateTime(
      today.year,
      today.month,
      today.day - (today.weekday - 1),
    );
    final selMonday = DateTime(
      norm.year,
      norm.month,
      norm.day - (norm.weekday - 1),
    );
    final diffDays = DateTime.utc(
      selMonday.year,
      selMonday.month,
      selMonday.day,
    ).difference(
      DateTime.utc(todayMonday.year, todayMonday.month, todayMonday.day),
    ).inDays;
    final diffWeeks = diffDays ~/ 7;
    setState(() => _weekOffset = diffWeeks.clamp(-8, 0));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final lang = Localizations.localeOf(context).languageCode;

    final today = normalizeRoutineDate(DateTime.now());
    final selectedDate = ref.watch(selectedRoutineDateProvider);
    final isTodaySelected = selectedDate == today;
    final settings = ref.watch(userSettingsProvider).value;
    final hijriOffset = settings?.hijriOffset ?? 0;
    final fastingReminderEnabled = settings?.fastingReminder ?? false;

    final definitionsAsync = ref.watch(routineDefinitionsProvider);
    final logs28 =
        ref.watch(routineLogsLast28DaysProvider).value ??
        const <RoutineLogRow>[];
    final selectedLogs =
        ref.watch(selectedDateLogsProvider).value ?? const <RoutineLogRow>[];
    final remindersMap = ref.watch(routineReminderTimesProvider);
    final analytics = ref.watch(routineAnalyticsProvider);
    final bannerCtx = ref.watch(fastingBannerContextProvider);

    final logByRoutine = <int, int>{
      for (final log in selectedLogs) log.routineId: log.completedCount,
    };

    // Days in the 28-day window with at least 1 completed routine for strip dots
    final activeDateKeys = <String>{
      for (final cell in analytics.last28Days)
        if (cell.intensityLevel > 0) cell.dateKey,
    };

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showRoutineEditorSheet(context: context),
        backgroundColor: cs.primary,
        foregroundColor: cs.onPrimary,
        shape: const StadiumBorder(),
        icon: const Icon(Icons.add_rounded, size: 20),
        label: Text(l10n.routinesAddButton),
      ),
      body: SafeArea(
        child: definitionsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(child: Text(l10n.commonRetry)),
          data: (definitions) {
            final activeDefs = definitions
                .where((d) => !d.isArchived)
                .toList(growable: false);
            final archivedDefs = definitions
                .where((d) => d.isArchived)
                .toList(growable: false);

            final grouped = <RoutineCategory, List<RoutineItemView>>{
              for (final cat in RoutineCategory.values)
                cat: <RoutineItemView>[],
            };

            for (final def in activeDefs) {
              final cat = RoutineCategory.fromDbValue(def.category);
              final schedule = RoutineScheduleType.fromDbValue(
                def.scheduleType,
              );
              grouped[cat]!.add(
                RoutineItemView(
                  definition: def,
                  completedCount: logByRoutine[def.id] ?? 0,
                  isScheduledForSelectedDay: isRoutineScheduledOnDate(
                    schedule,
                    selectedDate,
                    _hijriService,
                    hijriOffset,
                  ),
                  reminderTime: remindersMap[def.id],
                ),
              );
            }

            final categoryOrder = <RoutineCategory>[
              RoutineCategory.prayer,
              RoutineCategory.fasting,
              RoutineCategory.dhikr,
              RoutineCategory.charity,
              RoutineCategory.custom,
            ];

            return CustomScrollView(
              slivers: [
                // Header: "My Istiqama" + Gentle Streak Pill + Hidden toggle
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      AppSpacing.lg,
                      AppSpacing.xl,
                      AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.routinesScreenTitle,
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineMedium,
                              ),
                            ),
                            if (archivedDefs.isNotEmpty)
                              IconButton(
                                tooltip: _showArchived
                                    ? l10n.routinesHideHidden
                                    : l10n.routinesShowHidden,
                                visualDensity: VisualDensity.compact,
                                onPressed: () => setState(
                                  () => _showArchived = !_showArchived,
                                ),
                                icon: Icon(
                                  _showArchived
                                      ? Icons.visibility_rounded
                                      : Icons.visibility_off_outlined,
                                  size: 20,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            const SizedBox(width: AppSpacing.xs),
                            _RhythmBadge(days: analytics.currentRhythmDays),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // Weekly Calendar Strip (Mon–Sun)
                        _WeeklyCalendarStrip(
                          today: today,
                          selectedDate: selectedDate,
                          weekOffset: _weekOffset,
                          activeDateKeys: activeDateKeys,
                          lang: lang,
                          onSelectDate: _selectDate,
                          onPrevWeek: _weekOffset > -8
                              ? () => setState(() => _weekOffset--)
                              : null,
                          onNextWeek: _weekOffset < 0
                              ? () => setState(() => _weekOffset++)
                              : null,
                        ),

                        if (!isTodaySelected) ...[
                          const SizedBox(height: AppSpacing.sm),
                          _BackfillChip(
                            date: selectedDate,
                            lang: lang,
                            onJumpToToday: () {
                              ref
                                  .read(selectedRoutineDateProvider.notifier)
                                  .selectToday();
                              setState(() => _weekOffset = 0);
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                // Smart Contextual Fasting Banner (Gold-accented soft card)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      0,
                      AppSpacing.xl,
                      AppSpacing.lg,
                    ),
                    child: _ContextualFastingBanner(
                      contextData: bannerCtx,
                      lang: lang,
                      hijriService: _hijriService,
                      eveReminderEnabled: fastingReminderEnabled,
                      onEveReminderChanged: _toggleFastingEveReminder,
                    ),
                  ),
                ),

                // Category sections
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                  sliver: SliverList.separated(
                    itemCount: categoryOrder
                        .where((c) => grouped[c]!.isNotEmpty)
                        .length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.lg),
                    itemBuilder: (context, index) {
                      final visibleCats = categoryOrder
                          .where((c) => grouped[c]!.isNotEmpty)
                          .toList(growable: false);
                      final cat = visibleCats[index];
                      final items = grouped[cat]!;

                      return _CategoryRoutineCard(
                        category: cat,
                        items: items,
                        lang: lang,
                        onToggleOrStep: (item, nextCount) =>
                            _setRoutineCount(item, selectedDate, nextCount),
                        onEdit: (item) => showRoutineEditorSheet(
                          context: context,
                          existing: item.definition,
                          existingReminder: item.reminderTime,
                        ),
                      );
                    },
                  ),
                ),

                // Optional Archived/Hidden routines manager
                if (_showArchived && archivedDefs.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.xl,
                        AppSpacing.lg,
                        AppSpacing.xl,
                        0,
                      ),
                      child: _ArchivedRoutinesCard(
                        archived: archivedDefs,
                        onRestore: (def) async {
                          await ref
                              .read(routinesRepositoryProvider)
                              .setArchived(def.id, archived: false);
                          if (mounted) {
                            ref.invalidate(homeIstiqamaControllerProvider);
                          }
                        },
                      ),
                    ),
                  ),

                // Calm Monthly Emerald Consistency Heatmap (28 days)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      AppSpacing.lg,
                      AppSpacing.xl,
                      104,
                    ),
                    child: _ConsistencyHeatmapCard(
                      analytics: analytics,
                      selectedDateKey: formatRoutineDateKey(selectedDate),
                      logsCount: logs28.length,
                      onSelectDay: _selectDate,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Header Streak Pill
// ---------------------------------------------------------------------------

class _RhythmBadge extends StatelessWidget {
  const _RhythmBadge({required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs + 1,
      ),
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: AppRadii.fullAll,
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_fire_department_rounded,
            size: 16,
            color: cs.secondary,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            l10n.routinesRhythmBadge(days),
            style: AppTheme.tabular(
              Theme.of(context).textTheme.labelSmall!.copyWith(
                color: cs.onPrimaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Weekly Calendar Strip (Mon–Sun)
// ---------------------------------------------------------------------------

class _WeeklyCalendarStrip extends StatelessWidget {
  const _WeeklyCalendarStrip({
    required this.today,
    required this.selectedDate,
    required this.weekOffset,
    required this.activeDateKeys,
    required this.lang,
    required this.onSelectDate,
    required this.onPrevWeek,
    required this.onNextWeek,
  });

  final DateTime today;
  final DateTime selectedDate;
  final int weekOffset;
  final Set<String> activeDateKeys;
  final String lang;
  final ValueChanged<DateTime> onSelectDate;
  final VoidCallback? onPrevWeek;
  final VoidCallback? onNextWeek;

  static const List<String> _arabicWeekdayShort = <String>[
    'إث',
    'ثل',
    'أر',
    'خم',
    'جم',
    'سب',
    'أح',
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final currentMonday = DateTime(
      today.year,
      today.month,
      today.day - (today.weekday - 1),
    );
    final displayedMonday = DateTime(
      currentMonday.year,
      currentMonday.month,
      currentMonday.day + (weekOffset * 7),
    );
    final dayFormatter = DateFormat('E', lang);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: AppRadii.lgAll,
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 26,
            child: IconButton(
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
              onPressed: onPrevWeek,
              icon: Icon(
                Icons.chevron_left_rounded,
                size: 18,
                color: onPrevWeek != null
                    ? cs.onSurfaceVariant
                    : cs.outlineVariant,
              ),
            ),
          ),
          Expanded(
            child: Row(
              children: List<Widget>.generate(7, (i) {
                final day = DateTime(
                  displayedMonday.year,
                  displayedMonday.month,
                  displayedMonday.day + i,
                );
                final key = formatRoutineDateKey(day);
                final isSelected = day == selectedDate;
                final isToday = day == today;
                final isFuture = day.isAfter(today);
                final hasActivity = activeDateKeys.contains(key);

                final String shortLabel;
                if (lang == 'ar') {
                  shortLabel = _arabicWeekdayShort[i];
                } else {
                  final labelText = dayFormatter.format(day);
                  shortLabel = labelText.length > 3
                      ? labelText.substring(0, 3)
                      : labelText;
                }

                return Expanded(
                  child: InkWell(
                    onTap: isFuture ? null : () => onSelectDate(day),
                    borderRadius: AppRadii.mdAll,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xs + 1,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? cs.primaryContainer
                            : Colors.transparent,
                        borderRadius: AppRadii.mdAll,
                        border: isToday && !isSelected
                            ? Border.all(
                                color: cs.secondary.withValues(alpha: 0.7),
                              )
                            : null,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            shortLabel,
                            maxLines: 1,
                            overflow: TextOverflow.clip,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  fontSize: 10,
                                  color: isSelected
                                      ? cs.onPrimaryContainer
                                      : isFuture
                                      ? cs.outlineVariant
                                      : cs.onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '${day.day}',
                            style: AppTheme.tabular(
                              TextStyle(
                                fontSize: 13,
                                fontWeight: isSelected || isToday
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isSelected
                                    ? cs.onPrimaryContainer
                                    : isFuture
                                    ? cs.outlineVariant
                                    : cs.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: hasActivity
                                  ? cs.primary
                                  : isSelected
                                  ? cs.primary.withValues(alpha: 0.35)
                                  : cs.outlineVariant.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          SizedBox(
            width: 26,
            child: IconButton(
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
              onPressed: onNextWeek,
              icon: Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: onNextWeek != null
                    ? cs.onSurfaceVariant
                    : cs.outlineVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BackfillChip extends StatelessWidget {
  const _BackfillChip({
    required this.date,
    required this.lang,
    required this.onJumpToToday,
  });

  final DateTime date;
  final String lang;
  final VoidCallback onJumpToToday;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final formatted = DateFormat.MMMEd(lang).format(date);

    return Row(
      children: [
        Icon(Icons.history_rounded, size: 14, color: cs.secondary),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            l10n.routinesBackfillBanner(formatted),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        TextButton(
          style: TextButton.styleFrom(
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          ),
          onPressed: onJumpToToday,
          child: Text(l10n.routinesBackToToday),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Contextual Gold-Accented Sunnah Fasting Banner
// ---------------------------------------------------------------------------

class _ContextualFastingBanner extends StatelessWidget {
  const _ContextualFastingBanner({
    required this.contextData,
    required this.lang,
    required this.hijriService,
    required this.eveReminderEnabled,
    required this.onEveReminderChanged,
  });

  final FastingBannerContext contextData;
  final String lang;
  final HijriCalendarService hijriService;
  final bool eveReminderEnabled;
  final ValueChanged<bool> onEveReminderChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final hijriMonthName = hijriService.monthName(contextData.hijriMonth, lang);
    final hijriLabel = '${contextData.hijriDay} $hijriMonthName';

    final String title = switch (contextData.kind) {
      FastingBannerKind.whiteDaysOngoing => l10n.fastingBannerWhiteDaysToday,
      FastingBannerKind.whiteDaysSoon => l10n.fastingBannerWhiteDaysInDays(
        contextData.daysUntil,
      ),
      FastingBannerKind.tomorrowMonday => l10n.fastingBannerTomorrowMonday,
      FastingBannerKind.tomorrowThursday => l10n.fastingBannerTomorrowThursday,
      FastingBannerKind.todayMonday => l10n.fastingBannerTodayMonday,
      FastingBannerKind.todayThursday => l10n.fastingBannerTodayThursday,
      FastingBannerKind.upcomingSunnah => l10n.fastingBannerNextSunnah(
        contextData.daysUntil,
      ),
    };

    final String subtitle = switch (contextData.kind) {
      FastingBannerKind.whiteDaysOngoing when
          contextData.isAlsoMondayOrThursdayToday =>
        '$hijriLabel • ${contextData.weekdayOfFast == DateTime.monday ? l10n.fastingBannerTodayMonday : l10n.fastingBannerTodayThursday}',
      _ => '$hijriLabel • ${contextData.hijriYear} AH',
    };

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: AppRadii.lgAll,
        border: Border.all(color: cs.secondary),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: cs.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: cs.secondary),
                ),
                child: Icon(
                  Icons.brightness_3_rounded,
                  size: 20,
                  color: cs.secondary,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Divider(height: 1, color: cs.outlineVariant),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Icon(
                Icons.notifications_active_outlined,
                size: 15,
                color: cs.secondary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  l10n.fastingSuhoorReminderLabel,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
              Transform.scale(
                scale: 0.82,
                child: Switch(
                  value: eveReminderEnabled,
                  onChanged: onEveReminderChanged,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Category Routine Card
// ---------------------------------------------------------------------------

class _CategoryRoutineCard extends StatelessWidget {
  const _CategoryRoutineCard({
    required this.category,
    required this.items,
    required this.lang,
    required this.onToggleOrStep,
    required this.onEdit,
  });

  final RoutineCategory category;
  final List<RoutineItemView> items;
  final String lang;
  final void Function(RoutineItemView item, int nextCount) onToggleOrStep;
  final ValueChanged<RoutineItemView> onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final colors = context.appColors;

    final completed = items.where((i) => i.isCompleted).length;
    final total = items.length;
    final ratio = total > 0 ? completed / total : 0.0;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: AppRadii.lgAll,
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _categoryTitle(l10n, category),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Text(
                '$completed/$total',
                style: AppTheme.tabular(
                  Theme.of(context).textTheme.labelSmall!.copyWith(
                    color: cs.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: AppRadii.fullAll,
            child: TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              tween: Tween<double>(end: ratio),
              builder: (_, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: 6,
                backgroundColor: colors.surfaceContainer,
                valueColor: AlwaysStoppedAnimation<Color>(cs.primary),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) Divider(height: 1, color: cs.outlineVariant),
            _RoutineRow(
              item: items[i],
              onToggleOrStep: (next) => onToggleOrStep(items[i], next),
              onEdit: () => onEdit(items[i]),
            ),
          ],
        ],
      ),
    );
  }

  String _categoryTitle(AppLocalizations l10n, RoutineCategory cat) {
    return switch (cat) {
      RoutineCategory.prayer => l10n.routineCatPrayer,
      RoutineCategory.fasting => l10n.routineCatFasting,
      RoutineCategory.dhikr => l10n.routineCatDhikr,
      RoutineCategory.charity => l10n.routineCatCharity,
      RoutineCategory.custom => l10n.routineCatCustom,
    };
  }
}

class _RoutineRow extends StatelessWidget {
  const _RoutineRow({
    required this.item,
    required this.onToggleOrStep,
    required this.onEdit,
  });

  final RoutineItemView item;
  final ValueChanged<int> onToggleOrStep;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final target = item.definition.targetCount;
    final isCounter = target > 1;
    final isDone = item.isCompleted;
    final title = localizedSunnahRoutineTitle(l10n, item.definition);
    final hint = _hintLabel(l10n, item);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          // Main toggle target
          InkWell(
            onTap: () => onToggleOrStep(isDone ? 0 : target),
            customBorder: const CircleBorder(),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Icon(
                isDone
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 22,
                color: isDone ? cs.primary : cs.outline,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: InkWell(
              onTap: isCounter
                  ? () => onToggleOrStep(
                      isDone ? 0 : (item.completedCount + 1).clamp(0, target),
                    )
                  : () => onToggleOrStep(isDone ? 0 : target),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: item.isScheduledForSelectedDay || isDone
                          ? cs.onSurface
                          : cs.onSurfaceVariant,
                    ),
                  ),
                  if (item.reminderTime != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.alarm_rounded,
                          size: 11,
                          color: cs.secondary,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          item.reminderTime!.formatLabel(),
                          style: AppTheme.tabular(
                            Theme.of(context).textTheme.labelSmall!.copyWith(
                              fontSize: 10,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          if (isCounter) ...[
            _InlineCounter(
              count: item.completedCount,
              target: target,
              onDecrement: item.completedCount > 0
                  ? () => onToggleOrStep(item.completedCount - 1)
                  : null,
              onIncrement: item.completedCount < target
                  ? () => onToggleOrStep(item.completedCount + 1)
                  : null,
            ),
          ] else ...[
            Text(
              hint,
              style: AppTheme.tabular(
                Theme.of(context).textTheme.labelSmall!.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
            ),
          ],
          const SizedBox(width: AppSpacing.xs),
          InkWell(
            onTap: onEdit,
            borderRadius: AppRadii.fullAll,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(
                Icons.more_horiz_rounded,
                size: 18,
                color: cs.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _hintLabel(AppLocalizations l10n, RoutineItemView item) {
    final key = item.definition.key;
    return switch (key) {
      'duha' => l10n.routineHintDuha,
      'rawatib' => l10n.routineHintRawatib(
        item.completedCount,
        item.definition.targetCount,
      ),
      'witr' => l10n.routineHintWitr,
      'qiyam' => l10n.routineHintQiyam,
      'mon_thu_fast' => l10n.routineHintMonThu,
      'white_days_fast' => l10n.routineHintWhiteDays,
      'quran_wird' => l10n.routineHintQuranWird(
        item.completedCount,
        item.definition.targetCount,
      ),
      'daily_sadaqah' => l10n.routineHintPrivate,
      _ => switch (item.scheduleType) {
        RoutineScheduleType.weekly => l10n.routineHintWeekly,
        RoutineScheduleType.monThu => l10n.routineHintMonThu,
        RoutineScheduleType.hijriWhiteDays => l10n.routineHintWhiteDays,
        RoutineScheduleType.daily => l10n.routineHintDaily,
      },
    };
  }
}

class _InlineCounter extends StatelessWidget {
  const _InlineCounter({
    required this.count,
    required this.target,
    required this.onDecrement,
    required this.onIncrement,
  });

  final int count;
  final int target;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final colors = context.appColors;

    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: AppRadii.fullAll,
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: onDecrement,
            borderRadius: AppRadii.fullAll,
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: Icon(
                Icons.remove_rounded,
                size: 14,
                color: onDecrement != null ? cs.onSurface : cs.outlineVariant,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              '$count/$target',
              style: AppTheme.tabular(
                TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: count >= target ? cs.primary : cs.onSurface,
                ),
              ),
            ),
          ),
          InkWell(
            onTap: onIncrement,
            borderRadius: AppRadii.fullAll,
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: Icon(
                Icons.add_rounded,
                size: 14,
                color: onIncrement != null ? cs.primary : cs.outlineVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Archived / Hidden Optional Routines Card
// ---------------------------------------------------------------------------

class _ArchivedRoutinesCard extends StatelessWidget {
  const _ArchivedRoutinesCard({
    required this.archived,
    required this.onRestore,
  });

  final List<RoutineDefinitionRow> archived;
  final ValueChanged<RoutineDefinitionRow> onRestore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: AppRadii.lgAll,
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.routinesManageArchived,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final def in archived) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    localizedSunnahRoutineTitle(l10n, def),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => onRestore(def),
                  child: Text(l10n.routineEditorEnableRoutine),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Calm Monthly Emerald Consistency Heatmap (Last 28 Days)
// ---------------------------------------------------------------------------

class _ConsistencyHeatmapCard extends StatelessWidget {
  const _ConsistencyHeatmapCard({
    required this.analytics,
    required this.selectedDateKey,
    required this.logsCount,
    required this.onSelectDay,
  });

  final RoutineAnalyticsSummary analytics;
  final String selectedDateKey;
  final int logsCount;
  final ValueChanged<DateTime> onSelectDay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final colors = context.appColors;

    Color cellColor(int level) {
      return switch (level) {
        3 => cs.primary,
        2 => cs.primary.withValues(alpha: 0.62),
        1 => cs.primary.withValues(alpha: 0.28),
        _ => colors.surfaceContainer,
      };
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: AppRadii.lgAll,
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.routineConsistencyTitle,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              Text(
                l10n.routineLast28Days,
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: cs.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: AppSpacing.xs,
              crossAxisSpacing: AppSpacing.xs,
              childAspectRatio: 1.55,
            ),
            itemCount: analytics.last28Days.length,
            itemBuilder: (context, index) {
              final cell = analytics.last28Days[index];
              final isSelected = cell.dateKey == selectedDateKey;
              return Tooltip(
                message:
                    '${cell.dateKey}: ${cell.completedCount}/${cell.scheduledCount}',
                child: InkWell(
                  onTap: () => onSelectDay(cell.date),
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                  child: Container(
                    decoration: BoxDecoration(
                      color: cellColor(cell.intensityLevel),
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                      border: cell.isToday
                          ? Border.all(color: cs.secondary, width: 1.5)
                          : isSelected
                          ? Border.all(color: cs.onSurface, width: 1)
                          : null,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.routineActiveDaysSummary(analytics.activeDaysLast28),
                  style: AppTheme.tabular(
                    Theme.of(context).textTheme.labelSmall!.copyWith(
                      fontSize: 11,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              Text(
                l10n.routineHeatmapQuiet,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontSize: 11,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              for (final level in const <int>[0, 1, 2, 3]) ...[
                Container(
                  width: 11,
                  height: 11,
                  margin: const EdgeInsets.only(right: 3),
                  decoration: BoxDecoration(
                    color: cellColor(level),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ],
              const SizedBox(width: 2),
              Text(
                l10n.routineHeatmapSteady,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontSize: 11,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Maps built-in Sunnah routine keys to localized labels across AR/FR/EN.
String localizedSunnahRoutineTitle(
  AppLocalizations l10n,
  RoutineDefinitionRow def,
) {
  return switch (def.key) {
    'adhkar_sabah' => l10n.routineAdhkarSabah,
    'adhkar_masaa' => l10n.routineAdhkarMasaa,
    'duha' => l10n.routineDuha,
    'rawatib' => l10n.routineRawatib,
    'witr' => l10n.routineWitr,
    'qiyam' => l10n.routineQiyam,
    'quran_wird' => l10n.routineQuranWird,
    'mon_thu_fast' => l10n.routineMonThuFast,
    'white_days_fast' => l10n.routineWhiteDaysFast,
    'daily_sadaqah' => l10n.routineDailySadaqah,
    'silat_rahim' => l10n.routineSilatRahim,
    _ => def.title,
  };
}
