<!-- SPDX-License-Identifier: MIT -->
# ADR-0001: Bounded Safe Markup Subset and Explicit Disabled-Feature Warnings

- **Status:** Accepted
- **Date:** 2026-08-26

## Context

Markdown, AsciiDoc, and reStructuredText ecosystems historically support
security-sensitive constructs including raw HTML/passthrough blocks, recursive
file includes, executable directives or extensions, and remote image fetching.
Executing or dereferencing untrusted document constructs in a local system
reader creates arbitrary file read, command execution, XSS, and network
exfiltration risks, while unbounded inputs invite denial of service.

## Decision

1. Parse Markdown, AsciiDoc, and reStructuredText through separate bounded
   native adapters in `src/parse.c` normalized into an exact-major
   `synapse.doc.ast/v1` block model with nine explicit kinds (`heading`,
   `paragraph`, `list-item`, `code`, `quote`, `image`, `admonition`, `rule`,
   `warning`).
2. Intentionally disable raw HTML execution, AsciiDoc `include::` / `++++`
   passthrough, reStructuredText `.. include::` / `.. raw::` directives,
   arbitrary extensions, and remote image loading (`://` or `data:`), surfacing
   each encounter as an explicit `warning` block (`info: "security"` or
   `"parser"`).
3. Enforce strict upfront and structural bounds in `src/doc_internal.h` and
   `sd_read_source`: regular non-symlink UTF-8 files without NUL bytes up to
   8 MiB input, 32 MiB output, 262,144 lines, 65,536 bytes per line, 32,768
   blocks, 256 KiB per block text, 512-byte titles, and 4,096-byte targets.
4. Represent images as typed placeholder nodes (alt text + target) rather than
   fetching or decoding untrusted assets in Alpha.

## Consequences

- **Positive:** Hostile documents, symlinks, invalid UTF-8, NUL-injected files,
  and oversized inputs fail closed without executing code or accessing the
  network. Security-disabled constructs remain visible to readers and JSON
  consumers.
- **Negative:** Full CommonMark/GFM, Asciidoctor, and Docutils feature parity
  (such as tables, task lists, nested emphasis, or local includes) is not
  claimed in Alpha and requires future bounded compatibility work.
