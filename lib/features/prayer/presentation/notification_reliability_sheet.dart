import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/core/theme/app_theme.dart';
import 'package:istiqamati/features/prayer/domain/prayer_models.dart';
import 'package:istiqamati/features/prayer/presentation/prayer_providers.dart';
import 'package:istiqamati/features/settings/presentation/user_settings_provider.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// Compact status pill shown inside Settings -> Prayer & Alarms.
class NotificationReliabilityStatusBadge extends ConsumerWidget {
  const NotificationReliabilityStatusBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final asyncStatus = ref.watch(notificationReliabilityProvider);

    final isReady = asyncStatus.value?.isFullyReliable ?? true;
    final bgColor = isReady
        ? colorScheme.primaryContainer
        : context.appColors.surfaceContainer;
    final fgColor = isReady
        ? colorScheme.onPrimaryContainer
        : colorScheme.secondary;

    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadii.fullAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            isReady ? Icons.check_circle_rounded : Icons.warning_amber_rounded,
            size: 14,
            color: fgColor,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            isReady ? l10n.notifStatusReady : l10n.notifStatusNeedsAttention,
            style: theme.textTheme.labelSmall?.copyWith(
              color: fgColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Opens the interactive "Notification Reliability Check" bottom sheet.
Future<void> showNotificationReliabilitySheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _NotificationReliabilitySheet(),
  );
}

class _NotificationReliabilitySheet extends ConsumerStatefulWidget {
  const _NotificationReliabilitySheet();

  @override
  ConsumerState<_NotificationReliabilitySheet> createState() =>
      _NotificationReliabilitySheetState();
}

class _NotificationReliabilitySheetState
    extends ConsumerState<_NotificationReliabilitySheet> {
  bool _isBusy = false;

  Future<void> _refresh() async {
    if (!mounted) return;
    ref.invalidate(notificationReliabilityProvider);
    try {
      await ref.read(notificationReliabilityProvider.future);
    } catch (_) {
      // Non-fatal if status check is unavailable.
    }
  }

  Future<void> _runAction(Future<Object?> Function() action) async {
    setState(() => _isBusy = true);
    try {
      await action();
      if (!mounted) return;
      await _refresh();
    } catch (_) {
      // Non-fatal when OS permission dialog / settings intent is unavailable.
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _rescheduleNow() async {
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(userSettingsRepositoryProvider);
    final notifService = ref.read(adhanNotificationServiceProvider);
    setState(() => _isBusy = true);
    try {
      final settings = await repo.getSettings();
      await notifService.scheduleRollingWindow(settings: settings);
      if (!mounted) return;
      await _refresh();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.notifRescheduledToast)),
        );
      }
    } catch (_) {
      // Non-fatal if scheduling is blocked by OS permissions.
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final service = ref.read(adhanNotificationServiceProvider);
    final status = ref.watch(notificationReliabilityProvider).value ??
        const NotificationReliabilityStatus(
          notificationsEnabled: true,
          exactAlarmsAllowed: true,
          batteryOptimizationIgnored: true,
          isPlatformSupported: false,
        );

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
            Text(
              l10n.notifReliabilityTitle,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.notifReliabilitySubtitle,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.lg),
            _ReliabilityRow(
              icon: Icons.notifications_active_outlined,
              title: l10n.notifPermissionTitle,
              description: l10n.notifPermissionDesc,
              isGranted: status.notificationsEnabled,
              actionLabel: l10n.notifActionGrant,
              onAction: _isBusy
                  ? null
                  : () => _runAction(service.requestNotificationPermission),
            ),
            const Divider(height: AppSpacing.lg),
            _ReliabilityRow(
              icon: Icons.alarm_on_outlined,
              title: l10n.notifExactAlarmTitle,
              description: l10n.notifExactAlarmDesc,
              isGranted: status.exactAlarmsAllowed,
              actionLabel: l10n.notifActionGrant,
              onAction: _isBusy
                  ? null
                  : () => _runAction(service.requestExactAlarmsPermission),
            ),
            const Divider(height: AppSpacing.lg),
            _ReliabilityRow(
              icon: Icons.battery_saver_outlined,
              title: l10n.notifBatteryTitle,
              description: l10n.notifBatteryDesc,
              isGranted: status.batteryOptimizationIgnored,
              actionLabel: l10n.notifActionDisableOptimization,
              onAction: _isBusy
                  ? null
                  : () => _runAction(service.requestIgnoreBatteryOptimizations),
            ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsetsDirectional.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: context.appColors.surfaceContainer,
                borderRadius: AppRadii.mdAll,
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: Text(
                l10n.notifReliabilityGuide,
                style: theme.textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isBusy
                        ? null
                        : () => _runAction(service.openSystemAppSettings),
                    child: Text(l10n.notifActionOpenSettings),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: FilledButton(
                    onPressed: _isBusy ? null : _rescheduleNow,
                    child: Text(l10n.notifRescheduleNow),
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

class _ReliabilityRow extends StatelessWidget {
  const _ReliabilityRow({
    required this.icon,
    required this.title,
    required this.description,
    required this.isGranted,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool isGranted;
  final String actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(
          icon,
          size: 20,
          color: isGranted ? colorScheme.primary : colorScheme.secondary,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: theme.textTheme.titleSmall),
              const SizedBox(height: 2),
              Text(description, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        if (isGranted)
          Chip(
            label: Text(l10n.notifStatusGranted),
            backgroundColor: colorScheme.primaryContainer,
            side: BorderSide.none,
            visualDensity: VisualDensity.compact,
          )
        else
          FilledButton(
            onPressed: onAction,
            style: FilledButton.styleFrom(
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
            ),
            child: Text(actionLabel),
          ),
      ],
    );
  }
}
