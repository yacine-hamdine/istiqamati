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
  String _todayKey() {
    final now = DateTime.now();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return 'adhkar_counts_${now.year}-$m-$d';
  }

  @override
  Map<String, int> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(_todayKey());
    if (raw == null || raw.isEmpty) return const <String, int>{};
    try {
      final decoded = jsonDecode(raw) as Map<String, Object?>;
      return decoded.map(
        (key, value) => MapEntry(key, (value as num?)?.toInt() ?? 0),
      );
    } catch (_) {
      return const <String, int>{};
    }
  }

  /// Increments count for [itemId] up to [targetCount] and persists it.
  /// Returns `true` on the exact tap that completes [targetCount].
  bool increment(String itemId, int targetCount) {
    final current = state[itemId] ?? 0;
    if (current >= targetCount) return false;

    final next = current + 1;
    final updated = Map<String, int>.from(state)..[itemId] = next;
    state = updated;
    _persist(updated);
    return next == targetCount;
  }

  void resetItem(String itemId) {
    if (!state.containsKey(itemId)) return;
    final updated = Map<String, int>.from(state)..remove(itemId);
    state = updated;
    _persist(updated);
  }

  void resetCategory(Iterable<String> itemIds) {
    final updated = Map<String, int>.from(state);
    var changed = false;
    for (final id in itemIds) {
      if (updated.remove(id) != null) changed = true;
    }
    if (!changed) return;
    state = updated;
    _persist(updated);
  }

  void _persist(Map<String, int> map) {
    ref.read(sharedPreferencesProvider).setString(_todayKey(), jsonEncode(map));
  }
}

final NotifierProvider<AdhkarProgressNotifier, Map<String, int>>
adhkarProgressProvider =
    NotifierProvider<AdhkarProgressNotifier, Map<String, int>>(
      AdhkarProgressNotifier.new,
    );
