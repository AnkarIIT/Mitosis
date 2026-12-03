import 'package:drift/drift.dart';
import '../data/app_database.dart';
import '../search/neet_term_map.dart';

/// Result of a retrieval operation
class RetrievalResult {
  final List<RetrievedChunk> chunks;
  final RetrievalMode mode;
  final String? generalNote;

  RetrievalResult({required this.chunks, required this.mode, this.generalNote});

  bool get hasChunks => chunks.isNotEmpty;
}

/// A chunk retrieved from FTS5 with its score
class RetrievedChunk {
  final String id; // chunk ID: "src_123:42:0"
  final String sourceId;
  final int page;
  final int ordinal;
  final String text;
  final double score; // BM25 score (lower = better in FTS5)

  RetrievedChunk({
    required this.id,
    required this.sourceId,
    required this.page,
    required this.ordinal,
    required this.text,
    required this.score,
  });
}

/// Mode determined by retrieval
enum RetrievalMode {
  source, // Found relevant chunks → answer from source
  applied, // "what if" question → applied reasoning from source
  general, // No relevant chunks → general knowledge
}

/// Retrieves top-k chunks using SQLite FTS5 (BM25)
class Retriever {
  final AppDatabase db;
  final int topK;
  final double scoreThreshold; // BM25 score threshold (lower = more relevant)

  Retriever(
    this.db, {
    this.topK = 6,
    this.scoreThreshold = 2.5, // Tune based on eval
  });

  /// Main retrieval entry point
  Future<RetrievalResult> retrieve({
    required String notebookId,
    required String question,
    List<String>? sourceIds, // Optional: filter to specific sources
  }) async {
    // 1. Expand query with NEET term map (Hindi/English)
    final expandedQuery = expandQuery(question);

    // 2. Sanitize for FTS5
    final ftsQuery = _sanitizeFtsQuery(expandedQuery);

    // 3. Check if it's an "applied" question
    final isApplied = _isAppliedQuestion(question);

    // 4. Run FTS5 search
    final chunks = await _searchChunks(notebookId, ftsQuery, sourceIds);

    // 5. Determine mode
    final mode = _determineMode(chunks, isApplied);

    // 6. Build general note if needed
    final generalNote = mode == RetrievalMode.general
        ? 'This answer is based on general knowledge, not your uploaded sources.'
        : null;

    return RetrievalResult(chunks: chunks, mode: mode, generalNote: generalNote);
  }

  /// FTS5 search with BM25 ranking
  Future<List<RetrievedChunk>> _searchChunks(
    String notebookId,
    String ftsQuery,
    List<String>? sourceIds,
  ) async {
    if (ftsQuery.trim().isEmpty) return [];

    // Build the query: join chunks_fts with chunks + sources to filter by notebook
    final query =
        '''
      SELECT
        c.id,
        c.source_id,
        c.page,
        c.ordinal,
        c.content,
        bm25(chunks_fts) as score
      FROM chunks_fts
      JOIN chunks c ON c.rowid = chunks_fts.rowid
      JOIN sources s ON s.id = c.source_id
      WHERE s.notebook_id = ?
        AND chunks_fts MATCH ?
        ${sourceIds != null && sourceIds.isNotEmpty ? 'AND c.source_id IN (${sourceIds.map((_) => '?').join(',')})' : ''}
      ORDER BY score ASC
      LIMIT ?
    ''';

    final params = <Variable<Object>>[Variable(notebookId), Variable(ftsQuery)];
    if (sourceIds != null && sourceIds.isNotEmpty) {
      params.addAll(sourceIds.map(Variable.new));
    }
    params.add(Variable(topK));

    final rows = await db.customSelect(query, variables: params).get();

    return rows
        .map(
          (row) => RetrievedChunk(
            id: row.read<String>('id')!,
            sourceId: row.read<String>('source_id')!,
            page: row.read<int>('page')!,
            ordinal: row.read<int>('ordinal')!,
            text: row.read<String>('content')!,
            score: row.read<double>('score')!,
          ),
        )
        .toList();
  }

  /// Sanitize query for FTS5 MATCH
  String _sanitizeFtsQuery(String query) {
    // FTS5 special characters: " * ( ) - + ^ @ ~ < > :
    // Escape quotes, remove problematic chars, keep word chars and spaces
    String sanitized = query
        .replaceAll('"', '""') // Escape quotes
        .replaceAll(RegExp(r'[*\(\)\-\+\^@~<>:]'), ' ') // Remove special chars
        .replaceAll(RegExp(r'\s+'), ' ') // Normalize whitespace
        .trim();

    // If empty after sanitization, return a wildcard that matches nothing
    if (sanitized.isEmpty) return '""';

    // Split into terms, prefix each for prefix matching
    final terms = sanitized.split(' ').where((t) => t.length >= 2).toList();
    if (terms.isEmpty) return '""';

    // Use phrase search for multi-word, prefix for single
    return terms.length > 1
        ? '"${terms.join(' ')}"*' // Phrase + prefix
        : '${terms.first}*'; // Prefix match
  }

  /// Check if question asks for applied reasoning
  bool _isAppliedQuestion(String question) {
    final lower = question.toLowerCase();
    const appliedKeywords = [
      'what if',
      'suppose',
      'assume',
      'imagine',
      'apply',
      'scenario',
      'hypothetical',
      'predict',
      'agar',
      'maan lo',
      'socho',
      'kya hoga',
      'apply karke',
      'explain how',
      'how would',
      'what happens if',
    ];
    return appliedKeywords.any((kw) => lower.contains(kw));
  }

  /// Determine retrieval mode based on chunks and question type
  RetrievalMode _determineMode(List<RetrievedChunk> chunks, bool isApplied) {
    if (chunks.isEmpty) return RetrievalMode.general;

    // Check if top chunk score is above threshold (irrelevant)
    if (chunks.first.score > scoreThreshold) return RetrievalMode.general;

    if (isApplied) return RetrievalMode.applied;
    return RetrievalMode.source;
  }
}
