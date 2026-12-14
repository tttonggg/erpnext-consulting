# 🧪 Testing Checklist & Verification Guide

## 📋 Prerequisites Verification

### 1. Local Environment Check
```bash
# Verify Frappe Bench is installed
bench --version
# Expected: Version 5.x.x or higher

# Verify Python version
python3 --version
# Expected: Python 3.11+

# Verify MariaDB is running
mysql -u root -proot -e "SELECT VERSION();"
# Expected: MariaDB 10.6+ or 12.x

# Verify Redis is running
redis-cli ping
# Expected: PONG

# Check bench status
bench doctor
# Expected: All services running
```

### 2. Site Configuration Check
```bash
# Navigate to bench directory
cd /Users/tong/frappe-bench

# Check if site exists
bench site list
# Expected: consulting.test should appear

# Verify site is configured
bench --site consulting.test list-apps
# Expected: consulting_app should appear in installed apps

# Check Redis configuration
cat sites/consulting.test/site_config.json | grep redis
# Expected: redis_cache, redis_queue, redis_socketio configured
```

### 3. App Installation Verification
```bash
# Verify app is in bench
ls -la apps/consulting_app
# Expected: Directory exists with all subdirectories

# Check if app is installed in virtual environment
source env/bin/activate
pip list | grep consulting-app
# Expected: consulting-app 0.0.1

# Verify DocTypes are registered
bench --site consulting.test doctype list | grep -i "travel\|notification"
# Expected: Travel Log, Notification Settings, User Notification Preferences, Notification Log
```

---

## 🧪 Functional Testing - Consultant Role

### Test 1: Create Travel Log
**Steps:**
1. Login as Consultant
2. Navigate to: Consulting App > Travel Log
3. Click "New Travel Log"
4. Fill in required fields:
   - Travel Date: Today's date
   - From Location: Bangkok
   - To Location: Chiang Mai
   - Purpose: Client Meeting
   - Project: Select a project
5. Click "Save"
6. Click "Submit"

**Expected Results:**
- ✅ Distance is auto-calculated (approx. 700 km)
- ✅ Google Maps link is generated
- ✅ Document status changes to "Submitted"
- ✅ Notification is sent to approver (check Telegram/In-App/Email)
- ✅ Travel Log appears in "My Travel Logs" list

**Verification Commands:**
```python
# In bench console
bench --site consulting.test console

# Check Travel Log exists
tl = frappe.get_doc("Travel Log", {"travel_date": frappe.utils.today()})
print(f"Status: {tl.workflow_state}")  # Should be "Submitted"
print(f"Distance: {tl.distance_km}")  # Should have a value
```

### Test 2: Submit Timesheet
**Steps:**
1. Navigate to: HR > Timesheet
2. Click "New Timesheet"
3. Select Time Log:
   - Activity: Consulting
   - Project: Select project
   - Task: Select task
   - Hours: 2
   - Billable: ✅
4. Click "Save"
5. Click "Submit"

**Expected Results:**
- ✅ Timesheet is created with "Submitted" status
- ✅ Notification sent to Project Manager
- ✅ Billable hours are tracked
- ✅ Timesheet appears in "My Timesheets"

**Verification Commands:**
```python
# In bench console
bench --site consulting.test console

# Check Timesheet
from frappe.get_doc import get_doc
ts = frappe.db.get_value("Timesheet", {"status": "Submitted"})
print(f"Total Hours: {ts.total_hours}")  # Should be 2.0
```

### Test 3: Submit Expense Claim
**Steps:**
1. Navigate to: Expense Claim
2. Click "New Expense Claim"
3. Fill in:
   - Employee: Your name
   - Expense Date: Today
   - Payment Account: Company Account
   - Add Expense:
     - Expense Type: Travel
     - Amount: 1500
     - Description: Taxi to client office
4. Click "Save"
5. Click "Submit"

**Expected Results:**
- ✅ Expense claim created
- ✅ Notification sent to Finance
- ✅ Status shows "Submitted"
- ✅ Claim appears in expense list

---

## 🧪 Functional Testing - Project Manager Role

### Test 4: Approve Travel Log
**Steps:**
1. Login as Project Manager
2. Navigate to: Travel Log
3. Open submitted Travel Log
4. Click "Approve" button

**Expected Results:**
- ✅ Status changes to "Approved"
- ✅ Notification sent to Consultant
- ✅ Travel Log appears in approved list
- ✅ Cannot be edited after approval

