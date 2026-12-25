# varna's "Kana" is Hiragana and Katakana, where ISO 15924's Kana is Katakana only — open

> **2026-12-24, varna 2.7.0:** points 1 and 3 below are fixed. The registry gives Japanese `["Kana",
> "Hani"]` and Korean `["Hang","Hani"]`, and `tests/invariants.tcyr` holds the registry's scripts and
> the scripts' language lists to each other, so they cannot drift again. **Point 2 is open.** Cyrius
> 6.7.24 changes nothing here: it waits for a decision, because either repair changes what the code
> `"Kana"` means or removes it, and shabdakosh's `shbdk_detect_script` compares against it. That is a
> breaking change, for a major version. The severity below is point 1's.

**Status:** 🟡 **OPEN** (point 2). Was "Japanese is registered with Kana only, so a kanji word never
suggests Japanese". Verified 2026-11-17 against varna 2.6.0 (`1c03ff6`), as folded by shabdakosh
(`[deps.varna] tag = "2.6.0"`). The repro exits 1.
**Placement:** unpinned.
**Discovered:** 2026-11-17, by shabdakosh's M3 sweep (shabdakosh 3.1.3). Its language hint lists the
registry languages written in the detected script, and no Han word ever listed Japanese.
**Reporter:** shabdakosh 3.1.3 (`shbdk_detect_language_hint`, `src/dictionary/detect.cyr`).
**Severity:** Medium for Japanese text. Most Japanese words are written with kanji: 日本 (Japan) and
人々 (people) are kanji only, and ひら漢字 mixes kana and kanji. For any of them, a consumer asking which
languages use the word's script gets Chinese and Literary Chinese, never Japanese.
**Affects:** varna 2.6.0:
- the `ja` registry entry, `_li_new_geo("ja", "Japanese", "Kana", …)` (`src/registry.cyr:383`);
- `script_kana` (`src/script.cyr:178`).

## Summary

**1. The registry gives Japanese one script.** Each registry language carries a scripts vec
(`registry_info_scripts`). Japanese's holds only `"Kana"`, so the only languages with `"Hani"` are `lzh`
and `zh`. Japanese is written in kanji, hiragana and katakana together: ISO 15924's `Jpan` is "Japanese
(alias for Han + Hiragana + Katakana)".

varna's own script data disagrees with its registry. `script_cjk()` (`Hani`) lists `ja` (and `ko`)
among its languages (`src/script.cyr:144-146`), but the registry, which consumers query by script, does
not.

**2. varna's `"Kana"` is Hiragana and Katakana.** `script_kana` is named "Kana (Hiragana + Katakana)" and
covers `3040–309F` (Hiragana) as well as `30A0–30FF` and `31F0–31FF` (Katakana). In ISO 15924, `Kana`
(411) is Katakana only; Hiragana is `Hira` (410), and both together are `Hrkt` (412). So a hiragana word
reports `Kana`, a code that in the standard means a script the word does not use.

**3. Korean has the same question.** The registry gives `ko` only `"Hang"`. Korean also uses Hanja:
ISO 15924's `Kore` is "Korean (alias for Hangul + Han)", and `script_cjk()` lists `ko`. Whether to list
Han for modern Korean is varna's call. It is noted here because it is the same registry-versus-script
mismatch.

## Reproduction

`repros/2026-11-17-japanese-registry-lists-only-kana.cyr` lists the registry languages written in Hani
(`lzh zh` on 2.6.0, `lzh zh ja ko` on 2.7.0) and checks whether script `"Kana"` contains U+3042 あ
(HIRAGANA LETTER A). It exits 1 while it does.

**What a consumer saw:** shabdakosh 3.1.3's detection and hints on varna 2.6.0.

| Word | Script | Hints |
|---|---|---|
| 日本 (kanji) | Hani | lzh zh |
| 人々 (kanji + 々) | Hani | lzh zh |
| ひら漢字 (kana + kanji) | Hani (Kana since shabdakosh's fix; see below) | lzh zh (ja since the fix) |
| ひらがな (hiragana) | Kana | ja |

(々 U+3005 was itself outside varna's Han ranges. That was
[another issue](archived/2026-11-17-script-ranges-cover-part-of-each-unicode-script.md), closed at 2.7.0.)

## Root cause

`_li_new_geo` takes a single script code, and no entry adds a second one. The script-level language
lists (`_script_add_lang`) and the registry are maintained separately, and they have drifted.

## Proposed fix

- **Registry** (done at 2.7.0): give `ja` the scripts its orthography uses: `Hani` plus the kana. If the vec is kept to
  scripts varna defines, that is `["Hani", "Kana"]` today, or `["Hani", "Hira", "Kana"]` after the
  split below. Decide `ko`'s Han the same way.
- **Script codes:** either recode varna's combined syllabary as `Hrkt`, the ISO alias for Hiragana +
  Katakana, or split it as Unicode 17's `Scripts.txt` assigns them:
  - `Hira`: `3041–3096`, `309D–309F`, `1B001–1B11F`, `1B132`, `1B150–1B152`, `1F200`;
  - `Kana`: `30A1–30FA`, `30FD–30FF`, `31F0–31FF`, `32D0–32FE`, `3300–3357`, `FF66–FF6F`, `FF71–FF9D`,
    `1AFF0–1AFFE`, `1B000`, `1B120–1B122`, `1B155`, `1B164–1B167`.

  The shared marks (`3099–309C`, `30A0`, `30FB–30FC`) go to both through Script_Extensions. Splitting
  follows the Script property, which the range issue proposes as the source.
- **One source of truth** (done at 2.7.0, by a test in both directions): derive the registry's scripts and the script-level language lists from the
  same data, so they cannot disagree again.

## Consumer-side workaround

(Written against 2.6.0, about point 1.)

None that belongs in a consumer. shabdakosh's hints read `registry_info_scripts` only, and patching in
`ja` there would hard-code varna's data.

One related choice was shabdakosh's own, and it has fixed it independently of this issue (shabdakosh 3.1.4).
Its majority vote took the script that comes first in `script_all_codes` on a tie, so ひら漢字 (two kana,
two kanji) was Hani. It now reports the kana script for any word that mixes kana with Han, and Hangul
for one that mixes Hangul with Han. With that, ひら漢字 hints `ja` today. A kanji-only word (日本, 人々)
still can't, until the registry lists Han for Japanese.
