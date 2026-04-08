#!/bin/bash
# Pre-flight Check Script for Consulting App Deployment
# This script verifies all prerequisites are met before deployment

# Don't exit on error - we want to see all check results
# set -e

echo "🚀 Consulting App - Pre-flight Check"
echo "===================================="
echo ""

# Color codes
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Counter
PASS=0
FAIL=0
WARN=0

# Helper functions
check_pass() {
    echo -e "${GREEN}✓ PASS${NC}: $1"
    ((PASS++))
}

check_fail() {
    echo -e "${RED}✗ FAIL${NC}: $1"
    ((FAIL++))
}

check_warn() {
    echo -e "${YELLOW}⚠ WARN${NC}: $1"
    ((WARN++))
}

echo "📋 Checking System Requirements"
echo "================================"
echo ""

# Check Python version
echo "1. Checking Python version..."
if command -v python3 &> /dev/null; then
    PYTHON_VERSION=$(python3 --version | awk '{print $2}')
    PYTHON_MAJOR=$(echo $PYTHON_VERSION | cut -d. -f1)
    PYTHON_MINOR=$(echo $PYTHON_VERSION | cut -d. -f2)

    if [ "$PYTHON_MAJOR" -ge 3 ] && [ "$PYTHON_MINOR" -ge 11 ]; then
        check_pass "Python $PYTHON_VERSION (required: 3.11+)"
    else
        check_fail "Python $PYTHON_VERSION (required: 3.11+)"
    fi
else
    check_fail "Python 3 not found"
fi

# Check MariaDB
echo ""
echo "2. Checking MariaDB..."
if command -v mysql &> /dev/null; then
    MYSQL_VERSION=$(mysql --version)
    check_pass "MariaDB installed: $MYSQL_VERSION"

    # Test connection
    if mysql -u root -proot -e "SELECT 1;" &> /dev/null; then
        check_pass "MariaDB connection successful"
    else
        check_fail "MariaDB connection failed (check credentials)"
    fi
else
    check_fail "MariaDB not found"
fi

# Check Redis
echo ""
echo "3. Checking Redis..."
if command -v redis-cli &> /dev/null; then
    REDIS_VERSION=$(redis-cli --version)
    check_pass "Redis installed: $REDIS_VERSION"

    # Test connection
    if redis-cli ping &> /dev/null; then
        check_pass "Redis connection successful (PONG)"
    else
        check_fail "Redis not responding"
    fi
else
    check_fail "Redis not found"
fi

# Check Node.js
echo ""
echo "4. Checking Node.js..."
if command -v node &> /dev/null; then
    NODE_VERSION=$(node --version)
    check_pass "Node.js installed: $NODE_VERSION"
else
    check_fail "Node.js not found"
fi

# Check Yarn
echo ""
echo "5. Checking Yarn..."
if command -v yarn &> /dev/null; then
    YARN_VERSION=$(yarn --version)
    check_pass "Yarn installed: $YARN_VERSION"
else
    check_fail "Yarn not found"
fi

# Check Frappe Bench
echo ""
echo "6. Checking Frappe Bench..."
if command -v bench &> /dev/null; then
    BENCH_VERSION=$(bench --version)
    check_pass "Frappe Bench installed: $BENCH_VERSION"
else
    check_fail "Frappe Bench not found (install with: pipx install frappe-bench)"
fi

echo ""
echo "📂 Checking Bench Structure"
echo "==========================="
echo ""

BENCH_PATH="/Users/tong/frappe-bench"

if [ -d "$BENCH_PATH" ]; then
    check_pass "Bench directory exists: $BENCH_PATH"
    cd "$BENCH_PATH"

    # Check apps directory
    if [ -d "apps" ]; then
        check_pass "Apps directory exists"

        # Check consulting_app
        if [ -d "apps/consulting_app" ]; then
            check_pass "Consulting App directory exists"

            # Check key files
            if [ -f "apps/consulting_app/consulting_app/__init__.py" ]; then
                check_pass "__init__.py exists"
            else
                check_fail "__init__.py missing"
            fi

            if [ -f "apps/consulting_app/consulting_app/hooks.py" ]; then
                check_pass "hooks.py exists"
            else
                check_fail "hooks.py missing"
            fi

            if [ -f "apps/consulting_app/consulting_app/install.py" ]; then
                check_pass "install.py exists"
            else
                check_fail "install.py missing"
            fi

            # Check DocTypes
            DOCTYPE_COUNT=$(find apps/consulting_app/consulting_app/doctype -maxdepth 1 -type d | wc -l)
            DOCTYPE_COUNT=$((DOCTYPE_COUNT - 1)) # Exclude parent directory
            if [ "$DOCTYPE_COUNT" -ge 5 ]; then
                check_pass "DocTypes created: $DOCTYPE_COUNT found"
            else
                check_warn "Only $DOCTYPE_COUNT DocTypes found (expected 5+)"
            fi

        else
            check_fail "Consulting App not found in apps/"
        fi
    else
        check_fail "Apps directory not found"
    fi

    # Check sites directory
    if [ -d "sites" ]; then
        check_pass "Sites directory exists"

        # Check if consulting.test exists
        if [ -d "sites/consulting.test" ]; then
            check_pass "Site 'consulting.test' exists"

            # Check site_config.json
            if [ -f "sites/consulting.test/site_config.json" ]; then
                check_pass "site_config.json exists"

                # Check Redis configuration
                if grep -q "redis_cache" sites/consulting.test/site_config.json; then
                    check_pass "Redis cache configured"
                else
                    check_warn "Redis cache not configured in site_config.json"
                fi
            else
                check_warn "site_config.json not found"
            fi

        else
            check_warn "Site 'consulting.test' not found (run: bench new-site consulting.test)"
        fi
    else
        check_fail "Sites directory not found"
    fi

