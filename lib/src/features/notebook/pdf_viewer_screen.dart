// lib/src/features/notebook/pdf_viewer_screen.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:neet_mitos/src/data/app_database.dart';

class PdfViewerScreen extends ConsumerStatefulWidget {
  final String sourceId;
  final int initialPage;
  final String fileName;

  const PdfViewerScreen({
    super.key,
    required this.sourceId,
    required this.initialPage,
    required this.fileName,
  });

  @override
  ConsumerState<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends ConsumerState<PdfViewerScreen> {
  PdfDocumentRef? _documentRef;
  PdfViewerController? _controller;
  int _currentPage = 1;
  int _pageCount = 0;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage;
    _loadDocument();
  }

  Future<void> _loadDocument() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final db = ref.read(appDatabaseProvider);
      final source = await (db.select(
        db.sources,
      )..where((s) => s.id.equals(widget.sourceId))).getSingleOrNull();

      if (source == null) {
        throw Exception('Source not found');
      }

      final file = File(source.filePath);
      if (!await file.exists()) {
        throw Exception('PDF file not found at ${source.filePath}');
      }

      _documentRef = PdfDocumentRefFile(file.path, useProgressiveLoading: true);

      // Get page count by resolving the document
      final listenable = _documentRef!.resolveListenable();
      await listenable.load();
      final document = listenable.document;
      if (document == null) {
        throw Exception('Failed to load PDF document');
      }
      _pageCount = document.pages.length;

      // Clamp initial page
      _currentPage = widget.initialPage.clamp(1, _pageCount);

      _controller = PdfViewerController();

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.fileName, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (!_isLoading && _error == null)
            PopupMenuButton<int>(
              onSelected: _goToPage,
              itemBuilder: (context) => [
                for (int i = 1; i <= _pageCount; i++)
                  PopupMenuItem<int>(
                    value: i,
                    child: Text('Page $i${i == _currentPage ? ' (current)' : ''}'),
                  ),
              ],
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Center(
                  child: Text(
                    '$_currentPage / $_pageCount',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: _isLoading || _error != null ? null : _buildBottomNav(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [CircularProgressIndicator(), SizedBox(height: 16), Text('Loading PDF...')],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Failed to load PDF', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                _error!,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
                onPressed: _loadDocument,
              ),
            ],
          ),
        ),
      );
    }

    if (_documentRef == null) {
      return const Center(child: Text('PDF not loaded'));
    }

    return PdfViewer(
      _documentRef!,
      controller: _controller,
      initialPageNumber: _currentPage,
      params: PdfViewerParams(
        onPageChanged: (pageNumber) {
          if (pageNumber != null) {
            setState(() {
              _currentPage = pageNumber;
            });
          }
        },
        enableTextSelection: true,
      ),
    );
  }

  Widget _buildBottomNav() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            FilledButton.icon(
              icon: const Icon(Icons.first_page, size: 18),
              label: const Text('First'),
              onPressed: _currentPage > 1 ? () => _goToPage(1) : null,
            ),
            FilledButton.icon(
              icon: const Icon(Icons.chevron_left, size: 18),
              label: const Text('Prev'),
              onPressed: _currentPage > 1 ? () => _goToPage(_currentPage - 1) : null,
            ),
            Text(
              '$_currentPage / $_pageCount',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            FilledButton.icon(
              icon: const Icon(Icons.chevron_right, size: 18),
              label: const Text('Next'),
              onPressed: _currentPage < _pageCount ? () => _goToPage(_currentPage + 1) : null,
            ),
            FilledButton.icon(
              icon: const Icon(Icons.last_page, size: 18),
              label: const Text('Last'),
              onPressed: _currentPage < _pageCount ? () => _goToPage(_pageCount) : null,
            ),
          ],
        ),
      ),
    );
  }

  void _goToPage(int page) {
    if (page >= 1 && page <= _pageCount && _controller != null) {
      _controller!.goToPage(pageNumber: page);
    }
  }
}

/// Provider for opening PDF viewer
final pdfViewerOpenerProvider = Provider<PdfViewerOpener>((ref) {
  return PdfViewerOpener();
});

class PdfViewerOpener {
  Future<void> openAtPage({
    required BuildContext context,
    required String sourceId,
    required int page,
    required String fileName,
  }) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            PdfViewerScreen(sourceId: sourceId, initialPage: page, fileName: fileName),
      ),
    );
  }
}
