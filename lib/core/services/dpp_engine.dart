import 'dart:convert';
import 'dart:math';
import 'package:drift/drift.dart';
import '../database/drift_database.dart' as db;
import '../database/question_repository.dart';
import '../models/question_model.dart';
import '../models/learning_recommendation.dart';
import '../services/question_history_service.dart';
import '../services/mastery_service.dart';
import 'exam_engine_service.dart';

/// NEET high-yield chapter weights based on PYQ analysis (questions per year).
/// Higher weight = more likely to appear in NEET, so we boost these chapters.
/// Keys are "Subject:Chapter" to avoid collisions (e.g., Biomolecules appears in both Bio & Chem).
const Map<String, int> _neetChapterWeights = {
  // Biology - High yield (10-12 questions/year)
  'Biology:Human Physiology': 12,
  'Biology:Plant Physiology': 10,
  'Biology:Genetics and Evolution': 10,
  'Biology:Ecology': 9,
  'Biology:Cell Biology': 8,
  'Biology:Biotechnology': 7,
  'Biology:Human Reproduction': 7,
  'Biology:Plant Reproduction': 6,
  'Biology:Microbes in Human Welfare': 5,
  'Biology:Biomolecules': 8,

  // Physics - High yield (8-10 questions/year)
  'Physics:Mechanics': 10,
  'Physics:Electrodynamics': 9,
  'Physics:Modern Physics': 8,
  'Physics:Optics': 7,
  'Physics:Thermodynamics': 7,
  'Physics:Waves': 6,
  'Physics:SHM': 5,
  'Physics:Semiconductors': 6,
  'Physics:Communication Systems': 4,

  // Chemistry - High yield (8-10 questions/year)
  'Chemistry:Chemical Bonding': 10,
  'Chemistry:Coordination Compounds': 8,
  'Chemistry:p-Block Elements': 8,
  'Chemistry:d- and f-Block Elements': 7,
  'Chemistry:Organic Chemistry - Basic Principles': 9,
  'Chemistry:Hydrocarbons': 8,
  'Chemistry:Alcohols, Phenols, Ethers': 7,
  'Chemistry:Aldehydes, Ketones, Carboxylic Acids': 7,
  'Chemistry:Biomolecules': 6,
  'Chemistry:Polymers': 5,
  'Chemistry:Chemistry in Everyday Life': 4,
  'Chemistry:Electrochemistry': 7,
  'Chemistry:Chemical Kinetics': 6,
  'Chemistry:Surface Chemistry': 5,
  'Chemistry:Solutions': 6,
  'Chemistry:Solid State': 5,
  'Chemistry:Thermodynamics': 7,
  'Chemistry:Equilibrium': 7,
};

/// Configuration for a single Daily Practice Paper (DPP).
class DppConfig {
  /// Subjects to include. Use a list of 1–3 subjects for a mixed DPP, or a
  /// single subject for a subject-specific drill.
  final List<String> subjects;
  final String? chapterId;
  final String? topicId;
  final int totalQuestions;
  final int durationMinutes;
  final int easyPercent;
  final int mediumPercent;
  final int hardPercent;
  final bool includeWeakTopics;

  /// Subject weights for multi-subject DPP. Keys are subject names, values are
  /// proportional weights (e.g., {'Physics': 45, 'Chemistry': 45, 'Biology': 90}).
  /// If null, defaults to equal distribution across subjects.
  final Map<String, int>? subjectWeights;

  /// Enable chapter frequency weighting based on NEET PYQ analysis.
  /// High-yield chapters get boosted probability.
  final bool useChapterWeights;

  /// Enable concept deduplication - avoid same concept questions in one DPP.
  final bool deduplicateConcepts;

  /// Enable adaptive difficulty - increase difficulty if student performs well.
  final bool adaptiveDifficulty;

  /// Student's recent accuracy (0.0-1.0) for adaptive difficulty.
  final double? recentAccuracy;

  const DppConfig({
    this.subjects = const ['Physics', 'Chemistry', 'Biology'],
    this.chapterId,
    this.topicId,
    this.totalQuestions = 20,
    this.durationMinutes = 20,
    this.easyPercent = 30,
    this.mediumPercent = 50,
    this.hardPercent = 20,
    this.includeWeakTopics = true,
    this.subjectWeights,
    this.useChapterWeights = true,
    this.deduplicateConcepts = true,
    this.adaptiveDifficulty = false,
    this.recentAccuracy,
  });