else
    check_fail "Bench not found at $BENCH_PATH"
fi

echo ""
echo "📦 Checking VPS Deployment Package"
echo "==================================="
echo ""

TARBALL="/Users/tong/consulting_app_v1.0.tar.gz"

if [ -f "$TARBALL" ]; then
    check_pass "VPS package exists: $TARBALL"

    # Check file size
    SIZE=$(du -h "$TARBALL" | cut -f1)
    check_pass "Package size: $SIZE"

    # Test tar integrity
    if tar -tzf "$TARBALL" &> /dev/null; then
        check_pass "Package integrity verified"
    else
        check_fail "Package is corrupted"
    fi

    # List contents
    echo ""
    echo "Package contents:"
    tar -tzf "$TARBALL" | head -20
    echo "..."
else
    check_warn "VPS package not found (create with: cd /Users/tong && tar -czf consulting_app_v1.0.tar.gz frappe-bench/apps/consulting_app)"
fi

echo ""
echo "🔧 Checking Services"
echo "===================="
echo ""

# Check if MariaDB is running (mariadbd or mysqld)
if pgrep -x "mariadbd" > /dev/null || pgrep -x "mysqld" > /dev/null; then
    check_pass "MariaDB is running"
else
    check_fail "MariaDB is not running (start with: brew services start mariadb)"
fi

# Check if Redis is running
if pgrep -f "redis-server" > /dev/null; then
    check_pass "Redis is running"
else
    check_fail "Redis is not running (start with: brew services start redis)"
fi

echo ""
echo "🔌 VPS Connection Test"
echo "======================"
echo ""

# Check if SSH key exists
if [ -f "$HOME/.ssh/test" ]; then
    check_pass "SSH key exists: ~/.ssh/test"

    # Test SSH connection (will fail if key not added to agent)
    echo "Testing SSH connection to VPS..."
    if ssh -i ~/.ssh/test -o ConnectTimeout=5 -o BatchMode=yes root@135.181.107.76 "echo 'Connection successful'" 2>/dev/null; then
        check_pass "VPS SSH connection successful"
    else
        check_warn "VPS SSH connection failed (key may not be added to agent or VPS not ready)"
        echo "  Try: ssh-add ~/.ssh/test"
    fi
else
    check_warn "SSH key not found: ~/.ssh/test"
fi

echo ""
echo "📚 Documentation Check"
echo "======================"
echo ""

DOC_PATH="/Users/tong/ERPNEXT"

if [ -d "$DOC_PATH" ]; then
    if [ -f "$DOC_PATH/USER_MANUAL.md" ]; then
        check_pass "User Manual exists"
    else
        check_warn "User Manual not found"
    fi

    if [ -f "$DOC_PATH/DEPLOYMENT_GUIDE.md" ]; then
        check_pass "Deployment Guide exists"
    else
        check_warn "Deployment Guide not found"
    fi

    if [ -f "$DOC_PATH/TESTING_CHECKLIST.md" ]; then
        check_pass "Testing Checklist exists"
    else
        check_warn "Testing Checklist not found"
    fi

    if [ -f "$DOC_PATH/DEPLOY_VPS.sh" ]; then
        check_pass "Deployment Script exists"
    else
        check_warn "Deployment Script not found"
    fi
else
    check_warn "Documentation directory not found: $DOC_PATH"
fi

echo ""
echo "====================================="
echo "📊 SUMMARY"
echo "====================================="
echo ""
echo -e "${GREEN}PASSED: $PASS${NC}"
echo -e "${YELLOW}WARNINGS: $WARN${NC}"
echo -e "${RED}FAILED: $FAIL${NC}"
echo ""

if [ "$FAIL" -eq 0 ]; then
    echo -e "${GREEN}✓ All critical checks passed!${NC}"
    echo ""

    if [ "$WARN" -eq 0 ]; then
        echo -e "${GREEN}🎉 System is READY for deployment!${NC}"
        echo ""
        echo "Next steps:"
        echo "1. Test locally: bench start"
        echo "2. Access Desk: http://localhost:8000"
        echo "3. Deploy to VPS: follow DEPLOYMENT_GUIDE.md"
    else
        echo -e "${YELLOW}⚠ System is mostly ready, but check warnings above${NC}"
        echo ""
        echo "Recommended: Fix warnings before deployment"
    fi

    echo ""
    exit 0
else
    echo -e "${RED}✗ System is NOT ready for deployment${NC}"
    echo ""
    echo "Please fix the failed checks above before proceeding"
    echo ""
    exit 1
fi
