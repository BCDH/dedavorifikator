#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
output=$(mktemp)
trap 'rm -f "$output"' EXIT

saxon -s:"$root/tests/regression.xml" -xsl:"$root/dedavorifikator.xsl" -o:"$output"

paragraph="//*[local-name()='document']/*[local-name()='body']/*[local-name()='p']"

assert_xpath() {
    local expression=$1
    local expected=$2
    local actual
    actual=$(xmllint --xpath "$expression" "$output")
    if [[ "$actual" != "$expected" ]]; then
        echo "Assertion failed: $expression" >&2
        echo "Expected: $expected" >&2
        echo "Actual:   $actual" >&2
        exit 1
    fi
}

assert_xpath "string(($paragraph)[1]//*[local-name()='t'])" "A"
assert_xpath "string(($paragraph)[2]//*[local-name()='t'])" "Я"
assert_xpath "string(($paragraph)[2]//*[local-name()='rFonts']/@*[local-name()='ascii'])" "Times New Roman"
assert_xpath "string(($paragraph)[2]//*[local-name()='rFonts']/@*[local-name()='hAnsi'])" "Cambria"
assert_xpath "string(($paragraph)[3]//*[local-name()='t'])" "А Б"
assert_xpath "string-length(($paragraph)[4]//*[local-name()='t'])" "6"
assert_xpath "string(($paragraph)[4]//*[local-name()='t']/@xml:space)" "preserve"
assert_xpath "string(($paragraph)[5]//*[local-name()='t'])" "Ž"
assert_xpath "string(($paragraph)[6]//*[local-name()='t'])" "А"
assert_xpath "string(($paragraph)[7]//*[local-name()='rFonts']/@*[local-name()='ascii'])" "Cambria"
assert_xpath "string(($paragraph)[7]//*[local-name()='rFonts']/@*[local-name()='hAnsi'])" "Cambria"
assert_xpath "string(($paragraph)[7]//*[local-name()='rFonts']/@*[local-name()='eastAsia'])" "Bukyvede"
assert_xpath "string(($paragraph)[7]//*[local-name()='rFonts']/@*[local-name()='cs'])" "Cambria"
assert_xpath "string(($paragraph)[8]//*[local-name()='t'])" "A"
assert_xpath "string(($paragraph)[9]//*[local-name()='rFonts']/@*[local-name()='ascii'])" "Bukyvede"
assert_xpath "string(($paragraph)[9]//*[local-name()='rFonts']/@*[local-name()='hAnsi'])" "Times New Roman"
assert_xpath "string(($paragraph)[10]//*[local-name()='t'])" "Α"
assert_xpath "string(($paragraph)[11]//*[local-name()='t'])" "А̀"
assert_xpath "string(($paragraph)[12]//*[local-name()='t'])" "А̃"
assert_xpath "string(($paragraph)[13]//*[local-name()='t'])" "ἀ"

python3 -B "$root/tests/glyphs.py"

echo "Regression tests passed."
