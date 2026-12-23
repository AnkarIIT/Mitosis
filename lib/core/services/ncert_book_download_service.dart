import 'ncert_book_download_service_impl.dart'
    if (dart.library.js_interop) 'ncert_book_download_service_web.dart'
    if (dart.library.io) 'ncert_book_download_service_io.dart'
    as impl;

/// Result of an NCERT book download attempt.
class NcertDownloadResult {
  const NcertDownloadResult({required this.success, this.filePath, this.error});

  final bool success;
  final String? filePath;
  final String? error;
}

/// A downloaded NCERT book kept on-device.
class NcertPdfFileInfo {
  const NcertPdfFileInfo({
    required this.fileName,
    required this.filePath,
    required this.size,
    required this.modified,
  });

  final String fileName;
  final String filePath;
  final int size;
  final DateTime modified;
}

/// On-demand NCERT textbook downloads.
///
/// The chapter PDFs used to be bundled as assets (~384 MB in the APK, which
/// also exceeds store size limits). They are now downloaded once from
/// NCERT's official textbook server and cached in app documents, so the
/// install stays small and books remain available offline afterwards.
class NcertBookDownloadService {
  final impl.NcertBookDownloader _impl;

  NcertBookDownloadService() : _impl = impl.createNcertBookDownloader();

  /// Filename of the PDF behind an asset path, e.g. `kebo101.pdf`.
  static String fileNameFor(String assetPath) =>
      assetPath.split('/').last.toLowerCase();

  /// Official NCERT locations for an asset path (tried in order).
  static List<String> downloadUrlsFor(String assetPath) {
    final file = fileNameFor(assetPath);
    return [
      'https://ncert.nic.in/textbook/pdf/$file',
      'https://ncert.nic.in/ncerts/l/$file',
    ];
  }

  /// Local cached file for [assetPath], or null when not downloaded
  /// (always null on web, where the book is streamed instead).
  Future<String?> localFilePath(String assetPath) =>
      _impl.localFilePath(assetPath);

  /// Downloads the book for [assetPath] if needed. Returns the cached file
  /// immediately when it is already on disk. [onProgress] reports
  /// (receivedBytes, totalBytes); total is -1 when the server omits it,
  /// and retries with backoff happen per URL before falling through.
  Future<NcertDownloadResult> download(
    String assetPath, {
    void Function(int received, int total)? onProgress,
  }) => _impl.download(assetPath, onProgress: onProgress);

  /// Books currently cached on-device (newest first). Empty on web.
  Future<List<NcertPdfFileInfo>> listDownloadedPdfs() =>
      _impl.listDownloadedPdfs();

  /// Deletes a cached book by bare file name (e.g. `kebo101.pdf`).
  Future<bool> delete(String fileName) => _impl.delete(fileName);

  /// Total size of all cached books in bytes.
  Future<int> totalDownloadedBytes() async {
    final books = await listDownloadedPdfs();
    return books.fold<int>(0, (sum, b) => sum + b.size);
  }
}
