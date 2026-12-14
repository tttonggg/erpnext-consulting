# Frontend Asset Serving Troubleshooting Guide

## Problem Overview

**Symptoms:**
- HTML page loads but all CSS/JavaScript assets return 404 errors
- Console shows: `Uncaught ReferenceError: $ is not defined`
- Asset URLs return HTML instead of CSS/JS (404 error pages)
- All asset paths point to `/assets/frappe/dist/...` and `/assets/erpnext/dist/...`

**Environment:**
- VPS: <your-server-ip>
- Domain: consult.k56mm.uk
- Bench: /opt/consulting-bench
- Nginx proxy port 80 → Frappe port 8001
- Cloudflare tunnel providing HTTPS access

---

## Quick Diagnosis (5 minutes)

### Step 1: Run Diagnostic Script

```bash
# Upload and run the diagnostic script on the VPS
scp -i ~/.ssh/test diagnose_asset_serving.sh root@<your-server-ip>:/tmp/
ssh -i ~/.ssh/test root@<your-server-ip> 'bash /tmp/diagnose_asset_serving.sh'
```

This will check:
- Asset directory existence
- Compiled JS/CSS file presence
- Nginx configuration
- File permissions
- Asset accessibility via curl

### Step 2: Check Specific Asset URLs

```bash
# SSH into the VPS
ssh -i ~/.ssh/test root@<your-server-ip>

# Test specific assets
curl -I http://127.0.0.1:8001/assets/frappe/dist/css/frappe-web.css
curl -I http://127.0.0.1:8001/assets/frappe/dist/js/frappe-web.min.js
curl -I http://127.0.0.1:8001/assets/erpnext/dist/css/erpnext-web.css
```

**Expected:** HTTP 200 with `Content-Type: text/css` or `application/javascript`
**Problem:** HTTP 404 or wrong Content-Type

---

## Common Causes and Fixes

### Issue 1: Assets Not Built

**Symptoms:**
- Asset directory exists but is empty
- No .js or .css files in `/assets/` directories
- Recent code changes or new installation

**Fix:**

```bash
# SSH into VPS
ssh -i ~/.ssh/test root@<your-server-ip>

# Navigate to bench
cd /opt/consulting-bench

# Build all assets
bench build

# Or build specific apps
bench build --app frappe
bench build --app erpnext
```

**Why:** Frappe requires assets to be compiled before they can be served. This compiles SCSS → CSS and minifies JavaScript.

---

### Issue 2: Incorrect Nginx Configuration

**Symptoms:**
- Assets exist on disk but return 404 via nginx
- Direct access to port 8001 works, but port 80 fails
- Wrong Content-Type headers

**Diagnosis:**

```bash
# Check nginx configuration
cat /etc/nginx/sites-available/consult.k56mm.uk

# Look for asset serving configuration
grep -A 10 "location /assets" /etc/nginx/sites-available/consult.k56mm.uk
```

**Fix:**

Add this to your nginx server block:

```nginx
# Serve static assets efficiently
location ~ ^/assets/(.*)$ {
    alias /opt/consulting-bench/sites/consult.k56mm.uk/public/assets/$1;
    expires 30d;
    add_header Cache-Control "public, immutable";

    # Security headers
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-Frame-Options "SAMEORIGIN" always;

    # Correct content types
    location ~ \.css$ {
        add_header Content-Type text/css;
    }
    location ~ \.js$ {
        add_header Content-Type application/javascript;
    }

    try_files $uri =404;
}
```

Then restart nginx:

```bash
nginx -t  # Test configuration
systemctl restart nginx
```

---

### Issue 3: File Permission Issues

**Symptoms:**
- Assets exist but nginx can't read them
- Permission denied errors in nginx error log
- Assets work when accessing directly via port 8001

**Diagnosis:**

```bash
# Check permissions
ls -la /opt/consulting-bench/sites/consult.k56mm.uk/public/assets/

# Check nginx user
ps aux | grep nginx | grep master
```

**Fix:**

```bash
# Set correct permissions
cd /opt/consulting-bench
chmod -R 755 sites/consult.k56mm.uk/public/
chown -R frappe:frappe sites/consult.k56mm.uk/public/

# If nginx runs as different user, make it readable
chmod -R 755 sites/consult.k56mm.uk/public/assets/
```

---

### Issue 4: Missing Node Dependencies

**Symptoms:**
- Build fails with module not found errors
- `npm install` was never run after deployment

**Fix:**

```bash
cd /opt/consulting-bench
npm install
bench build
```

---

### Issue 5: Wrong Asset URLs in HTML

**Symptoms:**
- Assets exist and are accessible at correct URLs
- HTML references wrong asset paths
- Recent domain or site name changes

**Diagnosis:**

```bash
# Check site configuration
cat /opt/consulting-bench/sites/consult.k56mm.uk/site_config.json

# Check if site URL is correct
bench --site consult.k56mm.uk get-config "host_name"
```

**Fix:**

```bash
# Regenerate site configuration
bench --site consult.k56mm.uk reload-doc
bench --site consult.k56mm.uk clear-cache
bench build
```

