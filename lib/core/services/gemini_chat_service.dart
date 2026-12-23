import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'gemini_proxy_service.dart';

enum ChatMode { general, conceptExplanation, doubtSolving, quizHint }

/// One previous exchange in a chat conversation, role-tagged. Used by
/// [GeminiChatService.sendMessage] and [GeminiChatService.sendGrounded] to
/// give the model multi-turn memory.
class GeminiTurn {
  final bool isUser;
  final String text;

  const GeminiTurn({required this.isUser, required this.text});
}

/// Manages the AI tutor session using ONLY the Supabase Edge Function proxy.
///
/// NO local API key storage. NO direct Gemini calls.
/// All requests go through the Supabase Edge Function which handles:
/// - JWT authentication & rate limiting
/// - Shared prompt-hash cache (T2)
/// - Write-through to Gemini on cache miss (T3)
/// - Per-user usage tracking
class GeminiChatService {
  /// Current Gemini model used by the proxy.
  static const String _defaultModel = 'gemini-2.5-flash';

  /// Public so callers (tests, UI) can display or assert against it.
  static String get defaultModel => _defaultModel;

  /// How many conversation turns at most travel with each request.
  static const maxHistoryTurns = 12;

  /// Tier-2/3 client: shared cache + rate-limited live Gemini via Supabase.
  /// The local T1 tier (questions.explanation in Drift) is resolved by
  /// callers that own a database handle.
  final GeminiProxyService _proxy;

  GeminiChatService({GeminiProxyService? proxy})
    : _proxy = proxy ?? GeminiProxyService();

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  Future<void> init() async {
    // No local initialization needed - all config comes from Supabase
    debugPrint('✅ GeminiChatService initialized (proxy-only mode)');
  }

  // ---------------------------------------------------------------------------
  // System Prompts
  // ---------------------------------------------------------------------------

  /// Builds the tutor system prompt for a given [mode]. Shared between the
  /// direct Gemini session and the proxy request so cache keys stay stable.
  String _systemPromptFor(ChatMode mode) {
    String systemPrompt =
        'You are an expert NEET (medical entrance exam) tutor. You explain concepts strictly based on the NCERT syllabus. You are patient, concise, and helpful.';

    switch (mode) {
      case ChatMode.conceptExplanation:
        systemPrompt +=
            ' Focus on explaining complex biological, chemical, or physical concepts in simple, step-by-step terms with examples.';
        break;
      case ChatMode.doubtSolving:
        systemPrompt +=
            ' Focus on solving specific student doubts. If they provide a question, walk them through the logic without just giving the answer immediately.';
        break;
      case ChatMode.quizHint:
        systemPrompt +=
            ' Your goal is to provide a subtle hint to help the student solve a quiz question themselves. NEVER give the full answer. Point them to the right concept or formula.';
        break;
      default:
        break;
    }

    return systemPrompt;
  }

  /// System prompt for grounded mode: the answer must come from the injected
  /// NCERT text only, and must cite the pages it used.
  static String groundedSystemPrompt(String sourceLabel) {
    return 'You are an expert NEET tutor. The student is studying the chapter "$sourceLabel".\n'
        '\n'
        'STRICT GROUNDING RULES:\n'
        '1. Answer ONLY from the REFERENCE TEXT supplied in the conversation. '
        'Do not use outside knowledge, even if you are confident.\n'
        '2. If the answer is not contained in the reference text, say exactly '
        'that and suggest which neighbouring chapter the student should open.\n'
        '3. Cite every factual claim with the page it came from, written as [p.N] '
        '(N = the PDF page number shown in the reference text markers).\n'
        '4. Explain in simple language a Class 11/12 student understands: short '
        'paragraphs, one idea at a time, define new words the first time they appear.\n'
        '5. Keep mathematical/scientific terminology exact as written in the text.\n'
        '6. Never invent page numbers — only cite [p.N] values that appeared in '
        'the reference text.';
  }

  // ---------------------------------------------------------------------------
  // Chat
  // ---------------------------------------------------------------------------

  /// Whether the proxy is configured and available.
  bool get isConfigured => _proxy.isConfigured;

  /// Send a chat message. Always uses the proxy - no local fallback.
  Future<String> sendMessage(
    String text, {
    ChatMode mode = ChatMode.general,
    List<GeminiTurn> history = const [],
  }) async {
    final lastN = history.length > maxHistoryTurns
        ? history.sublist(history.length - maxHistoryTurns)
        : history;

    // All requests go through the proxy. If not configured, return offline message.
    if (!_proxy.isConfigured) {
      return "AI Tutor is unavailable. Please configure cloud credentials in Settings > Cloud Configuration.";
    }

    // The proxy takes a single prompt, so fold the (bounded) conversation
    // into it as a transcript — otherwise history was computed and dropped.
    final historyText = lastN
        .map(
          (turn) =>
              turn.isUser ? 'Student: ${turn.text}' : 'Tutor: ${turn.text}',
        )
        .join('\n');
    final fullPrompt = historyText.isEmpty
        ? text
        : '$historyText\nStudent: $text';

    final result = await _proxy.generate(
      prompt: fullPrompt,
      systemPrompt: _systemPromptFor(mode),
    );

    switch (result.source) {
      case GeminiProxySource.cache:
      case GeminiProxySource.live:
        return result.text;
      case GeminiProxySource.rateLimited:
        return "You've reached the AI limit for a while. Please try again later.";
      case GeminiProxySource.error:
        return "Sorry, the AI service hit an error. Please try again.";
      case GeminiProxySource.offline:
        return "You're offline. AI Tutor is unavailable — reconnect and try again.";
    }
  }

