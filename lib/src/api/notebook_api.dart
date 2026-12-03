// lib/src/api/notebook_api.dart
import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:connectivity_plus/connectivity_plus.dart';
import '../retrieval/retriever.dart';

class NotebookApi {
  final String baseUrl;
  final String Function() getAccessToken;
  final int maxRetries;
  final Duration baseRetryDelay;

  NotebookApi({
    required this.baseUrl,
    required this.getAccessToken,
    this.maxRetries = 3,
    this.baseRetryDelay = const Duration(seconds: 1),
  });

  /// Send question to Edge Function with retry logic and offline handling
  Future<ChatApiResponse> ask({
    required String notebookId,
    required String question,
    required RetrievalMode mode,
    required List<RetrievedChunk> chunks,
    List<String>? sourceIds,
  }) async {
    // Check connectivity first
    if (!await _isOnline()) {
      throw NotebookApiError.networkError();
    }

    final token = getAccessToken();
    final url = Uri.parse('$baseUrl/notebook-chat');

    final requestBody = {
      'notebookId': notebookId,
      'question': question,
      'mode': mode.name,
      'chunks': chunks.map((c) => {'id': c.id, 'page': c.page, 'text': c.text}).toList(),
      if (sourceIds != null) 'sourceIds': sourceIds,
    };

    var lastError = NotebookApiError.unknown('Unknown error');

    for (int attempt = 0; attempt <= maxRetries; attempt++) {
      try {
        final response = await http
            .post(
              url,
              headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
              body: jsonEncode(requestBody),
            )
            .timeout(const Duration(seconds: 30));

        if (response.statusCode == 401) {
          throw NotebookApiError.unauthorized();
        }
        if (response.statusCode == 429) {
          throw NotebookApiError.rateLimited();
        }
        if (response.statusCode >= 500) {
          throw NotebookApiError.serverError(response.body);
        }

        final data = jsonDecode(response.body) as Map<String, dynamic>;

        if (data['error'] != null) {
          throw NotebookApiError.fromMessage(data['error'] as String);
        }

        return ChatApiResponse.fromJson(data);
      } on TimeoutException {
        lastError = NotebookApiError._(
          'Request timed out. Please try again.',
          NotebookApiErrorType.network,
        );
      } on http.ClientException catch (e) {
        lastError = NotebookApiError._('Network error: ${e.message}', NotebookApiErrorType.network);
      } on NotebookApiError {
        rethrow; // Don't retry auth/rate-limit errors
      } catch (e) {
        lastError = NotebookApiError._('Unexpected error: $e', NotebookApiErrorType.unknown);
      }

      // Exponential backoff with jitter before retry
      if (attempt < maxRetries) {
        final delay = _calculateBackoff(attempt);
        await Future.delayed(delay);
      }
    }

    throw lastError;
  }

  Duration _calculateBackoff(int attempt) {
    final baseMs = baseRetryDelay.inMilliseconds;
    final exponentialMs = baseMs * pow(2, attempt).toInt();
    final jitterMs = Random().nextInt(baseMs);
    return Duration(milliseconds: min(exponentialMs + jitterMs, 30000));
  }

