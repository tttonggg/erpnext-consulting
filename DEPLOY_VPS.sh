#!/bin/bash
# Deployment Script for Consulting App on VPS
# Run this on your VPS: 135.181.107.76

set -e

echo "🚀 Consulting App Deployment Script for VPS"
echo "=========================================="

# Variables
APP_NAME="consulting_app"
USER="501staff"
BENCH_PATH="/home/$USER/frappe-bench"
TARBALL="/root/${APP_NAME}_v1.0.tar.gz"

echo ""
echo "📋 Step 1: Extract app from tarball"
echo "======================================="
cd /root
tar -xzf ${APP_NAME}_v1.0.tar.gz

echo ""
echo "📋 Step 2: Check if Frappe Bench exists"
echo "==========================================="
if [ ! -d "/home/$USER" ]; then
    echo "❌ User home not found: /home/$USER"
    echo "Please create user first or specify correct path"
    exit 1
fi

echo "✅ User home exists: /home/$USER"

echo ""
echo "📋 Step 3: Check if bench exists"
echo "================================="
if [ ! -d "$BENCH_PATH" ]; then
    echo "⚠️  Bench not found at: $BENCH_PATH"
    echo "Please install Frappe Bench first:"
    echo "  wget https://raw.githubusercontent.com/frappe/bench/develop/install.py"
    echo "  python3 install.py --user"
    echo "  source ~/.local/bin/bench/env/bin/activate"
    echo "  bench init frappe-bench --frappe-branch version-15"
    echo ""
    echo "After that, re-run this script."
    exit 1
fi

echo "✅ Bench found at: $BENCH_PATH"

echo ""
echo "📋 Step 4: Copy app to bench"
echo "============================="
cp -r frappe-bench/apps/${APP_NAME} $BENCH_PATH/apps/
echo "✅ App copied successfully"

echo ""
echo "📋 Step 5: Install app in bench"
echo "================================"
cd $BENCH_PATH

# Install app (this will create DocTypes, etc.)
bench install-app ${APP_NAME}

echo ""
echo "📋 Step 6: Run migrations"
echo "========================="
bench --site [site_name] migrate

echo ""
echo "✅ Deployment completed!"
echo ""
echo "📝 Next Steps:"
echo "1. Configure Notification Settings (get Telegram Bot Token from @BotFather)"
echo "2. Set up User Notification Preferences for each user"
echo "3. Create a Project and start using the app"
echo ""
echo "🎉 Consulting App is ready to use!"
