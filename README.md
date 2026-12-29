<!-- SPDX-License-Identifier: MIT -->
# Synapse Doc

[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](LICENSE)
[![Version: 0.1.0-alpha.3](https://img.shields.io/badge/version-0.1.0--alpha.3-orange)](CHANGELOG.md)
[![Language: C17](https://img.shields.io/badge/language-C17-informational)](Makefile)

Console-first C17 document reader and read-only Markdown contract engine for
Markdown, AsciiDoc, and reStructuredText. Built against `libsynapse-core`,
`synapse-doc` parses bounded UTF-8 inputs into versioned JSON contracts, renders
terminal and `ncursesw` views without a graphical session, and exports
self-contained offline HTML or plain text artifacts. Currently in alpha
(`0.1.0-alpha.3`) on Linux (`x86-64-baseline`).

## Features

- **Safe bounded multi-format reader (`synapse.doc.ast/v1`)** — parses Markdown,
  AsciiDoc, and reStructuredText subsets into typed blocks while disabling raw
  HTML, passthrough, includes, extensions, and remote image fetching with
  explicit warning blocks.
- **Terminal inspection and viewing (`inspect`, `view`)** — prints document
  summaries, wrapped plain/ANSI terminal output (`--color`, `--width`,
  `NO_COLOR`), or exact-major JSON (`synapse.doc.inspect/v1`,
  `synapse.doc.ast/v1`).
- **Interactive terminal reader (`tui`)** — `ncursesw` full-screen reader with
  line/page scrolling and `Home`/`End` navigation that works over SSH, on a
  console TTY, and in Recovery without Wayland or X11.
- **Self-contained offline export (`export`)** — generates deterministic
  `interactive-html` (with strict CSP, table of contents, and client-side
  search) or `text` artifacts via atomic, no-overwrite file publication and
  returns a `synapse.doc.export/v1` receipt.
- **Markdown knowledge inventory (`links`)** — extracts bounded, source-ranged
  frontmatter metadata, inline/frontmatter tags, wikilinks, embeds, Markdown
  links, and images into `synapse.doc.links/v1` while keeping fenced and inline
  code inert.
- **Read-only link rewrite planning (`rewrite-links`)** — validates
  `synapse.doc.link-rewrite-plan/v1` against the source SHA-256 and parser
  output, emitting exact target preimage/replacement byte ranges
  (`synapse.doc.link-rewrite/v1`) without mutating source files.
- **Markdown semantic presentation (`present`)** — emits
  `synapse.doc.presentation/v1` with frontmatter separated from visual body
  blocks and source-ranged inline runs, tolerating incomplete inline syntax for
  live editor previews.

## Quick Start

### Prerequisites

- Linux toolchain with C17 compiler (`cc`), `make`, and `pkg-config`
- Runtime/development libraries: `libsynapse-core`, `json-c`, OpenSSL
  `libcrypto`, and `ncursesw`
- `python3` (for the automated test suite)

### Build and Test

```sh
make
make test
```

If `libsynapse-core` is staged outside system library paths, pass
`CORE_ROOT=/path/to/stage` to `make` and `make test`.

### Common Commands

```sh
# Inspect summary metadata or view normalized AST / terminal text
synapse-doc inspect README.md --format json
synapse-doc view README.adoc --width 88

# Open the interactive ncursesw reader
synapse-doc tui architecture.rst

# Export a self-contained offline HTML artifact (fails closed if output exists)
synapse-doc export README.md --artifact interactive-html --output README.html --format json

# Markdown-only Knowledge & Editor read-only contracts
synapse-doc links notes/home.md --format json
synapse-doc rewrite-links notes/home.md --plan rewrite.json --format json
synapse-doc present notes/home.md --format json
```

## Documentation

- **[User Manual](docs/usermanual/index.adoc)** — CLI reference, `ncursesw` TUI
  keybindings, safe-subset behavior, desktop integration, and troubleshooting.
- **[Architecture Documentation (arc42)](docs/arc42/arc42-template.adoc)** —
  system context, C4 views, building blocks, runtime/deployment views, ADRs,
  quality scenarios, technical risks, and appendices indexing
  [architecture.md](docs/architecture.md),
  [json-contracts.md](docs/json-contracts.md), and [CHANGELOG.md](CHANGELOG.md).

## Contributing

Follow the repository engineering and safety contract in [AGENTS.md](AGENTS.md).
All changes must pass strict compiler warnings, sanitizers, hostile-input tests,
and `make test`.

## License

First-party Synapse Doc source code is licensed under the MIT License. See
[LICENSE](LICENSE).
