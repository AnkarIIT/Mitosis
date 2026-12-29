import 'package:flutter_test/flutter_test.dart';
import 'package:neet_mitos/core/utils/exam_submit_gate.dart';

void main() {
  group('ExamSubmitGate', () {
    test('grants the submit slot exactly once', () {
      final gate = ExamSubmitGate();
      expect(gate.submitted, isFalse);

      expect(gate.tryBegin(), isTrue);
      expect(gate.submitted, isTrue);

      // Manual submit, timer expiry, and lifecycle events can all race for
      // the same slot; only the first claimant may proceed.
      expect(gate.tryBegin(), isFalse);
      expect(gate.tryBegin(), isFalse);
    });

    test('release re-arms the gate for the recovery path', () {
      final gate = ExamSubmitGate();
      expect(gate.tryBegin(), isTrue);

      // Attempt persistence failed after all retries: the session must stay
      // submittable instead of being wedged open-but-dead.
      gate.release();
      expect(gate.submitted, isFalse);

      expect(gate.tryBegin(), isTrue);
      expect(gate.tryBegin(), isFalse);
    });

    test('racing claimants: exactly one wins', () async {
      final gate = ExamSubmitGate();
      final results = await Future.wait([
        Future(() => gate.tryBegin()),
        Future(() => gate.tryBegin()),
        Future(() => gate.tryBegin()),
      ]);
      expect(results.where((won) => won).length, 1);
    });
  });
}
