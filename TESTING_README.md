# Consulting App Automated Testing

## Overview
This automated testing script performs comprehensive health checks on your Consulting App deployment at `https://consult.k56mm.uk`.

## Quick Start

### Run the Test Suite:
```bash
./test_consulting_app.sh
```

## What Gets Tested

### Core Functionality (15 Tests)
1. ✅ **Base URL** - Site accessibility
2. ✅ **User Authentication** - Login functionality
3. ✅ **API Health** - Ping endpoint
4. ✅ **Consulting Client Page** - Client management
5. ✅ **Consulting Project Page** - Project management
6. ✅ **Project Dashboard** - Analytics dashboard
7. ✅ **Timesheet Page** - Time tracking
8. ✅ **Invoice Page** - Billing management
9. ✅ **Static Assets** - CSS/JS loading
10. ✅ **Client Creation** - Form loading
11. ✅ **Database** - MariaDB connectivity
12. ✅ **Frappe Service** - Application server
13. ✅ **Cloudflare Tunnel** - Tunnel service
14. ✅ **Redis Cache** - Cache service
15. ✅ **Nginx Proxy** - Web server

## Test Results

### Console Output
- **Green ✓** = Test passed
- **Red ✗** = Test failed
- **Yellow ⚠** = Warning

### Detailed Logs
Results are saved to: `/tmp/consulting_test_results_YYYYMMDD_HHMMSS.log`

## Requirements
- SSH access to VPS (<your-server-ip>)
- Valid SSH key: `~/.ssh/test`
- Internet connectivity
- curl, bash, ssh installed

## Troubleshooting

### If Tests Fail:
1. Check the detailed log file for specific errors
2. Verify VPS connectivity: `ssh -i ~/.ssh/test root@<your-server-ip>`
3. Check service status: `ssh -i ~/.ssh/test root@<your-server-ip> 'systemctl status frappe-consult'`
4. Review logs: `ssh -i ~/.ssh/test root@<your-server-ip> 'journalctl -u frappe-consult -n 50'`

## Automation Integration

### Schedule Automated Tests (Every Hour):
```bash
# Add to crontab: crontab -e
0 * * * * /Users/tong/ERPNEXT/test_consulting_app.sh
```

### Schedule Automated Tests (Every 6 Hours):
```bash
0 */6 * * * /Users/tong/ERPNEXT/test_consulting_app.sh
```

### Daily Test at 9 AM:
```bash
0 9 * * * /Users/tong/ERPNEXT/test_consulting_app.sh
```

## Expected Results

### All Tests Pass:
```
========================================
Test Summary
========================================
Total Tests: 15
Passed: 15
Failed: 0

🎉 ALL TESTS PASSED!
Your Consulting App is fully functional!
```

### Example Test Output:
```
Testing: Base URL accessibility
✓ PASS: Base URL is accessible

Testing: User Authentication
✓ PASS: User authentication successful

Testing: Consulting Client Page Access
✓ PASS: Consulting Client page loads
```

## Support

For issues or questions:
1. Check the detailed log file
2. Review system logs on VPS
3. Verify all services are running
4. Check Cloudflare tunnel status

## Version
- Script Version: 1.0
- Last Updated: 2026-04-06
- App Version: Consulting App 0.0.1