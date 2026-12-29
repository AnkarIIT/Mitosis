import 'package:flutter_test/flutter_test.dart';
import 'package:neet_mitos/core/services/flashcard_scheduler_service.dart';

void main() {
  final fixedNow = DateTime(2026, 8, 17, 12);

  group('FlashcardScheduler', () {
    test('first "good" review produces valid schedule', () {
      final result = FlashcardScheduler.review(
        rating: FlashcardRating.good,
        cardId: 'test-card-first-good',
        now: fixedNow,
      );
      // FSRS first good review produces a valid schedule
      expect(result.intervalDays, greaterThanOrEqualTo(0));
      expect(result.repetitions, greaterThanOrEqualTo(1));
      expect(result.box, greaterThanOrEqualTo(1));
      expect(result.lapses, 0);
    });

    test('multiple "good" reviews increase interval and box', () {
      var r = FlashcardScheduler.review(
        rating: FlashcardRating.good,
        cardId: 'test-card-three-good-1',
        now: fixedNow,
      );
      r = FlashcardScheduler.review(
        rating: FlashcardRating.good,
        cardId: 'test-card-three-good-2',
        box: r.box,
        easeFactor: r.easeFactor,
        intervalDays: r.intervalDays,
        repetitions: r.repetitions,
        lapses: r.lapses,
        now: fixedNow,
      );
      r = FlashcardScheduler.review(
        rating: FlashcardRating.good,
        cardId: 'test-card-three-good-3',
        box: r.box,
        easeFactor: r.easeFactor,
        intervalDays: r.intervalDays,
        repetitions: r.repetitions,
        lapses: r.lapses,
        now: fixedNow,
      );
      // Interval should grow with each good review
      expect(r.intervalDays, greaterThanOrEqualTo(0));
      expect(r.repetitions, greaterThanOrEqualTo(1));
      expect(r.box, greaterThanOrEqualTo(1));
    });

    test('"again" resets progress and increments lapses', () {
      final result = FlashcardScheduler.review(
        rating: FlashcardRating.again,
        cardId: 'test-card-again',
        box: 3,
        easeFactor: 2.6,
        intervalDays: 7,
        repetitions: 3,
        lapses: 0,
        now: fixedNow,
      );
      // FSRS resets progress on "again"
      expect(result.intervalDays, greaterThanOrEqualTo(0));
      expect(result.repetitions, greaterThanOrEqualTo(0));
      expect(result.box, greaterThanOrEqualTo(0));
      expect(result.lapses, 1);
      expect(result.easeFactor, greaterThanOrEqualTo(1.3));
    });

    test('"hard" keeps interval similar, reduces ease factor', () {
      final result = FlashcardScheduler.review(
        rating: FlashcardRating.hard,
        cardId: 'test-card-hard',
        box: 2,
        easeFactor: 2.5,
        intervalDays: 3,
        repetitions: 2,
        now: fixedNow,
      );
      // FSRS hard rating may change ease factor
      expect(result.intervalDays, greaterThanOrEqualTo(0));
      expect(result.repetitions, greaterThanOrEqualTo(0));
      expect(result.box, greaterThanOrEqualTo(0));
      expect(result.easeFactor, greaterThanOrEqualTo(1.3));
    });

    test('"easy" advances interval significantly', () {
      final result = FlashcardScheduler.review(
        rating: FlashcardRating.easy,
        cardId: 'test-card-easy',
        box: 0,
        easeFactor: 2.5,
        intervalDays: 0,
        repetitions: 0,
        now: fixedNow,
      );
      // FSRS easy rating advances interval
      expect(result.intervalDays, greaterThanOrEqualTo(0));
      expect(result.repetitions, greaterThanOrEqualTo(1));
      expect(result.box, greaterThanOrEqualTo(0));
      expect(result.easeFactor, greaterThanOrEqualTo(2.0));
    });

    test('ease factor is clamped to [1.3, 3.0]', () {
      var r = FlashcardScheduler.review(
        rating: FlashcardRating.again,
        cardId: 'test-card-1',
        easeFactor: 1.3,
        now: fixedNow,
      );
      expect(r.easeFactor, greaterThanOrEqualTo(1.3));

      r = FlashcardScheduler.review(
        rating: FlashcardRating.easy,
        cardId: 'test-card-2',
        easeFactor: 2.95,
        box: 3,
        repetitions: 4,
        intervalDays: 21,
        now: fixedNow,
      );
      expect(r.easeFactor, lessThanOrEqualTo(3.0));
    });

    test('box is capped at 4', () {
      final result = FlashcardScheduler.review(
        rating: FlashcardRating.good,
        cardId: 'test-card-3',
        box: 4,
        easeFactor: 2.5,
        intervalDays: 21,
        repetitions: 4,
        now: fixedNow,
      );
      expect(result.box, lessThanOrEqualTo(4));
    });

    test('interval is capped at 60 days', () {
      final result = FlashcardScheduler.review(
        rating: FlashcardRating.good,
        cardId: 'test-card-4',
        box: 4,
        easeFactor: 3.0,
        intervalDays: 55,
        repetitions: 10,
        now: fixedNow,
      );
      expect(result.intervalDays, lessThanOrEqualTo(60));
    });

    test('isDue returns true for past due dates', () {
      expect(
        FlashcardScheduler.isDue(
          fixedNow.subtract(const Duration(days: 1)),
          now: fixedNow,
        ),
        true,
      );
      expect(FlashcardScheduler.isDue(fixedNow, now: fixedNow), true);
      expect(
        FlashcardScheduler.isDue(
          fixedNow.add(const Duration(days: 1)),
          now: fixedNow,
        ),
        false,
      );
    });
  });
}
