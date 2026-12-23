import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import 'ncert_book_download_service.dart';

abstract class NcertBookDownloader {
  Future<String?> localFilePath(String assetPath);
  Future<NcertDownloadResult> download(
    String assetPath, {
    void Function(int received, int total)? onProgress,
  });
  Future<List<NcertPdfFileInfo>> listDownloadedPdfs();
  Future<bool> delete(String fileName);
}

NcertBookDownloader createNcertBookDownloader() => _IoNcertBookDownloader();

/// Test seam: inject a mock HTTP client and fast retry delays.
NcertBookDownloader createIoNcertBookDownloader({
  http.Client? client,
  List<Duration> retryDelays = const [Duration(milliseconds: 1)],
}) => _IoNcertBookDownloader(client: client, retryDelays: retryDelays);

class _IoNcertBookDownloader implements NcertBookDownloader {
  _IoNcertBookDownloader({
    http.Client? client,
    this.retryDelays = const [
      Duration(seconds: 1),
      Duration(seconds: 2),
      Duration(seconds: 4),
    ],
  }) : _client = client ?? http.Client();

  final http.Client _client;

  /// Backoff between attempts (last entry repeats). Injectable for tests.
  final List<Duration> retryDelays;

  Future<Map<String, String>>? _checksumsFuture;

  Future<Directory> _pdfDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/ncert_books');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  /// filename → sha256 from the bundled manifest. Empty when unavailable;
  /// downloads still work, just without checksum verification.
  Future<Map<String, String>> _expectedChecksums() {
    return _checksumsFuture ??= () async {
      try {
        final raw = await rootBundle.loadString(
          'assets/ncert_books/checksums.json',
        );
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          return decoded.map((k, v) => MapEntry(k, v.toString()));
        }
      } catch (e) {
        debugPrint('NCERT checksum manifest unavailable: $e');
      }
      return const <String, String>{};
    }();
  }

  @override
  Future<String?> localFilePath(String assetPath) async {
    final dir = await _pdfDir();
    final file = File(
      '${dir.path}/${NcertBookDownloadService.fileNameFor(assetPath)}',
    );
    if (!await file.exists()) return null;
    // A pre-validation build may have saved a non-PDF body; treat as miss.
    final bytes = await file.readAsBytes();
    if (!_looksLikePdf(bytes)) {
      await file.delete();
      return null;
    }
    return file.path;
  }

  @override
  Future<NcertDownloadResult> download(
    String assetPath, {
    void Function(int received, int total)? onProgress,
  }) async {
    final cached = await localFilePath(assetPath);
    if (cached != null) {
      return NcertDownloadResult(success: true, filePath: cached);
    }

    final dir = await _pdfDir();
    final fileName = NcertBookDownloadService.fileNameFor(assetPath);
    final target = File('${dir.path}/$fileName');
    final expectedChecksums = await _expectedChecksums();
    Object? lastError;

    for (final url in NcertBookDownloadService.downloadUrlsFor(assetPath)) {
      for (var attempt = 0; attempt <= retryDelays.length; attempt++) {
        try {
          final bytes = await _downloadStreamed(url, onProgress);
          if (!_looksLikePdf(bytes)) {
            lastError = 'Source did not return a PDF: $url';
            break; // wrong source — try the next URL, don't retry same one
          }
          final expected = expectedChecksums[fileName];
          if (expected != null) {
            final actual = sha256.convert(bytes).toString();
            if (actual != expected) {
              lastError = 'Checksum mismatch for $fileName';
              debugPrint(
                'NCERT $fileName checksum mismatch: $actual != $expected',
              );
              break;
            }
          }
          await target.writeAsBytes(bytes);
          return NcertDownloadResult(success: true, filePath: target.path);
        } catch (e) {
          lastError = e;
          debugPrint('NCERT download attempt failed ($url, try $attempt): $e');
          if (attempt < retryDelays.length) {
            await Future.delayed(retryDelays[attempt]);
          }
        }
      }
    }
    return NcertDownloadResult(
      success: false,
      error: 'Could not download this book (needs internet). $lastError',
    );
  }

  Future<List<int>> _downloadStreamed(
    String url,
    void Function(int received, int total)? onProgress,
  ) async {
    final request = http.Request('GET', Uri.parse(url))
      ..headers['User-Agent'] = 'NEET-Mitos/1.0';
    final response = await _client
        .send(request)
        .timeout(const Duration(seconds: 60));
    if (response.statusCode != 200) {
      throw HttpException('HTTP ${response.statusCode}', uri: Uri.parse(url));
    }
    final total = response.contentLength ?? -1;
    final bytes = <int>[];
    await for (final chunk in response.stream.timeout(
      const Duration(seconds: 60),
    )) {
      bytes.addAll(chunk);
      onProgress?.call(bytes.length, total);
    }
    return bytes;
  }

  @override
  Future<List<NcertPdfFileInfo>> listDownloadedPdfs() async {
    final dir = await _pdfDir();
    final infos = <NcertPdfFileInfo>[];
    for (final entity in await dir.list().toList()) {
      if (entity is! File) continue;
      final name = entity.path.split('/').last;
      if (!name.toLowerCase().endsWith('.pdf')) continue;
      final bytes = await entity.readAsBytes();
      if (!_looksLikePdf(bytes)) continue;
      final stat = await entity.stat();
      infos.add(
        NcertPdfFileInfo(
          fileName: name,
          filePath: entity.path,
          size: stat.size,
          modified: stat.modified,
        ),
      );
    }
    infos.sort((a, b) => b.modified.compareTo(a.modified));
    return infos;
  }

  @override
  Future<bool> delete(String fileName) async {
    final dir = await _pdfDir();
    final file = File('${dir.path}/$fileName');
    if (!await file.exists()) return false;
    await file.delete();
    return true;
  }

  static bool _looksLikePdf(List<int> bytes) =>
      bytes.length >= 5 &&
      bytes[0] == 0x25 && // %
      bytes[1] == 0x50 && // P
      bytes[2] == 0x44 && // D
      bytes[3] == 0x46; // F
}
