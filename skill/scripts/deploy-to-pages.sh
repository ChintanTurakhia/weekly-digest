#!/usr/bin/env bash
# shellcheck shell=bash
#
# Deploy a weekly digest HTML to GitHub Pages (one repo per channel)
#
# Usage: deploy-to-pages.sh <owner> <repo-name> <date-slug> <html-file-path> [pages-base-url]
#
# Clones the channel's permanent repo, adds the week's digest in a dated subfolder,
# regenerates the root archive index.html, then commits and pushes.
#
# Arguments:
#   owner          - GitHub user/org (e.g., chintan-turakhia)
#   repo-name      - Repository name (e.g., ai-retooling-highlights)
#   date-slug      - Week subfolder name (e.g., feb14-22)
#   html-file-path - Path to the week's index.html to deploy
#   pages-base-url - (optional) Base URL for GitHub Pages output links.
#                    For github.com: https://<owner>.github.io
#                    For enterprise: https://pages.github.mycompany.net
#                    If omitted, auto-detected from GH_HOST.
#
# Environment:
#   GH_HOST - GitHub host (defaults to github.com)
#
# Exit codes:
#   0 - Success (Pages URLs printed to stdout)
#   1 - Missing arguments or html file not found
#   2 - gh CLI not found or not authenticated
#   3 - Repo creation failed
#   4 - Git push failed

set -euo pipefail

GH_HOST="${GH_HOST:-github.com}"
OWNER="${1:-}"
REPO_NAME="${2:-}"
DATE_SLUG="${3:-}"
HTML_FILE="${4:-}"
PAGES_BASE_URL="${5:-}"

# ── Argument validation ──────────────────────────────────────────────────────

if [[ -z "$OWNER" || -z "$REPO_NAME" || -z "$DATE_SLUG" || -z "$HTML_FILE" ]]; then
  echo "Error: First four arguments are required" >&2
  echo "Usage: deploy-to-pages.sh <owner> <repo-name> <date-slug> <html-file-path> [pages-base-url]" >&2
  exit 1
fi

# Expand ~ in html file path
HTML_FILE="${HTML_FILE/#\~/$HOME}"

if [[ ! -f "$HTML_FILE" ]]; then
  echo "Error: HTML file not found: $HTML_FILE" >&2
  exit 1
fi

# ── Resolve Pages base URL ───────────────────────────────────────────────────
# Auto-detect if not provided:
#   github.com  → https://<owner>.github.io   (owner is the subdomain)
#   enterprise  → https://pages.<gh_host>      (owner is a path component)

if [[ -z "$PAGES_BASE_URL" ]]; then
  if [[ "$GH_HOST" == "github.com" ]]; then
    PAGES_BASE_URL="https://${OWNER}.github.io"
  else
    PAGES_BASE_URL="https://pages.${GH_HOST}"
  fi
fi

# Remove any trailing slash from the base URL for consistent concatenation
PAGES_BASE_URL="${PAGES_BASE_URL%/}"

# ── Build output URLs ────────────────────────────────────────────────────────
# github.com Pages: https://<owner>.github.io/<repo>/<date>/
#   → owner already in the subdomain; path is /<repo>/<date>/
# Enterprise Pages: https://pages.company.net/<owner>/<repo>/<date>/
#   → owner is a path component
#
# Heuristic: if base URL ends with .github.io, owner is in the domain already.

if [[ "$PAGES_BASE_URL" =~ \.github\.io$ ]]; then
  WEEK_URL="${PAGES_BASE_URL}/${REPO_NAME}/${DATE_SLUG}/"
  ARCHIVE_URL="${PAGES_BASE_URL}/${REPO_NAME}/"
else
  WEEK_URL="${PAGES_BASE_URL}/${OWNER}/${REPO_NAME}/${DATE_SLUG}/"
  ARCHIVE_URL="${PAGES_BASE_URL}/${OWNER}/${REPO_NAME}/"
