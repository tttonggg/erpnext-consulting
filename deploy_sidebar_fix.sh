#!/bin/bash

# Deploy Consulting Module Sidebar Fix to Production Server
# This script uploads and executes the workspace configuration

set -e

echo "🚀 Consulting Module Sidebar Fix Deployment"
echo "=========================================="
echo ""

# Configuration
SERVER="root@consult.k56mm.uk"
BENCH_PATH="/opt/consulting-bench"
SITE_NAME="consult.k56mm.uk"

echo "📡 This script will connect to your production server and configure the Consulting module navigation."
echo ""
echo "🔧 What it will do:"
echo "  1. Connect to $SERVER"
echo "  2. Create workspace configuration for Consulting module"
echo "  3. Add Consulting to the navigation menu"
echo "  4. Clear caches and restart services"
echo ""
read -p "Continue? (y/n) " -n 1 -r
echo ""
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "❌ Deployment cancelled"
    exit 1
fi

echo ""
echo "🔌 Connecting to production server..."
echo ""

# Create the Python script to run on the server
cat > /tmp/setup_consulting_workspace.py << 'EOF'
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
    print("  4. If not visible, press '/' and type 'Consulting'")

except Exception as e:
    print(f"\n❌ Error: {str(e)}")
    import traceback
    traceback.print_exc()
    raise
EOF

# Upload and execute on server
echo "📤 Uploading configuration script..."
scp /tmp/setup_consulting_workspace.py $SERVER:/tmp/

echo "🔧 Executing configuration on server..."
ssh $SERVER << 'ENDSSH'
cd /opt/consulting-bench

echo "📋 Running workspace configuration..."
bench --site consult.k56mm.uk execute /tmp/setup_consulting_workspace.py

echo ""
echo "🔄 Restarting Frappe services..."
bench restart

echo ""
echo "🧹 Cleanup..."
rm /tmp/setup_consulting_workspace.py

echo "✅ Deployment complete!"
ENDSSH

echo ""
echo "🎉 Deployment successful!"
echo ""
echo "📱 Verification steps:"
echo "  1. Open https://consult.k56mm.uk in your browser"
echo "  2. Clear browser cache (Ctrl+Shift+Delete)"
echo "  3. Hard refresh (Ctrl+F5 or Cmd+Shift+R)"
echo "  4. Look for 'Consulting' in the left sidebar"
echo ""
echo "🔍 If still not visible:"
echo "  - Press '/' and type 'Consulting'"
echo "  - Use the Consulting_Dashboard.html file for quick access"
echo "  - Check browser console for any errors"
