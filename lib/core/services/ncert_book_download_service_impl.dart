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

/// Fallback for targets with neither `dart:io` nor `dart:js_interop`.
NcertBookDownloader createNcertBookDownloader() => _StubNcertBookDownloader();

class _StubNcertBookDownloader implements NcertBookDownloader {
  @override
  Future<String?> localFilePath(String assetPath) async => null;

  @override
  Future<NcertDownloadResult> download(
    String assetPath, {
    void Function(int received, int total)? onProgress,
  }) async => const NcertDownloadResult(
    success: false,
    error: 'Book downloads are not supported on this platform.',
  );

  @override
  Future<List<NcertPdfFileInfo>> listDownloadedPdfs() async => const [];

  @override
  Future<bool> delete(String fileName) async => false;
}
