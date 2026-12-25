import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/core/theme/app_theme.dart';
import 'package:istiqamati/features/calendar/domain/hijri_models.dart';
import 'package:istiqamati/features/calendar/presentation/calendar_providers.dart';
import 'package:istiqamati/features/settings/presentation/user_settings_provider.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// Full monthly Hijri/Gregorian dual calendar and upcoming Islamic celebrations
/// screen matching Stitch Screen 3B.
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  int? _displayedYear;
  int? _displayedMonth;
  HijriDateValue? _selectedDay;

  void _shiftMonth(int delta) {
    final service = ref.read(hijriCalendarServiceProvider);
    final today = ref.read(todayHijriDateProvider);
    final currentYear = _displayedYear ?? today.year;
    final currentMonth = _displayedMonth ?? today.month;
    final shifted = service.shiftMonth(currentYear, currentMonth, delta);
    setState(() {
      _displayedYear = shifted.year;
      _displayedMonth = shifted.month;
      _selectedDay = null;
    });
  }

  void _jumpToToday() {
    final today = ref.read(todayHijriDateProvider);
    setState(() {
      _displayedYear = today.year;
      _displayedMonth = today.month;
      _selectedDay = today;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final localeCode = locale.languageCode;

    final service = ref.watch(hijriCalendarServiceProvider);
    final offsetDays = ref.watch(userSettingsProvider).value?.hijriOffset ?? 0;
    final today = ref.watch(todayHijriDateProvider);
    final events = ref.watch(upcomingIslamicEventsProvider);

    final year = _displayedYear ?? today.year;
    final month = _displayedMonth ?? today.month;
    final canGoPrev = service.canShiftMonth(year, month, -1);
    final canGoNext = service.canShiftMonth(year, month, 1);
    final grid = service.buildMonthGrid(
      year: year,
      month: month,
      offsetDays: offsetDays,
    );

    final gregorianFmt = DateFormat.yMMMM(localeCode);
    final firstGregLabel = gregorianFmt.format(grid.firstGregorian);
    final lastGregLabel = gregorianFmt.format(grid.lastGregorian);
    final gregorianRange = firstGregLabel == lastGregLabel
        ? firstGregLabel
        : '$firstGregLabel – $lastGregLabel';

    final localizedMonth = service.monthName(month, localeCode);
    final arabicMonth = service.monthName(month, 'ar');

    final weekdayLabels = localeCode == 'ar'
        ? const <String>['إث', 'ثل', 'أر', 'خم', 'جم', 'سب', 'أح']
        : localeCode == 'fr'
        ? const <String>['L', 'M', 'M', 'J', 'V', 'S', 'D']
        : const <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Flexible(
                  child: Text(
                    '$localizedMonth $year',
                    style: theme.textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (localeCode != 'ar') ...<Widget>[
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: Text(
                      arabicMonth,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.arabicUi(
                        fontSize: 14,
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            Text(
              gregorianRange,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.tabular(theme.textTheme.bodySmall!),
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.calendarToday,
            onPressed: _jumpToToday,
            icon: const Icon(Icons.today_rounded, size: 20),
          ),
          IconButton(
            tooltip: l10n.commonBack,
            onPressed: canGoPrev ? () => _shiftMonth(-1) : null,
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          IconButton(
            tooltip: l10n.commonExplore,
            onPressed: canGoNext ? () => _shiftMonth(1) : null,
            icon: const Icon(Icons.chevron_right_rounded),
          ),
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
            // Full-Month Dual Calendar Card
            Card(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                child: Column(
                  children: <Widget>[
                    // Weekday Headers (Fri accented in primary)
                    Row(
                      children: List<Widget>.generate(7, (i) {
                        final isFriday = i == 4;
                        return Expanded(
                          child: Center(
                            child: Text(
                              weekdayLabels[i],
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: isFriday
                                    ? colorScheme.primary
                                    : colorScheme.onSurfaceVariant,
                                fontWeight: isFriday
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const Divider(height: 1),
                    const SizedBox(height: AppSpacing.sm),
                    // Days Grid
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 7,
                            mainAxisSpacing: AppSpacing.xs,
                            crossAxisSpacing: AppSpacing.xs,
                            mainAxisExtent: 46,
                          ),
                      itemCount: grid.leadingEmptyCells + grid.days.length,
                      itemBuilder: (_, index) {
                        if (index < grid.leadingEmptyCells) {
                          return const SizedBox.shrink();
                        }
                        final cell = grid.days[index - grid.leadingEmptyCells];
                        final isSelected =
                            _selectedDay != null &&
                            _selectedDay!.gregorianDate ==
                                cell.hijri.gregorianDate;
                        return _DayCell(
                          cell: cell,
                          isSelected: isSelected,
                          onTap: () => setState(() => _selectedDay = cell.hijri),
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Divider(height: 1),
                    const SizedBox(height: AppSpacing.sm),
                    // Legend (wraps cleanly on 360dp FR/EN screens)
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        spacing: AppSpacing.md,
                        runSpacing: AppSpacing.xs,
                        alignment: WrapAlignment.spaceBetween,
                        children: <Widget>[
                          _LegendItem(
                            color: colorScheme.primary,
                            filled: true,
                            label:
                                '${l10n.calendarToday} (${today.day} ${service.monthName(today.month, localeCode)})',
                          ),
                          _LegendItem(
                            color: colorScheme.secondary,
                            filled: false,
                            label: l10n.calendarWhiteDaysLegend,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (_selectedDay != null) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              _SelectedDayCard(
                day: _selectedDay!,
                monthName: service.monthName(_selectedDay!.month, localeCode),
                localeCode: localeCode,
              ),
            ],

            const SizedBox(height: AppSpacing.lg),

            // Upcoming Islamic Celebrations & Key Dates Card
            Card(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.calendarUpcomingEvents,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ...List<Widget>.generate(events.length, (index) {
                      final event = events[index];
                      return Column(
                        children: <Widget>[
                          if (index > 0) const Divider(height: 1),
                          _EventRow(
                            event: event,
                            monthName: service.monthName(
                              event.hijriMonth,
                              localeCode,
                            ),
                            localeCode: localeCode,
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.cell,
    required this.isSelected,
    required this.onTap,
  });

  final HijriCalendarDayCell cell;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final Color bgColor;
    final Border? border;
    final Color primaryText;
    final Color secondaryText;

    if (cell.isToday) {
      bgColor = colorScheme.primary;
      border = Border.all(color: colorScheme.secondary, width: 2);
      primaryText = colorScheme.onPrimary;
      secondaryText = colorScheme.onPrimary.withValues(alpha: 0.85);
    } else if (cell.isWhiteDay) {
      bgColor = context.appColors.surfaceContainer;
      border = Border.all(color: colorScheme.secondary);
      primaryText = colorScheme.onSurface;
      secondaryText = colorScheme.onSurfaceVariant;
    } else if (cell.isSpecialEventDay) {
      bgColor = colorScheme.primaryContainer;
      border = isSelected ? Border.all(color: colorScheme.primary) : null;
      primaryText = colorScheme.onPrimaryContainer;
      secondaryText = colorScheme.onPrimaryContainer.withValues(alpha: 0.8);
    } else {
      bgColor = isSelected
          ? context.appColors.surfaceContainer
          : Colors.transparent;
      border = isSelected ? Border.all(color: colorScheme.primary) : null;
      primaryText = colorScheme.onSurface;
      secondaryText = colorScheme.onSurfaceVariant;
    }

    return Material(
      color: bgColor,
      borderRadius: AppRadii.mdAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.mdAll,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: AppRadii.mdAll,
            border: border,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                '${cell.hijri.day}',
                style: AppTheme.tabular(
                  theme.textTheme.titleSmall!.copyWith(
                    color: primaryText,
                    height: 1.05,
                  ),
                ),
              ),
              Text(
                '${cell.hijri.gregorianDate.day}',
                style: AppTheme.tabular(
                  theme.textTheme.labelSmall!.copyWith(
                    color: secondaryText,
                    fontSize: 10,
                    height: 1.05,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.filled,
    required this.label,
  });

  final Color color;
  final bool filled;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? color : Colors.transparent,
            border: filled ? null : Border.all(color: color, width: 1.5),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _SelectedDayCard extends StatelessWidget {
  const _SelectedDayCard({
    required this.day,
    required this.monthName,
    required this.localeCode,
  });

  final HijriDateValue day;
  final String monthName;
  final String localeCode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final gregLabel = DateFormat.yMMMEd(localeCode).format(day.gregorianDate);

    return Card(
      color: context.appColors.surfaceContainer,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '${day.day} $monthName ${day.year}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.tabular(theme.textTheme.titleSmall!),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    gregLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.tabular(theme.textTheme.bodySmall!),
                  ),
                ],
              ),
            ),
            if (day.isWhiteDay) ...<Widget>[
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Chip(
                  label: Text(
                    l10n.calendarWhiteDaysLegend,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  side: BorderSide(color: theme.colorScheme.secondary),
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ] else if (day.isOddLastTenRamadan) ...<Widget>[
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Chip(
                  label: Text(
                    l10n.eventLaylatAlQadr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  backgroundColor: theme.colorScheme.primaryContainer,
                  side: BorderSide.none,
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EventRow extends StatelessWidget {
  const _EventRow({
    required this.event,
    required this.monthName,
    required this.localeCode,
  });

  final IslamicEventOccurrence event;
  final String monthName;
  final String localeCode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    final title = switch (event.type) {
      IslamicEventType.ramadanStart => l10n.eventRamadanStart,
      IslamicEventType.laylatAlQadr => l10n.eventLaylatAlQadr,
      IslamicEventType.eidAlFitr => l10n.eventEidAlFitr,
      IslamicEventType.dhulHijjahFirstTen => l10n.eventDhulHijjahTen,
      IslamicEventType.dayOfArafah => l10n.eventDayOfArafah,
      IslamicEventType.eidAlAdha => l10n.eventEidAlAdha,
      IslamicEventType.islamicNewYear => l10n.eventIslamicNewYear,
      IslamicEventType.ashura => l10n.eventAshura,
      IslamicEventType.whiteDays => l10n.eventWhiteDays,
    };

    final gregLabel = DateFormat.yMMMd(localeCode).format(event.gregorianDate);
    final badgeText = event.isOngoing
        ? l10n.calendarOngoing
        : event.daysRemaining == 0
        ? l10n.calendarEventToday
        : l10n.calendarInDays(event.daysRemaining);
    final highlightBadge = event.isOngoing || event.daysRemaining == 0;

    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: theme.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(
                  '${event.hijriDay} $monthName ${event.hijriYear} • $gregLabel',
                  style: AppTheme.tabular(theme.textTheme.bodySmall!),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: highlightBadge
                  ? colorScheme.primaryContainer
                  : context.appColors.surfaceContainer,
              borderRadius: AppRadii.fullAll,
              border: highlightBadge
                  ? null
                  : Border.all(color: colorScheme.outlineVariant),
            ),
            child: Text(
              badgeText,
              style: AppTheme.tabular(
                theme.textTheme.labelSmall!.copyWith(
                  color: highlightBadge
                      ? colorScheme.onPrimaryContainer
                      : colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
