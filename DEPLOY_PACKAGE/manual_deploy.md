# Manual Deployment Instructions

## 🚀 Deploy Consulting Sidebar Fix to VPS

Since SSH access is restricted from this location, you'll need to deploy this manually to your VPS.

## 📋 Method 1: Copy-Paste in Frappe Console (Easiest)

### Step 1: Access your VPS
```bash
ssh root@consult.k56mm.uk
```

### Step 2: Open Frappe console
```bash
cd /opt/consulting-bench
bench --site consult.k56mm.uk console
```

### Step 3: Copy and paste this Python code:

```python
import frappe

print("🔧 Setting up Consulting workspace...")

try:
    # Check if workspace already exists
    if frappe.db.exists('Workspace', 'Consulting'):
        workspace = frappe.get_doc('Workspace', 'Consulting')
        print("📋 Updating existing workspace...")
    else:
        workspace = frappe.get_doc({
            'doctype': 'Workspace',
            'workspace_name': 'Consulting',
            'label': 'Consulting',
            'icon': 'briefcase',
            'color': '#2C3E50',
            'module': 'Consulting',
            'is_standard': 1,
            'public': 1
        })
        print("📋 Creating new workspace...")

    # Add links to workspace
    links_data = [
        {
            'label': 'Clients',
            'link_to': 'Consulting Client',
            'link_type': 'DocType',
            'icon': 'users',
            'description': 'Manage client database'
        },
        {
            'label': 'Projects',
            'link_to': 'Consulting Project',
            'link_type': 'DocType',
            'icon': 'folder-open',
            'description': 'Track consulting projects'
        },
        {
            'label': 'Timesheets',
            'link_to': 'Consulting Timesheet',
            'link_type': 'DocType',
            'icon': 'clock',
            'description': 'Weekly time tracking'
        },
        {
            'label': 'Invoices',
            'link_to': 'Consulting Invoice',
            'link_type': 'DocType',
            'icon': 'file',
            'description': 'Generate client invoices'
        },
        {
            'label': 'Time Entries',
            'link_to': 'Consulting Time Entry',
            'link_type': 'DocType',
            'icon': 'watch',
            'description': 'Detailed time tracking'
        },
        {
            'label': 'Dashboard',
            'link_to': 'Project Dashboard',
            'link_type': 'DocType',
            'icon': 'dashboard',
            'description': 'Project analytics'
        },
        {
            'label': 'Reports',
            'link_to': 'Consulting Report',
            'link_type': 'DocType',
            'icon': 'chart',
            'description': 'Business reports'
        }
    ]

    # Clear existing links and add new ones
    workspace.links = []
    for link_data in links_data:
        if frappe.db.exists('DocType', link_data['link_to']):
            workspace.append('links', link_data)
            print(f"  ✅ Added {link_data['label']}")
        else:
            print(f"  ⚠️  Skipped {link_data['label']} (DocType not found)")

    # Add shortcuts
    workspace.shortcuts = []
    shortcuts_data = [
        {
            'label': 'New Client',
            'link_to': 'Consulting Client',
            'link_type': 'DocType',
            'icon': 'plus'
        },
        {
            'label': 'New Project',
            'link_to': 'Consulting Project',
            'link_type': 'DocType',
            'icon': 'plus'
        },
        {
            'label': 'New Timesheet',
            'link_to': 'Consulting Timesheet',
            'link_type': 'DocType',
            'icon': 'plus'
        }
    ]

    for shortcut_data in shortcuts_data:
        if frappe.db.exists('DocType', shortcut_data['link_to']):
            workspace.append('shortcuts', shortcut_data)
            print(f"  ✅ Added {shortcut_data['label']} shortcut")

    # Save workspace
    workspace.save()
    print("✅ Workspace saved successfully")

    # Update DocType modules
    print("\n🔧 Updating DocType modules...")
    doctypes = [
        'Consulting Client',
        'Consulting Project',
        'Consulting Timesheet',
        'Consulting Invoice',
        'Consulting Time Entry',
        'Project Dashboard',
        'Consulting Report'
    ]

    for doctype in doctypes:
        if frappe.db.exists('DocType', doctype):
            frappe.db.set_value('DocType', doctype, 'module', 'Consulting')
            print(f"  ✅ {doctype}")
        else:
            print(f"  ⚠️  {doctype} not found")

    # Clear all caches
    print("\n🔄 Clearing caches...")
    frappe.clear_cache()
    print("✅ Cache cleared")

    print("\n✨ Setup complete!")
    print("\n📱 Next steps:")
    print("  1. Clear your browser cache (Ctrl+Shift+Delete)")
    print("  2. Hard refresh the page (Ctrl+F5)")
    print("  3. Check the left sidebar for 'Consulting' section")

except Exception as e:
    print(f"\n❌ Error: {str(e)}")
    import traceback
    traceback.print_exc()
```

### Step 4: Exit console and restart
```python
exit()
```

```bash
bench restart
```

## 📋 Method 2: Upload Script File

If you prefer to upload a file:

### From your local machine:
```bash
scp /tmp/setup_consulting_workspace.py root@consult.k56mm.uk:/tmp/
```

### Then on VPS:
```bash
cd /opt/consulting-bench
bench --site consult.k56mm.uk execute /tmp/setup_consulting_workspace.py
bench restart
```

## ✅ Verification

After deployment:

1. **Clear browser cache** (Ctrl+Shift+Delete)
2. **Hard refresh** (Ctrl+F5 or Cmd+Shift+R)
3. **Check left sidebar** for "Consulting"
4. **Alternative:** Press `/` and type "Consulting"

## 🎯 Expected Output

When successful, you should see:
```
🔧 Setting up Consulting workspace...
📋 Creating new workspace...
  ✅ Added Clients
  ✅ Added Projects
  ✅ Added Timesheets
  ✅ Added Invoices
  ✅ Added Time Entries
  ✅ Added Dashboard
  ✅ Added Reports
  ✅ Added New Client shortcut
  ✅ Added New Project shortcut
  ✅ Added New Timesheet shortcut
✅ Workspace saved successfully

🔧 Updating DocType modules...
  ✅ Consulting Client
  ✅ Consulting Project
  ✅ Consulting Timesheet
  ✅ Consulting Invoice
  ✅ Consulting Time Entry
  ✅ Project Dashboard
  ✅ Consulting Report

🔄 Clearing caches...
✅ Cache cleared

✨ Setup complete!
```

## 💡 Alternative: Use Desktop Dashboard

While server-side fix is pending, continue using the **Consulting_Dashboard.html** file for instant access to all Consulting features!

## 🔧 Troubleshooting

If you see errors:
1. Make sure you're in the correct directory: `/opt/consulting-bench`
2. Verify site name: `bench --site consult.k56mm.uk doctor`
3. Check if Python code is complete (no truncation)
4. Try clearing cache manually: `bench clear-cache`
5. Restart services: `bench restart`

## 📞 Still Need Help?

Check the full documentation:
- `/Users/tong/ERPNEXT/SIDEBAR_NAVIGATION_SOLUTION.md`
- `/Users/tong/ERPNEXT/CONSULTING_SIDEBAR_FIX.md`
