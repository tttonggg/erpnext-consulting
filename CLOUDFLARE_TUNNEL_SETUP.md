# Cloudflare Tunnel Setup Guide
## Domain: consult.k56mm.uk → localhost:8001 on VPS <your-server-ip>

### Overview
This setup will create a secure tunnel from Cloudflare's edge network to your VPS, eliminating the need for open ports and providing automatic SSL.

### Prerequisites
- Cloudflare account with k56mm.uk domain configured
- Local machine with cloudflared installed
- SSH access to VPS: `ssh -i ~/.ssh/test root@<your-server-ip>`

### Step 1: Create Tunnel Locally (with Authentication)

Run these commands on your LOCAL machine:

```bash
# 1. Login to Cloudflare (opens browser)
cloudflared tunnel login

# 2. Create the tunnel
cloudflared tunnel create consult-k56mm

# 3. Get tunnel details
cloudflared tunnel info consult-k56mm

# 4. Extract tunnel UUID (save this)
TUNNEL_UUID=$(cloudflared tunnel info consult-k56mm --output json | jq -r '.id')
echo "Tunnel UUID: $TUNNEL_UUID"
```

### Step 2: Configure DNS Routing

```bash
# Run on your local machine after tunnel creation
cloudflared tunnel route dns consult-k56mm consult.k56mm.uk
```

### Step 3: Copy Credentials to VPS

```bash
# Copy tunnel credentials
TUNNEL_UUID="your-tunnel-uuid-here"  # Replace from step 1
scp ~/.cloudflared/${TUNNEL_UUID}.json root@<your-server-ip>:/root/.cloudflared/

# Copy configuration
scp /tmp/setup-cloudflare-tunnel-vps.sh root@<your-server-ip>:/tmp/
```

### Step 4: Run Setup on VPS

```bash
ssh -i ~/.ssh/test root@<your-server-ip>
bash /tmp/setup-cloudflare-tunnel-vps.sh
```

### Step 5: Verify

On VPS:
```bash
# Check service status
systemctl status cloudflared

# View logs
journalctl -u cloudflared -f

# Test local service
curl -v http://localhost:8001
```

From your browser:
- Access https://consult.k56mm.uk
- Should see your application on localhost:8001

### Architecture
```
User Browser
    ↓
Cloudflare Edge (SSL termination)
    ↓
Cloudflare Tunnel (encrypted outbound)
    ↓
VPS <your-server-ip>:8001 (localhost)
```

### Benefits
✓ No open ports required (outbound only connection)
✓ Automatic SSL certificate management
✓ DDoS protection through Cloudflare
✓ No port conflicts with other services
✓ Hide server IP address

### Troubleshooting

**Tunnel not connecting:**
```bash
# Check service status
systemctl status cloudflared
# View logs
journalctl -u cloudflared -n 100
```

**DNS not resolving:**
- Wait 5-10 minutes for DNS propagation
- Check Cloudflare DNS dashboard: Should see CNAME record pointing to tunnel

**Service not accessible:**
- Verify local service is running: `netstat -tlnp | grep 8001`
- Check firewall: No inbound ports needed (outbound only)
- Test locally: `curl http://localhost:8001`

**Multiple tunnels:**
```bash
# List all tunnels
cloudflared tunnel list

# Delete tunnel
cloudflared tunnel delete <tunnel-id>
```

### Maintenance

**Update cloudflared:**
```bash
# On VPS
apt-get update && apt-get install --only-upgrade cloudflared
systemctl restart cloudflared
```

**Restart service:**
```bash
systemctl restart cloudflared
```

**View configuration:**
```bash
cat /root/.cloudflared/config.yml
```

**Change routing:**
Edit `/root/.cloudflared/config.yml` then restart:
```bash
vi /root/.cloudflared/config.yml
systemctl restart cloudflared
```

### Files Created
- VPS: `/root/.cloudflared/config.yml` - Tunnel configuration
- VPS: `/root/.cloudflared/<TUNNEL_UUID>.json` - Tunnel credentials
- VPS: `/etc/systemd/system/cloudflared.service` - Systemd service
- Local: `/tmp/cloudflare-tunnel-setup.sh` - Local tunnel creation script
- Local: `/tmp/setup-cloudflare-tunnel-vps.sh` - VPS setup script

### Security Notes
- Tunnel credentials are sensitive - keep `.json` files secure
- Outbound-only connection reduces attack surface
- Cloudflare handles SSL/TLS termination
- No need to open ports on VPS firewall

### Monitoring

Set up these alerts:
1. Tunnel disconnection (Cloudflare dashboard)
2. VPS service health (monitor `systemctl status cloudflared`)
3. DNS resolution checks
4. Endpoint availability (HTTPS checks to consult.k56mm.uk)

### Cost
- Free tier: Included with Cloudflare free plan
- No additional cost for basic tunneling
- Bandwidth: Dependent on Cloudflare plan limits