fi

# ── Prerequisites check ──────────────────────────────────────────────────────

if ! command -v gh &>/dev/null; then
  echo "Error: gh CLI not found." >&2
  echo "Install it with: brew install gh" >&2
  echo "Then authenticate: GH_HOST=$GH_HOST gh auth login" >&2
  exit 2
fi

if ! GH_HOST="$GH_HOST" gh auth status &>/dev/null; then
  echo "Error: Not authenticated to $GH_HOST" >&2
  echo "Run: GH_HOST=$GH_HOST gh auth login" >&2
  exit 2
fi

# ── Create repo if it doesn't exist ─────────────────────────────────────────

if GH_HOST="$GH_HOST" gh repo view "$OWNER/$REPO_NAME" &>/dev/null 2>&1; then
  echo "Repository $OWNER/$REPO_NAME already exists on $GH_HOST" >&2
else
  echo "Creating repository $OWNER/$REPO_NAME on $GH_HOST..." >&2
  if ! GH_HOST="$GH_HOST" gh repo create "$OWNER/$REPO_NAME" \
    --public 2>&1; then
    echo "Error: Failed to create repository" >&2
    exit 3
  fi
fi

# ── Clone repo into temp dir ─────────────────────────────────────────────────

WORK_DIR=$(mktemp -d)
trap 'rm -rf "$WORK_DIR"' EXIT

echo "Cloning $OWNER/$REPO_NAME..." >&2
CLONE_URL="https://$GH_HOST/$OWNER/$REPO_NAME.git"

# Clone if there are commits, otherwise init fresh
if GH_HOST="$GH_HOST" gh api "repos/$OWNER/$REPO_NAME" -q '.default_branch' &>/dev/null 2>&1; then
  DEFAULT_BRANCH=$(GH_HOST="$GH_HOST" gh api "repos/$OWNER/$REPO_NAME" -q '.default_branch' 2>/dev/null || echo "main")
  COMMIT_COUNT=$(GH_HOST="$GH_HOST" gh api "repos/$OWNER/$REPO_NAME" -q '.size' 2>/dev/null || echo "0")
fi

if [[ "${COMMIT_COUNT:-0}" -gt 0 ]]; then
  git clone "$CLONE_URL" "$WORK_DIR/repo" 2>&1
  REPO_DIR="$WORK_DIR/repo"
else
  mkdir -p "$WORK_DIR/repo"
  REPO_DIR="$WORK_DIR/repo"
  cd "$REPO_DIR"
  git init >/dev/null 2>&1
  # Set default branch to main without requiring git 2.28+ (-b flag)
  git symbolic-ref HEAD refs/heads/main
  git remote add origin "$CLONE_URL"
fi

cd "$REPO_DIR"

# ── Migration: handle legacy root index.html ─────────────────────────────────
# If the root index.html exists and was from a prior digest (not an archive page),
# move it into an appropriately dated subfolder before adding the new week.

