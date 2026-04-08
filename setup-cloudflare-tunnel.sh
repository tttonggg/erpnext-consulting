#!/usr/bin/env bash
#
# Cloudflare Tunnel Setup for consult.k56mm.uk
# Run this script on your LOCAL machine (macOS).
#
# Prerequisites:
#   - cloudflared installed locally: brew install cloudflared
#   - Access to the Cloudflare account that owns k56mm.uk
#
# What this does:
#   1. Authenticates cloudflared with your Cloudflare account
#   2. Adds consult.k56mm.uk DNS CNAME to the existing tunnel
#   3. Adds the ingress route so the tunnel forwards to localhost:8001 on VPS
#
# Existing tunnel ID: 5ec4eed1-9559-45b1-8f22-6982f1bf0f75
# Account ID:          989e520717bd5d28036ac7c9c19f67ef
# VPS:                 135.181.107.76 (SSH: ~/.ssh/test)
# Target:              localhost:8001 (ERPNext/Gunicorn on VPS)

set -euo pipefail

TUNNEL_ID="5ec4eed1-9559-45b1-8f22-6982f1bf0f75"
ACCOUNT_ID="989e520717bd5d28036ac7c9c19f67ef"
DOMAIN="consult.k56mm.uk"
VPS="root@135.181.107.76"
SSH_KEY="$HOME/.ssh/test"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

info()  { echo -e "${BLUE}[INFO]${NC}  $*"; }
ok()    { echo -e "${GREEN}[OK]${NC}    $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC}  $*"; }
fail()  { echo -e "${RED}[FAIL]${NC}  $*"; exit 1; }

# -------------------------------------------------------
# Step 0: Check prerequisites
# -------------------------------------------------------
info "Checking prerequisites..."

if ! command -v cloudflared &>/dev/null; then
    fail "cloudflared not found. Install it first:
      macOS:  brew install cloudflared
      Linux:  wget -q https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64.deb && sudo dpkg -i cloudflared-linux-amd64.deb"
fi
ok "cloudflared found: $(cloudflared --version 2>&1 | head -1)"

if [ ! -f "$SSH_KEY" ]; then
    fail "SSH key not found at $SSH_KEY"
fi
ok "SSH key found at $SSH_KEY"

# -------------------------------------------------------
# Step 1: Authenticate cloudflared (opens browser)
# -------------------------------------------------------
info "Step 1: Authenticating cloudflared with Cloudflare..."
info "This will open your browser. Select the k56mm.uk zone."

# Check if already authenticated
if [ -f "$HOME/.cloudflared/cert.pem" ]; then
    ok "Already authenticated (cert.pem exists at ~/.cloudflared/cert.pem)"
    read -p "Re-authenticate? [y/N] " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        cloudflared tunnel login
    fi
else
    cloudflared tunnel login
fi

if [ ! -f "$HOME/.cloudflared/cert.pem" ]; then
    fail "Authentication failed - cert.pem not found"
fi
ok "Authenticated successfully"

# -------------------------------------------------------
# Step 2: Verify tunnel exists and is accessible
# -------------------------------------------------------
info "Step 2: Verifying tunnel $TUNNEL_ID..."

TUNNEL_INFO=$(cloudflared tunnel info "$TUNNEL_ID" 2>&1) || {
    warn "Cannot read tunnel info. This may mean the tunnel was created via dashboard."
    info "The tunnel is running on the VPS (confirmed active)."
    info "We will configure routes via the Cloudflare API instead."
}

echo "$TUNNEL_INFO" | head -20

# -------------------------------------------------------
# Step 3: Create DNS CNAME record
# -------------------------------------------------------
info "Step 3: Setting up DNS for $DOMAIN -> tunnel..."

# Try using cloudflared route dns command first
DNS_RESULT=$(cloudflared tunnel route dns "$TUNNEL_ID" "$DOMAIN" 2>&1) || {
    # If that fails, the DNS record may already exist or we need the API
    if echo "$DNS_RESULT" | grep -q "already"; then
        ok "DNS CNAME record already exists for $DOMAIN"
    else
        warn "cloudflared route dns failed: $DNS_RESULT"
        info "You may need to add the DNS record manually via Cloudflare dashboard:"
        info "  Type: CNAME"
        info "  Name: consult"
        info "  Target: ${TUNNEL_ID}.cfargotunnel.com"
        info "  Proxy: Proxied (orange cloud ON)"
        echo ""
        read -p "Press Enter after adding the DNS record, or 's' to skip..." -r
        if [[ $REPLY == "s" ]]; then
            warn "Skipping DNS setup"
        fi
    fi
}

ok "DNS configuration done for $DOMAIN"

# -------------------------------------------------------
# Step 4: Add ingress configuration via Cloudflare API
# -------------------------------------------------------
info "Step 4: Configuring tunnel ingress rules..."

