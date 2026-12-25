import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import 'package:istiqamati/core/router/app_router.dart';
import 'package:istiqamati/core/theme/app_theme.dart';
import 'package:istiqamati/features/quran/domain/quran_models.dart';
import 'package:istiqamati/features/quran/presentation/quran_providers.dart';
import 'package:istiqamati/features/quran/presentation/quran_settings_sheet.dart';
import 'package:istiqamati/features/settings/presentation/user_settings_provider.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// Distraction-free Quran Reader matching Stitch Screen 2B with strict
/// Warsh/Hafs isolation, Verse-by-Verse & Mushaf modes, smooth scroll-to-ayah,
/// keep-screen-awake, and Drift bookmarking/notes.
class QuranReaderScreen extends ConsumerStatefulWidget {
  const QuranReaderScreen({
    super.key,
    required this.surahNumber,
    this.initialAyah,
    this.initialScript,
  });

  final int surahNumber;
  final int? initialAyah;
  final String? initialScript;

  @override
  ConsumerState<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends ConsumerState<QuranReaderScreen> {
  final ScrollController _scrollController = ScrollController();
  final Map<int, GlobalKey> _ayahKeys = <int, GlobalKey>{};

  late QuranScript _script;
  QuranSurahContent? _content;
  bool _isLoading = true;
  bool _didInitialScroll = false;

  @override
  void initState() {
    super.initState();
    final prefScript =
        ref.read(userSettingsProvider).value?.preferredQuranScript ?? 'warsh';
    _script = QuranScript.fromDbValue(widget.initialScript ?? prefScript);
    _applyWakelockIfEnabled();
    _loadSurah();
  }

  @override
  void didUpdateWidget(covariant QuranReaderScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.surahNumber != widget.surahNumber ||
        oldWidget.initialScript != widget.initialScript) {
      _didInitialScroll = false;
      _ayahKeys.clear();
      if (widget.initialScript != null) {
        _script = QuranScript.fromDbValue(widget.initialScript!);
      }
      _loadSurah();
    }
  }

