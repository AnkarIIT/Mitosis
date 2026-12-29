/// Single-use gate for CBT exam submission.
///
/// `_submitTest` must run at most once per session: manual submit, timer
/// expiry, and lifecycle events can all race for the same submit. The screen
/// used to own this as a bare `bool _submitted` flag, and the recovery path
/// (attempt persistence failed → re-arm the session) reset the flag by hand.
/// This class makes the guard-and-release pair a single contract so the two
/// cannot drift apart.
class ExamSubmitGate {
  bool _submitted = false;

  /// Whether a submit has already begun (and has not been released).
  bool get submitted => _submitted;

  /// Claims the submit slot. Returns `true` for the first caller only; every
  /// later caller receives `false` until [release] re-arms the gate.
  bool tryBegin() {
    if (_submitted) return false;
    _submitted = true;
    return true;
  }

  /// Re-arms the gate. Only for the recovery path where attempt persistence
  /// failed and the session must remain submittable.
  void release() {
    _submitted = false;
  }
}
