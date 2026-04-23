# Ruby Rules

Extract rules from Ruby/Rails focused books.

Ships an `extract-book-rules` skill that follows the [Agent Skills](https://agentskills.io) standard. Tested on Codex and Claude Code; other agents that support the standard should also work.

## Prerequisites

- Install [Mise](https://mise.jdx.dev) - `curl https://mise.run | sh`
- Run `mise install` (installs Ruby 3.4.7; scripts use stdlib only, no `bundle install` needed)
- Install `unzip` - `brew install unzip` (macOS) or `apt install unzip` (Debian/Ubuntu)
- Install `pdftotext` - `brew install poppler` (macOS) or `apt install poppler-utils` (Debian/Ubuntu)

## Usage

Invoke the `extract-book-rules` skill from your agent - `$extract-book-rules` in Codex and `/extract-book-rules` in Claude Code - with a prompt like:

```
Extract rules from:
PDF: /path/to/book.pdf
ePUB: /path/to/book.epub
Output: /path/to/output-folder
Formats: JSON and Markdown
Follow the book structure.
```

The skill produces `rules.json` as the source of truth and renders a chapter-aligned `rules.md` from it.
It also validates the JSON schema and confirms the Markdown matches renderer output before reporting done.
