// lib/src/features/notebook/notebook_controller.dart
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide JsonKey;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../data/app_database.dart';
import '../../ingestion/ingestion_service.dart';
import '../../retrieval/retriever.dart';
import '../../api/notebook_api.dart';
import '../../api/notebook_api_provider.dart';

part 'notebook_controller.freezed.dart';
part 'notebook_controller.g.dart';

// ==========================================
// STATE
// ==========================================

@freezed
class NotebookState with _$NotebookState {
  const factory NotebookState({
    @Default([]) List<NotebookUi> notebooks,
    NotebookUi? selectedNotebook,
    @Default([]) List<SourceUi> sources,
    @Default([]) List<ChatMessageUi> messages,
    @Default(false) bool isLoading,
    @Default(false) bool isIngesting,
    @Default(false) bool isSending,
    String? error,
    @Default(0.0) double ingestProgress, // 0.0 - 1.0
  }) = _NotebookState;
}

@freezed
class NotebookUi with _$NotebookUi {
  const factory NotebookUi({
    required String id,
    required String title,
    required String? description,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default(0) int sourceCount,
  }) = _NotebookUi;
}

@freezed
class SourceUi with _$SourceUi {
  const factory SourceUi({
    required String id,
    required String fileName,
    required int pageCount,
    required String status, // pending | indexing | indexed | failed
    required DateTime addedAt,
    String? errorMessage,
  }) = _SourceUi;
}

@freezed
class ChatMessageUi with _$ChatMessageUi {
  const factory ChatMessageUi({
    required String id,
    required String role, // user | assistant
    required String text,
    required RetrievalMode mode,
    required List<CitationUi> citations,
    String? generalNote,
    required DateTime createdAt,
  }) = _ChatMessageUi;
}

@freezed
class CitationUi with _$CitationUi {
  const factory CitationUi({
    required String chunkId,
    required int page,
    required String previewText, // first 100 chars
  }) = _CitationUi;
}

// ==========================================
// CONTROLLER
// ==========================================

@riverpod
class NotebookController extends _$NotebookController {
  late final AppDatabase _db;
  late final IngestionService _ingestion;
  late final Retriever _retriever;
  late final NotebookApi _api;

  @override
  NotebookState build() {
    _db = ref.read(appDatabaseProvider);
    _ingestion = IngestionService(_db);
    _retriever = Retriever(_db);
    _api = ref.read(notebookApiProvider);

    _loadNotebooks();
    return const NotebookState();
  }

  // ==========================================
  // NOTEBOOK CRUD
  // ==========================================

  Future<void> _loadNotebooks() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final notebooks = await _db.select(_db.notebooks).get();
      final notebookUis = notebooks
          .map(
            (n) => NotebookUi(
              id: n.id,
              title: n.title,
              description: n.description,
              createdAt: n.createdAt,
              updatedAt: n.updatedAt,
              sourceCount: 0, // TODO: compute
            ),
          )
          .toList();

