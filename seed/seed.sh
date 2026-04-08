#!/bin/bash
###############################################################################
# seed.sh — Populate Nextcloud with realistic dummy data for CloudSpace UI
# Run AFTER Nextcloud is fully up (use wait-for-nc.sh first).
###############################################################################
set -e

BASE="${NC_BASE_URL:-https://localhost:8080}"
ADMIN_USER="${NC_ADMIN_USER:-admin}"
ADMIN_PASS="${NC_ADMIN_PASSWORD:-CloudSpace2026!}"
PIYUSH_PASS="cloudspace123"
TEST_PASS="test123"
CURL="curl -sk"

OCS_HEADERS='-H "OCS-APIREQUEST: true" -H "Accept-Language: en" -H "Content-Type: application/x-www-form-urlencoded"'
OCS_JSON='-H "OCS-APIREQUEST: true" -H "Accept-Language: en" -H "Content-Type: application/json"'

# Helper: OCS POST as admin
ocs_post_admin() {
  local endpoint="$1"; shift
  $CURL -u "${ADMIN_USER}:${ADMIN_PASS}" \
    -H "OCS-APIREQUEST: true" -H "Accept-Language: en" \
    -H "Content-Type: application/x-www-form-urlencoded" \
    -X POST "$@" "${BASE}${endpoint}" || true
}

# Helper: OCS POST as user
ocs_post_user() {
  local user="$1" pass="$2" endpoint="$3"; shift 3
  $CURL -u "${user}:${pass}" \
    -H "OCS-APIREQUEST: true" -H "Accept-Language: en" \
    -H "Content-Type: application/x-www-form-urlencoded" \
    -X POST "$@" "${BASE}${endpoint}" || true
}

# Helper: OCS POST JSON as user
ocs_post_json() {
  local user="$1" pass="$2" endpoint="$3" data="$4"
  $CURL -u "${user}:${pass}" \
    -H "OCS-APIREQUEST: true" -H "Accept-Language: en" \
    -H "Content-Type: application/json" \
    -X POST -d "$data" "${BASE}${endpoint}" || true
}

# Helper: WebDAV MKCOL
webdav_mkdir() {
  local user="$1" pass="$2" path="$3"
  $CURL -u "${user}:${pass}" -X MKCOL "${BASE}/remote.php/dav/files/${user}/${path}" || true
}

# Helper: WebDAV PUT
webdav_put() {
  local user="$1" pass="$2" path="$3" content="$4"
  $CURL -u "${user}:${pass}" -X PUT \
    -H "Content-Type: text/plain" \
    -d "$content" \
    "${BASE}/remote.php/dav/files/${user}/${path}" || true
}

echo "=============================================="
echo "  CloudSpace Seed Script"
echo "=============================================="

###############################################################################
# a) CREATE USERS
###############################################################################
echo ""
echo "[1/9] Creating users ..."

# Create piyush
ocs_post_admin "/ocs/v1.php/cloud/users" \
  -d "userid=piyush&password=${PIYUSH_PASS}&displayName=Piyush+Sharma&email=piyush@cloudspace.home"

# Set display name explicitly
$CURL -u "${ADMIN_USER}:${ADMIN_PASS}" \
  -H "OCS-APIREQUEST: true" -X PUT \
  -d "key=displayname&value=Piyush Sharma" \
  "${BASE}/ocs/v1.php/cloud/users/piyush" || true

USERS=(
  "gaurav:Gaurav Tiwari:gaurav@cloudspace.home"
  "rohan:Rohan Mehta:rohan@cloudspace.home"
  "priya:Priya Kapoor:priya@cloudspace.home"
  "arjun:Arjun Singh:arjun@cloudspace.home"
  "neha:Neha Gupta:neha@cloudspace.home"
  "vikram:Vikram Nair:vikram@cloudspace.home"
  "anjali:Anjali Sharma:anjali@cloudspace.home"
  "rahul:Rahul Verma:rahul@cloudspace.home"
  "kavita:Kavita Patel:kavita@cloudspace.home"

)
for entry in "${USERS[@]}"; do
  IFS=':' read -r uid name email <<< "$entry"
  ocs_post_admin "/ocs/v1.php/cloud/users" \
    -d "userid=${uid}&password=${TEST_PASS}&displayName=${name// /+}&email=${email}"
  $CURL -u "${ADMIN_USER}:${ADMIN_PASS}" \
    -H "OCS-APIREQUEST: true" -X PUT \
    -d "key=displayname&value=${name}" \
    "${BASE}/ocs/v1.php/cloud/users/${uid}" || true
done

echo "  Users created."

###############################################################################
# b) CREATE FOLDERS (50 total)
###############################################################################
echo ""
echo "[2/9] Creating folders ..."

TOP_FOLDERS=(Documents Images Projects Videos Archives Music Downloads Shared Work Personal)

for f in "${TOP_FOLDERS[@]}"; do
  webdav_mkdir piyush "$PIYUSH_PASS" "$f"
done

declare -A SUBFOLDERS
SUBFOLDERS[Documents]="Reports Contracts Invoices Proposals"
SUBFOLDERS[Images]="Screenshots Wallpapers Profile Events"
SUBFOLDERS[Projects]="CloudSpace Alpha Beta Research"
SUBFOLDERS[Videos]="Recordings Tutorials Meetings Exports"
SUBFOLDERS[Archives]="2024 2025 Q1_2026 Q2_2026"
SUBFOLDERS[Music]="Playlists Downloads Podcasts Albums"
SUBFOLDERS[Downloads]="Software Books Assets Temp"
SUBFOLDERS[Shared]="Team Public Clients Vendors"
SUBFOLDERS[Work]="HR Finance Legal Marketing"
SUBFOLDERS[Personal]="Photos Budget Health Travel"

for parent in "${TOP_FOLDERS[@]}"; do
  for sub in ${SUBFOLDERS[$parent]}; do
    webdav_mkdir piyush "$PIYUSH_PASS" "${parent}/${sub}"
  done
done

echo "  50 folders created."

###############################################################################
# c) UPLOAD FILES (100 total)
###############################################################################
echo ""
echo "[3/9] Uploading files ..."

# Helper to generate realistic file content
gen_report() {
  local title="$1" date="$2"
  cat <<ENDCONTENT
${title}
Generated: ${date}
Author: Piyush Sharma, CloudSpace Engineering
==================================================

Executive Summary
-----------------
This report covers the key metrics and deliverables for the period under review.
Our team has made significant progress across multiple initiatives, with particular
strength in product development and customer acquisition metrics.

Key Highlights:
- Revenue growth of 23% quarter-over-quarter
- Successfully onboarded 15 new enterprise clients
- Reduced system downtime by 40% through infrastructure improvements
- Launched 3 major feature releases ahead of schedule

Detailed Analysis
-----------------
The engineering team completed 47 story points this sprint, exceeding our target
of 40. Code review turnaround time improved to an average of 4 hours. We resolved
142 bugs and shipped 28 new features. The deployment pipeline now runs 35% faster
after the CI/CD optimisation work led by Arjun Singh.

Customer satisfaction scores remain strong at 4.6/5.0, with notable improvements
in the onboarding experience. Feedback from Infosys and TCS accounts has been
particularly positive regarding the new dashboard features.

Action Items:
1. Complete security audit by end of month
2. Finalise vendor contracts for Q3
3. Prepare board presentation materials
4. Schedule architecture review with Deepak Joshi

Next Steps
----------
The team will focus on scaling infrastructure to support the growing client base.
We plan to hire 3 additional engineers and 1 designer by end of Q2 2026.
ENDCONTENT
}

gen_contract() {
  local title="$1" party="$2"
  cat <<ENDCONTENT
${title}
==================================================
Date: 2026-03-15
Parties: CloudSpace Technologies Pvt. Ltd. and ${party}

TERMS AND CONDITIONS
--------------------

1. SCOPE OF WORK
   The Service Provider agrees to deliver the services as described in
   Annexure A of this agreement. All deliverables shall meet the quality
   standards specified in section 4.

2. PAYMENT TERMS
   Payment shall be made within 30 days of invoice receipt via bank transfer.
   Late payments will incur interest at 1.5% per month. All amounts are in INR
   and exclusive of applicable GST.

3. CONFIDENTIALITY
   Both parties agree to maintain strict confidentiality of all proprietary
   information shared during the course of this engagement. This obligation
   survives termination of this agreement for a period of 2 years.

4. TERM AND TERMINATION
   This agreement is effective from the date of signing and shall remain in
   force for 12 months. Either party may terminate with 30 days written notice.
   In case of material breach, the non-breaching party may terminate immediately.

5. INTELLECTUAL PROPERTY
   All work product created under this agreement shall be the exclusive property
   of CloudSpace Technologies. The Service Provider retains no rights to the
   deliverables upon full payment.

6. LIMITATION OF LIABILITY
   Neither party shall be liable for indirect, incidental, or consequential
   damages. Total liability shall not exceed the total fees paid under this
   agreement in the 12 months preceding the claim.

Signed:
_________________________
Piyush Sharma, CTO
CloudSpace Technologies
ENDCONTENT
}

gen_invoice() {
  local num="$1" amount="$2" client="$3"
  cat <<ENDCONTENT
INVOICE
==================================================
Invoice Number: INV-2026-$(printf '%03d' "$num")
Date: 2026-$(printf '%02d' $(( (num % 4) + 1 )))-$(printf '%02d' $(( (num * 3 % 28) + 1 )))
Due Date: 2026-$(printf '%02d' $(( (num % 4) + 2 )))-$(printf '%02d' $(( (num * 3 % 28) + 1 )))

FROM:
CloudSpace Technologies Pvt. Ltd.
42 Tech Park, Whitefield
Bangalore, Karnataka 560066
GSTIN: 29AABCC1234D1ZE

TO:
${client}

ITEMS:
----------------------------------------------------------------------
Description                          Qty    Rate (INR)    Amount (INR)
----------------------------------------------------------------------
Software Development Services         1     ${amount}.00   ${amount}.00
Cloud Infrastructure Setup            1     25000.00       25000.00
Technical Consultation (hours)       10      5000.00       50000.00
----------------------------------------------------------------------
                              Subtotal:                   $((amount + 75000)).00
                              GST (18%):                  $(( (amount + 75000) * 18 / 100 )).00
                              TOTAL:                      $(( (amount + 75000) * 118 / 100 )).00
----------------------------------------------------------------------

Payment Terms: Net 30
Bank Details: HDFC Bank, A/C: 50100XXXXXXX, IFSC: HDFC0001234

Thank you for your business!
ENDCONTENT
}

gen_project_doc() {
  local title="$1" topic="$2"
  cat <<ENDCONTENT
# ${title}

**Project:** CloudSpace
**Author:** Piyush Sharma
**Last Updated:** 2026-04-07

## Overview

${topic} is a critical component of the CloudSpace platform. This document
outlines the current state, design decisions, and implementation details.

## Architecture

The system follows a modular microservices architecture with the following
core components:

- **API Gateway**: Handles authentication, rate limiting, and request routing
- **Core Service**: Business logic and data processing
- **Storage Layer**: File management and metadata indexing
- **Event Bus**: Async communication between services using Redis Streams
- **Cache Layer**: Multi-level caching with Redis and in-memory stores

## Technical Decisions

1. We chose React 18 with TypeScript for the frontend to leverage concurrent
   rendering and strong type safety across the codebase.
2. The backend uses Node.js with Express for API services, with Go for
   performance-critical file processing operations.
3. PostgreSQL serves as the primary datastore with read replicas for scaling.
4. All services are containerised and orchestrated with Kubernetes.

## Current Status

- Phase 1 (Core Features): Complete
- Phase 2 (Collaboration): In Progress (75%)
- Phase 3 (Enterprise): Planning

## Team

| Role | Person | Status |
|------|--------|--------|
| Tech Lead | Piyush Sharma | Active |
| Backend | Gaurav Tiwari | Active |
| Frontend | Rohan Mehta | Active |
| Design | Priya Kapoor | Active |
| DevOps | Arjun Singh | Active |

## References

- Design mockups: /Projects/CloudSpace/design_tokens.md
- API documentation: /Projects/CloudSpace/api_spec.md
- Sprint board: Deck > Sprint 12
ENDCONTENT
}

gen_placeholder() {
  local name="$1" category="$2" index="$3"
  cat <<ENDCONTENT
${name}
Type: ${category} placeholder
Index: ${index}
Created: 2026-04-0$(( (index % 8) + 1 ))
Author: Piyush Sharma

This is a placeholder file for ${name}. In a production environment, this would
contain the actual ${category} content. The file has been generated as part of
the CloudSpace seed data for UI testing purposes.

Metadata:
- Resolution: 1920x1080
- Format: PNG
- Size: Approximately $(( (index * 137 + 500) ))KB
- Tags: cloudspace, ${category}, seed-data
- Description: ${category} item number ${index} captured during the development
  and testing phase of CloudSpace platform Q2 2026.

Notes:
This file was auto-generated by the CloudSpace seed script to provide realistic
folder structures and file counts for frontend development and testing. Each
placeholder maintains a minimum content size to simulate real file properties
in the Nextcloud WebDAV interface.
ENDCONTENT
}

