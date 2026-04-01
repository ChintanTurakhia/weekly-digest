# Section Taxonomy

These are the **default** categories. Adapt, merge, rename, or create new sections based on the channel's actual content.

## Default Sections

| Section | Description | CSS Class | Icon Entity |
|---------|-------------|-----------|-------------|
| New Skills & Tools Shipped | Commands, skills, bots, or tools shipped or demoed | `skills` | `&#9889;` |
| Open Source & Side Projects | Personal projects, OSS contributions, side builds | `projects` | `&#128640;` |
| Sessions & Events | Live demos, gym sessions, talks, recordings | `sessions` | `&#127891;` |
| Workflow & Productivity | Tips, workflows, tool recs, CI/CD improvements | `workflow` | `&#128736;` |
| Industry & Ecosystem | External news, blog posts, model releases, shared articles | `industry` | `&#127758;` |
| Leaderboard & Community | Usage stats, fun moments, recognition, banter | `leaderboard` | `&#127942;` |
| Hardware Corner | Hardware-related content (only include if present) | `hardware` | `&#128187;` |

## Per-Item Extraction

For each message/thread, extract:

- **Author name** and **initials** (for avatar)
- **Key quote** — a memorable or funny quote from the thread
- **Slack thread link** — direct `<company>.slack.com/archives/...` URL
- **PR/repo/external links** — if mentioned in the message
- **Badge type** — pick the most appropriate: `shipped`, `new`, `hot`, `important`, `oss`, `live`. If none fit, create a contextual badge following the CSS pattern in `html-design-rules.md`.

## Stats Row

Identify 3–5 key stats for the stats row (e.g., "5 New Skills Shipped", "3 Live Sessions", "$4.5k Top LLM Usage"). Pick whatever is genuinely interesting from the content.

## Highlight Banner

Optional. Only include if there's a major announcement, deadline, or event worth calling out prominently (e.g., bounty deadline, company-wide initiative).