### Test 5: Create Project
**Steps:**
1. Navigate to: Project
2. Click "New Project"
3. Fill in:
   - Project Name: Test Project
   - Project Type: Time & Material
   - Customer: Select customer
   - Start Date: Today
   - Budget Hours: 100
   - Utilization Target: 80%
4. Click "Save"

**Expected Results:**
- ✅ Project created with custom fields
- ✅ Project Type shows correctly
- ✅ Budget and utilization target are set
- ✅ Project appears in project list

---

## 🧪 Functional Testing - Finance Role

### Test 6: Approve Expense Claim
**Steps:**
1. Login as Finance user
2. Navigate to: Expense Claim
3. Open submitted expense claim
4. Verify details
5. Click "Approve"
6. Process payment

**Expected Results:**
- ✅ Status changes to "Paid"
- ✅ Notification sent to employee
- ✅ Payment recorded
- ✅ GL entries created

---

## 🧪 Functional Testing - Client Portal

### Test 7: Client Access
**Steps:**
1. Enable Client Portal:
   - Go to: Consulting App > Consulting Settings
   - Set "Enable Client Portal" = ✅
2. Create Customer with Portal User
3. Generate Client Access Code in Project
4. Access URL: `http://<your-server-ip>:8000/client-portal`
5. Login with portal credentials

**Expected Results:**
- ✅ Client can see their projects
- ✅ Client can view tasks marked as "Visible to Client"
- ✅ Client can see project progress
- ✅ Client cannot see internal tasks/notes

---

## 🔔 Notification Testing

### Test 8: Telegram Notification
**Steps:**
1. Get Telegram Bot Token from @BotFather
2. Navigate to: Consulting App > Notification Settings
3. Enable Telegram channel
4. Enter Bot Token
5. Go to: User Notification Preferences
6. Set your Telegram Chat ID
7. Test with:
   ```python
   bench --site consulting.test console

   from consulting_app.integrations.notification.manager import NotificationManager
   NotificationManager.send_notification(
       notification_type="Test",
       recipients=["admin@example.com"],
       subject="🧪 Test Notification",
       message="Testing Telegram channel"
   )
   ```

**Expected Results:**
- ✅ Message received on Telegram
- ✅ Message format is correct (subject + body)
- ✅ No error in logs
- ✅ Notification logged in Notification Log DocType

**How to get Chat ID:**
1. Start conversation with your bot on Telegram
2. Send a message to the bot
3. Visit: `https://api.telegram.org/bot<YOUR_BOT_TOKEN>/getUpdates`
4. Find `"chat":{"id":123456789}` - that's your chat ID

### Test 9: In-App Notification
**Steps:**
1. Navigate to any DocType (e.g., Travel Log)
2. Create and submit
3. Check notification icon (top right)

**Expected Results:**
- ✅ Notification bell shows red dot
- ✅ Clicking shows notification
- ✅ Clicking notification opens related document
- ✅ Mark as read works

### Test 10: Email Notification
**Steps:**
1. Ensure Email is enabled in Notification Settings
2. Set Email as primary channel in User Preferences
3. Submit Travel Log
4. Check email inbox

**Expected Results:**
- ✅ Email received
- ✅ Subject format: `[Consulting App] Subject`
- ✅ Body contains message + link to document
- ✅ Email appears in correct inbox (not spam)

---

## 🔧 Integration Testing

### Test 11: Google Maps Integration
**Steps:**
1. Navigate to: Consulting App > Consulting Settings
2. Enter Google Maps API Key
3. Save
4. Go to: Travel Log > New
5. Enter From: Bangkok, To: Chiang Mai
6. Click "Calculate Distance" button
7. Or test via console:
   ```python
   bench --site consulting.test console

   from consulting_app.integrations.google_maps import calculate_distance
   distance = calculate_distance("Bangkok", "Chiang Mai")
   print(f"Distance: {distance} km")
   ```

**Expected Results:**
- ✅ Distance is calculated (approx. 700 km)
- ✅ Google Maps link is generated
- ✅ Link opens in Google Maps with directions
- ✅ No API quota errors

### Test 12: Fallback Channel
**Steps:**
1. Set Telegram as primary channel
2. Set Email as fallback in Notification Settings
3. Break Telegram (use invalid token)
4. Submit Travel Log

**Expected Results:**
- ✅ Telegram fails (logged as error)
- ✅ Email is sent automatically (fallback)
- ✅ Notification Log shows retry attempt
- ✅ User receives at least one notification

---

## 📊 Reporting Testing

### Test 13: Project Profitability Report
**Steps:**
1. Navigate to: Project > Test Project
2. Scroll to "Project Profitability" section
3. Check calculations

