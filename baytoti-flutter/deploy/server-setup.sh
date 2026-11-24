#!/usr/bin/env bash
# ──────────────────────────────────────────────────────────────────────────────
# Baitouti web — Oracle Cloud VM setup.
# Paste into OCI Cloud Shell AFTER connecting to mazier-vm (user `ubuntu`).
# Idempotent: safe to re-run.
#
# What it does
#   1. Clones web-build branch of maizer999/baitouti -> /var/www/baitouti.
#   2. Installs /home/ubuntu/bin/baitouti-web-sync.sh (pull on commit change).
#   3. Adds a cron entry every 5 minutes (flock-guarded), preserves old entries.
#   4. Writes Nginx server block for app.mazier.website and reloads nginx.
#   5. Opens ports 80/443 at the iptables level (Oracle Ubuntu blocks by default).
#   6. Runs certbot for app.mazier.website only if DNS already resolves here.
#   7. Prints a final checklist.
#
# Reads token from /home/ubuntu/.git-credentials-baitouti (never prints it).
# ──────────────────────────────────────────────────────────────────────────────

set -Eeuo pipefail

REPO_URL="https://maizer999@github.com/maizer999/baitouti.git"
BRANCH="web-build"
WEB_ROOT="/var/www/baitouti"
CRED_FILE="/home/ubuntu/.git-credentials-baitouti"
BIN_DIR="/home/ubuntu/bin"
SYNC_SCRIPT="${BIN_DIR}/baitouti-web-sync.sh"
SYNC_LOG="/home/ubuntu/baitouti-web-sync.log"
DOMAIN="app.mazier.website"
EXPECTED_IP="84.13.129.117"
LETSENCRYPT_EMAIL="maizer99@gmail.com"
NGINX_SITE="/etc/nginx/sites-available/${DOMAIN}"
NGINX_LINK="/etc/nginx/sites-enabled/${DOMAIN}"

log()  { printf '\n\033[1;36m==> %s\033[0m\n' "$*"; }
warn() { printf '\n\033[1;33m!! %s\033[0m\n' "$*" >&2; }
err()  { printf '\n\033[1;31mXX %s\033[0m\n' "$*" >&2; }

# ─── Preflight ────────────────────────────────────────────────────────────────
if [[ $(id -un) != "ubuntu" ]]; then
  err "Run as user 'ubuntu' (current: $(id -un))."
  exit 1
fi
if [[ ! -s "$CRED_FILE" ]]; then
  err "Missing credential file: $CRED_FILE"
  err "Expected format: https://<username>:<fine-grained-token>@github.com"
  exit 1
fi

# ─── Packages ─────────────────────────────────────────────────────────────────
log "Installing packages (git, nginx, certbot, iptables-persistent, cron)"
sudo apt-get update -y
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y \
  git nginx certbot python3-certbot-nginx iptables-persistent util-linux cron

# ─── Git credential helper (user-scoped, 600 perms) ───────────────────────────
log "Wiring git credential helper"
chmod 600 "$CRED_FILE"
git config --global credential.helper "store --file=${CRED_FILE}"

# ─── Clone or fast-forward web root ───────────────────────────────────────────
if [[ -d "${WEB_ROOT}/.git" ]]; then
  log "Web root already a repo — fetching ${BRANCH}"
  git -C "$WEB_ROOT" fetch --depth 1 origin "$BRANCH"
  git -C "$WEB_ROOT" reset --hard "origin/${BRANCH}"
else
  log "Cloning ${BRANCH} into ${WEB_ROOT}"
  sudo mkdir -p "$WEB_ROOT"
  sudo chown ubuntu:ubuntu "$WEB_ROOT"
  git clone --depth 1 --single-branch --branch "$BRANCH" "$REPO_URL" "$WEB_ROOT"
fi

# Ubuntu owns for pulls; www-data reads via group.
log "Fixing ownership and perms on ${WEB_ROOT}"
sudo chown -R ubuntu:www-data "$WEB_ROOT"
sudo find "$WEB_ROOT" -type d -exec chmod 755 {} \;
sudo find "$WEB_ROOT" -type f -exec chmod 644 {} \;

# ─── Sync script ──────────────────────────────────────────────────────────────
log "Installing sync script at ${SYNC_SCRIPT}"
mkdir -p "$BIN_DIR"
cat > "$SYNC_SCRIPT" <<'SYNC_EOF'
#!/usr/bin/env bash
set -Eeuo pipefail
REPO_DIR="/var/www/baitouti"
LOG="/home/ubuntu/baitouti-web-sync.log"
BRANCH="web-build"

cd "$REPO_DIR"
BEFORE=$(git rev-parse HEAD 2>/dev/null || echo none)
git fetch --quiet --depth 1 origin "$BRANCH"
git reset --hard --quiet "origin/${BRANCH}"
AFTER=$(git rev-parse HEAD)

if [[ "$BEFORE" != "$AFTER" ]]; then
  sudo chown -R ubuntu:www-data "$REPO_DIR"
  printf '[%s] %s -> %s\n' "$(date -u +%FT%TZ)" "$BEFORE" "$AFTER" >> "$LOG"
fi
SYNC_EOF
chmod +x "$SYNC_SCRIPT"
touch "$SYNC_LOG"

