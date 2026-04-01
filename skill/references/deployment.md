# Deployment

## Deploy Script

Run with `GH_HOST` set to the resolved host:

```bash
GH_HOST=<gh_host> ~/.claude/skills/weekly-digest/scripts/deploy-to-pages.sh \
  "<gh-owner>" "<repo-slug>" "<date-slug>" \
  "~/<repo-slug>/<date-slug>/index.html" \
  "<gh-pages-url-base>"
```

The script handles: repo creation (if needed), cloning, legacy migration, copying the digest into a dated subfolder, regenerating the archive landing page, committing, pushing, and enabling GitHub Pages.

## URL Schemes

- **github.com**: `https://<owner>.github.io/<repo>/<date-slug>/`
- **Enterprise**: `https://pages.<gh_host>/<owner>/<repo>/<date-slug>/`

The `gh_pages_url_base` setting in `.local.md` overrides auto-detection.

## Privacy Warning

If `gh_host` is `github.com`, display this warning before deploying and pause for confirmation:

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

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Pages not loading | Wait 1-2 min. Check repo Settings → Pages → Source: `main` / root |
| `gh` auth failure | Run `GH_HOST=<host> gh auth login` |
| Repo creation failed | Check permissions — personal account or org admin needed |
| Push failed | May be a branch name mismatch; the script defaults to `main` |
