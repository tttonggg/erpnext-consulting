#!/bin/bash

# Setup Consulting Module Workspace Navigation for Frappe v15
# This script configures the Consulting module to appear in the left sidebar

set -e

echo "🔧 Setting up Consulting Module Workspace Navigation..."

BENCH_PATH="/opt/consulting-bench"
SITE_NAME="consult.k56mm.uk"

# Navigate to bench directory
cd "$BENCH_PATH" || exit 1

echo "📋 Creating workspace configuration for Consulting module..."

# Use bench console to create workspace configuration
bench --site "$SITE_NAME" execute "
import frappe
from frappe.desk.doctype.workspace.workspace import create_workspace
from frappe.modules.import_file import import_files

# Create Consulting workspace
try:
    # Check if workspace already exists
    if not frappe.db.exists('Workspace', 'Consulting'):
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
        print('✅ Workspace created successfully')
    else:
        workspace = frappe.get_doc('Workspace', 'Consulting')
        workspace.is_standard = 1
        workspace.public = 1
        workspace.save()
        print('✅ Workspace updated successfully')

    # Clear cache to ensure changes take effect
    frappe.clear_cache()
    print('✅ Cache cleared')

except Exception as e:
    print(f'❌ Error creating workspace: {str(e)}')
    raise
"

echo "🔄 Restarting Frappe services..."
bench restart

echo "✨ Consulting module workspace configuration complete!"
echo ""
echo "📍 Next steps:"
echo "1. Clear your browser cache"
echo "2. Refresh https://consult.k56mm.uk"
echo "3. Look for 'Consulting' in the left sidebar"
echo ""
echo "🔍 If it still doesn't appear:"
echo "- Press '/' and type 'Consulting'"
echo "- Or navigate directly to https://consult.k56mm.uk/app/consulting-client"
