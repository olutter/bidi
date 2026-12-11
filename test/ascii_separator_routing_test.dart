import 'package:bidi/bidi.dart' as bidi;
import 'package:test/test.dart';

void main() {
  test(
      'all ASCII boundary classes match the Unicode type table in both scanners',
      () {
    for (var character = 0; character < 128; ++character) {
      final source = 'A${String.fromCharCode(character)}B';
      final separator =
          bidi.getCharacterType(character) == bidi.CharacterType.separator;
      final paragraphs = bidi.BidiString.fromLogical(source).paragraphs;
      // ignore: deprecated_member_use_from_same_package
      final legacy = bidi.splitStringToParagraphs(source);
      expect(paragraphs.length, separator ? 2 : 1, reason: 'ASCII $character');
      expect(
          legacy.map((p) => p.separator), paragraphs.map((p) => p.separator));
      expect([for (final p in paragraphs) ...p.bidiText], source.codeUnits);
    }
  });

  test('CRLF and consecutive boundaries retain separate paragraph positions',
      () {
    const source = 'one\r\ntwo\n\nthree\rfour\u001cfive';
    final paragraphs = bidi.BidiString.fromLogical(source).paragraphs;
    expect(paragraphs.length, 7);
    expect(String.fromCharCodes(bidi.logicalToVisual(source)), source);
    expect(
        paragraphs.map((p) => p.separator).take(6), [13, 10, 10, 10, 13, 28]);
  });

  test('Unicode boundaries and UTF-16 offsets retain the general path', () {
    for (final character in [0x85, 0x2028, 0x2029]) {
      final source = 'A${String.fromCharCode(character)}B';
      final expected =
          bidi.getCharacterType(character) == bidi.CharacterType.separator;
      final paragraphs = bidi.BidiString.fromLogical(source).paragraphs;
      // ignore: deprecated_member_use_from_same_package
      expect(bidi.splitStringToParagraphs(source).length, expected ? 2 : 1);
      expect(paragraphs.length, expected ? 2 : 1);
    }
    final p = bidi.BidiString.fromLogical('A😀B').paragraphs.single;
    expect(String.fromCharCodes(p.bidiText), 'A😀B');
    expect(p.indices.last, 3);
  });

  test(
    'boundary routing preserves scalars, source spans and renderer order',
    () {
      // Exercise every ASCII separator and the non-ASCII separator fallback.
      // The emoji contributes two UTF-16 units but only one visual character.
      for (final separator in [0x0A, 0x0D, 0x1C, 0x1D, 0x1E, 0x85, 0x2029]) {
        final boundary = String.fromCharCode(separator);
        final source = ['A', 'אְ😀ב', 'Z'].join(boundary);
        for (final order in bidi.RtlCombiningMarkOrder.values) {
          final afterBase = order == bidi.RtlCombiningMarkOrder.afterBase;
          final expected = afterBase
              ? ['A', 'ב😀אְ', 'Z'].join(boundary)
              : ['A', 'ב😀ְא', 'Z'].join(boundary);
          final positions =
              afterBase ? [0, 1, 6, 4, 2, 3, 7, 8] : [0, 1, 6, 4, 3, 2, 7, 8];
          final indices = <int>[-1];
          final lengths = <int>[-1];
          expect(
            bidi.logicalToVisual2(
              source,
              indices,
              lengths,
              combiningMarkOrder: order,
            ),
            expected,
            reason: 'separator $separator, order $order',
          );
          expect(indices, [-1, ...positions]);
          expect(lengths, [-1, 1, 1, 1, 2, 1, 1, 1, 1]);

          final paragraphs = bidi.BidiString.fromLogical(
            source,
            combiningMarkOrder: order,
          ).paragraphs;
          expect(paragraphs.length, 3);
          expect(String.fromCharCodes(paragraphs[1].text), 'אְ😀ב');
          expect(
            paragraphs[1].indices,
            afterBase ? [4, 2, 0, 1] : [4, 2, 1, 0],
          );
          expect(paragraphs[1].sourceLengths, [1, 2, 1, 1]);
          expect(
            String.fromCharCodes(
              bidi.logicalToVisual(source, combiningMarkOrder: order),
            ),
            expected,
          );
        }
      }
    },
  );
}