  /// Grounded mode: the whole NCERT chapter text travels as the first user
  /// turn, the conversation continues on top of it, and the system prompt
  /// forces citations ([p.N]).
  ///
  /// This always uses the proxy. Grounded prompts are token-heavy (~40k tokens)
  /// and the shared proxy handles the cost.
  Future<String> sendGrounded({
    required String prompt,
    required String contextualText,
    required String sourceLabel,
    List<GeminiTurn> history = const [],
  }) async {
    if (!_proxy.isConfigured) {
      return 'AI Tutor is unavailable. Please configure cloud credentials in Settings > Cloud Configuration.';
    }

    // Grounded mode uses a special system prompt that enforces citations
    // The proxy will handle this request with appropriate rate limiting.
    // Prior turns (bounded) are folded in after the reference text so
    // follow-up questions keep their context.
    final lastN = history.length > maxHistoryTurns
        ? history.sublist(history.length - maxHistoryTurns)
        : history;
    final historyText = lastN
        .map(
          (turn) =>
              turn.isUser ? 'Student: ${turn.text}' : 'Tutor: ${turn.text}',
        )
        .join('\n');
    final fullPrompt = historyText.isEmpty
        ? contextualText + '\n\n---\n\nStudent question: ' + prompt
        : contextualText +
              '\n\n---\n\nConversation so far:\n' +
              historyText +
              '\n\nStudent question: ' +
              prompt;

    final result = await _proxy.generate(
      prompt: fullPrompt,
      systemPrompt: groundedSystemPrompt(sourceLabel),
    );

    switch (result.source) {
      case GeminiProxySource.cache:
      case GeminiProxySource.live:
        return result.text;
      case GeminiProxySource.rateLimited:
        return "You've reached the AI limit for a while. Please try again later.";
      case GeminiProxySource.error:
        return "Sorry, the AI service hit an error. Please try again.";
      case GeminiProxySource.offline:
        return "You're offline. AI Tutor is unavailable — reconnect and try again.";
    }
  }

  /// Get a quiz hint for a question. Uses the proxy for shared caching.
  Future<String> getQuizHint(String questionText, String options) async {
    final prompt =
        'I am stuck on this NEET question. Can you give me a small hint? Question: "$questionText" Options: $options. REMEMBER: Do not give the answer.';

    if (!_proxy.isConfigured) {
      return "AI Tutor is unavailable. Please configure cloud credentials in Settings > Cloud Configuration.";
    }

    final result = await _proxy.generate(
      prompt: prompt,
      systemPrompt: _systemPromptFor(ChatMode.quizHint),
    );

    switch (result.source) {
      case GeminiProxySource.cache:
      case GeminiProxySource.live:
        return result.text;
      case GeminiProxySource.rateLimited:
        return "You've reached the AI limit for a while. Please try again later.";
      case GeminiProxySource.error:
        return "Sorry, the AI service hit an error. Please try again.";
      case GeminiProxySource.offline:
        return "You're offline. AI Tutor is unavailable.";
    }
  }

  /// Generate a study plan based on weak topics.
  Future<String> generateStudyPlan(
    List<String> weakTopics,
    int daysAvailable,
  ) async {
    if (!_proxy.isConfigured) {
      return "AI Tutor is unavailable. Please configure cloud credentials in Settings > Cloud Configuration.";
    }

    final topicsList = weakTopics.join(", ");
    final prompt =
        '''Create a personalized NEET study plan for the next $daysAvailable days.
Focus on these weak topics: $topicsList.

Format the response as a day-by-day breakdown like this:
Day 1: Topic Name - Key Concepts
Day 2: Topic Name - Practice Questions
...

Make it practical and achievable for a NEET student.''';

    final result = await _proxy.generate(
      prompt: prompt,
      systemPrompt:
          'You are a NEET expert study planner. Create practical, achievable study plans.',
    );

    switch (result.source) {
      case GeminiProxySource.cache:
      case GeminiProxySource.live:
        return result.text;
      case GeminiProxySource.rateLimited:
        return "You've reached the AI limit for a while. Please try again later.";
      case GeminiProxySource.error:
        return "Sorry, the AI service hit an error. Please try again.";
      case GeminiProxySource.offline:
        return "You're offline. AI Tutor is unavailable.";
    }
  }

