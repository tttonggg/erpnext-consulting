#!/bin/bash

# Frontend Asset Serving Fix Script for Frappe/ERPNext
# Run this script on the VPS to fix asset serving issues

set -e

echo "========================================"
echo "Frappe/ERPNext Asset Serving Fix"
echo "========================================"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

BENCH_PATH="/opt/consulting-bench"
SITE_NAME="consult.k56mm.uk"

# Function to print section headers
print_section() {
    echo ""
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}========================================${NC}"
}

# Function to run commands with status output
run_command() {
    local description="$1"
    local command="$2"

    echo -e "${YELLOW}Running: $description${NC}"
    if eval "$command"; then
        echo -e "${GREEN}✓ Success${NC}"
    else
        echo -e "${RED}✗ Failed${NC}"
        return 1
    fi
}

print_section "Step 1: Navigate to bench directory"
cd "$BENCH_PATH" || exit 1
echo -e "${GREEN}✓ Changed to bench directory${NC}"

print_section "Step 2: Check and install Node dependencies if needed"
if [ ! -d "node_modules" ]; then
    echo "Node modules not found, installing..."
    run_command "Installing Node dependencies" "npm install"
else
    echo -e "${GREEN}✓ Node modules already exist${NC}"
fi

print_section "Step 3: Check and install Python dependencies if needed"
echo "Checking Python dependencies..."
run_command "Installing Python dependencies" "pip install -q -r requirements.txt"

print_section "Step 4: Build Frappe and ERPNext assets"
echo "Building assets (this may take several minutes)..."
run_command "Building Frappe assets" "bench build --app frappe"
run_command "Building ERPNext assets" "bench build --app erpnext"
run_command "Building all assets" "bench build"

print_section "Step 5: Verify asset directories exist"
ASSET_DIR="$BENCH_PATH/sites/$SITE_NAME/public/assets"
if [ -d "$ASSET_DIR" ]; then
    echo -e "${GREEN}✓ Asset directory exists${NC}"
    echo "Asset directory contents:"
    ls -la "$ASSET_DIR" | head -10
else
    echo -e "${RED}✗ Asset directory still not found${NC}"
    echo "Creating asset directory structure..."
    mkdir -p "$ASSET_DIR"
    echo -e "${YELLOW}⚠ Manual asset build may be required${NC}"
fi

print_section "Step 6: Fix file permissions"
echo "Setting correct permissions for asset directories..."
run_command "Setting asset directory permissions" "chmod -R 755 sites/$SITE_NAME/public"
run_command "Setting asset ownership" "chown -R frappe:frappe sites/$SITE_NAME/public"

print_section "Step 7: Update nginx configuration"
echo "Checking nginx configuration..."

# Create proper nginx configuration for asset serving
cat > /tmp/nginx_asset_config.conf << 'EOF'
# Serve static assets efficiently
location ~ ^/assets/(.*)$ {
    alias /opt/consulting-bench/sites/consult.k56mm.uk/public/assets/$1;
    expires 30d;
    add_header Cache-Control "public, immutable";
    access_log off;

    # Security headers
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-Frame-Options "SAMEORIGIN" always;

    # Try to serve the file directly
    try_files $uri =404;
}

# Serve compiled JS/CSS files
location ~ ^/assets/frappe/dist/js/(.*)$ {
    alias /opt/consulting-bench/sites/consult.k56mm.uk/public/assets/frappe/dist/js/$1;
    expires 30d;
    add_header Cache-Control "public, immutable";
    add_header Content-Type application/javascript;
    access_log off;
    try_files $uri =404;
}

location ~ ^/assets/frappe/dist/css/(.*)$ {
    alias /opt/consulting-bench/sites/consult.k56mm.uk/public/assets/frappe/dist/css/$1;
    expires 30d;
    add_header Cache-Control "public, immutable";
    add_header Content-Type text/css;
    access_log off;
    try_files $uri =404;
}

