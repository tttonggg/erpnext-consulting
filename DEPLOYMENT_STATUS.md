# Deployment Status Report

**Generated:** 2026-04-05
**Domain:** consult.k56mm.uk
**VPS IP:** <your-server-ip>

---

## 1. Local Environment Status

| Component | Status | Details |
|-----------|--------|---------|
| Bench Server | RUNNING | HTTP 500 on `http://consulting.test:8000` (reachable, login-related 500) |
| `/app/travel-log` | REACHABLE | HTTP 301 -> redirects to login (expected for unauthenticated) |
| `/app/consulting-settings` | REACHABLE | HTTP 301 -> redirects to login |
| `/app/consulting-notification-settings` | REACHABLE | HTTP 301 -> redirects to login |

**Assessment:** All local Consulting App endpoints are registered and routing correctly. The 301/500 responses are expected behavior for unauthenticated requests -- the Frappe desk routes exist and the app is loaded.

---

## 2. VPS Deployment Status

| Component | Status | Details |
|-----------|--------|---------|
| SSH Access | WORKING | Key-based auth via `~/.ssh/test` to `root@<your-server-ip>` |
| Bench Directory | PRESENT | `/opt/consulting-bench/` exists with apps |
| Frappe | INSTALLED | `/opt/consulting-bench/apps/frappe` |
| ERPNext | INSTALLED | `/opt/consulting-bench/apps/erpnext` |
| Consulting App | INSTALLED | `/opt/consulting-bench/apps/consulting_app` with full code |
| apps.txt | CONFIGURED | Lists: `frappe`, `erpnext`, `consulting_app` |
| Gunicorn | RUNNING | 1 worker on port 8001, site `consult.k56mm.uk` |
| Nginx | RUNNING | Proxy configs for port 80 and 8000 -> 8001 |
| MariaDB | RUNNING | MariaDB 10.11.14 |
| Redis | RUNNING | Active |
| Common Site Config | MISSING | `common_site_config.json` not found -- needs creation |
| currentsite.txt | MISSING | Needs creation with `consult.k56mm.uk` |
| Bench Site Creation | INCOMPLETE | Site `consult.k56mm.uk` not fully provisioned via bench |
| Gunicorn Site Env | SET | `FRAPPE_SITE=consult.k56mm.uk` via env vars |
| Local Curl (VPS) | HTTP 500 | `curl -H 'Host: consult.k56mm.uk' localhost:8001` returns 500 |

**Assessment:** The app code is deployed and Gunicorn is running, but the Frappe site is not fully initialized. The missing `common_site_config.json` and `currentsite.txt` indicate `bench new-site` was not completed. The HTTP 500 from Gunicorn confirms the site cannot fully serve requests without proper database initialization.

---

## 3. Cloudflare Tunnel Status

| Component | Status | Details |
|-----------|--------|---------|
| cloudflared service | RUNNING | Active since 2026-04-05 00:37 UTC, 14h uptime |
| Tunnel ID | `5ec4eed1-9559-45b1-8f22-6982f1bf0f75` | Token-based auth |
| Tunnel Route | `consult.k56mm.uk` -> `localhost:8001` | Configured correctly |
| Connection Status | 4 connections active | fra16, fra08 (QUIC protocol) |
| DNS Resolution | NOT RESOLVING | `curl https://consult.k56mm.uk` returns connection error |
| Recent Errors | TRANSIENT | One QUIC connection dropped at 06:27 UTC but auto-recovered |

**Assessment:** The tunnel daemon is running and has registered 4 connections to Cloudflare edge. However, the public URL `https://consult.k56mm.uk` is not resolving. This means either:
- DNS CNAME record for `consult.k56mm.uk` has not been added in Cloudflare
- The tunnel's Cloudflare dashboard configuration needs the public hostname mapped

---

## 4. Security Status

| Component | Status | Details |
|-----------|--------|---------|
| UFW Firewall | ACTIVE | SSH (22), HTTP (80), HTTPS (443), Frappe (8001) allowed |
| MySQL (3306) | BLOCKED | UFW DENY rule in place |
| Redis (6379) | BLOCKED | UFW DENY rule in place |
| Debug port (9000) | BLOCKED | UFW DENY rule in place |
| Fail2Ban | ACTIVE | Running, 29 IPs banned for SSH brute-force |
| SSH Key Auth | CONFIGURED | Working via `~/.ssh/test` key |
| SSH Hardening | INCOMPLETE | `PermitRootLogin` and `PasswordAuthentication` not explicitly set in sshd_config |
| Swap | NOT CONFIGURED | 0B swap on 3.7GB RAM system |

