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

except Exception as e:
    print(f"\n❌ Error: {str(e)}")
    import traceback
    traceback.print_exc()
    raise
