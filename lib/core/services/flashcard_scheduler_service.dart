import 'dart:convert';

import 'package:fsrs/fsrs.dart' as fsrs;

/// FSRS-backed review scheduling for flashcards.
///
/// The JSON card state is stored with each local flashcard, while the legacy
/// SM-2 columns remain populated for old app surfaces and older saved decks.
class FlashcardSchedulerService {
  static const double desiredRetention = 0.9;
  static const int maxIntervalDays = 36500;

  static final fsrs.Scheduler _scheduler = fsrs.Scheduler(
    desiredRetention: desiredRetention,
    learningSteps: const [Duration(minutes: 1), Duration(minutes: 10)],
    relearningSteps: const [Duration(minutes: 10)],
    maximumInterval: maxIntervalDays,
    enableFuzzing: true,
  );
}

enum FlashcardRating { again, hard, good, easy }

const int MAX_INTERVAL_DAYS = 60;

class FlashcardScheduleResult {
  const FlashcardScheduleResult({
    required this.box,
    required this.easeFactor,
    required this.intervalDays,
    required this.repetitions,
    required this.lapses,
    required this.dueAt,
    required this.fsrsState,
    required this.failedReviews,
  });

  final int box;
  final double easeFactor;
  final int intervalDays;
  final int repetitions;
  final int lapses;
  final DateTime dueAt;
  final String fsrsState;
  final int failedReviews;
}

class FlashcardScheduler {
  /// Uses the upstream FSRS scheduler with Anki-compatible 1m/10m learning
  /// steps, 90% desired retention, and a long interval cap.
  static FlashcardScheduleResult review({
    required FlashcardRating rating,
    required String cardId,
    String? fsrsState,
    int box = 0,
    double easeFactor = 2.5,
    int intervalDays = 0,
    int repetitions = 0,
    int lapses = 0,
    int failedReviews = 0,
    DateTime? lastReviewedAt,
    DateTime? now,
  }) {
    final time = (now ?? DateTime.now()).toUtc();
    final card = _restoreCard(
      cardId: cardId,
      serialized: fsrsState,
      legacyIntervalDays: intervalDays,
      legacyEaseFactor: easeFactor,
      lastReviewedAt: lastReviewedAt,
      now: time,
    );

    final fsrsRating = switch (rating) {
      FlashcardRating.again => fsrs.Rating.again,
      FlashcardRating.hard => fsrs.Rating.hard,
      FlashcardRating.good => fsrs.Rating.good,
      FlashcardRating.easy => fsrs.Rating.easy,
    };
    
    final result = FlashcardSchedulerService._scheduler.reviewCard(card, fsrsRating, reviewDateTime: time);
    final reviewed = result.card;
    final reviewLog = result.reviewLog;
    
    final interval = reviewed.due.difference(time).inSeconds <= 0
        ? 0
        : reviewed.due.difference(time).inDays.clamp(0, MAX_INTERVAL_DAYS);
    final didFail = rating == FlashcardRating.again;

    return FlashcardScheduleResult(
      box: reviewed.state.value,
      easeFactor: reviewed.difficulty ?? easeFactor,
      intervalDays: interval,
      repetitions: repetitions + 1,
      lapses: lapses + (didFail ? 1 : 0),
      dueAt: reviewed.due.toLocal(),
      fsrsState: jsonEncode(reviewed.toMap()),
      failedReviews: failedReviews + (didFail ? 1 : 0),
    );
  }

  static fsrs.Card _restoreCard({
    required String cardId,
    required String? serialized,
    required int legacyIntervalDays,
    required double legacyEaseFactor,
    required DateTime? lastReviewedAt,
    required DateTime now,
  }) {
    if (serialized != null && serialized.isNotEmpty) {
      try {
        return fsrs.Card.fromMap(
          Map<String, dynamic>.from(jsonDecode(serialized) as Map),
        );
      } catch (_) {
        // Recover from malformed state by reconstructing from legacy columns.
      }
    }

    final isReview = legacyIntervalDays > 0 || lastReviewedAt != null;
    final id = cardId.codeUnits.fold<int>(
      0x811c9dc5,
      (hash, unit) => ((hash ^ unit) * 0x01000193) & 0x7fffffff,
    );
    final fsrsDifficulty =
        (10 - ((legacyEaseFactor - 1.3) / (3.0 - 1.3) * 9))
            .clamp(1.0, 10.0)
            .toDouble();

    return fsrs.Card(
      cardId: id,
      state: isReview ? fsrs.State.review : fsrs.State.learning,
      stability: isReview ? legacyIntervalDays.toDouble().clamp(0.1, 36500) : null,
      difficulty: isReview ? fsrsDifficulty : null,
      due: now,
      lastReview: lastReviewedAt?.toUtc(),
    );
  }

  static bool isDue(DateTime dueAt, {DateTime? now}) =>
      !dueAt.isAfter(now ?? DateTime.now());
}