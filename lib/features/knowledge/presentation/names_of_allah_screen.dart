import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import 'package:istiqamati/core/database/pack_sqlite_reader.dart';
import 'package:istiqamati/core/theme/app_theme.dart';
import 'package:istiqamati/features/knowledge/domain/knowledge_models.dart';
import 'package:istiqamati/features/knowledge/presentation/knowledge_providers.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// 99 Names of Allah (*Asma ul-Husna*) with searchable Browse grid and
/// interactive Flashcard Study Mode.
class NamesOfAllahScreen extends ConsumerStatefulWidget {
  const NamesOfAllahScreen({super.key});

  @override
  ConsumerState<NamesOfAllahScreen> createState() => _NamesOfAllahScreenState();
}

enum _NamesViewMode { browse, flashcards }

class _NamesOfAllahScreenState extends ConsumerState<NamesOfAllahScreen> {
  final TextEditingController _searchController = TextEditingController();
  _NamesViewMode _mode = _NamesViewMode.browse;
  String _query = '';

  // Flashcard state
  List<int> _deckIndices = const <int>[];
  int _cardPosition = 0;
  bool _revealed = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _ensureDeck(int length) {
    if (_deckIndices.length != length) {
      _deckIndices = List<int>.generate(length, (i) => i);
      _cardPosition = 0;
      _revealed = false;
    }
  }

  void _shuffleDeck() {
    final next = List<int>.from(_deckIndices)..shuffle(math.Random());
    setState(() {
      _deckIndices = next;
      _cardPosition = 0;
      _revealed = false;
    });
  }

