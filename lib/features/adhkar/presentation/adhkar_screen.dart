import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import 'package:istiqamati/core/theme/app_theme.dart';
import 'package:istiqamati/features/adhkar/domain/adhkar_models.dart';
import 'package:istiqamati/features/adhkar/presentation/adhkar_providers.dart';
import 'package:istiqamati/features/prayer/presentation/prayer_providers.dart';
import 'package:istiqamati/features/settings/presentation/user_settings_provider.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// Offline *Hisn al-Muslim* Adhkar & Duas screen with interactive Tasbih ring
/// counter, per-category progress tracking, and morning/evening reminder
/// toggles wired to `AdhanNotificationService`.
class AdhkarScreen extends ConsumerStatefulWidget {
  const AdhkarScreen({
    this.initialCategoryId,
    super.key,
  });

  final String? initialCategoryId;

  @override
  ConsumerState<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends ConsumerState<AdhkarScreen> {
  String? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    _selectedCategoryId = widget.initialCategoryId;
  }

  @override
  void didUpdateWidget(covariant AdhkarScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCategoryId != null &&
        widget.initialCategoryId != oldWidget.initialCategoryId) {
      _selectedCategoryId = widget.initialCategoryId;
    }
  }

  IconData _mapCategoryIcon(String iconKey) {
    return switch (iconKey) {
      'wb_sunny_outlined' => Icons.wb_sunny_outlined,
      'nights_stay_outlined' => Icons.nights_stay_outlined,
      'auto_awesome_outlined' => Icons.auto_awesome_outlined,
      'bedtime_outlined' => Icons.bedtime_outlined,
      'alarm_outlined' => Icons.alarm_outlined,
      'mosque_outlined' => Icons.mosque_outlined,
      'flight_takeoff_outlined' => Icons.flight_takeoff_outlined,
      'healing_outlined' => Icons.healing_outlined,
      _ => Icons.menu_book_outlined,
    };
  }

  Future<void> _updateReminder({
    bool? morning,
    bool? evening,
  }) async {
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(userSettingsRepositoryProvider);
    final notif = ref.read(adhanNotificationServiceProvider);
    await repo.updateAdhkarReminders(morning: morning, evening: evening);
    final updated = await repo.getSettings();
    try {
      await notif.scheduleRollingWindow(settings: updated);
    } catch (_) {
      // Safe no-op on unsupported platforms / test hosts.
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.adhkarReminderUpdatedSnackbar)),
    );
  }

  Future<void> _confirmResetCategory(AdhkarCategory category) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.adhkarResetCategory),
        content: Text(l10n.adhkarResetConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.adhkarResetCategory),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    ref
        .read(adhkarProgressProvider.notifier)
        .resetCategory(category.items.map((e) => e.id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final lang = Localizations.localeOf(context).languageCode;
    final categoriesAsync = ref.watch(adhkarCategoriesProvider);
    final progressMap = ref.watch(adhkarProgressProvider);
    final settings = ref.watch(userSettingsProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.routeAdhkar,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              l10n.routeAdhkarSubtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
      body: categoriesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: Text(
            l10n.commonRetry,
            style: TextStyle(color: cs.onSurfaceVariant),
          ),
        ),
        data: (categories) {
          if (categories.isEmpty) {
            return const SizedBox.shrink();
          }

          final activeCategory = categories.firstWhere(
            (c) => c.id == _selectedCategoryId,
            orElse: () => categories.first,
          );

          final completedItems = activeCategory.items
              .where((item) => (progressMap[item.id] ?? 0) >= item.targetCount)
              .length;
          final totalItems = activeCategory.items.length;
          final categoryRatio = totalItems == 0
              ? 0.0
              : completedItems / totalItems;

          return CustomScrollView(
            slivers: [
              // Morning & Evening Reminders strip
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                  child: _AdhkarRemindersCard(
                    morningEnabled: settings?.adhkarMorningReminder ?? false,
                    eveningEnabled: settings?.adhkarEveningReminder ?? false,
                    onMorningChanged: (v) => _updateReminder(morning: v),
                    onEveningChanged: (v) => _updateReminder(evening: v),
                  ),
                ),
              ),

              // Horizontal category selector (unconstrained height to respect font scaling)
              SliverToBoxAdapter(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (var index = 0; index < categories.length; index++) ...[
                        if (index > 0) const SizedBox(width: 8),
                        Builder(
                          builder: (context) {
                            final cat = categories[index];
                            final isSelected = cat.id == activeCategory.id;
                            final doneCount = cat.items
                                .where(
                                  (i) =>
                                      (progressMap[i.id] ?? 0) >= i.targetCount,
                                )
                                .length;
                            final isComplete =
                                cat.items.isNotEmpty &&
                                doneCount == cat.items.length;

                            return ChoiceChip(
                              avatar: Icon(
                                isComplete
                                    ? Icons.check_circle_rounded
                                    : _mapCategoryIcon(cat.iconKey),
                                size: 16,
                                color: isSelected
                                    ? cs.onPrimary
                                    : (isComplete ? cs.secondary : cs.primary),
                              ),
                              label: Text(cat.localizedTitle(lang)),
                              selected: isSelected,
                              onSelected: (_) =>
                                  setState(() => _selectedCategoryId = cat.id),
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isSelected ? cs.onPrimary : cs.onSurface,
                              ),
                              selectedColor: cs.primary,
                              backgroundColor: cs.surface,
                              side: BorderSide(
                                color: isSelected
                                    ? cs.primary
                                    : cs.outlineVariant,
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // Category header & progress bar
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cs.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: cs.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    activeCategory.localizedTitle(lang),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    completedItems == totalItems &&
                                            totalItems > 0
                                        ? l10n.adhkarCategoryComplete
                                        : activeCategory.localizedSubtitle(
                                            lang,
                                          ),
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color:
                                              completedItems == totalItems &&
                                                  totalItems > 0
                                              ? cs.secondary
                                              : cs.onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: cs.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                l10n.adhkarProgressLabel(
                                  completedItems,
                                  totalItems,
                                ),
                                style: AppTheme.tabular(
                                  TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: cs.primary,
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: l10n.adhkarResetCategory,
                              visualDensity: VisualDensity.compact,
                              icon: Icon(
                                Icons.refresh_rounded,
                                size: 20,
                                color: cs.onSurfaceVariant,
                              ),
                              onPressed: () =>
                                  _confirmResetCategory(activeCategory),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: categoryRatio,
                            minHeight: 6,
                            backgroundColor: cs.outlineVariant.withValues(
                              alpha: 0.5,
                            ),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              categoryRatio >= 1.0
                                  ? cs.secondary
                                  : cs.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Adhkar items list with interactive Tasbih ring
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                sliver: SliverList.separated(
                  itemCount: activeCategory.items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final item = activeCategory.items[index];
                    final count = progressMap[item.id] ?? 0;

                    return _AdhkarItemCard(
                      item: item,
                      currentCount: count,
                      lang: lang,
                      onTapCount: () {
                        final justCompleted = ref
                            .read(adhkarProgressProvider.notifier)
                            .increment(item.id, item.targetCount);
                        if (justCompleted) {
                          HapticFeedback.mediumImpact();
                        } else if (count < item.targetCount) {
                          HapticFeedback.lightImpact();
                        }
                      },
                      onReset: () {
                        ref
                            .read(adhkarProgressProvider.notifier)
                            .resetItem(item.id);
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AdhkarRemindersCard extends StatelessWidget {
  const _AdhkarRemindersCard({
    required this.morningEnabled,
    required this.eveningEnabled,
    required this.onMorningChanged,
    required this.onEveningChanged,
  });

  final bool morningEnabled;
  final bool eveningEnabled;
  final ValueChanged<bool> onMorningChanged;
  final ValueChanged<bool> onEveningChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(
            Icons.notifications_active_outlined,
            size: 18,
            color: cs.secondary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Wrap(
              spacing: 12,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _CompactSwitchChip(
                  label: l10n.adhkarMorningReminderLabel,
                  value: morningEnabled,
                  onChanged: onMorningChanged,
                ),
                _CompactSwitchChip(
                  label: l10n.adhkarEveningReminderLabel,
                  value: eveningEnabled,
                  onChanged: onEveningChanged,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactSwitchChip extends StatelessWidget {
  const _CompactSwitchChip({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: cs.onSurface,
          ),
        ),
        const SizedBox(width: 4),
        Transform.scale(
          scale: 0.8,
          child: Switch(
            value: value,
            onChanged: onChanged,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
      ],
    );
  }
}

class _AdhkarItemCard extends StatelessWidget {
  const _AdhkarItemCard({
    required this.item,
    required this.currentCount,
    required this.lang,
    required this.onTapCount,
    required this.onReset,
  });

  final AdhkarItem item;
  final int currentCount;
  final String lang;
  final VoidCallback onTapCount;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final isDone = currentCount >= item.targetCount;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDone ? cs.secondary.withValues(alpha: 0.55) : cs.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Arabic text
          SelectableText(
            item.arabic,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            style: AppTheme.arabicUi(
              fontSize: 20,
              height: 1.95,
              color: cs.onSurface,
            ),
          ),
          if (lang != 'ar' && item.transliteration.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              item.transliteration,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontStyle: FontStyle.italic,
                color: cs.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ],
          if (lang != 'ar') ...[
            const SizedBox(height: 8),
            Text(
              item.localizedTranslation(lang),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                height: 1.55,
                color: cs.onSurface,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Divider(height: 1, color: cs.outlineVariant),
          const SizedBox(height: 12),

          // Footer: source + share/copy + interactive Tasbih ring
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: cs.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item.localizedSource(lang),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: cs.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: l10n.commonCopy,
                          icon: Icon(
                            Icons.copy_rounded,
                            size: 17,
                            color: cs.onSurfaceVariant,
                          ),
                          onPressed: () {
                            final text = lang == 'ar'
                                ? '${item.arabic}\n\n— ${item.sourceAr}'
                                : '${item.arabic}\n\n${item.localizedTranslation(lang)}\n\n— ${item.localizedSource(lang)}';
                            Clipboard.setData(ClipboardData(text: text));
                          },
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: l10n.commonShare,
                          icon: Icon(
                            Icons.ios_share_rounded,
                            size: 17,
                            color: cs.onSurfaceVariant,
                          ),
                          onPressed: () {
                            final text = lang == 'ar'
                                ? '${item.arabic}\n\n— ${item.sourceAr}'
                                : '${item.arabic}\n\n${item.localizedTranslation(lang)}\n\n— ${item.localizedSource(lang)}';
                            SharePlus.instance.share(ShareParams(text: text));
                          },
                        ),
                        if (currentCount > 0)
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: l10n.adhkarResetCategory,
                            icon: Icon(
                              Icons.replay_rounded,
                              size: 17,
                              color: cs.onSurfaceVariant,
                            ),
                            onPressed: onReset,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _TasbihRingButton(
                current: currentCount,
                target: item.targetCount,
                onTap: onTapCount,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TasbihRingButton extends StatelessWidget {
  const _TasbihRingButton({
    required this.current,
    required this.target,
    required this.onTap,
  });

  final int current;
  final int target;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final progress = target <= 0 ? 1.0 : (current / target).clamp(0.0, 1.0);
    final isDone = current >= target;

    return Semantics(
      button: true,
      label: '${l10n.adhkarTapToCount}: $current / $target',
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 68,
          height: 68,
          child: CustomPaint(
            painter: _TasbihRingPainter(
              progress: progress,
              trackColor: cs.outlineVariant.withValues(alpha: 0.6),
              progressColor: isDone ? cs.secondary : cs.primary,
            ),
            child: Center(
              child: isDone
                  ? Icon(
                      Icons.check_rounded,
                      color: cs.secondary,
                      size: 28,
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$current',
                          style: AppTheme.tabular(
                            TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: cs.primary,
                              height: 1.0,
                            ),
                          ),
                        ),
                        Text(
                          '/ $target',
                          style: AppTheme.tabular(
                            TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TasbihRingPainter extends CustomPainter {
  const _TasbihRingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 4;

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..color = trackColor;

    final progressPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..color = progressColor;

    canvas.drawCircle(center, radius, trackPaint);
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TasbihRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.progressColor != progressColor;
  }
}
