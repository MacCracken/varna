# Architecture Overview

> **Varna** — multilingual language engine (Cyrius)

## Module Map

```
varna/
├── src/
│   ├── main.cyr           — demo entry + include aggregator (alloc_init, dispatch)
│   ├── error.cyr          — VarnaError enum (tagged variants)
│   ├── util.cyr           — shared UTF-8 codepoint helpers
│   ├── sources.cyr        — the bibliography; inventories link to it (provenance)
│   ├── phoneme.cyr        — IPA inventories, articulatory features, airstream,
│   │                        the feature mask, the builder, english/sanskrit/greek
│   ├── features.cyr       — 25 derived SPE/Hayes distinctive features (tri-state)
│   ├── tone.cyr           — Chao tone-letter parsing (contour/register/features)
│   ├── inventories.cyr    — extended language inventories
│   ├── allophone.cyr      — allophone rules, conditioned variants
│   ├── syllable.cyr       — syllable structure, phonotactic constraints
│   ├── script.cyr         — writing system metadata, scripts, by_code() lookup
│   ├── transliteration.cyr — transliteration tables between scripts
│   ├── numerals.cyr       — numeral mappings + gematria (10 systems, 6 with letter values)
│   ├── grammar.cyr        — grammar profiles, morphology, word order, case systems
│   ├── lexicon.cyr        — vocabulary types, LexEntry, Lexicon, PartOfSpeech
│   ├── swadesh.cyr        — Swadesh-25 lists per language
│   ├── cognate.cyr        — cross-language cognate tracking
│   ├── dialect.cyr        — language-variety overlays (regional dialects, national standards)
│   ├── registry.cyr       — central ISO 639 lookup across all domains
│   ├── json.cyr           — JSON in the v1.x serde format (ADR 0003; dist/varna-json.cyr only)
│   ├── logging.cyr        — VARNA_LOG env init (sakshi)              [-D LOGGING]
│   ├── mcp.cyr            — 5 MCP tools, payloads from json.cyr      [-D MCP]
│   ├── daimon.cyr         — agent registration payload               [-D DAIMON]
│   └── hoosh.cyr          — LLM query interface                      [-D HOOSH]
├── lib/                   — vendored Cyrius stdlib snapshot (cyrius deps; gitignored)
├── dist/                  — consumer bundles (cyrius distlib --all)
│   ├── varna.cyr          — full data engine, single file
│   ├── varna.deps         — stdlib leaves varna.cyr needs (result, hashmap; read by cyrius deps)
│   ├── varna-core.cyr     — [lib.core] profile (same modules today, see note)
│   ├── varna-core.deps    — the same two leaves
│   ├── varna-json.cyr     — [lib.json]: the engine plus json.cyr; calls bayan
│   └── varna-json.deps    — result, fnptr, hashmap (not bayan: the consumer declares it)
└── tests/
    ├── *.tcyr             — tests, per module and across modules (cyrius test tests)
    ├── *.bcyr             — cyrius bench harness (lib/bench.cyr)
    └── *.fcyr             — fuzz harness for the JSON readers (cyrius fuzz)
```

## Data Flow

```
Language selection (ISO 639 code)
  │
  ├─→ registry  — central lookup: phonemes(), primary_script(), info()
  │     │
  │     ├─→ phoneme — IPA inventory, consonant/vowel counts, stress/tone pattern
  │     │     ├─→ features  — derived distinctive features, per segment
  │     │     ├─→ tone      — parsed Chao tone letters, per tone
  │     │     ├─→ allophone — conditioned variant rules
  │     │     └─→ syllable  — syllable structure, phonotactics
  │     └─→ script  — writing system type, direction, Unicode ranges
  │           ├─→ transliteration — inter-script romanization tables
  │           └─→ numerals        — script-specific numeral mappings + gematria
  │
  ├─→ grammar — morphology, word order, case/gender/number systems
  ├─→ lexicon — word lookup, Swadesh list, cognate relations
  └─→ dialect — variety overlays relative to parent language
```

## Registered Languages

