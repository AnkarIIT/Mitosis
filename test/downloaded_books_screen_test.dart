import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neet_mitos/core/providers/service_providers.dart';
import 'package:neet_mitos/core/services/ncert_book_catalog.dart';
import 'package:neet_mitos/core/services/ncert_book_download_service.dart';
import 'package:neet_mitos/features/pdf/downloaded_books_screen.dart';

class _FakeDownloadService extends NcertBookDownloadService {
  _FakeDownloadService(this._books);

  final List<NcertPdfFileInfo> _books;

  @override
  Future<List<NcertPdfFileInfo>> listDownloadedPdfs() async => _books;
}

Widget _wrap(List<NcertPdfFileInfo> books) {
  return ProviderScope(
    overrides: [
      ncertBookDownloadServiceProvider.overrideWith(
        (ref) => _FakeDownloadService(books),
      ),
    ],
    child: const MaterialApp(home: DownloadedBooksScreen()),
  );
}

void main() {
  testWidgets('shows downloaded books with storage summary', (tester) async {
    final entry = NcertBookCatalog.allEntries.first;
    final books = [
      NcertPdfFileInfo(
        fileName: NcertBookDownloadService.fileNameFor(entry.assetPath),
        filePath:
            '/tmp/${NcertBookDownloadService.fileNameFor(entry.assetPath)}',
        size: 2263862,
        modified: DateTime(2026, 12, 1),
      ),
    ];

    await tester.pumpWidget(_wrap(books));
    await tester.pumpAndSettle();

    expect(find.text('Downloaded Books'), findsOneWidget);
    expect(find.text(entry.chapterTitle), findsOneWidget);
    expect(find.textContaining('2.2 MB'), findsWidgets);
    expect(find.text('Stored'), findsOneWidget);
  });

  testWidgets('shows empty state when nothing is downloaded', (tester) async {
    await tester.pumpWidget(_wrap(const []));
    await tester.pumpAndSettle();

    expect(find.text('No books downloaded yet.'), findsOneWidget);
  });
}