gen_work_doc() {
  local title="$1" dept="$2"
  cat <<ENDCONTENT
${title}
Department: ${dept}
CloudSpace Technologies Pvt. Ltd.
Last Updated: 2026-04-07

==================================================

DOCUMENT OVERVIEW
-----------------
This document contains ${dept} department information for CloudSpace Technologies.
All data is confidential and intended for internal use only.

SECTION 1: CURRENT STATUS
--------------------------
The ${dept} department has been operating at full capacity for Q1 2026. Key
metrics show a 15% improvement over the previous quarter. Team members have
been consistently meeting their targets and contributing to cross-functional
initiatives.

SECTION 2: KEY ITEMS
---------------------
- Monthly review completed for March 2026
- All compliance requirements met for the quarter
- Budget utilisation at 78% of allocated funds
- Three new initiatives approved for Q2

SECTION 3: ACTION ITEMS
-------------------------
1. Complete quarterly review documentation by April 15
2. Submit budget forecasts for Q3 to Finance by April 20
3. Schedule team building activities for May
4. Update standard operating procedures
5. Review and renew vendor contracts expiring in Q2

SECTION 4: TEAM NOTES
-----------------------
Team performance has been excellent. Special recognition to the following
team members for their contributions: Gaurav Tiwari for leading the technical
migration, Neha Gupta for the product launch coordination, and Kavita Patel
for the process improvement initiative that saved 20 hours per week.

CONFIDENTIALITY NOTICE: This document contains proprietary information.
Unauthorised distribution is strictly prohibited.
ENDCONTENT
}

# --- Documents/Reports (10 files) ---
REPORT_NAMES=("Q1_Report_2026" "Q2_Report_2026" "Annual_Review_2025" "Performance_Summary" "Market_Analysis" "Risk_Assessment" "Budget_Forecast" "Competitor_Analysis" "KPI_Dashboard" "Board_Deck")
for i in "${!REPORT_NAMES[@]}"; do
  content=$(gen_report "${REPORT_NAMES[$i]}" "2026-04-0$(( (i % 8) + 1 ))")
  webdav_put piyush "$PIYUSH_PASS" "Documents/Reports/${REPORT_NAMES[$i]}.txt" "$content"
done

# --- Documents/Contracts (5 files) ---
CONTRACT_DATA=(
  "Vendor_Agreement_Infosys:Infosys Ltd."
  "NDA_TechCorp:TechCorp Solutions"
  "SLA_CloudProvider:AWS India"
  "Employment_Contract_Gaurav:Gaurav Tiwari"
  "Freelance_Agreement_Design:DesignStudio Co."
)
for entry in "${CONTRACT_DATA[@]}"; do
  IFS=':' read -r fname party <<< "$entry"
  content=$(gen_contract "$fname" "$party")
  webdav_put piyush "$PIYUSH_PASS" "Documents/Contracts/${fname}.txt" "$content"
done

# --- Documents/Invoices (10 files) ---
CLIENTS=("Infosys Ltd." "Wipro Technologies" "TCS Digital" "HCL Tech" "StartupXYZ" "FinanceHub" "RetailCo" "EdTech Solutions" "HealthCare+" "ManufactureCo")
for i in $(seq 1 10); do
  amount=$(( 50000 + i * 15000 ))
  content=$(gen_invoice "$i" "$amount" "${CLIENTS[$((i-1))]}")
  webdav_put piyush "$PIYUSH_PASS" "Documents/Invoices/INV_2026_$(printf '%03d' $i).txt" "$content"
done

# --- Documents/Proposals (5 files) ---
PROPOSALS=("Product_Proposal_v1" "Partnership_Proposal" "Grant_Proposal" "Feature_Proposal_Deck" "Expansion_Proposal_South")
for p in "${PROPOSALS[@]}"; do
  content=$(gen_report "$p" "2026-03-20")
  webdav_put piyush "$PIYUSH_PASS" "Documents/Proposals/${p}.txt" "$content"
done

# --- Images/Screenshots (10 files) ---
for i in $(seq 1 10); do
  content=$(gen_placeholder "screenshot_$(printf '%03d' $i)" "screenshot" "$i")
  webdav_put piyush "$PIYUSH_PASS" "Images/Screenshots/screenshot_$(printf '%03d' $i).txt" "$content"
done

# --- Projects/CloudSpace (8 files) ---
CS_DOCS=("architecture:System Architecture" "api_spec:API Specification" "design_tokens:Design Tokens" "sprint_plan:Sprint Plan" "changelog:Changelog" "deployment_guide:Deployment Guide" "testing_plan:Testing Plan" "backlog:Product Backlog")
for entry in "${CS_DOCS[@]}"; do
  IFS=':' read -r fname topic <<< "$entry"
  content=$(gen_project_doc "$topic" "$topic")
  webdav_put piyush "$PIYUSH_PASS" "Projects/CloudSpace/${fname}.md" "$content"
done

# --- Projects/Alpha (4 files) ---
ALPHA_DOCS=("requirements" "wireframes" "tech_stack" "milestones")
for d in "${ALPHA_DOCS[@]}"; do
  content=$(gen_project_doc "Project Alpha - ${d}" "${d}")
  webdav_put piyush "$PIYUSH_PASS" "Projects/Alpha/${d}.txt" "$content"
done

# --- Projects/Beta (4 files) ---
BETA_DOCS=("beta_plan" "feedback_log" "release_notes" "known_issues")
for d in "${BETA_DOCS[@]}"; do
  content=$(gen_project_doc "Project Beta - ${d}" "${d}")
  webdav_put piyush "$PIYUSH_PASS" "Projects/Beta/${d}.txt" "$content"
done

# --- Videos/Recordings (8 files) ---
for i in $(seq 1 8); do
  content=$(gen_placeholder "meeting_2026_04_$(printf '%02d' $i)" "meeting recording" "$i")
  webdav_put piyush "$PIYUSH_PASS" "Videos/Recordings/meeting_2026_04_$(printf '%02d' $i).txt" "$content"
done

# --- Archives/2025 (5 files) ---
ARCHIVE_FILES=("backup_jan_2025" "backup_apr_2025" "backup_jul_2025" "backup_oct_2025" "yearend_archive_2025")
for f in "${ARCHIVE_FILES[@]}"; do
  content=$(gen_placeholder "$f" "archive backup" 1)
  webdav_put piyush "$PIYUSH_PASS" "Archives/2025/${f}.txt" "$content"
done

# --- Work/Finance (5 files) ---
FINANCE_FILES=("payroll_mar_2026" "expense_report_q1" "tax_filing_2025" "budget_2026" "audit_trail")
for f in "${FINANCE_FILES[@]}"; do
  content=$(gen_work_doc "$f" "Finance")
  webdav_put piyush "$PIYUSH_PASS" "Work/Finance/${f}.txt" "$content"
done

# --- Work/HR (5 files) ---
HR_FILES=("onboarding_checklist" "leave_policy" "org_chart" "hiring_pipeline" "performance_reviews")
for f in "${HR_FILES[@]}"; do
  content=$(gen_work_doc "$f" "Human Resources")
  webdav_put piyush "$PIYUSH_PASS" "Work/HR/${f}.txt" "$content"
done

# --- Personal/Travel (3 files) ---
TRAVEL_FILES=("trip_goa_2026" "itinerary_mumbai" "visa_checklist")
for f in "${TRAVEL_FILES[@]}"; do
  content=$(gen_work_doc "$f" "Personal Travel")
  webdav_put piyush "$PIYUSH_PASS" "Personal/Travel/${f}.txt" "$content"
done

# --- Downloads/Temp (5 files to reach count) ---
TEMP_FILES=("temp_export_001" "temp_export_002" "temp_export_003" "debug_log_apr" "scratch_notes")
for f in "${TEMP_FILES[@]}"; do
  content=$(gen_placeholder "$f" "temporary file" 1)
  webdav_put piyush "$PIYUSH_PASS" "Downloads/Temp/${f}.txt" "$content"
done

# --- Shared/Team (7 files to reach exactly 100) ---
TEAM_FILES=("team_directory" "meeting_schedule" "project_tracker" "shared_resources" "team_standup_notes" "code_review_guide" "release_checklist")
for f in "${TEAM_FILES[@]}"; do
  content=$(gen_work_doc "$f" "Team Shared")
  webdav_put piyush "$PIYUSH_PASS" "Shared/Team/${f}.txt" "$content"
done

echo "  100 files uploaded."

###############################################################################
# d) CREATE CALENDAR EVENTS (80 total)
###############################################################################
echo ""
echo "[4/9] Creating calendar events ..."

CALDAV_BASE="${BASE}/remote.php/dav/calendars/piyush"

# Create calendars
$CURL -u "piyush:${PIYUSH_PASS}" -X MKCALENDAR \
  -H 'Content-Type: application/xml' \
  -d '<?xml version="1.0" encoding="UTF-8"?>
<C:mkcalendar xmlns:C="urn:ietf:params:xml:ns:caldav" xmlns:D="DAV:" xmlns:A="http://apple.com/ns/ical/">
  <D:set><D:prop>
    <D:displayname>work</D:displayname>
    <A:calendar-color>#317CDB</A:calendar-color>
  </D:prop></D:set>
</C:mkcalendar>' \
  "${CALDAV_BASE}/work/" || true

$CURL -u "piyush:${PIYUSH_PASS}" -X MKCALENDAR \
  -H 'Content-Type: application/xml' \
  -d '<?xml version="1.0" encoding="UTF-8"?>
<C:mkcalendar xmlns:C="urn:ietf:params:xml:ns:caldav" xmlns:D="DAV:" xmlns:A="http://apple.com/ns/ical/">
  <D:set><D:prop>
    <D:displayname>personal</D:displayname>
    <A:calendar-color>#34A853</A:calendar-color>
  </D:prop></D:set>
</C:mkcalendar>' \
  "${CALDAV_BASE}/personal/" || true

# Helper: create a CalDAV event
put_event() {
  local calendar="$1" uid="$2" summary="$3" dtstart="$4" dtend="$5" allday="$6"
  local vevent

  if [ "$allday" = "true" ]; then
    vevent="BEGIN:VCALENDAR
VERSION:2.0
PRODID:-//CloudSpace//Seed//EN
BEGIN:VEVENT
UID:${uid}@cloudspace.home
DTSTAMP:20260407T120000Z
DTSTART;VALUE=DATE:${dtstart}
DTEND;VALUE=DATE:${dtend}
SUMMARY:${summary}
END:VEVENT
END:VCALENDAR"
  else
    vevent="BEGIN:VCALENDAR
VERSION:2.0
PRODID:-//CloudSpace//Seed//EN
BEGIN:VEVENT
UID:${uid}@cloudspace.home
DTSTAMP:20260407T120000Z
DTSTART:${dtstart}
DTEND:${dtend}
SUMMARY:${summary}
END:VEVENT
END:VCALENDAR"
  fi

  $CURL -u "piyush:${PIYUSH_PASS}" -X PUT \
    -H "Content-Type: text/calendar" \
    -d "$vevent" \
    "${CALDAV_BASE}/${calendar}/${uid}.ics" || true
}

# Generate weekday dates for Apr-May 2026
# Apr 2026: Mon=6, Tue=7, Wed=8, ... Sun=12
# May 2026: Fri=1, Sat=2, Sun=3, Mon=4, ...

# WORK CALENDAR — Daily standups Mon-Fri Apr 6 – May 29
STANDUP_DATES=(
  # April 2026 weekdays
  20260406 20260407 20260408 20260409 20260410
  20260413 20260414 20260415 20260416 20260417
  20260420 20260421 20260422 20260423 20260424
  20260427 20260428 20260429 20260430
  # May 2026 weekdays
  20260501 20260504 20260505 20260506 20260507 20260508
  20260511 20260512 20260513 20260514 20260515
  20260518 20260519 20260520 20260521 20260522
  20260525 20260526 20260527 20260528 20260529
)

standup_count=0
for d in "${STANDUP_DATES[@]}"; do
  put_event "work" "standup-${d}" "Daily Standup" "${d}T090000" "${d}T091500" "false"
  standup_count=$((standup_count + 1))
done
echo "  ${standup_count} standups created."

# Sprint Planning
for d in 20260406 20260420 20260504 20260518; do
  put_event "work" "sprint-plan-${d}" "Sprint Planning" "${d}T100000" "${d}T120000" "false"
done

# Sprint Retrospective
for d in 20260417 20260501 20260515 20260529; do
  put_event "work" "sprint-retro-${d}" "Sprint Retrospective" "${d}T160000" "${d}T170000" "false"
done

# Design Review
for d in 20260408 20260422 20260506 20260520; do
  put_event "work" "design-review-${d}" "Design Review" "${d}T140000" "${d}T153000" "false"
done

# 1:1 with Gaurav — every Wednesday
for d in 20260408 20260415 20260422 20260429 20260506 20260513 20260520 20260527; do
  put_event "work" "oneone-gaurav-${d}" "1:1 with Gaurav" "${d}T110000" "${d}T113000" "false"
done

# Team Demo
for d in 20260416 20260430 20260514 20260528; do
  put_event "work" "team-demo-${d}" "Team Demo" "${d}T150000" "${d}T160000" "false"
done

# One-off work events
put_event "work" "quarterly-review" "Quarterly Review" "20260421T090000" "20260421T120000" "false"
put_event "work" "product-roadmap" "Product Roadmap Session" "20260428T140000" "20260428T170000" "false"
put_event "work" "investor-call" "Investor Call" "20260505T100000" "20260505T110000" "false"
put_event "work" "security-audit" "Security Audit" "20260512T090000" "20260512T130000" "false"

# PERSONAL CALENDAR — Team Lunch every Friday
FRIDAYS=(20260410 20260417 20260424 20260501 20260508 20260515 20260522 20260529)
for d in "${FRIDAYS[@]}"; do
  put_event "personal" "team-lunch-${d}" "Team Lunch" "${d}T130000" "${d}T140000" "false"
done

# Doctor Appointment
put_event "personal" "doctor-apr11" "Doctor Appointment" "20260411T100000" "20260411T103000" "false"

# Gym Mon/Wed/Fri
GYM_DATES=(
  20260406 20260408 20260410 20260413 20260415 20260417 20260420 20260422 20260424 20260427 20260429
  20260501 20260504 20260506 20260508 20260511 20260513 20260515 20260518 20260520 20260522 20260525 20260527 20260529
)
# We only need a subset to hit 30 personal total. Gym gets ~10 slots here.
GYM_SUBSET=(20260406 20260408 20260413 20260415 20260420 20260422 20260427 20260429 20260504 20260506)
for d in "${GYM_SUBSET[@]}"; do
  put_event "personal" "gym-${d}" "Gym" "${d}T070000" "${d}T080000" "false"
