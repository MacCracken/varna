# Varna

> **Varna** (Sanskrit: वर्ण — letter, character, sound) — multilingual language engine for AGNOS

Structured, queryable corpus of human language data. Phoneme inventories, writing
system metadata, grammar profiles, and lexicon access for 51 languages — written in
[Cyrius](https://github.com/MacCracken/cyrius). (Migrated from a Rust crate at v2.0;
the v1.x Rust source was removed at 2.1.4 and remains in git tags `1.0.0`–`2.1.3` — see [ADR 0001](docs/adr/0001-port-from-rust-to-cyrius.md) and [ADR 0002](docs/adr/0002-remove-the-rust-old-archive.md).)

Used by [shabda](https://github.com/MacCracken/shabda) (G2P conversion),
[shabdakosh](https://github.com/MacCracken/shabdakosh) (pronunciation dictionary),
[svara](https://github.com/MacCracken/svara) (vocal synthesis),
[sankhya](https://github.com/MacCracken/sankhya) (ancient mathematical systems), and
[jnana](https://github.com/MacCracken/jnana) (knowledge system).

## Modules

| Module | Description |
|--------|-------------|
| `phoneme` | IPA phoneme inventories per language: articulatory features (manner, place, voicing), airstream, secondary features, stress |
| `features` | 25 SPE/Hayes distinctive features, derived from the articulatory description rather than tabulated |
| `tone` | Structured tone parsed from Chao tone-letter notation — contour, register, pitch levels, creak and checked |
| `inventories` | The per-language inventory data the `phoneme` API is built over |
| `sources` | The bibliography: each inventory's values linked to the works they come from |
| `allophone` | Context-conditioned realisation rules |
| `syllable` | Phonotactic profiles and syllable-template validation |
| `script` | Writing system metadata: alphabet, syllabary, logographic, abjad, abugida. Directionality, and the code points of each script, from Unicode 18.0.0 |
| `numerals` | Ten numeral systems, six of them letter-value (gematria): standard, ordinal and reduced lookups across scripts |
| `transliteration` | Script-to-Latin tables: Devanagari→IAST, Greek→Beta Code, ALA-LC Russian, Arabic and Hebrew, Zhuyin→Pinyin |
| `grammar` | Morphological typology (isolating, agglutinative, fusional, polysynthetic), word order, case, eight WALS-style dimensions |
| `lexicon` | Core vocabulary per language, frequency-ranked word lists |
| `swadesh` | Swadesh lists with IPA transcriptions |
| `cognate` | Cognate detection across related languages |
| `registry` | Central ISO 639 lookup across every module, plus family classification, endangerment and geography |
| `dialect` | Language-variety overlays (regional dialects, national standards) |

## Build Defines

Optional integration surfaces compile in only when their `-D` define is passed to
`cyrius build`. The core data engine (phoneme/script/grammar/lexicon/registry/dialect)
is always present.

| Define | Enables |
|--------|---------|
| _(none)_ | Core linguistic data engine |
| `-D LOGGING` | Structured logging via the `VARNA_LOG` env var (through `lib/sakshi.cyr`) |
| `-D MCP` | 5 MCP tool definitions and `mcp_invoke()` for AI-agent integration |
| `-D DAIMON` | AGNOS agent-framework registration payload |
| `-D HOOSH` | Structured LLM query types + `answer_from_data()` |

`cyrius build -D LOGGING -D MCP -D DAIMON -D HOOSH src/main.cyr build/varna` enables everything.

## Quick Start

Depend on varna from another Cyrius project by adding it to `cyrius.cyml`:

```cyml
[deps.varna]
git = "https://github.com/MacCracken/varna"
tag = "2.7.0"
modules = ["dist/varna.cyr"]
```

The bundles need cyrius 6.7.21 or later. `cyrius deps` clones varna at the tag and
copies the bundle into `lib/varna.cyr`, reading `dist/varna.deps` to pull the stdlib
leaves the bundle needs. That sidecar
names only what `distlib`'s compile-verify proves — `result` and `hashmap` (the
latter's requires block brings `alloc`, `string`, `vec` and `str`; `result` is for the
phoneme enums' JSON name codecs) — and the bundle opens with a matching `# Requires`
include block. (A scratch consumer declaring only those was built against the bundle
and run to check it.) If your own
code calls a stdlib family (`fmt`, `io`, `bayan`, `assert`, `bench`, …), declare it in
your own `[deps] stdlib`; varna's sidecar does not bring it along. varna's optional
`[deps.bayan]` is not resolved for consumers. For the linguistic data engine without
the `-D`-gated AI surfaces, use `modules = ["dist/varna-core.cyr"]` (same sidecar).

For JSON, fold `dist/varna-json.cyr` instead: the same engine plus the serializers. It
calls bayan, and which bayan is your choice, so declare one yourself, 1.11.2 or later.
The thin profile holds JSON alone:

```cyml
[deps.varna]
git = "https://github.com/MacCracken/varna"
tag = "2.7.0"
modules = ["dist/varna-json.cyr"]

[deps.bayan]
git = "https://github.com/MacCracken/bayan.git"
tag = "1.11.7"
modules = ["dist/bayan-json.cyr"]
```

Or list `"bayan"` in `[deps] stdlib` if you already use the monolith, but never both,
since that defines every symbol of the profile twice. With neither, the build refuses and
names the `bayan_json_*` calls. `dist/varna.cyr` needs no bayan at all.

```cyrius
include "lib/varna.cyr"

fn main() {
    alloc_init();

    # Get the English (General American) phoneme inventory
    var en = phoneme_english();
    var has_th = phoneme_has(en, "θ");      # voiceless dental fricative (think)
    var has_dh = phoneme_has(en, "ð");      # voiced dental fricative (this)
    var no_r   = phoneme_has(en, "ʀ");      # 0 — no uvular trill in English

    var consonants = phoneme_consonant_count(en);
    var vowels     = phoneme_vowel_count(en);

    # Look up a specific phoneme — returns a sentinel (0) when absent
    var sh = phoneme_find(en, "ʃ");         # postalveolar fricative (ship)

    return 0;
}
```

The Cyrius API mirrors the v1.x Rust surface as snake-case free functions
(`varna::phoneme::english()` → `phoneme_english()`, `inv.has("θ")` → `phoneme_has(inv, "θ")`),
with sentinel-return checks in place of `Option`/`unwrap`.

## Dependency Stack

```
varna (this engine)
  │  Cyrius stdlib (resolved by `cyrius deps` into lib/)
  ├── result + tagged — native enum + Result<T,E> error model (VarnaError)
  ├── str / string / slice / vec / hashmap / fmt / io — core data structures + formatting
  ├── sakshi         — structured logging + audit (called only under -D LOGGING)
  │
  └── git deps:
      ├── bayan (dist/bayan-json.cyr) — JSON, for the serde replacement; optional, on
      │                                 by default for varna's own builds (see below)
      └── bote (dist/bote-core.cyr)   — MCP / JSON-RPC core surface (recipe only, -D MCP)
```

**JSON** is in the v1.x serde format
([ADR 0003](docs/adr/0003-json-wire-format-matches-v1x-serde.md)), for every type v1.x
serialized: `phoneme_inventory_to_json(inv, sb)` / `phoneme_inventory_from_json(text)` and
so on, in `src/json.cyr`. See [the usage guide](docs/guides/usage.md#json).

Zero external (non-Cyrius) dependencies. The v1.x crate's `thiserror`, `tracing`,
`tracing-subscriber`, and `criterion` resolve to Cyrius stdlib modules or language
builtins, and `serde` / `serde_json` to bayan — see [ADR 0001](docs/adr/0001-port-from-rust-to-cyrius.md).

## Architecture

```text
varna (this) — language structure & phoneme inventories
  | provides phoneme sets per language
shabda — G2P conversion (currently English-only, varna makes it multilingual)
  | produces phoneme sequences
shabdakosh — pronunciation dictionary (currently CMUdict, varna adds IPA dicts)
  | lookup fallback
svara — vocal synthesis (consumes phonemes, produces audio)
  | voice output
dhvani — audio engine (mixing, DSP, output)
```

Also feeds:
- **sankhya** — ancient mathematical systems (script-aware numerals, Babylonian/Egyptian)
- **jnana** — multilingual knowledge access
- **vansh** — voice assistant with multilingual TTS/STT
- **sahifa** (planned) — OCR language detection, multilingual document processing

## Development

```bash
cyrius deps                          # resolve the stdlib and bayan into lib/
cyrius deps --verify                 # check lib/ against cyrius.lock
cyrius build src/main.cyr build/varna # compile the engine + demo entry
cyrius distlib --all                 # bundle src/ → dist/varna.cyr, varna-core.cyr, varna-json.cyr

sh scripts/check.sh                  # local gate: deps + fmt + lint + build + tests
cyrius test tests                    # run tests/*.tcyr (recursive)
cyrius bench tests/varna.bcyr        # run benchmarks (tests/*.bcyr)
./scripts/bench-history.sh           # benchmarks with CSV trend history
```

See [CONTRIBUTING.md](CONTRIBUTING.md) for the full toolchain reference.

## Benchmarks

Latest numbers in [BENCHMARKS.md](BENCHMARKS.md) (49 benchmarks, every domain). A
before/after analysis of the Rust → Cyrius port — with the methodology caveats that
make a fair comparison — is in
[docs/benchmarks-rust-vs-cyrius.md](docs/benchmarks-rust-vs-cyrius.md).

## License

GPL-3.0-only. See [LICENSE](LICENSE).
