## Unreleased

### Fixes

* Compose hamza and madda with their base letter when a vowel mark follows, as in
  `أُ` or `إِ`. At the start of a paragraph this threw a `RangeError`. Elsewhere the
  hamza stayed separate and source spans could be wrong.

## 3.0.0

### API and compatibility

* Add `RtlCombiningMarkOrder` and the optional `combiningMarkOrder` argument to
  `BidiString.fromLogical`, `logicalToVisual` and `logicalToVisual2`. The default
  `beforeBase` preserves the 2.0.13 RTL mark order for direct glyph renderers such
  as `dart_pdf`. Choose `afterBase` for renderers that expect base-plus-mark
  clusters (UBA L3); source mappings follow the selected order. (#13, #22)
* Expose `Paragraph.sourceLengths`: UTF-16 source spans aligned with
  `Paragraph.indices`, excluding the paragraph separator. Extra characters
  introduced by decomposition can have a zero-length source span. (#14, #20)

### Fixes

* Preserve emoji and other supplementary Unicode scalars during reordering,
  including through the deprecated paragraph splitter. Classify supplementary
  scalars using Unicode 15.1.0 bidi data, including defaults for unassigned and
  default-ignorable code points, while retaining UTF-16 source offsets. (#12, #20)
* Correct `logicalToVisual2` to append global UTF-16 source offsets and populate
  the `lengths` output for each visual scalar, including paragraph separators.
  Preserve existing entries in caller-provided lists and keep text, offsets and
  spans aligned through normalization, marker removal and reordering. (#14, #20)
* Preserve source offsets and spans during Arabic lam-alef shaping, including
  intervening transparent marks, and keep a following alef visible. Ligature
  spans intentionally overlap the separate spans of those marks. (#14)
* Resolve paired brackets before other neutral characters (UBA BD16/N0), fixing
  bracket placement in mixed RTL/LTR text. Use Unicode 17.0.0 bracket-pair data
  and complete bidi classes and mirroring for U+2E55..U+2E5C. (#15)

### Performance

* Construct ASCII-only paragraphs without the full normalization and bidi
  pipeline. Skip normalization for paragraphs containing only ASCII and
  unpointed Hebrew letters U+05D0..U+05EA; mixed text still undergoes bidi
  resolution and reordering. (#11, #16)
* Recognize ASCII paragraph separators without Unicode property lookups and use
  a dense ASCII bidi-class table plus direct Hebrew-letter classification,
  retaining the Unicode lookup for other scalars. (#18, #19, #21)
* Remove bidi markers and compact Arabic lam-alef source maps in linear passes,
  avoiding repeated removal from the middle of lists. Reuse decomposition
  buffers and avoid unnecessary ASCII composition strings. (#11, #23)
* Scan weak and neutral runs directly without allocating temporary lists of
  character types. (#17)

## 2.0.13

* Improve package score.

## 2.0.12

* Improve package score.

## 2.0.10

* Improve package score.

## 2.0.8

* Performance improvement.
* Preparing for version 3.0.

## 2.0.7

* Dart SDK 3.0 support.

## 2.0.6

* Deprecate `paragraphSeparator` in favor of `separator`.

## 2.0.5

* Make `paragraphSeparator` public.

## 2.0.4

* Pass static analysis.

## 2.0.3

* More dartdoc comments.

## 2.0.2

* Fix Arabic Shadda pairs are not composed (#4). Thanks to Milad Akarie.

## 2.0.1

* Fixes a composition bug. Thanks to Milad Akarie for reporting.

## 2.0.0

* Migrated to null-safety.

## 1.0.0

* First working version of Bidi.
