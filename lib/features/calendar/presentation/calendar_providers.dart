import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:istiqamati/features/calendar/data/hijri_calendar_service.dart';
import 'package:istiqamati/features/calendar/domain/hijri_models.dart';
import 'package:istiqamati/features/settings/presentation/user_settings_provider.dart';

part 'calendar_providers.g.dart';

@Riverpod(keepAlive: true)
HijriCalendarService hijriCalendarService(Ref ref) {
  return const HijriCalendarService();
}

@riverpod
HijriDateValue todayHijriDate(Ref ref) {
  final settings = ref.watch(userSettingsProvider).value;
  final offset = settings?.hijriOffset ?? 0;
  return ref
      .watch(hijriCalendarServiceProvider)
      .toHijri(DateTime.now(), offsetDays: offset);
}

@riverpod
List<IslamicEventOccurrence> upcomingIslamicEvents(Ref ref) {
  final settings = ref.watch(userSettingsProvider).value;
  final offset = settings?.hijriOffset ?? 0;
  return ref
      .watch(hijriCalendarServiceProvider)
      .computeUpcomingEvents(offsetDays: offset);
}
