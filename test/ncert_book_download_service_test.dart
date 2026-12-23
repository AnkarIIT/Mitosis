import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:neet_mitos/core/services/ncert_book_download_service_io.dart';

const _fakePdf = '%PDF-1.6 fake test book contents';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('ncert_test_');
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async => tempDir.path);
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          null,
        );
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  NcertBookDownloader serviceWith(MockClient client) =>
      createIoNcertBookDownloader(client: client);

  test('downloads, caches, lists and deletes a book', () async {
    final service = serviceWith(
      MockClient.streaming(
        (req, body) async => http.StreamedResponse(
          Stream.value(_fakePdf.codeUnits),
          200,
          contentLength: _fakePdf.length,
        ),
      ),
    );

    // testbook.pdf is not in the checksum manifest → no hash gate.
    final result = await service.download('assets/ncert_books/x/testbook.pdf');
    expect(result.success, isTrue);
    expect(result.filePath, contains('testbook.pdf'));

    final cached = await service.localFilePath(
      'assets/ncert_books/x/testbook.pdf',
    );
    expect(cached, result.filePath);

    final books = await service.listDownloadedPdfs();
    expect(books, hasLength(1));
    expect(books.single.fileName, 'testbook.pdf');
    expect(books.single.size, _fakePdf.length);

    expect(await service.delete('testbook.pdf'), isTrue);
    expect(await service.listDownloadedPdfs(), isEmpty);
  });

  test('retries a failing source before succeeding', () async {
    var calls = 0;
    final service = serviceWith(
      MockClient.streaming((req, body) async {
        calls++;
        if (calls == 1) {
          return http.StreamedResponse(Stream.value(const []), 500);
        }
        return http.StreamedResponse(
          Stream.value(_fakePdf.codeUnits),
          200,
          contentLength: _fakePdf.length,
        );
      }),
    );

    final result = await service.download('assets/ncert_books/x/testbook.pdf');
    expect(result.success, isTrue);
    expect(calls, 2);
  });

  test('rejects a book whose checksum differs from the manifest', () async {
    final service = serviceWith(
      MockClient.streaming(
        (req, body) async => http.StreamedResponse(
          Stream.value(_fakePdf.codeUnits),
          200,
          contentLength: _fakePdf.length,
        ),
      ),
    );

    // kebo101.pdf is in the manifest with the real NCERT hash; fake bytes
    // must be rejected and nothing cached.
    final result = await service.download(
      'assets/ncert_books/biology/Biology_Class_11/kebo101.pdf',
    );
    expect(result.success, isFalse);
    expect(result.error, contains('Checksum mismatch'));
    expect(await service.localFilePath('x/kebo101.pdf'), isNull);
  });

  test('rejects non-PDF responses', () async {
    final service = serviceWith(
      MockClient.streaming(
        (req, body) async => http.StreamedResponse(
          Stream.value('<html>not a pdf</html>'.codeUnits),
          200,
        ),
      ),
    );

    final result = await service.download('assets/ncert_books/x/testbook.pdf');
    expect(result.success, isFalse);
    expect(await service.listDownloadedPdfs(), isEmpty);
  });
}
