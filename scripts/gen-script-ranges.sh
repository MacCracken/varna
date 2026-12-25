#!/bin/sh
# Generate the Unicode ranges of every registered script from the Unicode Character
# Database, and write them into src/script.cyr between its two marker lines.
#
# A code point belongs to a script when its Script property is that script, or when its
# Script_Extensions property lists it (UAX #24). Unassigned code points are in neither
# file, so they are in no script. varna's "Kana" is Hiragana and Katakana together, so
# it takes the code points of both ("Hira" and "Kana").
#
# <dir> holds Scripts.txt and ScriptExtensions.txt of ONE Unicode version, taken from
#   https://www.unicode.org/Public/<version>/ucd/
# The version written into src/script.cyr is read from their first lines.
#
# Usage: ./scripts/gen-script-ranges.sh [--check] <dir>
#   --check   write nothing; exit 1 when src/script.cyr does not hold these ranges
#
# A new script takes a line in the table below, a constructor in src/script.cyr that
# calls its _script_ranges_<code>, and one more run of this.
set -e

CHECK=0
if [ "$1" = "--check" ]; then CHECK=1; shift; fi
DIR="$1"
if [ -z "$DIR" ] || [ ! -f "$DIR/Scripts.txt" ] || [ ! -f "$DIR/ScriptExtensions.txt" ]; then
    echo "Usage: $0 [--check] <dir with Scripts.txt and ScriptExtensions.txt>" >&2
    exit 2
fi

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$REPO_ROOT/src/script.cyr"
BEGIN='# --- begin generated ranges (scripts/gen-script-ranges.sh) ---'
END='# --- end generated ranges ---'

# varna's code, the UCD's long name (Scripts.txt), its short name (ScriptExtensions.txt).
TABLE='Latn Latin Latn
Arab Arabic Arab
Deva Devanagari Deva
Hani Han Hani
Cyrl Cyrillic Cyrl
Hang Hangul Hang
Kana Hiragana Hira
Kana Katakana Kana
Grek Greek Grek
Xsux Cuneiform Xsux
Egyp Egyptian_Hieroglyphs Egyp
Thai Thai Thai
Beng Bengali Beng
Taml Tamil Taml
Ethi Ethiopic Ethi
Hebr Hebrew Hebr
Geor Georgian Geor
Mymr Myanmar Mymr
Khmr Khmer Khmr
Laoo Lao Laoo
Glag Glagolitic Glag
Bopo Bopomofo Bopo'

version_of() { sed -n '1s/^# [A-Za-z]*-\([0-9.]*\)\.txt.*/\1/p' "$1"; }
VERSION=$(version_of "$DIR/Scripts.txt")
if [ -z "$VERSION" ] || [ "$VERSION" != "$(version_of "$DIR/ScriptExtensions.txt")" ]; then
    echo "error: Scripts.txt and ScriptExtensions.txt do not name one Unicode version" >&2
    exit 1
fi
for f in "$BEGIN" "$END"; do
    if [ "$(grep -cxF -- "$f" "$SRC")" != 1 ]; then
        echo "error: $SRC does not hold exactly one line: $f" >&2
        exit 1
    fi
done

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

# One line per run in the files: "<script's place in the table> <code> <lo> <hi>", decimal.
printf '%s\n' "$TABLE" > "$TMP/table"
awk '
function hex(s,   i, n) {
    n = 0; s = toupper(s)
    for (i = 1; i <= length(s); i++) n = n * 16 + index("0123456789ABCDEF", substr(s, i, 1)) - 1
    return n
}
FNR == NR {
    if (!($1 in place)) place[$1] = ++count
    long[$2] = $1; short[$3] = $1
    next
}
{ sub(/#.*/, "") }
!/;/ { next }
{
    split($0, field, ";"); gsub(/[ \t]/, "", field[1])
    if (split(field[1], run, /\.\./) == 1) run[2] = run[1]
    n = split(field[2], names, " ")
    for (i = 1; i <= n; i++) {
        code = ""
        if (FILENAME ~ /ScriptExtensions\.txt$/) { if (names[i] in short) code = short[names[i]] }
        else if (names[i] in long) code = long[names[i]]
        if (code != "") print place[code], code, hex(run[1]), hex(run[2])
    }
}' "$TMP/table" "$DIR/Scripts.txt" "$DIR/ScriptExtensions.txt" | sort -k1,1n -k3,3n -k4,4n > "$TMP/runs"

# Join runs that touch or overlap, and write one function per script.
awk -v version="$VERSION" '
function flush_run() { if (lo >= 0) printf "    _script_add_range(s, 0x%04X, 0x%04X);\n", lo, hi }
function close_fn() { if (code != "") { flush_run(); print "    return s;"; print "}" } }
BEGIN { lo = -1; print "# Unicode " version ", Scripts.txt and ScriptExtensions.txt. Do not edit by hand." }
$2 != code {
    close_fn(); code = $2; lo = -1
    print ""; print "fn _script_ranges_" tolower(code) "(s) {"
}
{
    if (lo >= 0 && $3 <= hi + 1) { if ($4 > hi) hi = $4 }
    else { flush_run(); lo = $3; hi = $4 }
}
END { close_fn() }' "$TMP/runs" > "$TMP/section"

awk -v begin="$BEGIN" -v end="$END" -v section="$TMP/section" '
$0 == begin { print; while ((getline line < section) > 0) print line; skip = 1; next }
$0 == end { skip = 0 }
!skip { print }' "$SRC" > "$TMP/script.cyr"

if [ "$CHECK" = 1 ]; then
    if cmp -s "$TMP/script.cyr" "$SRC"; then
        echo "src/script.cyr holds Unicode $VERSION's ranges"
        exit 0
    fi
    echo "error: src/script.cyr does not hold Unicode $VERSION's ranges" >&2
    exit 1
fi
cat "$TMP/script.cyr" > "$SRC"
echo "src/script.cyr: Unicode $VERSION, $(grep -c _script_add_range "$TMP/section") ranges"
