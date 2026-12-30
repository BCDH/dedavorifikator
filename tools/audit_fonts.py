#!/usr/bin/env python3
"""Compare local Davor TrueType faces with the standalone XSLT. Development only."""
import argparse
import csv
import subprocess
import tempfile
import unicodedata
import xml.etree.ElementTree as ET
from collections import defaultdict
from html import escape
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

from convert_docx import W, XSL, codes, require


# Transcribed from the supplied faces, independent of the stylesheet and its trace.
# A font may be absent from a partial collection. Never infer a reading from its name.
READINGS = {
    ("C00G", "regular"): {"»": "«", "¼": "»", "½": "͵"},
    ("C00G", "bold"): {"º": "«", "»": "»", "¿": "×"},
    ("C00G", "italic"): {"¼": "«", "½": "»"},
    ("C00L", "regular"): {"À": "D", "à": "d"},
    ("C00L", "italic"): {"À": "O̧", "à": "o̧"},
    ("C00L", "bold-italic"): {"À": "O̧", "à": "o̧"},
    ("C00R", "*"): {"&": "№", "¸": "‹", "¹": "›"},
    ("C01L", "*"): {"º": "r̥̀", "»": "ṛ̀"},
    ("C05L", "*"): {"g": "ḡ", "ö": "ɡ̄"},
    ("C11L", "*"): {"º": "r̥", "»": "ṛ"},
    ("C01ST", "*"): {"8": "З̃", "z": "з̃", "9": "ꙁ̃", "Õ": "Ѻ̃", "Ø": "Ꙃ̃", "Û": "Ѳ̃"},
    ("C01G", "*"): {"v": "ᾀ", "V": "ᾐ", "J": "ᾠ"},
    ("C21G", "*"): {"a": "α̣", "e": "ε̣"},
    ("C22G", "*"): {"a": "ᾰ", "i": "ῐ", "u": "ῠ"},
    ("C23G", "*"): {"a": "α̥", "e": "ε̥"},
    ("C37C", "*"): {"a": "а̣̂", "u": "у̣̂"},
}


def charset(ranges):
    for token in ranges.split():
        bounds = token.split("-")
        for cp in range(int(bounds[0], 16), int(bounds[-1], 16) + 1):
            if cp > 32 and cp != 160 and unicodedata.category(chr(cp)) not in ("Cc", "Cs"):
                yield chr(cp)


def inventory(directory, families):
    files = sorted(p for p in directory.iterdir() if p.suffix.lower() == ".ttf")
    require(files, "No TrueType files found")
    fmt = "%{family[0]}\t%{style[0]}\t%{charset}\n"
    records = subprocess.check_output(["fc-query", "-f", fmt, *files], text=True).splitlines()
    require(len(records) == len(files), "Expected one face per file")
    faces = []
    for path, record in zip(files, records):
        family, style, ranges = record.split("\t")
        if families and family not in families:
            continue
        face = "regular" if style == "Normal" else style.lower().replace(" ", "-")
        require(face in ("regular", "bold", "italic", "bold-italic"), f"{path}: unknown style {style}")
        faces.append((path, family, face, list(charset(ranges))))
    missing = set(families) - {f[1] for f in faces}
    require(not missing, f"Missing families: {sorted(missing)}")
    return faces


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
            readings[char] = value if plan.get("status") == "converted" else None
        yield path, family, face, readings