| Code | Language          | Consonants | Vowels | Script      |
|------|-------------------|------------|--------|-------------|
| en   | English           | 24         | 16     | Latin       |
| sa   | Sanskrit          | 36         | 14     | Devanagari  |
| el   | Greek             | 20         | 5      | Greek       |
| ar   | Arabic            | 29         | 6      | Arabic      |
| hi   | Hindi             | 34         | 10     | Devanagari  |
| zh   | Mandarin Chinese  | 24         | 22     | CJK         |
| ja   | Japanese          | 16         | 5      | Kana, CJK   |
| es   | Spanish           | 21         | 5      | Latin       |
| fr   | French            | 21         | 16     | Latin       |
| de   | German            | 23         | 16     | Latin       |
| ru   | Russian           | 36         | 6      | Cyrillic    |
| ko   | Korean            | 19         | 7      | Hangul, CJK |
| pt   | Portuguese        | 19         | 28     | Latin       |
| la   | Latin             | 18         | 10     | Latin       |
| grc  | Koine Greek       | 17         | 5      | Greek       |
| lzh  | Literary Chinese  | 27         | 12     | CJK         |
| sw   | Swahili           | 26         | 5      | Latin       |
| tr   | Turkish           | 20         | 8      | Latin       |
| vi   | Vietnamese        | 22         | 11     | Latin       |
| fi   | Finnish           | 17         | 16     | Latin       |
| th   | Thai              | 21         | 21     | Thai        |
| yo   | Yoruba            | 18         | 10     | Latin       |
| zu   | Zulu              | 42         | 5      | Latin       |
| tl   | Tagalog           | 18         | 5      | Latin       |
| haw  | Hawaiian          | 8          | 10     | Latin       |
| nah  | Nahuatl           | 16         | 8      | Latin       |
| yua  | Yucatec Maya      | 21         | 10     | Latin       |

51 languages are registered in total (the table above lists the core set; see
`registry.cyr` and `inventories.cyr` for the full roster). A language's first script is
its primary one. Each script lists the languages written in it back, and
`tests/invariants.tcyr` holds the two lists together.

## Registered Scripts

