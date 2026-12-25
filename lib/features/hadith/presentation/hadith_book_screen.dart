import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/core/router/app_router.dart';
import 'package:istiqamati/core/theme/app_theme.dart';
import 'package:istiqamati/features/hadith/data/hadith_catalog.dart';
import 'package:istiqamati/features/hadith/domain/hadith_models.dart';
import 'package:istiqamati/features/hadith/presentation/hadith_providers.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// Displays chapters of a canonical Hadith collection (Kutub al-Tis'a) or a
/// clean offline download call-to-action when no language pack is installed.
class HadithBookScreen extends ConsumerStatefulWidget {
  const HadithBookScreen({
    required this.bookKey,
    super.key,
  });

  final String bookKey;

  @override
  ConsumerState<HadithBookScreen> createState() => _HadithBookScreenState();
}

class _HadithBookScreenState extends ConsumerState<HadithBookScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final lang = Localizations.localeOf(context).languageCode;
    final entry = hadithBookByKey(widget.bookKey);

    if (entry == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.libraryHadithCollectionsTitle)),
        body: Center(child: Text(l10n.hadithNoHadithsFound)),
      );
    }

    final statuses = ref.watch(hadithBookStatusesProvider);
    final status = statuses.firstWhere(
      (s) => s.entry.bookKey == widget.bookKey,
      orElse: () => HadithBookStatus(
        entry: entry,
        installedPacks: const {},
      ),
    );

    final chaptersAsync = status.isDownloaded
        ? ref.watch(hadithChaptersProvider(widget.bookKey))
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              entry.localizedName(lang),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              entry.nameAr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.arabicUi(
                fontSize: 12,
                color: cs.onSurfaceVariant,
                height: 1.2,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.libraryOpenPackManager,
            icon: const Icon(Icons.download_for_offline_outlined),
            onPressed: () => context.push(AppRoutes.packManager),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          _BookHeaderCard(
            entry: entry,
            status: status,
            lang: lang,
          ),
          if (!entry.hasVerifiedFrenchEdition && lang == 'fr') ...[
            const SizedBox(height: 12),
            _IntegrityNoticeBanner(text: l10n.hadithVerifiedFrenchUnavailable),
          ],
          const SizedBox(height: 16),
          if (!status.isDownloaded)
            _PackNotInstalledCard(entry: entry)
          else ...[
            TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: l10n.hadithSearchChaptersHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 16),
            if (chaptersAsync != null)
              chaptersAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (err, _) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Text(
                      l10n.hadithNoHadithsFound,
                      style: TextStyle(color: cs.onSurfaceVariant),
                    ),
                  ),
                ),
                data: (chapters) {
                  final filtered = _query.isEmpty
                      ? chapters
                      : chapters
                            .where(
                              (c) =>
                                  c.chapterTitle.toLowerCase().contains(
                                    _query,
                                  ) ||
                                  c.chapterNumber.toLowerCase().contains(
                                    _query,
                                  ),
                            )
                            .toList(growable: false);

                  if (filtered.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Center(
                        child: Text(
                          l10n.hadithNoHadithsFound,
                          style: TextStyle(color: cs.onSurfaceVariant),
                        ),
                      ),
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          l10n.hadithChaptersCount(filtered.length),
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(color: cs.onSurfaceVariant),
                        ),
                      ),
                      for (final chapter in filtered) ...[
                        _ChapterTile(
                          chapter: chapter,
                          onTap: () => context.push(
                            AppRoutes.hadithChapter(
                              widget.bookKey,
                              chapter.chapterNumber,
                              title: chapter.chapterTitle,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                  );
                },
              ),
          ],
        ],
      ),
    );
  }
}

class _BookHeaderCard extends StatelessWidget {
  const _BookHeaderCard({
    required this.entry,
    required this.status,
    required this.lang,
  });

  final HadithBookCatalogEntry entry;
  final HadithBookStatus status;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: status.isDownloaded
              ? cs.primary.withValues(alpha: 0.35)
              : cs.outlineVariant,
        ),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: isDark
              ? [cs.surface, AppColors.deepObsidian]
              : [cs.surface, colors.readingPaper],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.nameAr,
                      textDirection: TextDirection.rtl,
                      style: AppTheme.arabicUi(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: cs.primary,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      entry.localizedName(lang),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      entry.authorEn,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: status.isDownloaded
                      ? cs.primary.withValues(alpha: 0.12)
                      : cs.secondary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      status.isDownloaded
                          ? Icons.check_circle_rounded
                          : Icons.cloud_download_outlined,
                      size: 14,
                      color: status.isDownloaded ? cs.primary : cs.secondary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      status.isDownloaded
                          ? l10n.libraryDownloadedStatus
                          : '${entry.estimatedSizeMb.toStringAsFixed(1)} MB',
                      style: AppTheme.tabular(
                        TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: status.isDownloaded
                              ? cs.primary
                              : cs.secondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: entry.verifiedLanguages
                .map((code) {
                  final isInstalled = status.installedPacks.containsKey(code);
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: isInstalled
                          ? cs.primary.withValues(alpha: 0.14)
                          : cs.outlineVariant.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: isInstalled
                            ? cs.primary.withValues(alpha: 0.45)
                            : cs.outlineVariant,
                      ),
                    ),
                    child: Text(
                      code.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: isInstalled ? cs.primary : cs.onSurfaceVariant,
                      ),
                    ),
                  );
                })
                .toList(growable: false),
          ),
        ],
      ),
    );
  }
}

class _PackNotInstalledCard extends StatelessWidget {
  const _PackNotInstalledCard({required this.entry});

  final HadithBookCatalogEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: cs.secondary.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.menu_book_rounded,
              color: cs.secondary,
              size: 28,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.hadithPackNotInstalledTitle,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.hadithPackNotInstalledBody,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => context.push(AppRoutes.packManager),
            icon: const Icon(Icons.download_rounded),
            label: Text(l10n.hadithDownloadPackAction),
          ),
        ],
      ),
    );
  }
}

class _ChapterTile extends StatelessWidget {
  const _ChapterTile({
    required this.chapter,
    required this.onTap,
  });

  final HadithChapter chapter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final displayTitle = chapter.chapterTitle.trim().isEmpty
        ? l10n.hadithChapterLabel(chapter.chapterNumber)
        : chapter.chapterTitle;

    return Material(
      color: cs.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  chapter.chapterNumber.isEmpty ? '•' : chapter.chapterNumber,
                  style: AppTheme.tabular(
                    TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: cs.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.hadithItemsCount(chapter.hadithCount),
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: cs.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IntegrityNoticeBanner extends StatelessWidget {
  const _IntegrityNoticeBanner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: cs.secondary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.secondary.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 16, color: cs.secondary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: cs.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}
