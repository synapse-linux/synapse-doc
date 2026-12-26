// SPDX-License-Identifier: MIT
workspace "Synapse Doc" "Console-first C17 document reader and read-only Markdown contract engine (0.1.0-alpha.3)." {

    model {
        operator = person "Terminal User / Operator" "Reads Markdown, AsciiDoc, and reST documents on TTY, SSH, Recovery, or desktop terminals and exports offline artifacts."
        synapseFiles = softwareSystem "Synapse Files" "Graphical file navigator delegating document MIME types via direct argv." "External"
        synapseKnowledge = softwareSystem "Synapse Knowledge" "Vault indexer and backlink resolver consuming links/v1 and supplying rewrite plans." "External"
        synapseEditor = softwareSystem "Synapse Editor" "Authoritative note editor consuming presentation/v1 for live previews and executing CAS link rewrites." "External"
        filesystem = softwareSystem "Local Filesystem & Offline Browser" "Read-only regular UTF-8 source files (<= 8 MiB), atomically published export targets, and offline HTML viewing." "External"

        synapseDoc = softwareSystem "Synapse Doc" "Single C17 executable (synapse-doc) built on libsynapse-core providing bounded multi-format reading, ncursesw TUI, offline HTML/text export, and read-only Markdown contracts." {
            cli = container "CLI Dispatcher" "Parses argv, flags, and exit codes (0/1/2) for inspect, view, present, links, rewrite-links, tui, and export." "C17 (src/main.c)"
            astParser = container "Multi-Format AST Parser" "Validates regular non-symlink UTF-8 inputs (<= 8 MiB), computes SHA-256, and normalizes Markdown, AsciiDoc, and reST into synapse.doc.ast/v1." "C17, OpenSSL EVP, json-c (src/parse.c)"
            linkEngine = container "Markdown Link & Rewrite Engine" "Extracts source-ranged frontmatter/tags/links (links/v1) and validates/plans exact target preimage replacements (link-rewrite/v1) without mutating files." "C17, json-c (src/links.c)"
            presentationEngine = container "Markdown Semantic Presentation Engine" "Separates YAML frontmatter and emits source-ranged blocks and inline runs (presentation/v1) tolerant of incomplete draft markup." "C17, json-c (src/presentation.c)"
            renderer = container "Renderer, TUI & Atomic Publisher" "Renders wrapped plain/ANSI text, ncursesw TUI, CSP-hardened offline HTML, and publishes outputs atomically without overwrite." "C17, ncursesw, POSIX (src/render.c)"
            coreLib = container "libsynapse-core" "Released Synapse shared C17 runtime library providing bounded file reading, JSON string escaping, ASCII helpers, and directory creation." "C17 Shared Library"
        }

        operator -> cli "Invokes inspect, view, tui, export, links, rewrite-links, present" "CLI argv / TTY"
        synapseFiles -> cli "Opens text/markdown, text/x-asciidoc, text/x-rst via org.synapse.Doc.desktop" "Direct argv"
        synapseKnowledge -> cli "Requests links/v1 inventory and link-rewrite/v1 plans" "Direct argv + JSON stdout"
        synapseEditor -> cli "Requests presentation/v1 preview and consumes CAS rewrite ranges" "Direct argv + JSON stdout"

        cli -> astParser "Loads multi-format AST for inspect, view, tui, export" "In-process C17"
        cli -> linkEngine "Runs links and rewrite-links" "In-process C17"
        cli -> presentationEngine "Runs present" "In-process C17"
        cli -> renderer "Renders terminal, TUI, or exported artifacts" "In-process C17"

        astParser -> coreLib "Reads bounded files, trims/compares ASCII" "C ABI"
        linkEngine -> astParser "Reuses sd_read_source for UTF-8 and SHA-256 validation" "In-process C17"
        presentationEngine -> astParser "Reuses sd_read_source for UTF-8 and SHA-256 validation" "In-process C17"
        renderer -> coreLib "Creates parent directories for atomic export" "C ABI"
        cli -> coreLib "Escapes JSON strings in inspect/export receipts" "C ABI"

        astParser -> filesystem "Reads regular non-symlink UTF-8 documents (<= 8 MiB)" "POSIX lstat / read"
        renderer -> filesystem "Publishes offline HTML / text atomically without overwrite" "mkstemp / fsync / link / unlink"
    }

    views {
        systemContext synapseDoc "SystemContext" "Business and technical context for Synapse Doc." {
            include *
            autoLayout
        }

        container synapseDoc "Containers" "Level 1 building blocks of Synapse Doc." {
            include *
            autoLayout
        }

        styles {
            element "Person" {
                shape Person
                background "#0f4c81"
                color "#ffffff"
            }
            element "Software System" {
                background "#1f6fb2"
                color "#ffffff"
            }
            element "External" {
                background "#64748b"
                color "#ffffff"
            }
            element "Container" {
                background "#0369a1"
                color "#ffffff"
            }
        }
    }
}