  /// Legacy single-subject constructor for backward compatibility.
  factory DppConfig.single({
    required String subject,
    String? chapterId,
    String? topicId,
    int totalQuestions = 20,
    int durationMinutes = 20,
    bool includeWeakTopics = true,
    bool useChapterWeights = true,
    bool deduplicateConcepts = true,
  }) {
    return DppConfig(
      subjects: [subject],
      chapterId: chapterId,
      topicId: topicId,
      totalQuestions: totalQuestions,
      durationMinutes: durationMinutes,
      includeWeakTopics: includeWeakTopics,
      useChapterWeights: useChapterWeights,
      deduplicateConcepts: deduplicateConcepts,
    );
  }

  factory DppConfig.fromRecommendation(
    LearningRecommendation recommendation, {
    int totalQuestions = 15,
    int durationMinutes = 15,
  }) {
    final isSpeedDrill =
        recommendation.primaryAction == LearningActionType.speedDrill;
    final isRevision =
        recommendation.primaryAction == LearningActionType.revise;
    return DppConfig(
      subjects: [recommendation.subject],
      chapterId: recommendation.chapterId,
      topicId: recommendation.topicId,
      totalQuestions: totalQuestions,
      durationMinutes: durationMinutes,
      easyPercent: isSpeedDrill ? 45 : (isRevision ? 40 : 30),
      mediumPercent: isSpeedDrill ? 45 : 45,
      hardPercent: isSpeedDrill ? 10 : 15,
      includeWeakTopics: true,
      adaptiveDifficulty: true,
      recentAccuracy: recommendation.mastery / 100,
    );
  }

  /// NEET 2025 pattern multi-subject DPP factory.
  /// Creates a balanced paper: Physics 45, Chemistry 45, Botany 45, Zoology 45.
  factory DppConfig.neetPattern({
    int totalQuestions = 180,
    int durationMinutes = 180,
    bool includeWeakTopics = true,
    bool useChapterWeights = true,
    bool deduplicateConcepts = true,
  }) {
    return DppConfig(
      subjects: const ['Physics', 'Chemistry', 'Botany', 'Zoology'],
      totalQuestions: totalQuestions,
      durationMinutes: durationMinutes,
      includeWeakTopics: includeWeakTopics,
      useChapterWeights: useChapterWeights,
      deduplicateConcepts: deduplicateConcepts,
      subjectWeights: const {
        'Physics': 45,
        'Chemistry': 45,
        'Botany': 45,
        'Zoology': 45,
      },
    );
  }

  /// Mixed subject DPP with custom weights.
  factory DppConfig.mixed({
    required List<String> subjects,
    required Map<String, int> weights,
    int totalQuestions = 60,
    int durationMinutes = 60,
    bool includeWeakTopics = true,
    bool useChapterWeights = true,
    bool deduplicateConcepts = true,
  }) {
    return DppConfig(
      subjects: subjects,
      totalQuestions: totalQuestions,
      durationMinutes: durationMinutes,
      includeWeakTopics: includeWeakTopics,
      useChapterWeights: useChapterWeights,
      deduplicateConcepts: deduplicateConcepts,
      subjectWeights: weights,
    );
  }

  int get subjectCount => subjects.length;
}

/// Result of a generated DPP set.
class DppResult {
  final db.DppSet set;
  final List<Question> questions;
  final Map<String, List<Question>> questionsBySubject;
  final int requestedQuestions;

  bool get isShortage => questions.length < requestedQuestions;

  DppResult({
    required this.set,
    required this.questions,
    required this.questionsBySubject,
    required this.requestedQuestions,
  });
}

/// Tracks the live state of an in-progress DPP attempt.
class DppAttemptState {
  final DppResult result;
  final Map<int, String?> answersByIndex;
  final Map<int, int> secondsPerQuestion;
  final DateTime startedAt;
  final int durationSeconds;
  int get elapsedSeconds => DateTime.now().difference(startedAt).inSeconds;
  int get remainingSeconds => durationSeconds - elapsedSeconds;

  DppAttemptState({
    required this.result,
    required this.durationSeconds,
    Map<int, String?>? answersByIndex,
    Map<int, int>? secondsPerQuestion,
  }) : answersByIndex = answersByIndex ?? {},
       secondsPerQuestion = secondsPerQuestion ?? {},
       startedAt = DateTime.now();
}