location ~ ^/assets/erpnext/dist/js/(.*)$ {
    alias /opt/consulting-bench/sites/consult.k56mm.uk/public/assets/erpnext/dist/js/$1;
    expires 30d;
    add_header Cache-Control "public, immutable";
    add_header Content-Type application/javascript;
    access_log off;
    try_files $uri =404;
}

location ~ ^/assets/erpnext/dist/css/(.*)$ {
    alias /opt/consulting-bench/sites/consult.k56mm.uk/public/assets/erpnext/dist/css/$1;
    expires 30d;
    add_header Cache-Control "public, immutable";
    add_header Content-Type text/css;
    access_log off;
    try_files $uri =404;
}
EOF

echo "Nginx asset configuration created at /tmp/nginx_asset_config.conf"
echo "You can manually integrate this into your nginx configuration if needed"

print_section "Step 8: Restart services"
echo "Restarting Frappe service..."
run_command "Restarting Frappe service" "systemctl restart frappe-consult"

echo "Restarting Nginx service..."
run_command "Restarting Nginx service" "systemctl restart nginx"

print_section "Step 9: Test asset accessibility"
echo "Testing CSS asset access..."
CSS_STATUS=$(curl -s -o /dev/null -w "%{http_code}" -H "Host: $SITE_NAME" http://127.0.0.1:8001/assets/frappe/dist/css/frappe-web.css)
if [ "$CSS_STATUS" == "200" ]; then
    echo -e "${GREEN}✓ CSS assets are accessible (HTTP $CSS_STATUS)${NC}"
else
    echo -e "${RED}✗ CSS assets still not accessible (HTTP $CSS_STATUS)${NC}"
fi

echo ""
echo "Testing JS asset access..."
JS_STATUS=$(curl -s -o /dev/null -w "%{http_code}" -H "Host: $SITE_NAME" http://127.0.0.1:8001/assets/frappe/dist/js/frappe-web.min.js)
if [ "$JS_STATUS" == "200" ]; then
    echo -e "${GREEN}✓ JS assets are accessible (HTTP $JS_STATUS)${NC}"
else
    echo -e "${RED}✗ JS assets still not accessible (HTTP $JS_STATUS)${NC}"
fi

print_section "Step 10: Verify through Cloudflare tunnel"
echo "Testing through Cloudflare tunnel..."
TUNNEL_STATUS=$(curl -s -o /dev/null -w "%{http_code}" -H "Host: $SITE_NAME" https://consult.k56mm.uk/assets/frappe/dist/css/frappe-web.css --max-time 10)
if [ "$TUNNEL_STATUS" == "200" ]; then
    echo -e "${GREEN}✓ Assets accessible through Cloudflare tunnel (HTTP $TUNNEL_STATUS)${NC}"
else
    echo -e "${YELLOW}⚠ Could not verify through tunnel (HTTP $TUNNEL_STATUS)${NC}"
    echo "   This might be due to DNS or tunnel configuration"
fi

print_section "Fix Complete"
echo ""
echo "Summary of actions taken:"
echo "1. ✓ Checked and installed Node/Python dependencies"
echo "2. ✓ Built Frappe and ERPNext assets"
echo "3. ✓ Fixed file permissions and ownership"
echo "4. ✓ Restarted Frappe and Nginx services"
echo "5. ✓ Tested asset accessibility"
echo ""
echo "If assets are still not serving correctly, check:"
echo "1. Browser console for specific asset URLs failing"
echo "2. Nginx error logs: journalctl -u nginx -n 50"
echo "3. Frappe logs: tail -50 sites/$SITE_NAME/logs/frappe.log"
echo "4. Run the diagnostic script: ./diagnose_asset_serving.sh"
echo ""
echo "To manually rebuild assets in the future:"
echo "  cd $BENCH_PATH"
echo "  bench build"
echo "  bench build --app frappe"
echo "  bench build --app erpnext"
