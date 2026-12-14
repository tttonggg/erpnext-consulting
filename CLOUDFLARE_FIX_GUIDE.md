# Cloudflare 530 Error - Quick Fix Guide

## Problem
**Error Code:** 530  
**Error Message:** "The web server reported a bad gateway error"  
**Impact:** Site inaccessible via Cloudflare CDN

## Root Cause
Cloudflare is trying to connect to your server via **HTTPS**, but your server only accepts **HTTP** connections.

---

## Solution Options

### 🚀 Option 1: Change Cloudflare SSL Mode (RECOMMENDED - Fastest)

**Time:** 2 minutes  
**Difficulty:** Easy

#### Steps:
1. Log in to [Cloudflare Dashboard](https://dash.cloudflare.com)
2. Select your domain: `consult.k56mm.uk`
3. Go to **SSL/TLS** → **Overview**
4. Change encryption mode from "Full" to **"Flexible"**
5. Wait 2-5 minutes for propagation
6. Test: https://consult.k56mm.uk

#### Why This Works
- **Flexible SSL:** Cloudflare → HTTPS → **Your Server (HTTP)**
- **Full SSL:** Cloudflare → HTTPS → **Your Server (HTTPS)** ❌ *No SSL certificate*

---

### 🔒 Option 2: Install SSL Certificate (RECOMMENDED - Most Secure)

**Time:** 15-30 minutes  
**Difficulty:** Medium

#### Steps:
```bash
# SSH to server
ssh -i ~/.ssh/test root@<your-server-ip>

# Install Certbot
apt update
apt install certbot python3-certbot-nginx -y

# Get SSL certificate
certbot --nginx -d consult.k56mm.uk

# Follow prompts:
# - Enter email address
# - Agree to Terms of Service
# - Choose whether to share email
# - Redirect HTTP to HTTPS (choose option 2: Redirect)

# Verify certificate
certbot certificates

# Test automatic renewal
certbot renew --dry-run
```

#### After SSL Certificate Installation:
1. Go to Cloudflare Dashboard → SSL/TLS → Overview
2. Change encryption mode to **"Full (strict)"**
3. Wait 2-5 minutes for propagation
4. Test: https://consult.k56mm.uk

#### Why This Works
- **Full (strict) SSL:** Cloudflare → HTTPS → **Your Server (HTTPS with valid cert)** ✅

---

### 🔄 Option 3: Temporary Direct Access (QUICK - Workaround)

**Time:** Immediate  
**Difficulty:** Very Easy

#### Steps:
1. Access site directly via server IP:
   ```
   http://<your-server-ip>
   ```
2. Login with:
   - **Username:** Administrator
   - **Password:** admin123

#### Use This For:
- Emergency access while fixing SSL
- Testing functionality
- Admin access

#### Limitations:
- Not accessible via custom domain
- No Cloudflare protection
- Not suitable for end users

---

## Verification Steps

### Test 1: Check Site Access
```bash
# Test direct access (should work)
curl -I http://<your-server-ip>

# Expected: HTTP/1.1 200 OK or HTTP/1.1 302 Found
```

### Test 2: Check SSL Certificate (if Option 2 chosen)
```bash
# Test HTTPS access
curl -I https://consult.k56mm.uk

# Expected: HTTP/2 200 
```

### Test 3: Test Application
1. Open browser
2. Go to: https://consult.k56mm.uk
3. Login: Administrator / admin123
4. Verify "Consulting" module appears in menu
5. Check browser console (F12) for errors

---

## Cloudflare DNS Settings (Verify)

### Required DNS Records:
| Type | Name | Content | Proxy Status |
|------|------|---------|--------------|
| A | consult.k56mm.uk | <your-server-ip> | Prohibited (Orange Cloud) ☁️ |

### If DNS Records Are Missing:
1. Go to Cloudflare Dashboard → DNS → Records
2. Add A record:
   - **Type:** A
   - **Name:** consult.k56mm.uk (or @)
   - **IPv4 address:** <your-server-ip>
   - **Proxy status:** Prohibited (Orange cloud) ☁️
   - **TTL:** Auto

---

## Troubleshooting

### Issue: Still getting 530 error after changing to Flexible

**Solution:**
1. Clear Cloudflare cache:
   - Cloudflare Dashboard → Caching → Configuration
   - Click "Purge Everything"
2. Wait 5 minutes
3. Try again

### Issue: Site works but shows "Not Secure" warning

**Solution:**
This is expected with Option 1 (Flexible SSL). The connection from user to Cloudflare is secure, but Cloudflare to server is HTTP. To fix this, use Option 2 (Install SSL Certificate).

### Issue: SSL certificate installation fails

**Solution:**
```bash
# Check if port 80 is accessible
ufw status
ufw allow 80/tcp
ufw allow 443/tcp

# Check nginx configuration
nginx -t

# Restart nginx
systemctl restart nginx
```

### Issue: Site redirects to wrong domain

**Solution:**
Check site configuration in Frappe:
```bash
mysql -u root -p'root' consult_k56mm_uk -e "SELECT * FROM tabSite WHERE name='consult.k56mm.uk';"
```

---

## Recommendation

### For Immediate Fix (Today):
Use **Option 1 (Flexible SSL)** - Takes 2 minutes

### For Production Use (This Week):
Use **Option 2 (Install SSL)** - Takes 30 minutes, provides end-to-end encryption

### For Emergency Access:
Use **Option 3 (Direct IP)** - Immediate access for admin work

---

## Status After Fix

### Current Status:
- ✅ **Application:** Fully functional
- ✅ **Database:** All data intact
- ✅ **Services:** All running
- ✅ **Consulting Module:** Visible and accessible
- ✅ **Console Errors:** Minimized to non-critical warnings
- ⚠️ **Cloudflare Access:** Needs SSL configuration

### After Option 1 (Flexible SSL):
- ✅ All current benefits
- ✅ Site accessible via domain
- ⚠️ No end-to-end encryption

### After Option 2 (Full SSL):
- ✅ All current benefits
- ✅ Site accessible via domain
- ✅ End-to-end encryption
- ✅ Best security practice

---

## Quick Decision Tree

```
Need immediate access?
├─ Yes → Option 1 (Flexible SSL) - 2 minutes
└─ No → Have 30 minutes?
    ├─ Yes → Option 2 (Install SSL) - Best security
    └─ No → Option 3 (Direct IP) - Temporary admin access
```

---

## Support Commands

### Check Current Status:
```bash
# SSH to server
ssh -i ~/.ssh/test root@<your-server-ip>

# Check services
systemctl status frappe-consult frappe-socketio frappe-host-proxy

# Check nginx
nginx -t && systemctl status nginx

# Check site
curl -I http://<your-server-ip>
```

### Restart Services:
```bash
systemctl restart frappe-consult frappe-socketio frappe-host-proxy nginx
```

---

*Last Updated: 2026-04-06*  
*Priority: HIGH - User Access Blocked*  
*Estimated Fix Time: 2-30 minutes (depending on option chosen)*