import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import 'package:istiqamati/core/theme/app_theme.dart';
import 'package:istiqamati/features/hadith/data/hadith_catalog.dart';
import 'package:istiqamati/features/hadith/domain/hadith_models.dart';
import 'package:istiqamati/features/hadith/presentation/hadith_providers.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// Displays Hadiths within a chapter with Arabic text, grading badge,
/// translation toggle, verified-French integrity notice, bookmarking, and
/// citation sharing.
class HadithChapterScreen extends ConsumerStatefulWidget {
  const HadithChapterScreen({
    required this.bookKey,
    required this.chapterNumber,
    this.chapterTitle,
    super.key,
  });

  final String bookKey;
  final String chapterNumber;
  final String? chapterTitle;

  @override
  ConsumerState<HadithChapterScreen> createState() =>
      _HadithChapterScreenState();
}

class _HadithChapterScreenState extends ConsumerState<HadithChapterScreen> {
  String? _selectedTranslationLang;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_selectedTranslationLang == null) {
      final localeCode = Localizations.localeOf(context).languageCode;
      _selectedTranslationLang = switch (localeCode) {
        'fr' => 'fr',
        'ar' => 'ar',
        _ => 'en',
      };
    }
  }

  Future<void> _copyHadith(
    HadithDisplayItem item,
    HadithBookCatalogEntry? book,
    String lang,
  ) async {
    final l10n = AppLocalizations.of(context);
    final formatted = _formatCitation(item, book, lang);
    await Clipboard.setData(ClipboardData(text: formatted));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.hadithCopiedSnackbar)),
    );
  }

  Future<void> _shareHadith(
    HadithDisplayItem item,
    HadithBookCatalogEntry? book,
    String lang,
  ) async {
    final formatted = _formatCitation(item, book, lang);
    await SharePlus.instance.share(ShareParams(text: formatted));
  }

  Future<void> _toggleBookmark(
    HadithDisplayItem item,
    HadithBookCatalogEntry? book,
    String lang,
  ) async {
    final l10n = AppLocalizations.of(context);
    final bookTitle = book?.localizedName(lang) ?? item.bookKey;
    final saved = await ref
        .read(hadithRepositoryProvider)
        .toggleHadithBookmark(
          bookKey: item.bookKey,
          hadithNumber: item.hadithNumber,
          label: '$bookTitle #${item.hadithNumber}',
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? l10n.hadithBookmarkedSnackbar
              : l10n.hadithBookmarkRemovedSnackbar,
        ),
      ),
    );
  }

  String _formatCitation(
    HadithDisplayItem item,
    HadithBookCatalogEntry? book,
    String lang,
  ) {
    final buffer = StringBuffer();
    if (item.hasArabic) {
      buffer.writeln(item.arabicText!.trim());
    }
    final activeLang = _selectedTranslationLang ?? lang;
    final translation = _resolveTranslation(item, activeLang);
    if (translation != null && translation.isNotEmpty) {
      if (buffer.isNotEmpty) buffer.writeln();
      buffer.writeln(translation.trim());
    }
    final bookName = book?.localizedName(lang) ?? item.bookKey;
    final bookAr = book?.nameAr;
    buffer.writeln();
    if (bookAr != null && lang != 'ar') {
      buffer.write('— $bookName ($bookAr) #${item.hadithNumber}');
    } else {
      buffer.write('— $bookName #${item.hadithNumber}');
    }
    if (item.grade != null && item.grade!.isNotEmpty) {
      buffer.write(' [${item.grade}]');
    }
    return buffer.toString();
  }

  String? _resolveTranslation(HadithDisplayItem item, String lang) {
    if (lang == 'ar') return null;
    if (lang == 'fr') {
      if (item.hasVerifiedFrench) return item.frenchText;
      return item.hasEnglish ? item.englishText : null;
    }
    return item.hasEnglish
        ? item.englishText
        : (item.hasVerifiedFrench ? item.frenchText : null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final localeCode = Localizations.localeOf(context).languageCode;
    final activeLang = _selectedTranslationLang ?? localeCode;
    final book = hadithBookByKey(widget.bookKey);
    final args = (
      bookKey: widget.bookKey,
      chapterNumber: widget.chapterNumber,
    );
    final itemsAsync = ref.watch(hadithChapterItemsProvider(args));
    final bookmarkKeys =
        ref.watch(hadithBookmarkKeysProvider).value ?? const <String>{};

    final appBarTitle =
        (widget.chapterTitle != null && widget.chapterTitle!.trim().isNotEmpty)
        ? widget.chapterTitle!
        : l10n.hadithChapterLabel(widget.chapterNumber);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              appBarTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (book != null)
              Text(
                book.localizedName(localeCode),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
          ],
        ),
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Row(
              children: [
                Text(
                  l10n.hadithTranslationLabel,
                  style: Theme.of(
                    context,
                  ).textTheme.labelMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
                const SizedBox(width: 10),
                _LangToggleChip(
                  label: l10n.hadithLanguageArabic,
                  selected: activeLang == 'ar',
                  onTap: () => setState(() => _selectedTranslationLang = 'ar'),
                ),
                const SizedBox(width: 6),
                _LangToggleChip(
                  label: l10n.hadithLanguageEnglish,
                  selected: activeLang == 'en',
                  onTap: () => setState(() => _selectedTranslationLang = 'en'),
                ),
                const SizedBox(width: 6),
                _LangToggleChip(
                  label: l10n.hadithLanguageFrench,
                  selected: activeLang == 'fr',
                  onTap: () => setState(() => _selectedTranslationLang = 'fr'),
                ),
              ],
            ),
          ),
          Expanded(
            child: itemsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    l10n.hadithNoHadithsFound,
                    style: TextStyle(color: cs.onSurfaceVariant),
                  ),
                ),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        l10n.hadithNoHadithsFound,
                        style: TextStyle(color: cs.onSurfaceVariant),
                      ),
                    ),
                  );
                }

                final wantsFrench = activeLang == 'fr' || localeCode == 'fr';
                final chapterLacksFrench =
                    wantsFrench && items.every((i) => !i.hasVerifiedFrench);

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                  itemCount: items.length + (chapterLacksFrench ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (chapterLacksFrench && index == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _FrenchUnavailableBadge(
                          text: l10n.hadithVerifiedFrenchUnavailable,
                        ),
                      );
                    }
                    final itemIndex = chapterLacksFrench ? index - 1 : index;
                    final item = items[itemIndex];
                    final refKey = '${item.bookKey}:${item.hadithNumber}';
                    final isBookmarked = bookmarkKeys.contains(refKey);
                    final showItemFrenchWarning =
                        wantsFrench &&
                        !chapterLacksFrench &&
                        !item.hasVerifiedFrench;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _HadithCard(
                        item: item,
                        selectedLang: activeLang,
                        isBookmarked: isBookmarked,
                        showFrenchUnavailableBadge: showItemFrenchWarning,
                        onCopy: () => _copyHadith(item, book, localeCode),
                        onShare: () => _shareHadith(item, book, localeCode),
                        onToggleBookmark: () =>
                            _toggleBookmark(item, book, localeCode),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LangToggleChip extends StatelessWidget {
  const _LangToggleChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: selected ? cs.onPrimary : cs.onSurface,
      ),
      selectedColor: cs.primary,
      backgroundColor: cs.surface,
      side: BorderSide(color: selected ? cs.primary : cs.outlineVariant),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _FrenchUnavailableBadge extends StatelessWidget {
  const _FrenchUnavailableBadge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: cs.secondary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cs.secondary.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.translate_rounded, size: 15, color: cs.secondary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: cs.onSurface,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HadithCard extends StatelessWidget {
  const _HadithCard({
    required this.item,
    required this.selectedLang,
    required this.isBookmarked,
    required this.showFrenchUnavailableBadge,
    required this.onCopy,
    required this.onShare,
    required this.onToggleBookmark,
  });

  final HadithDisplayItem item;
  final String selectedLang;
  final bool isBookmarked;
  final bool showFrenchUnavailableBadge;
  final VoidCallback onCopy;
  final VoidCallback onShare;
  final VoidCallback onToggleBookmark;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;

    final String? translationText = switch (selectedLang) {
      'ar' => null,
      'fr' => item.hasVerifiedFrench ? item.frenchText : item.englishText,
      _ =>
        item.hasEnglish
            ? item.englishText
            : (item.hasVerifiedFrench ? item.frenchText : null),
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  l10n.hadithNumberLabel(item.hadithNumber),
                  style: AppTheme.tabular(
                    TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: cs.primary,
                    ),
                  ),
                ),
              ),
              if (item.grade != null && item.grade!.isNotEmpty) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: _GradeBadge(grade: item.grade!),
                ),
              ],
              const Spacer(),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: l10n.commonBookmark,
                icon: Icon(
                  isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  size: 20,
                  color: isBookmarked ? cs.secondary : cs.onSurfaceVariant,
                ),
                onPressed: onToggleBookmark,
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: l10n.commonCopy,
                icon: Icon(
                  Icons.copy_rounded,
                  size: 18,
                  color: cs.onSurfaceVariant,
                ),
                onPressed: onCopy,
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: l10n.commonShare,
                icon: Icon(
                  Icons.ios_share_rounded,
                  size: 18,
                  color: cs.onSurfaceVariant,
                ),
                onPressed: onShare,
              ),
            ],
          ),
          if (showFrenchUnavailableBadge) ...[
            const SizedBox(height: 10),
            _FrenchUnavailableBadge(text: l10n.hadithVerifiedFrenchUnavailable),
          ],
          if (item.hasArabic) ...[
            const SizedBox(height: 12),
            SelectableText(
              item.arabicText!,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: AppTheme.arabicUi(
                fontSize: 19,
                height: 1.9,
                color: cs.onSurface,
              ),
            ),
          ],
          if (translationText != null && translationText.trim().isNotEmpty) ...[
            if (item.hasArabic) ...[
              const SizedBox(height: 12),
              Divider(height: 1, color: cs.outlineVariant),
            ],
            const SizedBox(height: 12),
            SelectableText(
              translationText,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                height: 1.6,
                color: cs.onSurface,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _GradeBadge extends StatelessWidget {
  const _GradeBadge({required this.grade});

  final String grade;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final lower = grade.toLowerCase();
    final isSahih = lower.contains('sahih') || grade.contains('صحيح');
    final isHasan = lower.contains('hasan') || grade.contains('حسن');
    final badgeColor = isSahih
        ? cs.primary
        : isHasan
        ? cs.secondary
        : cs.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: badgeColor.withValues(alpha: 0.35)),
      ),
      child: Text(
        grade,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: badgeColor,
        ),
      ),
    );
  }
}