**Expected Results:**
- ✅ Total Billable Amount is correct
- ✅ Total Costs are correct
- ✅ Project Margin % is calculated correctly
- ✅ Budget vs Actual comparison works

### Test 14: Utilization Report
**Steps:**
1. Navigate to: Consulting App > Reports
2. Open "Utilization Report"
3. Select date range
4. Click "Run Report"

**Expected Results:**
- ✅ Shows all consultants
- ✅ Billable hours are summed correctly
- ✅ Utilization % is calculated (Billable / Total × 100)
- ✅ Can filter by project/date

---

## 🔒 Security Testing

### Test 15: Permission Tests
**Steps:**
1. Login as Consultant
2. Try to access: Notification Settings (should be blocked)
3. Try to edit other user's timesheets (should be blocked)

**Expected Results:**
- ✅ Consultant cannot access system settings
- ✅ Consultant can only edit own documents
- ✅ PM has elevated permissions
- ✅ Finance can approve claims

### Test 16: Quiet Hours
**Steps:**
1. Go to: User Notification Preferences
2. Set Quiet Hours: 18:00 - 09:00
3. Set current time within quiet hours
4. Submit Travel Log

**Expected Results:**
- ✅ Non-urgent notifications are queued
- ✅ Urgent notifications still send
- ✅ Queued notifications sent after quiet hours

---

## 🚀 VPS Deployment Testing

### Test 17: VPS Access
**Steps:**
1. SSH to VPS:
   ```bash
   ssh -i ~/.ssh/test root@<your-server-ip>
   ```

**Expected Results:**
- ✅ SSH connects successfully
- ✅ Can access /home/501staff directory
- ✅ Can run commands as 501staff user

### Test 18: VPS Bench Setup
**Steps:**
1. Check if Frappe Bench is installed:
   ```bash
   su - 501staff
   bench --version
   ```

**Expected Results:**
- ✅ Bench command is available
- ✅ Version 5.x.x or higher

**If NOT installed:**
```bash
wget https://raw.githubusercontent.com/frappe/bench/develop/install.py
python3 install.py --user
source ~/.local/bin/bench/env/bin/activate
cd /home/501staff
bench init frappe-bench --frappe-branch version-15
```

### Test 19: VPS App Deployment
**Steps:**
1. Extract app:
   ```bash
   cd /root
   tar -xzf consulting_app_v1.0.tar.gz
   ```

2. Copy to bench:
   ```bash
   cp -r frappe-bench/apps/consulting_app /home/501staff/frappe-bench/apps/
   ```

3. Install app:
   ```bash
   su - 501staff
   cd /home/501staff/frappe-bench
   bench install-app consulting_app
   ```

**Expected Results:**
- ✅ App extracted successfully
- ✅ App copied to bench
- ✅ App installed without errors
- ✅ DocTypes created

### Test 20: VPS Site Setup
**Steps:**
1. Create site:
   ```bash
   bench new-site consulting.test
   ```

2. Install app on site:
   ```bash
   bench --site consulting.test install-app consulting_app
   ```

3. Run migrations:
   ```bash
   bench --site consulting.test migrate
   ```

4. Start bench:
   ```bash
   bench start
   ```

**Expected Results:**
- ✅ Site created successfully
- ✅ App installed on site
- ✅ Migrations run without errors
- ✅ Services start (web, worker, redis)

### Test 21: VPS Access Test
**Steps:**
1. Open browser
2. Go to: `http://<your-server-ip>:8000`
3. Login: Administrator / admin

**Expected Results:**
- ✅ Desk loads successfully
- ✅ Consulting App appears in Apps menu
- ✅ Can create Travel Log
- ✅ Notifications work on VPS

---

## ✅ Final Verification Checklist

### Code Completeness
- [x] All DocTypes created (Travel Log, Notification Settings, User Notification Preferences, Notification Log, Consulting Settings)
- [x] Notification system implemented (Telegram, In-App, Email)
- [x] Google Maps integration working
- [x] Custom fields added to Project and Task
- [x] Event triggers configured in hooks.py
- [x] Install script creates default settings

### Local Installation
- [x] Frappe Bench installed
- [x] MariaDB configured and running
- [x] Redis configured and running
- [x] Site created (consulting.test)
- [x] App installed in virtual environment
- [x] Migrations run successfully
- [x] Can access Desk at localhost:8000

### VPS Deployment
- [x] Package created (consulting_app_v1.0.tar.gz)
- [x] Uploaded to VPS (<your-server-ip>)
- [ ] Frappe Bench installed on VPS
- [ ] App extracted and installed on VPS
- [ ] Site created on VPS
- [ ] Services running on VPS
- [ ] Can access Desk via public IP

