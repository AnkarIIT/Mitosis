import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drift/drift.dart' show Value;
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../../core/models/question_model.dart';
import '../../core/providers/providers.dart';
import '../../core/services/ncert_book_catalog.dart';
import '../../core/services/ncert_book_download_service.dart';
import '../../core/services/pdf_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/database/drift_database.dart' show ResourceProgressCompanion;
import '../../core/providers/current_user_provider.dart';
import 'paragraph_question_pool.dart';

class NcertPdfScreen extends ConsumerStatefulWidget {
  final String entryId;

  /// Explicit landing page (PDF page number, 1-based). Takes priority over
  /// saved progress — used when jumping in from a grounded-chat citation so
  /// the student lands on the cited page, not where they last left off.
  final int? initialPage;

  const NcertPdfScreen({super.key, required this.entryId, this.initialPage});

  @override
  ConsumerState<NcertPdfScreen> createState() => _NcertPdfScreenState();
}

class _NcertPdfScreenState extends ConsumerState<NcertPdfScreen> {
  final PdfViewerController _controller = PdfViewerController();
  final Map<String, int> _chapterPageCache = {};
  late final List<NcertBookEntry> _bookChapters;

  bool _loaded = false;
  int _currentPage = 1;
  String? _scanningChapter;
  int? _savedPage;

  // Books are no longer bundled (384 MB); they download once from NCERT and
  // are then read from local storage. Null path + not resolving = not
  // downloaded yet, so the body shows the download prompt.
  final NcertBookDownloadService _downloadService = NcertBookDownloadService();
  String? _localPdfPath;
  bool _resolvingPdf = true;
  bool _downloadingBook = false;
  String? _bookError;
  int _downloadReceived = 0;
  int _downloadTotal = -1;

  NcertBookEntry? get _resolvedEntry {
    final entry = NcertBookCatalog.entryByChapterKey(widget.entryId);
    if (entry != null) return entry;
    return NcertBookCatalog.allEntries
        .where((e) => e.assetPath == widget.entryId)
        .firstOrNull;
  }

  NcertBookEntry get _entry => _resolvedEntry!;

  @override
  void initState() {
    super.initState();
    _bookChapters = NcertBookCatalog.chaptersOfBook(_entry);
    _restoreProgress();
    _resolvePdf();
  }

  Future<void> _resolvePdf() async {
    final path = await _downloadService.localFilePath(_entry.assetPath);
    if (!mounted) return;
    setState(() {
      _localPdfPath = path;
      _resolvingPdf = false;
    });
  }

  Future<void> _downloadBook() async {
    setState(() {
      _downloadingBook = true;
      _bookError = null;
      _downloadReceived = 0;
      _downloadTotal = -1;
    });
    final result = await _downloadService.download(
      _entry.assetPath,
      onProgress: (received, total) {
        if (!mounted) return;
        setState(() {
          _downloadReceived = received;
          _downloadTotal = total;
        });
      },
    );
    if (!mounted) return;
    setState(() {
      _downloadingBook = false;
      _localPdfPath = result.filePath;
      _bookError = result.error;
    });
  }

  Future<void> _restoreProgress() async {
    // An explicit citation jump outranks reading progress.
    if (widget.initialPage != null) {
      setState(() => _savedPage = widget.initialPage);
      if (_loaded) _controller.jumpToPage(widget.initialPage!);
      return;
    }
    final userId = ref.read(currentLocalUserIdProvider);
    if (userId == null) return;
    final progress = await ref
        .read(databaseProvider)
        .getResourceProgressFor(_entry.assetPath, userId: userId);
    if (!mounted || progress?.lastPage == null) return;
    final lastPage = progress!.lastPage!;
    setState(() => _savedPage = lastPage);
    if (_loaded) _controller.jumpToPage(lastPage);
  }

