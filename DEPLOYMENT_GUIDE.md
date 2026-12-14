# 🚀 Consulting App - Deployment Guide for VPS

## 📋 VPS Information

**Server:** <your-server-ip>
**User:** 501 staff
**Status:** Ready for deployment

---

## ✅ PRE-DEPLOYMENT CHECKLIST

### 1. Local Environment (Completed ✅)
- [x] Frappe Bench created locally
- [x] consulting_app created
- [x] DocTypes created (Travel Log, Notification Settings, etc.)
- [x] Package uploaded to VPS

### 2. VPS Requirements
- [ ] Python 3.14+
- [ ] MariaDB 10.6+
- [ ] Redis Server
- [ ] Node.js & Yarn
- [ ] At least 2GB RAM
- [ ] 20GB Disk Space

---

## 🚀 DEPLOYMENT STEPS

### Step 1: SSH into VPS
```bash
ssh -i ~/.ssh/test root@<your-server-ip>
```

### Step 2: Check if User Exists
```bash
ls -la /home/501staff
```

### Step 3: Install Frappe Bench (If not exists)
```bash
# Switch to user
su - 501staff

# Install Bench
wget https://raw.githubusercontent.com/frappe/bench/develop/install.py
python3 install.py --user
source ~/.local/bin/bench/env/bin/activate

# Create bench
cd /home/501staff
bench init frappe-bench --frappe-branch version-15
```

### Step 4: Extract App on VPS
```bash
# As root
cd /root
tar -xzf consulting_app_v1.0.tar.gz

# Copy to user home
cp -r frappe-bench/apps/consulting_app /home/501staff/frappe-bench/apps/
```

### Step 5: Install App
```bash
# Switch to user
su - 501staff
cd /home/501staff/frappe-bench

# Install app
bench install-app consulting_app

# Create a new site (if not exists)
bench new-site consulting.test

# Install app on site
bench --site consulting.test install-app consulting_app

# Run migrations
bench --site consulting.test migrate
```

### Step 6: Restart Bench
```bash
bench restart
```

### Step 7: Start Services
```bash
bench start
```

---

## 🔧 CONFIGURATION

### 1. Access Desk
```bash
# Go to
http://<your-server-ip>:8000

# Login
Administrator / admin
```

### 2. Configure Notification Settings
1. Go to: **Consulting App > Notification Settings**
2. Enable channels you want (Telegram, In-App, Email)
3. Set Telegram Bot Token (get from @BotFather)
4. Save

### 3. Configure User Preferences
1. Go to: **User Notification Preferences**
2. Set primary channel for each user
3. Configure Telegram Chat ID
4. Set quiet hours if needed

---

## 🧪 TESTING

### Test Notification System
```bash
# SSH to VPS
ssh -i ~/.ssh/test root@<your-server-ip>

# Run test
cd /home/501staff/frappe-bench
bench --site consulting.test console

# Test notification
from consulting_app.integrations.notification.manager import NotificationManager
NotificationManager.send_notification(
    notification_type="Test",
    recipients=["admin@example.com"],
    subject="🧪 Test Notification",
    message="This is a test notification from VPS!"
)
```

### Test Travel Log
1. Create a Travel Log
2. Submit for approval
3. Check notification received

---

## 🔧 TROUBLESHOOTING

### Issue: App not showing up
```bash
# Check if app is installed
bench --site consulting.test list-apps

# Reinstall if needed
bench --site consulting.test install-app consulting_app
```

### Issue: Notifications not sending
```bash
# Check Notification Settings
frappe.get_doc("Notification Settings")

# Check logs
bench logs
```

### Issue: Permissions error
```bash
# Reload permissions
bench --site consulting.test migrate
```

---

## 📊 PERFORMANCE OPTIMIZATION

### Enable Production Mode
```bash
# Edit sites/consulting.test/site_config.json
{
  "mode": "production"
}
```

### Enable Caching
```bash
# Redis is already configured
# Check with:
redis-cli ping
```

---

## 🔄 UPDATES

### Update App in Future
```bash
# On local machine
cd /Users/tong
tar -czf consulting_app_v1.1.tar.gz frappe-bench/apps/consulting_app

# Upload to VPS
scp -i ~/.ssh/test consulting_app_v1.1.tar.gz root@<your-server-ip>:/root/

# On VPS
ssh -i ~/.ssh/test root@<your-server-ip>
cd /root
tar -xzf consulting_app_v1.1.tar.gz
cp -r frappe-bench/apps/consulting_app /home/501staff/frappe-bench/apps/

# As user 501staff
su - 501staff
cd /home/501staff/frappe-bench
bench --site consulting.test backup
bench --site consulting.test migrate
bench restart
```

---

## 📱 CLIENT PORTAL

### Enable Client Portal
```python
# In Consulting App > Notification Settings
# Set "enable_client_portal" = 1
```

### Access Client Portal
```
http://<your-server-ip>:8000/client-portal
```

---

## 🔒 SECURITY

### 1. Change Admin Password
```bash
bench --site consulting.test change-password
```

### 2. Enable HTTPS
```bash
# Install certbot
sudo apt install certbot python3-certbot-nginx

# Get certificate
sudo certbot --nginx -d yourdomain.com
```

### 3. Configure Firewall
```bash
sudo ufw allow 8000/tcp
sudo ufw allow 9000/tcp
sudo ufw allow 3306/tcp
sudo ufw allow 6379/tcp
sudo ufw enable
```

---

## 📈 MONITORING

### Check Status
```bash
# Check services
bench doctor

# Check scheduler
bench --site consulting.test scheduler

# View logs
tail -f /home/501staff/frappe-bench/logs/web.error.log
```

---

## 🎯 SUCCESS CRITERIA

You'll know deployment is successful when:
- ✅ You can access Desk at http://<your-server-ip>:8000
- ✅ Consulting App appears in Apps list
- ✅ You can create Travel Log
- ✅ Notifications are sending
- ✅ Client Portal is accessible

---

## 📞 SUPPORT

If you encounter issues:
1. Check logs: `bench logs`
2. Run diagnostics: `bench doctor`
3. Check VPS resources: `htop`
4. Review documentation: `/Users/tong/ERPNEXT/README.md`

---

## 🎉 DONE!

Your Consulting Firm ERP is now deployed on VPS!

**Next Actions:**
1. Test all features
2. Configure notifications
3. Add users
4. Start your first project!

**Access URL:** http://<your-server-ip>:8000
**Default Login:** Administrator / admin

---

*Generated: 2026-04-04*
*Version: 1.0*
