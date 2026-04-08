#!/bin/bash

# Automated Testing Script for Consulting App
# URL: https://consult.k56mm.uk
# This script tests all major functionality automatically

set -e

BASE_URL="https://consult.k56mm.uk"
COOKIE_FILE="/tmp/consulting_cookies.txt"
TEST_RESULTS="/tmp/consulting_test_results_$(date +%Y%m%d_%H%M%S).log"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Test counter
TESTS_PASSED=0
TESTS_FAILED=0

# Logging function
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$TEST_RESULTS"
}

# Test function
test_function() {
    local test_name="$1"
    local test_command="$2"

    log "Testing: $test_name"

    if eval "$test_command" >> "$TEST_RESULTS" 2>&1; then
        echo -e "${GREEN}✓ PASS${NC}: $test_name"
        ((TESTS_PASSED++))
        return 0
    else
        echo -e "${RED}✗ FAIL${NC}: $test_name"
        ((TESTS_FAILED++))
        return 1
    fi
}

# Cleanup function
cleanup() {
    rm -f "$COOKIE_FILE"
    log "Cleanup completed"
}

trap cleanup EXIT

echo "========================================"
echo "Consulting App Automated Testing"
echo "URL: $BASE_URL"
echo "Started: $(date)"
echo "========================================"
echo ""

# 1. BASE URL TEST
log "Test 1: Base URL accessibility"
test_function "Base URL is accessible" "curl -s -o /dev/null -w '%{http_code}' $BASE_URL | grep 200"

# 2. LOGIN TEST
log "Test 2: User Authentication"
LOGIN_RESPONSE=$(curl -s "$BASE_URL/api/method/login" \
    -d "usr=Administrator&pwd=admin123" \
    -c "$COOKIE_FILE")

if echo "$LOGIN_RESPONSE" | grep -q "Logged In"; then
    echo -e "${GREEN}✓ PASS${NC}: User authentication successful"
    ((TESTS_PASSED++))
else
    echo -e "${RED}✗ FAIL${NC}: User authentication failed"
    ((TESTS_FAILED++))
fi

# 3. API PING TEST
log "Test 3: API Health Check"
test_function "API ping endpoint" "curl -s '$BASE_URL/api/method/ping' -b '$COOKIE_FILE' | grep pong"

# 4. CONSULTING CLIENT PAGE TEST
log "Test 4: Consulting Client Page Access"
test_function "Consulting Client page loads" "curl -s -o /dev/null -w '%{http_code}' '$BASE_URL/app/consulting-client' -b '$COOKIE_FILE' | grep 200"

# 5. CONSULTING PROJECT PAGE TEST
log "Test 5: Consulting Project Page Access"
test_function "Consulting Project page loads" "curl -s -o /dev/null -w '%{http_code}' '$BASE_URL/app/consulting-project' -b '$COOKIE_FILE' | grep 200"

# 6. PROJECT DASHBOARD TEST
log "Test 6: Project Dashboard Access"
test_function "Project Dashboard loads" "curl -s -o /dev/null -w '%{http_code}' '$BASE_URL/app/project-dashboard' -b '$COOKIE_FILE' | grep 200"

# 7. TIMESHEET PAGE TEST
log "Test 7: Timesheet Page Access"
test_function "Timesheet page loads" "curl -s -o /dev/null -w '%{http_code}' '$BASE_URL/app/consulting-timesheet' -b '$COOKIE_FILE' | grep 200"

# 8. INVOICE PAGE TEST
log "Test 8: Invoice Page Access"
test_function "Invoice page loads" "curl -s -o /dev/null -w '%{http_code}' '$BASE_URL/app/consulting-invoice' -b '$COOKIE_FILE' | grep 200"

# 9. STATIC ASSETS TEST
log "Test 9: Static Assets Loading"
test_function "CSS assets load" "curl -s -o /dev/null -w '%{http_code}' '$BASE_URL/assets/frappe/dist/css/website.bundle.FYGYF7XU.css' | grep 200"

# 10. CREATE CLIENT TEST (DRY RUN)
log "Test 10: Client Creation API"
CREATE_RESPONSE=$(curl -s "$BASE_URL/api/method/frappe.desk.form.load" \
    -b "$COOKIE_FILE" \
    -d "doctype=Consulting Client")

if echo "$CREATE_RESPONSE" | grep -q "Consulting Client"; then
    echo -e "${GREEN}✓ PASS${NC}: Client creation form loads"
    ((TESTS_PASSED++))
else
    echo -e "${YELLOW}⚠ WARNING${NC}: Client creation form may have issues"
    ((TESTS_FAILED++))
fi

# 11. DATABASE CONNECTION TEST
log "Test 11: Database Connectivity"
test_function "Database connection" "ssh -i ~/.ssh/test root@135.181.107.76 'mysql -u root -p\"root\" consult_k56mm_uk -e \"SELECT 1\" 2>&1 | grep 1'"

# 12. SERVICE HEALTH TEST
log "Test 12: Service Health"
test_function "Frappe service running" "ssh -i ~/.ssh/test root@135.181.107.76 'systemctl is-active frappe-consult.service | grep active'"

# 13. CLOUDFLARE TUNNEL TEST
log "Test 13: Cloudflare Tunnel Status"
test_function "Cloudflare tunnel running" "ssh -i ~/.ssh/test root@135.181.107.76 'systemctl is-active cloudflared-consulting.service | grep active'"

# 14. REDIS CACHE TEST
log "Test 14: Redis Cache"
test_function "Redis service running" "ssh -i ~/.ssh/test root@135.181.107.76 'systemctl is-active redis-server.service | grep active'"

# 15. NGINX PROXY TEST
log "Test 15: Nginx Proxy"
test_function "Nginx service running" "ssh -i ~/.ssh/test root@135.181.107.76 'systemctl is-active nginx.service | grep active'"

# SUMMARY
echo ""
echo "========================================"
echo "Test Summary"
echo "========================================"
echo "Total Tests: $((TESTS_PASSED + TESTS_FAILED))"
echo -e "${GREEN}Passed: $TESTS_PASSED${NC}"
echo -e "${RED}Failed: $TESTS_FAILED${NC}"
echo ""

if [ $TESTS_FAILED -eq 0 ]; then
    echo -e "${GREEN}🎉 ALL TESTS PASSED!${NC}"
    echo "Your Consulting App is fully functional!"
    EXIT_CODE=0
else
    echo -e "${RED}⚠️  SOME TESTS FAILED${NC}"
    echo "Please check the detailed log: $TEST_RESULTS"
    EXIT_CODE=1
fi

echo "========================================"
echo "Test completed: $(date)"
echo "Detailed results saved to: $TEST_RESULTS"
echo "========================================"

exit $EXIT_CODE