# Development Roadmap

> **Current**: 2.7.0 · **Open work only.** Shipped releases are in
> [CHANGELOG.md](../../CHANGELOG.md) and the git tags.
>
> Releases are listed in their intended order, which is not a commitment to ship
> in that order. `(P0)`–`(P4)` are priority. A large item lands in small bites,
> each verified before the next (CLAUDE.md, *Task Sizing*). Renumbered at 2.7.0, which
> shipped as cyrius 6.7.24 and the repair of filed issues: what was planned as 2.6.1, 2.7.0
> and 2.8.0+ is now 2.8.0, 2.9.0 and 2.10.0+.

| Release | Theme | Priority |
|---|---|---|
| 2.8.0 | Coverage scale, continued: PHOIBLE loading, an allophone environment model, word-level romanization, re-sourcing | P3 |
| 2.9.0 | Typology and interchange: PHOIBLE export, WALS codes, cross-cutting queries, ISO 639 | P4 |
| 2.10.0+ | Linguistic depth: prosody, morphology, historical phonology, sign language, Hangul | P4 |

## Data items: the method

Changes to the corpus data are not coding tasks. Each one is a decision about a
language, and none should change silently mid-release. 2.4.1 set the method: every
value is researched independently, then adversarially refuted, and **most proposed
corrections did not survive that**. A reference corpus is damaged as much by churn as
by error, so a value defensible under any mainstream description stays, and the
variety it commits to is named in the source comment. 2.5.3 added a third step:
**read every quote and value against the primary text**. Two of the corpus's
citations turned out to be Wikipedia's text credited to the primary source (Burmese
"Wheatley 1987", Somali "Orwin 1994"), and both had survived an adversarial review
that checked only whether the claim was plausible. JIPA Illustrations set IPA in
custom fonts, so render the page and look rather than trusting extracted text.

## Carried over (not yet assigned to a release)

- [ ] **"Kana" is Hiragana and Katakana together.** ISO 15924's `Kana` is Katakana only,
      `Hira` Hiragana and `Hrkt` both. Recoding or splitting it changes what
      `script_by_code("Kana")` answers, so it waits for a decision and a major version
      ([issue](issues/2026-11-17-japanese-registry-lists-only-kana.md)).
- [ ] **Osatananda (1997, p. 40)** reportedly gives Lao 33 / 35 / 13 / 52 / 31, closer to
      Enfield's prose than Yanagimura's isolation values. That figure is known only
      from Wikipedia. The dissertation (UMI 9801455) is image-only and was not
      reachable at 2.5.3 or 2.5.4. Read it before preferring it.

## 2.8.0 — Coverage scale, continued (P3)

Left open when 2.6.0 shipped (see its CHANGELOG entry for what did).

- [ ] **An allophone environment model that can state the rules left out.** Each new
      set's comment lists rules that are real but not encoded, because the model has
      no "elsewhere" (Spanish spirantization, /ɟ͡ʝ/), no "same syllable" (Mandarin
      [a̟ ʊ] before a nasal coda), no two conditions at once (Japanese devoicing, [ᵈʑ]
      word-initially before /i/), and classes that are labels nothing evaluates
      (Russian voicing assimilation needs "voiced obstruent other than /v vʲ/").
- [ ] **French phonotactics: re-check against Walker (2001) or Tranel (1987).** The
      profile is partial: no reachable source states a template, so `max_coda 1` is a
      view Côté (2000) reports and argues against, and the onset list is his minimum
      (it misses vʁ, *vrai*).
- [ ] **German permitted codas.** Schäfer (2018, §5.2) states them as prose rules, so
      only his exclusions are encoded and every other coda reads unspecified. A source
      that enumerates them (Wiese 1996, which could not be read) would allow a list.
- [ ] **Korean inventory: /ʌ/ is missing.** Lee (1993, JIPA, p. 29) lists it; the
      inventory has i e ɛ a o u ɯ. Re-check the whole inventory against that
      Illustration and its erratum (JIPA 23(2), p. 104: no [f] in the chart, [ɟ] for
      [ʝ]).
- [ ] **Word-level romanization rules.** Arabic's initial hamzah, construct-state tāʼ
      marbūṭah, the article al- and final -iyy; Hebrew's word-initial alef and vocal
      shva; ALA-LC capitalization; Pinyin's apostrophe and word division. Each needs
      word position, which the table model lacks; the same gap as the allophone
      environment model above.
- [ ] **Marks a table can skip while matching.** A Hebrew cantillation mark sorts
      between a vowel point and its vowel letter, so בְּרֵאשִׁ֖ית reads breʼshiyt.
- [ ] **Devanagari → IAST, re-sourced.** v1.x's table cites nothing, and lacks the vowel
      signs ॄ ॢ ॣ (their independent vowels are in it), nukta, avagraha and
      chandrabindu.
- [ ] **Greek → Beta Code: the 16 derived letters.** The diaeresis, macron and breve
      have no place in the TLG's stated order; they follow an analogy (the owner's
      choice) until a TLG statement turns up. Digamma and lunate sigma, which the
      TLG lists, are not in the table.
- [ ] **More ALA-LC tables**: the other Cyrillic languages (ALA-LC has one per
      language) and the Yiddish column of the Hebrew table.