  void _showNameDetail(AllahNameEntry entry, String lang) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final colors = context.appColors;

    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: cs.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: cs.secondary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  entry.number.toString().padLeft(2, '0'),
                  style: AppTheme.tabular(
                    TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: cs.secondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  entry.nameAr,
                  textDirection: TextDirection.rtl,
                  style: AppTheme.arabicUi(
                    fontSize: 42,
                    fontWeight: FontWeight.w700,
                    color: cs.primary,
                    height: 1.35,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                entry.transliteration,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              if (lang != 'ar') ...[
                const SizedBox(height: 4),
                Text(
                  entry.localizedMeaning(lang),
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: cs.secondary),
                ),
              ],
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.surfaceContainer,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: cs.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.namesReflectionLabel,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      entry.localizedReflection(lang),
                      textDirection: lang == 'ar'
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      style: lang == 'ar'
                          ? AppTheme.arabicUi(
                              fontSize: 16,
                              height: 1.7,
                              color: cs.onSurface,
                            )
                          : Theme.of(
                              context,
                            ).textTheme.bodyMedium?.copyWith(height: 1.55),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    final text = lang == 'ar'
                        ? '${entry.number}. ${entry.nameAr}\n\n${entry.reflectionAr}'
                        : '${entry.number}. ${entry.nameAr} (${entry.transliteration})\n'
                              '${entry.localizedMeaning(lang)}\n\n'
                              '${entry.localizedReflection(lang)}';
                    SharePlus.instance.share(ShareParams(text: text));
                  },
                  icon: const Icon(Icons.ios_share_rounded, size: 18),
                  label: Text(l10n.commonShare),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final lang = Localizations.localeOf(context).languageCode;
    final namesAsync = ref.watch(allahNamesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.routeNamesOfAllah,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              l10n.routeNamesOfAllahSubtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
      body: namesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.commonRetry)),
        data: (names) {
          _ensureDeck(names.length);

          return Column(
            children: [
              // Browse | Flashcards mode switch
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                child: SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<_NamesViewMode>(
                    segments: [
                      ButtonSegment<_NamesViewMode>(
                        value: _NamesViewMode.browse,
                        icon: const Icon(Icons.grid_view_rounded, size: 18),
                        label: Text(l10n.namesBrowseMode),
                      ),
                      ButtonSegment<_NamesViewMode>(
                        value: _NamesViewMode.flashcards,
                        icon: const Icon(Icons.style_outlined, size: 18),
                        label: Text(l10n.namesFlashcardMode),
                      ),
                    ],
                    selected: {_mode},
                    onSelectionChanged: (selected) {
                      setState(() {
                        _mode = selected.first;
                        _revealed = false;
                      });
                    },
                  ),
                ),
              ),
              Expanded(
                child: _mode == _NamesViewMode.browse
                    ? _buildBrowseGrid(names, lang, colors, l10n)
                    : _buildFlashcardView(names, lang, colors, l10n),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBrowseGrid(
    List<AllahNameEntry> names,
    String lang,
    AppThemeColors colors,
    AppLocalizations l10n,
  ) {
    final normQuery = PackSqliteReader.normalizeArabicForSearch(
      _query,
    ).toLowerCase();
    final filtered = normQuery.isEmpty
        ? names
        : names
              .where((e) {
                final hay = PackSqliteReader.normalizeArabicForSearch(
                  '${e.number} ${e.nameAr} ${e.transliteration} '
                  '${e.meaningEn} ${e.meaningFr}',
                ).toLowerCase();
                return hay.contains(normQuery);
              })
              .toList(growable: false);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: l10n.namesSearchHint,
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
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.90,
            ),
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final entry = filtered[index];
              return _AllahNameCard(
                entry: entry,
                lang: lang,
                onTap: () => _showNameDetail(entry, lang),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFlashcardView(
    List<AllahNameEntry> names,
    String lang,
    AppThemeColors colors,
    AppLocalizations l10n,
  ) {
    final cs = Theme.of(context).colorScheme;
    if (names.isEmpty) return const SizedBox.shrink();
    final currentEntry = names[_deckIndices[_cardPosition]];
    final progress = (_cardPosition + 1) / names.length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                l10n.namesProgressCounter(_cardPosition + 1, names.length),
                style: AppTheme.tabular(
                  TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 5,
                    backgroundColor: cs.outlineVariant.withValues(alpha: 0.5),
                    valueColor: AlwaysStoppedAnimation<Color>(cs.primary),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _revealed = !_revealed),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.96, end: 1.0).animate(
                      animation,
                    ),
                    child: child,
                  ),
                ),
                child: _revealed
                    ? _FlashcardBack(
                        key: ValueKey('back_${currentEntry.number}'),
                        entry: currentEntry,
                        lang: lang,
                      )
                    : _FlashcardFront(
                        key: ValueKey('front_${currentEntry.number}'),
                        entry: currentEntry,
                      ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _cardPosition > 0
                      ? () => setState(() {
                          _cardPosition--;
                          _revealed = false;
                        })
                      : null,
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: Text(
                    l10n.namesPrevious,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: l10n.namesShuffle,
                onPressed: _shuffleDeck,
                icon: const Icon(Icons.shuffle_rounded),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _cardPosition < names.length - 1
                      ? () => setState(() {
                          _cardPosition++;
                          _revealed = false;
                        })
                      : () => setState(() {
                          _cardPosition = 0;
                          _revealed = false;
                        }),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: Text(
                    l10n.namesNext,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AllahNameCard extends StatelessWidget {
  const _AllahNameCard({
    required this.entry,
    required this.lang,
    required this.onTap,
  });

  final AllahNameEntry entry;
  final String lang;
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
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Align(
                alignment: AlignmentDirectional.topStart,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: cs.secondary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    entry.number.toString().padLeft(2, '0'),
                    style: AppTheme.tabular(
                      TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: cs.secondary,
                      ),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  entry.nameAr,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  style: AppTheme.arabicUi(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: cs.primary,
                    height: 1.25,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                entry.transliteration,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(
                lang == 'ar'
                    ? entry.reflectionAr
                    : entry.localizedMeaning(lang),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: cs.onSurfaceVariant),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _FlashcardFront extends StatelessWidget {
  const _FlashcardFront({required this.entry, super.key});

  final AllahNameEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: cs.primary.withValues(alpha: 0.35)),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: isDark
              ? [cs.surface, AppColors.deepObsidian]
              : [cs.surface, colors.readingPaper],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: cs.secondary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              entry.number.toString().padLeft(2, '0'),
              style: AppTheme.tabular(
                TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: cs.secondary,
                ),
              ),
            ),
          ),
          const Spacer(),
          Flexible(
            flex: 3,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                entry.nameAr,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.center,
                style: AppTheme.arabicUi(
                  fontSize: 54,
                  fontWeight: FontWeight.w700,
                  color: cs.primary,
                  height: 1.4,
                ),
              ),
            ),
          ),
          const Spacer(),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.touch_app_outlined, size: 16, color: cs.onSurfaceVariant),
              const SizedBox(width: 6),
              Text(
                l10n.namesTapToReveal,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FlashcardBack extends StatelessWidget {
  const _FlashcardBack({
    required this.entry,
    required this.lang,
    super.key,
  });

  final AllahNameEntry entry;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: cs.secondary.withValues(alpha: 0.5)),
      ),
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  entry.nameAr,
                  textDirection: TextDirection.rtl,
                  style: AppTheme.arabicUi(
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    color: cs.primary,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                entry.transliteration,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              if (lang != 'ar') ...[
                const SizedBox(height: 6),
                Text(
                  entry.localizedMeaning(lang),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: cs.secondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Divider(height: 1, color: cs.outlineVariant),
              const SizedBox(height: 18),
              Text(
                l10n.namesReflectionLabel,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                entry.localizedReflection(lang),
                textAlign: TextAlign.center,
                textDirection: lang == 'ar'
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                style: lang == 'ar'
                    ? AppTheme.arabicUi(
                        fontSize: 18,
                        height: 1.75,
                        color: cs.onSurface,
                      )
                    : Theme.of(context).textTheme.bodyLarge?.copyWith(
                        height: 1.55,
                        color: cs.onSurface,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
