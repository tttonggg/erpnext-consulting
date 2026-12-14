# ⚡ Quick Start Guide

## 🚀 3 Ways to Get Started

### 1️⃣ Test Locally (Fastest)
```bash
cd /Users/tong/frappe-bench
bench start

# Open browser: http://localhost:8000
# Login: Administrator / admin
```

### 2️⃣ Deploy to VPS (Production)
```bash
# SSH to VPS
ssh -i ~/.ssh/test root@<your-server-ip>

# Follow deployment guide
# See: /Users/tong/ERPNEXT/DEPLOYMENT_GUIDE.md
```

### 3️⃣ Run System Check
```bash
bash /Users/tong/ERPNEXT/PREFLIGHT_CHECK.sh
```

---

## 📚 Documentation

- **User Manual:** `/Users/tong/ERPNEXT/USER_MANUAL.md`
- **Deployment Guide:** `/Users/tong/ERPNEXT/DEPLOYMENT_GUIDE.md`
- **Testing:** `/Users/tong/ERPNEXT/TESTING_CHECKLIST.md`
- **Full Summary:** `/Users/tong/ERPNEXT/DEPLOYMENT_SUMMARY.md`

---

## ✅ Status: **PRODUCTION READY**

**Pre-flight Check:** 30/30 PASSED ✅

---

## 🎯 First Steps After Login

1. **Change Password:** Click your name > Change Password
2. **Setup Notifications:** Consulting App > Notification Settings
3. **Create Project:** Projects > New Project
4. **Add Users:** System > Users > New User
5. **Test:** Create a Travel Log and submit it

---

## 🔑 Default Credentials

- **URL:** http://localhost:8000 (local) or http://<your-server-ip>:8000 (VPS)
- **Username:** Administrator
- **Password:** admin

⚠️ **Change this immediately after first login!**

---

## 📞 Need Help?

- Run: `bash /Users/tong/ERPNEXT/PREFLIGHT_CHECK.sh`
- Check logs: `/Users/tong/frappe-bench/logs/`
- Read: `/Users/tong/ERPNEXT/USER_MANUAL.md`

---

**Ready to go!** 🚀