if [[ -f "$REPO_DIR/index.html" ]]; then
  # Check if it's already an archive page (contains "digest-archive" marker)
  if ! grep -q 'digest-archive' "$REPO_DIR/index.html" 2>/dev/null; then
    echo "Detected legacy root index.html — migrating to dated subfolder..." >&2

    # Try to extract date slug from the page title or date span
    LEGACY_DATE=""

    # Try <title> tag: "#channel Highlights | <date-slug>"
    LEGACY_DATE=$(sed -n 's/.*| \([a-z][a-z0-9-]*[0-9][0-9]*-[0-9a-z][0-9a-z]*\)<.*/\1/p' "$REPO_DIR/index.html" 2>/dev/null | head -1 || true)

    # Fallback: try <span class="date"> content and sanitize it
    if [[ -z "$LEGACY_DATE" ]]; then
      RAW_DATE=$(sed -n 's/.*<span class="date">\([^<]*\)<.*/\1/p' "$REPO_DIR/index.html" 2>/dev/null | head -1 || true)
      # Convert "February 7 – 14, 2026" → "feb7-14"
      if [[ -n "$RAW_DATE" ]]; then
        MONTH=$(echo "$RAW_DATE" | sed 's/ .*//' | tr '[:upper:]' '[:lower:]' | cut -c1-3)
        START_DAY=$(echo "$RAW_DATE" | grep -oE '[0-9]+' | head -1)
        END_DAY=$(echo "$RAW_DATE" | grep -oE '[0-9]+' | sed -n '2p')
        if [[ -n "$MONTH" && -n "$START_DAY" && -n "$END_DAY" ]]; then
          LEGACY_DATE="${MONTH}${START_DAY}-${END_DAY}"
        fi
      fi
    fi

    if [[ -z "$LEGACY_DATE" ]]; then
      LEGACY_DATE="archive-legacy"
    fi

    echo "Moving legacy index.html → ${LEGACY_DATE}/index.html" >&2
    mkdir -p "$REPO_DIR/$LEGACY_DATE"
    mv "$REPO_DIR/index.html" "$REPO_DIR/$LEGACY_DATE/index.html"
  fi
fi

# ── Add this week's digest ───────────────────────────────────────────────────

echo "Writing ${DATE_SLUG}/index.html..." >&2
mkdir -p "$REPO_DIR/$DATE_SLUG"
cp "$HTML_FILE" "$REPO_DIR/$DATE_SLUG/index.html"

# ── Regenerate root archive index.html ──────────────────────────────────────

echo "Regenerating archive index.html..." >&2

# Collect all dated subdirs (pattern: starts with a-z, contains digit-digit)
# Use bash 3-compatible array building (no mapfile) and macOS-compatible find (no -printf)
DATED_DIRS=()
while IFS= read -r line; do
  DATED_DIRS+=("$line")
done < <(
  find "$REPO_DIR" -maxdepth 2 -name "index.html" \
    ! -path "$REPO_DIR/index.html" \
  | sed "s|$REPO_DIR/||" \
  | grep -E '^[a-z][a-z0-9]+-[0-9a-z]+/index\.html$' \
  | sed 's|/index\.html||' \
  | awk '
    function month_num(m) {
      if (m == "jan") return "01"
      if (m == "feb") return "02"
      if (m == "mar") return "03"
      if (m == "apr") return "04"
      if (m == "may") return "05"
      if (m == "jun") return "06"
      if (m == "jul") return "07"
      if (m == "aug") return "08"
      if (m == "sep") return "09"
      if (m == "oct") return "10"
      if (m == "nov") return "11"
      if (m == "dec") return "12"
      return "00"
    }
    {
      slug = $0
      start_mon = substr(slug, 1, 3)
      rest = substr(slug, 4)
      match(rest, /[0-9]+/)
      start_day = sprintf("%02d", substr(rest, RSTART, RLENGTH)+0)
      print month_num(start_mon) start_day "\t" slug
    }
  ' | sort -r | cut -f2
)

