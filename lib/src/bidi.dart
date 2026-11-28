part of '../bidi.dart';

/// Order expected by the renderer for marks attached to right-to-left bases.
enum RtlCombiningMarkOrder {
  /// Marks precede their base, for direct glyph rendering with RTL overhang.
  beforeBase,

  /// Marks follow their base, for renderers that consume base-plus-mark clusters.
  afterBase,
}

/// Bidi String.
class BidiString {
  BidiString._(this.paragraphs);

  /// Converts logical [text] to visual order.
  /// [combiningMarkOrder] must match the renderer's mark-placement convention (UBA L3).
  factory BidiString.fromLogical(
    String text, {
    RtlCombiningMarkOrder combiningMarkOrder = RtlCombiningMarkOrder.beforeBase,
  }) {
    final paragraphs = <Paragraph>[];
    // Iterate Unicode scalar values, never individual UTF-16 surrogate
    // halves. Reordering the halves separately corrupts supplementary text.
    var next = <int>[];

    var asciiOnly = true;
    for (final char in text.runes) {
      if (char > 0x7F) {
        asciiOnly = false;
      }
      final type = getCharacterType(char);
      if (type == CharacterType.separator) {
        final paragraph = asciiOnly
            ? Paragraph._ascii(next, char)
            : Paragraph._(next, char, combiningMarkOrder);
        paragraphs.add(paragraph);
        next = [];
        asciiOnly = true;
      } else {
        next.add(char);
      }
    }

    if (next.isNotEmpty) // string ended without a paragraph separator
    {
      paragraphs.add(asciiOnly
          ? Paragraph._ascii(next, _BidiChars.notAChar)
          : Paragraph._(next, _BidiChars.notAChar, combiningMarkOrder));
    }

    return BidiString._(paragraphs);
  }

  /// Paragraphs.
  final List<Paragraph> paragraphs;
}

/// Implementation of the BIDI algorithm, as described in http://www.unicode.org/reports/tr9/tr9-17.html
/// [logicalString] is the original logical-ordered string. Returns the visual representation of the string.
List<int> logicalToVisual(
  String logicalString, {
  RtlCombiningMarkOrder combiningMarkOrder = RtlCombiningMarkOrder.beforeBase,
}) {
  final paragraphs = BidiString.fromLogical(
    logicalString,
    combiningMarkOrder: combiningMarkOrder,
  ).paragraphs;
  final sb = <int>[];
  for (final p in paragraphs) {
    sb.addAll(p.bidiText);
  }

  return sb;
}

/// Implementation of the BIDI algorithm, as described in http://www.unicode.org/reports/tr9/tr9-17.html
/// [logicalString] is the original logical-ordered string.
/// [indexes] Implies where the original characters are.
/// [indexes] receives the original UTF-16 source offset for each visual
/// character, including paragraph separators, across the full input.
/// [lengths] receives the UTF-16 source span corresponding to each character
/// (zero for an extra decomposition character). Both outputs append entries
/// and preserve any elements already present in the provided lists.
/// Returns the visual representation of the string.
String logicalToVisual2(
  String logicalString,
  List<int> indexes,
  List<int> lengths, {
  RtlCombiningMarkOrder combiningMarkOrder = RtlCombiningMarkOrder.beforeBase,
}) {
  //Section 3:
  //1. seperate text into paragraphs
  //2. resulate each paragraph to its embeding levels of text
  //2.1 find the first character of type L, AL, or R.
  //3. reorder text elements

  //Section 3.3: Resolving Embedding Levels:
  //(1) determining the paragraph level.
  //(2) determining explicit embedding levels and directions.
  //(3) resolving weak types.
  //(4) resolving neutral types.
  //(5) resolving implicit embedding levels.

  final paragraphs = BidiString.fromLogical(
    logicalString,
    combiningMarkOrder: combiningMarkOrder,
  ).paragraphs;

  final sb = <int>[];
  var sourceOffset = 0;
  for (final p in paragraphs) {
    sb.addAll(p.bidiText);
    for (var i = 0; i < p.indices.length; ++i) {
      indexes.add(sourceOffset + p.indices[i]);
      lengths.add(p.sourceLengths[i]);
    }
    // Source offsets in Paragraph are relative to their own paragraph.
    // Paragraph separators also occupy a visual position and source offset.
    sourceOffset += String.fromCharCodes(p.text).length;
    if (p.separator != _BidiChars.notAChar) {
      indexes.add(sourceOffset);
      final separatorLength = String.fromCharCode(p.separator).length;
      lengths.add(separatorLength);
      sourceOffset += separatorLength;
    }
  }

  return String.fromCharCodes(sb);
}

/// Split the text into separate paragraphs.
///
/// A paragraph separator is kept with the previous paragraph.
/// Within each paragraph, apply all the other rules of this algorithm.
///
/// 3.3.1.P1.
@Deprecated('Please use BidiString.fromLogical')
List<Paragraph> splitStringToParagraphs(String logicalString) {
  return BidiString.fromLogical(logicalString).paragraphs;
}

// // ASCII has five paragraph separators; other scalars retain the Unicode lookup.
// bool _isParagraphSeparator(int character) => character < 0x80
//     ? character == 0x0A ||
//         character == 0x0D ||
//         (character >= 0x1C && character <= 0x1E)
//     : getCharacterType(character) == CharacterType.separator;
