#!/usr/bin/env python3
"""Compare local Davor TrueType faces with the standalone XSLT. Development only."""
import argparse
import csv
import hashlib
import json
import subprocess
import tempfile
import unicodedata
import xml.etree.ElementTree as ET
from collections import Counter, defaultdict
from html import escape
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

from convert_docx import W, XSL, codes, require


# Transcribed from the supplied faces, independent of the stylesheet and its trace.
# A font may be absent from a partial collection. Never infer a reading from its name.
READINGS = {
    ("C00G", "*"): {"Ý": "Ϲ", "ý": "ϲ"},
    ("C00G", "regular"): {"»": "«", "¼": "»", "½": "͵"},
    ("C00G", "bold"): {"º": "«", "»": "»", "¿": "×"},
    ("C00G", "italic"): {"¼": "«", "½": "»"},
    ("C00L", "regular"): {"À": "D", "à": "d"},
    ("C00L", "italic"): {"À": "O̧", "à": "o̧"},
    ("C00L", "bold-italic"): {"À": "O̧", "à": "o̧"},
    ("C00R", "*"): {"&": "№", "¸": "‹", "¹": "›"},
    ("C01L", "*"): {"º": "r̥̀", "»": "ṛ̀", "¾": "ˋ"},
    ("C02C", "*"): {"¾": "ˊ"},
    ("C19C", "*"): {"¾": "¯́"},
    ("C05L", "*"): {"g": "ḡ", "ö": "ɡ̄"},
    ("C11L", "*"): {"º": "r̥", "»": "ṛ"},
    ("C01ST", "*"): {"8": "З̃", "z": "з̃", "9": "ꙁ̃", "Õ": "Ѻ̃", "Ø": "Ꙃ̃", "Û": "Ѳ̃"},
    ("C01G", "*"): {"v": "ᾀ", "V": "ᾐ", "J": "ᾠ"},
    ("C21G", "*"): {"a": "α̣", "e": "ε̣"},
    ("C22G", "*"): {"a": "ᾰ", "i": "ῐ", "u": "ῠ"},
    ("C23G", "*"): {"a": "α̥", "e": "ε̥"},
    ("C37C", "*"): {"a": "а̣̂", "u": "у̣̂", "Á": "Ы̣̂", "¼": "«"},
    ("C35L", "*"): {"Ù": "ʃ̆́", "æ": "œ̆́", "¥": "{"},
    ("C01G", "bold"): {"š": "ἰ", "¿": "×"},
    ("C01G", "regular"): {"š": "ι", "¿": "˚", "¾": "᾿"},
    ("C10ST", "*"): {"¬": "ᲅ̓̀", "±": "ф̓̀", "∙": "Н̓̀"},
    ("C00SM", "*"): {"º": "[sic]", "2": "½"},
    ("C00Sdod", "*"): {"#": "≠", "&": "№"},
    ("C00gla", "*"): {"0": "0", "&": "÷"},
    ("C00heb", "*"): {"0": "0", "9": "9"},
    ("C24G", "*"): {"Á": "‒́", "Ã": "⏑́"},
    ("C42C", "*"): {"¼": "«", "½": "»"},
    ("C64C", "*"): {"¼": "«", "½": "»"},
}

for number in range(11):
    READINGS.setdefault((f"C{number:02}ST", "*"), {}).update({"¥": "⟨", "«": "⟩", "º": "(sic)"})