---

## Automated Fix

Run the automated fix script:

```bash
# Upload fix script to VPS
scp -i ~/.ssh/test fix_asset_serving.sh root@<your-server-ip>:/tmp/

# Run fix script
ssh -i ~/.ssh/test root@<your-server-ip> 'bash /tmp/fix_asset_serving.sh'
```

This will:
1. Install Node/Python dependencies
2. Build all assets
3. Fix file permissions
4. Update nginx configuration
5. Restart services
6. Test asset accessibility

---

## Verification Steps

### 1. Check Asset Accessibility

```bash
# Test direct access (bypass nginx)
curl -I http://127.0.0.1:8001/assets/frappe/dist/css/frappe-web.css

# Test through nginx
curl -I http://127.0.0.1:80/assets/frappe/dist/css/frappe-web.css

# Test through Cloudflare tunnel
curl -I https://consult.k56mm.uk/assets/frappe/dist/css/frappe-web.css
```

**Expected:** All should return HTTP 200 with correct Content-Type

### 2. Browser Testing

1. Open browser DevTools (F12)
2. Go to Network tab
3. Reload page: `https://consult.k56mm.uk`
4. Check that all assets load with HTTP 200
5. Verify no 404 errors for .css or .js files
6. Check console for no `$ is not defined` errors

### 3. Check Service Status

```bash
# All services should be active
systemctl status frappe-consult.service
systemctl status nginx.service
systemctl status cloudflared.service
```

---

## Advanced Troubleshooting

### Check Nginx Error Logs

```bash
# Real-time nginx errors
tail -f /var/log/nginx/error.log

# Recent nginx errors
journalctl -u nginx -n 50 --no-pager
```

### Check Frappe Logs

```bash
# Frappe application logs
tail -f /opt/consulting-bench/sites/consult.k56mm.uk/logs/frappe.log

# Recent Frappe errors
tail -50 /opt/consulting-bench/sites/consult.k56mm.uk/logs/frappe.log
```

### Check Asset Build Process

```bash
# Manual build with verbose output
cd /opt/consulting-bench
bench build --verbose

# Check for build errors
bench build --app frappe 2>&1 | tee /tmp/build.log
grep -i error /tmp/build.log
```

### Test Asset Compilation

```bash
# Test if build system works
cd /opt/consulting-bench/apps/frappe
npm run build

# Check if output files are created
ls -la public/dist/js/
ls -la public/dist/css/
```

---

## Prevention and Maintenance

### Regular Asset Rebuilds

```bash
# Add to crontab for weekly rebuilds
crontab -e

# Add this line:
0 3 * * 0 cd /opt/consulting-bench && bench build --quiet
```

### Monitor Asset Accessibility

```bash
# Add to monitoring system
# Check every 5 minutes if assets are accessible
*/5 * * * * curl -sf http://127.0.0.1:8001/assets/frappe/dist/css/frappe-web.css > /dev/null || echo "Asset serving issue detected" | mail -s "Asset Alert" admin@example.com
```

### Pre-Deployment Checklist

Before deploying code changes:

1. ✅ Run `bench build` after pulling code
2. ✅ Test asset accessibility locally
3. ✅ Clear browser cache
4. ✅ Verify no build errors
5. ✅ Check file permissions

---

## Common Error Messages

### `404 Not Found` for assets

**Cause:** Assets not built or wrong nginx configuration
**Fix:** Run `bench build` and check nginx config

### `403 Forbidden` for assets

**Cause:** File permission issues
**Fix:** Run `chmod -R 755 sites/consult.k56mm.uk/public/`

### `Unexpected token <` in JavaScript files

**Cause:** Asset returns HTML (404 page) instead of JS
**Fix:** Asset file doesn't exist, rebuild assets

### `net::ERR_NAME_NOT_RESOLVED`

**Cause:** DNS issue with Cloudflare tunnel
**Fix:** Check Cloudflare DNS configuration

### `Content-Type: text/html` for CSS/JS files

**Cause:** Nginx serving wrong content type
**Fix:** Add Content-Type headers in nginx config

---

## Emergency Recovery

If everything fails and you need quick restoration:

```bash
# Complete asset rebuild from scratch
cd /opt/consulting-bench

# Backup current assets
mv sites/consult.k56mm.uk/public/sites/consult.k56mm.uk/public/assets.bak

# Clean and rebuild
bench clean
bench build

# Restore if build fails
mv sites/consult.k56mm.uk/public/assets.bak sites/consult.k56mm.uk/public/assets
```

---

## Contact and Support

If issues persist after following this guide:

1. Check logs: `/opt/consulting-bench/sites/consult.k56mm.uk/logs/frappe.log`
2. Run diagnostic script: `./diagnose_asset_serving.sh`
3. Verify all services: `systemctl status frappe-consult nginx cloudflared`
4. Check recent changes: `git log --oneline -10`

**VPS:** <your-server-ip>
**Domain:** consult.k56mm.uk
**Bench:** /opt/consulting-bench