done

# Other personal events
put_event "personal" "diwali-planning" "Diwali Party Planning" "20260419T180000" "20260419T200000" "false"
put_event "personal" "birthday-rohan" "Birthday: Rohan Mehta" "20260423" "20260424" "true"
put_event "personal" "hackathon-day1" "Weekend Hackathon Day 1" "20260425" "20260426" "true"
put_event "personal" "hackathon-day2" "Weekend Hackathon Day 2" "20260426" "20260427" "true"
put_event "personal" "family-dinner" "Family Dinner" "20260502T190000" "20260502T210000" "false"
put_event "personal" "goa-day1" "Trip to Goa - Day 1" "20260508" "20260509" "true"
put_event "personal" "goa-day2" "Trip to Goa - Day 2" "20260509" "20260510" "true"
put_event "personal" "goa-day3" "Trip to Goa - Day 3" "20260510" "20260511" "true"
put_event "personal" "book-club" "Book Club" "20260516T170000" "20260516T183000" "false"
put_event "personal" "release-celebration" "Release Celebration" "20260522T180000" "20260522T220000" "false"

echo "  Calendar events created."

###############################################################################
# e) CREATE CONTACTS (100 total)
###############################################################################
echo ""
echo "[5/9] Creating contacts ..."

CARDDAV_BASE="${BASE}/remote.php/dav/addressbooks/users/piyush"

# Ensure addressbook exists
$CURL -u "piyush:${PIYUSH_PASS}" -X MKCOL \
  -H "Content-Type: application/xml" \
  -d '<?xml version="1.0" encoding="UTF-8"?>
<D:mkcol xmlns:D="DAV:" xmlns:C="urn:ietf:params:xml:ns:carddav">
  <D:set><D:prop>
    <D:resourcetype><D:collection/><C:addressbook/></D:resourcetype>
    <D:displayname>contacts</D:displayname>
  </D:prop></D:set>
</D:mkcol>' \
  "${CARDDAV_BASE}/contacts/" || true

# Counter for unique phone numbers
PHONE_CTR=9000000001

put_contact() {
  local uid="$1" fn="$2" ln="$3" email="$4" org="$5" title="$6" group="$7"
  local phone="+91 ${PHONE_CTR}"
  PHONE_CTR=$((PHONE_CTR + 1))

  local vcard="BEGIN:VCARD
VERSION:3.0
UID:${uid}
FN:${fn} ${ln}
N:${ln};${fn};;;
EMAIL:${email}
TEL;TYPE=CELL:${phone}
ORG:${org}
TITLE:${title}
ADR;TYPE=WORK:;;Bangalore;Karnataka;;560001;India
CATEGORIES:${group}
END:VCARD"

  $CURL -u "piyush:${PIYUSH_PASS}" -X PUT \
    -H "Content-Type: text/vcard" \
    -d "$vcard" \
    "${CARDDAV_BASE}/contacts/${uid}.vcf" || true
}

put_contact_personal() {
  local uid="$1" fn="$2" ln="$3" email="$4" group="$5"
  local phone="+91 ${PHONE_CTR}"
  PHONE_CTR=$((PHONE_CTR + 1))

  local vcard="BEGIN:VCARD
VERSION:3.0
UID:${uid}
FN:${fn} ${ln}
N:${ln};${fn};;;
EMAIL:${email}
TEL;TYPE=CELL:${phone}
ADR;TYPE=HOME:;;Mumbai;Maharashtra;;400001;India
CATEGORIES:${group}
END:VCARD"

  $CURL -u "piyush:${PIYUSH_PASS}" -X PUT \
    -H "Content-Type: text/vcard" \
    -d "$vcard" \
    "${CARDDAV_BASE}/contacts/${uid}.vcf" || true
}

# --- Colleagues (40) ---
COLLEAGUES=(
  "col-001:Gaurav:Tiwari:gaurav@techrajendra.com:TechRajendra:Engineering Lead"
  "col-002:Rohan:Mehta:rohan@cloudspace.in:CloudSpace:Backend Dev"
  "col-003:Priya:Kapoor:priya@cloudspace.in:CloudSpace:UI Designer"
  "col-004:Arjun:Singh:arjun@cloudspace.in:CloudSpace:DevOps Engineer"
  "col-005:Neha:Gupta:neha@cloudspace.in:CloudSpace:Product Manager"
  "col-006:Vikram:Nair:vikram@cloudspace.in:CloudSpace:Data Scientist"
  "col-007:Anjali:Sharma:anjali@cloudspace.in:CloudSpace:QA Lead"
  "col-008:Rahul:Verma:rahul@cloudspace.in:CloudSpace:Frontend Dev"
  "col-009:Kavita:Patel:kavita@cloudspace.in:CloudSpace:Scrum Master"
  "col-010:Deepak:Joshi:deepak@cloudspace.in:CloudSpace:Architect"
  "col-011:Sneha:Reddy:sneha@cloudspace.in:CloudSpace:Marketing Lead"
  "col-012:Amit:Bose:amit@cloudspace.in:CloudSpace:Security Engineer"
  "col-013:Riya:Chatterjee:riya@cloudspace.in:CloudSpace:HR Manager"
  "col-014:Suresh:Kumar:suresh@cloudspace.in:CloudSpace:Finance Lead"
  "col-015:Manisha:Iyer:manisha@cloudspace.in:CloudSpace:Legal Counsel"
  "col-016:Karan:Malhotra:karan@cloudspace.in:CloudSpace:Sales Manager"
  "col-017:Pooja:Desai:pooja@cloudspace.in:CloudSpace:Customer Success"
  "col-018:Nikhil:Rao:nikhil@cloudspace.in:CloudSpace:Mobile Dev"
  "col-019:Shreya:Banerjee:shreya@cloudspace.in:CloudSpace:Analytics Lead"
  "col-020:Vivek:Menon:vivek@cloudspace.in:CloudSpace:CTO"
  "col-021:Aditi:Nair:aditi@cloudspace.in:CloudSpace:CEO"
  "col-022:Siddharth:Gupta:siddharth@cloudspace.in:CloudSpace:VP Engineering"
  "col-023:Meera:Pillai:meera@cloudspace.in:CloudSpace:VP Product"
  "col-024:Tarun:Khanna:tarun@cloudspace.in:CloudSpace:Lead Designer"
  "col-025:Ravi:Shankar:ravi@cloudspace.in:CloudSpace:Database Admin"
  "col-026:Nandini:Krishnan:nandini@cloudspace.in:CloudSpace:Content Lead"
  "col-027:Alok:Pandey:alok@cloudspace.in:CloudSpace:Cloud Architect"
  "col-028:Tanvi:Doshi:tanvi@cloudspace.in:CloudSpace:Business Analyst"
  "col-029:Mohit:Agarwal:mohit@cloudspace.in:CloudSpace:Support Lead"
  "col-030:Preeti:Saxena:preeti@cloudspace.in:CloudSpace:Office Manager"
  "col-031:Harish:Tiwari:harish@cloudspace.in:CloudSpace:Intern"
  "col-032:Divya:Menon:divya@cloudspace.in:CloudSpace:Intern"
  "col-033:Ritesh:Chandra:ritesh@cloudspace.in:CloudSpace:Senior Dev"
  "col-034:Vandana:Singh:vandana@cloudspace.in:CloudSpace:Project Manager"
  "col-035:Ashish:Patel:ashish@cloudspace.in:CloudSpace:Network Engineer"
  "col-036:Swati:Jain:swati@cloudspace.in:CloudSpace:UX Researcher"
  "col-037:Lokesh:Verma:lokesh@cloudspace.in:CloudSpace:Data Engineer"
  "col-038:Sonali:Ghosh:sonali@cloudspace.in:CloudSpace:Brand Designer"
  "col-039:Prakash:Rao:prakash@cloudspace.in:CloudSpace:Systems Admin"
  "col-040:Gaurav:Mishra:gaurav.m@cloudspace.in:CloudSpace:Tech Writer"
)

for entry in "${COLLEAGUES[@]}"; do
  IFS=':' read -r uid fn ln email org title <<< "$entry"
  put_contact "$uid" "$fn" "$ln" "$email" "$org" "$title" "Colleagues"
done

# --- Clients (20) ---
CLIENTS_CONTACTS=(
  "cli-001:Rajesh:Agarwal:rajesh@infosys.com:Infosys:Director"
  "cli-002:Sunita:Reddy:sunita@wipro.com:Wipro:CTO"
  "cli-003:Arjun:Kapoor:arjun.k@tcs.com:TCS:VP Engineering"
  "cli-004:Meena:Shah:meena@hcl.com:HCL Technologies:Director"
  "cli-005:Vijay:Kumar:vijay@startupxyz.com:StartupXYZ:CEO"
  "cli-006:Anil:Varma:anil@financehub.in:FinanceHub:Managing Director"
  "cli-007:Rekha:Nair:rekha@retailco.in:RetailCo:COO"
  "cli-008:Sunil:Mehta:sunil@edtech.in:EdTech Solutions:Founder"
  "cli-009:Pallavi:Singh:pallavi@healthcareplus.in:HealthCare+:Director"
  "cli-010:Ramesh:Patel:ramesh@manufactureco.in:ManufactureCo:CFO"
  "cli-011:Lakshmi:Rao:lakshmi@greenenergy.in:GreenEnergy:CEO"
  "cli-012:Naveen:Joshi:naveen@insuretech.in:InsureTech:CTO"
  "cli-013:Chitra:Murthy:chitra@bankingsys.in:BankingSys:VP Operations"
  "cli-014:Santosh:Kumar:santosh@logicorp.in:LogiCorp:Managing Director"
  "cli-015:Deepika:Sood:deepika@fashionapp.in:FashionApp:Founder"
  "cli-016:Rohit:Malhotra:rohit@mediahouse.in:MediaHouse:Director"
  "cli-017:Prabhath:Nair:prabhath@agritech.in:AgriTech:CEO"
  "cli-018:Shobha:Reddy:shobha@realestateco.in:RealEstateCo:COO"
  "cli-019:Kishore:Bose:kishore@automationco.in:AutomationCo:CTO"
  "cli-020:Varsha:Iyer:varsha@cloudservices.in:CloudServices:VP Sales"
)

for entry in "${CLIENTS_CONTACTS[@]}"; do
  IFS=':' read -r uid fn ln email org title <<< "$entry"
  put_contact "$uid" "$fn" "$ln" "$email" "$org" "$title" "Clients"
done

# --- Vendors (15) ---
VENDORS=(
  "ven-001:Sanjay:Mishra:sanjay@awsindia.com:AWS India:Account Manager"
  "ven-002:Anita:Deshmukh:anita@azure.ms:Microsoft Azure:Solutions Architect"
  "ven-003:Pankaj:Gupta:pankaj@gcp.google.com:Google Cloud:Partner Engineer"
  "ven-004:Revathi:Krishnan:revathi@datadog.com:Datadog:Sales Engineer"
  "ven-005:Sudhir:Naik:sudhir@github.com:GitHub Enterprise:Account Exec"
  "ven-006:Meghna:Pillai:meghna@figma.com:Figma:Enterprise Sales"
  "ven-007:Ajay:Thakur:ajay@slack.com:Slack:Partner Manager"
  "ven-008:Bharati:Venkat:bharati@notion.so:Notion:Sales Lead"
  "ven-009:Girish:Yadav:girish@vercel.com:Vercel:Solutions Engineer"
  "ven-010:Kamala:Rangan:kamala@stripe.com:Stripe India:Integration Specialist"
  "ven-011:Dinesh:Shetty:dinesh@cloudflare.com:Cloudflare:Account Manager"
  "ven-012:Janaki:Subramanian:janaki@twilio.com:Twilio:Developer Advocate"
  "ven-013:Manoj:Hegde:manoj@sentry.io:Sentry:Sales Engineer"
  "ven-014:Usha:Mathur:usha@atlassian.com:Atlassian:Partner Manager"
  "ven-015:Rajiv:Menon:rajiv@elastic.co:Elastic:Solutions Architect"
)

for entry in "${VENDORS[@]}"; do
  IFS=':' read -r uid fn ln email org title <<< "$entry"
  put_contact "$uid" "$fn" "$ln" "$email" "$org" "$title" "Vendors"
done

# --- Friends (15) ---
FRIENDS=(
  "fri-001:Aakash:Sharma:aakash.sharma@gmail.com"
  "fri-002:Bhavna:Reddy:bhavna.r@gmail.com"
  "fri-003:Chirag:Patil:chirag.p@yahoo.com"
  "fri-004:Disha:Nair:disha.nair@gmail.com"
  "fri-005:Esha:Kapoor:esha.kapoor@outlook.com"
  "fri-006:Farhan:Khan:farhan.k@gmail.com"
  "fri-007:Gauri:Bhat:gauri.bhat@gmail.com"
  "fri-008:Hemant:Joshi:hemant.j@yahoo.com"
  "fri-009:Isha:Goyal:isha.goyal@gmail.com"
  "fri-010:Jayesh:Chauhan:jayesh.c@gmail.com"
  "fri-011:Komal:Sinha:komal.s@outlook.com"
  "fri-012:Lalit:Bhatt:lalit.bhatt@gmail.com"
  "fri-013:Mitali:Das:mitali.das@gmail.com"
  "fri-014:Nitin:Rawat:nitin.r@yahoo.com"
  "fri-015:Omkar:Deshpande:omkar.d@gmail.com"
)

for entry in "${FRIENDS[@]}"; do
  IFS=':' read -r uid fn ln email <<< "$entry"
  put_contact_personal "$uid" "$fn" "$ln" "$email" "Friends"
done

