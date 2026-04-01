# HTML Template Reference

This document contains the complete HTML/CSS template for generating the weekly retooling digest site. Use this as the structural and styling reference when generating `index.html`.

## Full CSS

Copy this CSS block verbatim into the `<style>` tag. Do not modify the design tokens or class names.

```css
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
  --gradient-3: linear-gradient(135deg, #ff6384 0%, #ff9f40 100%);
}

* {
  margin: 0;
  padding: 0;
  box-sizing: border-box;
}

body {
  font-family: "Inter", -apple-system, BlinkMacSystemFont, sans-serif;
  background: var(--bg-dark);
  color: var(--text-primary);
  line-height: 1.6;
  min-height: 100vh;
}

.back-nav {
  position: fixed;
  top: 20px;
  left: 24px;
  z-index: 100;
}

.back-nav a {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  padding: 8px 14px;
  background: var(--bg-card);
  border: 1px solid var(--border);
  border-radius: 8px;
  color: var(--text-secondary);
  text-decoration: none;
  font-size: 0.875rem;
  font-weight: 500;
  transition: all 0.2s ease;
  box-shadow: 0 1px 4px rgba(0, 0, 0, 0.06);
}

.back-nav a:hover {
  color: var(--primary);
  border-color: var(--primary);
  background: var(--bg-card-hover);
}

.hero {
  background: linear-gradient(
    180deg,
    rgba(0, 82, 255, 0.15) 0%,
    transparent 100%
  );
  padding: 80px 20px 60px;
  text-align: center;
  position: relative;
  overflow: hidden;
}

.hero::before {
  content: "";
  position: absolute;
  top: 0;
  left: 50%;
  transform: translateX(-50%);
  width: 600px;
  height: 600px;
  background: radial-gradient(
    circle,
    rgba(0, 82, 255, 0.12) 0%,
    transparent 70%
  );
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

.hero .date {
  display: inline-block;
  margin-top: 20px;
  padding: 8px 16px;
  background: var(--bg-card);
  border-radius: 20px;
  font-size: 0.875rem;
  color: var(--text-secondary);
  border: 1px solid var(--border);
}

.container {
  max-width: 1200px;
  margin: 0 auto;
  padding: 40px 20px;
}

.section {
  margin-bottom: 60px;
}

.section-header {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-bottom: 24px;
}

.section-icon {
  width: 40px;
  height: 40px;
  border-radius: 10px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 1.25rem;
}

.section-icon.skills {
  background: rgba(5, 196, 107, 0.2);
}
.section-icon.projects {
  background: rgba(138, 43, 226, 0.2);
}
.section-icon.sessions {
  background: rgba(255, 99, 132, 0.2);
}
.section-icon.workflow {
  background: rgba(255, 165, 0, 0.2);
}
.section-icon.industry {
  background: rgba(0, 82, 255, 0.2);
}
.section-icon.leaderboard {
  background: rgba(255, 215, 0, 0.2);
}
.section-icon.hardware {
  background: rgba(0, 200, 200, 0.2);
}

.section h2 {
  font-size: 1.5rem;
  font-weight: 700;
}

.cards {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(350px, 1fr));
  gap: 20px;
}

.card {
  background: var(--bg-card);
  border: 1px solid var(--border);
  border-radius: 16px;
  padding: 24px;
  transition: all 0.3s ease;
}

.card:hover {
  background: var(--bg-card-hover);
  transform: translateY(-4px);
  box-shadow: 0 20px 40px rgba(0, 0, 0, 0.3);
}

.card h3 {
  font-size: 1.125rem;
  font-weight: 600;
  margin-bottom: 12px;
  display: flex;
  align-items: center;
  gap: 8px;
}

.card p {
  color: var(--text-secondary);
  font-size: 0.9375rem;
  margin-bottom: 16px;
}

.card ul {
  color: var(--text-secondary);
  font-size: 0.9375rem;
  margin-bottom: 16px;
  padding-left: 20px;
}

.card ul li {
  margin-bottom: 6px;
}

.card .links {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
}

.card .links a {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  padding: 6px 12px;
  background: rgba(0, 82, 255, 0.1);
  color: var(--primary);
  text-decoration: none;
  border-radius: 6px;
  font-size: 0.8125rem;
  font-weight: 500;
  transition: all 0.2s ease;
}

.card .links a:hover {
  background: rgba(0, 82, 255, 0.2);
}

.badge {
  display: inline-block;
  padding: 4px 10px;
  border-radius: 12px;
  font-size: 0.75rem;
  font-weight: 600;
  text-transform: uppercase;
  letter-spacing: 0.5px;
  margin-bottom: 12px;
}

.badge.new {
  background: rgba(5, 196, 107, 0.2);
  color: #05c46b;
}
.badge.hot {
  background: rgba(255, 99, 132, 0.2);
  color: #ff6384;
}
.badge.important {
  background: rgba(255, 165, 0, 0.2);
  color: #ffa500;
}
.badge.shipped {
  background: rgba(0, 82, 255, 0.2);
  color: #5b8def;
}
.badge.oss {
  background: rgba(138, 43, 226, 0.2);
  color: #b07cd8;
}
.badge.live {
  background: rgba(255, 215, 0, 0.2);
  color: #ffd700;
}

.author {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 12px;
}

.author-avatar {
  width: 28px;
  height: 28px;
  border-radius: 50%;
  background: var(--gradient-1);
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 0.7rem;
  font-weight: 600;
  flex-shrink: 0;
}

.author-avatar.green {
  background: var(--gradient-2);
}
.author-avatar.fire {
  background: var(--gradient-3);
}

.author-name {
  font-size: 0.875rem;
  color: var(--text-secondary);
}

.quote {
  border-left: 3px solid var(--primary);
  padding-left: 16px;
  margin: 16px 0;
  font-style: italic;
  color: var(--text-secondary);
  font-size: 0.9375rem;
}

.quote .attribution {
  color: var(--text-primary);
  font-style: normal;
  font-weight: 500;
  margin-top: 8px;
  font-size: 0.8125rem;
}

.tip-card {
  background: linear-gradient(
    135deg,
    rgba(0, 82, 255, 0.06) 0%,
    rgba(138, 43, 226, 0.06) 100%
  );
  border: 1px solid rgba(0, 82, 255, 0.2);
}

.tip-card code {
  display: block;
  background: var(--bg-dark);
  padding: 12px 16px;
  border-radius: 8px;
  font-family: "Monaco", "Menlo", monospace;
  font-size: 0.875rem;
  margin: 12px 0;
  overflow-x: auto;
  color: var(--accent);
}

.stats-row {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: 16px;
  margin-bottom: 40px;
}

.stat-card {
  background: var(--bg-card);
  border: 1px solid var(--border);
  border-radius: 12px;
  padding: 20px;
  text-align: center;
}

.stat-value {
  font-size: 2rem;
  font-weight: 800;
  background: var(--gradient-2);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
}

.stat-label {
  font-size: 0.875rem;
  color: var(--text-secondary);
  margin-top: 4px;
}

.highlight-banner {
  background: linear-gradient(
    135deg,
    rgba(0, 82, 255, 0.15) 0%,
    rgba(138, 43, 226, 0.15) 100%
  );
  border: 1px solid rgba(0, 82, 255, 0.3);
  border-radius: 16px;
  padding: 32px;
  margin-bottom: 40px;
  text-align: center;
}

.highlight-banner h3 {
  font-size: 1.25rem;
  font-weight: 700;
  margin-bottom: 8px;
}

.highlight-banner p {
  color: var(--text-secondary);
  font-size: 0.9375rem;
}

.highlight-banner .links {
  display: flex;
  justify-content: center;
  gap: 12px;
  margin-top: 16px;
}

.highlight-banner .links a {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  padding: 8px 16px;
  background: rgba(0, 82, 255, 0.2);
  color: var(--primary);
  text-decoration: none;
  border-radius: 8px;
  font-size: 0.875rem;
  font-weight: 500;
  transition: all 0.2s ease;
}

.highlight-banner .links a:hover {
  background: rgba(0, 82, 255, 0.35);
}

.tools-table {
  width: 100%;
  border-collapse: collapse;
  margin-top: 12px;
}

.tools-table th,
.tools-table td {
  text-align: left;
  padding: 10px 14px;
  border-bottom: 1px solid var(--border);
  font-size: 0.875rem;
}

.tools-table th {
  color: var(--text-secondary);
  font-weight: 600;
  font-size: 0.75rem;
  text-transform: uppercase;
  letter-spacing: 0.5px;
}

.tools-table td {
  color: var(--text-secondary);
}

.tools-table td a {
  color: var(--primary);
  text-decoration: none;
}

.tools-table td a:hover {
  text-decoration: underline;
}

.tools-table tr:last-child td {
  border-bottom: none;
}

.card.full-width {
  grid-column: 1 / -1;
}

.footer {
  text-align: center;
  padding: 40px 20px;
  border-top: 1px solid var(--border);
  margin-top: 40px;
}

.footer .quote {
  border: none;
  text-align: center;
  padding: 0;
  font-size: 1.25rem;
}

.footer .meta {
  color: var(--text-secondary);
  font-size: 0.8125rem;
  margin-top: 16px;
}

@media (max-width: 768px) {
  .hero h1 {
    font-size: 2rem;
  }

  .cards {
    grid-template-columns: 1fr;
  }

  .stats-row {
    grid-template-columns: repeat(2, 1fr);
  }

  .highlight-banner .links {
    flex-direction: column;
    align-items: center;
  }
}
```

