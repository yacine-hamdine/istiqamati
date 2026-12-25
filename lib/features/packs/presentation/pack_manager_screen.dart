import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/core/theme/app_theme.dart';
import 'package:istiqamati/core/widgets/istiqamati_logo.dart';
import 'package:istiqamati/features/packs/domain/pack_models.dart';
import 'package:istiqamati/features/packs/presentation/pack_manager_controller.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// Stitch-styled Offline Data Pack Manager screen allowing users to browse,
/// download, verify, and delete local FTS5 Quran & Hadith SQLite packs.
class PackManagerScreen extends ConsumerWidget {
  const PackManagerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final asyncState = ref.watch(packManagerControllerProvider);

    ref.listen<AsyncValue<PackManagerState>>(
      packManagerControllerProvider,
      (previous, next) {
        final error = next.value?.lastError;
        if (error != null && error != previous?.value?.lastError) {
          final message = switch (error) {
            PackActionErrorType.noUrlConfigured => l10n.packsNoUrlConfigured,
            PackActionErrorType.integrityFailed => l10n.packsIntegrityFailed,
            PackActionErrorType.decompressionFailed =>
              l10n.packsDownloadFailed,
            PackActionErrorType.downloadFailed => l10n.packsDownloadFailed,
          };
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message)),
          );
          ref.read(packManagerControllerProvider.notifier).clearError();
        }
      },
    );

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              l10n.routePackManager,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium,
            ),
            Text(
              l10n.routePackManagerSubtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.packsRefresh,
            onPressed: () =>
                ref.read(packManagerControllerProvider.notifier).refreshCatalog(),
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: colorScheme.outlineVariant),
        ),
      ),
      body: SafeArea(
        child: asyncState.when(
          loading: () => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const IstiqamatiEmblem(size: 48),
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  width: 120,
                  child: LinearProgressIndicator(
                    minHeight: 2.5,
                    borderRadius: AppRadii.fullAll,
                    backgroundColor: context.appColors.surfaceContainer,
                  ),
                ),
              ],
            ),
          ),
          error: (_, _) => Center(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Opacity(
                    opacity: 0.72,
                    child: IstiqamatiEmblem(size: 44),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.packsDownloadFailed,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton.icon(
                    onPressed: () => ref
                        .read(packManagerControllerProvider.notifier)
                        .refreshCatalog(),
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: Text(l10n.commonRetry),
                  ),
                ],
              ),
            ),
          ),
          data: (state) => _PackManagerBody(state: state),
        ),
      ),
    );
  }
}

class _PackManagerBody extends ConsumerWidget {
  const _PackManagerBody({required this.state});

  final PackManagerState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(packManagerControllerProvider.notifier);

    final items = state.filteredItems;
    final quranText = items
        .where((i) => i.descriptor.category == PackCategory.quranText)
        .toList(growable: false);
    final quranTranslations = items
        .where((i) => i.descriptor.category == PackCategory.quranTranslation)
        .toList(growable: false);
    final hadith = items
        .where((i) => i.descriptor.category == PackCategory.hadith)
        .toList(growable: false);