# The token-based tunnel gets its config from the Cloudflare dashboard/API.
# We need to add an ingress rule for consult.k56mm.uk -> http://localhost:8001
#
# Option A: Via Cloudflare dashboard (recommended for token-based tunnels)
#   1. Go to https://one.dash.cloudflare.com/
#   2. Networks > Tunnels
#   3. Click on the tunnel (ID: $TUNNEL_ID)
#   4. Go to "Public Hostname" tab
#   5. Click "Add a public hostname"
#   6. Subdomain: consult | Domain: k56mm.uk
#   7. Service: http://localhost:8001
#   8. Save

echo ""
echo "============================================"
info "DASHBOARD CONFIGURATION REQUIRED"
echo "============================================"
echo ""
echo "Since this tunnel was created from the Cloudflare dashboard"
echo "(token-based), ingress routes are managed there, not via config file."
echo ""
echo "Complete these steps in the Cloudflare Zero Trust dashboard:"
echo ""
echo "  1. Open: https://one.dash.cloudflare.com/"
echo "  2. Navigate to: Networks > Tunnels"
echo "  3. Click on your tunnel (configure)"
echo "  4. Go to the 'Public Hostname' tab"
echo "  5. Click 'Add a public hostname':"
echo "     - Subdomain: consult"
echo "     - Domain:    k56mm.uk"
echo "     - Type:      HTTP"
echo "     - URL:       localhost:8001"
echo "  6. Under 'Additional application settings' > 'HTTP Settings':"
echo "     - Enable 'No TLS Verify' (since we proxy to plain HTTP)"
echo "  7. Click Save"
echo ""
read -p "Press Enter once you have added the hostname in the dashboard..." -r

# -------------------------------------------------------
# Step 5: Verify VPS connectivity
# -------------------------------------------------------
info "Step 5: Verifying VPS backend is responding..."

VPS_CHECK=$(ssh -i "$SSH_KEY" -o StrictHostKeyChecking=no "$VPS" \
    "curl -s -o /dev/null -w '%{http_code}' http://localhost:8001" 2>/dev/null) || {
    warn "Could not check VPS backend - SSH connection may have failed"
    VPS_CHECK="unknown"
}

if [ "$VPS_CHECK" = "200" ] || [ "$VPS_CHECK" = "302" ]; then
    ok "VPS backend on port 8001 is responding (HTTP $VPS_CHECK)"
else
    warn "VPS backend returned HTTP $VPS_CHECK (may be normal for ERPNext)"
fi

# -------------------------------------------------------
# Step 6: Restart cloudflared on VPS to pick up changes
# -------------------------------------------------------
info "Step 6: Restarting cloudflared on VPS to ensure fresh connections..."

ssh -i "$SSH_KEY" -o StrictHostKeyChecking=no "$VPS" \
    "systemctl restart cloudflared && sleep 2 && systemctl status cloudflared --no-pager" || {
    fail "Failed to restart cloudflared on VPS"
}

ok "Cloudflared restarted on VPS"

# -------------------------------------------------------
# Step 7: Test the tunnel
# -------------------------------------------------------
info "Step 7: Testing tunnel connectivity..."

echo "Waiting 5 seconds for tunnel connections to establish..."
sleep 5

TEST_RESULT=$(curl -s -o /dev/null -w '%{http_code}' "https://$DOMAIN" 2>/dev/null) || {
    TEST_RESULT="connection_failed"
}

case "$TEST_RESULT" in
    200|302|301)
        ok "SUCCESS! https://$DOMAIN is responding (HTTP $TEST_RESULT)"
        ok "Tunnel is live and routing to ERPNext on port 8001"
        ;;
    502)
        warn "HTTP 502 - Tunnel reached Cloudflare but backend may not be ready"
        warn "Check that ERPNext/Gunicorn is running on the VPS port 8001"
        ;;
    530|503)
        warn "HTTP $TEST_RESULT - Tunnel may still be connecting"
        warn "Wait 30 seconds and try: curl -I https://$DOMAIN"
        ;;
    connection_failed)
        warn "Could not connect - DNS may not have propagated yet"
        warn "Check DNS: dig $DOMAIN"
        warn "Then try: curl -I https://$DOMAIN"
        ;;
    *)
        warn "Unexpected response: HTTP $TEST_RESULT"
        warn "Check the Cloudflare dashboard for tunnel status"
        ;;
esac

# -------------------------------------------------------
# Summary
# -------------------------------------------------------
echo ""
echo "============================================"
info "SETUP SUMMARY"
echo "============================================"
echo ""
echo "  Domain:        https://$DOMAIN"
echo "  Tunnel ID:     $TUNNEL_ID"
echo "  Backend:       localhost:8001 (ERPNext/Gunicorn on VPS)"
echo "  VPS:           $VPS"
echo "  Config file:   /etc/cloudflared/config.yml (on VPS, for reference)"
echo "  Service:       cloudflared.service (systemd, on VPS)"
echo ""
echo "  Useful commands:"
echo "    Check tunnel status:  ssh -i $SSH_KEY $VPS 'systemctl status cloudflared'"
echo "    Check logs:           ssh -i $SSH_KEY $VPS 'journalctl -u cloudflared -f'"
echo "    Restart tunnel:       ssh -i $SSH_KEY $VPS 'systemctl restart cloudflared'"
echo "    Test endpoint:        curl -I https://$DOMAIN"
echo ""