# ─── Allow www-data chown by ubuntu (passwordless) ────────────────────────────
SUDOERS_FILE="/etc/sudoers.d/baitouti-web-sync"
if [[ ! -f "$SUDOERS_FILE" ]]; then
  log "Granting ubuntu passwordless 'chown www-data' on ${WEB_ROOT}"
  echo "ubuntu ALL=(root) NOPASSWD: /bin/chown -R ubuntu\\:www-data ${WEB_ROOT}" \
    | sudo tee "$SUDOERS_FILE" >/dev/null
  sudo chmod 440 "$SUDOERS_FILE"
  sudo visudo -c -f "$SUDOERS_FILE"
fi

# ─── Cron: every 5 minutes, flock-guarded. Preserve any pre-existing entries. ─
log "Ensuring cron entry (keeps your existing 'baitouti-sync' line untouched)"
CRON_LINE="*/5 * * * * flock -n /tmp/baitouti-web-sync.lock ${SYNC_SCRIPT} >> ${SYNC_LOG} 2>&1"
CRON_NOW="$(crontab -l 2>/dev/null || true)"
if ! grep -Fq "baitouti-web-sync.sh" <<<"$CRON_NOW"; then
  {
    [[ -n "$CRON_NOW" ]] && printf '%s\n' "$CRON_NOW"
    printf '%s\n' "$CRON_LINE"
  } | crontab -
  log "Cron entry added."
else
  log "Cron entry already present."
fi

# ─── Nginx site ───────────────────────────────────────────────────────────────
log "Writing Nginx server block ${NGINX_SITE}"
sudo tee "$NGINX_SITE" >/dev/null <<'NGINX_EOF'
server {
    listen 80;
    listen [::]:80;
    server_name app.mazier.website;

    root /var/www/baitouti;
    index index.html;

    # Compression
    gzip on;
    gzip_vary on;
    gzip_min_length 1024;
    gzip_proxied any;
    gzip_types
        text/plain text/css text/javascript
        application/javascript application/json application/wasm
        image/svg+xml;

    # Long cache for Flutter's hashed assets
    location ~* \.(?:js|css|png|jpg|jpeg|gif|svg|webp|ico|woff2?|ttf|otf|wasm)$ {
        expires 365d;
        add_header Cache-Control "public, max-age=31536000, immutable";
        try_files $uri =404;
    }

    # Never cache bootstrap / version / manifest / SW
    location = /index.html                 { add_header Cache-Control "no-store"; try_files $uri =404; }
    location = /flutter_bootstrap.js       { add_header Cache-Control "no-store"; try_files $uri =404; }
    location = /flutter_service_worker.js  { add_header Cache-Control "no-store"; try_files $uri =404; }
    location = /version.json               { add_header Cache-Control "no-store"; try_files $uri =404; }
    location = /manifest.json              { add_header Cache-Control "no-store"; try_files $uri =404; }

    # SPA fallback
    location / {
        try_files $uri $uri/ /index.html;
    }
}
NGINX_EOF

sudo ln -sfn "$NGINX_SITE" "$NGINX_LINK"
log "Testing & reloading nginx"
sudo nginx -t
sudo systemctl reload nginx

# ─── iptables (Oracle Ubuntu blocks 80/443 at the OS firewall by default) ─────
log "Opening ports 80 and 443 in iptables (if not already open)"
open_port() {
  local port="$1"
  if sudo iptables -C INPUT -p tcp --dport "$port" -j ACCEPT 2>/dev/null; then
    return 0
  fi
  # Insert just before the final REJECT rule Oracle installs at the end.
  local reject_line
  reject_line="$(sudo iptables -L INPUT --line-numbers -n | awk '/REJECT/ {print $1; exit}' || true)"
  if [[ -n "$reject_line" ]]; then
    sudo iptables -I INPUT "$reject_line" -p tcp --dport "$port" -j ACCEPT
  else
    sudo iptables -A INPUT -p tcp --dport "$port" -j ACCEPT
  fi
}
open_port 80
open_port 443
sudo netfilter-persistent save

# ─── TLS: only if DNS already points to this box ──────────────────────────────
log "Checking DNS: ${DOMAIN} should resolve to ${EXPECTED_IP}"
RESOLVED="$(getent hosts "$DOMAIN" | awk '{print $1}' | head -n1 || true)"
if [[ "$RESOLVED" == "$EXPECTED_IP" ]]; then
  log "DNS OK — requesting certificate"
  sudo certbot --nginx \
    -d "$DOMAIN" \
    --non-interactive --agree-tos --redirect \
    -m "$LETSENCRYPT_EMAIL"
else
  warn "DNS for ${DOMAIN} resolves to '${RESOLVED:-nothing}' (expected ${EXPECTED_IP})."
  warn "Add this A record at Namecheap, then re-run this script:"
  warn "    Host: app   Type: A   Value: ${EXPECTED_IP}   TTL: Automatic"
fi

# ─── Final checklist ──────────────────────────────────────────────────────────
printf '\n\033[1;32m== Done. Checklist ==\033[0m\n'
cat <<EOC
1. DNS record: Host 'app', Type A, Value ${EXPECTED_IP} at Namecheap.
   Propagation is usually 5–30 minutes. Re-run this script to get HTTPS if it
   was skipped above.

2. Smoke tests:
     curl -I  http://${DOMAIN}/
     curl -s  http://${DOMAIN}/version.json | head
     open https://${DOMAIN}/   # once TLS is active

3. Watch the sync:
     tail -f ${SYNC_LOG}
     crontab -l | grep baitouti

4. Troubleshoot:
     sudo tail -f /var/log/nginx/error.log
     https://github.com/maizer999/baitouti/actions

5. Rollback:
     On GitHub → Actions → re-run the last green workflow run; the new
     'web-build' commit will reach the VM within 5 minutes.
EOC
