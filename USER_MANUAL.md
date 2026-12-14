# 👔 Consulting Firm ERP - User Manual & Training Guide

**Version:** 1.0
**Platform:** Frappe Framework v15+
**Target Users:** Consultants, Project Managers, Finance Team, Clients
**Last Updated:** April 4, 2026

---

# 📚 TABLE OF CONTENTS

1. [Getting Started](#1-getting-started)
2. [For Consultants](#2-for-consultants)
3. [For Project Managers](#3-for-project-managers)
4. [For Finance Team](#4-for-finance-team)
5. [For Clients](#5-for-clients)
6. [Notification Setup](#6-notification-setup)
7. [Common Workflows](#7-common-workflows)
8. [Troubleshooting](#8-troubleshooting)
9. [Best Practices](#9-best-practices)

---

## 1. GETTING STARTED

### 1.1 System Overview

Consulting Firm ERP คือระบบบริหารธุรกิจที่ปรึกษา (Consulting Firms) ที่ช่วยให้จัดการ:
- **โปรเจกต์** และ **งาน (Tasks)**
- **บันทึกเวลาทำงาน (Timesheet)** - แยกระหว่าง Billable/Non-billable
- **ค่าใช้จ่าย (Expense Claims)** พร้อมอนุมัติการ
- **บันทึกเดินทาง (Travel Log)** คำนวณระยะทางและค่าใช้จ่าย
- **การแจ้งเตือน (Notifications)** ผ่านหลายช่องทาง (Telegram, Email, In-App)
- **Client Portal** ให้ลูกค้าเห็นความสำเร็จ

### 1.2 Login & Access

#### For Internal Staff (Consultants/PM/Finance)

1. **Access URL:**
   - **Local:** `http://localhost:8000`
   - **VPS:** `http://<your-server-ip>:8000` (หรือ domain ของคุณ)

2. **Default Credentials:**
   - Username: `Administrator`
   - Password: `admin`

3. **First Login - Change Password:**
   - ไปที่: `Your Profile > Change Password`
   - ใสรหัสป่ายใหม่
   - คลิก **Update**

---

## 2. FOR CONSULTANTS

### 2.1 Daily Workflow

#### 📝 Step 1: บันทึกเวลาทำงาน (Timesheet)

1. **ไปที่:** `Timesheet` > `New Timesheet`

2. **กรอกข้อมูล:**
   - **Employee:** ถูกเลือกให้คุณโดยอัตโนมา
   - **Employee Name:** ชื่อของคุณ
   - **Company:** บริษัทของคุณ
   - **Fiscal Year:** ปีบัญชี

3. **บันทึกชั่วโมาทำ:**

| วันที่ | Project | Task | Activity | Hours | Billable |
|--------|---------|------|----------|-------|----------|
| 2026-04-04 | ERP Implementation | Database Setup | Consulting | 8.0 | ✅ |
| 2026-04-04 | Internal Meeting | | Internal Meeting | 2.0 | ❌ |

4. **ส่งอนุมัติ:**
   - คลิก **Submit** ด้านบน
   - เลือกวันที่ทำ (Time Log ถูกสร้างอัตโนมา)

5. **รอการอนุมัติ:**
   - จะได้แจ้งเตือนจาก PM ผ่าน Telegram/Email
   - เมื่อ Approved จะแจ้งเตือนอีกครั้ง

#### 💰 Step 2: บันทึกค่าใช้จ่าย (Expense Claim)

1. **ไปที่:** `Expense Claim` > `New Expense Claim`

2. **กรอกข้อมูล:**
   - **Employee:** ของคุณโดยอัตโนมา
   - **Expense Claim Type:** เลือกประเภท (Travel, Meals, Office Supplies, etc.)
   - **Amount:** จำนวน
   - **Sanctioned Amount:** วงงบประมาณ (ถ้ามี)

3. **อัปโหละใส้เอก:
   - แนบสลิปใบเอก
   - ระบุวันที่ใช้จ่าย
   - อธิบาย (ถ้าต้องการ)

4. **ส่งอนุมัติ:**
   - คลิก **Submit**

#### ✈️ Step 3: บันทึกเดินทาง (Travel Log)

1. **ไปที่:** `Travel Log` > `New Travel Log`

2. **กรอกข้อมูล:**
   - **Travel Date:** วันที่เดินทาง
   - **From/To Location:** ต้นทาง - ปลายทาง
   - **Purpose:** วัตถุการเดินทาง
   - **Project:** โปรเจกต์ที่เกี่ยวข้อง
   - **Transport Mode:** รูปแบบการเดินทาง

3. **ระบบการ:**
   - Billable Hours: ชั่วโมงาทำระหว่างการเดินทาง
   - Hourly Rate: อัตราต่อชั่วโมงา
   - Travel Expense: ค่าใช้จ่ายการเดินทาง
   - Reimbursable: ขอรับเงินคืนได้ไหม

4. **ส่งอนุมัติ:**
   - คลิก **Submit**

### 2.2 Tasks & Projects

#### 📋 View Assigned Tasks

1. **ไปที่:** `Tasks` > `List`
2. **Filter:** ตั้งค่า `Allocated To` = `Your Name`
3. **ดู Task ที่ได้รับมอทั้งหมด**

#### ✅ Update Task Progress

1. เปิด Task ที่ต้องการ
2. อัปเดต `Status`:
   - **To Do** → เริ่มต้น
   - **In Progress** → กำลังทำ
   - **Review** → รอตรวจสอ
   - **Done** → เสร็จสมบูรณณ์
3. อัปเดต `Progress` (0-100%)
4. แสดง Comment ถ้าต้องการ
5. คลิก **Save**

### 2.3 View Your Performance

#### 📊 Utilization Report

1. **ไปที่:** `Reports` > `Utilization Report`
2. **เลือก Period:** Week/Month/Year
3. **ดู:**
   - ชั่วโมงาทำทั้งหมด (Total Hours)
   - ชัวโมงาที่ Billable (Billable Hours)
   - Utilization Rate = Billable Hours / Total Hours
   - Target: 80%+

#### 💰 Project Profitability

1. **ไปที่:** `Reports` > `Project Profitability`
2. **เลือก Project:** โปรเจกต์ที่ต้องการดู
3. **ดู:**
   - Total Revenue
   - Total Cost
   - Profit Margin

---

## 3. FOR PROJECT MANAGERS

### 3.1 Project Management

#### 🎯 Create New Project

1. **ไปที่:** `Project` > `New`

2. **กรอกข้อมูลพื้นฐาน:**
   - **Project Name:** ชื่อโปรเจกต์
   - **Customer:** ลูกค้า
   - **Project Type:** เลือก (Fixed Price, Time & Material, Retainer)
   - **Expected Start Date:** วันเริ่มต้น
   - **Expected End Date:** วันสิ้นสุด
   - **Budget Hours:** งบประมาณชั่วโมงา

3. **Team Management:**
   - ไปที่ `Team` tab
   - Add **Team Members:** เลือก consultants ที่ต้องการ
   - แต่ละคนกำหนด้าบทบาง (Role: Lead Consultant, Team Member)

4. **คลิก Save**

#### 📋 Create & Assign Tasks

1. **ไปที่:** `Task` > `New`

2. **กรอกข้อมูล:**
   - **Subject:** ชื่องาน
   - **Project:** เลือกโปรเจกต์
   - **Priority:** กำหนดความสำคัณ (Urgent, High, Medium, Low)
   - **Expected Start Date:** วันที่เริ่ม
   - **Expected End Date:** กำหนดส่งมอน

3. **Assign ให้ทีม:**
   - ไปที่ `Assign To` field
   - เลือก consultants ที่ต้องการ
   **อย่าลืม:** สามารถ้ามี consultant หลายคน

4. **Client Visibility:**
   - ติ๊ก `Visible to Client` ถ้าต้องการให้ลูกค้าเห็น

### 3.2 Approvals

#### ✅ Approve Timesheets

1. **ไปที่:** `Timesheet` > `List`
2. **Filter:** `Status` = `Submitted`
3. **เปิด Timesheet** ที่ต้องตรวจสอ
4. **ตรวจสอ:**
   - จำนวนชั่วโมาถูกต้อง
   - Project/Task ถูกต้อง
   - คำอธิบาย (ถ้ามี)
5. **คลิก:**
   - **Approve** = อนุมัติ
   - **Reject** = ปฏิเสยอ (ใส่เหตุุผล)

#### 💰 Approve Expense Claims

1. **ไปที่:** `Expense Claim` > `List`
2. **Filter:** `Status` = `Submitted`
3. **เปิด** และตรวจสอเอกสัดและใบเสน
4. **Approve/Reject**

#### ✈️ Approve Travel Logs

1. **ไปที่:** `Travel Log` > `List`
2. **Filter:** `Status` = `Submitted`
3. **ตรวจสอ:**
   - ความจำเป็น
   - ความของรับเบิก
   - ระยะทางสมเหตุ
4. **Approve/Reject**

### 3.3 Team Monitoring

#### 📈 Monitor Team Utilization

1. **ไปที่:** `Dashboard` > `Team Utilization`
2. **เลือก Period:** Week/Month
3. **ดู:**
   - แต่ละ consultant: ชั่วโมงาทั้งหมด vs billable
   - Utilization rate = billable / total
   - Underutilized: < 70% (ต้องตั้งงาน)
   - Optimal: 70-90%
   - Overutilized: > 90% (เสี่ยว์ burnout)

#### 📊 Project Status Overview

1. **ไปที่:** `Dashboard` > `Project Status`
2. **ดู:**
   - Projects by status
   - Tasks overdue
   - Team workload

---

## 4. FOR FINANCE TEAM

### 4.1 Process Reimbursements

#### 💰 Process Expense Reimbursement

1. **Review Expense Claims**
   - ไปที่: `Expense Claim` > `List`
   - Filter: `Status` = `Approved`

2. **Process Payment:**
   - Export เป็น Excel
   - นำไปประมวนงาน
   - ทำการโ�อนเงิน

3. **Update Status:**
   - เปลี่ยนเป็น `Paid`
   - บันทึก Payment Date และ Payment Reference

### 4.2 Financial Reports

#### 📊 Monthly Financial Reports

1. **Revenue by Project:**
   - ไปที่: `Reports` > `Project Profitability`
   - Export PDF/Excel

2. **Expense Summary:**
   - ไปที่: `Reports` > `Expense Summary`
   - Group by: Category, Employee, Month

3. **Billable vs Non-Billable:**
   - ไปที่: `Reports` > `Timesheet Summary`
   - Filter by billable status

---

## 5. FOR CLIENTS

### 5.1 Client Portal Access

#### 🔐 How to Access

1. **Access URL:** `http://<your-server-ip>:8000/client-portal`

2. **Login:**
   - Username: Email address
   - Password: (รับจาก email)

3. **First Login - Set Password:**
   - ระบบอีเมลล์ ที่ได้รับ
   - ตั้งรหัสใหม่
   - Login ใหม่อีกครั้ง

### 5.2 What Clients Can Do

#### 📋 View Projects

1. **Dashboard:** เห็นภาพระปรองโปรเจกต์ทั้งหมด
2. **Project Details:** คลิกดูรายละเอียด

#### ✅ Create Tasks

1. **คลิก:** `New Task`
2. **กรอกข้อมูล:**
   - Subject: หัวข้องาน
   - Description: รายละเอียด
   - Due Date: วันที่ที่ต้องการ
3. **Submit**

#### 📁 Upload Files

1. **ใน Project:** คลิก `Files` tab
2. **Upload:** คลิก `Upload`
3. **Choose file:** เลือกไฟล์จากคอมพิวเตอร์
4. **Send:** คลิก `Send`

#### 💬 Comment & Communicate

1. **ใน Task:** คลิก Comment section
2. **พิมพ์ข้อความ**
3. **@Mention:** พิมพ์ @ชื่อ consultant เพื่อแจ้งเตือน

#### 📊 View Progress

1. **Task Progress:** ดูสถานะงาน
2. **Milestones:** ดู milestone ที่ผ่านไปแล้ว
3. **Overall Progress:** ดูความสำเร็จโดยรวม

### 5.3 Client Limitations

**❌ ของจำกัด:**
- ไม่สามารถดู้โปรเจกต์ของคนอื่น
- ไม่สามารถแก้ไขข้อมูลการเงิน
- ไม่สามารถเห็น internal notes
- ไม่สามารถสร้าง project ใหม่

---

## 6. NOTIFICATION SETUP

### 6.1 For Consultants

#### 📱 Telegram Setup (Recommended)

1. **Start Telegram Bot:**
   - Search bot: `@YourBotName` (ตามที่ตั้งค่าใน Notification Settings)
   - ส่ง `/start`
   - รับ Chat ID (ตัวอย่าง: `123456789`)

2. **Configure Preferences:**
   - ไปที่: `User Notification Preferences`
   - Filter: User = Your Name
   - แก้ไข:
     - **Primary Channel:** Telegram
     - **Telegram Chat ID:** ใส่ Chat ID ที่ได้รับ
     - **Telegram Enabled:** ✅

3. **Select Notifications:**
   - ✅ Timesheet Notifications
   - ✅ Expense Notifications
   - ✅ Travel Log Notifications
   - ✅ Task Notifications

4. **Set Quiet Hours:**
   - ✅ Enable Quiet Hours
   - Start: `18:00`
   - End: `09:00`

### 6.2 For Project Managers

#### 🔔 Configure Project Notifications

1. **Auto Channel Creation:**
   - ไปที่: `Consulting Settings`
   - ✅ Enable: `auto_create_project_channel`
   - Save

2. **Each New Project:**
   - จะถูกสร้าง Telegram channel อัตโนมา

---

## 7. COMMON WORKFLOWS

### 7.1 Weekly Timesheet Workflow

#### Consultant:
```
1. ทำงานประจำวัน
2. บันทึก Timesheet ทุกวัน
3. Submit ก่อน 5 PM วันศุกร์
4. รอแจ้งเตือน Approved
```

#### Project Manager:
```
1. เช็ค Timesheet ที่ส่งมา
2. Review ความถูกต้อง
3. Approve หรือ Reject พร้อมหมายเหตุุ
4. Notify consultant ผ่าน Telegram
```

### 7.2 Expense Claim Workflow

#### Consultant:
```
1. ใช้จ่ายเอง
2. เก็บใบเสร็จ
3. Submit พร้อมแนบใบเอก
4. รออนุมัติ (1-3 วันทำการ)
```

#### Finance:
```
1. Review Expense Claim
2. Verify receipts
3. Approve
4. Process payment (3-5 วัน)
```

### 7.3 Travel Workflow

#### Consultant:
```
1. เดินทางไปกลับลูกค้า
2. บันทึก Travel Log
3. Upload tickets/ใบเสร็จ
4. Submit ภายใน 24 ชั่วโมง
```

#### PM:
```
1. Review travel necessity
2. Approve Travel Log
3. Finance processes reimbursement
```

---

## 8. TROUBLESHOOTING

### 8.1 Notifications Not Sending

**Problem:** ไม่ได้รับ notification

**Solutions:**
1. **Check Status:**
   - ไปที่: `Notification Log`
   - Filter by your name
   - ดู status: ถ้า `Failed` ให้ดู error message

2. **Check Your Preferences:**
   - ไปที่: `User Notification Preferences`
   - Confirm primary channel ถูกตั้งค่า
   - Confirm Telegram Enabled = ✅
   - Check Chat ID ถูกต้อง

3. **Check Notification Settings:**
   - ไปที่: `Notification Settings`
   - Confirm channel enabled

### 8.2 Cannot Submit Timesheet

**Problem:** Submit button ไม่ทำงาน

**Solutions:**
1. **Check Required Fields:**
   - กรอกว่าทุก fields ที่มี `*` ต้องกรอกครบ
   - โดยเฉพาะ: Employee, Company, Fiscal Year, Time Log

2. **Check Hours:**
   - ต้องมีอย่างงหนึ่ง 1 ชั่วโมา

3. **Check Dates:**
   - Time Log ต้องไม่ซ้อทับกัน

### 8.3 Client Portal Not Accessible

**Problem:** Client ไม่สามารถ login

**Solutions:**
1. **Check User Type:**
   - User ต้องเป็น "Website User"
   - ไม่ใช่ "System User"

2. **Check Customer Link:**
   - User ต้อง linked กับ Customer
   - Go to: Customer > More > Website User

3. **Check Permissions:**
   - Contact Administrator
   - ตรวจสอ `Client Access Code`

---

## 9. BEST PRACTICES

### 9.1 For Consultants

#### ✅ Do's
- ✅ บันทึก Timesheet ทุกวัน ตอน 5 PM
- ✅ Submit Expense ทันทีพร้อมใบเสร็จ
- ✅ อัปเดต Task status สม่ำเวลา
- ✅ ใส้ Client visibility ถ้างานตาม
- ✅ เก็บใบเอกครบ้วงเสร็จ

#### ❌ Don'ts
- ❌ อย่าลืมบันทึก Timesheet หลายวัน
- ❌ Submit โดยไม่ตรวจสอ
- ❌ ใส้ Client visibility ข้อมูล sensitive
- ❌ ลืมส่งอนุมัติหลัง 24 ชั่วโมง

### 9.2 For Project Managers

#### ✅ Do's
- ✅ Approve Timesheet ทุกวัน
- ✅ Monitor team utilization รายสัปปอาทิด
- ✅ Review Expense/Travel อย่างละเอียด
- ✅ Create clear task descriptions
- ✅ Set realistic deadlines

#### ❌ Don'ts
- ❌ ลืม Approve Timesheet
- ❌ มอง assign เกิน capacity
- ❌ เปลี่ยน task ที่ไม่ชัดเจน
- ❌ เก็บปัญหา consultant

### 9.3 General Best Practices

#### 📝 Data Entry
- **Accuracy First:** กรอกข้อมูลให้ถูกต้องเสมองากใส
- **Timeliness:** บันทึกทันที ไม่เกิน 3 วัน
- **Consistency:** ใช้รูปแบบ Project/Task เหมือนกัน

#### 🎯 Time Management
- **Plan Ahead:** วางแผน งานล่วงหนึ่ง 1 สัปดาที่
- **Track Time:** ใช้ Timer หรือบันทึกเวลาจริง
- **Billable Focus:** พยายาทำงาน billable ให้ถึง target

#### 📊 Quality Control
- **Review Before Submit:** ตรวจสอก่อน submit
- **Documentation:** แนบใบเอกครบถ้วงสมบูรณ์
- **Communication:** สื่อสารติดต่อเสมองาน

---

## 🎓 QUICK REFERENCE

### Keyboard Shortcuts

| Action | Shortcut |
|--------|----------|
| Save | `Ctrl/Cmd + S` |
| Submit | `Ctrl/Cmd + Enter` |
| New | `Ctrl/Cmd + N` |
| Search | `Ctrl/Cmd + /` |
| Help | `?` |

### Navigation Paths

| Feature | Path |
|---------|------|
| Timesheet | `Accounting > Timesheet` |
| Expense Claim | `Accounts Payable > Expense Claim` |
| Travel Log | `Travel Log > List` |
| Projects | `Projects > List` |
| Tasks | `Tasks > List` |
| Notifications | `Notifications > Notification Log` |
| Settings | `Consulting App > Notification Settings` |
| Preferences | `User Notification Preferences` |

### Status Meanings

| Status | Meaning |
|--------|---------|
| **Draft** | ร่างเริ่มต้น |
| **Submitted** | รออนุมัติ |
| **Approved** | อนุมัติแล้ว |
| **Rejected** | ถูกปฏิเสย |
| **Paid** | จ่ายเสร็จแล้ว |

---

## 📞 SUPPORT

### Contact Information

- **IT Support:** support@yourcompany.com
- **System Admin:** admin@yourcompany.com
- **PM Office:** pm@yourcompany.com

### Getting Help

1. **Check Documentation:** อ่าน manual นี้ก่อน
2. **Ask Colleagues:** ถามทีมที่เคยชำ
3. **Check Error Logs:** บอฟ้า PM/Admin
4. **Raise Ticket:** สร้าง ticket ในระบบ support

---

## 🎉 CONGRATULATIONS!

คุณได้อ่านอ่านทราย Consulting Firm ERP system แล้วครับ!

**ขั้นตอนนี้ให้:**
1. ✅ ทำความตาม manual นี้
2. ✅ สร้าง Timesheet แระ Expense Claim ตัวอย่าง
3. ✅ ลองทำงานให้ reach target 80% utilization
4. ✅ สำร็ับระบบให้เป็น part of your workflow

**Good Luck! 🚀**

---

*Manual Version: 1.0*
*Last Updated: April 4, 2026*