def outlines(path, upem, chars):
    """Fingerprint actual unhinted paths and advances, not the rendered pixels.

    These static Davor TTFs have no substitutions. Verify one glyph per key
    and preserve the soft hyphen: a fallback shaper can return a space there.
    """
    args = ["--shapers=ot", "--direction=ltr", "--preserve-default-ignorables",
            "--cluster-level=2", "--features=-kern,-liga", "--font-size=upem",
            str(path), "--unicodes=" + ",".join(f"{ord(c):X}" for c in chars)]
    glyphs = json.loads(subprocess.check_output(["hb-shape", "-O", "json", "--no-glyph-names", *args]))
    svg = ET.fromstring(subprocess.check_output(["hb-vector", *args]))
    paths = {p.get("id"): p.get("d") for p in svg.findall(".//{*}path")}
    require(len(glyphs) == len(chars) and paths, f"{path}: unsupported glyph layout")
    result = {}
    for i, (char, glyph) in enumerate(zip(chars, glyphs)):
        require(glyph["cl"] == i and glyph["g"] != 0, f"{path}: non-nominal glyph for {codes(char)}")
        drawing = paths.get(f"p{glyph['g']}")
        key = f"{upem}:{glyph['ax']}:{drawing}"
        result[char] = hashlib.sha256(key.encode()).hexdigest() if drawing else None
    require(any(result.values()) and set(paths) <= {f"p{g['g']}" for g in glyphs},
            f"{path}: unexpected hb-vector path identifiers")
    return result


def inventory(directory, families):
    files = sorted(p for p in directory.iterdir() if p.suffix.lower() == ".ttf")
    require(files, "No TrueType files found")
    faces = []
    for path in files:
        info = subprocess.check_output(["hb-info", "-q", "--show-family", "--show-subfamily",
                                        "--show-upem", "--list-unicodes", path], text=True)
        family, style, upem, *points = info.splitlines()
        if families and family not in families:
            continue
        face = "regular" if style == "Normal" else style.lower().replace(" ", "-")
        require(face in ("regular", "bold", "italic", "bold-italic"), f"{path}: unknown style {style}")
        chars = [chr(int(line.split()[0][2:], 16)) for line in points]
        faces.append((path, family, face, outlines(path, int(upem), chars)))
    missing = set(families) - {f[1] for f in faces}
    require(not missing, f"Missing families: {sorted(missing)}")
    return faces


def text_slot(char):
    # C0/C1 controls and space slots with ink need inspection, not a fake XML run.
    return not (char.isspace() or unicodedata.category(char) == "Cc")


def probe(faces, temp):
    """Isolate each slot in its own run so review cannot mask a successful neighbor."""
    doc = ET.Element(W+"document")
    body = ET.SubElement(doc, W+"body")
    for _, family, face, chars in faces:
        p = ET.SubElement(body, W+"p")
        for char in chars:
            run = ET.SubElement(p, W+"r")
            props = ET.SubElement(run, W+"rPr")
            ET.SubElement(props, W+"rFonts", {W+"ascii": family, W+"hAnsi": family})
            if "bold" in face:
                ET.SubElement(props, W+"b")
            if "italic" in face:
                ET.SubElement(props, W+"i")
            ET.SubElement(run, W+"t").text = char
    src, dest, trace = (temp / name for name in ("probe.xml", "converted.xml", "trace.xml"))
    ET.ElementTree(doc).write(src, encoding="utf-8")
    result = subprocess.run(["saxon", f"-s:{src}", f"-xsl:{XSL}", f"-o:{dest}",
                             f"report-uri={trace.as_uri()}"], capture_output=True, text=True)
    require(result.returncode == 0, result.stderr)
    runs = list(ET.parse(dest).iter(W+"r"))
    plans = ET.parse(trace).getroot()
    require(len(plans) == len(runs) == sum(len(f[3]) for f in faces), "Incomplete audit trace")
    rows = iter(zip(runs, plans))
    for path, family, face, chars in faces:
        readings = {}
        for char in chars:
            run, plan = next(rows)
            span = plan.find("t/span")
            value = run.findtext(W+"t")
            require(span is not None and span.get("in") == char and span.get("out") == value
                    and plan.find("f").get("face") == face, f"{path}: wrong trace for {char!r}")
            mapping = span.get("mapping")
            require(mapping in ("mapped", "unidentified", "context-dependent"),
                    f"{path}: missing or unassigned classification for visible {char!r}")
            readings[char] = (value if plan.get("status") == "converted" else None, mapping)
        yield path, family, face, readings


def compare(faces):
    """Ask the stylesheet about each printable, nonempty slot, once."""
    with tempfile.TemporaryDirectory() as temp:
        for start in range(0, len(faces), 64):
            batch = [(path, family, face, [c for c, shape in shapes.items() if shape and text_slot(c)])
                     for path, family, face, shapes in faces[start:start+64]]
            yield from probe(batch, Path(temp).resolve())