# --- Family (10) ---
FAMILY=(
  "fam-001:Rajendra:Sharma:rajendra.sharma@gmail.com"
  "fam-002:Sunita:Sharma:sunita.sharma@gmail.com"
  "fam-003:Ankit:Sharma:ankit.sharma@gmail.com"
  "fam-004:Meenakshi:Sharma:meenakshi.s@gmail.com"
  "fam-005:Vivek:Sharma:vivek.sharma@yahoo.com"
  "fam-006:Shalini:Kapoor:shalini.k@gmail.com"
  "fam-007:Ramesh:Sharma:ramesh.sharma@gmail.com"
  "fam-008:Kamla:Devi:kamla.devi@gmail.com"
  "fam-009:Deepa:Sharma:deepa.sharma@gmail.com"
  "fam-010:Suresh:Sharma:suresh.sharma@yahoo.com"
)

for entry in "${FAMILY[@]}"; do
  IFS=':' read -r uid fn ln email <<< "$entry"
  put_contact_personal "$uid" "$fn" "$ln" "$email" "Family"
done

echo "  100 contacts created."

###############################################################################
# f) CREATE NOTES (50 total)
###############################################################################
echo ""
echo "[6/9] Creating notes ..."

create_note() {
  local title="$1" content="$2" category="$3" favorite="$4"
  local fav_val="false"
  [ "$favorite" = "1" ] && fav_val="true"

  local json
  json=$(cat <<ENDJSON
{
  "title": "${title}",
  "content": "${content}",
  "category": "${category}",
  "favorite": ${fav_val}
}
ENDJSON
)

  $CURL -u "piyush:${PIYUSH_PASS}" \
    -H "Content-Type: application/json" \
    -X POST -d "$json" \
    "${BASE}/index.php/apps/notes/api/v1/notes" || true
}

# Helper to escape content for JSON
json_escape() {
  printf '%s' "$1" | python3 -c 'import json,sys; print(json.dumps(sys.stdin.read())[1:-1])' 2>/dev/null || \
  printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g; s/\t/\\t/g' | tr '\n' '\\' | sed 's/\\/\\n/g'
}

