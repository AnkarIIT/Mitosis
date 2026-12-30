// Unicode-superscript rendering for NTA CBT exam text.
//
// The real NTA CBT typesets physics/chemistry units with raised exponents
// (km h⁻¹, ms⁻¹, Pa⁻¹, mol kg⁻¹). The PYQ source text is plain PDF-extraction
// output, so those arrive flat ("km h-1"). [ntaMathSuperscripts] raises the
// unambiguous `word-digits` unit-exponent shape into unicode superscripts so it
// renders like the paper, and leaves everything else — including text that
// already carries its own super/subscripts (², ³, √, ×, Δ) — untouched.
//
// It returns a plain String, not a rich-text widget, so exam screens keep
// rendering questions/options as ordinary Text: find.text(...) in widget tests
// still matches, and the stored answer is never the transformed string (the
// transform is applied only at the display site).
//
// Conservative by design: only the unit-exponent shape is transformed, and a
// mis-hit changes only how a question looks — never an option, the stored
// answer, or the grade. Roots/fractions/subscripts lost during extraction are
// deliberately left alone; guessing at them could render a wrong question, so
// those belong in the extraction pipeline, not a display hack.

const Map<String, String> _superscriptDigit = {
  '0': '⁰', '1': '¹', '2': '²', '3': '³', '4': '⁴',
  '5': '⁵', '6': '⁶', '7': '⁷', '8': '⁸', '9': '⁹',
};

const Map<String, String> _superscriptMinus = {
  '−': '⁻', // − MINUS SIGN (U+2212), what PDF extraction usually yields
  '-': '⁻', // - HYPHEN-MINUS
  '–': '⁻', // – EN DASH
};

/// A short unit word (h, ms, kg, Pa, mol, km, …) immediately followed by a
/// minus and 1–3 digits — the flat form of an exponent like h⁻¹ or kg⁻¹.
final RegExp _unitExponent = RegExp(r'([A-Za-z]{1,6})([-−–])(\d{1,3})');

/// Raises flat unit exponents in [text] to unicode superscripts.
///
/// `10 km h-1` → `10 km h⁻¹`; `0.2 mol kg−1` → `0.2 mol kg⁻¹`. Numeric
/// exponents such as `10-11` are intentionally left flat (ambiguous with
/// subtraction). Text without the pattern is returned unchanged.
String ntaMathSuperscripts(String text) {
  return text.replaceAllMapped(_unitExponent, (m) {
    final word = m.group(1)!;
    final minus = _superscriptMinus[m.group(2)!]!;
    final digits =
        m.group(3)!.split('').map((d) => _superscriptDigit[d]!).join();
    return '$word$minus$digits';
  });
}