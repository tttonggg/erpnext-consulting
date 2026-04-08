#!/bin/bash
# Consulting App Test Runner
# Quick script to run all Consulting App tests

set -e

echo "=========================================="
echo "Consulting App - Test Suite Runner"
echo "=========================================="
echo ""

# Change to bench directory
cd /Users/tong/frappe-bench

# Check if bench is running
if ! pgrep -f "bench start" > /dev/null; then
    echo "Bench is not running. Starting bench..."
    bench start &
    echo "Waiting for bench to start..."
    sleep 5
fi

echo "Running Consulting App Test Suite..."
echo ""

# Run tests
bench --site consulting.test run-tests --app consulting_app

echo ""
echo "=========================================="
echo "Test Suite Complete"
echo "=========================================="
echo ""
echo "View detailed reports in:"
echo "- Deployment Readiness: /Users/tong/frappe-bench/apps/consulting_app/consulting_app/tests/DEPLOYMENT_READINESS_REPORT.md"
echo "- Testing Guide: /Users/tong/frappe-bench/apps/consulting_app/consulting_app/tests/TESTING_GUIDE.md"
echo "- Summary: /Users/tong/ERPNEXT/consulting-app-test-summary.md"
