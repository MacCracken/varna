# Script ranges cover part of each Unicode script: Vietnamese, IPA and fullwidth Latin are in no script, × is Latin

> **RESOLVED — varna 2.7.0 (2026-12-24).** As proposed: `scripts/gen-script-ranges.sh` writes every
> script's ranges into `src/script.cyr` from Unicode's `Scripts.txt` and `ScriptExtensions.txt`, a code
> point belonging where either lists it, and unassigned ones nowhere. The data is Unicode **18.0.0**, the
> version of cyrius 6.7.24's `lib/unicode`: 451 ranges where there were 51. `script_contains_codepoint`
> searches them by halves. The repro exits 0. See CHANGELOG [2.7.0].
>
> Punctuation that Script_Extensions gives to several scripts now counts for each of them: `、` (U+3001)
> is in Hani, Kana, Hang and Bopo. A consumer that votes on a word's code points sees that.

**Status:** ✅ **RESOLVED** in varna 2.7.0 (2026-12-24). Was 🟡 **OPEN**. Verified 2026-11-17 against varna 2.6.0 (`1c03ff6`), as folded by shabdakosh
(`[deps.varna] tag = "2.6.0"`), and compared with Unicode 17.0.0 `Scripts.txt` (2025-07-24) and
`ScriptExtensions.txt` (2025-08-01). The repro exits 1.
**Placement:** unpinned.
**Discovered:** 2026-11-17, by shabdakosh's M3 sweep (shabdakosh 3.1.3). Its script detection is a
majority vote of a word's code points over `script_contains_codepoint`, and the sweep found
Vietnamese letters counted in no script.
**Reporter:** shabdakosh 3.1.3 (`shbdk_detect_script`, `shbdk_detect_language_hint`,
`src/dictionary/detect.cyr`).
**Severity:** Medium.
- A word in a script's missing ranges detects as **no script**, so it gets no language hint.
- A word whose letters are split between covered and missing ranges is judged on the covered ones
  only.
- Two Common symbols count as Latin, so `×` detects as Latin, with 28 language hints.
**Affects:** varna 2.6.0, the `_script_add_range` calls in `src/script.cyr` (51 ranges over 21 scripts).
The Latin one is `script_latin`, at `src/script.cyr:91`.

## Summary

varna's Latin script is four ranges, `0041–005A`, `0061–007A`, `00C0–00FF` and `0100–024F`. That is
Basic Latin through Latin Extended-B. Unicode 17.0's `Scripts.txt` assigns **1,492** code points in 61
ranges to Latin. varna's ranges hold 452 code points, **450** of them Latin. Missing among others:

- **IPA Extensions and modifier letters**: `0250–02B8`, `02E0–02E4`. So `ə ʃ ɹ ɑ` are in no script.
- **Phonetic extensions**: `1D00–1D25`, `1D2C–1D5C`, `1D62–1D65`, `1D6B–1D77`, `1D79–1DBE`.
- **Latin Extended Additional**: `1E00–1EFF`, Vietnamese's precomposed letters (`ở ế ữ`).
- **Latin Extended-C / -D / -E**: `2C60–2C7F`, `A722–A787`, `A78B–A7DC`, `A7F1–A7FF`, `AB30–AB69`.
- **Fullwidth Latin**: `FF21–FF3A`, `FF41–FF5A`.
- **Others**: `ª º` (`00AA`, `00BA`), the ligatures `FB00–FB06`, the letterlike `212A–212B`, `2132`,
  `214E`, the Roman numerals `2160–2188`, the super/subscripts `2071`, `207F`, `2090–209C`, and the
  supplementary `10780–107BA`, `1DF00–1DF2A`.

In the other direction, `00C0–00FF` includes `00D7 ×` and `00F7 ÷`. Their Script is Common and they
have no Script_Extensions, so they are not Latin.

Latin is not alone. Comparing every varna script with `Scripts.txt`:

| Script | Unicode 17 | varna has | Missing | Notable missing ranges |
|---|---:|---:|---:|---|
| Latn | 1,492 | 450 | 1,042 | above |
| Hani | 103,351 | 70,304 | 33,047 | `2E80–2FD5` radicals, `3005 々`, `3007 〇`, `3021–3029`, `F900–FAD9` compatibility, CJK Ext C–I |
| Egyp | 5,105 | 1,110 | 3,995 | `13460–143FA` (Extended-A) |
| Kana | 702 | 198 | 504 | `FF66–FF9D` halfwidth katakana, `32D0–32FE`, `3300–3357`, `1B000–1B122`, `1AFF0–1AFFE` |
| Arab | 1,413 | 1,080 | 333 | `0870–08FF` (Extended-B / -A), `10E60–10EFF`, `1EE00–1EEFF` (mathematical) |
| Hang | 11,739 | 11,522 | 217 | `FFA0–FFDC` halfwidth, `3200–321E`, `3260–327E`, `A960–A97C`, `D7B0–D7FB` |
| Cyrl | 508 | 302 | 206 | `1C80–1C8A`, `2DE0–2DFF`, `A640–A69F` (Extended-B), `1E030–1E08F` |
| Grek | 518 | 350 | 168 | `1D26–1D2A`, `10140–1018E`, `1D200–1D245` |
| Ethi | 523 | 495 | 28 | `1E7E0–1E7FE` |
| Xsux | 1,234 | 1,208 | 26 | `12380–12399` |
| Mymr | 243 | 223 | 20 | `116D0–116E3` |
| Deva | 164 | 154 | 10 | `11B00–11B09` |
| Bopo | 77 | 75 | 2 | `02EA–02EB` |

("varna has" counts the code points of the Unicode script that varna's ranges include. Thai, Beng,
Taml, Hebr, Geor, Khmr, Laoo and Glag miss nothing.)

**Ranges that take in another script's code points.** Most of these are right for detection, because
Unicode's Script_Extensions assigns them to the script varna counts them for:

- Arabic's harakat and punctuation (`064B–0655` scx Arab Syrc; `060C`, `0640`);
- the kana sound marks (`3099–309C` scx Hira Kana) and the prolonged sound mark `30FC`;
- the Devanagari danda (`0964–0965`).

The real errors are the two Latin symbols above, and `03E2–03EF` in Greek, which are **Coptic**
letters.

Every script's ranges also run over unassigned code points (Thai 41, Taml 69, Ethi 65, Laoo 45, and
others). That is harmless today, but it means a future assignment to another script would be
counted here.

## Reproduction

`repros/2026-11-17-script-ranges-cover-part-of-each-unicode-script.cyr` checks one code point per gap
with `script_contains_codepoint(script_by_code(code), cp)`. All 18 answers are wrong on 2.6.0, and it
exits 1.

**What a consumer sees:** shabdakosh 3.1.3's detection on varna 2.6.0.

| Word | Detected | Expected |
|---|---|---|
| `ở` (Vietnamese) | no script | Latn |
| `ʃə` (IPA) | no script | Latn |
| `ＡＢＣ` (fullwidth) | no script | Latn |
| `ｶﾀｶﾅ` (halfwidth katakana) | no script | Kana |
| `×` | Latn, 28 hints | no script (Common) |
| `người` (Vietnamese) | Latn, from 4 of its 5 letters (`ờ` is missed) | Latn, all five letters |

## Root cause

The ranges are hand-written block spans: the main block of each script, plus a few of its
extensions. They were not derived from the Unicode Character Database. Block boundaries are not script
boundaries: × sits inside Latin-1 Supplement, and Coptic inside Greek and Coptic.

## Proposed fix

Generate the ranges from the UCD rather than writing them by hand:

- A code point belongs to a script when its `Script` value is that script, **or** its
  `Script_Extensions` lists it. Script_Extensions is what keeps Arabic's harakat, the kana marks and
  the danda counted, as varna counts them today.
- State the Unicode version the data follows (17.0.0 here), as cyrius's `lib/unicode` tables do.
- Leave unassigned code points out.

This is the standard's own data rather than a linguistic judgement, so it needs no source beyond the
UCD files. varna's corpus method governs language data, and this is not that. A generator that reads
`Scripts.txt` and `ScriptExtensions.txt` would also keep varna current when Unicode adds blocks, which
is how 2.6.0's Glagolitic and Bopomofo had to be added by hand.

## Consumer-side workaround

None in shabdakosh. Its detection votes with `script_contains_codepoint` and nothing else, and copying
a corrected range table into a consumer would fork varna's data. shabdakosh picks the fix up by bumping
`[deps.varna]`, and will add tests for the cases above then.
