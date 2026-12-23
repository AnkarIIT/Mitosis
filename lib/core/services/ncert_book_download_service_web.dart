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

NcertBookDownloader createNcertBookDownloader() => _WebNcertBookDownloader();

/// Web has no local file cache: the reader streams the book from NCERT
/// instead (see `downloadUrlsFor`).
class _WebNcertBookDownloader implements NcertBookDownloader {
  @override
  Future<String?> localFilePath(String assetPath) async => null;

  @override
  Future<NcertDownloadResult> download(
    String assetPath, {
    void Function(int received, int total)? onProgress,
  }) async => const NcertDownloadResult(
    success: false,
    error: 'On web the book streams from NCERT instead of downloading.',
  );

  @override
  Future<List<NcertPdfFileInfo>> listDownloadedPdfs() async => const [];

  @override
  Future<bool> delete(String fileName) async => false;
}
