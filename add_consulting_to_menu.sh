#!/bin/bash

# Add Consulting Module to Frappe Menu Navigation
# This script adds the Consulting module to the top-level navigation menu

set -e

echo "🔧 Adding Consulting module to navigation menu..."

BENCH_PATH="/opt/consulting-bench"
SITE_NAME="consult.k56mm.uk"

# Navigate to bench directory
cd "$BENCH_PATH" || exit 1

echo "📋 Configuring menu items..."

# Use bench console to add menu configuration
bench --site "$SITE_NAME" execute "
import frappe

# Add Consulting module to the menu
try:
    # Check if menu item already exists
    menu_items = frappe.db.get_list('Module Def', filters={'module_name': 'Consulting'}, fields=['name'])

    if not menu_items:
        # Create module definition if it doesn't exist
        module = frappe.get_doc({
            'doctype': 'Module Def',
            'module_name': 'Consulting',
            'app_name': 'consulting_app',
            'icon': 'briefcase',
            'color': '#2C3E50'
        })
        module.insert()
        print('✅ Module definition created')
    else:
        print('✅ Module definition already exists')

    # Add menu items for each DocType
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
        # Check if DocType exists
        if frappe.db.exists('DocType', doctype):
            # Update module for DocType
            frappe.db.set_value('DocType', doctype, 'module', 'Consulting')
            print(f'✅ {doctype} added to Consulting module')
        else:
            print(f'⚠️  {doctype} not found')

    # Clear cache
    frappe.clear_cache()
    print('✅ Cache cleared')

    # Rebuild menu
    frappe.get_doc('Portal Menu').save()
    print('✅ Menu rebuilt')

except Exception as e:
    print(f'❌ Error: {str(e)}')
    import traceback
    traceback.print_exc()
    raise
"

echo "🔄 Restarting services..."
bench restart

echo "✨ Menu configuration complete!"
echo ""
echo "📱 Check the left sidebar for 'Consulting' section"
