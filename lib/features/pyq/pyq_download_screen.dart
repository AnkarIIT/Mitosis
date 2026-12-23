import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/services/pyq_pdf_downloader_service.dart';

/// PYQ Downloads Screen - real downloads via [PyqPdfDownloaderService].
/// Only years with a verified PDF source (2015–2023) can be downloaded;
/// other years say so instead of faking a progress bar. Stays behind
/// FeatureFlags.pyqDownloads until those source URLs are re-verified live.
class PyqDownloadScreen extends ConsumerStatefulWidget {
  const PyqDownloadScreen({super.key});

  @override
  ConsumerState<PyqDownloadScreen> createState() => _PyqDownloadScreenState();
}

class _PyqDownloadScreenState extends ConsumerState<PyqDownloadScreen> {
  final Set<String> _downloadingYears = {};
  final PyqPdfDownloaderService _pyqService = PyqPdfDownloaderService();
  final Map<int, String> _downloadedPaths = {};

  static bool _hasSource(int year) =>
      PyqPdfDownloaderService.neetPdfSources.any((s) => s.year == year);

  @override
  void initState() {
    super.initState();
    _refreshDownloads();
  }

  Future<void> _loadDownloaded() async {
    final files = await _pyqService.listDownloadedPdfs();
    if (!mounted) return;
    setState(() {
      _downloadedPaths
        ..clear()
        ..addEntries(files.map((f) => MapEntry(f.year, f.filePath)));
    });
  }

  final List<int> _years = List.generate(
    19,
    (i) => 2024 - i,
  ); // 2024 down to 2006

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('PYQ Downloads'),
        elevation: 0,
        backgroundColor: theme.colorScheme.surface,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshDownloads,
            tooltip: 'Refresh Status',
          ),
        ],
      ),
      body: Column(
        children: [
          // Header Info Card
          _buildHeaderCard(context, theme),

          // Year List
          Expanded(child: _buildYearList(context, theme)),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(BuildContext context, ThemeData theme) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NEET Previous Year Papers',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Full NEET papers as PDFs. Years with a verified source can be downloaded to this device.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildStatItem(
                context,
                '2015–2023 verified',
                Icons.calendar_today,
              ),
              const SizedBox(width: 24),
              _buildStatItem(context, 'Full paper PDF', Icons.science),
              const SizedBox(width: 24),
              _buildStatItem(context, 'Offline Access', Icons.download_done),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String label, IconData icon) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }

  Widget _buildYearList(BuildContext context, ThemeData theme) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _years.length,
      itemBuilder: (context, index) {
        final year = _years[index];
        final isDownloading = _downloadingYears.contains('$year');
        final isDownloaded = _isYearDownloaded(year);
        final hasSource = _hasSource(year);

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: theme.colorScheme.outline.withValues(alpha: 0.2),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Year Header
                Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: isDownloaded
                            ? AppColors.success.withValues(alpha: 0.1)
                            : theme.colorScheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDownloaded
                              ? AppColors.success.withValues(alpha: 0.3)
                              : theme.colorScheme.primary.withValues(
                                  alpha: 0.3,
                                ),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          year.toString(),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: isDownloaded
                                ? AppColors.success
                                : theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'NEET $year',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _getYearDescription(year),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.6,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isDownloaded)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.check_circle,
                              size: 14,
                              color: AppColors.success,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Downloaded',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.success,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),

                // Download Progress (indeterminate: the service reports no
                // per-byte progress, so don't invent a percentage.)
                if (isDownloading) ...[
                  const SizedBox(height: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Downloading…',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        backgroundColor: theme.colorScheme.primary.withValues(
                          alpha: 0.1,
                        ),
                        valueColor: AlwaysStoppedAnimation(
                          theme.colorScheme.primary,
                        ),
                        borderRadius: BorderRadius.circular(4),
                        minHeight: 6,
                      ),
                    ],
                  ),
                ] else if (!isDownloaded && !hasSource) ...[
                  const SizedBox(height: 16),
                  Text(
                    'No verified PDF source for this year yet.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ] else if (!isDownloaded) ...[
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      // Sources are full papers, not per-subject PDFs.
                      onPressed: () => _downloadYear(year),
                      icon: const Icon(Icons.cloud_download, size: 18),
                      label: const Text('Download full paper (PDF)'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(
                        Icons.picture_as_pdf,
                        size: 16,
                        color: AppColors.success,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _downloadedPaths[year] ?? 'Saved on this device',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.7,
                            ),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  String _getYearDescription(int year) {
    if (year >= 2020) {
      return 'Latest pattern • NTA conducted';
    } else if (year >= 2013) {
      return 'NEET Phase I & II available';
    } else {
      return 'AIPMT era • Classic questions';
    }
  }

  bool _isYearDownloaded(int year) => _downloadedPaths.containsKey(year);

  Future<void> _downloadYear(int year) async {
    final key = '$year';
    setState(() => _downloadingYears.add(key));

    try {
      final result = await _pyqService.downloadPdfByYear(year);
      if (!mounted) return;
      if (result.success) {
        setState(() {
          if (result.filePath != null)
            _downloadedPaths[year] = result.filePath!;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Downloaded NEET $year paper'),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Download failed for $year: ${result.error}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } on ArgumentError {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('No verified PDF source for $year yet.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to download: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _downloadingYears.remove(key));
    }
  }

  Future<void> _refreshDownloads() async {
    await _loadDownloaded();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Download status refreshed')),
      );
    }
  }
}
