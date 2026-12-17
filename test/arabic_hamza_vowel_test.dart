import 'package:bidi/bidi.dart';
import 'package:test/test.dart';

void main() {
  group('hamza or madda with a vowel mark', () {
    test('at the start of the text does not throw', () {
      expect(logicalToVisual('أُ'), [0x064F, 0xFE83]);
      expect(
        logicalToVisual('أُغلق في'),
        [0xFEF2, 0xFED3, 0x20, 0xFED6, 0xFEE0, 0xFECF, 0x064F, 0xFE83],
      );
    });

    test('is composed again with its base letter', () {
      const composed = {
        'آ': 0xFE81,
        'أ': 0xFE83,
        'ؤ': 0xFE85,
        'إ': 0xFE87,
        'ئ': 0xFE89,
      };
      const marks = 'ًٌٍَُِّْ';

      composed.forEach((letter, isolatedForm) {
        for (final mark in marks.runes) {
          expect(
            logicalToVisual('$letter${String.fromCharCode(mark)}'),
            [mark, isolatedForm],
          );
        }
      });
    });

    test('keeps the lam-alef ligature', () {
      // Lam, alef with hamza above, fatha, noon.
      expect(
        logicalToVisual('لأَن'),
        [0xFEE5, 0x064E, 0xFEF7],
      );
    });

    test('keeps the shadda ligature', () {
      // Alef with hamza above, fatha, shadda.
      expect(logicalToVisual('أَّ'), [0xFC60, 0xFE83]);
    });
  });

  test('source spans stay aligned with the text', () {
    // Emoji, waw with hamza above, damma, yeh with hamza above, emoji.
    const input = '\u{1F600}ؤُئ\u{1F600}';
    final paragraph = BidiString.fromLogical(input).paragraphs.single;

    expect(paragraph.n.lengths, [2, 1, 1, 1, 2]);
    expect(
      [
        for (var i = 0; i < paragraph.indices.length; i++)
          input.substring(
            paragraph.indices[i],
            paragraph.indices[i] + paragraph.sourceLengths[i],
          ),
      ],
      ['\u{1F600}', 'ئ', 'ُ', 'ؤ', '\u{1F600}'],
    );
  });
}