  Future<bool> _isOnline() async {
    try {
      final connectivity = Connectivity();
      final result = await connectivity.checkConnectivity();
      // connectivity_plus 6.x returns List<ConnectivityResult>, older versions return ConnectivityResult
      // Use pattern matching to handle both cases safely
      if (result is List) {
        for (final item in result) {
          if (item is ConnectivityResult && item != ConnectivityResult.none) {
            return true;
          }
        }
        return false;
      }
      if (result is ConnectivityResult) {
        return result != ConnectivityResult.none;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Generate a mind map for the given notebook
  Future<MindMapApiResponse> generateMindMap({
    required String notebookId,
    String? question,
    List<String>? sourceIds,
    int maxDepth = 3,
    int maxNodes = 50,
  }) async {
    if (!await _isOnline()) {
      throw NotebookApiError.networkError();
    }

    final token = getAccessToken();
    final url = Uri.parse('$baseUrl/generate-mindmap');

    final requestBody = {
      'notebookId': notebookId,
      'question': question,
      'sourceIds': sourceIds,
      'maxDepth': maxDepth,
      'maxNodes': maxNodes,
    };

    var lastError = NotebookApiError._('Unknown error', NotebookApiErrorType.unknown);

    for (int attempt = 0; attempt <= maxRetries; attempt++) {
      try {
        final response = await http
            .post(
              url,
              headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
              body: jsonEncode(requestBody),
            )
            .timeout(const Duration(seconds: 60));

        if (response.statusCode == 401) {
          throw NotebookApiError.unauthorized();
        }
        if (response.statusCode == 429) {
          throw NotebookApiError.rateLimited();
        }
        if (response.statusCode >= 500) {
          throw NotebookApiError.serverError(response.body);
        }

        final data = jsonDecode(response.body) as Map<String, dynamic>;

        if (data['error'] != null) {
          throw NotebookApiError.fromMessage(data['error'] as String);
        }

        return MindMapApiResponse.fromJson(data);
      } on TimeoutException {
        lastError = NotebookApiError._(
          'Request timed out. Please try again.',
          NotebookApiErrorType.network,
        );
      } on http.ClientException catch (e) {
        lastError = NotebookApiError._('Network error: ${e.message}', NotebookApiErrorType.network);
      } on NotebookApiError {
        rethrow;
      } catch (e) {
        lastError = NotebookApiError._('Unexpected error: $e', NotebookApiErrorType.unknown);
      }

      if (attempt < maxRetries) {
        final delay = _calculateBackoff(attempt);
        await Future.delayed(delay);
      }
    }

    throw lastError;
  }
}

/// Mind Map data models
class MindMapNode {
  final String id;
  final String label;
  final String type;
  final int level;
  final String? parentId;
  final List<String> citations;
  Offset position;
  double radius;

  MindMapNode({
    required this.id,
    required this.label,
    required this.type,
    required this.level,
    this.parentId,
    required this.citations,
    this.position = Offset.zero,
    this.radius = 0,
  });

  factory MindMapNode.fromJson(Map<String, dynamic> json) {
    return MindMapNode(
      id: json['id'] as String,
      label: json['label'] as String,
      type: json['type'] as String,
      level: json['level'] as int,
      parentId: json['parentId'] as String?,
      citations: (json['citations'] as List?)?.cast<String>() ?? [],
    );
  }

  Color get typeColor {
    switch (type) {
      case 'concept': return const Color(0xFF1565C0);
      case 'topic': return const Color(0xFF2E7D32);
      case 'detail': return const Color(0xFFE65100);
      case 'example': return const Color(0xFF6A1B9A);
      default: return Colors.grey;
    }
  }

  double get baseRadius {
    switch (type) {
      case 'concept': return 48;
      case 'topic': return 40;
      case 'detail': return 32;
      case 'example': return 28;
      default: return 30;
    }
  }
}

class MindMapEdge {
  final String from;
  final String to;

  MindMapEdge({required this.from, required this.to});

  factory MindMapEdge.fromJson(Map<String, dynamic> json) {
    return MindMapEdge(from: json['from'] as String, to: json['to'] as String);
  }
}

class MindMapData {
  final List<MindMapNode> nodes;
  final List<MindMapEdge> edges;
  final String rootId;
  final MindMapMetadata metadata;

  MindMapData({
    required this.nodes,
    required this.edges,
    required this.rootId,
    required this.metadata,
  });

  factory MindMapData.fromJson(Map<String, dynamic> json) {
    return MindMapData(
      nodes: (json['nodes'] as List).map((n) => MindMapNode.fromJson(n)).toList(),
      edges: (json['edges'] as List).map((e) => MindMapEdge.fromJson(e)).toList(),
      rootId: json['rootId'] as String,
      metadata: MindMapMetadata.fromJson(json['metadata'] as Map<String, dynamic>),
    );
  }

  MindMapNode? get rootNode {
    try {
      return nodes.firstWhere((n) => n.id == rootId);
    } catch (_) {
      return nodes.isNotEmpty ? nodes.first : null;
    }
  }

  List<MindMapNode> getChildren(String parentId) {
    return nodes.where((n) => n.parentId == parentId).toList();
  }
}

class MindMapMetadata {
  final int totalNodes;
  final int maxDepth;
  final String generatedAt;
  final bool fallback;

  MindMapMetadata({
    required this.totalNodes,
    required this.maxDepth,
    required this.generatedAt,
    this.fallback = false,
  });

  factory MindMapMetadata.fromJson(Map<String, dynamic> json) {
    return MindMapMetadata(
      totalNodes: json['totalNodes'] as int,
      maxDepth: json['maxDepth'] as int,
      generatedAt: json['generatedAt'] as String,
      fallback: json['fallback'] as bool? ?? false,
    );
  }
}

class MindMapApiResponse {
  final MindMapData mindMap;

  MindMapApiResponse({required this.mindMap});

  factory MindMapApiResponse.fromJson(Map<String, dynamic> json) {
    return MindMapApiResponse(mindMap: MindMapData.fromJson(json));
  }
}

class ChatApiResponse {
  final RetrievalMode mode;
  final List<ChatSegment> segments;
  final String? generalNote;
  final bool notInSource;

  ChatApiResponse({
    required this.mode,
    required this.segments,
    this.generalNote,
    required this.notInSource,
  });

  factory ChatApiResponse.fromJson(Map<String, dynamic> json) {
    return ChatApiResponse(
      mode: RetrievalMode.values.byName(json['mode'] as String),
      segments: (json['segments'] as List)
          .map((s) => ChatSegment.fromJson(s as Map<String, dynamic>))
          .toList(),
      generalNote: json['general_note'] as String?,
      notInSource: json['not_in_source'] as bool? ?? false,
    );
  }

  String get fullText => segments.map((s) => s.text).join(' ');

  List<String> get allCitationIds => segments.expand((s) => s.citations).toSet().toList();
}

class ChatSegment {
  final String text;
  final List<String> citations;

  ChatSegment({required this.text, required this.citations});

  factory ChatSegment.fromJson(Map<String, dynamic> json) {
    return ChatSegment(
      text: json['text'] as String,
      citations: (json['citations'] as List?)?.cast<String>() ?? [],
    );
  }
}

class NotebookApiError implements Exception {
  final String message;
  final NotebookApiErrorType type;

  NotebookApiError._(this.message, this.type);

  factory NotebookApiError.unauthorized() => NotebookApiError._(
    'Session expired. Please log in again.',
    NotebookApiErrorType.unauthorized,
  );

  factory NotebookApiError.rateLimited() => NotebookApiError._(
    'Daily question limit reached. Try again tomorrow.',
    NotebookApiErrorType.rateLimited,
  );

  factory NotebookApiError.serverError(String body) =>
      NotebookApiError._('Server error. Please try again later.', NotebookApiErrorType.serverError);

  factory NotebookApiError.fromMessage(String msg) =>
      NotebookApiError._(msg, NotebookApiErrorType.unknown);

  factory NotebookApiError.networkError() => NotebookApiError._(
    'No internet connection. Check your network.',
    NotebookApiErrorType.network,
  );

  factory NotebookApiError.unknown(String msg) =>
      NotebookApiError._(msg, NotebookApiErrorType.unknown);

  @override
  String toString() => message;
}

enum NotebookApiErrorType { unauthorized, rateLimited, serverError, network, unknown }
