<!-- SPDX-License-Identifier: MIT -->
# ADR-0002: Sibling Read-Only Markdown Contracts Decoupled from Reader AST

- **Status:** Accepted
- **Date:** 2026-08-29

## Context

Downstream Synapse applications need richer, byte-exact Markdown semantics than
the multi-format block reader AST (`synapse.doc.ast/v1`):

- **Synapse Knowledge** needs source-ranged frontmatter metadata, tags,
  wikilinks, embeds, and Markdown links/images (`links`) plus safe target-only
  rewrite calculation (`rewrite-links`).
- **Synapse Editor** needs source-ranged blocks and inline runs (`present`)
  that separate leading YAML frontmatter and tolerate incomplete inline markup
  while a user is typing.

Overloading `synapse.doc.ast/v1` with Markdown-only byte ranges, frontmatter
metadata, or draft-tolerant inline runs would couple multi-format reader
consumers to Knowledge/Editor requirements and risk breaking `ast/v1` stability.

## Decision

1. Keep `synapse.doc.ast/v1` unchanged and add three Markdown-only, read-only
   sibling contracts:
   - `synapse.doc.links/v1` (`synapse-doc links`, `src/links.c`): strict
     source-ranged inventory of frontmatter title/aliases, tags
     (`frontmatter`/`inline`), and links (`wikilink`, `embed`, `markdown`,
     `image`). Code fences, inline code, and escaped wikilinks are inert;
     unclosed fences, unclosed wikilinks, and unsupported complex YAML values
     fail closed.
   - `synapse.doc.link-rewrite-plan/v1` → `synapse.doc.link-rewrite/v1`
     (`synapse-doc rewrite-links`, `src/links.c`): read-only planner that
     re-parses the source, verifies `sourceSha256` and exact link fields
     (`kind`, `startByte`, `endByte`, `heading`, `block`, `label`), rejects
     unsafe or external targets, and emits minimal target-only replacement
     ranges with exact UTF-8 preimages (`before`/`text`). Never mutates files;
     Synapse Editor owns the multi-file compare-and-swap (CAS) transaction.
   - `synapse.doc.presentation/v1` (`synapse-doc present`, `src/presentation.c`):
     bounded presentation projection (<= 32,768 blocks, <= 262,144 runs,
     <= 64 KiB frontmatter) with exact half-open byte ranges and tolerant
     handling of incomplete inline markup as inert text.
2. Reuse `sd_read_source` across all pipelines so regular-file, non-symlink,
   UTF-8, size, and SHA-256 invariants are enforced identically everywhere.

## Consequences

- **Positive:** Reader (`ast/v1`), Knowledge (`links/v1`, `link-rewrite/v1`),
  and Editor (`presentation/v1`) evolve independently without schema churn.
  Rewrite safety is enforced by immutable hash + exact preimage verification.
- **Negative:** Synapse Doc maintains three specialized Markdown scanners
  (`parse.c`, `links.c`, `presentation.c`) that must stay aligned on code-fence
  and escaping semantics.
