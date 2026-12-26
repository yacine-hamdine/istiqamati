import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/core/database/app_database.dart';
import 'package:istiqamati/core/theme/app_theme.dart';
import 'package:istiqamati/features/home/presentation/home_dashboard_providers.dart';
import 'package:istiqamati/features/prayer/presentation/prayer_providers.dart';
import 'package:istiqamati/features/routines/domain/routine_models.dart';
import 'package:istiqamati/features/routines/presentation/routines_providers.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// Opens the modal bottom sheet to create a custom routine or edit an existing
/// Sunnah / custom routine (name, category, schedule, target, reminder).
Future<void> showRoutineEditorSheet({
  required BuildContext context,
  RoutineDefinitionRow? existing,
  RoutineReminderTime? existingReminder,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
    ),
    builder: (ctx) => RoutineEditorSheet(
      existing: existing,
      existingReminder: existingReminder,
    ),
  );
}

class RoutineEditorSheet extends ConsumerStatefulWidget {
  const RoutineEditorSheet({
    this.existing,
    this.existingReminder,
    super.key,
  });

  final RoutineDefinitionRow? existing;
  final RoutineReminderTime? existingReminder;

  @override
  ConsumerState<RoutineEditorSheet> createState() => _RoutineEditorSheetState();
}

class _RoutineEditorSheetState extends ConsumerState<RoutineEditorSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late RoutineCategory _category;
  late RoutineScheduleType _scheduleType;
  late int _targetCount;
  late bool _isArchived;
  RoutineReminderTime? _reminderTime;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;
  bool get _isCustom => widget.existing?.key == null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameController = TextEditingController(text: e?.title ?? '');
    _category = e != null
        ? RoutineCategory.fromDbValue(e.category)
        : RoutineCategory.custom;
    _scheduleType = e != null
        ? RoutineScheduleType.fromDbValue(e.scheduleType)
        : RoutineScheduleType.daily;
    _targetCount = e?.targetCount ?? 1;
    _isArchived = e?.isArchived ?? false;
    _reminderTime = widget.existingReminder;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickReminderTime() async {
    final initial = _reminderTime != null
        ? TimeOfDay(hour: _reminderTime!.hour, minute: _reminderTime!.minute)
        : const TimeOfDay(hour: 7, minute: 30);
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null || !mounted) return;
    setState(() {
      _reminderTime = RoutineReminderTime(
        hour: picked.hour,
        minute: picked.minute,
      );
    });
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);

    final repo = ref.read(routinesRepositoryProvider);
    final reminderNotifier = ref.read(routineReminderTimesProvider.notifier);
    final notif = ref.read(adhanNotificationServiceProvider);
    final localeCode = Localizations.localeOf(context).languageCode;
    final title = _nameController.text.trim();

    try {
      int routineId;
      if (_isEditing) {
        routineId = widget.existing!.id;
        await repo.updateRoutine(
          id: routineId,
          title: title,
          category: _category,
          scheduleType: _scheduleType,
          targetCount: _targetCount,
          isArchived: _isArchived,
        );
      } else {
        routineId = await repo.createCustomRoutine(
          title: title,
          category: _category,
          scheduleType: _scheduleType,
          targetCount: _targetCount,
        );
      }

      await reminderNotifier.setReminder(
        routineId,
        _isArchived ? null : _reminderTime,
      );

      try {
        if (!_isArchived && _reminderTime != null) {
          await notif.scheduleRoutineReminder(
            routineId: routineId,
            title: title,
            hour: _reminderTime!.hour,
            minute: _reminderTime!.minute,
            locale: localeCode,
          );
        } else {
          await notif.cancelRoutineReminder(routineId);
        }
      } catch (_) {
        // Safe no-op on non-mobile platforms / tests.
      }

      if (!mounted) return;
      ref.invalidate(homeIstiqamaControllerProvider);
      Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final existing = widget.existing;
    if (existing == null) return;
    final repo = ref.read(routinesRepositoryProvider);
    final reminderNotifier = ref.read(routineReminderTimesProvider.notifier);
    final notif = ref.read(adhanNotificationServiceProvider);
    setState(() => _saving = true);
    try {
      await repo.deleteRoutine(existing.id);
      await reminderNotifier.setReminder(existing.id, null);
      try {
        await notif.cancelRoutineReminder(existing.id);
      } catch (_) {}
      if (!mounted) return;
      ref.invalidate(homeIstiqamaControllerProvider);
      Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.xl + bottomInset,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isEditing
                    ? l10n.routineEditorEditTitle
                    : l10n.routineEditorAddTitle,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.lg),

              // Habit name
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.routineEditorNameLabel,
                  hintText: l10n.routineEditorNameHint,
                ),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? l10n.routineEditorNameRequired
                    : null,
              ),
              const SizedBox(height: AppSpacing.lg),

              // Category selector
              Text(
                l10n.routineEditorCategoryLabel,
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: RoutineCategory.values.map((cat) {
                  final selected = cat == _category;
                  return ChoiceChip(
                    label: Text(_categoryLabel(l10n, cat)),
                    selected: selected,
                    onSelected: (_) => setState(() => _category = cat),
                    selectedColor: cs.primaryContainer,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: selected ? cs.onPrimaryContainer : cs.onSurface,
                    ),
                    side: BorderSide(
                      color: selected ? cs.primary : cs.outlineVariant,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Schedule type
              Text(
                l10n.routineEditorScheduleLabel,
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: RoutineScheduleType.values.map((type) {
                  final selected = type == _scheduleType;
                  return ChoiceChip(
                    label: Text(_scheduleLabel(l10n, type)),
                    selected: selected,
                    onSelected: (_) => setState(() => _scheduleType = type),
                    selectedColor: cs.primaryContainer,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: selected ? cs.onPrimaryContainer : cs.onSurface,
                    ),
                    side: BorderSide(
                      color: selected ? cs.primary : cs.outlineVariant,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Target count stepper + presets
              Text(
                l10n.routineEditorTargetLabel,
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceContainer,
                  borderRadius: AppRadii.mdAll,
                  border: Border.all(color: cs.outlineVariant),
                ),
                child: Row(
                  children: [
                    IconButton.outlined(
                      visualDensity: VisualDensity.compact,
                      onPressed: _targetCount > 1
                          ? () => setState(() => _targetCount--)
                          : null,
                      icon: const Icon(Icons.remove_rounded, size: 18),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          '$_targetCount',
                          style: AppTheme.tabular(
                            Theme.of(context).textTheme.titleMedium!,
                          ),
                        ),
                      ),
                    ),
                    IconButton.outlined(
                      visualDensity: VisualDensity.compact,
                      onPressed: _targetCount < 500
                          ? () => setState(() => _targetCount++)
                          : null,
                      icon: const Icon(Icons.add_rounded, size: 18),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                children: const <int>[1, 4, 12, 33, 100].map((preset) {
                  final selected = _targetCount == preset;
                  return ActionChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      '$preset',
                      style: AppTheme.tabular(
                        TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: selected ? cs.onPrimary : cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                    backgroundColor: selected ? cs.primary : cs.surface,
                    side: BorderSide(
                      color: selected ? cs.primary : cs.outlineVariant,
                    ),
                    onPressed: () => setState(() => _targetCount = preset),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Optional local reminder toggle + time picker
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: AppRadii.mdAll,
                  border: Border.all(color: cs.outlineVariant),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.notifications_none_rounded,
                      size: 20,
                      color: cs.secondary,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.routineEditorReminderLabel,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          Text(
                            _reminderTime != null
                                ? _reminderTime!.formatLabel()
                                : l10n.routineEditorReminderOff,
                            style: AppTheme.tabular(
                              Theme.of(context).textTheme.bodySmall!,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_reminderTime != null)
                      TextButton(
                        onPressed: _pickReminderTime,
                        child: Text(_reminderTime!.formatLabel()),
                      ),
                    Switch(
                      value: _reminderTime != null,
                      onChanged: (enabled) async {
                        if (enabled) {
                          await _pickReminderTime();
                        } else {
                          setState(() => _reminderTime = null);
                        }
                      },
                    ),
                  ],
                ),
              ),

              if (_isEditing) ...[
                const SizedBox(height: AppSpacing.md),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    _isArchived
                        ? l10n.routineEditorEnableRoutine
                        : l10n.routineEditorDisableRoutine,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  value: !_isArchived,
                  onChanged: (enabled) => setState(() => _isArchived = !enabled),
                ),
              ],

              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.commonSave),
              ),
              if (_isEditing && _isCustom) ...[
                const SizedBox(height: AppSpacing.sm),
                TextButton.icon(
                  onPressed: _saving ? null : _delete,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: cs.error,
                  ),
                  label: Text(
                    l10n.routineEditorDeleteRoutine,
                    style: TextStyle(color: cs.error),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _categoryLabel(AppLocalizations l10n, RoutineCategory cat) {
    return switch (cat) {
      RoutineCategory.prayer => l10n.routineCatPrayer,
      RoutineCategory.fasting => l10n.routineCatFasting,
      RoutineCategory.dhikr => l10n.routineCatDhikr,
      RoutineCategory.charity => l10n.routineCatCharity,
      RoutineCategory.custom => l10n.routineCatCustom,
    };
  }

  String _scheduleLabel(AppLocalizations l10n, RoutineScheduleType type) {
    return switch (type) {
      RoutineScheduleType.daily => l10n.routineScheduleDaily,
      RoutineScheduleType.weekly => l10n.routineScheduleWeekly,
      RoutineScheduleType.monThu => l10n.routineScheduleMonThu,
      RoutineScheduleType.hijriWhiteDays => l10n.routineScheduleWhiteDays,
    };
  }
}
