# Consulting Module Sidebar Navigation Setup Guide

## 🎯 Overview
This guide provides multiple methods to make the Consulting module appear in the left sidebar navigation at https://consult.k56mm.uk

## 📋 Method 1: Workspace Configuration (Recommended)

Run this on your production server via SSH:

```bash
# SSH into your VPS
ssh root@consult.k56mm.uk

# Upload and run the workspace setup script
cd /opt/consulting-bench
bench --site consult.k56mm.uk console

# Then paste this Python code in the console:
import frappe
from frappe.desk.doctype.workspace.workspace import create_workspace

# Create Consulting workspace
workspace = frappe.get_doc({
    'doctype': 'Workspace',
    'name': 'Consulting',
    'module': 'Consulting',
    'label': 'Consulting',
    'icon': 'briefcase',
    'color': '#2C3E50',
    'is_standard': 1,
    'public': 1,
    'links': [
        {
            'label': 'Clients',
            'link_to': 'Consulting Client',
            'link_type': 'DocType',
            'icon': 'users'
        },
        {
            'label': 'Projects',
            'link_to': 'Consulting Project',
            'link_type': 'DocType',
            'icon': 'folder-open'
        },
        {
            'label': 'Timesheets',
            'link_to': 'Consulting Timesheet',
            'link_type': 'DocType',
            'icon': 'clock'
        },
        {
            'label': 'Invoices',
            'link_to': 'Consulting Invoice',
            'link_type': 'DocType',
            'icon': 'file'
        },
        {
            'label': 'Time Entries',
            'link_to': 'Consulting Time Entry',
            'link_type': 'DocType',
            'icon': 'watch'
        },
        {
            'label': 'Dashboard',
            'link_to': 'Project Dashboard',
            'link_type': 'DocType',
            'icon': 'dashboard'
        },
        {
            'label': 'Reports',
            'link_to': 'Consulting Report',
            'link_type': 'DocType',
            'icon': 'chart'
        }
    ],
    'shortcuts': [
        {
            'label': 'New Client',
            'link_to': 'Consulting Client',
            'icon': 'plus'
        },
        {
            'label': 'New Project',
            'link_to': 'Consulting Project',
            'icon': 'plus'
        },
        {
            'label': 'New Timesheet',
            'link_to': 'Consulting Timesheet',
            'icon': 'plus'
        }
    ]
})
workspace.insert()
frappe.clear_cache()
print('✅ Workspace created successfully!')
```

## 🔧 Method 2: Direct Menu Configuration

```bash
# SSH into server
ssh root@consult.k56mm.uk

# Access bench console
cd /opt/consulting-bench
bench --site consult.k56mm.uk console

# Run this Python code:
import frappe

# Update DocType modules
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
        print(f'✅ {doctype} updated')

frappe.clear_cache()
print('✅ Cache cleared - Restart bench')
exit()

# Restart bench
bench restart
```

## 🚀 Method 3: Quick Deploy Script

If you have the setup scripts available:

```bash
# Upload script to server first, then:
ssh root@consult.k56mm.uk
cd /opt/consulting-bench
bash setup_consulting_workspace.sh
# OR
bash add_consulting_to_menu.sh
```

## 📱 Method 4: Desktop Shortcut (Alternative)

Save the HTML file below as `Consulting.html` on your desktop:

```html
<!DOCTYPE html>
<html>
<head>
    <title>Consulting Dashboard</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            margin: 0;
            padding: 20px;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
        }
        .container {
            background: white;
            border-radius: 10px;
            padding: 30px;
            box-shadow: 0 10px 40px rgba(0,0,0,0.2);
            max-width: 800px;
        }
        h1 {
            color: #2C3E50;
            text-align: center;
        }
        .grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 15px;
            margin-top: 20px;
        }
        .card {
            background: #f8f9fa;
            border: 2px solid #e9ecef;
            border-radius: 8px;
            padding: 15px;
            text-align: center;
            transition: all 0.3s;
            cursor: pointer;
            text-decoration: none;
            color: inherit;
            display: block;
        }
        .card:hover {
            background: #e9ecef;
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(0,0,0,0.1);
        }
        .icon {
            font-size: 24px;
            margin-bottom: 10px;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>🎯 Consulting Module Dashboard</h1>
        <div class="grid">
            <a href="https://consult.k56mm.uk/app/consulting-client" class="card">
                <div class="icon">👥</div>
                <div><strong>Clients</strong></div>
            </a>
            <a href="https://consult.k56mm.uk/app/consulting-project" class="card">
                <div class="icon">📁</div>
                <div><strong>Projects</strong></div>
            </a>
            <a href="https://consult.k56mm.uk/app/consulting-timesheet" class="card">
                <div class="icon">⏰</div>
                <div><strong>Timesheets</strong></div>
            </a>
            <a href="https://consult.k56mm.uk/app/consulting-invoice" class="card">
                <div class="icon">📄</div>
                <div><strong>Invoices</strong></div>
            </a>
            <a href="https://consult.k56mm.uk/app/consulting-time-entry" class="card">
                <div class="icon">⌚</div>
                <div><strong>Time Entries</strong></div>
            </a>
            <a href="https://consult.k56mm.uk/app/project-dashboard" class="card">
                <div class="icon">📊</div>
                <div><strong>Dashboard</strong></div>
            </a>
            <a href="https://consult.k56mm.uk/app/consulting-report" class="card">
                <div class="icon">📈</div>
                <div><strong>Reports</strong></div>
            </a>
        </div>
    </div>
</body>
</html>
```

## ✅ Verification Steps

After applying any method:

1. **Clear browser cache** (Ctrl+Shift+Delete or Cmd+Shift+Delete)
2. **Hard refresh** the page (Ctrl+F5 or Cmd+Shift+R)
3. **Check left sidebar** for "Consulting" section
4. **If not visible**, use the search bar: Press `/` and type "Consulting"

## 🔍 Troubleshooting

If Consulting still doesn't appear in the sidebar:

1. **Check Frappe version**: `bench version` (should be v15.x)
2. **Clear all caches**:
   ```bash
   bench clear-cache
   bench migrate
   bench restart
   ```
3. **Verify DocTypes exist**:
   ```bash
   bench --site consult.k56mm.uk console
   >>> frappe.db.get_list('DocType', filters={'module': 'Consulting'})
   ```
4. **Check user permissions**: Ensure your user has access to Consulting DocTypes

## 💡 Alternative: Browser Bookmarks

As a reliable fallback, create browser bookmarks:

1. **Open** any Consulting page (e.g., https://consult.k56mm.uk/app/consulting-client)
2. **Press Ctrl+D** (Cmd+D on Mac) to bookmark
3. **Organize** in a "Consulting" folder in your bookmarks bar

This gives you instant one-click access to all Consulting features!

## 📞 Support

If you need assistance, run the health check:
```bash
bash /Users/tong/ERPNEXT/test_consulting_app.sh
```

This will verify all Consulting features are working correctly.
