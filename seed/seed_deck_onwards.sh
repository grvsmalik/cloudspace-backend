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

  board_id=$(echo "$board_json" | python3 -c "import sys,json; print(json.load(sys.stdin)['id'])" 2>/dev/null) || true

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

    sid=$(echo "$stack_json" | python3 -c "import sys,json; print(json.load(sys.stdin)['id'])" 2>/dev/null) || true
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
    -H "Content-Type: application/json" \
    -X POST -d "{\"roomType\":2,\"roomName\":\"${name}\"}" \
    "${SPREED_API}/room" 2>/dev/null) || true
  echo "$result" | python3 -c "import sys,json; print(json.load(sys.stdin)['ocs']['data']['token'])" 2>/dev/null || echo ""
}

# Helper: add participant
add_participant() {
  local token="$1" user="$2"
  $CURL -u "${ADMIN_USER}:${ADMIN_PASS}" \
    -H "OCS-APIREQUEST: true" -H "Accept-Language: en" \
    -H "Content-Type: application/json" \
    -X POST -d "{\"newParticipant\":\"${user}\",\"source\":\"users\"}" \
    "${SPREED_API}/room/${token}/participants" > /dev/null 2>&1 || true
}

# Helper: send message as user
send_message() {
  local user="$1" pass="$2" token="$3" message="$4"
  $CURL -u "${user}:${pass}" \
    -H "OCS-APIREQUEST: true" -H "Accept-Language: en" \
    -H "Content-Type: application/json" \
    -X POST -d "{\"message\":\"${message}\"}" \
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
