# Rules Format

## JSON Root

The JSON file is the source of truth.

Required root fields:

- `book`: Book title.
- `author`: Author name.
- `chapters`: Array of chapter objects in book order.

## Chapter Object

Required chapter fields:

- `chapter_number`: Numeric chapter number.
- `chapter_title`: Exact or normalized chapter title from the book.
- `rules`: Non-empty array of rule objects in chapter order.

Omit any chapter that has no rules. Preserve the original `chapter_number` for every chapter you do include so page references and rule codes stay anchored to the book's own numbering. Chapter numbers in the resulting JSON are therefore allowed to be non-contiguous.

## Rule Object

Required rule fields:

- `code`: Stable chapter-local code such as `4.10`.
- `title`: Compact imperative title.
- `rule`: One-sentence actionable rule, source-faithful to the book.
- `chapter_number`: Numeric chapter number.
- `chapter_title`: Chapter title.
- `page_start`: First source page for the rule, or `null` if unavailable.
- `page_end`: Last source page for the rule, or `null` if unavailable.
- `source_note`: Optional note such as scope, version, or platform.
- `why`: Short explanation grounded in the book's reasoning.
- `example`: Optional code/text example, only when available and useful.
- `example_kind`: Empty string when no example. Use `good` for recommended patterns and `good_bad` for contrast examples.

## Markdown Rendering

Render Markdown only from JSON. Do not hand-edit Markdown after rendering.

Format:

````md
# Book Title Rules

Source-faithful extraction from *Book Title* by Author.

## Chapter 1: Chapter Title

### 1.1 Rule Title

**Rule:** Rule text.
**Why:** Why text.
**Reference:** Chapter 1, p. 10
**Note:** Optional note.
**Example:**

```ruby
example_code
```
````

Reference format:

- Use `p. X` for one page.
- Use `pp. X-Y` for a range.

Do not render `example_kind` in Markdown.
