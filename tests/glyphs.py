#!/usr/bin/env python3
"""Exercise the stand-alone XSLT with synthetic WordprocessingML, without private fixtures."""
import csv
import json
import subprocess
import sys
import zipfile
import tempfile
import unittest
import xml.etree.ElementTree as ET
from pathlib import Path

XSL = Path(__file__).resolve().parents[1] / "dedavorifikator.xsl"
NS = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"
W = "{" + NS + "}"
ET.register_namespace("w", NS)


def run(parent, font, *values):
    node = ET.SubElement(parent, W + "r")
    props = ET.SubElement(node, W + "rPr")
    if font:
        fonts = font if isinstance(font, dict) else {"ascii": font, "hAnsi": font}
        ET.SubElement(props, W + "rFonts", {W + k: v for k, v in fonts.items()})
    for value in values:
        ET.SubElement(node, W + "t").text = value
    return node


def text(node):
    return "".join(t.text or "" for t in node.findall(W + "t"))


def fonts(node):
    return {k.split("}")[-1]: v for k, v in node.find(W + "rPr/" + W + "rFonts").attrib.items()}


def same_tree(node):
    return node.tag, node.attrib, node.text, [same_tree(child) for child in node]


class GlyphTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.doc = ET.Element(W + "document")
        self.p = ET.SubElement(ET.SubElement(self.doc, W + "body"), W + "p")

    def transform(self, source=None, blocked=False, strict=False, sheet=XSL):
        inp, out, report = (self.root / name for name in ("in.xml", "out.xml", "report.xml"))
        ET.ElementTree(self.doc if source is None else source).write(inp, encoding="utf-8")
        for path in (out, report):
            if path.exists():
                path.unlink()
        result = subprocess.run(["saxon", f"-s:{inp}", f"-xsl:{sheet}", f"-o:{out}",
                                 f"report-uri={report.as_uri()}", f"strict={str(strict).lower()}"],
                                capture_output=True, text=True)
        if blocked:
            self.assertNotEqual(result.returncode, 0)
            self.assertFalse(out.exists() and out.stat().st_size)
            return result.stderr
        self.assertEqual(result.returncode, 0, result.stderr)
        self.report = ET.parse(report).getroot()
        return ET.parse(out).getroot()

    def test_printed_glyphs_and_segmentation(self):
        cases = [
            ("C07G", "hiuw", "ἦἶὖὦ"), ("C08G", "hi", "ἧἷ"),
            ("C11G", "iu", "ϊϋ"), ("C18G", "au", "ᾱ́ῡ́"), ("C22G", "u", "ῠ"),
            ("C00G", "â", "ϝ"), ("C04G", "U", "Ὕ"), ("C01G", "O", "Ὀ"),
            ("C16G", "h", "η̃"), ("C17G", "a", "α̑"),
            # C-series letters stay Cyrillic even when the italic glyph looks Latin.
            ("C37C", "eo", "\u0435\u0323\u0302\u043e\u0323\u0302"),
            ("C37C", "EO", "\u0415\u0323\u0302\u041e\u0323\u0302"),
            ("C51C", "eE", "\u0435\u0323\u0304\u0415\u0323\u0304"),
            ("C53C", "eE", "\u0435\u0323\u0303\u0415\u0323\u0303"),
            ("C55C", "eE", "\u0435\u0328\u0311\u0415\u0328\u0311"),
            ("C55C", "iI", "\u0438\u0328\u0311\u0418\u0328\u0311"),
            ("C56C", "eE", "\u0435\u0328\u0304\u0415\u0328\u0304"),
            ("C01L", "õa", "\u0251\u0300a\u0300"), ("C03C", "ıi", "ıи\u030f"),
            ("C01G", "jıi", "\u03c2\u0313ıἰ"), ("C00G", "ji", "ςι"),
            ("C37L", "eo", "ệộ"), ("C38L", "eo", "ẹ̑ọ̑"),
            ("C34L", "e", "ė̃"), ("C65L", "e,", "ė́,"),
            ("C66L", "u", "ū̃"), ("C70L", "o", "ǫ̋"),
            # Additional capitals verified in the embedded accent fonts.
            ("C01G", "U", "Υ\u0313"), ("C03G", "U", "Υ\u0313\u0301"),
            ("C07G", "U", "Υ\u0313\u0342"), ("C12G", "I", "Ι\u0308\u0301"),
            ("C16G", "H", "Η\u0303"), ("C22G", "U", "Υ\u0306"),
            ("C17G", "AHIRUW", "Α\u0311Η\u0311Ι\u0311Ρ\u0311Υ\u0311Ω\u0311"),
            ("C37L", "EO", "E\u0323\u0302O\u0323\u0302"),
            ("C38L", "EO", "E\u0323\u0311O\u0323\u0311"),
            ("C65L", "E", "E\u0307\u0301"), ("C66L", "U", "U\u0304\u0303"),
            ("C70L", "O", "O\u0328\u030b"),
            # Dotless i stays plain. The three symbols carry an acute only in C02.
            ("C02L", "ıi", "ıi\u0301"), ("C10L", "ı", "ı"),
            ("C02C", "‹", "~\u0301"), ("C00C", "‹", "~"),
            ("C02L", "Ïï", "\u005c\u0301‿\u0301"), ("C00L", "Ïï", "\u005c‿"),
            ("C06L", "er", "ěř"), ("C02L", "sn", "śń"), ("C11L", "st", "ṣṭ"),
            ("C05L", "ie", "īē"), ("C21L", "hh", "ḫḫ"),
            ("C02L", "s, s ", "ś, ś "),
            ("C00L", "º»", "r\u0325ṛ"), ("C02L", "º»", "r\u0325\u0301ṛ\u0301"),
            ("C00L", "A#.B; # A & B", "A#.B; # A & B"),
            ("C00R", "œŒ", "«»"), ("C00L", "œŒ", "„“"),
            # C00 fontovi.pdf pp. 1–4. Decode the printed symbols literally.
            ("C00C", "#$&'œŒ", "#$№‘„“"), ("C00L", "#$&'", "#$&‘"),
            ("C00G", "\"#$'_", "“#$‘_"), ("C00ST", "#$&'", "≠×№‘"),
            ("C00C", "<>¸¹º»çÿ", "<>‹›р\u0325р\u0323Vѯ"),
            ("C00L", "<>¸¹ÈÔôìõ", "<>‹›ŊŞşi\u032fɑ"),
            ("C00ST", "23458zZ9", "჻⁖⁘⸭ЗзꙀꙁ"),
            ("C00ST", "¥«¬\u00ad", "⟨⟩ᲅ-"),
            ("C00ST", "ÕõØøÛ", "ѺѻꙂꙃѲ"), ("C00C", "ÕõØøÛ", "ѲѳтпѺ"),
            # C00G includes both lowercase iotas and a different arrow order from C00L.
            ("C00G", "~‚ƒ„…†‡ˆ‰Š‹Œ", "~‚ƒ„…†§ˆ[]~“"),
            ("C00G", "‘’“”•–—˜™š›œŸ", "‘’“”•–—˜™ιι„ϕ"),
            ("C00G", "¡¢£¤¥¦©«¬\u00ad°", "←→↓↑{¦ῼ}¬-|"),
            ("C00G", "¶·¸¹»¼¿ÅÆ", "··‹›«»˚|‖"),
            ("C00G", "ÐÑÒÓÔÕÖ×ØÙÚÛÜ", "⇔⇐⇑⇒⇓ϒ±×≤≥×∝∂"),
            ("C00G", "ßàáâãæçéêëìíîï", "÷↙ϡϝϛ※ϑ∀≅∴⊥≈≠≡"),
            ("C00G", "ñòóôõö÷øùúûü", "∅⊕⊗∇⟨⟩÷♣♦♥♠↔"),
            # Keep dotless Latin i in C00C and decimal i in C00ST distinct.
            ("C00C", "›¯aµ", "ı‾а\u030d"), ("C00L", "¯aµ", "‾a\u030d"),
            ("C00L", "ËÓÛëóög", "ˈ>Ɵˌ<ɡg"),
            ("C00ST", "1›a®¯±", "˜іа\u0303‾ф"),
            ("C00ST", "aµa¶ºa¼", "а\u0483а\u0303(sic)а\u0487"),
            ("C00ST", "òa÷û", "ѳа\u0483ѳ"),
            # C00G spacing accents retain the exact Greek code points, even when
            # Unicode normalization would turn varia into a backtick.
            ("C00G", "&@\\a^\u0060", "ϝ¨\u1fefα\u0311\u1ffe"),
            ("C00G", "§ª¯½", "C---‾͵"),
            # Metrical signs are independent of any preceding vowel.
            ("C00G", "ÀÁÂÃÄ", "⏓‒\u0301‒⏑\u0301⏑"),
            ("C00G", "ÇÈÉÊËÌ", "\u1fdd\u1fcd\u1fce\u1fde\u1fcf\u1fdf"),
            ("C00G", "ÍÎÏäè", "\u0385\u1ffe\u1ffdϘ϶"),
            # The shared rows must never substitute dictionary-specific editorial symbols.
            ("C00R", "#$&", "#$№"), ("C01C", "#$&", "#$̀№̀"), ("C01L", "#$&", "#$̀&̀"),
            ("C01L", "8Óó", "8̀>̀<̀"), ("C01ST", "012345", "·˜჻⁖⁘⸭"),
            ("C11C", "¸¹", "‹̣›"), ("C01G", "1¸¹", "1‹›"),
            # Supplied TrueType faces: preserve distinct bases under the family marks.
            ("C00R", "&¸¹º»œŒ", "№‹›р\u0325р\u0323«»"),
            ("C01ST", "8zZ9ÕØÛ", "З̃з̃Ꙁ̃ꙁ̃Ѻ̃Ꙃ̃Ѳ̃"), ("C02L", "ô", "ş\u0301"),
            ("C10ST", "a9", "а\u0313\u0300ꙁ\u0313\u0300"),
            ("C01L", "º»", "r\u0325\u0300ṛ\u0300"),
            ("C11L", "º»r", "r\u0325ṛr\u0323"), ("C15L", "º»", "r\u0325ṛ"),
            ("C22L", "º»", "r\u0325\u0301ṛ\u0301"), ("C05L", "göõÈ", "ḡɡ̄ɑ̄Ŋ̄"),
            ("C01C", "º»", "р\u0325\u0300р\u0323\u0300"),
            ("C11C", "º»", "р\u0325р\u0323"),
            ("C22G", "aiu", "ᾰῐῠ"), ("C01G", "vVJ", "ᾀᾐᾠ"),
            ("C03G", "vVJ", "ᾄᾔᾤ"), ("C09G", "U", "Υ\u0313\u0342"),
            ("C21G", "aebP", "α̣ε̣β̣Π̣"), ("C23G", "aebP", "α̥ε̥β̥Π̥"),
            ("C27L", "h", "h\u035b"), ("C35C", "i", "и\u0306\u0301"),
            ("C58C", "r", "р\u0324"), ("C67L", "o", "o\u0325\u0304\u0306"),
            ("C72L", "a", "a\u0330"), ("C79C", "K", "К\u0325\u030d"),
            ("C02C", "›", "і́"), ("C00C", "aØ?", "ат?"), ("C00L", "Î", "ϑ"),
            ("C00L", "ƒ„", "ƒ„"), ("C00C", "ƒ„", "ƒ„"), ("C00R", "ƒ„", "ƒ„"),
            ("C00ST", "ƒ„", "ꙿ„"), ("C01ST", "„", "„"), ("C00G", "ƒ„‰", "ƒ„["),
            ("C00ST", "0Ý»", "·ꙑ҂"), ("C19ST", " (", " ("),
            ("C00ST", "Vilãskoı", "Вилъскоі"), ("Times New Roman", "ı", "ı"),
            ("C00C", "`eravãıi", "жеравъıи"), ("C17G", "r", "\u03c1\u0311"),
            ("C00ST", "dh´ã", "дх\u0483ъ"),
            ("C00ST", "pr›ççëtelâstvo", "прі\u0308\u0308ꙗтельство"),
            ("C00L", "ı", "ı"), ("C00G", "a¶b", "α·β"), ("C01G", "J", "ᾠ"),
            ("C00ST", ".ý.", ".ѳ."), ("C00ST", "ev¿i-", "евѳи-"),
            ("C00ST", "ev¿inâstvo", "евѳиньство"),
            ("C00ST", "Aleÿiï", "Алеѯиѣ"), ("C00ST", "sinaÿarô", "синаѯарꙋ"),
            ("C02C", "à, ", "я́, "), ("C05C", "e ", "е̄ "),
            ("C00L", "a\u0301", "á"), ("Cambria", "α Ж ѣ á", "α Ж ѣ á"),
            ("Times New Roman", "West Old Turkic", "West Old Turkic"), ("C00C", "", ""),
        ]
        for font, raw, expected in cases:
            run(self.p, font, raw)
            run(self.p, font, *raw)
            for letter in raw:
                run(self.p, font, letter)
        # A Greek glyph keeps its script even between Cyrillic runs.
        run(self.p, "C00C", "g")
        run(self.p, "C17G", "r")
        run(self.p, "C00C", "dan")
        # PERSJ uses italic Cyrillic и for Latin u in this word. Preserve the font’s script.
        run(self.p, "C00L", "obel")
        vowel = run(self.p, "C55C", "i")
        ET.SubElement(vowel.find(W + "rPr"), W + "i")
        out = self.transform(strict=True)
        rows = iter(out.iter(W + "r"))
        for font, raw, expected in cases:
            joined, split = text(next(rows)), text(next(rows))
            separate = "".join(text(next(rows)) for _ in raw)
            with self.subTest(font=font, raw=raw):
                self.assertEqual((joined, split, separate), (expected,) * 3)
        self.assertEqual([text(row) for row in rows],
                         ["г", "\u03c1\u0311", "дан", "obel", "\u0438\u0328\u0311"])
        self.assertEqual(same_tree(out), same_tree(self.transform(out, strict=True)))

    def test_full_alphabets_and_fixed_lower_marks(self):
        keys = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
        cyrillic = "АБЦДЕФГХИЈКЛМНОПЉРСТУВЊЏЏЗабцдефгхијклмнопљрстувњџџз"
        examples = {
            "C37C": "\u0323\u0302", "C37L": "\u0323\u0302", "C38L": "\u0323\u0311",
            "C51C": "\u0323\u0304", "C53C": "\u0323\u0303", "C55C": "\u0328\u0311",
            "C56C": "\u0328\u0304", "C65L": "\u0307\u0301", "C66L": "\u0304\u0303",
            "C70L": "\u0328\u030b",
        }
        for font in examples:
            run(self.p, font, keys)
            run(self.p, font, *keys)
        # Check all the originally supported accents, not just acute and grave.
        upper = [
            "\u0300", "\u0301", "\u030f", "\u0311", "\u0304", "\u030c", "\u030d", "\u0302",
            "\u0306", "\u0307", "", "\u0308", "", "\u0303", "", "", "", "\u030a",
            "\u0304\u0301", "\u0304\u0300", "", "\u0301", "\u0301", "\u0301", "",
            "\u0308\u0301", "\u035b", "\u0304\u0306", "\u0301", "\u030d", "\u0304\u0304",
            "\u030b", "\u0313\u0301", "\u0307\u0303",
        ]
        for n in range(1, len(upper) + 1):
            run(self.p, f"C{n:02}L", "º", "»", "g", "ö")
        for n in range(1, 11):
            run(self.p, f"C{n:02}ST", *"8zZ9ÕØÛ")
        out = self.transform(strict=True)
        rows = iter(out.iter(W+"r"))
        for font, marks in examples.items():
            letters = cyrillic if font.endswith("C") else keys
            expected = [c + marks for c in letters]
            with self.subTest(font=font):
                self.assertEqual(text(next(rows)), "".join(expected))
                self.assertEqual([t.text for t in next(rows).findall(W+"t")], expected)
        for n, marks in enumerate(upper, 1):
            ring, dot, g, script_g = [t.text for t in next(rows).findall(W+"t")]
            with self.subTest(number=n):
                self.assertEqual((ring, dot), ("r\u0325"+marks, "ṛ"+marks))
                self.assertTrue(g.startswith("g"))
                self.assertEqual(script_g, "ɡ"+g[1:])
        for marks in ["\u0303", "\u0313", "\u030f", "\u0311", "\u0314", "\u0300",
                      "\u0301", "\u0313\u0301", "\u0483", "\u0313\u0300"]:
            row = next(rows)
            self.assertEqual(fonts(row)["hAnsi"], "Monomakh")
            self.assertEqual([t.text for t in row.findall(W+"t")], [c+marks for c in "ЗзꙀꙁѺꙂѲ"])

    def test_verified_shared_slots(self):
        # Independent readings: letters carry family marks; adjacent signs need not.
        cases = [
            ("C00G", "Ýý?", "Ϲϲ?"), ("C01G", "ªÁÃ", "---‒́⏑́"),
            ("C01G", "ÐÑÒÓÔäŸ", "⇔⇐⇑⇒⇓Ϙ̓ϕ̓"), ("C21G", "ÛÜé", "∝∂̣∀̣"),
            ("C01G", "¾ˇ˛", "\u1fbf\u1fef¨"), ("C17G", "¾", "˘"),
            ("C12G", "¾", "\u0385"), ("C18G", "¾", "¯́"),
            ("C01L", "a¾", "àˋ"), ("C02C", "a¾", "а́ˊ"),
            ("C05L", "¾˙", "¯¯"), ("C19C", "¾", "¯́"), ("C16L", "¾", "¸"),
            ("C37C", "Á×¼½", "Ы̣̂×̣̂«»"),
            ("C35L", "Ùæ¥«", "ʃ̆́œ̆́{}"), ("C37L", "∙·ƒ", "·̣̂·̣̂ƒ̣̂"),
            ("C01C", "∙·", "·̀·̀"), ("C01L", "ƒ†", "ƒ†̀"),
            ("C10ST", "¬±∙", "ᲅ̓̀ф̓̀Н̓̀"), ("C09ST", "¥«º", "⟨⟩(sic)"),
            ("C01ST", "®¶´µ¼ç÷", "\u0303\u0303\u0483\u0483\u0487\u0308\u0483"),
        ]
        for family, raw, value in cases:
            run(self.p, family, raw)
            run(self.p, family, *raw)
        for n in range(11):
            for flags in ((), ("b",), ("i",), ("b", "i")):
                node = run(self.p, f"C{n:02}ST", "¥º«")
                for flag in flags:
                    ET.SubElement(node.find(W+"rPr"), W+flag)
        out = self.transform(strict=True)
        rows = iter(out.iter(W+"r"))
        for family, raw, expected in cases:
            with self.subTest(font=family, raw=raw):
                self.assertEqual([text(next(rows)), text(next(rows))], [expected]*2)
        self.assertEqual([text(row) for row in rows], ["⟨(sic)⟩"]*44)
        self.assertEqual(same_tree(out), same_tree(self.transform(out, strict=True)))

    def test_symbol_only_families_never_fall_through_to_letters(self):
        cases = [("C00SM", "º2", "[sic]½"), ("C00Sdod", "#&", "≠№"),
                 ("C00gla", "&0", "÷0"), ("C00heb", "0239", "0239"),
                 ("C42C", "¥¼½", "{«»"), ("C64C", "¬Þ", "¬€"),
                 ("C24G", "»¼Á", "«»‒́")]
        for family, raw, expected in cases:
            run(self.p, family, raw)
        converted = self.transform(strict=True)
        rows = list(converted.iter(W+"r"))
        self.assertEqual([text(r) for r in rows], [case[2] for case in cases])
        self.assertEqual([fonts(r)["ascii"] for r in rows], ["Monomakh"]*2 + ["Cambria"]*5)
        for family, raw, _ in cases:
            run(self.p, family, raw+"a")
        before = list(self.doc.iter(W+"r"))[len(cases):]
        after = list(self.transform().iter(W+"r"))[len(cases):]
        self.assertEqual(list(map(same_tree, before)), list(map(same_tree, after)))
        self.transform(strict=True, blocked=True)

    def test_mapping_states_and_literal_question_mark(self):
        run(self.p, "C00L", "aÐÊÀ?")
        run(self.p, "C00G", "»")
        run(self.p, "C37L", "¾")
        run(self.p, "C00ST", "º?")
        out = self.transform()
        rows = list(out.iter(W+"r"))
        self.assertEqual([text(r) for r in rows], ["aÐÊÀ?", "«", "¾", "(sic)?"])
        self.assertEqual([r.get("status") for r in self.report],
                         ["unresolved", "converted", "unresolved", "converted"])
        self.assertEqual([(s.get("in"), s.get("mapping")) for s in self.report[0].iter("span")],
                         [("a", "mapped"), ("Ð", "unassigned"), ("Ê", "unidentified"),
                          ("À", "context-dependent"), ("?", "mapped")])
        for i in (1, 2):
            self.assertEqual(self.report[i].find("t/span").get("mapping"), "context-dependent")
        self.transform(strict=True, blocked=True)

    def test_face_specific_slots(self):
        cases = [
            ("C00G", (), "»¼½¿", "«»͵˚"),
            ("C00G", ("b",), "º»¿", "«»×"),
            ("C00G", ("i",), "¼½", "«»"),
            ("C01G", ("b",), "ºa»", "«ἀ»"),
            ("C23G", ("i",), "¼a½", "«α̥»"),
            ("C00L", (), "Àà", "Dd"),
            ("C00L", ("i",), "Àà", "O̧o̧"),
            ("C00L", ("b", "i"), "Àà", "O̧o̧"),
            ("C02L", ("i",), "Àà", "Ó̧ó̧"),
            ("C16L", ("i",), "Àà", "O̧o̧"),
        ]
        for font, flags, raw, expected in cases:
            for node in (run(self.p, font, raw), run(self.p, font, *raw)):
                for flag in flags:
                    ET.SubElement(node.find(W+"rPr"), W+flag)
        out = self.transform(strict=True)
        rows = iter(out.iter(W+"r"))
        for font, flags, raw, expected in cases:
            with self.subTest(font=font, flags=flags):
                self.assertEqual([text(next(rows)), text(next(rows))], [expected, expected])
        self.assertEqual(same_tree(out), same_tree(self.transform(out, strict=True)))
        # No bold italic Greek face exists. Keep the whole run, including plausible letters.
        unknown = run(self.p, "C00G", "A»")
        for flag in ("b", "i"):
            ET.SubElement(unknown.find(W+"rPr"), W+flag)
        self.assertEqual(same_tree(list(self.transform().iter(W+"r"))[-1]), same_tree(unknown))
        self.transform(strict=True, blocked=True)

    def test_inherited_faces_and_direct_overrides(self):
        styles = ET.SubElement(self.doc, W+"styles")
        defaults = ET.SubElement(ET.SubElement(ET.SubElement(styles, W+"docDefaults"),
                                               W+"rPrDefault"), W+"rPr")
        ET.SubElement(defaults, W+"b")
        ET.SubElement(defaults, W+"rFonts", {W+"hAnsi": "C00G"})
        for name, kind, base, flag in [
                ("Plain", "paragraph", None, "b"), ("Child", "paragraph", "Plain", None),
                ("Italic", "character", None, "i"), ("Derived", "character", "Italic", None),
                ("Twice", "character", "Italic", "i")]:
            style = ET.SubElement(styles, W+"style", {W+"styleId": name, W+"type": kind})
            if base:
                ET.SubElement(style, W+"basedOn", {W+"val": base})
            if flag:
                ET.SubElement(ET.SubElement(style, W+"rPr"), W+flag)
        run(self.p, None, "»")
        p = ET.SubElement(self.doc.find(W+"body"), W+"p")
        ET.SubElement(ET.SubElement(p, W+"pPr"), W+"pStyle", {W+"val": "Child"})
        run(p, None, "»")
        for style, raw, off in [("Derived", "¼", None), ("Twice", "¼", None),
                                ("Derived", "¼", "false"), ("Derived", "¼", "0"),
                                ("Derived", "¼", "off")]:
            props = run(p, None, raw).find(W+"rPr")
            ET.SubElement(props, W+"rStyle", {W+"val": style})
            if off:
                ET.SubElement(props, W+"i", {W+"val": off})
        complex_props = run(p, {"cs": "C00L"}, "à").find(W+"rPr")
        ET.SubElement(complex_props, W+"iCs")
        ET.SubElement(complex_props, W+"cs")
        out = self.transform(strict=True)
        self.assertEqual([text(r) for r in out.iter(W+"r")], ["»", "«", "«", "»", "»", "»", "»", "o̧"])
        self.assertEqual([r.find("f").get("face") for r in self.report][:4],
                         ["bold", "regular", "italic", "regular"])
        self.assertEqual(same_tree(styles), same_tree(out.find(W+"styles")))

    def test_default_styles_and_complex_script_faces(self):
        styles = ET.SubElement(self.doc, W+"styles")
        for kind, name, prop in [("character", "Emphasis", "i"), ("paragraph", "Para", "iCs")]:
            style = ET.SubElement(styles, W+"style", {W+"type": kind, W+"styleId": name, W+"default": "1"})
            props = ET.SubElement(style, W+"rPr")
            ET.SubElement(props, W+prop)
            if kind == "paragraph":
                ET.SubElement(props, W+"cs")
                ET.SubElement(props, W+"rFonts", {W+"cs": "C00L", W+"hAnsi": "C00G"})
        run(self.p, None, "à")
        props = run(self.p, None, "¼").find(W+"rPr")
        ET.SubElement(props, W+"cs", {W+"val": "0"})
        props = run(self.p, None, "à").find(W+"rPr")
        ET.SubElement(props, W+"iCs", {W+"val": "off"})
        out = self.transform(strict=True)
        self.assertEqual([text(r) for r in out.iter(W+"r")], ["o̧", "«", "d"])
        self.assertEqual(same_tree(out), same_tree(self.transform(out, strict=True)))

    def test_c00l_family_glyphs(self):
        raw = "ęį\ue001\ue003\ue004\ue005\ue006\ue007\ue008\ue009"
        expected = ["ę̃", "į̃", "ę̀", "ą̃", "ę̂", "ė̃", "ǯ́", "ö̀", "ų̃", "ȩ̃"]
        styles = [(), ("i",), ("b",), ("b", "i")]
        for style in styles:
            for node in (run(self.p, "C00L", raw), run(self.p, "C00L", *raw)):
                for flag in style:
                    ET.SubElement(node.find(W + "rPr"), W + flag)
        run(self.p, "Cambria", raw)
        out = self.transform(strict=True)
        rows = iter(out.iter(W + "r"))
        for style in styles:
            with self.subTest(style=style):
                joined, split = next(rows), next(rows)
                self.assertEqual(text(joined), "".join(expected))
                self.assertEqual([t.text for t in split.findall(W + "t")], expected)
                for node in (joined, split):
                    self.assertEqual(fonts(node), {"ascii": "Cambria", "hAnsi": "Cambria"})
                    for flag in style:
                        self.assertIsNotNone(node.find(W + "rPr/" + W + flag))
        self.assertEqual(text(next(rows)), raw)
        self.assertEqual(same_tree(out), same_tree(self.transform(out, strict=True)))

    def test_review_is_atomic_and_strict_blocks(self):
        cases = [
            ("C00L", "\ue002"), ("C00C", "\ue001"), ("C99C", "k"),
            ("C24G", "U"), ("C22G", "å"), ("C65L", "Ê"), ("C02L-Italic", "s"),
            ("C42C", "i"), ("C64C", "e"), ("C00G", "»"), ("C00R", "ç"),
            ("C37L", "¾"), ("C44C", "¾"), ("C00SM", "a"), ("C00heb", "a"),
            ("C01L", "Ê"), ("C02L", "Ê"),
            # These positions are absent in the supplied C00L faces.
            ("C00L", "¾"), ("C00L", "Ý"), ("C00L", "ý"),
            ("C00G", "ÿ"),
            # Eight unidentified chart slots must still trigger review.
            ("C00C", "Ÿ"), ("C00L", "Ê"), ("C00G", "å"),
            ("C00ST", "£"), ("C00ST", "¤"), ("C00ST", "²"), ("C00ST", "³"), ("C00ST", "ß"),
        ]
        for font, raw in cases:
            node = run(self.p, font, "a", raw)
            ET.SubElement(node.find(W + "rPr"), W + "i")
            ET.SubElement(node, W + "noBreakHyphen")
        result = self.transform()
        self.assertEqual(same_tree(result), same_tree(self.doc))
        self.assertTrue(all(s.get("out") == s.get("in") for s in self.report.iter("span")))
        self.assertEqual([r.get("status") for r in self.report], ["unresolved"] * len(cases))
        self.assertIn("Conversion blocked", self.transform(blocked=True, strict=True))
        self.assertEqual(len(ET.parse(self.root / "report.xml").getroot()), len(cases))

    def test_font_slots_and_inheritance(self):
        styles = ET.SubElement(self.doc, W + "styles")
        defaults = ET.SubElement(ET.SubElement(ET.SubElement(styles, W+"docDefaults"),
                                               W+"rPrDefault"), W+"rPr")
        ET.SubElement(defaults, W+"rFonts", {W+"ascii": "C00C", W+"hAnsi": "C00L"})
        for name, kind, slot, font in [("P", "paragraph", "hAnsi", "C00C"),
                                       ("Parent", "character", "ascii", "C06L")]:
            style = ET.SubElement(styles, W+"style", {W+"styleId": name, W+"type": kind})
            ET.SubElement(ET.SubElement(style, W+"rPr"), W+"rFonts", {W+slot: font})
        style = ET.SubElement(styles, W+"style", {W+"styleId": "Child", W+"type": "character"})
        ET.SubElement(style, W+"basedOn", {W+"val": "Parent"})
        run(self.p, None, "A")
        p = ET.SubElement(self.doc.find(W+"body"), W+"p")
        ET.SubElement(ET.SubElement(p, W+"pPr"), W+"pStyle", {W+"val": "P"})
        for value in ["erÀ", "e\ue001"]:
            node = run(p, None, value)
            ET.SubElement(node.find(W+"rPr"), W+"rStyle", {W+"val": "Child"})
        run(p, {"ascii": "Arial"}, "AÀ")
        run(p, {"ascii": "C00C", "hAnsi": "Arial", "eastAsia": "SimSun",
                "cs": "Arabic Typesetting"}, "AÀ漢א")
        run(p, {"ascii": "Arial", "hAnsi": "Arial", "cs": "C00C"}, "A")
        complex_run = run(p, {"ascii": "C00L", "cs": "C00C"}, "A")
        ET.SubElement(complex_run.find(W + "rPr"), W + "cs")
        p[3].text = "\n   "
        p[3][0].text = "\n     "
        p[3][0][0].tail = "\n     "
        result = self.transform()
        rows = list(result.iter(W+"r"))
        self.assertEqual(rows[3].text, "\n   ")
        self.assertEqual(rows[3][0].text, "\n     ")
        self.assertEqual(rows[3][0][0].tail, "\n     ")
        self.assertEqual(list(map(text, rows)), ["А", "ěřЯ", "e\ue001", "AЯ", "АÀ漢א", "A", "А"])
        self.assertEqual(fonts(rows[1]), {"ascii": "Cambria", "hAnsi": "Cambria"})
        self.assertEqual(same_tree(rows[2]), same_tree(list(p.iter(W+"r"))[1]))
        self.assertEqual(same_tree(styles), same_tree(result.find(W+"styles")))
        self.assertEqual(fonts(rows[4])["eastAsia"], "SimSun")
        self.assertEqual(fonts(rows[4])["cs"], "Arabic Typesetting")
        self.assertEqual(same_tree(result), same_tree(self.transform(result)))

    def test_docx_style_part_trace_and_old_cyrillic_override(self):
        source = self.root / "styles.docx"
        styles = ET.Element(W+"styles")
        parent = ET.SubElement(styles, W+"style", {W+"type": "character", W+"styleId": "Parent"})
        props = ET.SubElement(parent, W+"rPr")
        ET.SubElement(props, W+"rFonts", {W+"ascii": "C00G", W+"hAnsi": "C00G"})
        ET.SubElement(props, W+"b")
        child = ET.SubElement(styles, W+"style", {W+"type": "character", W+"styleId": "Child"})
        ET.SubElement(child, W+"basedOn", {W+"val": "Parent"})
        node = run(self.p, None, "º»")
        ET.SubElement(node.find(W+"rPr"), W+"rStyle", {W+"val": "Child"})
        run(self.p, "C01ST", "z9ÕØÛ")
        run(self.p, "C05L", "gö")
        run(self.p, "C11L", "º»")
        with zipfile.ZipFile(source, "w") as package:
            package.writestr("word/styles.xml", ET.tostring(styles))
            package.writestr("word/document.xml", ET.tostring(self.doc))
        dest = self.root / "verified"
        result = subprocess.run([sys.executable, str(XSL.parent/"tools"/"convert_docx.py"),
                                 str(source), str(dest), "--verify", "--old-cyrillic-font", "Bukyvede"],
                                capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(json.loads(result.stdout)["old_cyrillic_font"], "Bukyvede")
        with zipfile.ZipFile(dest / "styles.unicode.docx") as package:
            self.assertEqual(package.read("word/styles.xml"), ET.tostring(styles))
            rows = list(ET.fromstring(package.read("word/document.xml")).iter(W+"r"))
            self.assertEqual([text(r) for r in rows], ["«»", "з̃ꙁ̃Ѻ̃Ꙃ̃Ѳ̃", "ḡɡ̄", "r̥ṛ"])
            self.assertEqual(fonts(rows[1]), {"ascii": "Bukyvede", "hAnsi": "Bukyvede"})
        with (dest/"spans.tsv").open(encoding="utf-8", newline="") as f:
            first = next(csv.DictReader(f, delimiter="\t"))
            self.assertEqual((first["face"], first["origin"], first["output"]),
                             ("bold", "character:Parent", "«»"))

    def test_docx_freezes_unresolved_runs_and_gates_delivery(self):
        tool = XSL.parent / "tools" / "convert_docx.py"
        source = self.root / "source.docx"
        run(self.p, None, "A")
        run(self.p, "C07G", "i")
        run(self.p, "C00L", "a\ue002")
        styles = ET.Element(W+"styles")
        defaults = ET.SubElement(ET.SubElement(ET.SubElement(styles, W+"docDefaults"),
                                               W+"rPrDefault"), W+"rPr")
        ET.SubElement(defaults, W+"rFonts", {W+"ascii": "C00C"})
        with zipfile.ZipFile(source, "w") as original:
            original.writestr("word/document.xml", ET.tostring(self.doc))
            original.writestr("word/styles.xml", ET.tostring(styles))
            original.writestr("word/media/image.png", b"unchanged")
        raw = source.read_bytes()
        for mode, status in [("strict", 2), ("review", 0)]:
            dest = self.root / mode
            args = [sys.executable, str(tool), str(source), str(dest), "--verify"]
            if mode == "review":
                args.append("--review")
            result = subprocess.run(args, capture_output=True, text=True)
            self.assertEqual(result.returncode, status, result.stderr)
            with (dest / "review.tsv").open(encoding="utf-8", newline="") as f:
                issue, = csv.DictReader(f, delimiter="\t")
                self.assertEqual((issue["run"], issue["start"], issue["input_codes"]), ("3", "1", "U+E002"))
                self.assertEqual(issue["mapping"], "unidentified")
            if mode == "strict":
                self.assertEqual(list(dest.glob("*.docx")), [])
            else:
                with zipfile.ZipFile(dest / "source.review.docx") as package:
                    self.assertEqual(package.read("word/media/image.png"), b"unchanged")
                    self.assertEqual(package.read("word/styles.xml"), ET.tostring(styles))
                    doc = ET.fromstring(package.read("word/document.xml"))
                    self.assertEqual([text(r) for r in doc.iter(W+"r")], ["А", "ἶ", "a\ue002"])
            self.assertEqual(source.read_bytes(), raw)

    def test_tracked_deletions_and_unsupported_word_content(self):
        deletion = ET.SubElement(self.p, W+"del", {W+"id": "7", W+"author": "test"})
        deleted = run(deletion, "C00C")
        ET.SubElement(deleted, W+"delText").text = "grad"
        mixed = run(self.p, "C00C", "A")
        ET.SubElement(mixed, W+"delText").text = "B"
        ET.SubElement(mixed, W+"t").text = "V"
        ordinary = run(self.p, "Cambria")
        ET.SubElement(ordinary, W+"sym", {W+"font": "Symbol", W+"char": "F061"})
        ET.SubElement(run(self.p, None), W+"sym", {W+"font": "C00C", W+"char": "F061"})
        for tag in ("instrText", "delInstrText"):
            ET.SubElement(run(self.p, "C00C", "A"), W+tag).text = " REF name "
        ET.SubElement(run(self.p, "C00L", "a"), W+"delText").text = "\ue002"

        out = self.transform()
        self.assertEqual(out.find(".//"+W+"del").attrib, deletion.attrib)
        rows = list(out.iter(W+"r"))
        self.assertEqual(rows[0].find(W+"delText").text, "град")
        self.assertEqual(fonts(rows[0])["ascii"], "Cambria")
        self.assertEqual([n.text for n in rows[1] if n.tag != W+"rPr"], ["А", "Б", "В"])
        self.assertEqual([r.get("status") for r in self.report],
                         ["converted", "converted", "ordinary"] + ["unresolved"] * 4)
        self.assertEqual(list(map(same_tree, rows[2:])),
                         list(map(same_tree, list(self.doc.iter(W+"r"))[2:])))
        self.transform(strict=True, blocked=True)

        source = self.root / "tracked.docx"
        with zipfile.ZipFile(source, "w") as package:
            package.writestr("word/document.xml", ET.tostring(self.doc))
        dest = self.root / "strict"
        result = subprocess.run([sys.executable, str(XSL.parent/"tools"/"convert_docx.py"),
                                 str(source), str(dest), "--verify"], capture_output=True, text=True)
        self.assertEqual(result.returncode, 2, result.stderr)
        self.assertFalse(list(dest.glob("*.docx")))
        with (dest/"review.tsv").open(encoding="utf-8", newline="") as f:
            issues = list(csv.DictReader(f, delimiter="\t"))
        self.assertEqual([(r["element"], r["rule"], r["input"]) for r in issues], [
            ("sym", "unknown-symbol", "F061"), ("instrText", "unknown-field", " REF name "),
            ("delInstrText", "unknown-field", " REF name "), ("delText", "unknown-glyph", "\ue002")])
        with (dest/"spans.tsv").open(encoding="utf-8", newline="") as f:
            first = next(csv.DictReader(f, delimiter="\t"))
        self.assertEqual((first["element"], first["output"]), ("delText", "град"))

    def test_bad_table_stops_before_output(self):
        run(self.p, "C07G", "i")
        sheet = self.root / "bad.xsl"
        original = XSL.read_text(encoding="utf-8")
        defects = {
            "Unaligned character table": original.replace("Ж А Б Ц Д Е Ф Г Х И Ј К Л М Н О", "А Б Ц Д Е Ф Г Х И Ј К Л М Н О"),
            "Invalid cell": original.replace("Ѿ ѿ ⟩", "Ѿ ? ⟩"),
            "Invalid spacing sign": original.replace('spacing="ˋ"', 'spacing="?"'),
            # Two length errors cancel when only the assembled table is checked.
            "Incorrect width": original.replace("Ț Ű &gt; Ş", "Ű &gt; Ş").replace("€ L d", "€ L d a"),
            "Incorrect columns": original.replace("<latin>ß</latin>", ""),
            "Invalid slot numbers": original.replace('start="130" end="140"', 'start="116" end="126"'),
            "Duplicate source": original.replace("‚ƒ„…†‡", "‚„„…†‡"),
            "Duplicate glyph": original.replace("</rules>", '<glyph font="C00R" from="œ" to="X"/></rules>'),
            "Invalid glyph": original.replace('from="œ" to="«"', 'from="œ" to="?"'),
            "Invalid or duplicate font": original.replace('codes="C01ST"', 'codes="C01ST C00C"'),
            "Invalid combining marks": original.replace('codes="C01ST" marks="', 'codes="C01ST" marks="x'),
        }
        for error, content in defects.items():
            with self.subTest(error=error):
                self.assertTrue(original != content, f"Mutation did not change the table: {error}")
                sheet.write_text(content, encoding="utf-8")
                message = self.transform(blocked=True, sheet=sheet)
                self.assertIn("Invalid legacy conversion table", message)
                self.assertIn(error, message)
                self.assertFalse((self.root / "report.xml").exists())


if __name__ == "__main__":
    unittest.main()