def matching_readings(faces, results):
    """Index evidence, never infer Unicode from a matching outline alone."""
    examples = defaultdict(dict)
    for number, ((_, _, _, shapes), (_, family, face, readings)) in enumerate(zip(faces, results)):
        for char, (value, _) in readings.items():
            if value:
                key = unicodedata.normalize("NFC", value)
                examples[shapes[char]].setdefault(key, (number, family, face, char))
    return examples


def thumbnail(number, i, width, height):
    return (f'<div style="width:{width}px;height:{height}px;'
            f'background:url({number}.png) 0 -{i*height}px"></div>')


def chart(directory, number, result, outlines, examples, review, writer, counts, keys):
    """Rasterize only the source. Never embed or copy a private font into the report."""
    path, family, face, readings = result
    font = ImageFont.truetype(str(path), 48, layout_engine=ImageFont.Layout.BASIC)
    boxes = {char: font.getbbox(char) for char, shape in outlines.items() if shape}
    width = max(80, max(r-l for l, t, r, b in boxes.values())+4)
    height = max(80, max(b-t for l, t, r, b in boxes.values())+4)
    sheet = Image.new("L", (width, height*len(boxes)), 255)
    draw = ImageDraw.Draw(sheet)
    shapes = defaultdict(set)
    for char, (value, _) in readings.items():
        if value:
            shapes[unicodedata.normalize("NFC", value)].add(outlines[char])
    expected = {**READINGS.get((family, "*"), {}), **READINGS.get((family, face), {})}
    errors = []
    for char, wanted in expected.items():
        actual = readings.get(char, (None,))[0]
        if actual != wanted:
            errors.append(f"{path.name}: {char!r} expected {wanted!r}, got {actual!r}")

    rows = []
    for i, (char, (left, top, right, bottom)) in enumerate(boxes.items()):
        x, y = (width-left-right)//2, i*height + (height-top-bottom)//2
        draw.text((x, y), char, font=font, fill=0)
        thumb = thumbnail(number, i, width, height)
        value, mapping = readings.get(char, (None, "context-dependent"))
        status = "converted" if value else ("review" if text_slot(char) else "non-text")
        counts[status] += 1
        shape = outlines[char]
        if value and len(shapes[unicodedata.normalize("NFC", value)]) > 1:
            status = "collision"
        if char in expected and value != expected[char]:
            status = "mismatch"
        if not value:
            review[family[3:], char, shape, mapping].append((number, family, face, thumb))
        # Do not emit literal XML controls into HTML or TSV cells.
        raw = char if text_slot(char) else ""
        writer.writerow([path.name, family, face, raw, codes(char), value or "", codes(value or ""),
                         status, mapping, shape, " | ".join(sorted(examples.get(shape, {})))])
        rows.append(f'<tr id="u{ord(char)}" class="{status}"><td>{escape(raw)} {codes(char)}</td>'
                    f'<td>{thumb}</td><td class="output">{escape(value or "")}</td>'
                    f'<td>{codes(value or "")}</td><td>{mapping}</td><td>{status}</td></tr>')
    sheet.save(directory / f"{number}.png")
    # Never interpret a missing or empty slot via .notdef or a fallback font.
    domain = set(outlines)
    if family[3:] in ("L", "C", "R", "ST", "G"):
        domain.update(keys)
    for char in sorted(domain - boxes.keys()):
        status = "empty" if char in outlines else "absent"
        counts[status] += 1
        writer.writerow([path.name, family, face, char if text_slot(char) else "", codes(char),
                         "", "", status, "unassigned", "", ""])
    target = "Monomakh" if family.endswith("ST") or family in ("C00SM", "C00Sdod") else "Cambria"
    title = escape(f"{family} · {face} · {path.name}")
    html = f"""<!doctype html><meta charset="utf-8"><title>{title}</title>
<style>body{{font:16px sans-serif}}td,th{{padding:0 12px;text-align:left}}
.output{{font:{"italic" if "italic" in face else "normal"} {"bold" if "bold" in face else "normal"} 48px {target},serif}}
.review,.non-text{{background:#eee}}.collision{{background:#fff1cf}}.mismatch{{background:#ffc5bc}}
:target{{outline:2px solid teal}}</style>
<a href="index.html">All faces</a> · <a href="review.html">Review catalogue</a><h1>{title}</h1>
<table><tr><th>Input</th><th>Davor</th><th>Unicode</th><th>Code points</th><th>Mapping</th><th>Check</th></tr>
{''.join(rows)}</table>"""
    (directory / f"{number}.html").write_text(html, encoding="utf-8")
    count = sum(bool(value) for value, _ in readings.values())
    entry = f'<li><a href="{number}.html">{title}</a> — {count}/{len(readings)} converted</li>'
    return entry, errors, len(expected)