## HTML Skeleton

```html
<!DOCTYPE html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>#{{CHANNEL}} Highlights | {{DATE_SLUG}}</title>
    <link
      href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap"
      rel="stylesheet"
    />
    <style>
      /* PASTE FULL CSS FROM ABOVE */
    </style>
  </head>
  <body>
    <!-- BACK NAV -->
    <nav class="back-nav">
      <a href="../">&#8592; All Weeks</a>
    </nav>

    <!-- HERO SECTION -->
    <div class="hero">
      <h1>#{{CHANNEL}}</h1>
      <p class="subtitle">
        Weekly highlights from the team pushing the boundaries of AI-powered
        development
      </p>
      <span class="date">{{DISPLAY_DATE_RANGE}}</span>
    </div>

    <div class="container">
      <!-- STATS ROW (always 4 stats) -->
      <div class="stats-row">
        <div class="stat-card">
          <div class="stat-value">{{STAT_1_VALUE}}</div>
          <div class="stat-label">{{STAT_1_LABEL}}</div>
        </div>
        <!-- ... repeat for 4 stats -->
      </div>

      <!-- OPTIONAL: HIGHLIGHT BANNER -->
      <div class="highlight-banner">
        <h3>{{BANNER_TITLE}}</h3>
        <p>{{BANNER_DESCRIPTION}}</p>
        <div class="links">
          <a href="{{URL}}">{{LINK_TEXT}}</a>
        </div>
      </div>

      <!-- SECTIONS (repeat for each category with content) -->
      <section class="section">
        <div class="section-header">
          <div class="section-icon {{SECTION_CLASS}}">{{SECTION_EMOJI}}</div>
          <h2>{{SECTION_TITLE}}</h2>
        </div>
        <div class="cards">
          <!-- CARD (repeat for each item) -->
        </div>
      </section>
    </div>

    <!-- FOOTER -->
    <footer class="footer">
      <div class="quote">
        "{{CLOSING_QUOTE}}"
        <div class="attribution">&mdash; {{QUOTE_AUTHOR}}</div>
      </div>
      <p class="meta">
        Compiled from #{{CHANNEL}} &bull; {{DISPLAY_DATE_RANGE}}
      </p>
    </footer>
  </body>
</html>
```