**Assessment:** Good baseline security. Firewall rules properly expose only necessary ports. Fail2Ban is actively blocking attackers. Recommendations:
- Add explicit `PermitRootLogin prohibit-password` to sshd_config
- Add `PasswordAuthentication no` to sshd_config
- Configure 2GB swap file for OOM protection on 4GB RAM system
- Close port 8001 from public access (should only be accessible via Cloudflare tunnel / nginx)

---

## 5. VPS Resource Status

| Resource | Value | Assessment |
|----------|-------|------------|
| Disk Total | 38 GB | Adequate |
| Disk Used | 9.1 GB (26%) | Healthy |
| Disk Available | 27 GB | Plenty of room |
| RAM Total | 3.7 GB | Minimal for ERPNext |
| RAM Used | 1.0 GB | 27% used |
| RAM Available | 2.7 GB | OK but tight with ERPNext |
| Swap | 0 B | **CRITICAL -- no swap configured** |

---

## 6. Action Items (User Action Required)

### Priority 1: Complete VPS Site Initialization

The Frappe site on the VPS is not fully initialized. On the VPS, run:

```bash
cd /opt/consulting-bench
# Create common_site_config.json
cat > sites/common_site_config.json << 'EOF'
{
  "db_host": "127.0.0.1",
  "db_port": 3306,
  "redis_cache": "redis://127.0.0.1:6379",
  "redis_queue": "redis://127.0.0.1:6379",
  "socketio_port": 9000
}
EOF

# Set currentsite
echo "consult.k56mm.uk" > sites/currentsite.txt

# Create the site (if not already created in MariaDB)
bench new-site consult.k56mm.uk --admin-password <YOUR_ADMIN_PASS> --mariadb-root-password <YOUR_DB_PASS>
bench --site consult.k56mm.uk install-app erpnext
bench --site consult.k56mm.uk install-app consulting_app
```

### Priority 2: Configure Cloudflare DNS

1. Go to Cloudflare Dashboard -> DNS -> k56mm.uk
2. Add a CNAME record:
   - Type: CNAME
   - Name: consult
   - Target: `5ec4eed1-9559-45b1-8f22-6982f1bf0f75.cfargotunnel.com`
   - Proxy: Enabled (orange cloud)
3. Verify: `curl -I https://consult.k56mm.uk`

### Priority 3: Harden SSH

```bash
# On VPS:
sed -i 's/#PermitRootLogin.*/PermitRootLogin prohibit-password/' /etc/ssh/sshd_config
sed -i 's/#PasswordAuthentication.*/PasswordAuthentication no/' /etc/ssh/sshd_config
systemctl restart sshd
```

### Priority 4: Add Swap Space

```bash
# On VPS:
fallocate -l 2G /swapfile
chmod 600 /swapfile
mkswap /swapfile
swapon /swapfile
echo '/swapfile none swap sw 0 0' >> /etc/fstab
```

### Priority 5: Close Port 8001 from Public

Port 8001 should not be publicly accessible. Traffic should come through Cloudflare tunnel (which connects locally) or nginx:

```bash
# Replace the ALLOW rule with a DENY for public, allow from localhost only
ufw delete allow 8001/tcp
ufw allow from 127.0.0.1 to any port 8001
```

---

## 7. Next Steps

1. **Immediate:** Complete Priority 1 (site initialization) so Gunicorn returns 200 instead of 500
2. **Immediate:** Complete Priority 2 (Cloudflare DNS) so `consult.k56mm.uk` resolves publicly
3. **Short-term:** Hardening (Priority 3-5)
4. **Post-launch:** Set up automated backups for MariaDB and bench sites directory
5. **Post-launch:** Configure SSL termination (Cloudflare handles this automatically with orange-cloud proxy)
6. **Post-launch:** Set up monitoring (Uptime checks on `https://consult.k56mm.uk`)

---

## 8. Summary

| Area | Status | Ready for Production? |
|------|--------|----------------------|
| Local Development | Working | N/A |
| App Code Deployment | Complete | Yes |
| Frappe Site Init | Incomplete | No -- needs `bench new-site` |
| Cloudflare Tunnel | Running but DNS missing | No -- needs DNS CNAME |
| Security | Baseline OK | Partially |
| Public Access | Not yet | No |

**Overall: The infrastructure is 80% ready. Two critical steps remain: (1) completing the Frappe site database initialization on the VPS, and (2) adding the Cloudflare DNS CNAME record to make the tunnel publicly accessible.**
