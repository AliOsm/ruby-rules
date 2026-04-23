# Quality Checklist

Use this checklist before final delivery.

## Source Faithfulness

- Each rule is traceable to explicit guidance, warning, recommendation, or demonstrated preferred practice in the book.
- No rule adds outside advice, newer ecosystem knowledge, or personal preference unless explicitly marked as a necessary mechanical clarification.
- `why` explains the author's reason from the nearby source context.
- Examples come from the book's pattern or are minimal adaptations of it, not invented alternatives.

## Rule Usefulness

- Titles are short and imperative.
- Rules stand alone without requiring the reader to reopen the book.
- Related points are merged when they form one practical rule.
- Distinct actions are split when users would apply them independently.
- Rules that merely summarize a paragraph without actionable guidance are removed or rewritten.

## Structure

- Chapters follow the book order.
- Chapters with no extracted rules are omitted entirely.
- Chapter numbers match the book's own numbering even when some chapters are omitted.
- Rule codes are unique and ordered within each chapter.
- Page references are present when PDF page mapping is available.
- `source_note` is used only for real scope constraints such as platform, version, or tool.

## Examples

- Add examples only when they make the rule more useful.
- Keep examples compact.
- Prefer book-backed code patterns.
- Avoid examples for conceptual rules where code would be artificial.
- Set `example_kind` to `good` or `good_bad` when `example` is non-empty.

## Validation

- Run `scripts/validate_rules.rb rules.json rules.md`.
- Verify Markdown is rendered from JSON by `scripts/render_markdown.rb`.
- Verify Markdown has no `Example kind:` text.
- Verify code fences are balanced.
- If Ruby snippets are syntax-checked, record expected failures caused by local Ruby version differences.
