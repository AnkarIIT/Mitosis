import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/services/flashcard_generation_service.dart';

/// Where a draft's text came from: picked files or pasted notes.
enum FlashcardDraftSource { files, paste }

/// A saved "Generate later" draft: every setting chosen in the Create
/// Flashcards sheet, so reopening the sheet restores exactly what the student
/// set up instead of starting from defaults.
@immutable
class FlashcardDraft {
  const FlashcardDraft({
    required this.density,
    required this.difficulty,
    required this.includeImages,
    required this.language,
    required this.subject,
    required this.deckName,
    required this.sourceMode,
    this.filePaths = const [],
    this.fileNames = const [],
    this.pastedText = '',
    this.startPage = 1,
    this.endPage,
    required this.savedAt,
  });

  final FlashcardDensity density;
  final FlashcardDifficulty difficulty;
  final bool includeImages;
  final FlashcardLanguage language;
  final String subject;
  final String deckName;
  final FlashcardDraftSource sourceMode;
  final List<String> filePaths;
  final List<String> fileNames;

  /// Kept even when [sourceMode] is files so switching modes mid-restore
  /// does not lose typed notes.
  final String pastedText;
  final int startPage;
  final int? endPage;
  final DateTime savedAt;

  Map<String, dynamic> toJson() => {
    'density': density.name,
    'difficulty': difficulty.name,
    'includeImages': includeImages,
    'language': language.name,
    'subject': subject,
    'deckName': deckName,
    'sourceMode': sourceMode.name,
    'filePaths': filePaths,
    'fileNames': fileNames,
    'pastedText': pastedText,
    'startPage': startPage,
    'endPage': endPage,
    'savedAt': savedAt.toIso8601String(),
  };

  factory FlashcardDraft.fromJson(Map<String, dynamic> json) {
    FlashcardDraftSource mode;
    try {
      mode = FlashcardDraftSource.values.byName(
        json['sourceMode'] as String? ?? '',
      );
    } on ArgumentError {
      mode = FlashcardDraftSource.files;
    }
    return FlashcardDraft(
      density: _enumOr(
        json['density'],
        FlashcardDensity.standard,
        FlashcardDensity.values,
      ),
      difficulty: _enumOr(
        json['difficulty'],
        FlashcardDifficulty.medium,
        FlashcardDifficulty.values,
      ),
      includeImages: json['includeImages'] as bool? ?? true,
      language: _enumOr(
        json['language'],
        FlashcardLanguage.english,
        FlashcardLanguage.values,
      ),
      subject: json['subject'] as String? ?? 'Biology',
      deckName: json['deckName'] as String? ?? '',
      sourceMode: mode,
      filePaths: [
        for (final p in json['filePaths'] as List? ?? const []) p.toString(),
      ],
      fileNames: [
        for (final p in json['fileNames'] as List? ?? const []) p.toString(),
      ],
      pastedText: json['pastedText'] as String? ?? '',
      startPage: (json['startPage'] as num?)?.toInt() ?? 1,
      endPage: (json['endPage'] as num?)?.toInt(),
      savedAt:
          DateTime.tryParse(json['savedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }

  static T _enumOr<T extends Enum>(Object? name, T fallback, List<T> values) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return fallback;
  }
}

/// Load/save/clear the single persisted flashcard draft.
///
/// Follows the `settings_providers.dart` StateNotifier pattern: state is what
/// the UI reads synchronously, persistence happens on every mutation.
class FlashcardDraftNotifier extends StateNotifier<FlashcardDraft?> {
  FlashcardDraftNotifier() : super(null) {
    // Warm the state immediately so badges see it without an explicit await.
    _load();
  }

  static const _key = 'flashcard_generation_draft';

  /// Completes when the persisted draft has been read into [state]. The sheet
  /// awaits this before applying a draft so a slow disk read does not clobber
  /// the student's edits.
  Future<void> ensureLoaded() => _load();

  Future<void>? _pending;

  Future<void> _load() {
    return _pending ??= _read().catchError((Object e) {
      debugPrint('❌ Error loading flashcard draft: $e');
    });
  }

  Future<void> _read() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return;
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) return;
    state = FlashcardDraft.fromJson(decoded);
  }

  Future<void> save(FlashcardDraft draft) async {
    state = draft;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(draft.toJson()));
    } catch (e) {
      debugPrint('❌ Error saving flashcard draft: $e');
    }
  }

  Future<void> clear() async {
    state = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key);
    } catch (e) {
      debugPrint('❌ Error clearing flashcard draft: $e');
    }
  }
}

final flashcardDraftProvider =
    StateNotifierProvider<FlashcardDraftNotifier, FlashcardDraft?>((ref) {
      return FlashcardDraftNotifier();
    });
