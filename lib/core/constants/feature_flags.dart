/// Compile-time switches for features that ship in the binary but are not yet
/// safe to expose to students.
///
/// Usage: `flutter run --dart-define=PYQ_DOWNLOADS=true`
class FeatureFlags {
  const FeatureFlags._();

  /// The "PYQ Downloads" screen is now wired to the real
  /// `PyqPdfDownloaderService` (verified-PDF sources only, 2015–2023). It stays
  /// off by default until those third-party source URLs are re-verified live,
  /// because a fake success message is worse than a hidden feature.
  static const bool pyqDownloads = bool.fromEnvironment(
    'PYQ_DOWNLOADS',
    defaultValue: false,
  );
}
