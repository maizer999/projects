# Baitouti — بيتوتي

Flutter app for tracking household purchases and the "needs" wishlist, shared
across the household. Backend is PHP + MariaDB behind
`https://mazier.website/api`. Android ships as a normal APK; the web build
ships to `https://app.mazier.website`.

## Web deployment

### Flow

```
                              ┌────────────────────────┐
  git push main   ─────────▶  │  GitHub Actions        │
  (private repo)              │  .github/workflows/    │
                              │  deploy-web.yml        │
                              └──────────┬─────────────┘
                                         │  flutter build web
                                         │  + version.json
                                         ▼
                              ┌────────────────────────┐
                              │  web-build branch      │
                              │  (orphan, force-push)  │
                              └──────────┬─────────────┘
                                         │
                            every 5 min  │  cron + flock
                                         │  baitouti-web-sync.sh
                                         ▼
                              ┌────────────────────────┐
                              │  Oracle VM             │
                              │  /var/www/baitouti     │
                              │  Nginx serves it at    │
                              │  app.mazier.website    │
                              └────────────────────────┘
```

No SSH from your laptop is involved. GitHub Actions does the build; the VM
pulls the result on its own clock.

### Which version is live

```
curl -s https://app.mazier.website/version.json
```

Returns `sha`, `shortSha`, `built` (UTC), `ref`, and the Actions `runId`.
If this doesn't match the commit you just pushed, the 5-minute cron hasn't
fired yet — or the Actions run failed (see below).

### Rolling back

Two options, both without pushing from your machine:

1. **Re-run an older green workflow** — GitHub → Actions → pick a previous
   successful run → **Re-run all jobs**. That republishes its artifact to
   `web-build`, and the VM picks it up within 5 minutes.
2. **Revert the bad commit on `main`** — `git revert <sha> && git push`.
   Actions builds the reverted tree; the site rolls forward to the fixed
   version within ~2 minutes of CI finishing + the cron tick.

### Where to look when something is wrong

| Symptom | Where to look |
|---|---|
| Push didn't trigger a build | GitHub → Actions tab |
| CI failed | Click the failing step; nothing publishes, so the live site stays on the last good version |
| CI passed but the site didn't change | SSH-less: trigger the sync by waiting ≤5 min, or re-run the workflow. On the VM: `tail ~/baitouti-web-sync.log` |
| Site 502 / blank page | On the VM: `sudo tail -f /var/log/nginx/error.log` |
| Clearly stale UI after a push | Hard-reload (Cmd-Shift-R). `index.html`, `flutter_bootstrap.js`, `flutter_service_worker.js`, `version.json`, `manifest.json` are served `Cache-Control: no-store`, so a normal reload is enough |

### First-time server setup

Paste `deploy/server-setup.sh` into **OCI Cloud Shell** after connecting to
`mazier-vm`. The script is idempotent.

Prerequisite: the file `/home/ubuntu/.git-credentials-baitouti` must already
exist on the VM and contain the fine-grained GitHub token with read-only
Contents on `maizer999/baitouti`.

### DNS

At Namecheap, add:

```
Host:  app
Type:  A
Value: 84.13.129.117
TTL:   Automatic
```

### Backend CORS

The browser refuses cross-origin requests from `https://app.mazier.website` to
`https://mazier.website/api` unless the PHP backend sends CORS headers. The
simplest fix is a `location /api/` block on the `mazier.website` Nginx server:

```nginx
location /api/ {
    if ($request_method = OPTIONS) {
        add_header Access-Control-Allow-Origin  "https://app.mazier.website" always;
        add_header Access-Control-Allow-Methods "GET, POST, PUT, DELETE, OPTIONS" always;
        add_header Access-Control-Allow-Headers "Content-Type" always;
        add_header Access-Control-Max-Age       3600 always;
        return 204;
    }
    add_header Access-Control-Allow-Origin "https://app.mazier.website" always;
    # ...existing fastcgi_pass / try_files...
}
```

Or add the equivalent `header()` calls at the top of `backend/index.php`.
Without this, every API call from the web app will fail silently in devtools
with a CORS error.
