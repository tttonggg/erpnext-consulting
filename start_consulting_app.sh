#!/bin/bash
# Consulting App - Local Production Startup Script
# Run this to start your production environment

echo "🚀 Starting Consulting App - Local Production"
echo "=============================================="
echo ""

BENCH_PATH="/Users/tong/frappe-bench"
cd $BENCH_PATH

# Check if bench is running
if pgrep -f "frappe" > /dev/null; then
    echo "⚠️  Frappe services are already running"
    echo "Stop them first with: bench stop"
    echo ""
    read -p "Press Enter to check status..."
    bench doctor
    exit 0
fi

echo "📋 Starting services..."
echo ""

# Start the bench
bench start

echo ""
echo "✅ Services starting..."
echo ""
echo "📝 Access Information:"
echo "======================="
echo "URL: http://consulting.test:8000"
echo "Login: Administrator"
echo "Password: admin"
echo ""
echo "⚠️  IMPORTANT: Change password on first login!"
echo ""
echo "📋 Next Steps:"
echo "1. Open browser: http://consulting.test:8000"
echo "2. Login with Administrator / admin"
echo "3. Change password immediately"
echo "4. Go to Consulting App > Notification Settings"
echo "5. Configure your notification channels"
echo ""
echo "📋 Useful Commands:"
echo "  - Check status: bench doctor"
echo "  - View logs: bench logs"
echo "  - Stop services: bench stop"
echo "  - Restart: bench restart"
echo ""
echo "📚 Documentation:"
echo "  - User Manual: /Users/tong/ERPNEXT/USER_MANUAL.md"
echo "  - Deployment Strategy: /Users/tong/ERPNEXT/PRODUCTION_DEPLOYMENT_FINAL.md"
echo ""
echo "🎉 Your Consulting App is ready!"
echo ""