def catalogue(directory, review, examples):
    """Group repeated drawings but retain a link to every face and input."""
    groups = defaultdict(list)
    for (script, char, shape, mapping), copies in sorted(review.items()):
        name = script if text_slot(char) else "Non-text slots"
        label = escape(char) if text_slot(char) else ""
        links = [f'<a href="{n}.html#u{ord(char)}">{escape(family)} {face}</a>'
                 for n, family, face, _ in copies]
        matches = [f'<a href="{n}.html#u{ord(key)}">{escape(value)} · {escape(family)} {face}</a>'
                   for value, (n, family, face, key) in examples.get(shape, {}).items()]
        evidence = " · ".join(matches) or "No mapped match"
        families = " ".join(sorted({family for _, family, _, _ in copies}))
        groups[name].append(f'<article data-families="{escape(families)}" data-match="{int(bool(matches))}">'
                            f'{copies[0][3]}<b>{label} {codes(char)}</b> · {mapping}'
                            f'<p>{links[0]}</p><p>{evidence}</p>'
                            f'<details><summary>All occurrences ({len(links)})</summary>'
                            f'{" · ".join(links)}</details></article>')
    sections = []
    nav = []
    for i, (name, cards) in enumerate(sorted(groups.items())):
        heading = f"{escape(name)} ({len(cards)})"
        nav.append(f'<a href="#s{i}">{heading}</a>')
        sections.append(f'<section id="s{i}"><h2>{heading}</h2>{"".join(cards)}</section>')
    html = f"""<!doctype html><meta charset="utf-8"><title>Davor · Review catalogue</title>
<style>body{{font:16px/1.5 system-ui;max-width:92rem;margin:auto;padding:2rem;color:#183343}}
section{{display:grid;grid-template-columns:repeat(auto-fill,minmax(17rem,1fr));gap:1rem;scroll-margin-top:6rem}}
h2{{grid-column:1/-1}}[hidden]{{display:none}}a{{color:#00675a}}summary{{cursor:pointer}}
article{{border:1px solid #cbd8d6;padding:1rem}}input{{font:inherit}}
form{{position:sticky;top:0;background:#edf6f5;padding:1rem;display:flex;gap:1rem;flex-wrap:wrap}}</style>
<a href="index.html">All faces</a><h1>Unresolved glyphs</h1>
<p>Grouped by script, input, exact outline and advance. Each card links to the source faces, then to any
mapped examples with the same drawing. Matches are clues, not automatic substitutions.</p>
<p>Non-text slots have ink at control or space codes. They are shown separately, not fed to Word XML.</p>
<nav>{" · ".join(nav) or "None"}</nav>
<form><label>Family <input id="family" type="search" placeholder="C00ST" size="10"></label>
<label>Input <input id="key" type="search" placeholder="£ or U+00A3" size="14"></label>
<label><input type="checkbox" id="match"> With mapped matches</label>
<output aria-live="polite"></output></form>{"".join(sections)}"""
    html += """<script>
const form = document.querySelector('form');
const sections = Array.from(document.querySelectorAll('section'));
function filter() {
  const family = form.elements.family.value.trim().toUpperCase();
  const key = form.elements.key.value.trim();
  let total = 0;
  for (const section of sections) {
    const before = total;
    for (const card of section.querySelectorAll('article')) {
      const [raw, code] = card.querySelector('b').textContent.split(' ');
      card.hidden = !card.dataset.families.toUpperCase().includes(family)
        || (key !== '' && key !== raw && key.toUpperCase() !== code)
        || (form.elements.match.checked && card.dataset.match !== '1');
      if (!card.hidden) total++;
    }
    section.hidden = total === before;
  }
  form.querySelector('output').value = total + ' groups';
}
form.addEventListener('submit', event => event.preventDefault());
form.addEventListener('input', filter);
filter();
</script>"""
    (directory / "review.html").write_text(html, encoding="utf-8")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("fonts", type=Path)
    parser.add_argument("directory", type=Path, help="New directory for local comparison charts")
    parser.add_argument("--family", action="append", default=[], help="Limit to this family; repeatable")
    args = parser.parse_args()
    print("Comparing source outlines…", flush=True)
    faces = inventory(args.fonts.resolve(), args.family)
    args.directory.mkdir(parents=True, exist_ok=False)
    print(f"Testing text slots in {len(faces)} faces…", flush=True)
    results = list(compare(faces))
    require(len(results) == len(faces), "Incomplete face inventory")
    examples = matching_readings(faces, results)
    keys = "".join(r.findtext("source") for r in ET.parse(XSL).findall(".//ranges/range"))
    entries, errors = [], []
    review = defaultdict(list)
    counts = Counter()
    checked = 0
    supported = set()
    with (args.directory / "slots.tsv").open("x", encoding="utf-8", newline="") as log:
        writer = csv.writer(log, delimiter="\t")
        writer.writerow(["file", "family", "face", "input", "input_codes", "output", "output_codes",
                         "status", "mapping", "outline", "matching_outputs"])
        for number, (face, result) in enumerate(zip(faces, results)):
            entry, failures, count = chart(args.directory, number, result, face[3], examples,
                                           review, writer, counts, keys)
            checked += count
            if any(value for value, _ in result[3].values()):
                supported.add(result[1])
            entries.append(entry)
            errors.extend(failures)
    require(counts["converted"] + counts["review"] + counts["non-text"] + counts["empty"]
            == sum(len(f[3]) for f in faces), "Incomplete character inventory")
    catalogue(args.directory, review, examples)
    families = {f[1] for f in faces}
    summary = (f"{len(faces)} faces, {len(supported)}/{len(families)} families with conversions, "
               f"{checked} reference readings, {len(errors)} mismatches. "
               f"{counts['converted']} converted, {counts['review']} for review, "
               f"{counts['non-text']} non-text, {counts['empty']} empty, {counts['absent']} absent.")
    symbols = {code for row in ET.parse(XSL).findall(".//rules/symbols") for code in row.get("codes").split()}
    index = f"""<!doctype html><meta charset="utf-8"><title>Davor audit</title>
<style>body{{font:16px/1.55 system-ui;color:#183343;max-width:75rem;margin:2rem auto;padding:0 2rem}}
a{{color:#00675a}}ul{{columns:22rem;list-style:none;padding:0}}li{{break-inside:avoid;padding:.3rem}}</style>
<h1>Davor font audit</h1><p>{summary}</p>
<p>Symbols only: {escape(', '.join(sorted(families & symbols)) or 'none')}. Counts are per face, not distinct characters.</p>
<p><a href="review.html">Visual catalogue of unresolved shapes ({len(review)} groups)</a> ·
<a href="slots.tsv">Full slot inventory</a></p>
<p>No conversions: {escape(', '.join(sorted(families - supported)) or 'none')}.</p>
<p>Collision: distinct outlines produce the same normalized text in one face. Variants can be intentional.
Mismatch: disagrees with a reviewed reading or the source slot is absent. Unicode text may fall back.</p>
<pre>{escape(chr(10).join(errors))}</pre><ul>{''.join(entries)}</ul>"""
    (args.directory / "index.html").write_text(index, encoding="utf-8")
    print(summary)
    return int(bool(errors))


if __name__ == "__main__":
    raise SystemExit(main())