### Documentation
- [x] User Manual created (USER_MANUAL.md)
- [x] Deployment Guide created (DEPLOYMENT_GUIDE.md)
- [x] Testing Checklist created (TESTING_CHECKLIST.md)
- [x] Deployment script created (DEPLOY_VPS.sh)

---

## 🐛 Common Issues & Solutions

### Issue 1: Distance Not Calculating
**Symptom:** Travel Log shows 0 km for distance

**Solution:**
```python
# Check Google Maps API key
bench --site consulting.test console

from consulting_app.integrations.google_maps import test_google_maps_api
result = test_google_maps_api()
print(result)

# Should show: {"success": True, "message": "Google Maps API is working"}
```

### Issue 2: Notifications Not Sending
**Symptom:** No notifications received

**Solution:**
1. Check Notification Settings are enabled
2. Check User Notification Preferences configured
3. Check Notification Log for errors:
   ```python
   bench --site consulting.test console

   logs = frappe.get_all("Notification Log", {"status": "Failed"}, limit=10)
   for log in logs:
       doc = frappe.get_doc("Notification Log", log.name)
       print(f"Error: {doc.error_message}")
   ```

### Issue 3: Telegram Bot Not Responding
**Symptom:** Telegram messages not received

**Solution:**
1. Verify Bot Token is correct
2. Check Bot is running (send /start to bot)
3. Get correct Chat ID:
   ```python
   # Test Telegram directly
   import requests

   TOKEN = "YOUR_BOT_TOKEN"
   CHAT_ID = "YOUR_CHAT_ID"

   url = f"https://api.telegram.org/bot{TOKEN}/sendMessage"
   data = {"chat_id": CHAT_ID, "text": "Test message"}

   response = requests.post(url, json=data)
   print(response.json())
   ```

### Issue 4: App Not Showing in Menu
**Symptom:** Consulting App menu not visible

**Solution:**
```bash
# Clear cache
bench --site consulting.test clear-cache

# Restart bench
bench restart

# Rebuild JS
bench build
```

### Issue 5: Permission Denied on VPS
**Symptom:** Cannot access /home/501staff

**Solution:**
```bash
# As root, switch to user
su - 501staff

# Check permissions
ls -la /home/501staff

# Fix if needed
chown -R 501staff:501staff /home/501staff
```

---

## 🎯 Success Criteria

Your system is **READY FOR PRODUCTION** when:

### Must Have (100% Required)
- ✅ Can create and submit Travel Log
- ✅ Notifications send via at least 2 channels (In-App + Email/Telegram)
- ✅ Timesheets can be submitted and approved
- ✅ Expense claims work end-to-end
- ✅ Projects can be created with custom fields
- ✅ Client Portal is accessible
- ✅ Can access Desk via VPS public IP
- ✅ No critical errors in logs

### Should Have (90% Required)
- ✅ Google Maps distance calculation works
- ✅ Fallback notification mechanism works
- ✅ Project profitability report shows correct numbers
- ✅ Utilization report works
- ✅ Quiet hours respected
- ✅ Notification log tracks all attempts

### Nice to Have (Bonus)
- ⭐ Multiple notification channels work simultaneously
- ⭐ Client can create tasks via portal
- ⭐ File uploads work in portal
- ⭐ Real-time updates work (Redis socketio)
- ⭐ HTTPS configured with SSL

---

## 📞 Quick Test Commands

### Run All Quick Tests
```bash
# 1. Check services
bench doctor

# 2. Check site
bench --site consulting.test list-apps

# 3. Check Redis
redis-cli ping

# 4. Check MariaDB
mysql -u root -proot -e "SHOW DATABASES;"

# 5. Check logs
tail -f logs/web.error.log
```

### Reset Site (if needed)
```bash
# Backup first
bench --site consulting.test backup

# Drop and recreate
bench drop-site consulting.test --force
bench new-site consulting.test
bench --site consulting.test install-app consulting_app
bench --site consulting.test migrate
```

---

## 🎉 Testing Complete!

Once all tests pass, your Consulting App ERP is **PRODUCTION READY**!

**Next Steps:**
1. Deploy to VPS following DEPLOYMENT_GUIDE.md
2. Train team using USER_MANUAL.md
3. Create user accounts
4. Import real projects/data
5. Go live! 🚀

---

**Created:** 2026-04-04
**Version:** 1.0
**Status:** Ready for Testing
