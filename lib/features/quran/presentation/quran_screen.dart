import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/core/router/app_router.dart';
import 'package:istiqamati/core/theme/app_theme.dart';
import 'package:istiqamati/features/quran/domain/quran_models.dart';
import 'package:istiqamati/features/quran/presentation/quran_providers.dart';
import 'package:istiqamati/features/settings/presentation/user_settings_provider.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// Surah & Mushaf Index matching Stitch Screen 2A with Surah | Juz / Hizb |
/// Bookmarks tabs, Continue Reading hero banner, and instant offline search.
class QuranScreen extends ConsumerStatefulWidget {
  const QuranScreen({super.key});

  @override
  ConsumerState<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends ConsumerState<QuranScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  int _activeTab = 0; // 0: Surah, 1: Juz / Hizb, 2: Bookmarks
  List<QuranSearchHit> _ayahHits = const <QuranSearchHit>[];
  bool _isSearchingAyahs = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value, QuranScript script) {
    setState(() {});
    _debounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.length < 2) {
      setState(() {
        _ayahHits = const <QuranSearchHit>[];
        _isSearchingAyahs = false;
      });
      return;
    }

    setState(() => _isSearchingAyahs = true);
    _debounce = Timer(const Duration(milliseconds: 220), () async {
      final hits = await ref
          .read(quranRepositoryProvider)
          .searchAyahs(query: trimmed, script: script);
      if (!mounted) return;
      setState(() {
        _ayahHits = hits;
        _isSearchingAyahs = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final localeCode = Localizations.localeOf(context).languageCode;

    final settings = ref.watch(userSettingsProvider).value;
    final activeScript = QuranScript.fromDbValue(
      settings?.preferredQuranScript ?? 'warsh',
    );
    final lastRead = ref.watch(quranLastReadProvider);
    final surahsAsync = ref.watch(surahsMetaProvider);
    final juzAsync = ref.watch(juzIndexProvider);
    final bookmarksAsync = ref.watch(quranBookmarksProvider);
    final installedPacks =
        ref.watch(quranInstalledPackIdsProvider).value ?? const <String>{};
    final hasFullScriptPack = installedPacks.contains(activeScript.packId);

    final query = _searchController.text.trim();
    final lowerQuery = query.toLowerCase();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.xxl,
          ),
          children: <Widget>[
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: <Widget>[
                Expanded(
                  child: Text(
                    l10n.navQuran,
                    style: theme.textTheme.headlineMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    l10n.quranSurahsOfflineCount,
                    style: AppTheme.tabular(theme.textTheme.labelSmall!),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // Search Bar
            TextField(
              controller: _searchController,
              onChanged: (v) => _onSearchChanged(v, activeScript),
              decoration: InputDecoration(
                hintText: l10n.quranSearchHint,
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('', activeScript);
                        },
                        icon: const Icon(Icons.close_rounded, size: 18),
                      ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // If actively searching, display combined Surah + Ayah results
            if (query.isNotEmpty)
              surahsAsync.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.xl),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (_, _) => const SizedBox.shrink(),
                data: (surahs) {
                  final matchingSurahs = surahs
                      .where(
                        (s) =>
                            s.number.toString() == lowerQuery ||
                            s.transliteration.toLowerCase().contains(
                              lowerQuery,
                            ) ||
                            s.meaningEn.toLowerCase().contains(lowerQuery) ||
                            s.meaningFr.toLowerCase().contains(lowerQuery) ||
                            s.nameAr.contains(query),
                      )
                      .toList(growable: false);
                  return _SearchResultsSection(
                    surahs: matchingSurahs,
                    allSurahs: surahs,
                    ayahHits: _ayahHits,
                    isSearchingAyahs: _isSearchingAyahs,
                    activeScript: activeScript,
                    localeCode: localeCode,
                  );
                },
              )
            else ...<Widget>[
              // Segmented 3-tab Bar
              Container(
                padding: const EdgeInsets.all(AppSpacing.xs),
                decoration: BoxDecoration(
                  color: context.appColors.surfaceContainer,
                  borderRadius: AppRadii.mdAll,
                  border: Border.all(color: colorScheme.outlineVariant),
                ),
                child: Row(
                  children: <Widget>[
                    _SegmentedTab(
                      label: l10n.quranTabSurah,
                      isSelected: _activeTab == 0,
                      onTap: () => setState(() => _activeTab = 0),
                    ),
                    _SegmentedTab(
                      label: l10n.quranTabJuz,
                      isSelected: _activeTab == 1,
                      onTap: () => setState(() => _activeTab = 1),
                    ),
                    _SegmentedTab(
                      label: l10n.quranTabBookmarks,
                      isSelected: _activeTab == 2,
                      onTap: () => setState(() => _activeTab = 2),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Continue Reading Hero Banner
              surahsAsync.maybeWhen(
                data: (surahs) {
                  final meta = surahs.firstWhere(
                    (s) => s.number == lastRead.surah,
                    orElse: () => surahs.first,
                  );
                  return _ContinueReadingBanner(
                    meta: meta,
                    position: lastRead,
                    onTap: () => context.push(
                      AppRoutes.quranReaderPath(
                        meta.number,
                        ayah: lastRead.ayah,
                        script: lastRead.script.dbValue,
                      ),
                    ),
                  );
                },
                orElse: () => const SizedBox.shrink(),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Tab Panels
              if (_activeTab == 0)
                surahsAsync.when(
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.xl),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  error: (_, _) => Text(l10n.quranSearchNoResults),
                  data: (surahs) => Card(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.xs,
                      ),
                      child: Column(
                        children: List<Widget>.generate(surahs.length, (i) {
                          final surah = surahs[i];
                          final isAvailable =
                              hasFullScriptPack || surah.isStarterIncluded;
                          return Column(
                            children: <Widget>[
                              if (i > 0) const Divider(height: 1),
                              _SurahListRow(
                                meta: surah,
                                script: activeScript,
                                localeCode: localeCode,
                                isDownloadedOrStarter: isAvailable,
                                onTap: () => context.push(
                                  AppRoutes.quranReaderPath(
                                    surah.number,
                                    script: activeScript.dbValue,
                                  ),
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
                    ),
                  ),
                )
              else if (_activeTab == 1)
                juzAsync.when(
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.xl),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  error: (_, _) => Text(l10n.quranSearchNoResults),
                  data: (juzList) {
                    final surahs =
                        surahsAsync.value ?? const <SurahMeta>[];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.xs,
                        ),
                        child: Column(
                          children: List<Widget>.generate(juzList.length, (i) {
                            final juz = juzList[i];
                            final startMeta =
                                juz.startSurah >= 1 &&
                                    juz.startSurah <= surahs.length
                                ? surahs[juz.startSurah - 1]
                                : null;
                            final endMeta =
                                juz.endSurah >= 1 &&
                                    juz.endSurah <= surahs.length
                                ? surahs[juz.endSurah - 1]
                                : null;
                            return Column(
                              children: <Widget>[
                                if (i > 0) const Divider(height: 1),
                                _JuzRow(
                                  juz: juz,
                                  script: activeScript,
                                  startName:
                                      startMeta?.transliteration ??
                                      '${juz.startSurah}',
                                  endName:
                                      endMeta?.transliteration ??
                                      '${juz.endSurah}',
                                  onTap: () => context.push(
                                    AppRoutes.quranReaderPath(
                                      juz.startSurah,
                                      ayah: juz.startAyah,
                                      script: activeScript.dbValue,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }),
                        ),
                      ),
                    );
                  },
                )
              else
                bookmarksAsync.when(
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.xl),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  error: (_, _) => const SizedBox.shrink(),
                  data: (bookmarks) {
                    if (bookmarks.isEmpty) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsetsDirectional.all(
                            AppSpacing.xl,
                          ),
                          child: Column(
                            children: <Widget>[
                              Icon(
                                Icons.bookmark_outline_rounded,
                                size: 32,
                                color: colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                l10n.quranNoBookmarks,
                                style: theme.textTheme.titleSmall,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                l10n.quranNoBookmarksHint,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    return Card(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.xs,
                        ),
                        child: Column(
                          children: List<Widget>.generate(bookmarks.length, (i) {
                            final bm = bookmarks[i];
                            return Column(
                              children: <Widget>[
                                if (i > 0) const Divider(height: 1),
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Row(
                                    children: <Widget>[
                                      Flexible(
                                        child: Text(
                                          bm.label,
                                          style: theme.textTheme.titleSmall,
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Container(
                                        padding:
                                            const EdgeInsetsDirectional.symmetric(
                                              horizontal: AppSpacing.sm,
                                              vertical: 2,
                                            ),
                                        decoration: BoxDecoration(
                                          color: colorScheme.primaryContainer,
                                          borderRadius: AppRadii.fullAll,
                                        ),
                                        child: Text(
                                          bm.script.shortLabel,
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                                color: colorScheme
                                                    .onPrimaryContainer,
                                                fontSize: 10,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  subtitle:
                                      (bm.note != null && bm.note!.isNotEmpty)
                                      ? Text(
                                          bm.note!,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.bodySmall,
                                        )
                                      : null,
                                  trailing: IconButton(
                                    tooltip: l10n.commonDelete,
                                    onPressed: () => ref
                                        .read(quranRepositoryProvider)
                                        .deleteBookmarkById(bm.id),
                                    icon: Icon(
                                      Icons.bookmark_remove_outlined,
                                      size: 20,
                                      color: colorScheme.secondary,
                                    ),
                                  ),
                                  onTap: () => context.push(
                                    AppRoutes.quranReaderPath(
                                      bm.surah,
                                      ayah: bm.ayah,
                                      script: bm.script.dbValue,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }),
                        ),
                      ),
                    );
                  },
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SegmentedTab extends StatelessWidget {
  const _SegmentedTab({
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

    return Expanded(
      child: Material(
        color: isSelected ? colorScheme.surface : Colors.transparent,
        borderRadius: AppRadii.smAll,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.smAll,
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              vertical: AppSpacing.sm,
              horizontal: AppSpacing.xs,
            ),
            child: Center(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: isSelected
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ContinueReadingBanner extends StatelessWidget {
  const _ContinueReadingBanner({
    required this.meta,
    required this.position,
    required this.onTap,
  });

  final SurahMeta meta;
  final QuranReadingPosition position;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final l10n = AppLocalizations.of(context);

    return ClipRRect(
      borderRadius: AppRadii.lgAll,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: <Color>[
                  appColors.heroGradientStart,
                  appColors.heroGradientEnd,
                ],
              ),
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Flexible(
                              child: Text(
                                l10n.quranContinueReading.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: appColors.onHeroMuted,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Container(
                              padding: const EdgeInsetsDirectional.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: 2,
                              ),
                              decoration: const BoxDecoration(
                                color: AppColors.warmGold,
                                borderRadius: AppRadii.fullAll,
                              ),
                              child: Text(
                                position.script.shortLabel,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: AppColors.lightOnSecondary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: <Widget>[
                            Flexible(
                              child: Text(
                                meta.transliteration,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: appColors.onHero,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              meta.nameAr,
                              style: AppTheme.arabicUi(
                                fontSize: 15,
                                color: appColors.onHeroMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          '${meta.number}:${position.ayah} • '
                          '${l10n.quranPageLabel(position.page)}',
                          style: AppTheme.tabular(
                            theme.textTheme.bodySmall!.copyWith(
                              color: appColors.onHeroMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: appColors.onHero.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      color: appColors.onHero,
                      size: 20,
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

class _SurahListRow extends StatelessWidget {
  const _SurahListRow({
    required this.meta,
    required this.script,
    required this.localeCode,
    required this.isDownloadedOrStarter,
    required this.onTap,
  });

  final SurahMeta meta;
  final QuranScript script;
  final String localeCode;
  final bool isDownloadedOrStarter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    final revLabel = meta.isMakki ? l10n.quranMakki : l10n.quranMadani;
    final ayahCount = meta.ayahCountFor(script);
    final arabicTitleStyle = script == QuranScript.hafs
        ? AppTheme.uthmanicHafs(fontSize: 22, height: 1.4, color: colorScheme.primary)
        : AppTheme.uthmanicWarsh(fontSize: 22, height: 1.4, color: colorScheme.primary);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.md),
        child: Row(
          children: <Widget>[
            // 8-point geometric Rub el Hizb medallion
            SizedBox(
              width: 40,
              height: 40,
              child: CustomPaint(
                painter: _SurahMedallionPainter(color: colorScheme.secondary),
                child: Center(
                  child: Text(
                    '${meta.number}',
                    style: AppTheme.tabular(theme.textTheme.labelSmall!),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          meta.transliteration,
                          style: theme.textTheme.titleSmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (!isDownloadedOrStarter) ...<Widget>[
                        const SizedBox(width: AppSpacing.xs),
                        Icon(
                          Icons.download_outlined,
                          size: 14,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${meta.meaningFor(localeCode)} • '
                    '${l10n.quranAyahCount(ayahCount)} • $revLabel',
                    style: AppTheme.tabular(theme.textTheme.bodySmall!),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Directionality(
              textDirection: TextDirection.rtl,
              child: Text(meta.nameAr, style: arabicTitleStyle),
            ),
          ],
        ),
      ),
    );
  }
}

class _SurahMedallionPainter extends CustomPainter {
  const _SurahMedallionPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: size.width * 0.62,
      height: size.height * 0.62,
    );
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(3));

    canvas.drawRRect(rrect, paint);
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(0.78539816339); // 45 degrees
    canvas.translate(-size.width / 2, -size.height / 2);
    canvas.drawRRect(rrect, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SurahMedallionPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _JuzRow extends StatelessWidget {
  const _JuzRow({
    required this.juz,
    required this.script,
    required this.startName,
    required this.endName,
    required this.onTap,
  });

  final JuzMeta juz;
  final QuranScript script;
  final String startName;
  final String endName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.md),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '${l10n.quranJuzLabel(juz.juz)} • '
                    '${l10n.quranHizbRange(juz.hizbStart, juz.hizbEnd)}',
                    style: AppTheme.tabular(theme.textTheme.titleSmall!),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$startName ${juz.startSurah}:${juz.startAyah} – '
                    '$endName ${juz.endSurah}:${juz.endAyah}',
                    style: AppTheme.tabular(theme.textTheme.bodySmall!),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              l10n.quranPageLabel(juz.pageFor(script)),
              style: AppTheme.tabular(
                theme.textTheme.labelSmall!.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchResultsSection extends StatelessWidget {
  const _SearchResultsSection({
    required this.surahs,
    required this.allSurahs,
    required this.ayahHits,
    required this.isSearchingAyahs,
    required this.activeScript,
    required this.localeCode,
  });

  final List<SurahMeta> surahs;
  final List<SurahMeta> allSurahs;
  final List<QuranSearchHit> ayahHits;
  final bool isSearchingAyahs;
  final QuranScript activeScript;
  final String localeCode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    if (surahs.isEmpty && ayahHits.isEmpty && !isSearchingAyahs) {
      return Card(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
          child: Center(
            child: Text(
              l10n.quranSearchNoResults,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (surahs.isNotEmpty) ...<Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: AppSpacing.xs,
              bottom: AppSpacing.xs,
            ),
            child: Text(
              l10n.quranSearchSurahsSection,
              style: theme.textTheme.labelSmall,
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.lg,
              ),
              child: Column(
                children: List<Widget>.generate(surahs.length, (i) {
                  final s = surahs[i];
                  return Column(
                    children: <Widget>[
                      if (i > 0) const Divider(height: 1),
                      _SurahListRow(
                        meta: s,
                        script: activeScript,
                        localeCode: localeCode,
                        isDownloadedOrStarter: true,
                        onTap: () => context.push(
                          AppRoutes.quranReaderPath(
                            s.number,
                            script: activeScript.dbValue,
                          ),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (isSearchingAyahs)
          const LinearProgressIndicator(minHeight: 2)
        else if (ayahHits.isNotEmpty) ...<Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: AppSpacing.xs,
              bottom: AppSpacing.xs,
            ),
            child: Text(
              l10n.quranSearchAyahsSection,
              style: theme.textTheme.labelSmall,
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.lg,
              ),
              child: Column(
                children: List<Widget>.generate(ayahHits.length, (i) {
                  final hit = ayahHits[i];
                  final meta =
                      hit.surah >= 1 && hit.surah <= allSurahs.length
                      ? allSurahs[hit.surah - 1]
                      : null;
                  final surahTitle =
                      meta?.transliteration ?? 'Surah ${hit.surah}';
                  return Column(
                    children: <Widget>[
                      if (i > 0) const Divider(height: 1),
                      ListTile(
                        contentPadding: const EdgeInsetsDirectional.symmetric(
                          vertical: AppSpacing.xs,
                        ),
                        title: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                '$surahTitle ${hit.surah}:${hit.ayah}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.tabular(
                                  theme.textTheme.labelLarge!.copyWith(
                                    color: colorScheme.primary,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              hit.sourceTag.toUpperCase(),
                              style: theme.textTheme.labelSmall,
                            ),
                          ],
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsetsDirectional.only(
                            top: AppSpacing.xs,
                          ),
                          child: Text(
                            hit.snippet,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textDirection: hit.isArabic
                                ? TextDirection.rtl
                                : TextDirection.ltr,
                            style: hit.isArabic
                                ? AppTheme.arabicUi(
                                    fontSize: 15,
                                    color: colorScheme.onSurface,
                                  )
                                : theme.textTheme.bodySmall,
                          ),
                        ),
                        onTap: () => context.push(
                          AppRoutes.quranReaderPath(
                            hit.surah,
                            ayah: hit.ayah,
                            script: hit.script.dbValue,
                          ),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
