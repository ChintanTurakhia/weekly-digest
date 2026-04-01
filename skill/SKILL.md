---
name: weekly-digest
description: Generate a weekly highlights digest for any Slack channel. Searches Glean for messages in a date range, categorizes content, writes a markdown summary, builds a light-themed HTML site, and deploys to GitHub Pages. Supports --weekly flag to auto-chunk large date ranges into individual weekly digests. Usage - /weekly-digest <date-range> [#channel] [gh-owner] [--gh-host <host>] [--weekly]
user-invocable: true
---

# Weekly Retooling Digest

Automates the full workflow of creating a weekly highlights digest from the specified channel: searching Glean, categorizing content, generating a markdown summary, building a beautiful light-themed HTML site, and deploying to GitHub Pages.

Each channel has **one permanent repo** on GitHub. Each week's digest lives in a dated subfolder. The repo root hosts an archive landing page listing all weeks.

## Arguments

`$ARGUMENTS` = `<date-range> [#channel] [gh-owner] [--gh-host <host>] [--weekly]`

- **date-range** (required): e.g., `feb14-22`, `feb7-14`, `jan28-feb4`. For `--weekly` mode, this is the full range to chunk (e.g., `jan1-mar26`).
- **#channel** (optional): Slack channel to summarize. Defaults to `base-app-ai-retooling`
- **gh-owner** (optional): GitHub user/org for the Pages repo. Defaults to current GitHub username via `GH_HOST=<resolved-host> gh api user -q .login`
- **--gh-host** (optional): GitHub host for deployment (e.g., `github.mycompany.net`). Overrides settings file and environment variable. Use this for one-off overrides without changing your settings file.
- **--weekly** (optional): Auto-chunk the date range into 7-day windows and run the full pipeline for each chunk sequentially. The last chunk may be shorter than 7 days if the range doesn't divide evenly.

### Examples

```
/weekly-digest feb14-22
/weekly-digest feb7-14 #some-other-channel
/weekly-digest jan28-feb4 #ai chintanturakhia
/weekly-digest feb14-22 --gh-host github.mycompany.net
/weekly-digest jan1-mar26 #my-channel --weekly
/weekly-digest feb1-feb28 #team --weekly --gh-host github.mycompany.net
```

## Prerequisites

- **`gh` CLI** installed and authenticated to your GitHub host:
  ```bash
  brew install gh
  GH_HOST=github.com gh auth login
  # Or for enterprise:
  GH_HOST=github.mycompany.net gh auth login
  ```
- **`jq`** installed (used to parse large Glean JSON responses):
  ```bash
  brew install jq
  ```
- **Glean MCP** server configured in Claude Code settings (`mcp__glean-hosted__search`). Contact your IT/platform team if not already set up.
- **Git 2.0+** — any modern git works; the deploy script is compatible with all versions.

### Optional: Enterprise GitHub Setup

To deploy to your company's GitHub Enterprise instead of `github.com`, create `~/.claude/skills/weekly-digest.local.md`:

```
---
gh_host: github.mycompany.net
gh_pages_url_base: https://pages.github.mycompany.net
---
```

Find your Pages base URL by visiting any repo's **Settings → Pages** and noting the URL shown there.

Available settings in this file:

| Setting | Description | Default |
|---------|-------------|---------|
| `gh_host` | GitHub host for `gh` CLI calls | `github.com` |
| `gh_pages_url_base` | Base URL for Pages links in output | `https://<owner>.github.io` (github.com) or `https://pages.<gh_host>` (enterprise) |
| `default_channel` | Default Slack channel to summarize | `base-app-ai-retooling` |
| `default_gh_owner` | Default GitHub owner/org | Current authenticated user |

## Steps

### 0. Pre-flight Checks

Before running any other commands, resolve `gh_host` and show a privacy warning if needed.

**Resolve `gh_host`** (in priority order):
1. Scan `$ARGUMENTS` for `--gh-host <value>` flag — if present, use that value
2. Check if `GH_HOST` env var is already set in the shell — if so, use it
3. Read `~/.claude/skills/weekly-digest.local.md` YAML frontmatter — use `gh_host` value if present
4. Default: `github.com`

**Privacy Warning** — if resolved `gh_host` is `github.com`:

```
⚠️  Warning: You are deploying to github.com (public). Your internal Slack
   content will be publicly accessible via GitHub Pages.

   To deploy to your enterprise GitHub instead, create:
   ~/.claude/skills/weekly-digest.local.md

   with contents:
   ---
   gh_host: github.mycompany.net
   gh_pages_url_base: https://pages.github.mycompany.net
   ---

   Press Enter to continue with github.com, or Ctrl-C to cancel.
```

Pause and wait for user confirmation before proceeding.

**Then verify all prerequisites.** Run these bash checks in parallel:

```bash
command -v gh && echo "gh:ok" || echo "gh:missing"
command -v jq && echo "jq:ok" || echo "jq:missing"
GH_HOST=<resolved-gh_host> gh auth status 2>&1 && echo "ghe-auth:ok" || echo "ghe-auth:missing"
```

If any check fails, **stop immediately** and tell the user exactly what to run:

- **`gh` missing:**
  ```
  ✗ gh CLI not found. Install it first:
    brew install gh
    GH_HOST=<resolved-gh_host> gh auth login
  ```
- **GHE auth missing:**
  ```
  ✗ Not authenticated to <resolved-gh_host>. Run:
    GH_HOST=<resolved-gh_host> gh auth login
  ```
- **`jq` missing:**
  ```
  ✗ jq not found. Install it first:
    brew install jq
  ```
- **Glean MCP unavailable** (tool call returns an error): Stop and tell the user:
  ```
  ✗ Glean MCP is not configured in your Claude Code settings.
    Contact your platform team to add the Glean MCP server, or
    search #ai manually and paste the messages here.
  ```

Do not proceed to Step 1 until all checks pass.

### 1. Parse Arguments & Derive Paths

Parse `$ARGUMENTS` to extract all values:

1. Scan for `--gh-host <value>` flag — extract and remove from the remaining arg list
2. Split remaining args by whitespace:
   - First arg is the date range slug (e.g., `feb14-22`)
   - Second arg (if starts with `#`) is the channel name (strip the `#`)
   - Third arg (if present) is the GitHub owner
3. **Resolve `gh_host`**: already determined in Step 0 — reuse that value
4. **Resolve `gh_owner`**:
   - Use the third positional arg if provided, else
   - Check `default_gh_owner` in `~/.claude/skills/weekly-digest.local.md`, else
   - Resolve via: `GH_HOST=<gh_host> gh api user -q .login`
5. **Resolve `gh_pages_url_base`**:
   - Use `gh_pages_url_base` from `~/.claude/skills/weekly-digest.local.md` if set, else
   - If `gh_host` is `github.com`: compute as `https://<gh_owner>.github.io`
   - Otherwise (enterprise): compute as `https://pages.<gh_host>`
6. **Resolve channel**: use second positional arg if provided, else check `default_channel` from settings file, else default to `base-app-ai-retooling`

From the date range slug and channel, derive:

- **ISO start date** (`after`): One day before the start date for Glean buffer (e.g., `feb14-22` in current year -> `2026-02-13`)
- **ISO end date** (`before`): One day after the end date for Glean buffer (e.g., `feb14-22` -> `2026-02-23`)
- **Display string** for the hero section (e.g., "February 14 – 22, 2026")
- **Repo slug**: derived from channel name — `<channel-slug>-highlights`
  - Any channel → `<channel-slug>-highlights` (e.g., `some-other-channel-highlights`)
- **Date slug**: the `<date-range>` arg as-is (e.g., `feb14-22`)
- **Local week HTML path**: `~/<repo-slug>/<date-slug>/index.html` (e.g., `~/ai-highlights/feb14-22/index.html`)
- **Local markdown path**: `~/<repo-slug>/<date-slug>.md` (e.g., `~/ai-highlights/feb14-22.md`)

Use the current year when the slug doesn't include a year. Handle cross-month ranges like `jan28-feb4` by parsing both month names.

### 1b. Auto-Chunk Mode (only when `--weekly` flag is present)

If `--weekly` was specified, expand the full date range into individual 7-day windows **before** doing any Glean searches or content generation.

**Algorithm:**

1. Parse the full range into a start date and end date (same parsing as Step 1).
2. Generate a list of weekly chunks:
   - Chunk 1: `start` → `start + 6 days`
   - Chunk 2: `start + 7 days` → `start + 13 days`
   - Chunk N: continues until the chunk start exceeds `end`
   - The final chunk ends at `end` (even if < 7 days)
3. For each chunk, derive a date slug using the format `mon{start_day}-{end_day}` for same-month ranges (e.g., `jan1-jan7`) or `{mon}{start_day}-{mon}{end_day}` for cross-month ranges (e.g., `jan29-feb4`). Use 3-letter lowercase month abbreviations.
4. Print a preview of all chunks to the user before starting:
   ```
   Found N weeks in Jan 1 – Mar 26, 2026. Running digests in order:
     1. jan1-jan7
     2. jan8-jan14
     ...
     N. mar20-mar26
   Starting chunk 1/N...
   ```
5. Run Steps 2–6 (Glean search → categorize → markdown → HTML → deploy) for **each chunk sequentially**, announcing progress before each one:
   ```
   ── Chunk 2/N: jan8-jan14 ──
   ```
6. If a chunk returns no Glean results, print a warning and **skip it** (do not generate an empty digest) — then continue to the next chunk.
7. After all chunks complete, print a final summary:
   ```
   ✓ Completed N digests for #<channel> (Jan 1 – Mar 26, 2026)
   ✓ Archive: <gh-pages-url-base>/<repo-slug>/
   ```

**When `--weekly` is NOT present**: skip this step entirely and proceed directly to Step 2 using the date range as-is.

### 2. Search Slack via Glean

Run 3 Glean searches **in parallel** using the `mcp__glean-hosted__search` MCP tool with different query terms to maximize coverage:

**Search 1 - Broad catch-all:**

```json
{
  "query": "*",
  "app": "slack",
  "channel": "<parsed-channel>",
  "after": "<iso-start-date>",
  "before": "<iso-end-date>",
  "exhaustive": true
}
```

**Search 2 - Skills/tools focus:**

```json
{
  "query": "demo skill agent tool",
  "app": "slack",
  "channel": "<parsed-channel>",
  "after": "<iso-start-date>",
  "before": "<iso-end-date>"
}
```

**Search 3 - Events/community focus:**

```json
{
  "query": "AI gym bounty PR review sessions",
  "app": "slack",
  "channel": "<parsed-channel>",
  "after": "<iso-start-date>",
  "before": "<iso-end-date>"
}
```

Deduplicate results across all 3 searches by Slack message URL/timestamp.

**If no results are returned from any search**: Report "No messages found for the date range <display-string> in #<channel>" and stop.

### 3. Categorize & Synthesize Content

Group the deduplicated messages into the standard section categories:

1. **New Skills & Tools Shipped** - New commands, skills, bots, or tools that were shipped or demoed
2. **Open Source & Side Projects** - Personal projects, open source contributions, side builds
3. **Sessions & Events** - Live demos, AI gym sessions, upcoming talks, recordings
4. **Workflow & Productivity** - Tips, workflows, tool recommendations, CI/CD improvements, debates
5. **Industry & Ecosystem** - External news, blog posts, new model releases, shared articles/resources
6. **Leaderboard & Community** - Usage stats, fun moments, community recognition, banter
7. **Hardware Corner** (optional) - Only include if there's hardware-related content (rigs, memory, machines)

For each item, extract:

- **Author name** and **initials** (for avatar)
- **Key quote** (if available, a memorable or funny quote from the thread)
- **Slack thread link** (direct `<company_name>.slack.com/archives/...` URL)
- **PR/repo/external links** (if mentioned in the message)
- **Badge type**: `shipped`, `new`, `hot`, `important`, `oss`, `live` (pick the most appropriate)

Identify **4 key stats** for the stats row (e.g., "5 New Skills Shipped", "3 Live Sessions", "$4.5k Top LLM Usage", etc.)

If a highlight banner is warranted (e.g., bounty deadline, major announcement), prepare that content too.

### 4. Generate Markdown Summary

Write a markdown summary to `~/<repo-slug>/<date-slug>.md` (e.g., `~/ai-highlights/feb14-22.md`).

Format:

```markdown
# #<channel> Weekly Highlights — <display-date-range>

## Key Stats

- <stat 1>
- <stat 2>
- <stat 3>
- <stat 4>

## New Skills & Tools Shipped

### <Title> — <Author>

<Description>
> "<Quote>" — Author
- [Slack Thread](url)
- [PR](url)

... (repeat for each section with content)

---

_Compiled from #<channel> — <display-date-range>_
```

### 5. Generate HTML Website

Use the template reference in `~/.claude/skills/weekly-digest/html-template.md` as the structural and styling guide.

Generate a complete, self-contained `index.html` file for the **week's digest**:

1. Copy the full CSS from the template (dark theme, all card styles, responsive grid, badges, quotes, tables, stats row, etc.)
2. Populate the hero section with the channel name and display date range
3. Add the stats row with the 4 key stats from Step 3
4. Add the highlight banner if applicable
5. For each section with content, generate the section HTML with appropriate:
   - Section icon and class (see template reference for icon/class mapping)
   - Cards with badges, author avatars (use initials + gradient variant), descriptions, quotes, and links
   - Full-width cards for tools tables or rich discussion threads
   - Tip-card styling for notable workflow tips
6. Add the footer with a memorable quote from the week
7. Ensure all Slack links, PR links, and external URLs are correct

Write to `~/<repo-slug>/<date-slug>/index.html` (e.g., `~/ai-highlights/feb14-22/index.html`).

Open the file locally to verify it renders correctly before deploying.

### 6. Deploy to GitHub Pages

Run the deploy script with `GH_HOST` set to the resolved host:

```bash
GH_HOST=<gh_host> ~/.claude/skills/weekly-digest/scripts/deploy-to-pages.sh \
  "<gh-owner>" "<repo-slug>" "<date-slug>" \
  "~/<repo-slug>/<date-slug>/index.html" \
  "<gh-pages-url-base>"
```

The script will:

1. Create `<gh-owner>/<repo-slug>` on GitHub if it doesn't exist yet
2. Clone the repo into a temp directory
3. **Migration (first run only):** if the root `index.html` is a legacy digest (not an archive page), detect its date from its `<title>` or `<span class="date">` and move it into the appropriate dated subfolder
4. Copy this week's digest into `<date-slug>/index.html`
5. Regenerate the root `index.html` as an archive landing page (light-themed hero + card grid, newest week first)
6. Commit with message `"Add <date-slug> digest"` and push to `main`
7. Enable GitHub Pages (POST, fall back to PUT if already configured)

The script prints the week URL and archive URL to stdout.

Report the final output to the user in this format:

```
✓ Markdown: ~/<repo-slug>/<date-slug>.md
✓ Week digest: <gh-pages-url-base>/<repo-slug>/<date-slug>/
✓ Archive:     <gh-pages-url-base>/<repo-slug>/
```

Note: For github.com (`gh_host=github.com`), URLs follow the `https://<owner>.github.io/<repo>/...` pattern. For enterprise, they follow `https://pages.<gh_host>/<owner>/<repo>/...`.

## Error Handling

- **No Glean results**: Report "No messages found for this date range in #<channel>" and stop
- **Date parse failure**: Ask user to provide dates in `monthDD-DD` format (e.g., `feb14-22`, `jan28-feb4`)
- **GitHub Pages enablement failure**: Provide the repo URL and manual instructions for enabling Pages in Settings → Pages → Source: main / root
- **Glean MCP unavailable**: Report that the Glean MCP server is not configured and provide manual search instructions
