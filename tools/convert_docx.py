#!/usr/bin/env python3
"""Replay dedavorifikator.xsl on a DOCX copy. Default to strict delivery."""
import argparse
import collections
import csv
import hashlib
import json
import re
import subprocess
import sys
import tempfile
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path

XSL = Path(__file__).resolve().parents[1] / "dedavorifikator.xsl"
W = "{http://schemas.openxmlformats.org/wordprocessingml/2006/main}"
FIELDS = ("part", "paragraph", "run", "text_node", "start", "end", "status", "slot",
          "font", "origin", "rule", "input", "output", "input_codes", "output_codes", "context", "element", "face",
          "mapping")


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def codes(value):
    return " ".join(f"U+{ord(c):04X}" for c in value)


def structure(element):
    return (element.tag, element.attrib, element.text, element.tail,
            [structure(child) for child in element])


def require(condition, detail):
    if not condition:
        raise ValueError(detail)


def text_nodes(run):
    """Keep Word's document order, including text from tracked deletions."""
    return [node for node in run if node.tag in (W+"t", W+"delText")]


def audit(part, source, result, report, spans, issues, totals):
    """Match the transform's plan to the actual serialized input and output."""
    runs = list(source.iter(W+"r"))
    output = list(result.iter(W+"r"))
    require(len(runs) == len(output) == len(report), f"{part}: run count changed")
    paragraphs = {r: i for i, p in enumerate(source.iter(W+"p"), 1) for r in p.iter(W+"r")}
    for i, (run, after, plan) in enumerate(zip(runs, output, report), 1):
        where = f"{part}, run {i}"
        require(plan.get("index") == str(i), where)
        status = plan.get("status")
        totals[status] += 1
        fonts = {f.get("slot"): f for f in plan.findall("f")}
        old, new = text_nodes(run), text_nodes(after)
        require(len(old) == len(new), f"{where}: text node count changed")
        if status != "ordinary":
            require(len(old) == len(plan.findall("t")), f"{where}: incomplete trace")
        if status == "unresolved":
            # Other runs inside a text box are audited independently.
            for tag in ("rPr", "t", "delText", "sym", "instrText", "delInstrText"):
                require(list(map(structure, run.findall(W+tag))) ==
                        list(map(structure, after.findall(W+tag))), f"{where}: unresolved run changed")
        if status == "converted":
            for slot, font in fonts.items():
                target = font.get("target")
                if target:
                    props = after.find(W+"rPr/"+W+"rFonts")
                    require(props is not None and props.get(W+slot) == target, f"{where}: font mismatch")
        context = ""
        if status == "unresolved":
            context = "".join(t.text or "" for r in runs[max(0, i-6):i+5]
                              if paragraphs.get(r) == paragraphs.get(run) for t in text_nodes(r))
            for issue in plan.findall("issue"):
                value = issue.get("in")
                element = issue.get("element")
                # w:sym/@w:char is a font-specific hex slot, not Unicode text.
                points = "" if element == "sym" else codes(value)
                row = [part, paragraphs.get(run, ""), i, "", "", "", status, "",
                       issue.get("font"), "", issue.get("rule"), value, value, points,
                       points, context, element, "", ""]
                spans.writerow(row)
                issues.writerow(row)
        for j, (a, b) in enumerate(zip(old, new), 1):
            raw, actual = a.text or "", b.text or ""
            require(not raw or actual, f"{where}: lost text")
            require(a.tag == b.tag, f"{where}: changed text element")
            require(a.attrib == b.attrib, f"{where}: changed text attributes")
            require(actual.count("?") <= raw.count("?") and actual.count("\ufffd") <= raw.count("\ufffd"),
                    f"{where}: new placeholder")
            totals["input_characters"] += len(raw)
            totals["output_characters"] += len(actual)
            totals["changed_nodes"] += raw != actual
            if status == "ordinary":
                require(raw == actual, f"{where}: ordinary text changed")
                continue
            t = plan.findall("t")[j-1]
            require(W+t.get("element") == a.tag, f"{where}: wrong text element in trace")
            pos, expected = 0, []
            for span in t:
                slot = span.get("slot")
                font = fonts.get(slot, {})
                before = span.get("in")
                value = before if status == "unresolved" else span.get("out")
                require(raw[pos:pos+len(before)] == before and bool(value), f"{where}: lost span")
                rule = span.get("rule")
                if t.get("normalize") and status == "converted":
                    rule += "+indentation"
                row = [part, paragraphs.get(run, ""), i, j, pos, pos+len(before), status,
                       slot, font.get("name", ""), font.get("origin", ""), rule, before,
                       value, codes(before), codes(value), context, t.get("element"), font.get("face", ""),
                       span.get("mapping")]
                spans.writerow(row)
                if rule.startswith("unknown-"):
                    issues.writerow(row)
                pos += len(before)
                expected.append(value)
            predicted = "".join(expected)
            if t.get("normalize") and status == "converted":
                predicted = re.sub(r"\n[ \t\r\n]+", " ", predicted)
            require(pos == len(raw) and actual == predicted, f"{where}: trace disagrees with output")