def chart(directory, number, path, family, face, readings, writer):
    """Rasterize only the source. Never embed or copy a private font into the report."""
    font = ImageFont.truetype(str(path), 48, layout_engine=ImageFont.Layout.BASIC)
    boxes = {char: font.getbbox(char) for char in readings}
    width = max(80, max(r-l for l, t, r, b in boxes.values())+4)
    height = max(80, max(b-t for l, t, r, b in boxes.values())+4)
    sheet = Image.new("L", (width, height*len(readings)), 255)
    draw = ImageDraw.Draw(sheet)
    shapes = defaultdict(set)
    for i, (char, value) in enumerate(readings.items()):
        left, top, right, bottom = boxes[char]
        x, y = (width-left-right)//2, i*height + (height-top-bottom)//2
        draw.text((x, y), char, font=font, fill=0)
        if value:
            tile = sheet.crop((0, i*height, width, (i+1)*height))
            shapes[unicodedata.normalize("NFC", value)].add(tile.tobytes())
    sheet.save(directory / f"{number}.png")
    expected = {**READINGS.get((family, "*"), {}), **READINGS.get((family, face), {})}
    errors = [f"{path.name}: {char!r} expected {value!r}, got {readings.get(char)!r}"
              for char, value in expected.items() if readings.get(char) != value]
    target = "Monomakh" if family.endswith("ST") else "Cambria"
    title = escape(f"{family} · {face} · {path.name}")
    rows = []
    for i, (char, value) in enumerate(readings.items()):
        status = "converted" if value else "review"
        if value and len(shapes[unicodedata.normalize("NFC", value)]) > 1:
            status = "collision"
        if char in expected and value != expected[char]:
            status = "mismatch"
        writer.writerow([path.name, family, face, char, codes(char), value or "", codes(value or ""), status])
        rows.append(f'<tr class="{status}"><td>{escape(char)} {codes(char)}</td>'
                    f'<td><div style="background-position:0 -{i*height}px"></div></td>'
                    f'<td class="output">{escape(value or "")}</td><td>{codes(value or "")}</td>'
                    f'<td>{status}</td></tr>')
    html = f"""<!doctype html><meta charset="utf-8"><title>{title}</title>
<style>body{{font:16px sans-serif}}td,th{{padding:0 12px;text-align:left}}
div{{background:url({number}.png);height:{height}px;width:{width}px}}
.output{{font:{"italic" if "italic" in face else "normal"} {"bold" if "bold" in face else "normal"} 48px {target},serif}}
.review{{background:#eee}}.collision{{background:#fff1cf}}.mismatch{{background:#ffc5bc}}</style>
<a href="index.html">All faces</a><h1>{title}</h1>
<table><tr><th>Input</th><th>Davor</th><th>Unicode</th><th>Code points</th><th>Check</th></tr>
{''.join(rows)}</table>"""
    (directory / f"{number}.html").write_text(html, encoding="utf-8")
    count = sum(v is not None for v in readings.values())
    entry = f'<li><a href="{number}.html">{title}</a> — {count}/{len(readings)} converted</li>'
    return entry, errors, len(expected)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("fonts", type=Path)
    parser.add_argument("directory", type=Path, help="New directory for local comparison charts")
    parser.add_argument("--family", action="append", default=[], help="Limit to this family; repeatable")
    args = parser.parse_args()
    faces = inventory(args.fonts.resolve(), args.family)
    args.directory.mkdir(parents=True, exist_ok=False)
    entries, errors = [], []
    checked = 0
    supported = set()
    with tempfile.TemporaryDirectory() as temp, (args.directory / "slots.tsv").open(
            "x", encoding="utf-8", newline="") as log:
        writer = csv.writer(log, delimiter="\t")
        writer.writerow(["file", "family", "face", "input", "input_codes", "output", "output_codes", "status"])
        # Bound the XSLT plan's memory use, even for the full collection.
        for start in range(0, len(faces), 64):
            for item in probe(faces[start:start+64], Path(temp).resolve()):
                entry, failures, count = chart(args.directory, len(entries), *item, writer)
                checked += count
                if any(item[3].values()):
                    supported.add(item[1])
                entries.append(entry)
                errors.extend(failures)
    families = {f[1] for f in faces}
    summary = (f"{len(faces)} faces, {len(supported)}/{len(families)} families with conversions, "
               f"{checked} reference readings, {len(errors)} mismatches")
    index = f"""<!doctype html><meta charset="utf-8"><title>Davor audit</title><h1>{summary}</h1>
<p>No conversions: {escape(', '.join(sorted(families - supported)) or 'none')}.</p>
<p>Collision: distinct source bitmaps give the same normalized text. Inspect these; variants can be intentional.
Review: unresolved by the stylesheet. Mismatch: disagrees with a reviewed reading or the source slot is absent.
Unicode text uses local fonts and may fall back.</p><pre>{escape(chr(10).join(errors))}</pre>
<ul>{''.join(entries)}</ul>"""
    (args.directory / "index.html").write_text(index, encoding="utf-8")
    print(summary)
    return int(bool(errors))


if __name__ == "__main__":
    raise SystemExit(main())