/// Generates Daily Practice Papers (DPP) by sampling from the local question
/// bank, excluding recently seen questions, and biasing toward weak topics when
/// configured.
class DppEngine {
  final db.AppDatabase _db;
  final QuestionRepository _questionRepo;
  final QuestionHistoryService _history;
  final MasteryService _mastery;
  final Random _random;
  final int _userId;

  DppEngine(
    this._db,
    this._questionRepo,
    this._history,
    this._mastery, {
    Random? random,
    int userId = -1,
  }) : _random = random ?? Random(),
       _userId = userId;

  /// Cooldown days per difficulty level.
  static const Map<String, int> _cooldownDays = {
    'Easy': 1,
    'Medium': 3,
    'Hard': 7,
  };

  /// Normalizes difficulty string to standard values.
  static String _normalizeDifficulty(String difficulty) {
    final d = difficulty.trim().toLowerCase();
    if (d == 'easy' || d == 'simple') return 'Easy';
    if (d == 'medium' || d == 'moderate' || d == 'avg' || d == 'average') {
      return 'Medium';
    }
    if (d == 'hard' || d == 'difficult' || d == 'tough') return 'Hard';
    return 'Medium'; // default fallback
  }

  static String _normalizeSubject(String subject) {
    final value = subject.trim().toLowerCase();
    if (value == 'botany' || value == 'zoology' || value == 'biology') {
      return 'biology';
    }
    return value;
  }

  static bool _matchesSubject(String actual, String requested) =>
      _normalizeSubject(actual) == _normalizeSubject(requested);

  static bool _matchesWeightedSubject(String actual, String requested) {
    final a = actual.trim().toLowerCase();
    final r = requested.trim().toLowerCase();
    if (r == 'botany' || r == 'zoology') return a == r;
    return _matchesSubject(actual, requested);
  }

  bool _matchesRequestedPaper(List<db.DppQuestion> saved, DppConfig config) {
    if (saved.length != config.totalQuestions || saved.isEmpty) return false;
    for (final row in saved) {
      if (!config.subjects.any((s) => _matchesSubject(row.subject, s)))
        return false;
      if (config.chapterId != null &&
          config.chapterId!.isNotEmpty &&
          row.chapter != config.chapterId)
        return false;
      if (config.topicId != null &&
          config.topicId!.isNotEmpty &&
          row.topicId != config.topicId)
        return false;
    }
    return true;
  }

  /// Returns topic IDs sorted by ascending mastery (weakest first) for the
  /// given subjects, using the [MasteryService].
  Future<List<String>> _getWeakTopicIds(List<String> subjects) async {
    return _mastery.weakTopicIds(subjects, limit: 20);
  }