| Code | Name                  | Type        | Direction | Status     |
|------|-----------------------|-------------|-----------|------------|
| Latn | Latin                 | Alphabet    | LTR       | Living     |
| Arab | Arabic                | Abjad       | RTL       | Living     |
| Deva | Devanagari            | Abugida     | LTR       | Living     |
| Hani | CJK Unified Ideographs | Logographic | LTR      | Living     |
| Cyrl | Cyrillic              | Alphabet    | LTR       | Living     |
| Hang | Hangul                | Alphabet    | LTR       | Living     |
| Kana | Kana (Hiragana + Katakana) | Syllabary | LTR    | Living     |
| Grek | Greek                 | Alphabet    | LTR       | Living     |
| Xsux | Cuneiform             | Logographic | LTR       | Historical |
| Egyp | Egyptian Hieroglyphs  | Logographic | RTL       | Historical |
| Thai | Thai                  | Abugida     | LTR       | Living     |
| Beng | Bengali (Bangla)      | Abugida     | LTR       | Living     |
| Taml | Tamil                 | Abugida     | LTR       | Living     |
| Ethi | Ethiopic (Ge'ez)      | Abugida     | LTR       | Living     |
| Hebr | Hebrew                | Abjad       | RTL       | Living     |
| Geor | Georgian              | Alphabet    | LTR       | Living     |
| Mymr | Myanmar (Burmese)     | Abugida     | LTR       | Living     |
| Khmr | Khmer                 | Abugida     | LTR       | Living     |
| Laoo | Lao                   | Abugida     | LTR       | Living     |
| Glag | Glagolitic            | Alphabet    | LTR       | Historical |
| Bopo | Bopomofo              | Mixed       | LTR       | Living     |

A script's code points are Unicode 18.0.0's: those whose Script property is the script,
and those whose Script_Extensions lists it. `scripts/gen-script-ranges.sh` writes them into
`script.cyr` from the Unicode Character Database, so a new Unicode version is one run.
"Kana" holds Hiragana and Katakana, where ISO 15924's `Kana` is Katakana only
([open issue](../development/issues/2026-11-17-japanese-registry-lists-only-kana.md)).

## Numeral Systems

| Script | System Name                                     | Kind       | Letter values |
|--------|-------------------------------------------------|------------|---------------|
| Hebr   | Hebrew Gematria                                 | Alphabetic | yes           |
| Arab   | Arabic Abjad (Mashriqi)                         | Alphabetic | yes           |
| Latn   | Latin Simple Gematria                           | Alphabetic | yes           |
| Cyrl   | Church Slavonic Numerals (standardised recension) | Alphabetic | yes         |
| Grek   | Greek Isopsephy                                 | Alphabetic | yes           |
| Glag   | Glagolitic Numerals                             | Alphabetic | yes           |
| Deva   | Devanagari Digits                               | Decimal    | —             |
| Hani   | Chinese Rod Numerals                            | Decimal    | —             |
| Xsux   | Babylonian Sexagesimal                          | Other      | —             |
| Egyp   | Egyptian Hieroglyphic Numerals                  | Other      | —             |

The six alphabetic systems are what `gematria_all_scripts()` returns, and they
are reachable through the unified `char_value(script, system, ch)` lookup with
`NUM_STANDARD` / `NUM_ORDINAL` / `NUM_REDUCED`. The decimal and "other" systems
are digit and notation tables, queried through `numerals_value_of` directly.

## Dependency Stack

```
varna (this engine)
  │  Cyrius stdlib (resolved by `cyrius deps` into lib/)
  ├── result + tagged — native enum + Result<T,E> error model (VarnaError)
  ├── str / string / slice / vec / hashmap / fmt / io — core data structures + formatting
  │
  ├── bayan (dist/bayan-json.cyr) — JSON, called by json.cyr            (git dep, optional,
  │                                   on by default; never resolved for consumers)
  └── optional (define-gated):
      ├── sakshi                     — structured logging + audit         (-D LOGGING)
      └── bote (dist/bote-core.cyr)  — MCP / JSON-RPC core (recipe only, not wired)
```

The v1.x crate's external dependencies all resolve to Cyrius stdlib or builtins:

| Rust dependency | Cyrius equivalent | Kind |
|-----------------|-------------------|------|
| `serde` + `serde_json` | `src/json.cyr` on bayan's `dist/bayan-json.cyr` profile ([ADR 0003](../adr/0003-json-wire-format-matches-v1x-serde.md)) | git dep |
| `thiserror` | native `enum` + `Result<T,E>` (`lib/result.cyr`, `lib/tagged.cyr`) | builtin |
| `tracing` | `lib/sakshi.cyr` | stdlib |
| `tracing-subscriber` | `lib/sakshi.cyr` (env-filter wired by hand) | stdlib |
| `criterion` | `cyrius bench` + `lib/bench.cyr` | toolchain |

v1.x derived `Serialize` / `Deserialize` on 44 public types (21 structs, 23 enums) across
13 modules, and the port carried none of it. 2.5.2 restored it. varna's records are raw
`load64` / `store64` layouts rather than `struct`s, and a struct derive cannot write an
enum field by name, so each enum takes `#derive(Serialize)`, and the record writers and
readers are hand-written around those codecs. Every reader parses with bayan, which has
to be 1.11.2 or later: from there it refuses raw control bytes and invalid UTF-8, as serde
does.

## Build Defines

| Define | Enables |
|--------|---------|
| _(none)_ | core data engine (phoneme/script/grammar/lexicon/registry/dialect) |
| `-D LOGGING` | `sakshi` init, `VARNA_LOG` env var |
| `-D MCP` | 5 MCP tool definitions |
| `-D DAIMON` | agent registration payload |
| `-D HOOSH` | LLM query interface |

Pass any combination on the `cyrius build` line; passing all four is the `full` equivalent.

## Downstream Consumers

```
varna
  ├─→ shabda      — G2P conversion (multilingual phoneme sets)
  ├─→ shabdakosh  — pronunciation dictionary (IPA dictionaries)
  ├─→ svara       — vocal synthesis (phoneme-to-audio)
  ├─→ sankhya     — ancient mathematical systems (script-aware numerals, Babylonian/Egyptian)
  ├─→ jnana       — multilingual knowledge access
  ├─→ vansh       — voice assistant TTS/STT
  └─→ sahifa      — OCR language detection, multilingual document processing (planned)
```

## Design Principles

- **Data-driven**: Language data as fixed-layout records built and read through `load64` / `store64` accessors (no `struct` declarations), not embedded strings
- **Queryable**: Every inventory supports lookup, filtering, counting, and `by_code()` dispatch
- **Composable**: Each module is independent — consumers fold only the bundle they need (`dist/varna-core.cyr` vs `dist/varna.cyr`). `[lib]` and `[lib.core]` currently declare identical module lists, so the two bundle *bodies* are byte-identical. Since 2.4.3 (cyrius 6.6.18+ `distlib`, whose compile-verify is the only authority over a sidecar) the two `.deps` sidecars are identical too — `result hashmap` since 2.5.2's enum codecs (`hashmap`'s requires block brings `alloc` / `string` / `vec` / `str`), `hashmap` alone at 2.5.1, four leaves at 2.4.3–2.5.0; before 2.4.3 the full sidecar unioned in all sixteen `[deps].stdlib` entries
- **Serializable**: the v1.x serde format ([ADR 0003](../adr/0003-json-wire-format-matches-v1x-serde.md)) on bayan's JSON profile, for every type v1.x serialized. `dist/varna-json.cyr` is the one bundle that calls bayan, so JSON is opt-in and `dist/varna.cyr` needs no bayan
- **Extensible**: tagged enums everywhere — new variants are additive, no break for consumers
- **Static-literal data**: pre-built inventories hold `'static` `str` literals — no per-build heap churn (Cyrius has no `Cow`)
- **Builder pattern**: an inventory builder for ergonomic construction
- **Define-gated optionals**: `-D LOGGING`/`MCP`/`DAIMON`/`HOOSH` add zero cost when not passed
- **Logging is the caller's**: `-D LOGGING` compiles in `varna_log_init` and `varna_log`, through sakshi; the lookups emit nothing themselves
