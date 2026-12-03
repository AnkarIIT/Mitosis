// lib/src/features/notebook/mindmap/pdf_viewer_opener_provider.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:neet_mitos/src/data/app_database.dart';
import 'pdf_viewer_screen.dart';

/// Provider for opening PDF viewer at a specific page
final pdfViewerOpenerProvider = Provider<PdfViewerOpener>((ref) {
  return PdfViewerOpener(ref: ref);
});

class PdfViewerOpener {
  final ProviderRef<PdfViewerOpener> ref;

  PdfViewerOpener({required this.ref});

  Future<void> openAtPage({
    required BuildContext context,
    required String sourceId,
    required int page,
    required String fileName,
  }) async {
    final db = ref.read(appDatabaseProvider);
    final source = await (db.select(db.sources)..where((s) => s.id.equals(sourceId))).getSingleOrNull();
    
    if (source == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Source not found')),
        );
      }
      return;
    }

    final file = File(source.filePath);
    if (!await file.exists()) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('PDF file not found at ${source.filePath}')),
        );
      }
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PdfViewerScreen(
          sourceId: sourceId,
          initialPage: page,
          fileName: fileName,
          filePath: source.filePath,
        ),
      ),
    );
  }
}