# 🔄 Complete Server Reset Guide

## ⚠️ Important: This Will DELETE Everything

**This will completely remove:**
- All Frappe/ERPNext installations
- All databases (MariaDB)
- All sites and configurations
- All apps including consulting_app

**This will preserve:**
- Cloudflare tunnel settings (`~/.cloudflared/`)
- SSH keys and system configurations

---

## 📋 Step 1: Backup Cloudflare Tunnel Config (Essential!)

Before starting, **backup your tunnel configuration**:

```bash
# On your LOCAL machine
ssh root@consult.k56mm.uk "cat /root/.cloudflared/config.yml" > /tmp/cloudflare_tunnel_backup.yml
ssh root@consult.k56mm.uk "cat /root/.cloudflared/*.cert" > /tmp/cloudflare_tunnel_cert.pem
```

**Save these files safely!** You'll need them after the reset.

---

## 📋 Step 2: Stop All Services & Backup Current Setup

```bash
# SSH to your VPS
ssh root@consult.k56mm.uk

# Stop all Frappe services
cd /opt/consulting-bench
bench stop

# Optional: Backup entire bench (if you want to keep data just in case)
cd /opt
tar -czf consulting-bench-backup-$(date +%Y%m%d).tar.gz consulting-bench

# Backup database
mysqldump -u root -p consult_k56mm_uk > /tmp/consult_db_backup_$(date +%Y%m%d).sql
```

---

## 📋 Step 3: Remove Frappe/ERPNext Installation

```bash
# Stop and disable services
bench disable-production
bench stop

# Kill any remaining processes
pkill -f nginx
pkill -f frappe
pkill -f node
pkill -f redis-server

# Remove the bench directory
cd /opt
rm -rf consulting-bench

# Remove Frappe user and home (WARNING: This deletes all bench data!)
userdel -r frappe

# Remove MariaDB databases
mysql -u root -p -e "DROP DATABASE consult_k56mm_uk;"
mysql -u root -p -e "DROP DATABASE bench_6c7c9a8d5f2e4f2c;"  # Check actual DB name

# Remove Frappe database user
mysql -u root -p -e "DROP USER '1a2b3c4d'@'localhost';"  # Check actual username

# Clean up any remaining config
rm -rf /etc/nginx/sites-available/consult.k56mm.uk
rm -rf /etc/nginx/sites-enabled/consult.k56mm.uk
rm -rf /var/log/consulting-bench/

# Reload nginx
nginx -t
systemctl reload nginx
```

---

## 📋 Step 4: Clean System Packages (Optional but Recommended)

```bash
# Remove Frappe/ERPNext dependencies
apt-get remove --purge -y \
    python3-dev \
    python3.10-dev \
    libmariadb-dev \
    libssl-dev \
    redis-server \
    nginx \
    mariadb-server \
    mariadb-client \
    nodejs \
    npm

# Clean package cache
apt-get autoremove -y
apt-get autoclean -y
```

---

## 📋 Step 5: Fresh Frappe/ERPNext Installation

Now install from scratch:

```bash
# Update system
apt-get update && apt-get upgrade -y

# Install essential dependencies
apt-get install -y \
    python3-dev \
    python3.10-venv \
    libmariadb-dev \
    libssl-dev \
    redis-server \
    nginx \
    mariadb-server \
    mariadb-client \
    nodejs \
    npm \
    git \
    htop \
    curl \
    wget

# Secure MariaDB
mysql_secure_installation

# Create Frappe user
adduser --system --group --home /home/frappe frappe
chmod 755 /home/frappe

# Clone Frappe bench
cd /home/frappe
git clone https://github.com/frappe/bench bench-repo
pip3 install ./bench-repo

# Initialize new bench
cd /opt
bench init consulting-bench --frappe-branch version-15
cd consulting-bench

# Get ERPNext
bench get-app erpnext --branch version-15

# Create new site
bench new-site consult.k56mm.uk

# Install ERPNext on site
bench --site consult.k56mm.uk install-app erpnext

# Set as production
bench setup production
bench setup nginx
```

---

## 📋 Step 6: Restore Cloudflare Tunnel

```bash
# Copy back the tunnel config (from your local machine)
scp /tmp/cloudflare_tunnel_backup.yml root@consult.k56mm.uk:/root/.cloudflared/config.yml
scp /tmp/cloudflare_tunnel_cert.pem root@consult.k56mm.uk:/root/.cloudflared/

# Or recreate the tunnel config manually:
cat > /root/.cloudflared/config.yml << 'EOF'
tunnel: <your-tunnel-id>
credentials-file: /root/.cloudflared/<your-tunnel-cert>.json

ingress:
  - hostname: consult.k56mm.uk
    service: http://localhost:8000
  - service: http_status:404
EOF

# Start cloudflared service
cloudflared service install
cloudflared service start
```

---

## 📋 Step 7: Verify Installation

```bash
# Check site status
bench --site consult.k56mm.uk doctor

# Start services
bench start

# Check if site is accessible
curl -I http://consult.k56mm.uk
```

---

## 📋 Step 8: Reinstall Consulting App

After fresh installation:

```bash
cd /opt/consulting-bench

# Option 1: If consulting_app is in a git repository
bench get-app consulting_app https://github.com/your-username/consulting_app

# Option 2: Copy from local machine
scp -r /Users/tong/ERPNEXT/consulting_app root@consult.k56mm.uk:/opt/consulting-bench/apps/

# Install on site
bench --site consult.k56mm.uk install-app consulting_app

# Build and restart
bench build
bench restart
```

---

## ✅ Verification Checklist

After completion:

- [ ] Site accessible at https://consult.k56mm.uk
- [ ] Can login as Administrator
- [ ] ERPNext modules visible (Accounting, HR, etc.)
- [ ] Cloudflare tunnel working
- [ ] Consulting app installed (if reinstalled)
- [ ] No errors in `bench doctor`

---

## 🚨 Rollback Plan (If Something Goes Wrong)

```bash
# If you created backups, you can restore:
cd /opt
tar -xzf consulting-bench-backup-YYYYMMDD.tar.gz
cd consulting-bench
bench start

# Restore database
mysql -u root -p consult_k56mm_uk < /tmp/consult_db_backup_YYYYMMDD.sql
```

---

## ⏱️ Estimated Time

- Backup: 5-10 minutes
- Removal: 10-15 minutes
- Fresh installation: 30-45 minutes
- Configuration & verification: 15-20 minutes

**Total: ~60-90 minutes**

---

## 💡 Alternative: Use Frappe Cloud

If this seems too complex, consider using Frappe Cloud:
- Free tier available
- No server management
- Automatic backups
- One-click ERPNext installation

**Trade-off:** Less control, recurring cost for production use.

---

**Need help with any step?** Let me know which step you'd like detailed instructions for!