  @override
  void dispose() {
    ref.read(screenAwakeServiceProvider).setEnabled(false);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _applyWakelockIfEnabled() async {
    final awake = ref.read(quranReaderPreferencesProvider).keepScreenAwake;
    if (awake) {
      await ref.read(screenAwakeServiceProvider).setEnabled(true);
    }
  }

  Future<void> _loadSurah() async {
    setState(() => _isLoading = true);
    final loaded = await ref
        .read(quranRepositoryProvider)
        .loadSurah(surahNumber: widget.surahNumber, script: _script);
    if (!mounted) return;

    setState(() {
      _content = loaded;
      _isLoading = false;
    });

    final targetAyah = widget.initialAyah ?? 1;
    final ayahObj = loaded.ayahs.isNotEmpty
        ? loaded.ayahs.firstWhere(
            (a) => a.ayah == targetAyah,
            orElse: () => loaded.ayahs.first,
          )
        : null;

    await ref
        .read(quranLastReadProvider.notifier)
        .save(
          QuranReadingPosition(
            surah: loaded.meta.number,
            ayah: ayahObj?.ayah ?? 1,
            script: _script,
            page: ayahObj?.page ?? loaded.meta.startPageFor(_script),
            hizb: ayahObj?.hizb ?? loaded.meta.hizbStart,
          ),
        );

    if (widget.initialAyah != null && !_didInitialScroll) {
      _didInitialScroll = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToAyah(widget.initialAyah!);
      });
    }
  }

  void _scrollToAyah(int ayahNumber) {
    final key = _ayahKeys[ayahNumber];
    final targetContext = key?.currentContext;
    if (targetContext != null) {
      Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        alignment: 0.1,
      );
    }
  }

  void _switchScript(QuranScript next) {
    if (next == _script) return;
    _didInitialScroll = false;
    _ayahKeys.clear();
    setState(() => _script = next);
    _loadSurah();
  }

  TextStyle _arabicStyle(double fontSize, Color color, {double height = 1.95}) {
    return _script == QuranScript.hafs
        ? AppTheme.uthmanicHafs(
            fontSize: fontSize,
            height: height,
            color: color,
          )
        : AppTheme.uthmanicWarsh(
            fontSize: fontSize,
            height: height,
            color: color,
          );
  }

  Future<void> _showJumpToAyahDialog(QuranSurahContent content) async {
    final l10n = AppLocalizations.of(context);
    final maxAyah = content.ayahs.length;
    if (maxAyah == 0) return;

    final controller = TextEditingController();
    final target = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.quranJumpToAyah),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: InputDecoration(hintText: '1 – $maxAyah'),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () {
              final numVal = int.tryParse(controller.text.trim());
              if (numVal != null && numVal >= 1 && numVal <= maxAyah) {
                Navigator.of(dialogContext).pop(numVal);
              }
            },
            child: Text(l10n.commonDone),
          ),
        ],
      ),
    );
    controller.dispose();
    if (target != null) {
      _scrollToAyah(target);
      await ref
          .read(quranLastReadProvider.notifier)
          .save(
            QuranReadingPosition(
              surah: content.meta.number,
              ayah: target,
              script: _script,
              page: content.ayahs[target - 1].page,
              hizb: content.ayahs[target - 1].hizb,
            ),
          );
    }
  }

  Future<void> _showAyahActionsSheet(
    QuranSurahContent content,
    QuranAyah ayah,
    bool isBookmarked,
    String? existingNote,
  ) async {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final label = '${content.meta.transliteration} ${ayah.surah}:${ayah.ayah}';

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '$label • ${_script.shortLabel}',
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              ListTile(
                leading: Icon(
                  isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_outline_rounded,
                ),
                title: Text(l10n.commonBookmark),
                onTap: () async {
                  Navigator.of(sheetContext).pop();
                  await _toggleBookmark(content, ayah);
                },
              ),
              ListTile(
                leading: const Icon(Icons.edit_note_rounded),
                title: Text(
                  (existingNote != null && existingNote.isNotEmpty)
                      ? l10n.quranEditNote
                      : l10n.quranAddNote,
                ),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _editAyahNote(content, ayah, existingNote);
                },
              ),
              ListTile(
                leading: const Icon(Icons.content_copy_rounded),
                title: Text(l10n.commonCopy),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _copyAyah(content, ayah);
                },
              ),
              ListTile(
                leading: const Icon(Icons.share_outlined),
                title: Text(l10n.commonShare),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _shareAyah(content, ayah);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _toggleBookmark(QuranSurahContent content, QuranAyah ayah) async {
    final l10n = AppLocalizations.of(context);
    final label = '${content.meta.transliteration} ${ayah.surah}:${ayah.ayah}';
    final saved = await ref
        .read(quranRepositoryProvider)
        .toggleBookmark(
          script: _script,
          surah: ayah.surah,
          ayah: ayah.ayah,
          label: label,
        );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(saved ? l10n.homeBookmarked : l10n.homeBookmarkRemoved),
        ),
      );
    }
  }

  Future<void> _editAyahNote(
    QuranSurahContent content,
    QuranAyah ayah,
    String? initialNote,
  ) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(text: initialNote ?? '');
    final savedNote = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          '${content.meta.transliteration} ${ayah.surah}:${ayah.ayah}',
        ),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: InputDecoration(hintText: l10n.quranNoteHint),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
    controller.dispose();

    if (savedNote != null) {
      await ref
          .read(quranRepositoryProvider)
          .saveBookmarkNote(
            script: _script,
            surah: ayah.surah,
            ayah: ayah.ayah,
            label: '${content.meta.transliteration} ${ayah.surah}:${ayah.ayah}',
            note: savedNote,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.quranNoteSaved)),
        );
      }
    }
  }

  void _copyAyah(QuranSurahContent content, QuranAyah ayah) {
    final l10n = AppLocalizations.of(context);
    final prefs = ref.read(quranReaderPreferencesProvider);
    final buffer = StringBuffer(ayah.text);
    if (prefs.translationMode.showFr && ayah.translationFr != null) {
      buffer.write('\n\n${ayah.translationFr}');
    }
    if (prefs.translationMode.showEn && ayah.translationEn != null) {
      buffer.write('\n\n${ayah.translationEn}');
    }
    buffer.write(
      '\n— ${content.meta.transliteration} ${ayah.surah}:${ayah.ayah} (${_script.shortLabel})',
    );
    Clipboard.setData(ClipboardData(text: buffer.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.quranCopiedAyah)),
    );
  }

  void _shareAyah(QuranSurahContent content, QuranAyah ayah) {
    final prefs = ref.read(quranReaderPreferencesProvider);
    final buffer = StringBuffer(ayah.text);
    if (prefs.translationMode.showFr && ayah.translationFr != null) {
      buffer.write('\n\n${ayah.translationFr}');
    }
    if (prefs.translationMode.showEn && ayah.translationEn != null) {
      buffer.write('\n\n${ayah.translationEn}');
    }
    buffer.write(
      '\n— ${content.meta.transliteration} ${ayah.surah}:${ayah.ayah} (${_script.shortLabel})',
    );
    SharePlus.instance.share(ShareParams(text: buffer.toString()));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final prefs = ref.watch(quranReaderPreferencesProvider);
    final bookmarks =
        ref.watch(quranBookmarksProvider).value ?? const <QuranBookmarkItem>[];
    final bookmarkByKey = <String, QuranBookmarkItem>{
      for (final bm in bookmarks) bm.refKey: bm,
    };

    final content = _content;
    final meta = content?.meta;
    final revLabel = (meta?.isMakki ?? true)
        ? l10n.quranMakki
        : l10n.quranMadani;

    return Scaffold(
      backgroundColor: context.appColors.readingPaper,
      appBar: AppBar(
        backgroundColor: context.appColors.readingPaper,
        title: meta == null
            ? Text(l10n.navQuran)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          meta.transliteration,
                          style: theme.textTheme.titleMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        meta.nameAr,
                        style: AppTheme.arabicUi(
                          fontSize: 14,
                          color: colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '${l10n.quranPageLabel(meta.startPageFor(_script))} • $revLabel',
                    style: AppTheme.tabular(theme.textTheme.labelSmall!),
                  ),
                ],
              ),
        actions: <Widget>[
          // Quick Script Pill
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
            child: ActionChip(
              label: Text(
                _script.shortLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
              backgroundColor: colorScheme.primaryContainer,
              side: BorderSide.none,
              visualDensity: VisualDensity.compact,
              onPressed: () => _switchScript(
                _script == QuranScript.warsh
                    ? QuranScript.hafs
                    : QuranScript.warsh,
              ),
            ),
          ),
          if (content != null && content.ayahs.isNotEmpty)
            IconButton(
              tooltip: l10n.quranJumpToAyah,
              onPressed: () => _showJumpToAyahDialog(content),
              icon: const Icon(Icons.pin_outlined, size: 20),
            ),
          IconButton(
            tooltip: l10n.quranReadingSettings,
            onPressed: () => showQuranSettingsSheet(
              context,
              activeScript: _script,
              onScriptChanged: _switchScript,
            ),
            icon: const Icon(Icons.tune_rounded, size: 20),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: colorScheme.outlineVariant),
        ),
      ),
      body: SafeArea(
        child: _isLoading || content == null
            ? const Center(child: CircularProgressIndicator())
            : content.isFullPackRequired
            ? _PackRequiredView(script: _script)
            : ListView(
                controller: _scrollController,
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.xl,
                  AppSpacing.lg,
                  AppSpacing.xl,
                  AppSpacing.xxl,
                ),
                children: <Widget>[
                  if (content.showBismillahHeader) ...<Widget>[
                    Container(
                      padding: const EdgeInsetsDirectional.only(
                        bottom: AppSpacing.md,
                      ),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: colorScheme.outlineVariant),
                        ),
                      ),
                      child: Directionality(
                        textDirection: TextDirection.rtl,
                        child: Text(
                          'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                          textAlign: TextAlign.center,
                          style: _arabicStyle(
                            prefs.arabicFontSize,
                            colorScheme.primary,
                            height: 1.7,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],

                  // Verse-by-Verse or Continuous Mushaf Mode
                  if (prefs.readingMode == QuranReadingMode.mushaf)
                    _buildMushafView(content, prefs, bookmarkByKey)
                  else
                    _buildVerseByVerseView(content, prefs, bookmarkByKey),

                  const SizedBox(height: AppSpacing.xl),
                  _SurahNavigationFooter(
                    surahNumber: content.meta.number,
                    script: _script,
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildVerseByVerseView(
    QuranSurahContent content,
    QuranReaderPreferences prefs,
    Map<String, QuranBookmarkItem> bookmarkByKey,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    return Column(
      children: List<Widget>.generate(content.ayahs.length, (index) {
        final ayah = content.ayahs[index];
        final key = _ayahKeys.putIfAbsent(ayah.ayah, GlobalKey.new);
        final refKey = ayah.bookmarkRefKey(_script);
        final bm = bookmarkByKey[refKey];
        final isBookmarked = bm != null;

        return Column(
          key: key,
          children: <Widget>[
            if (index > 0) const Divider(height: 1),
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                vertical: AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: SizedBox(
                      width: double.infinity,
                      child: RichText(
                        textAlign: TextAlign.right,
                        text: TextSpan(
                          style: _arabicStyle(
                            prefs.arabicFontSize,
                            colorScheme.onSurface,
                          ),
                          children: <InlineSpan>[
                            TextSpan(text: '${ayah.text} '),
                            TextSpan(
                              text: '﴿${_toArabicIndic(ayah.ayah)}﴾',
                              style: _arabicStyle(
                                (prefs.arabicFontSize - 2).clamp(16, 32),
                                colorScheme.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (prefs.translationMode.showFr &&
                      ayah.translationFr != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      ayah.translationFr!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  if (prefs.translationMode.showEn &&
                      ayah.translationEn != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      ayah.translationEn!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        '${ayah.surah}:${ayah.ayah}',
                        style: AppTheme.tabular(theme.textTheme.labelSmall!),
                      ),
                      Row(
                        children: <Widget>[
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: l10n.commonBookmark,
                            onPressed: () => _toggleBookmark(content, ayah),
                            icon: Icon(
                              isBookmarked
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_outline_rounded,
                              size: 18,
                              color: isBookmarked
                                  ? colorScheme.secondary
                                  : colorScheme.onSurfaceVariant,
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: l10n.commonCopy,
                            onPressed: () => _copyAyah(content, ayah),
                            icon: Icon(
                              Icons.content_copy_rounded,
                              size: 18,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: l10n.quranAddNote,
                            onPressed: () =>
                                _editAyahNote(content, ayah, bm?.note),
                            icon: Icon(
                              Icons.edit_note_rounded,
                              size: 18,
                              color: (bm?.note != null && bm!.note!.isNotEmpty)
                                  ? colorScheme.primary
                                  : colorScheme.onSurfaceVariant,
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: l10n.commonShare,
                            onPressed: () => _shareAyah(content, ayah),
                            icon: Icon(
                              Icons.share_outlined,
                              size: 18,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildMushafView(
    QuranSurahContent content,
    QuranReaderPreferences prefs,
    Map<String, QuranBookmarkItem> bookmarkByKey,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final spans = <InlineSpan>[];

    for (final ayah in content.ayahs) {
      final refKey = ayah.bookmarkRefKey(_script);
      final bm = bookmarkByKey[refKey];
      final isBookmarked = bm != null;

      spans.add(
        TextSpan(
          text: '${ayah.text} ',
          recognizer: TapGestureRecognizer()
            ..onTap = () => _showAyahActionsSheet(
              content,
              ayah,
              isBookmarked,
              bm?.note,
            ),
        ),
      );
      spans.add(
        TextSpan(
          text: '﴿${_toArabicIndic(ayah.ayah)}﴾ ',
          style: _arabicStyle(
            (prefs.arabicFontSize - 2).clamp(16, 32),
            isBookmarked ? colorScheme.primary : colorScheme.secondary,
            height: 2.05,
          ),
          recognizer: TapGestureRecognizer()
            ..onTap = () => _showAyahActionsSheet(
              content,
              ayah,
              isBookmarked,
              bm?.note,
            ),
        ),
      );
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: RichText(
        textAlign: TextAlign.justify,
        text: TextSpan(
          style: _arabicStyle(
            prefs.arabicFontSize,
            colorScheme.onSurface,
            height: 2.05,
          ),
          children: spans,
        ),
      ),
    );
  }

  String _toArabicIndic(int number) {
    const digits = <String>['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return number
        .toString()
        .split('')
        .map((ch) => digits[int.tryParse(ch) ?? 0])
        .join();
  }
}

class _PackRequiredView extends StatelessWidget {
  const _PackRequiredView({required this.script});

  final QuranScript script;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.xxl),
        child: Card(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.download_for_offline_outlined,
                    size: 26,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  l10n.quranPackRequiredTitle,
                  style: theme.textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.quranPackRequiredBody(script.displayLabel),
                  style: theme.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton.icon(
                  onPressed: () => context.push(AppRoutes.packManager),
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: Text(l10n.quranOpenPackManager),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SurahNavigationFooter extends StatelessWidget {
  const _SurahNavigationFooter({
    required this.surahNumber,
    required this.script,
  });

  final int surahNumber;
  final QuranScript script;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: <Widget>[
        Expanded(
          child: OutlinedButton.icon(
            onPressed: surahNumber > 1
                ? () => context.pushReplacement(
                    AppRoutes.quranReaderPath(
                      surahNumber - 1,
                      script: script.dbValue,
                    ),
                  )
                : null,
            icon: const Icon(Icons.arrow_back_rounded, size: 18),
            label: Text(l10n.quranPreviousSurah),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: surahNumber < 114
                ? () => context.pushReplacement(
                    AppRoutes.quranReaderPath(
                      surahNumber + 1,
                      script: script.dbValue,
                    ),
                  )
                : null,
            icon: const Icon(Icons.arrow_forward_rounded, size: 18),
            label: Text(l10n.quranNextSurah),
          ),
        ),
      ],
    );
  }
}
