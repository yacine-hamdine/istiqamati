import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:istiqamati/core/providers/app_preferences_provider.dart';
import 'package:istiqamati/features/adhkar/data/adhkar_repository.dart';
import 'package:istiqamati/features/adhkar/domain/adhkar_models.dart';

final Provider<AdhkarRepository> adhkarRepositoryProvider =
    Provider<AdhkarRepository>((ref) => AdhkarRepository());

final FutureProvider<List<AdhkarCategory>> adhkarCategoriesProvider =
    FutureProvider<List<AdhkarCategory>>((ref) {
      return ref.watch(adhkarRepositoryProvider).loadCategories();
    });

/// Persists daily Adhkar tap counts in `SharedPreferences` keyed by local date
/// (`adhkar_counts_YYYY-MM-DD`).
class AdhkarProgressNotifier extends Notifier<Map<String, int>> {
  String _loadedDateKey = '';

  String _todayKey() {
    final now = DateTime.now();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return 'adhkar_counts_${now.year}-$m-$d';
  }

  Map<String, int> _loadForKey(String key) {
    final prefs = ref.read(sharedPreferencesProvider);
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return const <String, int>{};
    try {
      final decoded = jsonDecode(raw) as Map<String, Object?>;
      return decoded.map(
        (k, value) => MapEntry(k, (value as num?)?.toInt() ?? 0),
      );
    } catch (_) {
      return const <String, int>{};
    }
  }

  Map<String, int> _currentDayState() {
    final today = _todayKey();
    if (_loadedDateKey != today) {
      _loadedDateKey = today;
      return _loadForKey(today);
    }
    return state;
  }

  @override
  Map<String, int> build() {
    ref.watch(sharedPreferencesProvider);
    final today = _todayKey();
    _loadedDateKey = today;
    return _loadForKey(today);
  }

  /// Increments count for [itemId] up to [targetCount] and persists it.
  /// Returns `true` on the exact tap that completes [targetCount].
  bool increment(String itemId, int targetCount) {
    final base = _currentDayState();
    final current = base[itemId] ?? 0;
    if (current >= targetCount) return false;

    final next = current + 1;
    final updated = Map<String, int>.from(base)..[itemId] = next;
    state = updated;
    _persist(updated);
    return next == targetCount;
  }

  void resetItem(String itemId) {
    final base = _currentDayState();
    if (!base.containsKey(itemId)) {
      if (state != base) state = base;
      return;
    }
    final updated = Map<String, int>.from(base)..remove(itemId);
    state = updated;
    _persist(updated);
  }

  void resetCategory(Iterable<String> itemIds) {
    final base = _currentDayState();
    final updated = Map<String, int>.from(base);
    var changed = false;
    for (final id in itemIds) {
      if (updated.remove(id) != null) changed = true;
    }
    if (!changed) {
      if (state != base) state = base;
      return;
    }
    state = updated;
    _persist(updated);
  }

  void _persist(Map<String, int> map) {
    ref
        .read(sharedPreferencesProvider)
        .setString(_loadedDateKey, jsonEncode(map));
  }
}

final NotifierProvider<AdhkarProgressNotifier, Map<String, int>>
adhkarProgressProvider =
    NotifierProvider<AdhkarProgressNotifier, Map<String, int>>(
      AdhkarProgressNotifier.new,
    );