def convert(source, dest, review=False, verify=False, old_cyrillic_font=None):
    source, dest = source.resolve(), dest.resolve()
    if old_cyrillic_font is not None:
        require(bool(old_cyrillic_font.strip()), "Expected an Old Cyrillic font name")
    require(source.suffix.lower() == ".docx", "Expected an original .docx file")
    sha, revision = digest(source), digest(XSL)
    totals, parts = collections.Counter(), []
    with zipfile.ZipFile(source) as package, tempfile.TemporaryDirectory() as tmp:
        temp = Path(tmp)
        names = package.namelist()
        require("word/document.xml" in names and len(names) == len(set(names)), "Invalid DOCX package")
        require(not any(n.startswith("_xmlsignatures/") for n in names), "Cannot preserve a signed package")
        styles = temp / "styles.xml"
        if "word/styles.xml" in names:
            styles.write_bytes(package.read("word/styles.xml"))
        dest.mkdir(parents=True, exist_ok=False)
        with (dest / "spans.tsv").open("x", encoding="utf-8", newline="") as log, \
                (dest / "review.tsv").open("x", encoding="utf-8", newline="") as review_file:
            spans, issues = (csv.writer(f, delimiter="\t", lineterminator="\n") for f in (log, review_file))
            spans.writerow(FIELDS)
            issues.writerow(FIELDS)
            converted = {}
            for name in names:
                if not name.startswith("word/") or not name.endswith(".xml"):
                    continue
                data = package.read(name)
                xml = ET.fromstring(data)
                if next(xml.iter(W+"r"), None) is None:
                    continue
                parts.append(name)
                inp, out, trace = (temp / n for n in ("in.xml", "out.xml", "report.xml"))
                inp.write_bytes(data)
                args = ["saxon", f"-xsl:{XSL}", f"part-name={name}", f"source-sha256={sha}",
                        f"converter-revision={revision}"]
                if styles.exists():
                    args.append(f"styles-uri={styles.as_uri()}")
                if old_cyrillic_font is not None:
                    args.append(f"old-cyrillic-font={old_cyrillic_font}")
                # Always produce a temporary review copy. Gate the actual DOCX after auditing all parts.
                subprocess.run(args + [f"-s:{inp}", f"-o:{out}", f"report-uri={trace.as_uri()}"], check=True)
                result = ET.parse(out).getroot()
                audit(name, xml, result, ET.parse(trace).getroot(), spans, issues, totals)
                if verify:
                    again = temp / "again.xml"
                    subprocess.run(args + [f"-s:{out}", f"-o:{again}"], check=True)
                    require(structure(result) == structure(ET.parse(again).getroot()),
                            f"{name}: repeated conversion changed the result")
                converted[name] = out.read_bytes()
        require(parts, "No Word runs found")
        require(sha == digest(source) and revision == digest(XSL), "Input changed during verification")
        blocked = bool(totals["unresolved"] and not review)
        summary = {"source": source.name, "source_sha256": sha, "stylesheet_sha256": revision,
                   "parts": parts, "runs": sum(totals[s] for s in ("ordinary", "converted", "unresolved")),
                   **totals, "unresolved": totals["unresolved"], "second_pass_verified": verify,
                   "status": "blocked" if blocked else ("review" if review else "complete")}
        if old_cyrillic_font is not None:
            summary["old_cyrillic_font"] = old_cyrillic_font
        if not blocked:
            target = dest / (source.stem + (".review.docx" if review else ".unicode.docx"))
            staged = temp / "copy.docx"
            with zipfile.ZipFile(staged, "w") as out_zip:
                out_zip.comment = package.comment
                for item in package.infolist():
                    name = item.filename
                    out_zip.writestr(item, converted[name] if name in converted else package.read(name))
            with zipfile.ZipFile(staged) as check:
                require(check.testzip() is None, "DOCX integrity check failed")
            with target.open("xb") as f:
                f.write(staged.read_bytes())
            summary["output_sha256"] = digest(target)
        (dest / "summary.json").write_text(json.dumps(summary, indent=2) + "\n", encoding="utf-8")
        return summary


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("directory", type=Path, help="New directory for output and reports")
    parser.add_argument("--review", action="store_true", help="Allow a copy containing original unresolved runs")
    parser.add_argument("--verify", action="store_true", help="Require a second pass to give the same XML")
    parser.add_argument("--old-cyrillic-font", help="Override the stylesheet's Old Cyrillic output font")
    args = parser.parse_args()
    summary = convert(args.source, args.directory, args.review, args.verify, args.old_cyrillic_font)
    print(json.dumps(summary, indent=2))
    return 2 if summary["status"] == "blocked" else 0


if __name__ == "__main__":
    sys.exit(main())
