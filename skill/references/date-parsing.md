# Date Parsing & Slugs

## Slug Format

Date range slugs use lowercase 3-letter month abbreviations:
- Same month: `feb14-22`
- Cross-month: `jan28-feb4`

Use the current year when the slug doesn't include a year.

## ISO Date Derivation

From a slug like `feb14-22`, derive:
- **ISO start date** (`after`): one day **before** start → `2026-02-13` (see Gotchas: Glean date buffer)
- **ISO end date** (`before`): one day **after** end → `2026-02-23`
- **Display string**: `"February 14 – 22, 2026"`

For cross-month ranges like `jan28-feb4`:
- Parse both month prefixes
- Start: January 28 → `after: 2026-01-27`
- End: February 4 → `before: 2026-02-05`
- Display: `"January 28 – February 4, 2026"`

## Derived Paths

- **Repo slug**: `<channel-slug>-highlights` (exception: `base-app-ai-retooling` → `ai-retooling-highlights`)
- **Date slug**: the `<date-range>` arg as-is
- **Markdown**: `~/<repo-slug>/<date-slug>.md`
- **HTML**: `~/<repo-slug>/<date-slug>/index.html`

## --weekly Auto-Chunking

When `--weekly` is set, split the full date range into 7-day windows:

1. Parse start and end dates from the full range
2. Generate chunks: `start → start+6`, `start+7 → start+13`, etc.
3. Final chunk ends at the actual end date (may be shorter than 7 days)
4. Generate a slug for each chunk: `mon{start}-{end}` for same-month, `{mon}{start}-{mon}{end}` for cross-month

**Before starting**, print a preview:
```
Found N weeks in Jan 1 – Mar 26, 2026. Running digests in order:
  1. jan1-jan7
  2. jan8-jan14
  ...
Starting chunk 1/N...
```

**Between chunks**, announce progress:
```
── Chunk 2/N: jan8-jan14 ──
```

**If a chunk returns no results**, print a warning and skip it — do not generate an empty digest.

**After all chunks**, print a summary:
```
✓ Completed N digests for #<channel> (Jan 1 – Mar 26, 2026)
✓ Archive: <archive-url>
```
