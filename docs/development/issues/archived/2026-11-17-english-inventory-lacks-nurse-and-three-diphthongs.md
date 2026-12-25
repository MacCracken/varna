# The English (General American) inventory has no NURSE vowel and no PRICE, MOUTH or CHOICE diphthong

> **RESOLVED — varna 2.7.0 (2026-12-24).** All four are in `phoneme_english`: `ɝ`, `aɪ`, `aʊ` and `ɔɪ`,
> so it is 24 consonants and 16 vowels. The inventory was checked against Hillenbrand (2003), "American
> English: Southern Michigan", JIPA 33(1), 121–126, the IPA Illustration of a General American variety,
> and links to it. He writes one rhotic vowel, `ɚ`, for stressed and unstressed syllables; varna writes
> it `ɝ`, the letter for the stressed one, and marks it with the new feature `PhonemeFeature.Rhotacized`.
> The British English overlay has `ɜː` in its place, from Roach (2004), p. 243. The repro exits 0. See
> CHANGELOG [2.7.0].

**Status:** ✅ **RESOLVED** in varna 2.7.0 (2026-12-24). Was 🟡 **OPEN**. Verified 2026-11-17 against varna 2.6.0 (`1c03ff6`), as folded by shabdakosh
(`[deps.varna] tag = "2.6.0"`). The repro exits 1.
**Placement:** unpinned. It touches the same data as the roadmap's *Re-source the 38 unsourced
inventories* (English is one of the 38) and *A full RP inventory*.
**Discovered:** 2026-11-17, by shabdakosh's M3 sweep (shabdakosh 3.1.3, `docs/development/roadmap.md`, M3).
That sweep removed shabdakosh's own causes of false `validate()` flags (an `IY` mapped to /e/, affricates
written without the tie bar), and these four phonemes are what remained.
**Reporter:** shabdakosh 3.1.3 (`shbdk_dict_validate`, `src/dictionary/validate.cyr`;
`docs/architecture/001-phoneme-ipa-bridge-and-validation.md`).
**Severity:** Medium. Validating a correct General American dictionary against `registry_phonemes("en")`
reports **3,113 of 10,617** entries (29%) as using phonemes outside English, all of them false. The four
missing phonemes are among the most frequent English vowels, so any consumer that checks English
pronunciations against this inventory sees the same.
**Affects:** varna 2.6.0, `phoneme_english` (`src/phoneme.cyr:479`), and through it
`registry_phonemes("en")` (`src/registry.cyr:576`). `inventory_sources(phoneme_english())` is empty: the
inventory cites no work.

## Summary

`phoneme_english` is labelled "English (General American): 24 consonants + 12 vowels". Its vowels are:

```
iː ɪ eɪ ɛ æ ɑː ɔː oʊ ʊ uː ʌ ə
```

It has the closing diphthongs of FACE (`eɪ`) and GOAT (`oʊ`), but four of General American's stressed
vowel phonemes are absent in every spelling:

| Lexical set (Wells) | Example | Expected | In `phoneme_english` |
|---|---|---|---|
| NURSE | *bird*, *world*, *her* | `ɝ` (GA; `ɜː` in RP, `ɜ` broad) | none of `ɝ`, `ɜ`, `ɜː` |
| PRICE | *my*, *time*, *advice* | `aɪ` | no |
| MOUTH | *now*, *about*, *around* | `aʊ` | no |
| CHOICE | *boy*, *avoid*, *annoy* | `ɔɪ` | no |

Could the omissions be an analysis rather than a gap?

- **NURSE** could be read as `/ə/ + /ɹ/`, since both are listed, but nothing in the inventory or its
  comment says that is the intended analysis.
- **The three diphthongs** have no such reading. `/a/` is not listed at all, and pairing `ɑː` or `ɔː`
  with `ɪ` / `ʊ` would be a sequence of two vowels, not a diphthong.

If the omissions are an analysis, the inventory should state it, so a consumer can decompose. If not,
they are gaps: mainstream descriptions of General American list all four as phonemes.

## Reproduction

`repros/2026-11-17-english-inventory-lacks-nurse-and-three-diphthongs.cyr` checks
`registry_phonemes("en")` for each symbol, prints the result, and exits 1 while any of the four is
missing:

```
NURSE ɝ (GA): no
NURSE ɜ: no
NURSE ɜː (RP): no
PRICE aɪ: no
MOUTH aʊ: no
CHOICE ɔɪ: no
FACE eɪ (present, for contrast): yes
GOAT oʊ (present, for contrast): yes
```

**The consumer measurement.** shabdakosh validates its built-in General American dictionary (CMUdict,
10,617 words) with `shbdk_dict_validate`. That transcribes each svara phoneme to IPA and asks
`phoneme_has`, treating `x` / `xː` and `t͡ʃ` / `tʃ` as one phoneme. Each flagged entry uses at least one
of the four missing phonemes, and an entry can use more than one:

| Missing phoneme | Entries | Examples |
|---|---:|---|
| NURSE `ɜ` | 2,051 | absurd, actor, world |
| PRICE `aɪ` | 970 | abide, advice, aisle |
| MOUTH `aʊ` | 250 | about, allow, around |
| CHOICE `ɔɪ` | 87 | adjoin, alloy, avoid |
| **any of them** | **3,113** | |

No other phoneme is flagged.

## Root cause

The inventory is one of the 38 that cite no source (the roadmap's re-sourcing item). Its vowel list
matches none of the General American descriptions the reporter knows of:

- it uses RP-style length marks (`iː ɑː ɔː uː`), yet lacks RP's `ɜː`;
- it keeps two of the closing diphthongs and drops the other three.

With no source and no stated analysis, these read as omissions.

## Proposed fix

When English is re-sourced, add the four to the General American inventory:

- **NURSE:** `ɝ` (the stressed r-coloured vowel, with `ɚ` as its unstressed counterpart if varna lists
  one), or `ɜː` if varna keeps the length notation the list already uses;
- **PRICE / MOUTH / CHOICE:** `aɪ`, `aʊ`, `ɔɪ`, as vowels with the diphthong treatment `eɪ` / `oʊ` already
  have.

The header's count becomes 16 vowels (or 17 with `ɚ`).

Candidate sources. **These were not read against the primary text by the reporter**, so varna's
research → refute → read-the-primary-text method applies before any is linked:

- **General American:** Ladefoged's "American English" illustration in the *Handbook of the
  International Phonetic Association* (1999); Wells (1982), *Accents of English*, vol. 3, the General
  American chapter.
- **RP** (for the roadmap's RP alternative, which already notes `ɜː` from Roach 2004): Cruttenden
  (1994), already in `src/sources.cyr` for the English phonotactic profile, lists `ɜː aɪ aʊ ɔɪ`.

## Consumer-side workaround

None that is honest. shabdakosh reports the four as they are and does not filter them out of
`validate()`: dropping them in one consumer would hide the inventory question from every other consumer
of `registry_phonemes("en")`. Its documentation explains the 3,113 flags as this gap
(`docs/architecture/001-phoneme-ipa-bridge-and-validation.md`).

shabdakosh will pick up whichever spelling varna chooses:

- It already matches `ɜ` against `ɜː` (its length normalisation).
- If varna uses `ɝ`, shabdakosh will add `ɜ` ↔ `ɝ` to its membership check in the same release that
  bumps `[deps.varna]`. Its own canonical NURSE symbol is `ɜ`, from svara's `VOWEL_BIRD`.
