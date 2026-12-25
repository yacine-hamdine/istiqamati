import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/core/providers/app_preferences_provider.dart';
import 'package:istiqamati/core/router/app_router.dart';
import 'package:istiqamati/core/theme/app_theme.dart';
import 'package:istiqamati/core/widgets/istiqamati_logo.dart';
import 'package:istiqamati/features/backup/data/backup_serializer.dart';
import 'package:istiqamati/features/backup/data/google_drive_backup_service.dart';
import 'package:istiqamati/features/backup/presentation/backup_providers.dart';
import 'package:istiqamati/features/home/presentation/home_dashboard_providers.dart';
import 'package:istiqamati/features/routines/presentation/routines_providers.dart';
import 'package:istiqamati/features/settings/presentation/user_settings_provider.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// Serverless Backup & Sync screen supporting:
/// - Private Google Drive `appDataFolder` sync (`drive.appdata` scope only)
/// - Graceful fallback for devices without Google Play Services
/// - Portable local JSON Export / Share / Import with schema validation &
///   Merge vs Replace confirmation dialog + missing-pack re-download banner.
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  DriveAccountSummary? _account;
  DateTime? _lastCloudBackup;
  bool _initializing = true;
  bool _driveUnavailable = false;
  bool _busy = false;
  List<String> _missingPackIds = const <String>[];

  @override
  void initState() {
    super.initState();
    _initDriveState();
  }

  Future<void> _initDriveState() async {
    final drive = ref.read(googleDriveBackupServiceProvider);
    _lastCloudBackup = drive.getLastBackupTimestamp();
    if (!drive.isPlatformSupported) {
      if (mounted) {
        setState(() {
          _driveUnavailable = true;
          _initializing = false;
        });
      }
      return;
    }
    try {
      final restored = await drive.restoreSession();
      if (mounted) {
        setState(() {
          _account = restored;
          _lastCloudBackup = drive.getLastBackupTimestamp();
        });
      }
    } on DriveSyncException catch (e) {
      if (mounted && e.isServiceUnavailable) {
        setState(() => _driveUnavailable = true);
      }
    } finally {
      if (mounted) setState(() => _initializing = false);
    }
  }

  Future<void> _connectDrive() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final account = await ref.read(googleDriveBackupServiceProvider).signIn();
      if (!mounted) return;
      setState(() {
        _account = account;
        _driveUnavailable = false;
      });
    } on DriveSyncException catch (e) {
      if (!mounted) return;
      setState(() {
        if (e.isServiceUnavailable) _driveUnavailable = true;
      });
      _showToast(
        e.isServiceUnavailable
            ? l10n.backupDriveUnavailableTitle
            : l10n.backupDriveErrorToast,
      );
    } catch (_) {
      if (mounted) _showToast(l10n.backupDriveErrorToast);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _disconnectDrive() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(googleDriveBackupServiceProvider).disconnect();
      if (!mounted) return;
      setState(() => _account = null);
      _showToast(l10n.backupDriveDisconnectedToast);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _backupToDrive() async {
    final l10n = AppLocalizations.of(context);
    final serializer = ref.read(backupSerializerProvider);
    final drive = ref.read(googleDriveBackupServiceProvider);
    setState(() => _busy = true);
    try {
      final snapshot = await serializer.exportSnapshot();
      final meta = await drive.uploadBackup(snapshot.toJsonString());
      if (!mounted) return;
      setState(() {
        _account = drive.currentAccount;
        _lastCloudBackup = meta.modifiedTime ?? DateTime.now();
      });
      _showToast(l10n.backupDriveUploadedToast);
    } on DriveSyncException catch (e) {
      if (!mounted) return;
      if (e.isServiceUnavailable) setState(() => _driveUnavailable = true);
      _showToast(
        e.isServiceUnavailable
            ? l10n.backupDriveUnavailableTitle
            : l10n.backupDriveErrorToast,
      );
    } catch (_) {
      if (mounted) _showToast(l10n.backupDriveErrorToast);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreFromDrive() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    String? rawJson;
    try {
      rawJson = await ref.read(googleDriveBackupServiceProvider).downloadBackup();
      if (!mounted) return;
      if (rawJson == null) {
        _showToast(l10n.backupDriveNoSnapshot);
        return;
      }
      final snapshot = BackupSnapshot.fromJsonString(rawJson);
      setState(() => _busy = false);
      await _confirmAndRestore(snapshot);
      return;
    } on BackupValidationException {
      if (mounted) _showToast(l10n.backupInvalidFileError);
    } on DriveSyncException catch (e) {
      if (!mounted) return;
      if (e.isServiceUnavailable) setState(() => _driveUnavailable = true);
      _showToast(
        e.isServiceUnavailable
            ? l10n.backupDriveUnavailableTitle
            : l10n.backupDriveErrorToast,
      );
    } catch (_) {
      if (mounted) _showToast(l10n.backupDriveErrorToast);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _exportLocalJson() async {
    final l10n = AppLocalizations.of(context);
    final serializer = ref.read(backupSerializerProvider);
    final fileService = ref.read(backupFileServiceProvider);
    setState(() => _busy = true);
    try {
      final snapshot = await serializer.exportSnapshot();
      final saved = await fileService.exportToDeviceFile(
        snapshot.toJsonString(),
      );
      if (!mounted || saved == null) return;
      _showToast(l10n.backupExportSuccessToast);
    } catch (_) {
      if (mounted) _showToast(l10n.commonRetry);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _shareLocalJson() async {
    final l10n = AppLocalizations.of(context);
    final serializer = ref.read(backupSerializerProvider);
    final fileService = ref.read(backupFileServiceProvider);
    setState(() => _busy = true);
    try {
      final snapshot = await serializer.exportSnapshot();
      await fileService.shareBackupFile(snapshot.toJsonString());
    } catch (_) {
      if (mounted) _showToast(l10n.commonRetry);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _importLocalJson() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final raw = await ref.read(backupFileServiceProvider).pickBackupJson();
      if (!mounted || raw == null) return;
      final snapshot = BackupSnapshot.fromJsonString(raw);
      setState(() => _busy = false);
      await _confirmAndRestore(snapshot);
      return;
    } on BackupValidationException {
      if (mounted) _showToast(l10n.backupInvalidFileError);
    } catch (_) {
      if (mounted) _showToast(l10n.backupInvalidFileError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmAndRestore(BackupSnapshot snapshot) async {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final dateStr = DateFormat.yMMMd(lang).add_Hm().format(
      snapshot.exportedAt.toLocal(),
    );

    final mode = await showDialog<BackupImportMode>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.backupRestoreDialogTitle),
        content: Text(
          l10n.backupRestoreDialogSummary(
            dateStr,
            snapshot.routineDefinitions.length,
            snapshot.routineLogs.length,
            snapshot.bookmarks.length,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.commonCancel),
          ),
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(BackupImportMode.merge),
            child: Text(l10n.backupRestoreMerge),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(BackupImportMode.replace),
            child: Text(l10n.backupRestoreReplace),
          ),
        ],
      ),
    );

    if (mode == null || !mounted) return;
    final serializer = ref.read(backupSerializerProvider);
    final prefs = ref.read(sharedPreferencesProvider);
    final localeNotifier = ref.read(appLocaleProvider.notifier);
    final themeNotifier = ref.read(appThemeModeProvider.notifier);
    setState(() => _busy = true);
    try {
      final report = await serializer.restoreSnapshot(snapshot, mode: mode);

      // Sync Riverpod UI state immediately
      final localeCode = prefs.getString(AppPreferencesKeys.localeCode);
      if (localeCode != null) {
        await localeNotifier.setLocale(Locale(localeCode));
      }
      final themeCode = prefs.getString(AppPreferencesKeys.themeMode);
      if (themeCode != null) {
        final nextTheme = switch (themeCode) {
          'light' => ThemeMode.light,
          'dark' => ThemeMode.dark,
          _ => ThemeMode.system,
        };
        await themeNotifier.setThemeMode(nextTheme);
      }

      if (!mounted) return;
      ref.invalidate(userSettingsProvider);
      ref.invalidate(routineDefinitionsProvider);
      ref.invalidate(routineLogsLast28DaysProvider);
      ref.invalidate(homeIstiqamaControllerProvider);

      setState(() => _missingPackIds = report.missingPackIds);
      _showToast(l10n.backupRestoreSuccessToast);
    } catch (_) {
      if (mounted) _showToast(l10n.backupInvalidFileError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final lang = Localizations.localeOf(context).languageCode;

    final lastSyncText = _lastCloudBackup != null
        ? l10n.backupDriveLastSynced(
            DateFormat.yMMMd(lang).add_Hm().format(_lastCloudBackup!.toLocal()),
          )
        : l10n.backupDriveNeverSynced;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.routeBackup,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              l10n.routeBackupSubtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: cs.outlineVariant),
        ),
      ),
      body: SafeArea(
        child: _initializing
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const IstiqamatiEmblem(size: 48),
                    const SizedBox(height: AppSpacing.lg),
                    SizedBox(
                      width: 120,
                      child: LinearProgressIndicator(
                        minHeight: 2.5,
                        borderRadius: AppRadii.fullAll,
                        backgroundColor: colors.surfaceContainer,
                      ),
                    ),
                  ],
                ),
              )
            : ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            if (_busy) ...[
              const LinearProgressIndicator(minHeight: 2),
              const SizedBox(height: AppSpacing.md),
            ],

            // Missing packs re-download banner after restore
            if (_missingPackIds.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: cs.secondary.withValues(alpha: 0.14),
                  borderRadius: AppRadii.lgAll,
                  border: Border.all(color: cs.secondary),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.download_for_offline_outlined,
                      color: cs.secondary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        l10n.backupMissingPacksBanner(_missingPackIds.length),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.push(AppRoutes.packManager),
                      child: Text(l10n.backupRedownloadPacksAction),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],

            // Card 1: Google Drive AppData Sync
            Container(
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: cs.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.folder_special_rounded,
                          size: 20,
                          color: cs.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.backupDriveTitle,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              l10n.backupDriveSubtitle,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: cs.onSurfaceVariant),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: colors.surfaceContainer,
                                borderRadius: AppRadii.fullAll,
                              ),
                              child: Text(
                                l10n.backupDriveScopeNote,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      fontSize: 10,
                                      color: cs.primary,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Divider(height: 1, color: cs.outlineVariant),
                  const SizedBox(height: AppSpacing.md),

                  if (_driveUnavailable) ...[
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainer,
                        borderRadius: AppRadii.mdAll,
                        border: Border.all(
                          color: cs.secondary.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: IstiqamatiEmblem(
                              size: 24,
                              excludeFromSemantics: true,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.backupDriveUnavailableTitle,
                                  style: Theme.of(context).textTheme.labelLarge,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  l10n.backupDriveUnavailableBody,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(color: cs.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    Row(
                      children: [
                        if (_account != null)
                          Icon(
                            Icons.account_circle_rounded,
                            size: 18,
                            color: cs.primary,
                          )
                        else
                          const IstiqamatiEmblem(
                            size: 22,
                            excludeFromSemantics: true,
                          ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            _account != null
                                ? l10n.backupDriveConnectedAs(_account!.email)
                                : l10n.backupDriveNotConnected,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      lastSyncText,
                      style: AppTheme.tabular(
                        Theme.of(context).textTheme.labelSmall!.copyWith(
                          color: cs.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (_account == null)
                      FilledButton.icon(
                        onPressed: _busy ? null : _connectDrive,
                        icon: const Icon(Icons.login_rounded, size: 18),
                        label: Text(l10n.backupDriveConnectButton),
                      )
                    else ...[
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: _busy ? null : _backupToDrive,
                              icon: const Icon(Icons.sync_rounded, size: 18),
                              label: Text(l10n.backupDriveBackupNow),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _busy ? null : _restoreFromDrive,
                              icon: const Icon(
                                Icons.cloud_download_outlined,
                                size: 18,
                              ),
                              label: Text(l10n.backupDriveRestore),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      TextButton.icon(
                        onPressed: _busy ? null : _disconnectDrive,
                        icon: Icon(
                          Icons.logout_rounded,
                          size: 16,
                          color: cs.onSurfaceVariant,
                        ),
                        label: Text(
                          l10n.backupDriveDisconnect,
                          style: TextStyle(color: cs.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Card 2: Local File Backup (100% offline JSON)
            Container(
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: colors.surfaceContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.description_outlined,
                          size: 20,
                          color: cs.primary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.backupLocalTitle,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              l10n.backupLocalSubtitle,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: cs.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.tonalIcon(
                          onPressed: _busy ? null : _exportLocalJson,
                          icon: const Icon(Icons.upload_file_rounded, size: 18),
                          label: Text(l10n.backupExportJson),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _busy ? null : _importLocalJson,
                          icon: const Icon(Icons.download_rounded, size: 18),
                          label: Text(l10n.backupImportJson),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _shareLocalJson,
                    icon: const Icon(Icons.ios_share_rounded, size: 18),
                    label: Text(l10n.backupShareJson),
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
