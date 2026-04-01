---
name: weekly-digest
description: "Generate a weekly highlights digest from any Slack channel and deploy to GitHub Pages. Use when the user says: \"summarize #channel\", \"what happened in #channel this week\", \"create a digest\", \"weekly recap\", \"channel highlights\", or \"/weekly-digest\". Searches Glean, categorizes content, builds a polished HTML site, and deploys. Usage: /weekly-digest <date-range> [#channel] [gh-owner] [--gh-host <host>] [--weekly]"
user-invocable: true
---

# Weekly Digest

Generates a curated weekly highlights digest from a Slack channel: searches Glean, categorizes messages, produces a markdown summary and polished HTML site, and deploys to GitHub Pages.

## Arguments

`$ARGUMENTS` = `<date-range> [#channel] [gh-owner] [--gh-host <host>] [--weekly]`

- **date-range** (required): e.g., `feb14-22`, `jan28-feb4`. With `--weekly`, this is the full range to chunk.
- **#channel** (optional): Slack channel. Defaults to `base-app-ai-retooling` (or `default_channel` from `.local.md`).
- **gh-owner** (optional): GitHub user/org. Defaults to current `gh` user.
- **--gh-host** (optional): Override GitHub host (e.g., `github.mycompany.net`).
- **--weekly** (optional): Auto-chunk the range into 7-day windows and run each sequentially.

## Pipeline

### 1. Pre-flight

Resolve `gh_host` (priority: `--gh-host` flag > `GH_HOST` env > `~/.claude/skills/weekly-digest.local.md` > `github.com`). Verify `gh`, `jq`, and Glean MCP are available. If `gh_host` is `github.com`, warn about public repo visibility and pause for confirmation. Stop if any check fails.

### 2. Parse arguments

Extract date range, channel, and gh-owner. Resolve `gh_owner` and `gh_pages_url_base`. See `references/date-parsing.md` for slug format, ISO date derivation, cross-month handling, and `--weekly` chunking algorithm.

### 3. Check run log

Read `~/.claude/skills/weekly-digest/run-log.json` (create with `[]` if missing). If an entry exists with matching channel + date_slug, warn the user that this will overwrite a previous digest and ask for confirmation.

### 4. Search Glean

Run 3 parallel searches via `mcp__glean-hosted__search` and deduplicate. See `references/glean-search-strategy.md` for query design and customization guidance. If no results from any search, report "No messages found" and stop.

### 5. Categorize & synthesize

Group deduplicated messages into sections. See `references/section-taxonomy.md` for default categories and extraction fields. Identify key stats and select a footer quote.

### 6. Generate output

Write a markdown summary to `~/<repo-slug>/<date-slug>.md`. Generate a self-contained HTML site at `~/<repo-slug>/<date-slug>/index.html` using `html-template.md` for CSS/HTML structure and `html-design-rules.md` for card patterns, badges, and avatars. Open locally to verify before deploying.

### 7. Deploy

Run the deploy script. See `references/deployment.md` for invocation, URL schemes, and troubleshooting. Report final URLs:

```
✓ Markdown: ~/<repo-slug>/<date-slug>.md
✓ Week digest: <week-url>
✓ Archive:     <archive-url>
```

### 8. Update run log

Append a new entry to `run-log.json` with channel, date_slug, date_range display, repo, gh_host, week_url, archive_url, and ISO timestamp.

## Key Decisions

- **One repo per channel.** Each week lives in a dated subfolder. The repo root hosts an auto-generated archive page.
- **Repo name** = `<channel-slug>-highlights` (e.g., `#dev-updates` → `dev-updates-highlights`).
- **File paths**: markdown at `~/<repo-slug>/<date-slug>.md`, HTML at `~/<repo-slug>/<date-slug>/index.html`.
- **Always verify HTML locally** before deploying. Open the file and check layout, links, and content accuracy.

## Gotchas

### Glean date buffer
Glean's `after` and `before` filters are exclusive. To capture messages from Feb 14–22, search with `after: 2026-02-13` and `before: 2026-02-23` (±1 day). Without this buffer, boundary-date messages are missed.

### Repo visibility
The deploy script creates repos with `--public`. If deploying to `github.com`, internal Slack content becomes publicly accessible. The pre-flight check must warn and pause for confirmation.

### Overwrite risk
Running the same channel + date range twice silently overwrites the previous digest. Always check the run log first and warn the user.

### Channel slug exception
The channel `base-app-ai-retooling` maps to repo name `ai-retooling-highlights` (drops the `base-app-` prefix for brevity). For all other channels, use `<channel-slug>-highlights`.

### Glean search timeout
Using `"exhaustive": true` on high-volume channels can cause timeouts. Only use `exhaustive` on the broad catch-all search (query `"*"`). The two targeted searches should not use it.

### Search query relevance
The default targeted searches are optimized for AI/developer channels. For other channel topics, adapt the queries to match that channel's vocabulary. See `references/glean-search-strategy.md`.

### Google Fonts dependency
The HTML template loads Inter from Google Fonts CDN. If unavailable, the fallback system fonts (`-apple-system`, `BlinkMacSystemFont`) apply automatically.

### Relative back link
The "Back to All Weeks" nav uses `href="../"`, which assumes the HTML lives in a `<date-slug>/index.html` subfolder. This is always true for deployed digests.

### Cross-month date slugs
For ranges like `jan28-feb4`, both month names appear in the slug. The end day number resets (it's `4`, not `35`). Parse both month prefixes when deriving ISO dates.

### Empty results in --weekly mode
When chunking a large date range, some weeks may have no Glean results. Skip those weeks (print a warning) rather than generating an empty digest. Continue to the next chunk.

## Flexibility

These are defaults, not constraints. Adapt based on the channel's actual content:

- **Sections**: The default categories in `references/section-taxonomy.md` are starting points. Merge, rename, or create new sections if the content warrants it. A gaming channel won't have "Hardware Corner" but might have "Game Reviews."
- **Stats**: Show 3–5 key stats — whatever is genuinely interesting from the content.
- **Subtitle**: Write one appropriate to the channel. Don't always use the same generic line.
- **Badges**: The 6 default badge types cover most cases. If content needs a different label, create a new badge class following the existing CSS pattern (`rgba` background + matching text color).
- **Search queries**: Adapt the two targeted Glean searches to match the channel's topic vocabulary.

## Settings

Create `~/.claude/skills/weekly-digest.local.md` with YAML frontmatter to override defaults:

| Setting | Description | Default |
|---------|-------------|---------|
| `gh_host` | GitHub host | `github.com` |
| `gh_pages_url_base` | Pages URL base | Auto-detected from `gh_host` |
| `default_channel` | Default Slack channel | `base-app-ai-retooling` |
| `default_gh_owner` | Default GitHub owner | Current `gh` user |
