<!-- SPDX-License-Identifier: MIT -->
# ADR-0004: Console-First C17 Single-Binary Architecture on `libsynapse-core`

- **Status:** Accepted
- **Date:** 2026-08-26

## Context

Synapse Linux requires core utilities that operate reliably across TTYs, SSH
sessions, and Recovery environments without depending on Wayland, X11, a web
engine, or an authoritative background daemon, while still integrating cleanly
with graphical applications such as Synapse Files, Synapse Knowledge, and
Synapse Editor.

## Decision

1. Implement `synapse-doc` as a single hardened C17 executable (`-std=c17`,
   `-Wall -Wextra -Wpedantic -Werror`, PIE, full RELRO, `_FORTIFY_SOURCE=3`,
   `-fstack-protector-strong`, `x86-64-baseline`) linked dynamically against
   released `libsynapse-core`, `json-c`, OpenSSL `libcrypto`, and `ncursesw`.
2. Keep the interactive reader (`synapse-doc tui`) terminal-native via
   `ncursesw` and expose desktop MIME integration via `data/org.synapse.Doc.desktop`
   (`Terminal=true`, `Exec=synapse-doc tui %f`).
3. Expose machine-readable integration exclusively through direct `argv`
   subcommand invocation and exact-major JSON over stdout; defer any in-process
   C parsing ABI until live editor latency demonstrates that subprocess overhead
   is a bottleneck.
4. Keep chart semantics in `synapse-chart` and vault/transaction authority in
   Synapse Knowledge and Synapse Editor rather than duplicating them inside
   Synapse Doc.

## Consequences

- **Positive:** Minimal dependency footprint, deterministic short-lived
  processes, clean privilege and failure isolation, full TTY/SSH/Recovery
  usability, and straightforward reproducibility/hardening verification.
- **Negative:** High-frequency interactive callers (such as live preview on
  every keystroke in Synapse Editor) incur per-invocation process startup
  overhead until or unless an in-process ABI is qualified.
