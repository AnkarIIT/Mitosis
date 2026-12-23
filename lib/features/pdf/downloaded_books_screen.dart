import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/providers.dart';
import '../../core/services/ncert_book_catalog.dart';
import '../../core/services/ncert_book_download_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

/// Manage NCERT books downloaded for offline reading: sizes, re-download,
/// delete.
class DownloadedBooksScreen extends ConsumerStatefulWidget {
  const DownloadedBooksScreen({super.key});

  @override
  ConsumerState<DownloadedBooksScreen> createState() =>
      _DownloadedBooksScreenState();
}

class _DownloadedBooksScreenState extends ConsumerState<DownloadedBooksScreen> {
  late Future<List<NcertPdfFileInfo>> _booksFuture;

  @override
  void initState() {
    super.initState();
    _booksFuture = ref
        .read(ncertBookDownloadServiceProvider)
        .listDownloadedPdfs();
  }

  void _refresh() {
    setState(() {
      _booksFuture = ref
          .read(ncertBookDownloadServiceProvider)
          .listDownloadedPdfs();
    });
  }

  NcertBookEntry? _entryFor(NcertPdfFileInfo info) {
    for (final entry in NcertBookCatalog.allEntries) {
      if (NcertBookDownloadService.fileNameFor(entry.assetPath) ==
          info.fileName.toLowerCase()) {
        return entry;
      }
    }
    return null;
  }

  Future<void> _open(NcertPdfFileInfo info) async {
    final entry = _entryFor(info);
    if (entry == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This book is not in the catalog.')),
      );
      return;
    }
    context.push('/pdf?entryId=${Uri.encodeComponent(entry.assetPath)}');
  }

  Future<void> _redownload(NcertPdfFileInfo info) async {
    final entry = _entryFor(info);
    if (entry == null) return;
    final service = ref.read(ncertBookDownloadServiceProvider);
    final result = await service.download(entry.assetPath);
    if (!mounted) return;
    _refresh();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.success
              ? 'Book refreshed.'
              : 'Re-download failed: ${result.error ?? 'unknown error'}',
        ),
      ),
    );
  }

  Future<void> _delete(NcertPdfFileInfo info) async {
    final service = ref.read(ncertBookDownloadServiceProvider);
    await service.delete(info.fileName);
    if (!mounted) return;
    _refresh();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Book deleted.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Downloaded Books')),
      body: FutureBuilder<List<NcertPdfFileInfo>>(
        future: _booksFuture,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final books = snap.data ?? const <NcertPdfFileInfo>[];
          if (books.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.library_books_outlined,
                      size: 56,
                      color: AdaptiveColors.textSecondary(context),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No books downloaded yet.',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Open any chapter from the library — it downloads once '
                      'from NCERT, then stays on this device for offline reading.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AdaptiveColors.textSecondary(context),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final totalBytes = books.fold<int>(0, (sum, b) => sum + b.size);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _stat(context, 'Books', '${books.length}'),
                      _stat(context, 'Stored', _humanSize(totalBytes)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              for (final book in books) ...[
                Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    leading: const Icon(
                      Icons.picture_as_pdf,
                      color: AppColors.primary,
                    ),
                    title: Text(
                      _entryFor(book)?.chapterTitle ?? book.fileName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '${_entryFor(book)?.subject ?? 'NCERT'} • '
                      '${_humanSize(book.size)} • ${_fmtDate(book.modified)}',
                    ),
                    trailing: PopupMenuButton<String>(
                      tooltip: 'Book actions',
                      onSelected: (value) {
                        switch (value) {
                          case 'open':
                            _open(book);
                          case 'refresh':
                            _redownload(book);
                          case 'delete':
                            _delete(book);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'open', child: Text('Open')),
                        PopupMenuItem(
                          value: 'refresh',
                          child: Text('Re-download'),
                        ),
                        PopupMenuItem(value: 'delete', child: Text('Delete')),
                      ],
                    ),
                    onTap: () => _open(book),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _stat(BuildContext context, String label, String value) {
    return Column(
      children: [
        Text(value, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: AdaptiveColors.textSecondary(context),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  static String _humanSize(int bytes) {
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
  }

  static String _fmtDate(DateTime d) => '${d.day}/${d.month}/${d.year}';
}
