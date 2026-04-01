# Glean Search Strategy

Run 3 searches **in parallel** using `mcp__glean-hosted__search`, then deduplicate results by Slack message URL or timestamp.

## Search 1 — Broad catch-all

```json
{
  "query": "*",
  "app": "slack",
  "channel": "<channel>",
  "after": "<iso-start-date>",
  "before": "<iso-end-date>",
  "exhaustive": true
}
```

This is the only search that should use `"exhaustive": true`. On high-volume channels, exhaustive mode can timeout — if it does, retry without it.

## Search 2 — Topic-specific (adapt to channel)

```json
{
  "query": "<topic keywords>",
  "app": "slack",
  "channel": "<channel>",
  "after": "<iso-start-date>",
  "before": "<iso-end-date>"
}
```

**Default keywords** (AI/developer channels): `"demo skill agent tool"`

For other channels, replace with terms relevant to the channel's main topics. Examples:
- Design channel: `"figma prototype component review"`
- Sales channel: `"deal pipeline demo close"`
- Ops channel: `"incident deploy rollback alert"`

## Search 3 — Events/community (adapt to channel)

```json
{
  "query": "<event keywords>",
  "app": "slack",
  "channel": "<channel>",
  "after": "<iso-start-date>",
  "before": "<iso-end-date>"
}
```

**Default keywords** (AI/developer channels): `"AI gym bounty PR review sessions"`

For other channels, replace with community/event terms. Examples:
- Design channel: `"critique session design review workshop"`
- Sales channel: `"training enablement QBR kickoff"`
- Ops channel: `"postmortem retro runbook oncall"`

## Deduplication

Deduplicate across all 3 searches by Slack message URL (the `archives/...` URL). Messages appearing in multiple searches should only be counted once.