  /// Generates a DPP for today. If one already exists for the given config,
  /// returns the existing set (unless [forceRefresh] is true).
  Future<DppResult> generate(
    DppConfig config, {
    bool forceRefresh = false,
  }) async {
    final primarySubject = config.subjects.first;
    final existing = await _db.getTodayDppSet(primarySubject, userId: _userId);
    if (existing != null && !forceRefresh) {
      final savedQuestions = await _db.getDppQuestions(existing.id);
      if (_matchesRequestedPaper(savedQuestions, config)) {
        // A day holds a single paper per subject. Reuse it (completed or not)
        // when the same paper is requested — regenerating would just churn the
        // row without giving the candidate anything new.
        final questions = savedQuestions
            .map(
              (q) => Question(
                id: q.questionId,
                subject: q.subject,
                chapter: q.chapter,
                topic: q.topic,
                topicId: q.topicId,
                questionText: q.questionText,
                options: _decodeOptions(q.options),
                correctAnswer: q.correctAnswer,
                explanation: q.explanation,
                year: q.year,
                difficulty: q.difficulty,
                tags: const [],
                type: 'MCQ',
              ),
            )
            .toList();
        return DppResult(
          set: existing,
          questions: questions,
          questionsBySubject: _groupBySubject(questions),
          requestedQuestions: config.totalQuestions,
        );
      }
    }

    final excludedIds = await _history.getRecentSeenQuestionIds();
    // Compute the weak-topic set once and hand it to the sampler: the bias
    // must be applied where selection happens, because samplers shuffle the
    // pool (a pool-level ordering alone is cancelled and the bias becomes a
    // no-op).
    final weakTopicIds = config.includeWeakTopics
        ? (await _getWeakTopicIds(config.subjects)).toSet()
        : const <String>{};
    final pool = await _buildPool(config, excludedIds);
    final selected = _sample(
      pool,
      config.totalQuestions,
      config,
      weakTopicIds: weakTopicIds,
    );

    // Persist the DPP set.
    final today = DateTime.now();
    final dateStr =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final base = db.DppSetsCompanion.insert(
      userId: _userId,
      date: dateStr,
      subject: primarySubject,
      totalQuestions: selected.length,
      durationMinutes: Value(config.durationMinutes),
    );
    final companion = base.copyWith(
      chapterId: config.chapterId == null
          ? const Value.absent()
          : Value<String?>(config.chapterId!),
      topicId: config.topicId == null
          ? const Value.absent()
          : Value<String?>(config.topicId!),
    );
    late int setId;
    await _db.transaction(() async {
      // One set per (user, day, subject). A refresh — or a different paper on
      // the same day — replaces today's set; leaving the old row behind would
      // make `getTodayDppSet`'s single-row lookup throw.
      if (existing != null) {
        await _db.deleteDppSet(existing.id);
      }
      setId = await _db.insertDppSet(companion);
      final dppQuestions = selected
          .map(
            (q) => db.DppQuestionsCompanion.insert(
              userId: _userId,
              dppSetId: Value<int?>(setId),
              questionId: q.id,
              subject: q.subject,
              chapter: q.chapter,
              topic: q.topic,
              topicId: q.topicId,
              difficulty: q.difficulty,
              questionText: q.questionText,
              options: jsonEncode(q.options),
              correctAnswer: q.correctAnswer,
              explanation: Value(q.explanation),
              year: Value(q.year),
            ),
          )
          .toList();
      await _db.insertDppQuestions(dppQuestions);
    });

    final savedSet = db.DppSet(
      id: setId,
      userId: _userId,
      date: dateStr,
      subject: primarySubject,
      chapterId: config.chapterId,
      topicId: config.topicId,
      totalQuestions: selected.length,
      durationMinutes: config.durationMinutes,
      correctCount: 0,
      incorrectCount: 0,
      unattemptedCount: 0,
      timeSpentSeconds: 0,
      isCompleted: false,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    return DppResult(
      set: savedSet,
      questions: selected,
      questionsBySubject: _groupBySubject(selected),
      requestedQuestions: config.totalQuestions,
    );
  }

  Future<List<Question>> _buildPool(
    DppConfig config,
    Set<String> excludedIds,
  ) async {
    // Answer-review gate: only questions whose stored correctAnswer resolves
    // to one of their options can be served, so a garbled or bad row can never
    // be graded against. validatePool also drops empty text / <2 options.
    final all = ExamEngineService.validatePool(
      await _questionRepo.getAllQuestionsFromDb(),
    );
    var pool = all
        .where(
          (q) => config.subjects.any(
            (requested) => _matchesSubject(q.subject, requested),
          ),
        )
        .toList();

    // Exclude recently seen questions (full history).
    if (excludedIds.isNotEmpty) {
      pool = pool.where((q) => !excludedIds.contains(q.id)).toList();
    }

    // Exclude questions in cooldown period based on difficulty.
    final cooldownIds = await _getCooldownQuestionIds(config.subjects);
    if (cooldownIds.isNotEmpty) {
      pool = pool.where((q) => !cooldownIds.contains(q.id)).toList();
    }

    // If too few unseen questions remain, relax the seen-question exclusion
    // to avoid a short/empty paper. Cooldown exclusions always stay.
    if (pool.length < config.totalQuestions ~/ 2) {
      pool = all
          .where(
            (q) => config.subjects.any(
              (requested) => _matchesSubject(q.subject, requested),
            ),
          )
          .toList();
      if (cooldownIds.isNotEmpty) {
        pool = pool.where((q) => !cooldownIds.contains(q.id)).toList();
      }
    }

    // Apply chapter/topic restrictions after relaxation so a recovery path can
    // never leak questions from outside the requested drill.
    if (config.chapterId != null && config.chapterId!.isNotEmpty) {
      pool = pool.where((q) => q.chapter == config.chapterId).toList();
    }
    if (config.topicId != null && config.topicId!.isNotEmpty) {
      pool = pool.where((q) => q.topicId == config.topicId).toList();
    }

    // Apply chapter frequency weighting (NEET PYQ-based boost).
    if (config.useChapterWeights) {
      pool = _applyChapterWeights(pool);
    }

    return pool;
  }

  /// Orders candidates so weak-topic questions come first, each group
  /// internally shuffled. This is where the documented "weak topics first"
  /// bias is actually applied — samplers shuffle buckets, so any ordering
  /// imposed only on the pool would be cancelled.
  List<Question> _orderedWeakFirst(
    List<Question> candidates,
    Set<String> weakTopicIds,
  ) {
    if (weakTopicIds.isEmpty) {
      return (List<Question>.from(candidates))..shuffle(_random);
    }
    final weak = <Question>[];
    final rest = <Question>[];
    for (final q in candidates) {
      if (weakTopicIds.contains(q.topicId)) {
        weak.add(q);
      } else {
        rest.add(q);
      }
    }
    weak.shuffle(_random);
    rest.shuffle(_random);
    return [...weak, ...rest];
  }

  /// Applies NEET chapter frequency weights to boost high-yield chapters.
  /// NEET yield weight for a question, 1 when the chapter is not in the table.
  ///
  /// The table is keyed `"Subject:Chapter"` so a chapter name that exists in
  /// two subjects (Biomolecules is in both Biology and Chemistry) can carry
  /// different weights. The lookup used to pass the bare `q.chapter` alone,
  /// which never matched any key and silently degraded every question to
  /// weight 1 — making chapter weighting a complete no-op.
  int _chapterWeight(Question q) {
    final qualified = _neetChapterWeights['${q.subject}:${q.chapter}'];
    if (qualified != null) return qualified;
    // Fall back to a bare chapter key for any entry added without a subject.
    return _neetChapterWeights[q.chapter] ?? 1;
  }

  /// Questions from high-yield chapters get duplicated in the pool to increase
  /// their selection probability proportionally.
  List<Question> _applyChapterWeights(List<Question> pool) {
    final weightedPool = <Question>[];
    for (final q in pool) {
      final weight = _chapterWeight(q);
      // Add the question multiple times based on weight (capped at 3x for performance)
      final copies = weight.clamp(1, 3);
      for (int i = 0; i < copies; i++) {
        weightedPool.add(q);
      }
    }
    return weightedPool;
  }

  /// Gets question IDs that are in cooldown period based on their difficulty.
  /// Easy: 1 day, Medium: 3 days, Hard: 7 days since last attempt.
  Future<Set<String>> _getCooldownQuestionIds(List<String> subjects) async {
    final attempts = await _db.getAllQuizAttempts(userId: _userId);
    final cooldownIds = <String>{};
    final now = DateTime.now();

    // Build a map of questionId -> difficulty from the questions table
    final questionDifficulties = <String, String>{};
    for (final subject in subjects) {
      final questions = await _questionRepo.getQuestionsBySubject(subject);
      for (final q in questions) {
        questionDifficulties[q.id] = q.difficulty;
      }
    }

    for (final attempt in attempts) {
      if (!subjects.any((s) => _matchesSubject(attempt.subject, s))) continue;
      final raw = attempt.questionIds;
      if (raw == null || raw.isEmpty) continue;
      try {
        final list = (jsonDecode(raw) as List).cast<String>();
        final daysSinceAttempt = now.difference(attempt.attemptedAt).inDays;

        for (final qId in list) {
          final difficulty = questionDifficulties[qId] ?? 'Medium';
          final normalizedDiff = _normalizeDifficulty(difficulty);
          final cooldownDays = _cooldownDays[normalizedDiff] ?? 3;

          if (daysSinceAttempt < cooldownDays) {
            cooldownIds.add(qId);
          }
        }
      } on FormatException {
        // ignore malformed JSON
      }
    }
    return cooldownIds;
  }

  List<Question> _sample(
    List<Question> pool,
    int count,
    DppConfig config, {
    Set<String> weakTopicIds = const <String>{},
  }) {
    if (pool.isEmpty) return [];

    // If subject weights are specified, sample per subject
    if (config.subjectWeights != null && config.subjectWeights!.isNotEmpty) {
      return _sampleBySubject(pool, count, config, weakTopicIds: weakTopicIds);
    }

    // Otherwise, use difficulty-based sampling
    final shuffled = List<Question>.from(pool)..shuffle(_random);

    // Apply adaptive difficulty if enabled and student is performing well
    int easy = count * config.easyPercent ~/ 100;
    int medium = count * config.mediumPercent ~/ 100;
    int hard = count - easy - medium;
    if (config.adaptiveDifficulty && config.recentAccuracy != null) {
      if (config.recentAccuracy! >= 0.8) {
        // Student scoring 80%+ - shift toward harder questions
        easy = (easy * 0.5).round();
        medium = (medium * 0.7).round();
        hard = count - easy - medium;
      } else if (config.recentAccuracy! <= 0.4) {
        // Student struggling - shift toward easier questions
        hard = (hard * 0.5).round();
        medium = (medium * 0.8).round();
        easy = count - medium - hard;
      }
    }

    final buckets = <List<Question>>[
      shuffled
          .where((q) => _normalizeDifficulty(q.difficulty) == 'Easy')
          .toList(),
      shuffled
          .where((q) => _normalizeDifficulty(q.difficulty) == 'Medium')
          .toList(),
      shuffled
          .where((q) => _normalizeDifficulty(q.difficulty) == 'Hard')
          .toList(),
    ];

    final picked = <Question>[];
    final pickedIds = <String>{};
    final usedConcepts = <String>{};
    final targets = [easy, medium, hard];

    for (int i = 0; i < 3; i++) {
      var taken = 0;
      for (final q in _orderedWeakFirst(buckets[i], weakTopicIds)) {
        if (taken >= targets[i]) break;
        if (!pickedIds.add(q.id)) continue;
        // Concept deduplication: skip if we already have a question with same concept
        if (config.deduplicateConcepts && _hasConceptOverlap(q, usedConcepts)) {
          pickedIds.remove(q.id);
          continue;
        }
        picked.add(q);
        _addQuestionConcepts(q, usedConcepts);
        taken++;
      }
    }

    // Backfill if we're short.
    if (picked.length < count) {
      final remaining = _orderedWeakFirst(
        pool.where((q) => !pickedIds.contains(q.id)).toList(),
        weakTopicIds,
      );
      for (final q in remaining) {
        if (picked.length >= count) break;
        if (!pickedIds.add(q.id)) continue;
        if (config.deduplicateConcepts && _hasConceptOverlap(q, usedConcepts)) {
          pickedIds.remove(q.id);
          continue;
        }
        picked.add(q);
        _addQuestionConcepts(q, usedConcepts);
      }
    }

    return picked.take(count).toList();
  }

  /// Checks if a question shares concepts with already picked questions.
  /// Uses tags field as proxy for concepts.
  bool _hasConceptOverlap(Question q, Set<String> usedConcepts) {
    final questionConcepts = q.tags.map((t) => t.toLowerCase()).toSet();
    return questionConcepts.any((c) => usedConcepts.contains(c));
  }

  /// Adds question's concepts to the used set.
  void _addQuestionConcepts(Question q, Set<String> usedConcepts) {
    for (final tag in q.tags) {
      usedConcepts.add(tag.toLowerCase());
    }
  }

  List<Question> _sampleBySubject(
    List<Question> pool,
    int totalCount,
    DppConfig config, {
    Set<String> weakTopicIds = const <String>{},
  }) {
    final weights = config.subjectWeights!;
    final picked = <Question>[];
    final pickedIds = <String>{};
    final usedConcepts = <String>{};
    final subjectPools = <String, List<Question>>{};
    final subjectPickedCount = <String, int>{};

    // Group pool by subject
    for (final subject in config.subjects) {
      subjectPools[subject] = pool
          .where((q) => _matchesWeightedSubject(q.subject, subject))
          .toList();
      subjectPickedCount[subject] = 0;
    }

    // Calculate target count per subject based on weights
    final totalWeight = weights.values.fold(0, (sum, w) => sum + w);
    final targets = <String, int>{};
    var allocated = 0;
    for (int i = 0; i < config.subjects.length; i++) {
      final subject = config.subjects[i];
      final weight =
          weights[subject] ?? (totalWeight ~/ config.subjects.length);
      int target;
      if (i == config.subjects.length - 1) {
        target = totalCount - allocated;
      } else {
        target = (totalCount * weight / totalWeight).round();
      }
      targets[subject] = target;
      allocated += target;
    }

    // Sample per subject with difficulty balance
    for (final subject in config.subjects) {
      final target = targets[subject] ?? 0;
      final subjectPool = subjectPools[subject] ?? [];

      if (subjectPool.isEmpty) continue;

      final shuffled = List<Question>.from(subjectPool)..shuffle(_random);

      // Apply adaptive difficulty per subject
      int easy = target * config.easyPercent ~/ 100;
      int medium = target * config.mediumPercent ~/ 100;
      int hard = target - easy - medium;
      if (config.adaptiveDifficulty && config.recentAccuracy != null) {
        if (config.recentAccuracy! >= 0.8) {
          easy = (easy * 0.5).round();
          medium = (medium * 0.7).round();
          hard = target - easy - medium;
        } else if (config.recentAccuracy! <= 0.4) {
          hard = (hard * 0.5).round();
          medium = (medium * 0.8).round();
          easy = target - medium - hard;
        }
      }

      final buckets = <List<Question>>[
        shuffled
            .where((q) => _normalizeDifficulty(q.difficulty) == 'Easy')
            .toList(),
        shuffled
            .where((q) => _normalizeDifficulty(q.difficulty) == 'Medium')
            .toList(),
        shuffled
            .where((q) => _normalizeDifficulty(q.difficulty) == 'Hard')
            .toList(),
      ];

      final targetsPerDiff = [easy, medium, hard];
      for (int i = 0; i < 3; i++) {
        var taken = 0;
        for (final q in _orderedWeakFirst(buckets[i], weakTopicIds)) {
          if (taken >= targetsPerDiff[i]) break;
          if (pickedIds.contains(q.id)) continue;
          // Concept deduplication
          if (config.deduplicateConcepts &&
              _hasConceptOverlap(q, usedConcepts)) {
            continue;
          }
          picked.add(q);
          pickedIds.add(q.id);
          _addQuestionConcepts(q, usedConcepts);
          taken++;
          subjectPickedCount[subject] = (subjectPickedCount[subject] ?? 0) + 1;
        }
      }

      // Backfill if short for this subject
      final currentSubjectCount = subjectPickedCount[subject] ?? 0;
      if (currentSubjectCount < target) {
        final remaining = _orderedWeakFirst(
          subjectPool.where((q) => !pickedIds.contains(q.id)).toList(),
          weakTopicIds,
        );
        final needed = target - currentSubjectCount;
        var backfillTaken = 0;
        for (final q in remaining) {
          if (backfillTaken >= needed) break;
          if (pickedIds.contains(q.id)) continue;
          if (config.deduplicateConcepts &&
              _hasConceptOverlap(q, usedConcepts)) {
            continue;
          }
          picked.add(q);
          pickedIds.add(q.id);
          _addQuestionConcepts(q, usedConcepts);
          backfillTaken++;
        }
        subjectPickedCount[subject] = currentSubjectCount + backfillTaken;
      }
    }

    // If still short overall, backfill from all subjects
    if (picked.length < totalCount) {
      final remaining = _orderedWeakFirst(
        pool.where((q) => !pickedIds.contains(q.id)).toList(),
        weakTopicIds,
      );
      for (final q in remaining) {
        if (picked.length >= totalCount) break;
        if (config.deduplicateConcepts && _hasConceptOverlap(q, usedConcepts)) {
          continue;
        }
        picked.add(q);
        pickedIds.add(q.id);
        _addQuestionConcepts(q, usedConcepts);
      }
    }

    // Shuffle the final picked list to mix subjects
    picked.shuffle(_random);
    return picked.take(totalCount).toList();
  }

  static Map<String, List<Question>> _groupBySubject(List<Question> questions) {
    final map = <String, List<Question>>{};
    for (final q in questions) {
      map.putIfAbsent(q.subject, () => []).add(q);
    }
    return map;
  }

  static List<String> _decodeOptions(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) return decoded.map((e) => e.toString()).toList();
    } on FormatException {
      // fall through
    }
    return raw
        .split('|||')
        .where((e) => e.trim().isNotEmpty)
        .map((e) => e.trim())
        .toList();
  }
}