## Section Icon & Class Reference

| Section                    | CSS Class      | HTML Entity (Emoji) | Description           |
|---------------------------|---------------|--------------------|-----------------------|
| New Skills & Tools Shipped | `skills`      | `&#9889;`          | Lightning bolt        |
| Open Source & Side Projects| `projects`    | `&#128640;`        | Rocket                |
| Sessions & Events          | `sessions`    | `&#127891;`        | Graduation cap        |
| Workflow & Productivity    | `workflow`    | `&#128736;`        | Wrench/hammer         |
| Industry & Ecosystem       | `industry`    | `&#127758;`        | Globe                 |
| Leaderboard & Community    | `leaderboard` | `&#127942;`        | Trophy                |
| Hardware Corner            | `hardware`    | `&#128187;`        | Computer/laptop       |

## Card Patterns

### Standard Card

```html
<div class="card">
  <span class="badge shipped">Shipped</span>
  <div class="author">
    <div class="author-avatar">RC</div>
    <span class="author-name">Rafael Camara</span>
  </div>
  <h3>/create-figma &mdash; PRD to Figma in Slack</h3>
  <p>Description of the tool or project...</p>
  <div class="quote">
    "A memorable quote from the thread."
    <div class="attribution">&mdash; Author Name</div>
  </div>
  <div class="links">
    <a href="https://coinbase.slack.com/archives/...">Slack Thread</a>
    <a href="https://github.cbhq.net/...">View PR</a>
  </div>
</div>
```

### Tip Card (Full Width, Gradient Background)

Use for notable workflow discussions or hot takes.

```html
<div class="card tip-card full-width">
  <span class="badge hot">Hot Take</span>
  <h3>Discussion Title</h3>
  <p>Rich description of the discussion...</p>
  <div class="quote">
    "The memorable quote."
    <div class="attribution">&mdash; Author Name</div>
  </div>
  <div class="links">
    <a href="...">Slack Thread</a>
  </div>
</div>
```

### Full-Width Tools Table Card

Use for "Tools & Resources Shared This Week" or similar lists.

```html
<div class="card full-width">
  <h3>Tools & Resources Shared This Week</h3>
  <table class="tools-table">
    <thead>
      <tr>
        <th>Tool</th>
        <th>Shared By</th>
        <th>What It Does</th>
      </tr>
    </thead>
    <tbody>
      <tr>
        <td><a href="https://...">Tool Name</a></td>
        <td>Person Name</td>
        <td>Brief description of what the tool does</td>
      </tr>
    </tbody>
  </table>
</div>
```

### Card with Bullet List