# Build the cards HTML for the archive page
CARDS_HTML=""
for DIR in "${DATED_DIRS[@]}"; do
  WEEK_HTML="$REPO_DIR/$DIR/index.html"

  # Extract page title for display (fallback to dir name)
  PAGE_TITLE=""
  if [[ -f "$WEEK_HTML" ]]; then
    PAGE_TITLE=$(sed -n 's/.*<title>\([^<]*\)<.*/\1/p' "$WEEK_HTML" 2>/dev/null | head -1 || true)
  fi
  if [[ -z "$PAGE_TITLE" ]]; then
    PAGE_TITLE="$DIR"
  fi

  # Parse dir name into a human-friendly date range label
  # e.g., feb14-22 → "Feb 14 – 22"   jan28-feb4 → "Jan 28 – Feb 4"
  LABEL=""
  if [[ "$DIR" =~ ^([a-z]+)([0-9]+)-([a-z]*)([0-9]+)$ ]]; then
    # Use awk for capitalize-first (bash 3 lacks ${VAR^})
    START_MON=$(echo "${BASH_REMATCH[1]}" | awk '{print toupper(substr($0,1,1)) substr($0,2)}')
    START_DAY="${BASH_REMATCH[2]}"
    END_MON_RAW="${BASH_REMATCH[3]}"
    END_DAY="${BASH_REMATCH[4]}"
    if [[ -n "$END_MON_RAW" ]]; then
      END_MON=$(echo "$END_MON_RAW" | awk '{print toupper(substr($0,1,1)) substr($0,2)}')
      LABEL="${START_MON} ${START_DAY} – ${END_MON} ${END_DAY}"
    else
      LABEL="${START_MON} ${START_DAY} – ${END_DAY}"
    fi
  else
    LABEL="$DIR"
  fi

  CARDS_HTML+="
        <div class=\"archive-card\">
          <div class=\"archive-card-date\">${LABEL}</div>
          <a href=\"./${DIR}/\" class=\"archive-card-link\">View Digest &rarr;</a>
        </div>"
done

# Extract channel name from repo name: ai-retooling-highlights → base-app-ai-retooling
# Convention: <channel-slug>-highlights, but "ai-retooling-highlights" maps back to "base-app-ai-retooling"
if [[ "$REPO_NAME" == "ai-retooling-highlights" ]]; then
  CHANNEL_DISPLAY="#base-app-ai-retooling"
else
  CHANNEL_SLUG="${REPO_NAME%-highlights}"
  CHANNEL_DISPLAY="#${CHANNEL_SLUG}"
fi

