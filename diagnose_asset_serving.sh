#!/bin/bash

# Frontend Asset Serving Diagnostic Script for Frappe/ERPNext
# Run this script on the VPS to diagnose and fix asset serving issues

set -e

echo "========================================"
echo "Frappe/ERPNext Asset Serving Diagnostics"
echo "========================================"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

BENCH_PATH="/opt/consulting-bench"
SITE_NAME="consult.k56mm.uk"

echo "1. Checking if bench directory exists..."
if [ -d "$BENCH_PATH" ]; then
    echo -e "${GREEN}✓ Bench directory exists${NC}"
else
    echo -e "${RED}✗ Bench directory not found at $BENCH_PATH${NC}"
    exit 1
fi

cd "$BENCH_PATH"

echo ""
echo "2. Checking asset directories..."
ASSET_DIR="$BENCH_PATH/sites/$SITE_NAME/public/assets"
if [ -d "$ASSET_DIR" ]; then
    echo -e "${GREEN}✓ Asset directory exists${NC}"
    echo "   Contents:"
    ls -la "$ASSET_DIR" | head -20
else
    echo -e "${RED}✗ Asset directory not found at $ASSET_DIR${NC}"
    echo "   This indicates assets have not been built yet"
fi

echo ""
echo "3. Checking for compiled JS/CSS files..."
if [ -d "$ASSET_DIR" ]; then
    JS_COUNT=$(find "$ASSET_DIR" -name "*.js" | wc -l)
    CSS_COUNT=$(find "$ASSET_DIR" -name "*.css" | wc -l)
    echo "   JavaScript files: $JS_COUNT"
    echo "   CSS files: $CSS_COUNT"

    if [ "$JS_COUNT" -eq 0 ] || [ "$CSS_COUNT" -eq 0 ]; then
        echo -e "${YELLOW}⚠ Warning: Missing compiled assets${NC}"
    else
        echo -e "${GREEN}✓ Asset files found${NC}"
    fi
fi

echo ""
echo "4. Checking Frappe and ERPNext app directories..."
if [ -d "$BENCH_PATH/apps/frappe" ]; then
    echo -e "${GREEN}✓ Frappe app exists${NC}"
else
    echo -e "${RED}✗ Frappe app not found${NC}"
fi

if [ -d "$BENCH_PATH/apps/erpnext" ]; then
    echo -e "${GREEN}✓ ERPNext app exists${NC}"
else
    echo -e "${RED}✗ ERPNext app not found${NC}"
fi

echo ""
echo "5. Checking node modules for building..."
if [ -d "$BENCH_PATH/node_modules" ]; then
    echo -e "${GREEN}✓ Node modules installed${NC}"
else
    echo -e "${YELLOW}⚠ Node modules not found${NC}"
fi

echo ""
echo "6. Testing asset accessibility via curl..."
echo "   Testing CSS asset..."
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" -H "Host: $SITE_NAME" http://127.0.0.1:8001/assets/frappe/dist/css/frappe-web.css)
echo "   HTTP Status: $HTTP_CODE"
if [ "$HTTP_CODE" == "200" ]; then
    echo -e "${GREEN}✓ CSS asset accessible${NC}"
else
    echo -e "${RED}✗ CSS asset not accessible (HTTP $HTTP_CODE)${NC}"
fi

echo ""
echo "   Testing JS asset..."
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" -H "Host: $SITE_NAME" http://127.0.0.1:8001/assets/frappe/dist/js/frappe-web.min.js)
echo "   HTTP Status: $HTTP_CODE"
if [ "$HTTP_CODE" == "200" ]; then
    echo -e "${GREEN}✓ JS asset accessible${NC}"
else
    echo -e "${RED}✗ JS asset not accessible (HTTP $HTTP_CODE)${NC}"
fi

echo ""
echo "7. Checking nginx configuration..."
if [ -f "/etc/nginx/sites-available/$SITE_NAME" ] || [ -f "/etc/nginx/conf.d/$SITE_NAME.conf" ]; then
    echo -e "${GREEN}✓ Nginx configuration exists${NC}"
    echo "   Nginx configuration for static assets:"
    grep -A 10 "location /assets" /etc/nginx/sites-available/$SITE_NAME 2>/dev/null || \
    grep -A 10 "location /assets" /etc/nginx/conf.d/$SITE_NAME.conf 2>/dev/null || \
    echo "   No specific /assets location found in nginx config"
else
    echo -e "${YELLOW}⚠ No specific nginx config found for site${NC}"
fi

echo ""
echo "8. Checking file permissions..."
if [ -d "$ASSET_DIR" ]; then
    PERMS=$(stat -c "%a" "$ASSET_DIR" 2>/dev/null || stat -f "%A" "$ASSET_DIR")
    echo "   Asset directory permissions: $PERMS"
    OWNER=$(stat -c "%U:%G" "$ASSET_DIR" 2>/dev/null || stat -f "%Su:%Sg" "$ASSET_DIR")
    echo "   Asset directory ownership: $OWNER"

    # Check if frappe user can read
    if [ -r "$ASSET_DIR" ]; then
        echo -e "${GREEN}✓ Asset directory is readable${NC}"
    else
        echo -e "${RED}✗ Asset directory is not readable${NC}"
    fi
fi

echo ""
echo "9. Checking Frappe service status..."
if systemctl is-active --quiet frappe-consult; then
    echo -e "${GREEN}✓ Frappe service is running${NC}"
else
    echo -e "${RED}✗ Frappe service is not running${NC}"
fi

echo ""
echo "10. Checking for build artifacts..."
if [ -f "$BENCH_PATH/apps/frappe/frappe/build.json" ]; then
    echo -e "${GREEN}✓ Build artifacts found${NC}"
else
    echo -e "${YELLOW}⚠ No build artifacts found${NC}"
fi

echo ""
echo "========================================"
echo "Diagnostic Complete"
echo "========================================"
echo ""
echo "Next steps based on diagnostics:"
echo "1. If assets are missing: Run 'bench build'"
echo "2. If permissions are wrong: Fix with chown/chmod"
echo "3. If nginx config is wrong: Update nginx configuration"
echo "4. If service is down: Restart with systemctl"