# --- Pinned notes (10) ---
NOTE_CONTENT=$(json_escape "# Project Ideas

## Active Ideas

### 1. CloudSpace Mobile App
A native mobile companion app for CloudSpace that provides quick access to files, notifications, and collaboration features. Target platforms: iOS and Android using React Native.

### 2. AI-Powered File Search
Integrate a machine learning model for semantic file search. Users should be able to search by describing what they are looking for rather than exact file names. Consider using embeddings for document similarity.

### 3. Real-time Collaboration
Google Docs-style real-time editing for text files and markdown documents. Use CRDT (Conflict-free Replicated Data Types) for conflict resolution. WebSocket-based sync layer.

### 4. Dashboard Builder
Allow users to create custom dashboards with widgets showing calendar events, recent files, task progress, and team activity. Drag-and-drop layout editor.

### 5. Workflow Automation
A visual workflow builder that lets users create automated actions. For example: when a file is uploaded to a specific folder, notify a Slack channel and create a Deck card.

## Backlog Ideas

- End-to-end encryption for sensitive folders
- Integration with Jira and Linear for issue tracking
- Custom themes and branding for enterprise accounts
- Audit logging and compliance reporting
- Video conferencing integration with Jitsi
- Plugin marketplace for third-party extensions

## Evaluation Criteria

| Criterion | Weight |
|-----------|--------|
| User Impact | 30% |
| Technical Feasibility | 25% |
| Strategic Alignment | 25% |
| Development Effort | 20% |

## Next Steps

1. Score each idea against criteria
2. Present top 3 to leadership team by April 15
3. Create detailed RFC for selected idea
4. Begin prototyping in Sprint 13")
create_note "Project Ideas" "$NOTE_CONTENT" "Work" 1

NOTE_CONTENT=$(json_escape "# CloudSpace Architecture

## System Overview

CloudSpace is a modern React-based frontend for Nextcloud that provides an enhanced user experience for file management, collaboration, and productivity.

## Architecture Layers

### Frontend (React 18 + TypeScript)
- **State Management**: Zustand for global state, React Query for server state
- **Routing**: React Router v6 with lazy-loaded routes
- **Styling**: Tailwind CSS with custom design tokens
- **Components**: Headless UI + Radix primitives with custom styling
- **Build**: Vite with SWC for fast compilation

### API Layer
- Nextcloud OCS REST API for user management and shares
- WebDAV for file operations (upload, download, move, copy)
- CalDAV/CardDAV for calendar and contacts
- Custom API endpoints via Nextcloud app framework

### Authentication
- Session-based auth with Nextcloud login flow v2
- App passwords for API access
- OAuth2 for third-party integrations

## Key Design Decisions

1. **Why React over Vue?** While Nextcloud uses Vue internally, our team has deeper React expertise. We use the REST APIs rather than extending the Nextcloud frontend directly.

2. **Why Zustand over Redux?** Simpler API, less boilerplate, better TypeScript support. Our state management needs are moderate and do not warrant Redux complexity.

3. **Why Tailwind?** Consistent design system, rapid prototyping, excellent dark mode support, and tree-shaking for minimal bundle size.

## Infrastructure

- Docker Compose for local development
- Kubernetes (EKS) for production
- PostgreSQL for Nextcloud database
- Redis for caching and session storage
- MinIO for S3-compatible object storage
- Caddy as reverse proxy with automatic HTTPS

## Monitoring

- Prometheus + Grafana for metrics
- Loki for log aggregation
- Sentry for error tracking
- Lighthouse CI for performance regression testing")
create_note "CloudSpace Architecture" "$NOTE_CONTENT" "Work" 1

NOTE_CONTENT=$(json_escape "# Meeting Minutes 2026-04-07

## Sprint 12 Standup - Tuesday

**Date:** April 7, 2026
**Attendees:** Piyush, Gaurav, Rohan, Priya, Arjun, Neha

### Updates

**Piyush (Tech Lead)**
- Completed API integration for file sharing module
- Reviewed PRs for calendar sync feature
- Blocker: Need design review for notification panel

**Gaurav (Backend)**
- Implemented WebDAV streaming for large file uploads
- Fixed pagination bug in file listing endpoint
- Working on batch operations API

**Rohan (Frontend)**
- Finished drag-and-drop file upload component
- Started on folder tree sidebar redesign
- Need input on breadcrumb navigation pattern

**Priya (Design)**
- Delivered high-fidelity mockups for settings page
- User testing session scheduled for Thursday
- Working on dark mode colour palette refinements

**Arjun (DevOps)**
- Migrated CI pipeline to GitHub Actions
- Set up staging environment with SSL
- Investigating intermittent deployment failures

**Neha (Product)**
- Finalised Q2 roadmap priorities
- Customer feedback analysis complete
- Scheduling stakeholder demo for April 16

### Action Items

- [ ] Piyush: Schedule design review with Priya by Wednesday
- [ ] Gaurav: Share batch operations API spec by Thursday
- [ ] Rohan: Create PR for breadcrumb component
- [ ] Arjun: Root cause analysis on deployment failures
- [ ] Neha: Send demo invite to stakeholders
- [ ] All: Update Deck board with sprint progress

### Decisions

1. Approved: Use WebSocket for real-time file sync notifications
2. Deferred: Mobile responsive layout to Sprint 13
3. Agreed: Code freeze for v1.0 on May 15")
create_note "Meeting Minutes 2026-04-07" "$NOTE_CONTENT" "Work" 1

NOTE_CONTENT=$(json_escape "# Sprint 12 Goals

## Sprint Duration
April 6 - April 17, 2026 (2 weeks)

## Sprint Goal
Complete core file management features and begin calendar integration for CloudSpace v1.0.

## Committed Stories

### Must Have (P0)
1. **CS-101**: File upload with drag-and-drop (8 pts) - Rohan
2. **CS-102**: File download and preview (5 pts) - Rohan
3. **CS-103**: Folder creation and navigation (5 pts) - Gaurav
4. **CS-104**: File sharing with permissions (8 pts) - Piyush
5. **CS-105**: WebDAV integration layer (13 pts) - Gaurav

### Should Have (P1)
6. **CS-106**: Calendar view component (8 pts) - Rohan
7. **CS-107**: CalDAV sync service (8 pts) - Gaurav
8. **CS-108**: Settings page UI (5 pts) - Priya
9. **CS-109**: CI/CD pipeline setup (5 pts) - Arjun

### Nice to Have (P2)
10. **CS-110**: Dark mode toggle (3 pts) - Priya
11. **CS-111**: Keyboard shortcuts (3 pts) - Rohan
12. **CS-112**: Search functionality (5 pts) - Piyush

## Velocity
- Last sprint: 52 points
- Committed this sprint: 76 points
- Stretch: 11 points

## Risks
- Gaurav on PTO April 13-14 (adjusted load)
- CalDAV spec complexity may slow CS-107
- Design reviews pending for CS-108

## Definition of Done
- Code reviewed and approved
- Unit tests passing (>80% coverage)
- Integration tests for API endpoints
- Documented in API spec
- Deployed to staging
- Product sign-off from Neha")
create_note "Sprint 12 Goals" "$NOTE_CONTENT" "Work" 1

NOTE_CONTENT=$(json_escape "# Q2 OKRs

## Company-Level OKRs (Q2 2026)

### Objective 1: Launch CloudSpace v1.0
**Key Results:**
- KR1: Complete all P0 features by May 15 (currently 65%)
- KR2: Achieve <2s page load time on 3G networks
- KR3: Zero critical bugs in production for 2 consecutive weeks
- KR4: Onboard 5 beta testers from target companies

### Objective 2: Build a Scalable Engineering Team
**Key Results:**
- KR1: Hire 3 engineers (2 backend, 1 frontend) by June 15
- KR2: Reduce PR review time to <4 hours average
- KR3: Achieve 85% sprint commitment completion rate
- KR4: Establish on-call rotation with <15min response time

### Objective 3: Establish Market Presence
**Key Results:**
- KR1: Publish 8 technical blog posts
- KR2: Present at 2 conferences or meetups
- KR3: Grow GitHub stars to 500
- KR4: Generate 50 inbound leads from content marketing

## Team-Level OKRs

### Engineering
- Ship WebDAV, CalDAV, and CardDAV integrations
- Achieve 80% test coverage across codebase
- Reduce build time to <60 seconds

### Design
- Complete design system v2 with dark mode
- Run 10 user testing sessions
- Create component library in Figma

### Product
- Validate 5 feature hypotheses with user research
- Maintain NPS score above 50
- Document 20 user stories with acceptance criteria

## Tracking
Updated weekly in Monday stand-up. Mid-quarter review: May 11.")
create_note "Q2 OKRs" "$NOTE_CONTENT" "Work" 1

NOTE_CONTENT=$(json_escape "# Tech Debt Tracker

## Critical (Fix This Sprint)

### 1. Unhandled Promise Rejections in API Layer
- **File:** src/api/client.ts
- **Impact:** Silent failures in file operations
- **Fix:** Add global error boundary and retry logic
- **Owner:** Gaurav
- **Estimated Effort:** 4 hours

### 2. Memory Leak in File Preview Component
- **File:** src/components/FilePreview.tsx
- **Impact:** Browser tab crashes after viewing 50+ files
- **Fix:** Cleanup useEffect subscriptions, implement virtualisation
- **Owner:** Rohan
- **Estimated Effort:** 6 hours

## High (Fix This Quarter)

### 3. Inconsistent Date Handling
- Multiple date libraries in use (dayjs, date-fns, native Date)
- Standardise on dayjs across the codebase
- 23 files affected

### 4. CSS Bundle Size
- Tailwind purge not configured correctly for dynamic classes
- Current CSS: 340KB, target: <50KB
- Need to audit string concatenation patterns

### 5. Test Flakiness
- 8 tests intermittently failing in CI
- Root cause: shared test state and timing issues
- Need test isolation and deterministic mocks

## Medium (Backlog)

### 6. TypeScript strict mode
- Currently using loose settings
- 142 any types to eliminate
- Enable strictNullChecks first

### 7. API Response Caching
- No caching layer for repeated API calls
- React Query configured but not used consistently
- 15 components making redundant requests

### 8. Accessibility Audit
- 34 WCAG violations found by axe-core
- Missing aria labels on interactive elements
- Focus management incomplete in modals

## Resolved (Last 30 Days)
- Fixed N+1 query in folder listing (Apr 2)
- Removed unused dependencies saving 2MB (Mar 28)
- Migrated from Webpack to Vite (Mar 21)")
create_note "Tech Debt Tracker" "$NOTE_CONTENT" "Work" 1

NOTE_CONTENT=$(json_escape "# Personal Goals 2026

## Health & Fitness
- [ ] Run 3 times per week (track in Strava)
- [ ] Complete a half marathon by October
- [ ] Maintain gym schedule: Mon/Wed/Fri mornings
- [ ] Drink 3L water daily
- [ ] Sleep 7+ hours consistently
- [x] Annual health checkup (completed March)

## Professional Development
- [ ] Complete AWS Solutions Architect certification by June
- [ ] Read 24 technical books (2 per month)
- [ ] Write 12 blog posts on engineering topics
- [ ] Give 2 conference talks
- [ ] Mentor 2 junior engineers
- [ ] Learn Rust basics by September

## Financial
- [ ] Max out PPF contribution
- [ ] Build 6 months emergency fund
- [ ] Start SIP in index fund (done - Jan)
- [ ] Review and rebalance portfolio quarterly
- [ ] Complete tax planning by January each year

## Personal
- [ ] Travel to 3 new places (Goa booked May!)
- [ ] Learn to cook 20 new recipes
- [ ] Read 12 non-fiction books
- [ ] Practice meditation daily (Headspace)
- [ ] Reconnect with 5 old friends
- [ ] Volunteer for a cause once a month

## Quarterly Review Schedule
- Q1 Review: April 5 (done)
- Q2 Review: July 5
- Q3 Review: October 5
- Q4 Review: January 5, 2027

## Progress Tracking
Using this note + Notion habit tracker. Monthly reflection on first Sunday.")
create_note "Personal Goals 2026" "$NOTE_CONTENT" "Personal" 1

NOTE_CONTENT=$(json_escape "# Reading List

## Currently Reading
- **Designing Data-Intensive Applications** by Martin Kleppmann (Chapter 9)
- **The Staff Engineer's Path** by Tanya Reilly (Chapter 5)

## Up Next
1. System Design Interview Vol 2 - Alex Xu
2. Building Microservices 2nd Ed - Sam Newman
3. Fundamentals of Software Architecture - Richards & Ford
4. A Philosophy of Software Design - John Ousterhout
5. The Phoenix Project - Gene Kim

## Completed 2026
1. ~~Clean Code~~ - Robert Martin (Jan)
2. ~~Atomic Habits~~ - James Clear (Jan)
3. ~~The Pragmatic Programmer~~ - Hunt & Thomas (Feb)
4. ~~Refactoring~~ - Martin Fowler (Feb)
5. ~~Team Topologies~~ - Skelton & Pais (Mar)
6. ~~An Elegant Puzzle~~ - Will Larson (Mar)
7. ~~Sapiens~~ - Yuval Noah Harari (Apr, in progress)

## Book Notes

### Designing Data-Intensive Applications
Key takeaways so far:
- Understand your data model before choosing a database
- Replication and partitioning are fundamental trade-offs
- Stream processing is often better than batch for real-time needs
- The CAP theorem is more nuanced than commonly presented

### Team Topologies
- Four team types: stream-aligned, enabling, complicated subsystem, platform
- Minimize cognitive load through clear team boundaries
- Team interaction modes: collaboration, X-as-a-Service, facilitating
- Applied this thinking to our CloudSpace team structure

## Want to Read (No Priority)
- Thinking in Systems - Donella Meadows
- The Manager's Path - Camille Fournier
- Accelerate - Forsgren, Humble, Kim
- Release It! - Michael Nygard
- Domain-Driven Design - Eric Evans")
create_note "Reading List" "$NOTE_CONTENT" "Personal" 1

NOTE_CONTENT=$(json_escape "# Interview Questions Bank

## System Design Questions

### 1. Design a File Storage System (like Dropbox)
**Key Points:**
- Chunked file upload with deduplication
- Metadata service vs block storage separation
- Sync protocol design (delta sync)
- Conflict resolution strategies
- CDN for file delivery

### 2. Design a Real-time Collaboration Tool
**Key Points:**
- CRDT vs OT for conflict resolution
- WebSocket connection management at scale
- Presence and cursor tracking
- Document versioning and history
- Operational transform performance

### 3. Design a Notification System
**Key Points:**
- Push vs pull model
- Priority queues for urgency levels
- Rate limiting and batching
- Multi-channel delivery (email, push, in-app)
- User preference management

## Coding Questions (Senior Level)

### Data Structures
1. Implement an LRU Cache with O(1) operations
2. Design a time-based key-value store
3. Implement a trie with autocomplete
4. Build a task scheduler with priorities

### Algorithms
1. Find k closest points to origin
2. Merge k sorted linked lists
3. Design a hit counter for the past 5 minutes
4. Implement rate limiter (token bucket)

## Behavioural Questions

### Leadership
- Tell me about a time you made a difficult technical decision
- How do you handle disagreements with team members?
- Describe a project that failed and what you learned

### Culture Fit
- What does your ideal engineering culture look like?
- How do you stay current with technology?
- What is your approach to code reviews?

## Interview Process Notes
- Phone screen: 30 min (coding + culture)
- Technical round 1: System design (45 min)
- Technical round 2: Coding (60 min)
- Hiring manager: Leadership + culture (45 min)
- Bar raiser: Cross-functional assessment (30 min)")
create_note "Interview Questions Bank" "$NOTE_CONTENT" "Work" 1

NOTE_CONTENT=$(json_escape "# Team Norms & Agreements

## Working Hours
- Core hours: 10:00 AM - 4:00 PM IST
- Flexible start/end outside core hours
- No meetings before 10 AM or after 5 PM
- Respect time zones for remote team members

## Communication

### Channels
- **Urgent/Blocking:** Phone call or Talk direct message
- **Same-day response:** Talk group channels
- **Next business day:** Email
- **Async discussion:** Deck card comments

### Norms
- Default to async communication
- Use threads in group chats
- Include context in messages (don't just say 'hi')
- Update status when unavailable
- Document decisions in notes, not just chat

## Code Review

### Expectations
- Review within 4 hours during core hours
- Minimum 1 approval required for merge
- 2 approvals for infrastructure or security changes
- Use conventional comments: nit, suggestion, question, issue, blocker
- Be kind, be specific, be constructive

### PR Standards
- Keep PRs under 400 lines of changes
- Include description with context and testing steps
- Link to relevant Deck card
- Add screenshots for UI changes
- Self-review before requesting review

## Meetings

### Standing Meetings
- Daily standup: 9:00 AM (15 min max)
- Sprint planning: Every other Monday (2 hours)
- Sprint retro: Every other Friday (1 hour)
- Design review: Bi-weekly Wednesday (1.5 hours)

### Meeting Norms
- Start and end on time
- Have an agenda before the meeting
- Designate a note-taker
- End with clear action items and owners
- Cancel if no agenda or not enough attendees

## On-Call
- Rotation: Weekly, starting Monday
- Response time: 15 minutes for P0, 1 hour for P1
- Handoff document required at rotation change
- Post-mortem within 48 hours for any incident")
create_note "Team Norms & Agreements" "$NOTE_CONTENT" "Work" 1

# --- Meeting Notes (10) ---
MEETING_WEEKS=("2026-04-06" "2026-04-13" "2026-04-20" "2026-04-27" "2026-05-04" "2026-05-11" "2026-05-18" "2026-05-25" "2026-06-01" "2026-06-08")
MEETING_TOPICS=("Sprint kickoff and Q2 planning" "File upload feature review" "Calendar integration progress" "Mid-sprint checkpoint" "Sprint 12 retrospective" "Sprint 13 planning" "Design system review" "Performance optimization" "Security audit findings" "Release planning for v1.0")

for i in "${!MEETING_WEEKS[@]}"; do
  date="${MEETING_WEEKS[$i]}"
  topic="${MEETING_TOPICS[$i]}"
  NOTE_CONTENT=$(json_escape "# Meeting Notes - ${date}

## Topic: ${topic}

**Date:** ${date}
**Attendees:** Piyush Sharma, Gaurav Tiwari, Rohan Mehta, Priya Kapoor, Arjun Singh, Neha Gupta

## Agenda

1. Status updates from each team member
2. Discussion: ${topic}
3. Blockers and dependencies
4. Action items and next steps

## Discussion Summary

The team discussed the current state of ${topic}. Key points raised included the need for better coordination between frontend and backend teams, timeline concerns for the upcoming milestone, and resource allocation for the next sprint. Gaurav presented the technical analysis showing that our current approach is on track, though some refactoring may be needed in the API layer.

Priya shared the latest design mockups which received positive feedback from the group. The team agreed to proceed with option B for the navigation redesign. Arjun flagged a potential infrastructure issue that needs investigation before the next deployment.

Neha provided an update on customer feedback, highlighting three recurring themes: faster file operations, better mobile experience, and improved search functionality. These will be factored into the Q2 roadmap prioritisation.

## Decisions Made

1. Approved the proposed timeline for ${topic}
2. Agreed to allocate additional resources to testing
3. Decided to defer the mobile responsive work to Sprint 13
4. Approved Arjun's proposal for infrastructure upgrade

## Action Items

- [ ] Piyush: Review and merge pending PRs by Wednesday
- [ ] Gaurav: Complete API refactoring by Friday
- [ ] Rohan: Update frontend components per new design
- [ ] Priya: Deliver final mockups for review
- [ ] Arjun: Investigate infrastructure issue and report back
- [ ] Neha: Update roadmap document with new priorities

## Next Meeting
Same time next week. Agenda to be shared by Monday morning.")
  create_note "Meeting Notes - ${date}" "$NOTE_CONTENT" "Work" 0
done

# --- Technical Notes (10) ---
TECH_TITLES=("API Design Thoughts" "Database Schema Notes" "Deployment Checklist" "Performance Tuning" "Security Review" "Code Review Guidelines" "Git Workflow" "Testing Strategy" "Monitoring Setup" "Incident Runbook")
TECH_TOPICS=("REST API design patterns and versioning strategy" "PostgreSQL schema design and migration approach" "Step-by-step deployment procedure for production" "Frontend and backend performance optimization techniques" "Security vulnerabilities assessment and remediation plan" "Best practices for effective code reviews" "Git branching strategy and merge workflow" "Unit, integration, and e2e testing approach" "Prometheus, Grafana, and alerting configuration" "Incident response procedures and escalation paths")

for i in "${!TECH_TITLES[@]}"; do
  title="${TECH_TITLES[$i]}"
  topic="${TECH_TOPICS[$i]}"
  NOTE_CONTENT=$(json_escape "# ${title}

## Overview

This document covers ${topic} for the CloudSpace project. It serves as a living reference for the engineering team and should be updated as our practices evolve.

## Context

As CloudSpace grows in complexity, having well-documented technical practices becomes increasingly important. This note captures our current thinking and decisions around ${title,,} to ensure consistency across the team.

## Key Principles

1. **Simplicity First:** Choose the simplest solution that meets requirements. Avoid over-engineering and premature optimisation. We can always add complexity later when we have data to justify it.

2. **Consistency:** Follow established patterns within the codebase. When introducing new patterns, document the rationale and update this guide accordingly.

3. **Observability:** Every system should be measurable. Add logging, metrics, and tracing from the start rather than retrofitting later.

4. **Security by Default:** Consider security implications in every design decision. Follow the principle of least privilege and defense in depth.

## Current Approach

Our current approach to ${title,,} involves several key components. The engineering team has agreed on the following standards after extensive discussion and experimentation during the early development phase.

The primary tools and technologies we use include TypeScript for type safety, React for the frontend layer, Node.js for backend services, and PostgreSQL for data persistence. Our CI/CD pipeline runs on GitHub Actions with automated testing and deployment to our Kubernetes cluster.

## Best Practices

- Document all decisions with context and rationale
- Review and update this guide quarterly
- Share learnings in team retrospectives
- Pair on complex tasks to spread knowledge
- Write ADRs (Architecture Decision Records) for significant changes
- Maintain runbooks for operational procedures

## References

- CloudSpace Architecture document
- Sprint planning notes
- Confluence technical wiki
- Team Norms and Agreements note

## Last Updated
April 7, 2026 by Piyush Sharma")
  create_note "$title" "$NOTE_CONTENT" "Work" 0
done

# --- Personal Notes (10) ---
PERSONAL_TITLES=("Grocery List" "Travel Plans 2026" "Book Summaries" "Workout Log April" "Budget Tracker Q2" "Recipe Notes" "Birthday Reminders" "Learning Goals" "Journal Entry April" "Wish List")
PERSONAL_TOPICS=("Weekly grocery shopping list and meal prep" "Upcoming travel plans and bookings" "Summaries of recently read books" "Daily workout tracking and progress" "Monthly budget and expense tracking" "Favourite recipes and cooking notes" "Important birthdays and gift ideas" "Skills and technologies to learn" "Personal reflections and journaling" "Things to buy or experience someday")

for i in "${!PERSONAL_TITLES[@]}"; do
  title="${PERSONAL_TITLES[$i]}"
  topic="${PERSONAL_TOPICS[$i]}"
  NOTE_CONTENT=$(json_escape "# ${title}

## ${topic}

This note tracks ${topic,,}. Updated regularly as part of personal organisation system.

## Current Items

### High Priority
- Complete the quarterly review and planning session
- Book flights for the Goa trip in May (check MakeMyTrip and Cleartrip)
- Renew gym membership before it expires on April 30
- Schedule dentist appointment that has been pending since March
- Order new running shoes from Decathlon

### Medium Priority
- Research meal prep containers and buy a set of 10
- Update budget spreadsheet with March expenses
- Plan weekend activities for the next month
- Buy birthday gift for Rohan (April 23)
- Organise digital photos from the last quarter

### Low Priority
- Try the new South Indian restaurant in Koramangala
- Watch the documentary series Neha recommended
- Clean up and organise the home office
- Donate old clothes and books
- Update LinkedIn profile with recent projects

## Notes and Observations

This has been a productive month overall. The balance between work commitments and personal time has improved since implementing the time-blocking technique. Morning workouts are now a consistent habit, though weekend consistency could be better.

The budget is on track for Q2 with some room for the Goa trip expenses. Need to be mindful of dining out frequency which increased in March. Cooking at home more often would help both budget and health goals.

Reading has been going well - finished two books in March which keeps me on track for the yearly goal of 24 books. Currently enjoying the technical content more than fiction, which is unusual for this time of year.

## Reminders

- Vitamins and supplements reorder: Monthly
- Car service: Every 5000 km (next at 45000)
- Water filter change: Every 3 months (next: May)
- Insurance renewal: August 2026
- Passport renewal: Check expiry date

Last updated: April 7, 2026")
  create_note "$title" "$NOTE_CONTENT" "Personal" 0
done

# --- Research Notes (10) ---
RESEARCH_TITLES=("Competitor Research" "Market Sizing Analysis" "User Interview Notes" "Feature Brainstorm" "Design Patterns Reference" "Open Source Tools Evaluation" "Conference Notes - React Conf" "Podcast Summaries" "Article Summaries" "Industry Trends 2026")
RESEARCH_TOPICS=("Analysis of competing products and positioning" "Total addressable market and growth projections" "Key insights from user research interviews" "Feature ideation and prioritisation" "Software design patterns for reference" "Evaluation of open source tools for our stack" "Notes from React Conf 2026 sessions" "Key takeaways from tech podcasts" "Summaries of important industry articles" "Technology and industry trends for 2026")

for i in "${!RESEARCH_TITLES[@]}"; do
  title="${RESEARCH_TITLES[$i]}"
  topic="${RESEARCH_TOPICS[$i]}"
  NOTE_CONTENT=$(json_escape "# ${title}

## ${topic}

**Category:** Research
**Author:** Piyush Sharma
**Date:** April 2026

## Summary

This research note covers ${topic,,}. The findings here inform our product strategy and technical decisions for CloudSpace.

## Key Findings

### Finding 1: Market Opportunity
The market for self-hosted collaboration platforms is growing at 25% CAGR. Enterprise customers are increasingly concerned about data sovereignty and are looking for alternatives to SaaS-only solutions. Our positioning as a modern UI layer on top of Nextcloud addresses this gap effectively.

### Finding 2: User Expectations
Users expect sub-second response times for file operations and real-time sync across devices. The top three requested features across competitor platforms are: smart search, seamless mobile experience, and AI-powered organisation. These align well with our product roadmap.

### Finding 3: Technical Landscape
The React ecosystem continues to mature with server components and improved hydration. WebAssembly is enabling new possibilities for client-side processing of large files. Edge computing is becoming more accessible for file distribution.

## Detailed Analysis

The research involved reviewing 15 competing products, analysing 200 user reviews, conducting 8 user interviews, and reviewing industry analyst reports from Gartner and Forrester.

Key competitors include Seafile, ownCloud, Syncthing, and Tresorit. Each has strengths in different areas but none offer the combination of a modern React UI with Nextcloud's extensive ecosystem. This represents our core differentiation.

User interviews revealed that the onboarding experience is critical - users form opinions within the first 5 minutes of use. Our focus on a clean, intuitive interface aligns with this insight.

## Recommendations

1. Prioritise search functionality in the next quarter
2. Invest in mobile-responsive design early
3. Build a plugin system to leverage community contributions
4. Consider AI features for file categorisation and search
5. Partner with enterprise customers for early feedback

## Sources

- Gartner Magic Quadrant for Content Collaboration Platforms 2026
- Forrester Wave: Enterprise File Sync and Share 2025
- User interviews conducted January-March 2026
- Product Hunt and G2 reviews analysis

## Next Steps

Present findings to product team on April 15. Incorporate into Q3 planning cycle.")
  create_note "$title" "$NOTE_CONTENT" "Research" 0
done

echo "  50 notes created."

###############################################################################
# g) CREATE DECK BOARDS (20 boards, 4 stacks each, 10 cards per stack)
###############################################################################
echo ""
echo "[7/9] Creating Deck boards ..."

DECK_API="${BASE}/index.php/apps/deck/api/v1.0"

# Board definitions: name|color|stack1|stack2|stack3|stack4
BOARDS=(
  "Product Roadmap|317CDB|Backlog|In Progress|Review|Done"
  "Sprint 12|F1DB50|Backlog|In Progress|Review|Done"
  "Sprint 13|F1DB50|Backlog|In Progress|Review|Done"
  "Bug Tracker|E9322D|New|Triaged|In Fix|Resolved"
  "Marketing Plan|F0166D|Ideas|Planned|Executing|Completed"
  "Hiring Pipeline|34A853|Applied|Phone Screen|Interview|Offer"
  "Content Calendar|FF6D00|Draft|Review|Scheduled|Published"
  "Infrastructure|607D8B|Planned|Provisioning|Testing|Live"
  "UX Research|9C27B0|Recruit|Running|Analysis|Reported"
  "Vendor Onboarding|009688|Contacted|Evaluation|Negotiation|Active"
  "Release v1.0|E91E63|Tasks|QA|Staging|Released"
  "Release v1.1|E91E63|Tasks|QA|Staging|Released"
  "Customer Feedback|FF9800|Received|Reviewed|Prioritised|Actioned"
  "Legal Compliance|795548|Identified|In Review|Approved|Filed"
  "Finance Q2|4CAF50|Pending|Processing|Reviewed|Closed"
  "Team Onboarding|2196F3|Pre-join|Week 1|Month 1|Settled"
  "Partner Integrations|00BCD4|Scoping|Development|Testing|Live"
  "Security Audit|F44336|Findings|Assessed|Fixing|Verified"
  "Data Migration|8BC34A|Analysis|Mapping|Migration|Validation"
  "Office Setup|9E9E9E|Needed|Ordered|Received|Done"
)

# Card title templates per board theme
declare -a CARD_THEMES
CARD_THEMES[0]="Define user personas|Map customer journey|Prioritise feature list|Create product vision|Draft release timeline|Analyse competitor features|Define success metrics|Plan beta programme|Write product brief|Scope MVP features|Review user feedback|Update product spec|Define pricing tiers|Plan go-to-market|Create feature matrix|Draft changelog|Update documentation|Plan user migration|Define API roadmap|Create integration plan|Build demo environment|Plan user onboarding|Define SLA targets|Create support playbook|Plan localisation|Define accessibility goals|Create analytics plan|Plan A/B tests|Define data strategy|Build feature flags|Plan deprecation|Create migration guide|Plan scalability|Define monitoring|Create runbook|Plan DR strategy|Define backup policy|Create security plan|Plan compliance|Build audit trail"
CARD_THEMES[1]="Implement file upload API|Fix sidebar navigation|Add drag-drop support|Create settings page|Implement search|Fix pagination bug|Add file preview|Create share dialog|Implement notifications|Fix mobile layout|Add keyboard shortcuts|Create dark mode|Implement breadcrumbs|Fix memory leak|Add progress indicator|Create error boundary|Implement lazy loading|Fix date formatting|Add file type icons|Create empty states|Implement bulk actions|Fix scroll position|Add tooltips|Create onboarding flow|Implement undo/redo|Fix focus management|Add accessibility labels|Create loading skeleton|Implement infinite scroll|Fix z-index issues|Add animation transitions|Create responsive grid|Implement context menu|Fix event bubbling|Add copy to clipboard|Create status indicators|Implement auto-save|Fix race condition|Add retry logic|Create fallback UI"
CARD_THEMES[2]="Plan Sprint 13 scope|Define sprint velocity|Create user stories|Break down epics|Estimate story points|Assign team members|Set sprint goals|Plan capacity|Review backlog|Prioritise bugs|Schedule design review|Plan architecture spike|Define done criteria|Create test plan|Schedule code freeze|Plan deployment|Review tech debt|Schedule pair programming|Plan knowledge sharing|Define review process|Create sprint report|Schedule retrospective|Plan demo|Define acceptance criteria|Create risk register|Plan mitigation|Schedule standup|Define roles|Create timeline|Plan resources|Review dependencies|Schedule sync meeting|Plan handoff|Define milestones|Create burndown chart|Plan buffer time|Review blockers|Schedule check-in|Plan spike|Define constraints"
CARD_THEMES[3]="Fix login redirect loop|Fix file upload timeout|Fix incorrect file size|Fix broken share link|Fix calendar sync error|Fix notification spam|Fix search index stale|Fix password reset flow|Fix avatar upload crash|Fix folder rename bug|Fix duplicate entries|Fix timezone offset|Fix PDF preview blank|Fix email notification|Fix permission denied|Fix sort order wrong|Fix filter not applied|Fix cache invalidation|Fix API rate limit|Fix session timeout|Fix CORS headers|Fix WebSocket disconnect|Fix CSV export format|Fix image rotation|Fix dark mode contrast|Fix keyboard trap|Fix scroll jump|Fix dropdown overflow|Fix date picker range|Fix form validation|Fix mobile tap target|Fix print layout|Fix tooltip position|Fix modal backdrop|Fix animation stutter|Fix lazy load trigger|Fix breadcrumb trail|Fix tag filtering|Fix batch delete|Fix undo operation"
CARD_THEMES[4]="Launch social media campaign|Create brand guidelines|Plan email newsletter|Design landing page|Write blog post series|Create press release|Plan webinar series|Design infographics|Create video content|Plan community event|Write case studies|Create demo videos|Plan influencer outreach|Design email templates|Create ad copy|Plan SEO strategy|Write whitepapers|Create sales collateral|Plan trade show|Design merchandise|Write product copy|Create testimonials|Plan referral programme|Design social assets|Create content calendar|Plan PR strategy|Write thought leadership|Create brand story|Plan partnerships|Design presentations|Write feature announcements|Create comparison pages|Plan product launch|Design banners|Create podcast content|Plan awards submission|Write customer stories|Create ROI calculator|Plan sponsorships|Design swag"
CARD_THEMES[5]="Review Gaurav application|Review Rohan application|Review Priya application|Screen Arjun resume|Screen Neha resume|Schedule Vikram call|Schedule Anjali call|Interview Rahul round 1|Interview Kavita round 1|Evaluate Deepak skills|Evaluate Sneha portfolio|Reference check Amit|Reference check Riya|Prepare offer Suresh|Prepare offer Manisha|Onboard Karan|Onboard Pooja|Train Nikhil|Train Shreya|Review Vivek feedback|Process Aditi application|Schedule Siddharth panel|Evaluate Meera case study|Review Tarun portfolio|Screen Ravi credentials|Schedule Nandini test|Interview Alok coding|Interview Tanvi system design|Check Mohit references|Prepare Preeti offer|Review intern applications|Schedule batch interviews|Create job descriptions|Update hiring criteria|Plan assessment centre|Design coding challenge|Create interview guide|Plan campus recruitment|Review salary benchmarks|Define team structure"
CARD_THEMES[6]="Write React hooks tutorial|Write TypeScript guide|Write Docker deep dive|Write CI/CD best practices|Write testing strategies|Write API design post|Write database scaling|Write security hardening|Write monitoring guide|Write incident response|Draft product update blog|Draft engineering culture|Draft open source story|Draft customer spotlight|Draft year in review|Review React hooks draft|Review TypeScript draft|Review Docker draft|Review CI/CD draft|Review testing draft|Schedule React post|Schedule TypeScript post|Schedule Docker post|Schedule CI/CD post|Schedule testing post|Publish API design post|Publish database post|Publish security post|Publish monitoring post|Publish incident post|Plan Q3 content themes|Brainstorm video topics|Create content templates|Plan guest author posts|Design blog header images|Create social snippets|Plan newsletter content|Write contributor guidelines|Plan content partnerships|Review analytics"
CARD_THEMES[7]="Provision Kubernetes cluster|Set up load balancer|Configure auto-scaling|Deploy monitoring stack|Set up log aggregation|Configure backup system|Provision database replicas|Set up CDN|Configure DNS records|Deploy Redis cluster|Set up SSL certificates|Configure firewall rules|Provision staging env|Set up CI/CD runners|Configure secrets management|Deploy service mesh|Set up container registry|Configure network policies|Provision object storage|Set up disaster recovery|Test failover procedure|Configure rate limiting|Set up health checks|Deploy ingress controller|Configure pod autoscaler|Set up persistent volumes|Deploy cert-manager|Configure resource quotas|Set up node affinity|Deploy metrics server|Test horizontal scaling|Configure pod disruption|Set up network monitoring|Deploy tracing system|Configure alert rules|Set up incident paging|Deploy chaos testing|Configure cost alerts|Set up usage dashboards|Plan capacity review"
CARD_THEMES[8]="Recruit participants batch 1|Recruit participants batch 2|Create screening survey|Design interview guide|Schedule usability sessions|Prepare test scenarios|Set up recording tools|Run usability test 1|Run usability test 2|Run usability test 3|Analyse navigation patterns|Analyse search behaviour|Analyse file management UX|Analyse settings usability|Analyse onboarding flow|Compile findings report 1|Compile findings report 2|Present to product team|Present to engineering|Create recommendation deck|Update persona profiles|Revise journey maps|Identify pain points|Prioritise improvements|Create design recommendations|Validate with stakeholders|Plan follow-up research|Create A/B test plan|Design preference test|Run card sorting exercise|Analyse card sort results|Create affinity diagram|Map information architecture|Test prototype v1|Test prototype v2|Collect NPS scores|Analyse satisfaction data|Create benchmark report|Plan competitive evaluation|Schedule expert review"
CARD_THEMES[9]="Contact AWS India sales|Contact Azure partner team|Contact Google Cloud rep|Contact Datadog sales|Evaluate GitHub Enterprise|Evaluate Figma Enterprise|Evaluate Slack plan|Evaluate Notion workspace|Contact Vercel team|Contact Stripe India|Review Cloudflare proposal|Review Twilio pricing|Review Sentry enterprise|Review Atlassian offer|Contact Elastic sales|Negotiate AWS contract|Negotiate Azure terms|Negotiate GCP pricing|Finalise GitHub agreement|Finalise Figma license|Activate Slack workspace|Activate Notion team|Complete Vercel onboarding|Complete Stripe setup|Set up Cloudflare|Set up Twilio integration|Set up Sentry project|Set up Atlassian tools|Configure Elastic cluster|Process vendor invoices|Review SLA compliance|Update vendor directory|Schedule vendor reviews|Plan contract renewals|Create vendor scorecard|Update procurement process|Review security certifications|Plan vendor consolidation|Create integration roadmap|Document vendor contacts"
CARD_THEMES[10]="Implement user authentication|Build file manager component|Create navigation sidebar|Implement file upload|Build file preview|Create sharing dialog|Implement search functionality|Build settings page|Create user profile|Implement notifications|Test login flow|Test file operations|Test sharing permissions|Test search accuracy|Test settings persistence|Test notification delivery|Test mobile responsive|Test accessibility|Test performance|Test security|Deploy to staging env|Verify staging build|Run smoke tests|Test cross-browser|Deploy to production|Verify production build|Run regression suite|Monitor error rates|Monitor performance|Release announcement|Fix authentication edge case|Fix file preview crash|Fix search index|Fix notification timing|Fix settings save|Fix mobile layout break|Fix accessibility violation|Fix performance regression|Fix security vulnerability|Create release notes"
CARD_THEMES[11]="Implement dashboard redesign|Build analytics component|Create report builder|Implement data export|Build chart library|Create filter system|Implement real-time updates|Build collaboration features|Create comment system|Implement version history|Test dashboard rendering|Test analytics accuracy|Test report generation|Test data export format|Test chart interactions|Test filter combinations|Test real-time sync|Test collaboration|Test comments|Test version rollback|Deploy dashboard staging|Verify analytics staging|Run dashboard smoke tests|Test cross-browser charts|Deploy analytics production|Verify report builder|Run integration tests|Monitor dashboard metrics|Monitor data pipeline|Release v1.1 notes|Fix chart rendering bug|Fix analytics calculation|Fix report formatting|Fix export encoding|Fix filter state|Fix real-time lag|Fix collaboration conflict|Fix comment threading|Fix version diff display|Create upgrade guide"
CARD_THEMES[12]="Process feedback from Infosys|Process feedback from Wipro|Process feedback from TCS|Process feedback from HCL|Process feedback from StartupXYZ|Review NPS responses Q1|Review support tickets batch 1|Review app store reviews|Review social media mentions|Review user survey results|Categorise feature requests|Categorise bug reports|Categorise UX complaints|Categorise performance issues|Categorise security concerns|Prioritise file manager feedback|Prioritise search feedback|Prioritise collaboration feedback|Prioritise mobile feedback|Prioritise performance feedback|Implement quick wins batch 1|Implement quick wins batch 2|Update FAQ based on feedback|Improve error messages|Update onboarding based on feedback|Respond to Infosys|Respond to Wipro|Respond to TCS|Close resolved items Q1|Create feedback summary report|Schedule follow-up calls|Plan user advisory board|Create beta programme|Design feedback widget|Implement in-app survey|Track sentiment trends|Plan customer success calls|Create feature voting system|Review competitor feedback|Compile quarterly report"
CARD_THEMES[13]="Review GDPR data handling|Review data retention policy|Audit third-party integrations|Review cookie compliance|Assess data encryption|Review access control policy|Audit API security|Review logging practices|Assess vendor compliance|Review incident response plan|Draft privacy policy update|Draft terms of service update|Draft data processing agreement|Draft security policy|Draft acceptable use policy|Submit GDPR documentation|Submit security assessment|Submit vendor audit report|Submit penetration test report|Submit compliance checklist|File updated privacy policy|File terms of service|File data processing agreements|File security certifications|File vendor assessments|File audit reports|File compliance certificates|File incident reports|File training records|File policy acknowledgements|Schedule annual review|Plan security training|Create compliance dashboard|Update risk register|Plan external audit|Review insurance coverage|Update business continuity|Review disaster recovery|Plan tabletop exercise|Create compliance calendar"
CARD_THEMES[14]="Process March payroll|Process April payroll|Process contractor payments|Process expense reports batch 1|Process expense reports batch 2|Process vendor invoices batch 1|Process vendor invoices batch 2|Reconcile bank statements|Process tax payments|Process insurance premiums|Review March P&L|Review April budget variance|Review cash flow forecast|Review accounts receivable|Review accounts payable|Prepare tax filing Q1|Prepare GST returns|Prepare TDS returns|Prepare financial statements|Prepare board financial report|Approve March expenses|Approve travel reimbursements|Approve software subscriptions|Approve equipment purchases|Approve contractor rates|Close March books|Close April books|Archive Q1 records|Distribute financial reports|Update budget forecast|Review audit recommendations|Implement audit fixes|Plan Q3 budget|Review investment portfolio|Prepare annual budget draft|Review credit terms|Update payment processes|Plan system upgrades|Review financial controls|Create Q2 summary"
CARD_THEMES[15]="Send welcome email to Harish|Send welcome email to Divya|Set up workstation Harish|Set up workstation Divya|Create accounts Harish|Create accounts Divya|Schedule orientation day 1|Schedule orientation day 2|Assign buddy mentor Harish|Assign buddy mentor Divya|Complete HR paperwork Harish|Complete HR paperwork Divya|Set up development env|Walkthrough codebase|Introduction to team norms|Review code review process|First PR assignment Harish|First PR assignment Divya|Schedule 1:1 with manager|Review learning plan|Complete security training|Complete compliance training|Review benefits enrollment|Set up time tracking|Introduction to product|Walkthrough architecture|Review sprint process|Attend first standup|First sprint participation|30-day feedback session|Update emergency contacts|Review leave policy|Set up VPN access|Complete tool tutorials|Review documentation|Schedule team lunch intro|Assign first project|Review performance criteria|Plan 90-day milestones|Complete onboarding survey"
CARD_THEMES[16]="Scope Stripe integration|Scope Twilio integration|Scope Slack integration|Scope GitHub integration|Scope Jira integration|Develop Stripe connector|Develop Twilio connector|Develop Slack webhook|Develop GitHub sync|Develop Jira bridge|Test Stripe payment flow|Test Twilio notifications|Test Slack message sync|Test GitHub PR sync|Test Jira issue sync|Deploy Stripe integration|Deploy Twilio integration|Deploy Slack integration|Deploy GitHub integration|Deploy Jira integration|Write Stripe docs|Write Twilio docs|Write Slack docs|Write GitHub docs|Write Jira docs|Scope Salesforce integration|Scope HubSpot integration|Scope Linear integration|Scope Notion integration|Scope Google Workspace|Develop Salesforce connector|Develop HubSpot connector|Develop Linear sync|Develop Notion bridge|Develop Google sync|Test Salesforce flow|Test HubSpot flow|Test Linear sync|Test Notion bridge|Test Google Workspace"
CARD_THEMES[17]="Finding: SQL injection in search|Finding: XSS in file preview|Finding: CSRF in settings|Finding: IDOR in sharing|Finding: Insecure session handling|Finding: Weak password policy|Finding: Missing rate limiting|Finding: Exposed debug endpoint|Finding: Outdated dependencies|Finding: Insufficient logging|Assess SQL injection severity|Assess XSS severity|Assess CSRF severity|Assess IDOR severity|Assess session handling risk|Assess password policy risk|Assess rate limiting impact|Assess debug endpoint risk|Assess dependency risk|Assess logging gap impact|Fix SQL injection|Fix XSS vulnerability|Fix CSRF protection|Fix IDOR authorization|Fix session management|Implement password rules|Add rate limiting|Remove debug endpoint|Update dependencies|Enhance audit logging|Verify SQL fix|Verify XSS fix|Verify CSRF fix|Verify IDOR fix|Verify session fix|Verify password enforcement|Verify rate limits|Verify endpoint removal|Verify dependency updates|Verify logging works"
CARD_THEMES[18]="Analyse source schema|Analyse target schema|Map user data fields|Map file metadata|Map calendar data|Map contact data|Map sharing permissions|Map activity logs|Plan batch migration|Plan incremental sync|Migrate user accounts batch 1|Migrate user accounts batch 2|Migrate file data batch 1|Migrate file data batch 2|Migrate calendar events|Migrate contacts|Migrate sharing rules|Migrate activity history|Run delta migration|Handle edge cases|Validate user data integrity|Validate file checksums|Validate calendar events|Validate contact records|Validate sharing permissions|Validate activity logs|Run full system test|Performance benchmark|Create rollback plan|Sign off migration|Validate record counts|Verify search index|Verify notification state|Check file permissions|Verify calendar sync|Verify contact sync|Test sharing roundtrip|Verify audit trail|Create migration report|Archive source system"
CARD_THEMES[19]="Order standing desks x10|Order ergonomic chairs x10|Order monitors x20|Order keyboards x10|Order webcams x10|Set up conference room A|Set up conference room B|Install projector|Set up video conferencing|Order whiteboards x4|Receive desk delivery|Receive chair delivery|Receive monitor delivery|Receive keyboard delivery|Receive webcam delivery|Set up hot desk area|Install cable management|Set up printer station|Arrange plant delivery|Order kitchen supplies|Install desks in office A|Install desks in office B|Set up monitor arms|Configure docking stations|Install webcam mounts|Complete conference room A|Complete conference room B|Test AV equipment|Verify video conferencing|Verify projector setup|Stock kitchen|Arrange cleaning service|Set up mail room|Install security cameras|Configure access cards|Set up guest WiFi|Order office supplies|Install signage|Complete safety check|Create seating plan"

ASSIGNEES=(piyush gaurav rohan priya arjun)
PRIORITIES=("" "low" "medium" "high")

board_idx=0
for board_def in "${BOARDS[@]}"; do
  IFS='|' read -r bname bcolor s1 s2 s3 s4 <<< "$board_def"

  # Create board
  board_json=$($CURL -u "piyush:${PIYUSH_PASS}" \
    -H "Content-Type: application/json" \
    -H "OCS-APIREQUEST: true" \
    -X POST -d "{\"title\":\"${bname}\",\"color\":\"${bcolor}\"}" \
    "${DECK_API}/boards" 2>/dev/null) || true

  board_id=$(echo "$board_json" | grep -o '"id":[0-9]*' | head -1 | grep -o '[0-9]*') || true

  if [ -z "$board_id" ] || [ "$board_id" = "" ]; then
    echo "  WARN: Could not create board '${bname}', skipping."
    board_idx=$((board_idx + 1))
    continue
  fi

  # Create 4 stacks
  stack_ids=()
  for sname in "$s1" "$s2" "$s3" "$s4"; do
    stack_json=$($CURL -u "piyush:${PIYUSH_PASS}" \
      -H "Content-Type: application/json" \
      -H "OCS-APIREQUEST: true" \
      -X POST -d "{\"title\":\"${sname}\",\"order\":${#stack_ids[@]}}" \
      "${DECK_API}/boards/${board_id}/stacks" 2>/dev/null) || true

    sid=$(echo "$stack_json" | grep -o '"id":[0-9]*' | head -1 | grep -o '[0-9]*') || true
    stack_ids+=("$sid")
  done

  # Get card titles for this board
  IFS='|' read -ra CARD_LIST <<< "${CARD_THEMES[$board_idx]}"

  # Create 10 cards per stack (40 total per board)
  card_global=0
  for si in 0 1 2 3; do
    sid="${stack_ids[$si]}"
    if [ -z "$sid" ] || [ "$sid" = "" ]; then continue; fi

    for ci in $(seq 0 9); do
      card_title="${CARD_LIST[$card_global]:-Task $((card_global + 1)) for ${bname}}"
      assignee="${ASSIGNEES[$(( card_global % 5 ))]}"
      # Generate a due date in Apr-May 2026
      day_offset=$(( (card_global * 7 + board_idx * 3) % 55 + 1 ))
      if [ $day_offset -le 30 ]; then
        due_month="04"
        due_day=$(printf '%02d' $day_offset)
      else
        due_month="05"
        due_day=$(printf '%02d' $((day_offset - 30)))
      fi
      due_date="2026-${due_month}-${due_day}T12:00:00+05:30"

      desc="Task: ${card_title}. Assigned to ${assignee}. This task is part of the ${bname} board and needs to be completed by the due date. Please coordinate with the team for any dependencies."

      $CURL -u "piyush:${PIYUSH_PASS}" \
        -H "Content-Type: application/json" \
        -H "OCS-APIREQUEST: true" \
        -X POST -d "{\"title\":\"${card_title}\",\"type\":\"plain\",\"order\":${ci},\"description\":\"${desc}\",\"duedate\":\"${due_date}\"}" \
        "${DECK_API}/boards/${board_id}/stacks/${sid}/cards" > /dev/null 2>&1 || true

      card_global=$((card_global + 1))
    done
  done

  echo "  Board '${bname}' created with 4 stacks and 40 cards."
  board_idx=$((board_idx + 1))
done

echo "  20 Deck boards created."

###############################################################################
# h) TALK / CONVERSATIONS (10 groups + messages)
###############################################################################
echo ""
echo "[8/9] Creating Talk conversations ..."

SPREED_API="${BASE}/ocs/v2.php/apps/spreed/api/v4"

# Helper: create room and get token
create_room() {
  local name="$1"
  local result
  result=$($CURL -u "${ADMIN_USER}:${ADMIN_PASS}" \
    -H "OCS-APIREQUEST: true" -H "Accept-Language: en" \
    -X POST -d "roomType=2&roomName=${name}" \
    "${SPREED_API}/room" 2>/dev/null) || true
  echo "$result" | grep -o '<token>[^<]*</token>' | head -1 | sed 's/<token>//;s/<\/token>//' || echo ""
}

# Helper: add participant
add_participant() {
  local token="$1" user="$2"
  $CURL -u "${ADMIN_USER}:${ADMIN_PASS}" \
    -H "OCS-APIREQUEST: true" -H "Accept-Language: en" \
    -X POST -d "newParticipant=${user}&source=users" \
    "${SPREED_API}/room/${token}/participants" > /dev/null 2>&1 || true
}

# Helper: send message as user
send_message() {
  local user="$1" pass="$2" token="$3" message="$4"
  $CURL -u "${user}:${pass}" \
    -H "OCS-APIREQUEST: true" -H "Accept-Language: en" \
    -X POST -d "message=${message}" \
    "${SPREED_API}/chat/${token}" > /dev/null 2>&1 || true
}

ALL_USERS="piyush gaurav rohan priya arjun neha vikram anjali rahul kavita"

# Room definitions: name|members (space-separated)
ROOMS=(
  "CloudSpace Team|piyush gaurav rohan priya arjun neha vikram anjali rahul kavita"
  "Engineering|piyush gaurav rohan arjun rahul vikram"
  "Design & Product|piyush priya neha anjali"
  "Sprint 12 Standup|piyush gaurav rohan priya arjun neha"
  "Leadership|piyush gaurav neha vikram"
  "QA & Testing|piyush anjali rahul arjun"
  "Marketing|piyush neha priya"
  "DevOps Alerts|piyush gaurav arjun"
  "Customer Feedback|piyush neha kavita"
  "Random / Watercooler|piyush gaurav rohan priya arjun neha vikram anjali rahul kavita"
)

# Messages per room theme
declare -a ROOM_MESSAGES
ROOM_MESSAGES[0]="Good morning team! Hope everyone had a great weekend.|Hey all, standup in 10 minutes|Just pushed the latest changes to the file manager branch|@priya the new designs look amazing, great work!|Quick reminder: sprint planning is tomorrow at 10|Has anyone tested the calendar sync on mobile?|I will be OOO tomorrow afternoon for a dentist appointment|The CI build is green again after Arjun's fix|Can someone review my PR #142? It is the sharing permissions update|Team lunch this Friday at the new South Indian place?|FYI: Nextcloud released version 29 with some nice API improvements|@gaurav can you pair with me on the WebDAV streaming issue?|Just finished the security review, will share findings in the meeting|Great demo today everyone, stakeholders were impressed|Reminder: please update your Deck cards before EOD|The performance benchmarks are looking much better after the caching changes|Who is available for a quick sync at 3pm today?|I have updated the sprint board with the latest status|@neha the user research summary was very insightful, thanks for sharing|Happy Friday everyone! Have a great weekend"
ROOM_MESSAGES[1]="Morning engineers! Let us ship some code today|@gaurav the API spec for batch operations looks solid|Just rebased my branch on main, all tests passing|Anyone else seeing flaky tests in the file upload suite?|I have been profiling the frontend bundle, we can shave off 200KB|The new TypeScript strict mode caught 3 bugs already|@rohan nice refactor on the sidebar component|Deployed the latest to staging, please smoke test when you get a chance|The database migration for contacts is ready for review|We should discuss the caching strategy in the next arch review|@arjun the Kubernetes pod scaling is working perfectly now|Just fixed the race condition in the notification service|Has anyone looked into WebAssembly for the file processing?|Code review reminder: please check the PR queue|The Redis cluster is showing some memory pressure, investigating|@vikram your data pipeline PR is approved, go ahead and merge|Let us aim for zero critical bugs by end of sprint|The GraphQL exploration looks promising for the next API version|@rahul great catch on that accessibility issue|Wrapping up for the day, will continue the migration tomorrow"
ROOM_MESSAGES[2]="Hi team! Let us discuss the new onboarding flow designs|@priya I love the colour palette choices for the dashboard|The user testing results are in, very positive overall|Can we schedule a design review for the mobile layouts?|I have updated the Figma file with the latest component library|@neha the product requirements doc needs a few clarifications|The micro-interactions on the file upload feel really polished|Should we use tabs or a sidebar for the settings page?|@anjali can you test the new designs on different screen sizes?|Just created the design tokens file, frontend can start implementing|The accessibility audit flagged some contrast issues on buttons|@priya fantastic work on the empty state illustrations|Let us plan a design sprint for the notification system|The brand guidelines document is ready for review|I think we should simplify the sharing permissions UI|User feedback says the navigation is much more intuitive now|@neha can we prioritise the search UX improvements?|The icon set is complete, 120 icons in the library|Working on the error state designs, will share tomorrow|Great progress this sprint team!"
ROOM_MESSAGES[3]="Good morning! Quick standup - what is everyone working on today?|Yesterday: completed file sharing API. Today: starting on tests|Blocker: need design specs for the notification panel|Yesterday: fixed 3 bugs in sidebar. Today: breadcrumb component|The sprint burndown is looking healthy, we are on track|@priya when can we expect the settings page mockups?|Yesterday: deployed monitoring stack. Today: alerting rules|I will be focusing on the calendar integration today|Quick update: the file preview feature is 80% complete|@arjun can you check why the staging deploy failed last night?|Yesterday: user interviews. Today: synthesising findings|Reminder: sprint review demo is Thursday at 3pm|The code coverage increased to 78% after yesterday's test push|@gaurav your PR has merge conflicts, can you rebase?|Yesterday: worked on search indexing. Today: query optimisation|All blocked items from yesterday are resolved now|Quick heads up: I will be late to standup tomorrow|The integration tests for sharing are all green now|@neha any updates on the customer feedback analysis?|Good sprint everyone! See you at the retro on Friday"
ROOM_MESSAGES[4]="Team, let us discuss Q2 priorities in today's sync|The board meeting went well, positive feedback on our progress|@gaurav can you prepare the technical roadmap for the investor deck?|We should consider bringing in a technical advisor|The revenue projections look strong for the next quarter|@neha excellent work on the market analysis presentation|Let us plan the team offsite for June|The hiring pipeline needs attention, we are behind on targets|@vikram any updates on the data infrastructure proposal?|I think we should fast-track the enterprise features|The customer NPS score improved by 12 points this quarter|Let us discuss the pricing strategy in our next sync|@gaurav how is the team morale after the last sprint?|We need to finalise the partnership with Infosys by month end|The board wants a security audit before the v1.0 launch|Let us review the OKR progress this Thursday|@neha can you prepare a competitive landscape summary?|The funding round preparation should start next month|Good discussion today, let us follow up on the action items|Team leads, please submit your Q3 budget requests by Friday"
ROOM_MESSAGES[5]="Morning QA team! Any critical bugs from yesterday's testing?|The regression suite passed on staging, 342 tests all green|@anjali found an edge case in the file sharing permissions|I have written 15 new integration tests for the calendar module|The automated visual regression tests caught a layout shift|@rahul can you add test cases for the new search feature?|Performance testing shows the file list loads in under 500ms now|Found a bug: deleting a shared folder does not notify the recipient|@arjun the CI test environment needs more memory, tests are OOMing|The test coverage report is attached to the sprint board|Accessibility testing with screen readers revealed 5 issues|@anjali the test plan for Sprint 12 looks comprehensive|I am setting up Cypress for end-to-end testing this week|The API contract tests are now running on every PR|Found a data loss scenario when concurrent edits happen|@rahul great bug report on the notification issue, very detailed|Load testing results: system handles 1000 concurrent users|The mobile testing matrix needs updating for new devices|@arjun can we add the test environment to the monitoring stack?|All P0 bugs are fixed and verified, we are good for release"
ROOM_MESSAGES[6]="Hi team! The blog post about our tech stack is getting great engagement|@priya the social media graphics for the launch look fantastic|We should plan a webinar for potential enterprise customers|The SEO audit suggests we need more technical content|@neha can you review the product launch messaging?|I have drafted the press release for the v1.0 announcement|The email newsletter signup increased by 30% this month|We should create a comparison page vs Seafile and ownCloud|@priya can you design the landing page for the launch event?|The content calendar for Q2 is ready for review|Analytics show most traffic comes from technical blog posts|@neha the customer case study with Infosys is approved|Let us plan some community events to build awareness|The brand refresh is almost complete, final review tomorrow|I think we should start a monthly engineering newsletter|@priya the new logo variations look professional|We have 5 speaking opportunities at upcoming conferences|The social media engagement has doubled since the redesign|Let us create a YouTube channel for product tutorials|Great work on the marketing front this quarter!"
ROOM_MESSAGES[7]="Alert: CPU usage spiked to 85% on production node 2|@arjun checking the logs now, looks like a runaway query|False alarm, it was the daily backup job running during peak hours|I have added a cron schedule check to avoid backup during peak|The Kubernetes autoscaler kicked in correctly during the spike|@gaurav the database connection pool needs to be increased|Deployed the new monitoring dashboards, looks much better|Alert: SSL certificate for staging expires in 7 days|@arjun I have set up automatic certificate renewal with cert-manager|The Redis memory usage is trending upward, should we add eviction?|Disk usage on the NFS volume is at 72%, ordering more storage|@gaurav the CI/CD pipeline is averaging 4 minutes per build now|The disaster recovery test went smoothly, RTO under 30 minutes|New Grafana dashboard for API latency is live|Alert: 5xx error rate increased to 0.5% after the last deploy|@arjun rolling back the last deployment as a precaution|Rollback complete, error rate back to normal|Root cause identified: a missing null check in the share endpoint|Hotfix deployed, monitoring closely for the next hour|All clear, systems stable. Let us add a regression test for this"
ROOM_MESSAGES[8]="Good morning! Any new customer feedback from last week?|@kavita the support ticket analysis is very helpful|Three customers requested better mobile file management|The NPS survey results show 72 for enterprise accounts|@neha should we prioritise the search improvements based on feedback?|Customer from Wipro loved the new sharing interface|We received a feature request for offline file access|@kavita can you categorise the feedback by user segment?|The in-app feedback widget collected 45 responses this week|Top complaints: slow search and limited file preview formats|@neha I think we should create a public feature request board|Customer interview scheduled with TCS team for Thursday|The onboarding feedback has been consistently positive|@kavita let us set up monthly customer satisfaction reviews|Five customers mentioned they would pay for the premium tier|The support response time improved to under 2 hours average|@neha the competitive analysis shows we are ahead on collaboration|Let us create a customer advisory board for enterprise accounts|The feedback from the beta programme has been invaluable|Great insights this week team, let us prioritise accordingly"
ROOM_MESSAGES[9]="Good morning everyone! Happy Monday|Anyone tried the new coffee shop near the office? The filter coffee is amazing|Random thought: we should have a board game night|@rohan that meme you shared yesterday was hilarious|What is everyone watching these days? Need show recommendations|The office plants are looking sad, whose turn is it to water them?|@priya happy birthday! Hope you have a wonderful day!|Who is up for cricket after work this Thursday?|Just discovered an amazing podcast about software engineering|The vada pav from the new stall downstairs is incredible|@vikram your Spotify playlist is my new coding soundtrack|Anyone interested in a weekend hackathon next month?|The office AC is set too cold again, who has the remote?|@anjali thanks for bringing those homemade samosas yesterday|What is the Wi-Fi password for the guest network again?|Planning a team dinner next Friday, any restaurant suggestions?|@gaurav your new mechanical keyboard sounds amazing|Happy Holi everyone! Do not forget the office celebration tomorrow|The sunset from the terrace yesterday was beautiful|Have a great weekend everyone! See you Monday"

for ri in "${!ROOMS[@]}"; do
  IFS='|' read -r rname rmembers <<< "${ROOMS[$ri]}"
  token=$(create_room "$rname")

  if [ -z "$token" ] || [ "$token" = "" ]; then
    echo "  WARN: Could not create room '${rname}', skipping."
    continue
  fi

  # Add members
  for member in $rmembers; do
    add_participant "$token" "$member"
  done

  # Send messages
  IFS='|' read -ra MSGS <<< "${ROOM_MESSAGES[$ri]}"
  member_array=($rmembers)
  member_count=${#member_array[@]}

  for mi in "${!MSGS[@]}"; do
    sender_idx=$(( mi % member_count ))
    sender="${member_array[$sender_idx]}"
    # Determine password
    if [ "$sender" = "piyush" ]; then
      sender_pass="$PIYUSH_PASS"
    else
      sender_pass="$TEST_PASS"
    fi
    send_message "$sender" "$sender_pass" "$token" "${MSGS[$mi]}"
  done

  echo "  Room '${rname}' created with ${member_count} members and ${#MSGS[@]} messages."
done

echo "  10 Talk conversations created."

###############################################################################
# i) SHARE FILES
###############################################################################
echo ""
echo "[9/9] Sharing files ..."

share_file() {
  local owner="$1" pass="$2" path="$3" share_with="$4" share_type="$5" permissions="$6"
  $CURL -u "${owner}:${pass}" \
    -H "OCS-APIREQUEST: true" -H "Accept-Language: en" \
    -H "Content-Type: application/x-www-form-urlencoded" \
    -X POST \
    -d "path=${path}&shareWith=${share_with}&shareType=${share_type}&permissions=${permissions}" \
    "${BASE}/ocs/v2.php/apps/files_sharing/api/v1/shares" > /dev/null 2>&1 || true
}

# Share Documents/Reports/ files with gaurav and rohan
REPORT_SHARES=("Documents/Reports/Q1_Report_2026.txt" "Documents/Reports/Q2_Report_2026.txt" "Documents/Reports/Annual_Review_2025.txt" "Documents/Reports/Performance_Summary.txt" "Documents/Reports/Market_Analysis.txt")
for f in "${REPORT_SHARES[@]}"; do
  share_file piyush "$PIYUSH_PASS" "$f" "gaurav" 0 17
  share_file piyush "$PIYUSH_PASS" "$f" "rohan" 0 17
done

# Share Projects/CloudSpace/ files with engineering team members
CS_SHARES=("Projects/CloudSpace/architecture.md" "Projects/CloudSpace/api_spec.md" "Projects/CloudSpace/sprint_plan.md" "Projects/CloudSpace/testing_plan.md" "Projects/CloudSpace/deployment_guide.md")
for f in "${CS_SHARES[@]}"; do
  share_file piyush "$PIYUSH_PASS" "$f" "gaurav" 0 17
  share_file piyush "$PIYUSH_PASS" "$f" "rohan" 0 17
  share_file piyush "$PIYUSH_PASS" "$f" "arjun" 0 17
  share_file piyush "$PIYUSH_PASS" "$f" "rahul" 0 17
done

# Share Work/Finance/ files with kavita only
FINANCE_SHARES=("Work/Finance/payroll_mar_2026.txt" "Work/Finance/expense_report_q1.txt" "Work/Finance/budget_2026.txt")
for f in "${FINANCE_SHARES[@]}"; do
  share_file piyush "$PIYUSH_PASS" "$f" "kavita" 0 17
done

echo "  File shares created."

###############################################################################
# DONE
###############################################################################
echo ""
echo "=============================================="
echo "  Seed complete!"
echo "  Users: 10 | Folders: 50 | Files: 100"
echo "  Calendar events: ~80 | Contacts: 100"
echo "  Notes: 50 | Deck boards: 20 (800 cards)"
echo "  Talk rooms: 10 (200 messages) | Shares: 20+"
echo "=============================================="