      state = state.copyWith(notebooks: notebookUis, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> createNotebook(String title, {String? description}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final id = 'nb_${DateTime.now().millisecondsSinceEpoch}';
      await _db
          .into(_db.notebooks)
          .insert(
            NotebooksCompanion.insert(
              id: id,
              title: title,
              description: Value(description),
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
          );
      await _loadNotebooks();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> deleteNotebook(String notebookId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await (_db.delete(_db.notebooks)..where((n) => n.id.equals(notebookId))).go();
      if (state.selectedNotebook?.id == notebookId) {
        state = state.copyWith(selectedNotebook: null, sources: [], messages: []);
      }
      await _loadNotebooks();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void selectNotebook(NotebookUi notebook) {
    state = state.copyWith(selectedNotebook: notebook, sources: [], messages: []);
    _loadSources(notebook.id);
    _loadMessages(notebook.id);
  }

  // ==========================================
  // SOURCES
  // ==========================================

  Future<void> _loadSources(String notebookId) async {
    try {
      final sources =
          await (_db.select(_db.sources)
                ..where((s) => s.notebookId.equals(notebookId))
                ..orderBy([(s) => OrderingTerm.desc(s.addedAt)]))
              .get();

      final sourceUis = sources
          .map(
            (s) => SourceUi(
              id: s.id,
              fileName: s.fileName,
              pageCount: s.pageCount,
              status: s.status,
              addedAt: s.addedAt,
              errorMessage: s.errorMessage,
            ),
          )
          .toList();

      state = state.copyWith(sources: sourceUis);
    } catch (e) {
      state = state.copyWith(error: 'Failed to load sources: $e');
    }
  }

  Future<void> addSource(File pdfFile) async {
    final notebook = state.selectedNotebook;
    if (notebook == null) {
      state = state.copyWith(error: 'No notebook selected');
      return;
    }

    state = state.copyWith(isIngesting: true, ingestProgress: 0, error: null);

    try {
      // Progress updates would need a stream - simplified for now
      final result = await _ingestion.ingestPdf(notebookId: notebook.id, pdfFile: pdfFile);

      if (result.success) {
        state = state.copyWith(isIngesting: false, ingestProgress: 1.0);
        _loadSources(notebook.id);
      } else {
        state = state.copyWith(isIngesting: false, error: result.error ?? 'Ingestion failed');
      }
    } catch (e) {
      state = state.copyWith(isIngesting: false, error: e.toString());
    }
  }

  Future<void> deleteSource(String sourceId) async {
    final notebook = state.selectedNotebook;
    if (notebook == null) return;

    try {
      await (_db.delete(_db.sources)..where((s) => s.id.equals(sourceId))).go();
      _loadSources(notebook.id);
    } catch (e) {
      state = state.copyWith(error: 'Failed to delete source: $e');
    }
  }

  // ==========================================
  // CHAT
  // ==========================================

  Future<void> _loadMessages(String notebookId) async {
    try {
      final messages =
          await (_db.select(_db.chatMessages)
                ..where((m) => m.notebookId.equals(notebookId))
                ..orderBy([(m) => OrderingTerm.asc(m.createdAt)]))
              .get();

      // Load all chunks for citation lookup
      final chunkRows = await _db
          .customSelect(
            '''
        SELECT c.* FROM chunks c
        JOIN sources s ON s.id = c.source_id
        WHERE s.notebook_id = ?
        ''',
            variables: [Variable(notebookId)],
          )
          .get();

      final chunks = chunkRows
          .map(
            (row) => Chunk(
              id: row.read<String>('id')!,
              sourceId: row.read<String>('source_id')!,
              page: row.read<int>('page')!,
              ordinal: row.read<int>('ordinal')!,
              tokenCount: row.read<int>('token_count')!,
              content: row.read<String>('content')!,
            ),
          )
          .toList();
      final chunkMap = {for (final c in chunks) c.id: c};

      final messageUis = messages.map((m) {
        final payload = jsonDecode(m.payloadJson) as Map<String, dynamic>;
        final citationIds = (payload['citations'] as List?)?.cast<String>() ?? [];
        final citationUis = citationIds
            .map((id) {
              final chunk = chunkMap[id];
              if (chunk == null) return null;
              return CitationUi(
                chunkId: chunk.id,
                page: chunk.page,
                previewText: chunk.content.length > 100
                    ? '${chunk.content.substring(0, 100)}...'
                    : chunk.content,
              );
            })
            .whereType<CitationUi>()
            .toList();

        return ChatMessageUi(
          id: m.id,
          role: m.role,
          text: payload['fullText'] as String? ?? '',
          mode: RetrievalMode.values.byName(payload['mode'] as String),
          citations: citationUis,
          generalNote: payload['generalNote'] as String?,
          createdAt: m.createdAt,
        );
      }).toList();

      state = state.copyWith(messages: messageUis);
    } catch (e) {
      state = state.copyWith(error: 'Failed to load messages: $e');
    }
  }

  Future<void> sendMessage(String question, {List<String>? sourceIds}) async {
    final notebook = state.selectedNotebook;
    if (notebook == null) {
      state = state.copyWith(error: 'No notebook selected');
      return;
    }

    if (question.trim().isEmpty) return;

    state = state.copyWith(isSending: true, error: null);

    // 1. Optimistic user message
    final userMsgId = 'msg_${DateTime.now().millisecondsSinceEpoch}';
    final userMessage = ChatMessageUi(
      id: userMsgId,
      role: 'user',
      text: question,
      mode: RetrievalMode.source,
      citations: [],
      createdAt: DateTime.now(),
    );
    state = state.copyWith(messages: [...state.messages, userMessage]);

    try {
      // 2. Retrieve relevant chunks
      final retrieval = await _retriever.retrieve(
        notebookId: notebook.id,
        question: question,
        sourceIds: sourceIds,
      );

      // 3. Call API
      final apiResponse = await _api.ask(
        notebookId: notebook.id,
        question: question,
        mode: retrieval.mode,
        chunks: retrieval.chunks,
        sourceIds: sourceIds,
      );

      // 4. Validate citations client-side
      final validCitationIds = retrieval.chunks.map((c) => c.id).toSet();
      final validatedSegments = apiResponse.segments.map((seg) {
        final validCitations = seg.citations.where(validCitationIds.contains).toList();
        return ChatSegment(text: seg.text, citations: validCitations);
      }).toList();

      // 5. Build assistant message
      final assistantMsgId = 'msg_${DateTime.now().millisecondsSinceEpoch}';
      final assistantMessage = ChatMessageUi(
        id: assistantMsgId,
        role: 'assistant',
        text: validatedSegments.map((s) => s.text).join(' '),
        mode: apiResponse.mode,
        citations: validatedSegments.expand((s) => s.citations).toSet().map((id) {
          final chunk = retrieval.chunks.firstWhere((c) => c.id == id);
          return CitationUi(
            chunkId: id,
            page: chunk.page,
            previewText: chunk.text.length > 100
                ? '${chunk.text.substring(0, 100)}...'
                : chunk.text,
          );
        }).toList(),
        generalNote: apiResponse.generalNote,
        createdAt: DateTime.now(),
      );

      // 6. Persist both messages
      await _persistMessage(notebook.id, userMessage, 'user', question);
      await _persistMessage(notebook.id, assistantMessage, 'assistant', {
        'mode': apiResponse.mode.name,
        'fullText': assistantMessage.text,
        'citations': assistantMessage.citations.map((c) => c.chunkId).toList(),
        'generalNote': apiResponse.generalNote,
        'notInSource': apiResponse.notInSource,
      });

      // 7. Update UI
      state = state.copyWith(messages: [...state.messages, assistantMessage], isSending: false);
    } on NotebookApiError catch (e) {
      state = state.copyWith(isSending: false, error: e.message);
      // Remove optimistic user message on error? Or keep it?
    } catch (e) {
      state = state.copyWith(isSending: false, error: 'Failed to send: $e');
    }
  }

  Future<void> _persistMessage(
    String notebookId,
    ChatMessageUi message,
    String role,
    dynamic payload,
  ) async {
    await _db
        .into(_db.chatMessages)
        .insert(
          ChatMessagesCompanion.insert(
            id: message.id,
            notebookId: notebookId,
            role: role,
            payloadJson: jsonEncode(payload),
            createdAt: message.createdAt,
          ),
        );
  }

  // ==========================================
  // HELPERS
  // ==========================================

  void clearError() => state = state.copyWith(error: null);

  void clearSelection() {
    state = state.copyWith(selectedNotebook: null, sources: [], messages: []);
  }
}