- [ ] **Provenance for grammar, scripts and lexicons.** The grammar profiles' WALS
      claims, the scripts' attestation dates, and the Swadesh and lexicon data are not
      linked yet. Most cite nothing; WALS would be the first entry. The scripts' code
      points are generated from Unicode 18.0.0 since 2.7.0, which `src/script.cyr` says,
      but a script record has no source links to say it with.
- [ ] **Re-source the 37 unsourced inventories**, JIPA Illustrations first, correcting
      each to its source as 2.6.0 did for ja es zh. Each may change data.
- [ ] **A full RP inventory.** The British English overlay adds ɒ and ɜː, removes ɝ and
      drops the t-flap, but Roach (2004) also has the centring diphthongs ɪə eə ʊə, and
      writes e and əʊ where the overlay keeps General American's ɛ and oʊ. An RP
      alternative of English, as Portuguese has, would carry them.
- [ ] **Data-driven inventories**: load PHOIBLE for 2000+ languages, feature-gated,
      as alternatives through `registry_inventories` (one per PHOIBLE InventoryID).
      It needs 2.5.2's JSON for the JSON form, and a CSV load would take bayan's
      `bayan-csv` profile beside `bayan-json`.

## 2.9.0 — Typology and interchange (P4)

The verified typological working data behind 2.3.x is in
[typology-data.md](typology-data.md); read its caveats before extending that work.

- [ ] **PHOIBLE-compatible export**, built on 2.5.2's serializers.
- [ ] **WALS feature-code mapping**: tie the eight WALS-style `GrammarProfile`
      dimensions (2.3.x) to their WALS feature codes.
- [ ] **Cross-cutting typological queries** ("all SOV languages with ejectives").
      Single-axis filters exist (`registry_by_family`, `registry_by_macroarea`); this is
      the combination across grammar, phonology and the registry.
- [ ] **ISO 639 validation**: a static table of valid codes beyond the 51 in the corpus.

## 2.10.0+ — Linguistic depth (P4)

- [ ] Prosody patterns: intonation contours, and rhythm class (stress-, syllable- or
      mora-timed).
- [ ] Morphological analyzer: stemming and lemmatization per language.
- [ ] Historical phonology: sound-change rules, Proto-Indo-European reconstructions.
- [ ] Sign language phonology: handshape, location and movement features.
- [ ] `ScriptType.Featural`, to reclassify Hangul.

## Conditional

- [ ] **Maghrebi abjad as a second Arabic table.** It differs from the shipped Mashriqi
      reckoning on exactly six letters (sin, sad, shin, dad, zah, ghayn) and agrees on
      the other 22. Only worth building if North African or Andalusi sources enter
      the corpus.

## Downstream

Consumers checked at 2.7.0, from their manifests in `~/Repos`:

- **shabda**, **shabdakosh**, **sankhya**, **vansh** and **dhvani** fold `dist/varna.cyr`
  at varna **2.6.0** (`[deps.varna]`), and **hoosh** takes it as an optional dep. Moving
  them to 2.7.0 is their own release work, and needs cyrius 6.7.21 or later there.
- shabdakosh has work of its own when it moves: match its NURSE symbol `ɜ` to varna's `ɝ`
  in `validate()`, and look at Han words holding punctuation such as `、`, which now
  counts as Kana as well as Hani.
- From 2.5.2, a consumer that wants JSON folds `dist/varna-json.cyr` instead, with the
  bayan monolith or bayan's thin profile, 1.11.2 or later. This was simulated with
  scratch consumers, not run in those repos.
- **svara** is a named consumer with no `[deps.varna]` yet. **jnana** is not checked
  out here, so its status was not checked.
- **vidya** is not a consumer. It would need varna only if it gains speech support for
  the programming-language codex.
- [ ] **Cipher foundation** (carried out of 2.4.0): belongs to a downstream consumer, a
      crypto Cyrius project or sankhya, and varna already supplies everything it needs.
      Note for whoever builds it: varna's letter table is ONE-based while mod-26 cipher
      arithmetic is zero-based. The 25-letter i/j merge belongs to Polybius-square
      ciphers, where a letter's number is a row/column pair rather than a value in this
      table.

## Decided against — do not re-propose

These were rejections, so a reader who only sees a feature list will propose them
again. The CHANGELOG entries have the full reasoning.

- **2.2.0**: folding `Click` / `Implosive` / `Ejective` into `Manner`. They are
  airstream mechanisms, and folding them would have destroyed the manner of 19 of the
  38 affected phonemes. `Airstream` is a separate axis, as in PHOIBLE.
- **2.4.0**: an "Additive" fourth `NumericSystem` value. It describes how a system
  combines values across a string, not a per-character method, and that axis already
  exists as `NumeralSystemKind`.
- **2.4.1**: retranscribing Sanskrit's voiced aspirates to match its siblings. The split
  is legitimate: Sanskrit's inventory is a Pāṇinian varga listing in which all ten
  mahāprāṇa are one class. The inconsistency was fixed by asking (`phoneme_is_breathy`)
  rather than respelling.
- **2.5.1**: dropping bayan because nothing called it. Nothing called it because
  serialization was never ported. The fix is 2.5.2, on bayan's thin JSON profile.

> The v1.0 criteria checklist was retired at 2.1.3. Its "full JSON roundtrip tests for
> all public types" entry was met at 2.5.2.
