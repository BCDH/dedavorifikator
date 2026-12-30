# Maintaining Dedavorifikator

For document conversion, see the [user guide](README.md#употреба). Run the commands below from the repository root.

## Updating the conversion tables

Check the glyph in the original font family and face before adding a mapping. The same input can mean different things: `º` represents `[sic]` in C00SM but `(sic)` in C00ST and its accented variants.

The section numbers below refer to [`dedavorifikator.xsl`](dedavorifikator.xsl).

- **Base mappings (section 3).** Each `range` contains a `source` string and one row per script. Each character in `source` occupies one slot. Separate the corresponding entries in each output row with spaces. An entry can be a single character, a Unicode sequence such as `r̥` or `(sic)`, or one of three [mapping labels](#conversion-reports): `unassigned`, `unidentified`, or `context-dependent`. A question mark always means a literal question mark. Validation stops conversion if the row lengths do not match or a question mark appears in the wrong slot.
- **Accents (sections 4 and 5).** Use `marks` for combining diacritics. Set `spacing` only when you have verified the standalone sign at slot 190 (`¾`). C01L has a spacing grave accent there. In C37L the sign differs from the diacritics on the letters, so the slot remains unresolved.
- **Exceptions (section 6).** For a family-specific reading, add a `glyph` element with the exact font name in `font`, the source character in `from`, and the verified Unicode sequence in `to`.
- **Face-specific readings and existing diacritics (section 9).** Check whether the base glyph already carries a mark before adding the family’s diacritics. In C11L, `º` gives `r̥` and `»` gives `ṛ`. Neither takes an extra dot below.

Test each new example both in a single Word run and split across runs. Run the [regression tests](tests/regression.sh) with `bash tests/regression.sh` to check mappings, font inheritance, and how the converter handles unknown characters.

### Sources and coverage

The tables draw on the printed [C00 font chart](C00%20fontovi.pdf) and 560 faces from 162 Davor font families. All letters at A–Z and a–z have been checked in 155 families. For the other seven (C00SM, C00Sdod, C00gla, C00heb, C24G, C42C, and C64C), the `symbols` lists and individual rules cover only verified characters. Do not infer the rest of an alphabet from those mappings.

Eight entries in the base tables remain `unidentified`: C00L 202, C00C/C00R 159, C00G 229, and C00ST 163, 164, 178, 179, and 223. This count excludes slots outside the numbered ranges and exceptions in accented families. In C00G, slots 221 and 253 are Greek capital and small lunate sigma (`Ϲ`, `ϲ`), not Latin C and c.

Examples from volume 1 of the Serbian etymological dictionary PERSJ and the fonts embedded in its EPUB edition provide independent evidence for the C00L private-use mappings at U+E001 and U+E003–U+E009. These slots are absent from the TrueType collection, so the stylesheet and tests handle them separately. U+E002 remains unidentified.

## Auditing the original fonts

Use [`tools/audit_fonts.py`](tools/audit_fonts.py) to check font coverage. To find unresolved text in a particular document, use [`review.tsv`](#conversion-reports) instead. The font audit counts slots in individual faces, so a single character may appear many times even if it never occurs in the document.

The audit requires Python 3, Saxon, Pillow, and the HarfBuzz tools `hb-info`, `hb-shape`, and `hb-vector`. Routine conversion and regression tests do not require Pillow, HarfBuzz, or the original fonts.

Specify a new output directory for each run. Omit `--family` to audit the whole collection, or repeat it to select several families.

```sh
python3 -B tools/audit_fonts.py "/path/to/Davor fonts" /tmp/davor-audit
python3 -B tools/audit_fonts.py "/path/to/Davor fonts" /tmp/davor-subset --family C00G --family C01L
```

Keep the original fonts and generated reports local, outside the repository. The audit produces three main files:

- `index.html` lists the faces and links to their glyph charts.
- `review.html` groups unresolved glyphs. Search by family, input character, or Unicode code point (for example, C00ST and U+00A3). Each entry links to the corresponding slots in the face charts.
- `slots.tsv` lists the slots in each face. The `outline` column identifies a glyph by its vector outline, advance width, and units per em. The `matching_outputs` column lists normalized Unicode readings for matching glyphs across the audited faces.

The script tests each printable character with a visible glyph in a separate Word run. It compares outlines rather than raster images. An exact match can suggest a reading, but it cannot distinguish, for example, a Latin letter from an identically shaped Cyrillic letter.

| `status` in `slots.tsv` | Meaning |
| --- | --- |
| `converted` | The converter produced a Unicode reading. |
| `collision` | Different outlines in one face produced the same normalized text. They may be variants of the same letter. |
| `review` | The converter has no established reading for this character in this face. |
| `non-text` | A control or whitespace code has a visible glyph. The audit displays it separately rather than passing it to Word XML as ordinary text. |
| `empty` | The font contains the code point but has no visible outline for it, as with a space. |
| `absent` | A source character from the numbered ranges for this series is missing from the face. |
| `mismatch` | The output differs from an independently verified reading. |

The script exits with code 1 if a reference reading differs from the output or an expected character is missing. A passing audit confirms the reference readings only.

## Testing an unpacked DOCX file

When transforming `word/document.xml` on its own, set `styles-uri` to the absolute URI of the corresponding `word/styles.xml`. A Word XML document already includes the styles. The [DOCX converter](tools/convert_docx.py) loads them from the package automatically.

## Conversion reports

The [DOCX command-line converter](README.md#директна-конверзија-docx-фајла-из-командне-линије) writes two tab-separated reports with the same columns. Start with `review.tsv` for unresolved items and their surrounding text. Use `spans.tsv` to trace all processed spans in runs that use Davor fonts.

- `part` identifies the XML part. `paragraph` and `run` count paragraphs and runs within that part, starting at 1. `text_node` counts text elements within the run, also starting at 1.
- `element` identifies the XML element. `start` and `end` are zero-based character offsets within the original `w:t` or `w:delText`. The end offset is exclusive. Both offsets are blank for symbols and field instructions. For symbols, `input` contains the original hexadecimal value of `w:char`.
- `face` identifies the source face (`regular`, `bold`, `italic`, or `bold-italic`). In the XML report, this is the `face` attribute of `f`. The converter takes inherited paragraph and character styles into account. For example, in C00G, `»` maps to `«` in regular text and `»` in bold. There is no verified bold-italic reading for this character, so the converter preserves the entire run in that face.

The `mapping` column describes the source character. In the XML report, it corresponds to the `mapping` attribute of `span`.

| `mapping` | Meaning |
| --- | --- |
| `mapped` | The reading is known and may contain multiple Unicode code points. |
| `unassigned` | The corresponding base font has no glyph at this slot. |
| `unidentified` | The reading has not been established, or the font is unknown. |
| `context-dependent` | The reading depends on the family or face. The character remains unresolved if no rule covers that specific case. |
| `ordinary` | The character uses a non-Davor font and needs no conversion. |

The `status` column applies to the whole run. If even one character is unresolved, the entire run retains its original text and formatting, including any characters marked `mapped`. The `mapping` column is blank for symbols and field instructions.

## Versioning and releases

Use [semantic versioning](https://semver.org/). Bump the version only when preparing a release.

- **MAJOR** for changes that break compatibility with existing conversion behavior or workflows.
- **MINOR** for new, backward-compatible features.
- **PATCH** for mapping corrections and bug fixes.

The annotated Git tag (for example, `v1.1.0`) identifies the release. Its version number must match the `<!--VERSION: 1.1.0-->` comment near the top of `dedavorifikator.xsl`. Leave `<xsl:stylesheet version="2.0">` unchanged: it specifies the XSLT language version.

1. Run `bash tests/regression.sh`, check the XML with `xmllint --noout dedavorifikator.xsl`, and run `git diff --check`.
2. Update the `VERSION` comment in `dedavorifikator.xsl`.
3. Commit the version bump separately, for example, `git commit -m "Bump version to 1.1.0" -- dedavorifikator.xsl`.
4. Merge the changes into `master`.
5. Create an annotated tag on the release commit, for example, `git tag -a v1.1.0 -m "Release v1.1.0"`.
6. Push the branch and tag with `git push origin master` and `git push origin v1.1.0`.
7. Create a GitHub release from the tag and summarize the changes.
