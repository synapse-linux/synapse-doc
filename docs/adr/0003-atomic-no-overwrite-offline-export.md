<!-- SPDX-License-Identifier: MIT -->
# ADR-0003: Self-Contained Offline Export with Atomic No-Overwrite Publication

- **Status:** Accepted
- **Date:** 2026-08-26

## Context

Users and automation pipelines need portable rendered views (`text` and
`interactive-html`) that can be archived or opened offline without trusting
input document text or risking partial files and accidental clobbering of
existing files.

## Decision

1. Generate `interactive-html` in `src/render.c` (`sd_render_interactive_html`)
   as a single deterministic UTF-8 HTML document (<= 32 MiB) containing:
   - a strict `<meta http-equiv="Content-Security-Policy">` blocking external
     scripts, styles, connections, objects, and form actions (`default-src 'none';
     style-src 'unsafe-inline'; script-src 'unsafe-inline'; img-src data:;
     connect-src 'none'; object-src 'none'; base-uri 'none'; form-action 'none'`);
   - HTML entity escaping (`&`, `<`, `>`, `"`, `'`) and control-byte stripping
     for every document string so model content never becomes raw HTML or JS;
   - fixed first-party inline CSS and JS providing a sticky table of contents
     and client-side block search with zero network calls.
2. Publish exported files via `sd_publish_file`:
   - fail closed if the destination already exists (`lstat` must fail with
     `ENOENT`);
   - create parent directories via `synapse_mkdir_p`, write to a same-directory
     temporary file (`mkstemp`), set permissions (`fchmod(0644)`), flush with
     `fsync`, atomically link into place without overwrite (`link` + `unlink`),
     and `fsync` the parent directory.
3. Emit a `synapse.doc.export/v1` receipt containing `inputFormat`, `artifact`,
   `bytes`, `sha256`, and `warnings` without echoing the filesystem path.

## Consequences

- **Positive:** Exported HTML is reproducible (`cmp`-identical across runs),
  safe against document-injected XSS and network exfiltration, and immune to
  truncated writes or accidental overwrite.
- **Negative:** Users who want to replace an existing export must explicitly
  remove or choose a new output path. The inline JS dictionary currently ships
  a 2-locale (`en-US`/`it-IT`) table tracked as technical debt in arc42 §11.
