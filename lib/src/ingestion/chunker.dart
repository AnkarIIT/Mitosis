// lib/src/ingestion/chunker.dart
// Token approximation: 1 token ~= 0.75 words (English), ~0.5 words (Hindi)
// Target: ~500 tokens ≈ 375 words English / 250 words Hindi
// Overlap: ~80 tokens

import 'dart:math';

class ChunkResult {
  final String id; // "{sourceId}:{page}:{ordinal}"
  final int page;
  final int ordinal;
  final int tokenCount;
  final String text;

  ChunkResult({
    required this.id,
    required this.page,
    required this.ordinal,
    required this.tokenCount,
    required this.text,
  });
}

class Chunker {
  final int targetTokens;
  final int overlapTokens;
  final int minTokens;

  Chunker({this.targetTokens = 500, this.overlapTokens = 80, this.minTokens = 50});

  /// Chunk a single page's text into overlapping segments
  List<ChunkResult> chunkPage({required String sourceId, required int page, required String text}) {
    final words = _splitWords(text);
    if (words.isEmpty) return [];

    final chunks = <ChunkResult>[];
    int start = 0;
    int ordinal = 0;

    while (start < words.length) {
      final end = min(start + _tokensToWords(targetTokens), words.length);
      final chunkWords = words.sublist(start, end);
      final chunkText = chunkWords.join(' ').trim();

      if (chunkWords.length >= _tokensToWords(minTokens)) {
        chunks.add(
          ChunkResult(
            id: '$sourceId:$page:$ordinal',
            page: page,
            ordinal: ordinal,
            tokenCount: _wordsToTokens(chunkWords.length),
            text: chunkText,
          ),
        );
        ordinal++;
      }

      if (end >= words.length) break;
      start = end - _tokensToWords(overlapTokens);
    }

    return chunks;
  }

  /// Chunk all pages from PDF extraction
  List<ChunkResult> chunkDocument({
    required String sourceId,
    required Map<int, String> pageTexts, // page (1-based) -> text
  }) {
    final allChunks = <ChunkResult>[];
    for (final entry in pageTexts.entries) {
      allChunks.addAll(chunkPage(sourceId: sourceId, page: entry.key, text: entry.value));
    }
    return allChunks;
  }

  // --- Helpers ---

  List<String> _splitWords(String text) {
    // Split on whitespace, preserve Devanagari + Latin
    return text
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim()
        .split(' ')
        .where((w) => w.isNotEmpty)
        .toList();
  }

  int _wordsToTokens(int words) => (words * 1.33).round(); // ~0.75 words/token
  int _tokensToWords(int tokens) => (tokens * 0.75).round();
}
