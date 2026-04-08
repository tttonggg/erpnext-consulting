# 🚀 Quick Deploy: Consulting Sidebar Fix

## ⚠️ SSH Access Restricted
Cannot auto-deploy from here - SSH port 22 is filtered on your VPS.

## ✅ Solution: Manual Deployment (2 Minutes)

### Step 1: SSH to Your VPS
```bash
ssh root@consult.k56mm.uk
```

### Step 2: Open Frappe Console
```bash
cd /opt/consulting-bench
bench --site consult.k56mm.uk console
```

### Step 3: Copy-Paste This Code

The Python code is in: **`/Users/tong/ERPNEXT/DEPLOY_PACKAGE/setup_consulting_workspace.py`**

Open that file, copy all the Python code, and paste it into the Frappe console.

### Step 4: Exit & Restart
```python
exit()
bench restart
```

## 📁 Files Ready for You

| File | Purpose |
|------|---------|
| `DEPLOY_PACKAGE/manual_deploy.md` | Full step-by-step guide |
| `DEPLOY_PACKAGE/setup_consulting_workspace.py` | Python code to copy-paste |
| `Consulting_Dashboard.html` | Desktop dashboard (use now!) |

## 🎯 After Deployment

1. Clear browser cache (Ctrl+Shift+Delete)
2. Hard refresh (Ctrl+F5)
3. Check left sidebar for "Consulting"

## 💡 Meanwhile

Use the **Consulting_Dashboard.html** file for instant access to all Consulting features!

---

**Need full details?** Read: `DEPLOY_PACKAGE/manual_deploy.md`