  /// Generate questions from text for quiz creation.
  Future<List<Map<String, dynamic>>> generateQuestionsFromText(
    String textChunk,
    String subject,
  ) async {
    if (!_proxy.isConfigured) return [];

    final prompt =
        '''
Generate 5 high-yield NEET entrance exam questions based on the following text from an NCERT textbook.
Text: "$textChunk"
    
Return the response as a JSON array of objects with this EXACT structure:
[
  {
    "questionText": "...",
    "correctAnswer": "...",
    "options": ["A", "B", "C", "D"],
    "type": "mcq", // can be "mcq" or "shortAnswer"
    "difficulty": "easy", // easy, medium, or hard
    "explanation": "...",
    "ncertReference": "Class X, Chapter Y, Page Z"
  }
]
''';

    try {
      final result = await _proxy.generate(
        prompt: prompt,
        systemPrompt:
            'You are an expert NEET question setter. Generate accurate, NCERT-based questions. '
            'For mcq, provide 4 distinct options. For shortAnswer, provide a model answer.',
      );

      if (result.source == GeminiProxySource.offline ||
          result.source == GeminiProxySource.error) {
        return [];
      }

      return _parseGeneratedQuestions(result.text);
    } catch (e) {
      debugPrint('❌ Error generating questions: $e');
      return [];
    }
  }

  /// Parses Gemini's response into a validated list of question maps.
  List<Map<String, dynamic>> _parseGeneratedQuestions(String raw) {
    var text = raw.trim();

    // 1. Strip a ```json ... ``` fence if present.
    final fence = RegExp(r'```(?:json)?\s*([\s\S]*?)```');
    final fenceMatch = fence.firstMatch(text);
    if (fenceMatch != null) {
      text = fenceMatch.group(1)!.trim();
    }

    // 2. Extract the first '[' ... ']' block.
    final start = text.indexOf('[');
    final end = text.lastIndexOf(']');
    if (start == -1 || end == -1 || end <= start) return [];
    final slice = text.substring(start, end + 1);

    Object? decoded;
    try {
      decoded = jsonDecode(slice);
    } catch (e) {
      debugPrint('❌ Invalid JSON from Gemini: $e');
      return [];
    }

    if (decoded is! List) return [];

    final result = <Map<String, dynamic>>[];
    for (final item in decoded) {
      if (item is! Map) continue;

      final questionText = item['questionText'];
      final correctAnswer = item['correctAnswer'];
      if (questionText is! String || questionText.trim().isEmpty) continue;
      if (correctAnswer is! String || correctAnswer.trim().isEmpty) continue;

      final options = item['options'];
      final optionList = options is List
          ? options.whereType<String>().toList()
          : <String>[];
      final type = item['type'] is String
          ? (item['type'] as String).toLowerCase()
          : 'mcq';
      final difficulty = item['difficulty'] is String
          ? (item['difficulty'] as String)
          : 'Medium';

      result.add({
        'questionText': questionText.trim(),
        'correctAnswer': correctAnswer.trim(),
        'options': optionList,
        'type': type,
        'difficulty': difficulty,
        'explanation': item['explanation'] is String ? item['explanation'] : '',
        'ncertReference': item['ncertReference'] is String
            ? item['ncertReference']
            : '',
      });
    }

    return result;
  }

  /// Send a multimodal message (text + image) via the proxy.
  /// Note: The proxy currently only supports text. For multimodal,
  /// this returns a message indicating the feature requires direct API access.
  Future<String> sendMultimodalMessage(String text, List<Part> parts) async {
    if (!_proxy.isConfigured) {
      return "AI Tutor is unavailable. Please configure cloud credentials in Settings > Cloud Configuration.";
    }
    // The proxy currently only supports text. For multimodal (image) analysis,
    // the proxy would need to be updated to accept image data.
    return "Image analysis is currently unavailable via the shared proxy. "
        "Please use the direct API key option or wait for proxy multimodal support.";
  }

  /// Direct-Gemini text generation using a custom system prompt.
  /// Uses the proxy for generation.
  Future<String> generateWithSystemPrompt(
    String text,
    String systemPrompt,
  ) async {
    if (!_proxy.isConfigured) {
      return "AI Tutor is unavailable. Please configure cloud credentials in Settings > Cloud Configuration.";
    }
    final result = await _proxy.generate(
      prompt: text,
      systemPrompt: systemPrompt,
    );

    switch (result.source) {
      case GeminiProxySource.cache:
      case GeminiProxySource.live:
        return result.text;
      case GeminiProxySource.rateLimited:
        return "You've reached the AI limit for a while. Please try again later.";
      case GeminiProxySource.error:
        return "Sorry, the AI service hit an error. Please try again.";
      case GeminiProxySource.offline:
        return "You're offline. AI Tutor is unavailable.";
    }
  }
}
