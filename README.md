# CloudSpace Backend

This repository contains the Nextcloud Docker deployment and seed data for the CloudSpace frontend project at [https://github.com/DExPioson/NextCloud-Frontend](https://github.com/DExPioson/NextCloud-Frontend). It provisions a local Nextcloud 28 instance backed by PostgreSQL, then populates it with 10 users, 100 files, 800 Deck cards, 200 Talk messages, and other realistic test data that the frontend consumes via Nextcloud's OCS, WebDAV, CalDAV, CardDAV, Deck, and Spreed APIs.

---

## What's Inside

```
.
├── docker-compose.yml      # Nextcloud 28 + PostgreSQL 15, exposed on port 8080
├── .env                    # Environment variables consumed by seed scripts
├── wait-for-nc.sh          # Polls http://localhost:8080/status.php until NC is ready
├── seed/
│   ├── seed.sh             # Master seed script (~1800 lines) — creates all data
│   └── seed_deck_fix.sh    # Extracted Deck + Talk + Shares section with fixes applied
├── server/                 # Standalone Express server (alternative to frontend proxy)
│   └── index.ts            # POST /api/auth/login — authenticates against NC OCS
└── README.md               # This file
```

| File | Purpose |
|------|---------|
| `docker-compose.yml` | Runs `nextcloud:28` and `postgres:15`. Nextcloud is exposed on port 8080 (HTTP). |
| `.env` | Stores `NC_ADMIN_USER`, `NC_ADMIN_PASSWORD`, `NC_BASE_URL`, and `TRUSTED_PROXIES`. Used by seed scripts only. |
| `wait-for-nc.sh` | Bash script that polls `/status.php` every 10 seconds (up to 60 attempts) and exits 0 when Nextcloud returns HTTP 200. |
| `seed/seed.sh` | Master seed script. Creates users, folders, files, calendar events, contacts, notes, Deck boards, Talk rooms, and file shares via curl against the Nextcloud APIs. |
| `seed/seed_deck_fix.sh` | Standalone extract of the Deck boards, Talk conversations, and file shares sections. Includes all fixes (grep-based JSON/XML parsing, form-encoded Talk POST bodies). Useful for re-running just the Deck/Talk portion after a reset. |

---

## Prerequisites

- **Docker Desktop** with WSL2 backend (Windows) or **Docker Engine** (Linux/Mac)
- **Git Bash** (Windows) — the seed script requires `bash`, `curl`, `grep`, `sed`, and `awk`
  - **DO NOT** use PowerShell or a minimal WSL distro — both lack required tools
- **Ports free:**
  - `8080` — Nextcloud HTTP
  - `80` — Nextcloud internal redirect
- **Port 443 note:** Docker Desktop on Windows may claim port 443 for itself. If you see a port conflict, remove any `443:443` mapping from `docker-compose.yml`.

---

## First-Time Setup

Follow every step in order. Each command is copy-pasteable.

### Step 1 — Start containers

```bash
docker compose up -d
```

This pulls `nextcloud:28` and `postgres:15` images on first run (~500 MB total), then starts both containers.

### Step 2 — Wait for Nextcloud to be ready

```bash
bash wait-for-nc.sh
```

Or poll manually:

```bash
curl -s http://localhost:8080/status.php
```

Wait until the response contains `"installed":true`. This typically takes 60-90 seconds on first boot while Nextcloud runs its database migrations.

### Step 3 — Install required apps

The base `nextcloud:28` image does **NOT** include Deck, Talk, or Notes. Install them manually:

```bash
docker exec -u www-data cloudspace-backend-nextcloud-1 php occ app:install deck
docker exec -u www-data cloudspace-backend-nextcloud-1 php occ app:install spreed
docker exec -u www-data cloudspace-backend-nextcloud-1 php occ app:install notes
```

Each command takes ~30 seconds. Verify all three are installed:

```bash
docker exec -u www-data cloudspace-backend-nextcloud-1 php occ app:list | grep -E "deck|spreed|notes"
```

Expected output:

```
  - deck: 1.x.x
  - notes: 4.x.x
  - spreed: 17.x.x
```

### Step 4 — Create test users

The default password policy rejects simple passwords like `test123`. Disable it first:

```bash
docker exec -u www-data cloudspace-backend-nextcloud-1 php occ app:disable password_policy
```

Create the primary user via OCS API (must use OCS, not `occ`, because `occ user:add` does not set the email field):

```bash
curl -s -u "admin:CloudSpace2026!" \
  -H "OCS-APIREQUEST: true" -X POST \
  "http://localhost:8080/ocs/v1.php/cloud/users" \
  -d "userid=piyush&password=cloudspace123&displayName=Piyush+Sharma&email=piyush@cloudspace.home"
```

Create the remaining 9 users via `occ`:

```bash
docker exec -e OC_PASS=test123 -u www-data cloudspace-backend-nextcloud-1 php occ user:add --password-from-env --display-name="Gaurav Tiwari" gaurav
docker exec -e OC_PASS=test123 -u www-data cloudspace-backend-nextcloud-1 php occ user:add --password-from-env --display-name="Rohan Mehta" rohan
docker exec -e OC_PASS=test123 -u www-data cloudspace-backend-nextcloud-1 php occ user:add --password-from-env --display-name="Priya Kapoor" priya
docker exec -e OC_PASS=test123 -u www-data cloudspace-backend-nextcloud-1 php occ user:add --password-from-env --display-name="Arjun Singh" arjun
docker exec -e OC_PASS=test123 -u www-data cloudspace-backend-nextcloud-1 php occ user:add --password-from-env --display-name="Neha Gupta" neha
docker exec -e OC_PASS=test123 -u www-data cloudspace-backend-nextcloud-1 php occ user:add --password-from-env --display-name="Vikram Nair" vikram
docker exec -e OC_PASS=test123 -u www-data cloudspace-backend-nextcloud-1 php occ user:add --password-from-env --display-name="Anjali Sharma" anjali
docker exec -e OC_PASS=test123 -u www-data cloudspace-backend-nextcloud-1 php occ user:add --password-from-env --display-name="Rahul Verma" rahul
docker exec -e OC_PASS=test123 -u www-data cloudspace-backend-nextcloud-1 php occ user:add --password-from-env --display-name="Kavita Patel" kavita
```

Re-enable the password policy:

```bash
docker exec -u www-data cloudspace-backend-nextcloud-1 php occ app:enable password_policy
```

Verify all 10 users exist:

```bash
docker exec -u www-data cloudspace-backend-nextcloud-1 php occ user:list
```

Expected output:

```
  - admin: admin
  - anjali: Anjali Sharma
  - arjun: Arjun Singh
  - gaurav: Gaurav Tiwari
  - kavita: Kavita Patel
  - neha: Neha Gupta
  - piyush: Piyush Sharma
  - priya: Priya Kapoor
  - rahul: Rahul Verma
  - rohan: Rohan Mehta
  - vikram: Vikram Nair
```

### Step 5 — First browser login

**CRITICAL:** Open [http://localhost:8080](http://localhost:8080) in your browser and log in once as **piyush** (password: `cloudspace123`). This initialises piyush's home directory and app data. Without this step, the Deck and Talk APIs will reject requests from piyush with 401/403 errors.

You can log out immediately after — the initialisation only needs to happen once.

### Step 6 — Run the seed script

Must be run from **Git Bash** (not PowerShell, not WSL):

```bash
cd /path/to/cloudspace-backend
bash seed/seed.sh 2>&1 | tee seed/seed.log
```

The script takes 5-10 minutes. It prints progress for each of its 9 sections. Watch for errors:

```bash
grep -E "WARN|ERROR|HTTP [^2]" seed/seed.log | grep -v "409"
```

(HTTP 409 means "already exists" and is expected on re-runs.)

Expected final output:

```
==============================================
  Seed complete!
  Users: 10 | Folders: 50 | Files: 100
  Calendar events: ~80 | Contacts: 100
  Notes: 50 | Deck boards: 20 (800 cards)
  Talk rooms: 10 (200 messages) | Shares: 20+
==============================================
```

### Step 7 — Configure STUN for Talk

```bash
docker exec -u www-data cloudspace-backend-nextcloud-1 \
  php occ config:app:set spreed stun_servers \
  --value='[{"schemes":"stun:","server":"stun.nextcloud.com:443"}]'
```

This configures the STUN server for Talk's WebRTC signalling. Chat messaging works without it, but this silences console warnings in the frontend.

---

## Credentials Reference

| Account | Username | Password | Email |
|---------|----------|----------|-------|
| NC Admin | `admin` | `CloudSpace2026!` | -- |
| Primary user | `piyush` | `cloudspace123` | `piyush@cloudspace.home` |
| Test user | `gaurav` | `test123` | `gaurav@cloudspace.home` |
| Test user | `rohan` | `test123` | `rohan@cloudspace.home` |
| Test user | `priya` | `test123` | `priya@cloudspace.home` |
| Test user | `arjun` | `test123` | `arjun@cloudspace.home` |
| Test user | `neha` | `test123` | `neha@cloudspace.home` |
| Test user | `vikram` | `test123` | `vikram@cloudspace.home` |
| Test user | `anjali` | `test123` | `anjali@cloudspace.home` |
| Test user | `rahul` | `test123` | `rahul@cloudspace.home` |
| Test user | `kavita` | `test123` | `kavita@cloudspace.home` |

---

## Seed Data Reference

| Section | What | Count | API Used |
|---------|------|-------|----------|
| Users | Nextcloud accounts | 10 | OCS Provisioning |
| Folders | WebDAV directories | 50 (10 top-level + 40 sub-folders) | WebDAV MKCOL |
| Files | Text files with realistic content | 100 | WebDAV PUT |
| Calendar | Events across work + personal calendars | ~80 | CalDAV PUT |
| Contacts | vCard 3.0 contacts (colleagues, clients, vendors, friends, family) | 100 | CardDAV PUT |
| Notes | Markdown notes with categories | 50 (10 pinned as favourites) | Notes REST API |
| Deck | Boards with stacks and cards | 20 boards, 80 stacks, 800 cards | Deck REST API |
| Talk | Group conversations with messages | 10 rooms, 200 messages | Spreed/Talk OCS API |
| Shares | File shares between users | 20+ | OCS Sharing API |

### Folder structure created for piyush

The seed script creates the following directory tree under piyush's Nextcloud home:

```
piyush/
├── Documents/
│   ├── Reports/          # 10 report files (Q1, Q2, Annual, Performance, etc.)
│   ├── Contracts/        # 5 contract files
│   ├── Invoices/         # 10 invoice files
│   └── Proposals/        # 5 proposal files
├── Projects/
│   ├── CloudSpace/       # 10 project files (architecture, API spec, sprint plan, etc.)
│   ├── MobileApp/        # 5 mobile project files
│   └── DataPipeline/     # 5 data pipeline files
├── Work/
│   ├── Finance/          # 5 finance files (payroll, budget, expenses)
│   ├── HR/               # 5 HR files (policies, handbook, org chart)
│   └── Legal/            # 5 legal files (NDA templates, compliance)
├── Personal/
│   ├── Notes/            # 5 personal note files
│   ├── Photos/           # 5 placeholder photo descriptions
│   └── Travel/           # 5 travel planning files
├── Archive/
│   ├── 2024/             # 5 archived files from 2024
│   └── 2025/             # 5 archived files from 2025
└── Shared/
    ├── TeamDocs/         # 5 shared team documents
    └── Templates/        # 5 document templates
```

### Deck board themes

Each of the 20 boards has a unique theme with 4 stacks and 40 cards:

| # | Board Name | Stacks | Card examples |
|---|-----------|--------|---------------|
| 1 | Product Roadmap | Backlog / In Progress / Review / Done | Define user personas, Map customer journey |
| 2 | Sprint 12 | Backlog / In Progress / Review / Done | Implement file upload API, Fix sidebar navigation |
| 3 | Sprint 13 | Backlog / In Progress / Review / Done | Plan Sprint 13 scope, Create user stories |
| 4 | Bug Tracker | New / Triaged / In Fix / Resolved | Fix login redirect loop, Fix file upload timeout |
| 5 | Marketing Plan | Ideas / Planned / Executing / Completed | Launch social media campaign, Create brand guidelines |
| 6-20 | Hiring, Content, Infra, UX Research, etc. | (4 stacks each) | (40 themed cards each) |

### Talk room structure

| Room | Members | Messages |
|------|---------|----------|
| CloudSpace Team | All 10 users | 20 |
| Engineering | piyush, gaurav, rohan, arjun, rahul, vikram | 20 |
| Design & Product | piyush, priya, neha, anjali | 20 |
| Sprint 12 Standup | piyush, gaurav, rohan, priya, arjun, neha | 20 |
| Leadership | piyush, gaurav, neha, vikram | 20 |
| QA & Testing | piyush, anjali, rahul, arjun | 20 |
| Marketing | piyush, neha, priya | 20 |
| DevOps Alerts | piyush, gaurav, arjun | 20 |
| Customer Feedback | piyush, neha, kavita | 20 |
| Random / Watercooler | All 10 users | 20 |

---

## Connecting the Frontend

The [CloudSpace frontend](https://github.com/DExPioson/NextCloud-Frontend) connects to this Nextcloud instance via a server-side proxy. The frontend's `.env` file must point to the correct Nextcloud URL:

```env
# cloudspace-frontend/.env
NC_BASE_URL=http://localhost:8080
NODE_TLS_REJECT_UNAUTHORIZED=0
SESSION_SECRET=cloudspace-dev-secret-change-in-prod
PORT=5000
```

The frontend login sends `{ email: "piyush@cloudspace.home", password: "cloudspace123" }`. The server extracts the userid (`piyush`) from the email and authenticates against Nextcloud's OCS API using Basic Auth.

To start the frontend (from the frontend repo):

```bash
# Terminal 1 — Vite dev server (port 5173)
npm run dev

# Terminal 2 — API proxy server (port 5000)
npm run dev:server
```

---

## Daily Startup

After the initial setup and seeding are done, use this sequence each day:

1. Start Docker Desktop and wait for "Engine running"
2. Start the containers:
   ```bash
   docker compose up -d
   ```
3. Wait ~60 seconds for Nextcloud to initialise
4. Verify Nextcloud is ready:
   ```bash
   curl -s http://localhost:8080/status.php
   ```
   Confirm the response contains `"installed":true`.
5. Start the cloudspace-frontend servers (see the [frontend README](https://github.com/DExPioson/NextCloud-Frontend))

---

## Resetting to Clean State

**WARNING:** This deletes ALL data including seed data. You will need to repeat Steps 2-7 from First-Time Setup.

```bash
docker compose down -v
docker compose up -d
```

Then follow Steps 2 through 7 again.

### Partial reset (re-seed only)

If you want to re-run just the seed script without destroying the containers:

```bash
# Delete piyush's files (optional — seed script handles 409s for existing files)
docker exec -u www-data cloudspace-backend-nextcloud-1 php occ user:delete piyush

# Re-create piyush via OCS
curl -s -u "admin:CloudSpace2026!" \
  -H "OCS-APIREQUEST: true" -X POST \
  "http://localhost:8080/ocs/v1.php/cloud/users" \
  -d "userid=piyush&password=cloudspace123&displayName=Piyush+Sharma&email=piyush@cloudspace.home"

# Log in as piyush in the browser once, then re-run seed
bash seed/seed.sh 2>&1 | tee seed/seed.log
```

---

## Useful Commands

```bash
# Check Nextcloud status
curl -s http://localhost:8080/status.php | grep -o '"installed":[a-z]*'

# List installed apps
docker exec -u www-data cloudspace-backend-nextcloud-1 php occ app:list

# List all users
docker exec -u www-data cloudspace-backend-nextcloud-1 php occ user:list

# Check container health
docker compose ps

# View Nextcloud logs
docker compose logs nextcloud --tail 50

# Enter the Nextcloud container
docker exec -it -u www-data cloudspace-backend-nextcloud-1 bash

# Run only the Deck/Talk section of seeding
bash seed/seed_deck_fix.sh 2>&1 | tee seed/deck.log

# Test OCS authentication for a user
curl -s -u "piyush:cloudspace123" \
  -H "OCS-APIREQUEST: true" \
  "http://localhost:8080/ocs/v1.php/cloud/users/piyush"
```

---

## Troubleshooting

| Symptom | Cause | Fix |
|---------|-------|-----|
| Port 443 conflict on Windows | Docker Desktop owns port 443 | Remove `443:443` from `docker-compose.yml` ports |
| `bash: not found` in WSL | Minimal WSL distro without coreutils | Use Git Bash instead |
| `curl: not found` in WSL | Minimal WSL distro without curl | Use Git Bash instead |
| Deck boards all WARN/skip | `python3` not available in Git Bash | Already fixed in `seed.sh` — uses `grep -o` for JSON parsing |
| Talk rooms all WARN/skip | `Content-Type: application/json` on form POST | Already fixed in `seed.sh` — Talk needs form-encoded POST, not JSON |
| Talk token extraction fails | Talk API returns XML, not JSON | Already fixed in `seed.sh` — uses `grep -o` XML pattern |
| `user not found` for piyush | OCS user creation ran before NC was ready | Re-run the curl OCS create user command from Step 4 manually |
| Deck/Talk API returns 401 for piyush | piyush never did a browser login | Open http://localhost:8080, log in as piyush once (Step 5) |
| Password policy rejects `test123` | NC default policy requires 10+ chars | Disable policy before creating users, re-enable after (Step 4) |
| "There can only be one Talk backend" | `spreed` installed twice or corrupted | `occ app:disable spreed && occ app:remove spreed && occ app:install spreed` |
| Notes API returns `[]` | Notes app not installed | `docker exec -u www-data cloudspace-backend-nextcloud-1 php occ app:install notes` |
| `seed.sh` line N: syntax error | Array missing closing `)` | Already fixed — all arrays now have proper closing parentheses |
| `json_escape` fails silently | `python3` not in PATH | Falls back to `sed`-based escaping automatically — no action needed |

---

## Known Limitations

- **Talk WebRTC (video/audio calls) won't work on localhost.** There is no real IP for ICE/TURN candidates. HTTP-based chat messaging works fine.
- **Mail seeding is not included.** Nextcloud Mail requires a real IMAP/SMTP server. The frontend Mail screen uses graceful degradation and returns `[]` from the adapter.
- **seed.sh requires Git Bash on Windows.** A future improvement would be to rewrite it as a Node.js script for cross-platform support.
- **The `nextcloud:28` image version is pinned to the latest 28.x tag.** For production use, pin to a specific image digest.
- **No HTTPS on port 8080.** The Docker setup exposes plain HTTP only. The frontend's `nc-adapter.ts` connects via `https://localhost` (port 443) when Nextcloud's built-in TLS is active, or `http://localhost:8080` for plain HTTP. Check your frontend `.env` to match your setup.
- **Seed script is idempotent for creation** (HTTP 409 = already exists is treated as success), but re-running will create duplicate Deck boards and Talk rooms since those APIs don't enforce unique names.
