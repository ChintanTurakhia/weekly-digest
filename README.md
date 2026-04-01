# weekly-digest

A [Claude Code](https://docs.anthropic.com/en/docs/claude-code) skill that generates beautiful weekly highlight digests from any Slack channel. It searches your company's Slack via [Glean](https://www.glean.com/), categorizes content, writes a markdown summary, builds a self-contained HTML site, and deploys it to GitHub Pages — all from a single slash command.

## What it does

```
/weekly-digest feb14-22 #my-channel
```

Running that command kicks off a fully automated pipeline:

1. **Searches Slack via Glean** — 3 parallel queries to maximize coverage
2. **Categorizes messages** into sections (tools shipped, open source, events, workflow tips, industry news, community highlights)
3. **Generates a markdown summary** with stats, quotes, and linked references
4. **Builds a polished HTML site** — responsive, light-themed, with cards, badges, author avatars, and stats
5. **Deploys to GitHub Pages** — one permanent repo per channel, each week in a dated subfolder, with an auto-generated archive landing page

Each channel gets a single GitHub repo. Each week's digest lives in a dated subfolder (`/feb14-22/`, `/feb21-28/`, etc.), and the repo root hosts an archive page listing all weeks.

## Prerequisites

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) installed and running
- [Glean MCP server](https://www.glean.com/) configured in your Claude Code settings (provides `mcp__glean-hosted__search`)
- [`gh` CLI](https://cli.github.com/) installed and authenticated to your target GitHub host
- [`jq`](https://jqlang.github.io/jq/) installed

```bash
brew install gh jq
```

## Installation

Copy the skill into your Claude Code skills directory:

```bash
# Clone the repo
git clone https://github.com/chintanturakhia/weekly-digest.git /tmp/weekly-digest

# Copy into Claude Code skills directory
mkdir -p ~/.claude/skills/weekly-digest
cp /tmp/weekly-digest/skill/SKILL.md ~/.claude/skills/weekly-digest/SKILL.md
cp /tmp/weekly-digest/skill/html-template.md ~/.claude/skills/weekly-digest/html-template.md
cp -r /tmp/weekly-digest/skill/scripts ~/.claude/skills/weekly-digest/scripts
chmod +x ~/.claude/skills/weekly-digest/scripts/deploy-to-pages.sh

# Clean up
rm -rf /tmp/weekly-digest
```

Restart Claude Code after installing. You should see `/weekly-digest` available as a slash command.

## Usage

```
/weekly-digest <date-range> [#channel] [gh-owner] [--gh-host <host>] [--weekly]
```

### Arguments

| Argument | Required | Description |
|----------|----------|-------------|
| `<date-range>` | Yes | Date range slug, e.g., `feb14-22`, `jan28-feb4` |
| `#channel` | No | Slack channel to summarize (default: `base-app-ai-retooling`) |
| `gh-owner` | No | GitHub user/org for the Pages repo (default: current `gh` user) |
| `--gh-host <host>` | No | GitHub host for deployment (default: `github.com`) |
| `--weekly` | No | Auto-chunk the date range into 7-day windows |

### Examples

```bash
# Single week digest for the default channel
/weekly-digest feb14-22

# Different channel
/weekly-digest feb7-14 #engineering-updates

# Specify GitHub owner
/weekly-digest jan28-feb4 #ai myorgname

# Deploy to GitHub Enterprise
/weekly-digest feb14-22 --gh-host github.mycompany.net

# Batch mode: auto-chunk a 3-month range into weekly digests
/weekly-digest jan1-mar26 #my-channel --weekly

# Batch mode with enterprise GitHub
/weekly-digest feb1-feb28 #team --weekly --gh-host github.mycompany.net
```

## Configuration

### Enterprise GitHub (optional)

To deploy to your company's GitHub Enterprise instead of `github.com`, create a local settings file:

```bash
cat > ~/.claude/skills/weekly-digest.local.md << 'EOF'
---
gh_host: github.mycompany.net
gh_pages_url_base: https://pages.github.mycompany.net
---
EOF
```

Find your Pages base URL by visiting any repo's **Settings > Pages** and noting the URL pattern.

### Available settings

| Setting | Description | Default |
|---------|-------------|---------|
| `gh_host` | GitHub host for `gh` CLI calls | `github.com` |
| `gh_pages_url_base` | Base URL for Pages links in output | Auto-detected from `gh_host` |
| `default_channel` | Default Slack channel to summarize | `base-app-ai-retooling` |
| `default_gh_owner` | Default GitHub owner/org | Current authenticated user |

## How it works

### Pipeline

```
┌─────────────────────────────────────────────────────────┐
│  /weekly-digest feb14-22 #my-channel                    │
└────────────────────┬────────────────────────────────────┘
                     │
         ┌───────────▼───────────┐
         │   Pre-flight checks   │  gh, jq, auth, Glean MCP
         └───────────┬───────────┘
                     │
         ┌───────────▼───────────┐
         │    Parse arguments    │  dates, channel, owner, host
         └───────────┬───────────┘
                     │
    ┌────────────────▼────────────────┐
    │   3 parallel Glean searches     │  broad, skills, events
    │   (deduplicated by message URL) │
    └────────────────┬────────────────┘
                     │
         ┌───────────▼───────────┐
         │  Categorize & extract │  7 sections, stats, quotes
         └───────────┬───────────┘
                     │
    ┌────────────────▼────────────────┐
    │   Generate markdown summary     │  ~/repo-slug/date-slug.md
    │   Generate HTML site            │  ~/repo-slug/date-slug/index.html
    └────────────────┬────────────────┘
                     │
    ┌────────────────▼────────────────┐
    │   deploy-to-pages.sh            │
    │   • Create repo if needed       │
    │   • Copy digest to subfolder    │
    │   • Regenerate archive page     │
    │   • Commit, push, enable Pages  │
    └────────────────┬────────────────┘
                     │
         ┌───────────▼───────────┐
         │   ✓ Published URLs    │
         └───────────────────────┘
```

### Content categories

Messages are grouped into up to 7 sections:

| Section | What goes here |
|---------|---------------|
| New Skills & Tools Shipped | Commands, skills, bots, or tools shipped or demoed |
| Open Source & Side Projects | Personal projects, OSS contributions, side builds |
| Sessions & Events | Live demos, gym sessions, talks, recordings |
| Workflow & Productivity | Tips, workflows, tool recs, CI/CD improvements |
| Industry & Ecosystem | External news, blog posts, model releases, shared articles |
| Leaderboard & Community | Usage stats, fun moments, recognition, banter |
| Hardware Corner | Hardware-related content (optional, only if present) |

### HTML output

The generated HTML is a single self-contained file with:

- Responsive design (mobile-friendly)
- Light theme with blue/purple gradient accents
- Stats row (4 key metrics)
- Cards with badges (shipped, new, hot, important, oss, live)
- Author avatars with initials and color-cycled gradients
- Blockquote styling for memorable quotes
- Full-width cards for tools tables and rich discussions
- "Back to archive" navigation
- Footer with a closing quote

### `--weekly` batch mode

When you pass `--weekly`, the skill:

1. Splits the date range into 7-day windows
2. Runs the full pipeline for each window sequentially
3. Skips windows with no Glean results
4. Prints progress between chunks
5. Produces a final summary with the archive URL

This is useful for backfilling multiple weeks at once.

### Deploy script

`scripts/deploy-to-pages.sh` handles all Git and GitHub operations:

- Creates the repo on GitHub if it doesn't exist
- Clones into a temp directory (cleaned up on exit)
- Migrates legacy root-level digests into dated subfolders (first-run only)
- Copies the week's HTML into `<date-slug>/index.html`
- Regenerates the root `index.html` as an archive landing page (newest first)
- Commits and pushes to `main`
- Enables GitHub Pages via the API (POST, falls back to PUT)

## File structure

```
~/.claude/skills/weekly-digest/
├── SKILL.md              # Skill definition (the prompt Claude follows)
├── html-template.md      # Full CSS/HTML template reference
└── scripts/
    └── deploy-to-pages.sh  # Deployment script
```

Optional settings file (not part of the skill, created by the user):

```
~/.claude/skills/weekly-digest.local.md   # gh_host, default_channel, etc.
```

## Customization

### Changing the default channel

Edit `~/.claude/skills/weekly-digest.local.md`:

```yaml
---
default_channel: my-team-channel
---
```

### Changing the theme

The HTML template is defined in `html-template.md`. Edit the CSS variables in the `:root` block to change colors. The skill copies the CSS verbatim when generating each digest.

### Adding new sections

Edit `SKILL.md` and add new categories in Step 3 (Categorize & Synthesize Content). Add corresponding section icon/class mappings in `html-template.md`.

## Troubleshooting

| Issue | Solution |
|-------|----------|
| "No messages found" | Verify the channel name and date range. Try a broader range. Check that Glean indexes the channel. |
| Glean MCP not available | Ensure the Glean MCP server is configured in your Claude Code settings. Contact your platform team. |
| GitHub Pages not loading | Pages can take 1-2 minutes after deploy. Check **Settings > Pages** in the repo. Source should be `main` branch, root `/`. |
| `gh` auth failure | Run `GH_HOST=<host> gh auth login` to authenticate. |
| Deploy script permission denied | Run `chmod +x ~/.claude/skills/weekly-digest/scripts/deploy-to-pages.sh` |

## License

MIT
