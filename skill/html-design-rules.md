# HTML Design Rules

Reference for card patterns, badges, avatars, and design guidelines when generating digest HTML. Read this alongside `html-template.md` (which has the CSS and HTML skeleton).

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
    <a href="https://company.slack.com/archives/...">Slack Thread</a>
    <a href="https://github.com/...">View PR</a>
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

Need a custom badge? Follow the existing CSS pattern: `rgba` background at 20% opacity + matching solid text color. Add the new class in a `<style>` block in the HTML.

## Author Avatar Variants

Cycle through these gradient classes for visual variety:

| Class      | Gradient                        | Use Pattern           |
|-----------|--------------------------------|-----------------------|
| (default) | Blue → Purple (`--gradient-1`) | 1st, 4th, 7th author |
| `.green`  | Green → Blue (`--gradient-2`)  | 2nd, 5th, 8th author |
| `.fire`   | Pink → Orange (`--gradient-3`) | 3rd, 6th, 9th author |

## Inline Code Styling

When referencing code/commands inline within card text:

```html
<code style="display: inline; background: var(--bg-dark); padding: 2px 6px; border-radius: 4px; font-size: 0.8125rem;">@ClaudeBot</code>
```

## Design Rules

1. **Always include the Google Fonts link** for Inter (weights 400–800)
2. **Stats row**: 3–5 items — pick the most interesting/fun stats from the content
3. **Highlight banner is optional** — only include for major announcements or deadlines
4. **Footer quote** — pick the most memorable/funny quote from the entire week
5. **Use `&mdash;` for em dashes**, `&ndash;` for date ranges, `&bull;` for separators
6. **All links must be real** — only include URLs that appear in the actual Slack messages
7. **Author initials** — first letter of first name + first letter of last name
8. **Card ordering** — within each section, order by significance/impact, not chronology
9. **Full-width cards** (`card full-width`) — use sparingly, mainly for tools tables and rich discussions
10. **Sections are flexible** — adapt to the channel's content rather than forcing all 7 defaults
