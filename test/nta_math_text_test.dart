import 'package:flutter_test/flutter_test.dart';
import 'package:neet_mitos/features/exam_engine/nta_math_text.dart';

void main() {
  group('ntaMathSuperscripts', () {
    test('raises single-letter unit exponents', () {
      expect(ntaMathSuperscripts('10 km h−1'), '10 km h⁻¹');
      expect(ntaMathSuperscripts('speed 10 ms−1'), 'speed 10 ms⁻¹');
    });

    test('raises multi-letter unit exponents', () {
      expect(
        ntaMathSuperscripts('compressibility 45.4 Pa−1'),
        'compressibility 45.4 Pa⁻¹',
      );
      expect(ntaMathSuperscripts('0.2 mol kg−1'), '0.2 mol kg⁻¹');
    });

    test('handles ASCII hyphen and en dash like the minus sign', () {
      expect(ntaMathSuperscripts('5 m-1'), '5 m⁻¹');
      expect(ntaMathSuperscripts('3 N–1'), '3 N⁻¹');
    });

    test('raises multi-digit exponents', () {
      expect(ntaMathSuperscripts('x Pa−11'), 'x Pa⁻¹¹');
    });

    test('leaves numeric exponents flat (ambiguous with subtraction)', () {
      expect(
        ntaMathSuperscripts('45.4 10−11 Pa−1'),
        '45.4 10−11 Pa⁻¹',
      );
    });

    test('passes through text with no exponent pattern', () {
      const plain = 'Which one is not equal to zero for an ideal solution?';
      expect(ntaMathSuperscripts(plain), plain);
      expect(ntaMathSuperscripts('Option A'), 'Option A');
      expect(ntaMathSuperscripts('ΔHmix'), 'ΔHmix');
      expect(ntaMathSuperscripts('5 2 h'), '5 2 h');
    });

    test('handles multiple exponents in one string', () {
      expect(
        ntaMathSuperscripts('10 ms−1, 5 Pa−1, 2 kg−1'),
        '10 ms⁻¹, 5 Pa⁻¹, 2 kg⁻¹',
      );
    });

    test('empty string is returned unchanged', () {
      expect(ntaMathSuperscripts(''), '');
    });
  });
}