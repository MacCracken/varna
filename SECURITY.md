# Security Policy

## Scope

Varna is a pure language-data library (Cyrius) providing phoneme inventories, writing
system metadata, grammar profiles, and lexicon access. The core engine performs no I/O
and uses no `@unsafe` blocks.

## Attack Surface

| Area | Risk | Mitigation |
|------|------|------------|
| String processing | Malformed or cut UTF-8 | Every walk is clamped to the bytes it has (`_utf8_step`, `src/util.cyr`); no normalization: text is compared as written |
| JSON ingestion (`dist/varna-json.cyr`, `-D` surfaces) | Crafted JSON | bayan's JSON parser, which refuses duplicate keys and nesting past 128 levels and, from 1.11.2, raw control bytes and invalid UTF-8; each reader checks every field's type and every name, and returns 0 for a bad document. `cyrius fuzz` mutates documents against every reader |
| Phoneme lookup | Linear scan on large inventories | Bounded by inventory size (~50 phonemes per language) |
| Lexicon search | Large word lists | Consumer responsibility for input bounds |
| AI surfaces (opt-in) | JSON in and out for daimon, hoosh and MCP; the host carries the transport | Compiled only under `-D DAIMON`/`-D HOOSH`/`-D MCP`; absent by default |
| Dependencies | Supply chain compromise | `cyrius vet` / `cyrius deny`; 0 external (non-Cyrius) deps: the stdlib, and bayan's JSON profile as a git dep whose commit `cyrius.lock` pins |

## Supported Versions

| Version | Supported |
|---------|-----------|
| 2.x | Yes (Cyrius) |
| 1.x | No (Rust crate; source removed at 2.1.4, recoverable from git tags `1.0.0`–`2.1.3`) |
| < 1.0 | No |

## Reporting

- Contact: **security@agnos.dev**
- Do not open public issues for security vulnerabilities
- 48-hour acknowledgement SLA
- 90-day coordinated disclosure

## Design Principles

- No `@unsafe` blocks
- No implicit aborts — every fallible call returns a sentinel/`Result`, checked by the caller
- No network I/O in the core engine (AI surfaces are opt-in via `-D` defines)
- Minimal dependency surface: the Cyrius stdlib and bayan's JSON profile, which consumers
  of `dist/varna.cyr` do not get; zero external (non-Cyrius) dependencies