    return RefreshIndicator(
      onRefresh: controller.refreshCatalog,
      child: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        children: <Widget>[
          _StorageSummaryCard(snapshot: state.snapshot),
          if (state.snapshot.isOfflineFallback) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            _OfflineFallbackBanner(message: l10n.packsOfflineBanner),
          ],
          const SizedBox(height: AppSpacing.lg),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                _FilterChip(
                  label: l10n.packsFilterAll,
                  isSelected: state.filter == null,
                  onTap: () => controller.setFilter(null),
                ),
                const SizedBox(width: AppSpacing.xs),
                _FilterChip(
                  label: l10n.packsFilterQuran,
                  isSelected: state.filter == PackCategory.quranText,
                  onTap: () => controller.setFilter(PackCategory.quranText),
                ),
                const SizedBox(width: AppSpacing.xs),
                _FilterChip(
                  label: l10n.packsFilterTranslations,
                  isSelected: state.filter == PackCategory.quranTranslation,
                  onTap: () =>
                      controller.setFilter(PackCategory.quranTranslation),
                ),
                const SizedBox(width: AppSpacing.xs),
                _FilterChip(
                  label: l10n.packsFilterHadith,
                  isSelected: state.filter == PackCategory.hadith,
                  onTap: () => controller.setFilter(PackCategory.hadith),
                ),
              ],
            ),
          ),
          if (state.isRefreshing) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            const LinearProgressIndicator(minHeight: 2),
          ],
          if (items.isEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.xxxl),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Opacity(
                    opacity: 0.72,
                    child: IstiqamatiEmblem(size: 44),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.packsStorageEmpty,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
          if (quranText.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.xl),
            _SectionHeader(title: l10n.packsSectionQuranText),
            const SizedBox(height: AppSpacing.sm),
            ...quranText.map(
              (item) => Padding(
                padding: const EdgeInsetsDirectional.only(
                  bottom: AppSpacing.sm,
                ),
                child: _PackCard(
                  item: item,
                  progress: state.activeDownloads[item.descriptor.packId],
                ),
              ),
            ),
          ],
          if (quranTranslations.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.xl),
            _SectionHeader(title: l10n.packsSectionQuranTranslations),
            const SizedBox(height: AppSpacing.sm),
            ...quranTranslations.map(
              (item) => Padding(
                padding: const EdgeInsetsDirectional.only(
                  bottom: AppSpacing.sm,
                ),
                child: _PackCard(
                  item: item,
                  progress: state.activeDownloads[item.descriptor.packId],
                ),
              ),
            ),
          ],
          if (hadith.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.xl),
            _SectionHeader(title: l10n.packsSectionHadith),
            const SizedBox(height: AppSpacing.sm),
            ...hadith.map(
              (item) => Padding(
                padding: const EdgeInsetsDirectional.only(
                  bottom: AppSpacing.sm,
                ),
                child: _PackCard(
                  item: item,
                  progress: state.activeDownloads[item.descriptor.packId],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StorageSummaryCard extends StatelessWidget {
  const _StorageSummaryCard({required this.snapshot});

  final PackCatalogSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    final total = snapshot.totalInstalledBytes;
    final quranBytes = snapshot.installedQuranBytes;
    final hadithBytes = snapshot.installedHadithBytes;
    final quranFraction = total > 0 ? quranBytes / total : 0.0;
    final hadithFraction = total > 0 ? hadithBytes / total : 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  l10n.packsStorageTitle,
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  _formatBytes(total),
                  style: AppTheme.tabular(
                    theme.textTheme.labelSmall!.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            ClipRRect(
              borderRadius: AppRadii.fullAll,
              child: Container(
                height: 10,
                color: context.appColors.surfaceContainer,
                child: total > 0
                    ? Row(
                        children: <Widget>[
                          if (quranBytes > 0)
                            Expanded(
                              flex: (quranFraction * 1000).round().clamp(1, 1000),
                              child: ColoredBox(color: colorScheme.primary),
                            ),
                          if (quranBytes > 0 && hadithBytes > 0)
                            const SizedBox(width: 2),
                          if (hadithBytes > 0)
                            Expanded(
                              flex:
                                  (hadithFraction * 1000).round().clamp(1, 1000),
                              child: ColoredBox(color: colorScheme.secondary),
                            ),
                        ],
                      )
                    : null,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (total == 0)
              Row(
                children: <Widget>[
                  const IstiqamatiEmblem(size: 20, excludeFromSemantics: true),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      l10n.packsStorageEmpty,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              )
            else
              Wrap(
                spacing: AppSpacing.lg,
                runSpacing: AppSpacing.xs,
                children: <Widget>[
                  _StorageLegendDot(
                    color: colorScheme.primary,
                    label: '${l10n.navQuran} ${_formatBytes(quranBytes)}',
                  ),
                  _StorageLegendDot(
                    color: colorScheme.secondary,
                    label: '${l10n.packsFilterHadith} ${_formatBytes(hadithBytes)}',
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _StorageLegendDot extends StatelessWidget {
  const _StorageLegendDot({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          label,
          style: AppTheme.tabular(theme.textTheme.labelSmall!),
        ),
      ],
    );
  }
}

class _OfflineFallbackBanner extends StatelessWidget {
  const _OfflineFallbackBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: AppRadii.mdAll,
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            Icons.offline_pin_rounded,
            size: 18,
            color: colorScheme.onPrimaryContainer,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: isSelected
          ? colorScheme.primary
          : colorScheme.surface,
      borderRadius: AppRadii.fullAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.fullAll,
        child: Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            borderRadius: AppRadii.fullAll,
            border: Border.all(
              color: isSelected
                  ? colorScheme.primary
                  : colorScheme.outlineVariant,
            ),
          ),
          child: Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: isSelected
                  ? colorScheme.onPrimary
                  : colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.xs),
      child: Text(
        title,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _PackCard extends ConsumerWidget {
  const _PackCard({
    required this.item,
    required this.progress,
  });

  final PackCatalogItem item;
  final PackDownloadProgress? progress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final descriptor = item.descriptor;
    final activeProgress = progress;

    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (descriptor.arabicTitle != null &&
                          descriptor.arabicTitle!.isNotEmpty) ...<Widget>[
                        Text(
                          descriptor.arabicTitle!,
                          textDirection: TextDirection.rtl,
                          style: AppTheme.arabicUi(
                            fontSize: 15,
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                      ],
                      Text(
                        descriptor.title,
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${descriptor.language.toUpperCase()} · v${descriptor.version} · ${_formatBytes(item.effectiveSizeBytes)}',
                        style: AppTheme.tabular(theme.textTheme.bodySmall!),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                _buildTrailingAction(context, ref, l10n, activeProgress),
              ],
            ),
            if (activeProgress != null) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              LinearProgressIndicator(
                value: activeProgress.progress,
                minHeight: 4,
                borderRadius: AppRadii.fullAll,
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    _stageLabel(l10n, activeProgress.stage),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.primary,
                    ),
                  ),
                  if (activeProgress.progress != null)
                    Text(
                      '${(activeProgress.progress! * 100).round()}%',
                      style: AppTheme.tabular(theme.textTheme.labelSmall!),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTrailingAction(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    PackDownloadProgress? activeProgress,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final controller = ref.read(packManagerControllerProvider.notifier);

    if (activeProgress != null) {
      return IconButton(
        tooltip: l10n.commonCancel,
        onPressed: () => controller.cancelDownload(item.descriptor.packId),
        icon: const Icon(Icons.close_rounded, size: 20),
      );
    }

    if (item.isInstalled) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (item.hasUpdate) ...<Widget>[
            IconButton(
              tooltip: l10n.packsUpdateAvailable,
              onPressed: () => _handleDownload(context, ref, l10n),
              icon: Icon(
                Icons.system_update_alt_rounded,
                color: colorScheme.secondary,
                size: 20,
              ),
            ),
          ] else
            Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: AppRadii.fullAll,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.check_circle_rounded,
                    size: 14,
                    color: colorScheme.onPrimaryContainer,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    l10n.packsInstalledBadge,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(width: AppSpacing.xs),
          IconButton(
            tooltip: l10n.commonDelete,
            onPressed: () => _confirmDelete(context, ref, l10n),
            icon: Icon(
              Icons.delete_outline_rounded,
              color: colorScheme.onSurfaceVariant,
              size: 20,
            ),
          ),
        ],
      );
    }

    return OutlinedButton.icon(
      onPressed: () => _handleDownload(context, ref, l10n),
      icon: const Icon(Icons.download_rounded, size: 16),
      label: Text(l10n.packsDownload),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        visualDensity: VisualDensity.compact,
      ),
    );
  }

  Future<void> _handleDownload(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final ok = await ref
        .read(packManagerControllerProvider.notifier)
        .downloadPack(item.descriptor);
    if (ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.packsInstalledMessage(item.descriptor.title))),
      );
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final controller = ref.read(packManagerControllerProvider.notifier);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.packsDeleteTitle),
        content: Text(l10n.packsDeleteMessage(item.descriptor.title)),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.packsDeleteConfirm),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.deletePack(item.descriptor.packId);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.packsDeletedMessage(item.descriptor.title)),
          ),
        );
      }
    }
  }

  String _stageLabel(AppLocalizations l10n, PackTransferStage stage) {
    return switch (stage) {
      PackTransferStage.downloading => l10n.packsDownloading,
      PackTransferStage.verifying => l10n.packsVerifying,
      PackTransferStage.extracting => l10n.packsExtracting,
      PackTransferStage.installing => l10n.packsInstalling,
    };
  }
}

String _formatBytes(int bytes) {
  if (bytes <= 0) return '0 MB';
  final mb = bytes / (1024 * 1024);
  if (mb >= 1) {
    return '${mb.toStringAsFixed(1)} MB';
  }
  final kb = bytes / 1024;
  return '${kb.toStringAsFixed(0)} KB';
}