  Future<void> _savePage(int page) async {
    final userId = ref.read(currentLocalUserIdProvider);
    if (userId == null) return;
    final existing = await ref
        .read(databaseProvider)
        .getResourceProgressFor(_entry.assetPath, userId: userId);
    await ref
        .read(databaseProvider)
        .upsertResourceProgress(
          ResourceProgressCompanion.insert(
            userId: userId,
            resourceId: _entry.assetPath,
            chapterId: Value(_chapterIdForEntry()),
            lastPage: Value(page),
            progressPercent: Value(0),
            isBookmarked: Value(existing?.isBookmarked ?? false),
            lastOpenedAt: Value(DateTime.now()),
          ),
        );
  }

  String? _chapterIdForEntry() {
    for (final subject in ref.read(subjectsProvider)) {
      for (final chapter in subject.chapters) {
        if (NcertBookCatalog.entryFor(chapter)?.assetPath == _entry.assetPath) {
          return chapter.id;
        }
      }
    }
    return null;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<Question> _questionsForChapter(List<Question> all) {
    // Find questions matching this chapter's topics
    return all.where((q) => q.chapter == _entry.chapterTitle).toList();
  }

  void _openQuestionPool(List<Question> questions) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ParagraphQuestionPoolSheet(
        chapterQuestions: questions,
        pageNumber: _currentPage,
        assetPath: _entry.assetPath,
      ),
    );
  }

  Widget _buildPdfBody() {
    if (_resolvingPdf) {
      return const Center(child: CircularProgressIndicator());
    }

    final viewerParams = (
      controller: _controller,
      onDocumentLoaded: (details) {
        setState(() {
          _loaded = true;
          _currentPage = _savedPage ?? 1;
        });
        if (_savedPage != null) {
          _controller.jumpToPage(_savedPage!);
        }
      },
      onPageChanged: (details) {
        setState(() => _currentPage = details.newPageNumber);
        _savePage(details.newPageNumber);
      },
    );

    // Downloaded book on disk (native), streamed book on web, otherwise
    // offer the one-time download.
    if (_localPdfPath != null) {
      return SfPdfViewer.file(
        File(_localPdfPath!),
        controller: viewerParams.controller,
        canShowScrollHead: true,
        canShowScrollStatus: true,
        canShowPaginationDialog: true,
        onDocumentLoaded: viewerParams.onDocumentLoaded,
        onPageChanged: viewerParams.onPageChanged,
      );
    }
    if (kIsWeb) {
      return SfPdfViewer.network(
        NcertBookDownloadService.downloadUrlsFor(_entry.assetPath).first,
        controller: viewerParams.controller,
        canShowScrollHead: true,
        canShowScrollStatus: true,
        canShowPaginationDialog: true,
        onDocumentLoaded: viewerParams.onDocumentLoaded,
        onPageChanged: viewerParams.onPageChanged,
      );
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_download_outlined, size: 48),
            const SizedBox(height: 16),
            Text(
              'Download “${_entry.bookName}” to read offline.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Books download once from NCERT (needs internet), then stay on this device.',
              textAlign: TextAlign.center,
            ),
            if (_bookError != null) ...[
              const SizedBox(height: 12),
              Text(
                _bookError!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            ],
            const SizedBox(height: 20),
            if (_downloadingBook) ...[
              SizedBox(
                width: 260,
                child: LinearProgressIndicator(
                  value: _downloadTotal > 0
                      ? (_downloadReceived / _downloadTotal).clamp(0.0, 1.0)
                      : null,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _downloadTotal > 0
                    ? '${(_downloadReceived / 1024).round()} KB of ${(_downloadTotal / 1024).round()} KB'
                    : 'Downloading…',
              ),
              const SizedBox(height: 16),
            ],
            FilledButton.icon(
              onPressed: _downloadingBook ? null : _downloadBook,
              icon: _downloadingBook
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.download),
              label: Text(_downloadingBook ? 'Downloading…' : 'Download book'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _jumpToChapterStart() async {
    if (!_loaded) return;
    final cached = _chapterPageCache[_entry.assetPath];
    if (cached != null) {
      _controller.jumpToPage(cached + 1);
      return;
    }
    setState(() => _scanningChapter = _entry.chapterTitle);
    final page = await PdfService.findChapterStartPage(
      _entry.assetPath,
      _entry.chapterTitle,
    );
    if (!mounted) return;
    setState(() => _scanningChapter = null);
    if (page != null) {
      _chapterPageCache[_entry.assetPath] = page;
      _controller.jumpToPage(page + 1);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not find the chapter start automatically.'),
        ),
      );
    }
  }

  void _openChapter(NcertBookEntry entry) {
    if (entry.assetPath == _entry.assetPath) {
      context.pop();
      _jumpToChapterStart();
      return;
    }
    context.go('/pdf?entryId=${Uri.encodeComponent(entry.assetPath)}');
  }

  @override
  Widget build(BuildContext context) {
    if (_resolvedEntry == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Resource unavailable')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'This NCERT resource is not available. Return to the resource '
              'library and choose another chapter.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
    final allQuestions = ref.watch(allQuestionsProvider).valueOrNull ?? [];
    final chapterQuestions = _questionsForChapter(allQuestions);

    return Scaffold(
      backgroundColor: AdaptiveColors.surfaceWarm(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _entry.chapterTitle,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AdaptiveColors.textPrimary(context),
              ),
            ),
            Text(
              '${_entry.subject} • ${_entry.classLevel} • '
              'Chapter ${_entry.chapterNumber}',
              style: TextStyle(
                fontSize: 11,
                color: AdaptiveColors.textSecondary(context),
              ),
            ),
          ],
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.format_list_bulleted),
            tooltip: 'Chapters',
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ],
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(
                  _entry.bookName,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AdaptiveColors.textPrimary(context),
                  ),
                ),
              ),
              const Divider(),
              Expanded(
                child: ListView.builder(
                  itemCount: _bookChapters.length,
                  itemBuilder: (context, index) {
                    final entry = _bookChapters[index];
                    final isCurrent = entry.assetPath == _entry.assetPath;
                    final isActiveChapter = isCurrent && _loaded;
                    return ListTile(
                      dense: true,
                      leading: CircleAvatar(
                        radius: 14,
                        backgroundColor: isCurrent
                            ? AppColors.primary.withValues(alpha: 0.15)
                            : AdaptiveColors.outlineVariant(context),
                        child: Text(
                          '${entry.chapterNumber}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isCurrent
                                ? AppColors.primary
                                : AdaptiveColors.textSecondary(context),
                          ),
                        ),
                      ),
                      title: Text(
                        entry.chapterTitle,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isCurrent
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: isCurrent
                              ? AppColors.primary
                              : AdaptiveColors.textPrimary(context),
                        ),
                      ),
                      trailing: isActiveChapter
                          ? Text(
                              _scanningChapter != null
                                  ? 'Scanning…'
                                  : 'Page $_currentPage',
                              style: TextStyle(
                                fontSize: 11,
                                color: AdaptiveColors.textSecondary(context),
                              ),
                            )
                          : Icon(
                              Icons.chevron_right,
                              size: 18,
                              color: AdaptiveColors.textSecondary(context),
                            ),
                      onTap: () => _openChapter(entry),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(child: _buildPdfBody()),
          if (chapterQuestions.isNotEmpty)
            Container(
              color: AdaptiveColors.surface(context),
              padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    const Icon(Icons.menu_book, color: AppColors.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'NCERT-linked questions',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AdaptiveColors.textPrimary(context),
                            ),
                          ),
                          Text(
                            'Page $_currentPage • ${chapterQuestions.length} available',
                            style: TextStyle(
                              fontSize: 11,
                              color: AdaptiveColors.textSecondary(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () => _openQuestionPool(chapterQuestions),
                      icon: const Icon(Icons.quiz, size: 18),
                      label: const Text('View'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