```html
<div class="card">
  <h3>Title</h3>
  <p>Intro text:</p>
  <ul>
    <li><strong>Item 1</strong> &mdash; Description</li>
    <li><strong>Item 2</strong> &mdash; Description</li>
  </ul>
  <div class="links">
    <a href="...">Slack Thread</a>
  </div>
</div>
```

## Badge Types

| Class       | Color     | Use For                                    |
|------------|-----------|-------------------------------------------|
| `.new`     | Green     | New tools, upcoming events, WIP items      |
| `.hot`     | Pink/Red  | Hot takes, #1 rankings, trending topics    |
| `.important`| Orange   | Must-read articles, critical announcements |
| `.shipped` | Blue      | Shipped skills, tools, PRs                 |
| `.oss`     | Purple    | Open source projects and contributions     |
| `.live`    | Gold      | Live sessions, events, recordings          |

## Author Avatar Variants

Cycle through these gradient classes for visual variety:

| Class      | Gradient                        | Use Pattern           |
|-----------|--------------------------------|-----------------------|
| (default) | Blue -> Purple (`--gradient-1`) | 1st, 4th, 7th author |
| `.green`  | Green -> Blue (`--gradient-2`)  | 2nd, 5th, 8th author |
| `.fire`   | Pink -> Orange (`--gradient-3`) | 3rd, 6th, 9th author |

## Inline Code Styling

When referencing code/commands inline within card text, use this pattern:

```html
<code style="display: inline; background: var(--bg-dark); padding: 2px 6px; border-radius: 4px; font-size: 0.8125rem;">@ClaudeBot</code>
```

## Design Rules

1. **Always include the Google Fonts link** for Inter (weights 400-800)
2. **Stats row always has exactly 4 items** - pick the most interesting/fun stats
3. **Highlight banner is optional** - only include if there's a major announcement or deadline
4. **Hardware Corner section is optional** - only include if hardware was discussed
5. **Footer quote** - pick the most memorable/funny quote from the entire week
6. **Use `&mdash;` for em dashes**, `&ndash;` for date ranges, `&bull;` for separators
7. **All links must be real** - only include URLs that appear in the actual Slack messages
8. **Author initials** - use first letter of first name + first letter of last name
9. **Card ordering** - within each section, order by significance/impact, not chronology
10. **Full-width cards** (`card full-width`) - use sparingly, mainly for tools tables and rich discussions

---

## Archive Landing Page

The **root `index.html`** of each channel's repo is an archive landing page listing all weekly digests. It is **auto-generated by the deploy script** — you do not need to write it manually. This section documents its structure for reference.

### Archive Page Template

```html
<!DOCTYPE html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>#{{CHANNEL}} — Weekly Digest Archive</title>
    <!-- digest-archive -->
    <link
      href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap"
      rel="stylesheet"
    />
    <style>
      /* Same CSS variables as weekly digest */
      :root {
        --primary: #0052ff;
        --accent: #05c46b;
        --bg-dark: #f5f6fa;
        --bg-card: #ffffff;
        --bg-card-hover: #eef1f8;
        --text-primary: #0d0f14;
        --text-secondary: #5a6070;
        --border: #dde1ec;
        --gradient-1: linear-gradient(135deg, #0052ff 0%, #8a2be2 100%);
      }
      /* ... archive-specific CSS ... */
    </style>
  </head>
  <body>
    <!-- HERO: channel name only, no date pill -->
    <div class="hero">
      <h1>#{{CHANNEL}}</h1>
      <p class="subtitle">Weekly AI Retooling Digests</p>
    </div>

    <div class="container">
      <!-- CARD GRID: one card per week, newest first -->
      <div class="archive-grid">
        <div class="archive-card">
          <div class="archive-card-date">Feb 14 &ndash; 22</div>
          <a href="./feb14-22/" class="archive-card-link">View Digest &rarr;</a>
        </div>
        <!-- ... repeat for each week ... -->
      </div>
    </div>

    <footer class="footer">
      <p>Auto-generated archive &bull; #{{CHANNEL}}</p>
    </footer>
  </body>
</html>
```

### Archive Page Design Rules

1. **`<!-- digest-archive -->` comment is required** — the deploy script uses it to detect whether a root `index.html` is an archive page vs. a legacy week digest
2. **Hero has no date pill** — the archive index is timeless; individual week cards carry the date
3. **Cards sorted newest first** — the deploy script sorts dated subdirs in reverse chronological order
4. **Date label format**: `"Feb 14 – 22"` for same-month ranges; `"Jan 28 – Feb 4"` for cross-month ranges
5. **Card link target**: relative path to the subfolder (e.g., `./feb14-22/`)
6. **Light theme matches weekly digest** — uses the same light CSS variables (`--bg-dark: #f5f6fa`, `--bg-card: #ffffff`, etc.)