cat > "$REPO_DIR/index.html" << ARCHIVE_HTML
<!DOCTYPE html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>${CHANNEL_DISPLAY} — Weekly Digest Archive</title>
    <!-- digest-archive -->
    <link
      href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap"
      rel="stylesheet"
    />
    <style>
      :root {
        --primary: #0052ff;
        --primary-dark: #0039b3;
        --accent: #05c46b;
        --bg-dark: #f5f6fa;
        --bg-card: #ffffff;
        --bg-card-hover: #eef1f8;
        --text-primary: #0d0f14;
        --text-secondary: #5a6070;
        --border: #dde1ec;
        --gradient-1: linear-gradient(135deg, #0052ff 0%, #8a2be2 100%);
        --gradient-2: linear-gradient(135deg, #05c46b 0%, #0052ff 100%);
      }

      * { margin: 0; padding: 0; box-sizing: border-box; }

      body {
        font-family: "Inter", -apple-system, BlinkMacSystemFont, sans-serif;
        background: var(--bg-dark);
        color: var(--text-primary);
        line-height: 1.6;
        min-height: 100vh;
      }

      .hero {
        background: linear-gradient(180deg, rgba(0,82,255,0.15) 0%, transparent 100%);
        padding: 80px 20px 60px;
        text-align: center;
        position: relative;
        overflow: hidden;
      }

      .hero::before {
        content: "";
        position: absolute;
        top: 0; left: 50%;
        transform: translateX(-50%);
        width: 600px; height: 600px;
        background: radial-gradient(circle, rgba(0,82,255,0.12) 0%, transparent 70%);
        pointer-events: none;
      }

      .hero h1 {
        font-size: 3rem;
        font-weight: 800;
        margin-bottom: 16px;
        background: var(--gradient-1);
        -webkit-background-clip: text;
        -webkit-text-fill-color: transparent;
        background-clip: text;
        position: relative;
      }

      .hero .subtitle {
        font-size: 1.25rem;
        color: var(--text-secondary);
        max-width: 600px;
        margin: 0 auto;
      }

      .container {
        max-width: 1100px;
        margin: 0 auto;
        padding: 48px 20px;
      }

      .archive-grid {
        display: grid;
        grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
        gap: 20px;
      }

      .archive-card {
        background: var(--bg-card);
        border: 1px solid var(--border);
        border-radius: 16px;
        padding: 28px 24px;
        transition: all 0.3s ease;
        display: flex;
        flex-direction: column;
        gap: 20px;
      }

      .archive-card:hover {
        background: var(--bg-card-hover);
        transform: translateY(-4px);
        box-shadow: 0 20px 40px rgba(0,0,0,0.08);
      }

      .archive-card-date {
        font-size: 1.125rem;
        font-weight: 700;
        color: var(--text-primary);
      }

      .archive-card-link {
        display: inline-flex;
        align-items: center;
        padding: 8px 16px;
        background: rgba(0,82,255,0.15);
        color: var(--primary);
        text-decoration: none;
        border-radius: 8px;
        font-size: 0.875rem;
        font-weight: 600;
        transition: background 0.2s ease;
        align-self: flex-start;
      }

      .archive-card-link:hover {
        background: rgba(0,82,255,0.3);
      }

      .empty-state {
        text-align: center;
        color: var(--text-secondary);
        padding: 60px 20px;
        font-size: 1rem;
      }

      .footer {
        text-align: center;
        padding: 40px 20px;
        border-top: 1px solid var(--border);
        margin-top: 40px;
        color: var(--text-secondary);
        font-size: 0.8125rem;
      }

      @media (max-width: 600px) {
        .hero h1 { font-size: 2rem; }
        .archive-grid { grid-template-columns: 1fr; }
      }
    </style>
  </head>
  <body>
    <div class="hero">
      <h1>${CHANNEL_DISPLAY}</h1>
      <p class="subtitle">Weekly AI Retooling Digests</p>
    </div>

    <div class="container">
      <div class="archive-grid">
        ${CARDS_HTML:-<div class="empty-state">No digests yet.</div>}
      </div>
    </div>

    <footer class="footer">
      <p>Auto-generated archive &bull; ${CHANNEL_DISPLAY}</p>
    </footer>
  </body>
</html>
ARCHIVE_HTML

# ── Commit and push ──────────────────────────────────────────────────────────

cd "$REPO_DIR"

git config user.email "deploy@claude-skill" 2>/dev/null || true
git config user.name "Claude Skill" 2>/dev/null || true

git add -A
git commit -m "Add ${DATE_SLUG} digest" >/dev/null 2>&1

echo "Pushing to $GH_HOST/$OWNER/$REPO_NAME..." >&2
if ! git push origin main 2>&1; then
  # If no upstream tracking, set it
  if ! git push -u origin main 2>&1; then
    echo "Error: Failed to push to remote" >&2
    exit 4
  fi
fi

# ── Enable GitHub Pages if not already enabled ───────────────────────────────

echo "Ensuring GitHub Pages is enabled..." >&2

# Try POST first (new repo); fall back to PUT (already configured)
if ! GH_HOST="$GH_HOST" gh api "repos/$OWNER/$REPO_NAME/pages" \
    -X POST \
    -f "source[branch]=main" \
    -f "source[path]=/" &>/dev/null 2>&1; then
  GH_HOST="$GH_HOST" gh api "repos/$OWNER/$REPO_NAME/pages" \
    -X PUT \
    -f "source[branch]=main" \
    -f "source[path]=/" &>/dev/null 2>&1 || true
fi

# ── Output result ────────────────────────────────────────────────────────────

REPO_URL="https://$GH_HOST/$OWNER/$REPO_NAME"

echo "" >&2
echo "Deployment complete!" >&2
echo "  Host:    $GH_HOST" >&2
echo "  Repo:    $REPO_URL" >&2
echo "  Week:    $WEEK_URL" >&2
echo "  Archive: $ARCHIVE_URL" >&2
echo "  (Pages may take 1-2 minutes to become available)" >&2

# Print both URLs to stdout: week URL first, archive URL second
echo "$WEEK_URL"
echo "$ARCHIVE_URL"
