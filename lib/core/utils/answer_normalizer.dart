import '../models/question_model.dart';

/// Resolves imported answers into the option index used by all engines.
///
/// Accepted inputs are option text, A/B/C/D-style labels, and numeric indexes.
/// Numeric values are treated as zero-based when they fit the option range;
/// one-based values are accepted when they otherwise identify an option.
class AnswerNormalizer {
  const AnswerNormalizer._();

  static int? optionIndex(String? answer, Question question) =>
      optionIndexIn(answer, question.options);

  /// Resolves [answer] to an index in [options]: option text first (trim +
  /// case-insensitive), then an A-D letter, then a numeric index (zero- or
  /// one-based). Returns null when nothing matches. Split out from
  /// [optionIndex] so callers holding a bare options list — e.g. the question
  /// importer validating a row before a Question exists — reuse the exact
  /// grading resolution instead of a parallel guess.
  static int? optionIndexIn(String? answer, List<String> options) {
    if (answer == null) return null;
    final value = answer.trim();
    if (value.isEmpty) return null;

    final textIndex = options.indexWhere(
      (option) => option.trim().toLowerCase() == value.toLowerCase(),
    );
    if (textIndex >= 0) return textIndex;

    final upper = value.toUpperCase();
    if (upper.length == 1) {
      final code = upper.codeUnitAt(0) - 'A'.codeUnitAt(0);
      if (code >= 0 && code < options.length) return code;
    }

    final numeric = int.tryParse(value);
    if (numeric == null) return null;
    if (numeric >= 0 && numeric < options.length) return numeric;
    if (numeric > 0 && numeric <= options.length) {
      return numeric - 1;
    }
    return null;
  }

  static bool isCorrect(String? answer, Question question) {
    final selected = optionIndex(answer, question);
    final correct = optionIndex(question.correctAnswer, question);
    return selected != null && correct != null && selected == correct;
  }
}
