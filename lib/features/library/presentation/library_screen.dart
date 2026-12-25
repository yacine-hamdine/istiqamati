import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/core/database/app_database.dart';
import 'package:istiqamati/core/router/app_router.dart';
import 'package:istiqamati/core/theme/app_theme.dart';
import 'package:istiqamati/features/adhkar/domain/adhkar_models.dart';
import 'package:istiqamati/features/adhkar/presentation/adhkar_providers.dart';
import 'package:istiqamati/features/hadith/domain/hadith_models.dart';
import 'package:istiqamati/features/hadith/presentation/hadith_providers.dart';
import 'package:istiqamati/features/knowledge/domain/knowledge_models.dart';
import 'package:istiqamati/features/knowledge/presentation/knowledge_providers.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

class _LibrarySearchResults {
  const _LibrarySearchResults({
    required this.hadiths,
    required this.adhkar,
    required this.names,
  });

  final List<HadithSearchHit> hadiths;
  final List<AdhkarSearchHit> adhkar;
  final List<AllahNameEntry> names;

  bool get isEmpty => hadiths.isEmpty && adhkar.isEmpty && names.isEmpty;
}

/// Unified Islamic Knowledge & Hadith Hub (Stitch Screen 4A):
/// - Offline Archive header badge + Pack Manager shortcut
/// - Unified offline search across downloaded Hadith FTS5 packs, Adhkar, and 99 Names
/// - Quick Category cards: Adhkar, 99 Names, Islamic History
/// - 9 Hadith Books (Kutub al-Tis'a): 2-column grid for first 8 + full-width 9th card
class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  String _query = '';
  bool _isSearching = false;
  _LibrarySearchResults? _searchResults;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    final trimmed = value.trim();
    setState(() {
      _query = trimmed;
      if (trimmed.length < 2) {
        _searchResults = null;
        _isSearching = false;
      }
    });

    _debounce?.cancel();
    if (trimmed.length < 2) return;

    setState(() => _isSearching = true);
    _debounce = Timer(const Duration(milliseconds: 220), () {
      _runUnifiedSearch(trimmed);
    });
  }

  Future<void> _runUnifiedSearch(String query) async {
    final installedHadith =
        ref.read(installedHadithPacksProvider).value ??
        const <InstalledPackRow>[];

    final adhkarRepo = ref.read(adhkarRepositoryProvider);
    final knowledgeRepo = ref.read(knowledgeRepositoryProvider);
    final hadithRepo = ref.read(hadithRepositoryProvider);

    try {
      final results = await Future.wait<Object>(<Future<Object>>[
        installedHadith.isEmpty
            ? Future<List<HadithSearchHit>>.value(const <HadithSearchHit>[])
            : hadithRepo.searchInstalledHadiths(
                query,
                installedPacks: installedHadith,
                limitPerPack: 5,
                totalLimit: 12,
              ),
        adhkarRepo.search(query, limit: 8),
        knowledgeRepo.searchNames(query, limit: 8),
      ]);

      if (!mounted || _query != query) return;
      setState(() {
        _isSearching = false;
        _searchResults = _LibrarySearchResults(
          hadiths: results[0] as List<HadithSearchHit>,
          adhkar: results[1] as List<AdhkarSearchHit>,
          names: results[2] as List<AllahNameEntry>,
        );
      });
    } catch (_) {
      if (!mounted || _query != query) return;
      setState(() {
        _isSearching = false;
        _searchResults = const _LibrarySearchResults(
          hadiths: <HadithSearchHit>[],
          adhkar: <AdhkarSearchHit>[],
          names: <AllahNameEntry>[],
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final lang = Localizations.localeOf(context).languageCode;
    final bookStatuses = ref.watch(hadithBookStatusesProvider);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header with Offline Archive pill
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.navLibrary,
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: cs.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.offline_pin_outlined,
                                  size: 13,
                                  color: cs.primary,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  l10n.libraryOfflineArchiveBadge,
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        color: cs.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.libraryOpenPackManager,
                      onPressed: () => context.push(AppRoutes.packManager),
                      icon: const Icon(Icons.download_for_offline_outlined),
                    ),
                  ],
                ),
              ),
            ),

            // Unified Offline Search Bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: TextField(
                  controller: _searchController,
                  onChanged: _onQueryChanged,
                  decoration: InputDecoration(
                    hintText: l10n.librarySearchHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _searchController.clear();
                              _onQueryChanged('');
                            },
                          )
                        : null,
                  ),
                ),
              ),
            ),

            if (_query.length >= 2)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                  child: _buildSearchResults(context, lang, colors, l10n),
                ),
              )
            else ...[
              // Quick Categories section
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                  child: Text(
                    l10n.libraryQuickCategories,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 22),
                  child: Row(
                    children: [
                      Expanded(
                        child: _QuickCategoryCard(
                          title: l10n.routeAdhkar,
                          badge: l10n.libraryAdhkarCountBadge(8),
                          icon: Icons.volunteer_activism_outlined,
                          accentColor: cs.primary,
                          onTap: () => context.push(AppRoutes.adhkar),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _QuickCategoryCard(
                          title: l10n.routeNamesOfAllah,
                          badge: l10n.libraryNamesCountBadge,
                          icon: Icons.auto_awesome_outlined,
                          accentColor: cs.secondary,
                          onTap: () => context.push(AppRoutes.namesOfAllah),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _QuickCategoryCard(
                          title: l10n.routeHistory,
                          badge: l10n.libraryHistoryErasBadge(8),
                          icon: Icons.history_edu_outlined,
                          accentColor: cs.primary,
                          onTap: () => context.push(AppRoutes.history),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // The 9 Hadith Books header (Kutub al-Tis'a)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Text(
                          l10n.libraryHadithCollectionsTitle,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Text(
                        l10n.libraryHadithCollectionsArabicSubtitle,
                        textDirection: TextDirection.rtl,
                        style: AppTheme.arabicUi(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: cs.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // First 8 Hadith books in 2-column grid (Screen 4A)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.02,
                  ),
                  itemCount: bookStatuses.length > 8 ? 8 : bookStatuses.length,
                  itemBuilder: (context, index) {
                    final status = bookStatuses[index];
                    return _HadithBookCard(
                      status: status,
                      lang: lang,
                      fullWidth: false,
                      onTap: () => context.push(
                        AppRoutes.hadithBook(status.entry.bookKey),
                      ),
                    );
                  },
                ),
              ),

              // 9th Hadith book (Sunan ad-Darimi) full-width card
              if (bookStatuses.length >= 9)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                    child: _HadithBookCard(
                      status: bookStatuses[8],
                      lang: lang,
                      fullWidth: true,
                      onTap: () => context.push(
                        AppRoutes.hadithBook(bookStatuses[8].entry.bookKey),
                      ),
                    ),
                  ),
                )
              else
                const SliverToBoxAdapter(child: SizedBox(height: 28)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSearchResults(
    BuildContext context,
    String lang,
    AppThemeColors colors,
    AppLocalizations l10n,
  ) {
    final cs = Theme.of(context).colorScheme;
    if (_isSearching) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final results = _searchResults;
    if (results == null || results.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: cs.outlineVariant),
        ),
        child: Column(
          children: [
            Icon(Icons.search_off_rounded, size: 32, color: cs.onSurfaceVariant),
            const SizedBox(height: 8),
            Text(
              l10n.librarySearchEmpty,
              textAlign: TextAlign.center,
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (results.hadiths.isNotEmpty) ...[
          _SearchSectionHeader(
            title: l10n.librarySearchHadithSection,
            count: results.hadiths.length,
          ),
          const SizedBox(height: 8),
          for (final hit in results.hadiths) ...[
            _SearchResultTile(
              title:
                  '${hit.localizedBookName(lang)} #${hit.hadithNumber} (${hit.language.toUpperCase()})',
              subtitle: hit.text,
              icon: Icons.menu_book_rounded,
              onTap: () => context.push(
                AppRoutes.hadithChapter(
                  hit.bookKey,
                  hit.chapterNumber,
                  title: hit.chapterTitle,
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 14),
        ],
        if (results.adhkar.isNotEmpty) ...[
          _SearchSectionHeader(
            title: l10n.librarySearchAdhkarSection,
            count: results.adhkar.length,
          ),
          const SizedBox(height: 8),
          for (final hit in results.adhkar) ...[
            _SearchResultTile(
              title: hit.category.localizedTitle(lang),
              subtitle: lang == 'ar'
                  ? hit.item.arabic
                  : hit.item.localizedTranslation(lang),
              icon: Icons.volunteer_activism_outlined,
              onTap: () => context.push(
                '${AppRoutes.adhkar}?category=${Uri.encodeQueryComponent(hit.category.id)}',
              ),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 14),
        ],
        if (results.names.isNotEmpty) ...[
          _SearchSectionHeader(
            title: l10n.librarySearchNamesSection,
            count: results.names.length,
          ),
          const SizedBox(height: 8),
          for (final entry in results.names) ...[
            _SearchResultTile(
              title: '${entry.number}. ${entry.nameAr} — ${entry.transliteration}',
              subtitle: entry.localizedMeaning(lang),
              icon: Icons.auto_awesome_outlined,
              onTap: () => context.push(AppRoutes.namesOfAllah),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ],
    );
  }
}

class _QuickCategoryCard extends StatelessWidget {
  const _QuickCategoryCard({
    required this.title,
    required this.badge,
    required this.icon,
    required this.accentColor,
    required this.onTap,
  });

  final String title;
  final String badge;
  final IconData icon;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, size: 18, color: accentColor),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                badge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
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
    );
  }
}

class _HadithBookCard extends StatelessWidget {
  const _HadithBookCard({
    required this.status,
    required this.lang,
    required this.fullWidth,
    required this.onTap,
  });

  final HadithBookStatus status;
  final String lang;
  final bool fullWidth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final entry = status.entry;
    final sizeLabel = '${entry.estimatedSizeMb.toStringAsFixed(1)} MB';
    final statusText = status.isDownloaded
        ? l10n.libraryDownloadedStatus
        : l10n.libraryDownloadWithSize(sizeLabel);

    final statusColor = status.isDownloaded ? cs.primary : cs.secondary;

    if (fullWidth) {
      return Material(
        color: cs.surface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: status.isDownloaded
                    ? cs.primary.withValues(alpha: 0.4)
                    : cs.outlineVariant,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.nameAr,
                        textDirection: TextDirection.rtl,
                        style: AppTheme.arabicUi(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: cs.primary,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        entry.localizedName(lang),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _LanguagePillsRow(
                        verifiedLanguages: entry.verifiedLanguages,
                        installedLanguages: status.installedLanguages,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                _StatusPill(
                  text: statusText,
                  color: statusColor,
                  downloaded: status.isDownloaded,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Material(
      color: cs.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: status.isDownloaded
                  ? cs.primary.withValues(alpha: 0.4)
                  : cs.outlineVariant,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _LanguagePillsRow(
                verifiedLanguages: entry.verifiedLanguages,
                installedLanguages: status.installedLanguages,
              ),
              const Spacer(),
              Text(
                entry.nameAr,
                textDirection: TextDirection.rtl,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.arabicUi(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: cs.primary,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                entry.localizedName(lang),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              const Spacer(),
              _StatusPill(
                text: statusText,
                color: statusColor,
                downloaded: status.isDownloaded,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguagePillsRow extends StatelessWidget {
  const _LanguagePillsRow({
    required this.verifiedLanguages,
    required this.installedLanguages,
  });

  final List<String> verifiedLanguages;
  final List<String> installedLanguages;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: verifiedLanguages
          .map((code) {
            final isInstalled = installedLanguages.contains(code);
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isInstalled
                    ? cs.primary.withValues(alpha: 0.14)
                    : cs.outlineVariant.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                code.toUpperCase(),
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                  color: isInstalled ? cs.primary : cs.onSurfaceVariant,
                ),
              ),
            );
          })
          .toList(growable: false),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.text,
    required this.color,
    required this.downloaded,
  });

  final String text;
  final Color color;
  final bool downloaded;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            downloaded
                ? Icons.check_circle_rounded
                : Icons.download_rounded,
            size: 12,
            color: color,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.tabular(
                TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchSectionHeader extends StatelessWidget {
  const _SearchSectionHeader({
    required this.title,
    required this.count,
  });

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: cs.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            '$count',
            style: AppTheme.tabular(
              TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: cs.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SearchResultTile extends StatelessWidget {
  const _SearchResultTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: cs.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
