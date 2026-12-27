# RelayOps

From scattered reports to coordinated real-world action.

RelayOps is an operations coordination app built with **Flutter** and **Serverpod** only. Someone reports a problem, the server sorts it, picks the best responder, and the work is tracked until an admin verifies the photo proof. Every team lives in its own isolated workspace with three roles: Admin, Responder and Reporter.

[![RelayOps demo: a leaking pipe is reported, assigned, fixed and verified](docs/demo-preview.gif)](https://drive.google.com/file/d/1mWKqOT4w41HoE5e3nSXwTSCbFecx0_Al/view?usp=sharing)

**[▶ Watch the full demo video](https://drive.google.com/file/d/1mWKqOT4w41HoE5e3nSXwTSCbFecx0_Al/view?usp=sharing)** (4 minutes, with voice and captions)

- Live server: https://relayops.api.serverpod.space/ (Serverpod Cloud, project `relayops`)
- Web app: https://relayops.serverpod.space/ (the same Serverpod server serves the Flutter web build)
- API documentation: https://relayops.serverpod.space/docs (every method, with a demo sign-in to try it; [openapi.json](https://relayops.serverpod.space/docs/openapi.json) opens in Swagger or Postman)
- Full specification: [PROMPT.md](PROMPT.md) · Progress checklist: [workflow.md](workflow.md)

## Try it in 10 seconds

On the home page, tap one of the three **Try it now** buttons. No sign-up and no email code needed.

| Role      | Button                         | Email                        | What to look at                                                                                  |
| --------- | ------------------------------ | ---------------------------- | ------------------------------------------------------------------------------------------------ |
| Admin     | Admin: Priya, runs the team    | `demo-admin@example.com`     | Live counters, the overdue report, the bell, assign and reassign, verify or reopen, team, analytics |
| Responder | Responder: Ravi, fixes issues  | `demo-responder@example.com` | Two open tasks: start one, add a proof photo, resolve the other                                  |
| Reporter  | Reporter: Anita, reports issues | `demo-reporter@example.com`  | Her own reports, and **Report an issue** with a photo                                            |

Password for all three: `Demo-RelayOps-2026!`

The demo workspace, **Greenfield Campus**, has 13 people and 24 reports across 12 days: verified, resolved, in progress, accepted, two waiting for manual assignment, one cancelled and one merged duplicate. It is created by the server on its first start (see [Demo data](#demo-data)).

Good flow to show: sign in as Reporter on one device and Admin on another, send a report, and watch it arrive, get sorted, and get assigned live.

## What it does

1. **Report** a problem with text, a zone and up to 3 photos.
2. **Triage** on the server: category, priority, required skills and a summary, by keyword rules (no AI service involved). Life-safety words raise the priority.
3. **Merge duplicates**: a second report in the same zone and category that uses similar words (or needs the same skills) is linked to the first instead of creating a second job.
4. **Assign** the best available responder by skill match, zone, current load and availability. The score reason is shown on the incident.
5. **Escalate**: if nobody accepts within 3 minutes, the task goes back to the queue and the assignment runs again; if no responder is available, the report is flagged for manual assignment.
6. **Resolve** with a proof photo and a note, then the admin **verifies** or sends it back. Admins can also **reopen** a verified or cancelled report.
7. **Watch the time**: each priority has a target time (critical 1 hour, high 4, medium 24, low 72). Cards show the time left or how late a report is, the dashboard counts and filters the overdue ones, and the server tells the admins and the assignee once when a report passes its target.
8. **Notify**: a bell with a live unread count. Responders hear about new tasks, reporters (also those whose report was merged) about each step, admins about critical, overdue and finished work. Nobody is told about what they did themselves.
9. **"Me too"**: choosing a zone for a new report shows the open problems there. One tap joins one instead of reporting it again. Every third person raises the priority a step (never to critical), and everyone who joined hears when it is fixed. They see the title and progress, not the text, photos or people.
10. **Rate the work**: once a report is verified, its reporter gives it 1 to 5 stars. The average is on the Analytics tab.
11. **Spot repeats**: when the same kind of problem is reported a third time in one zone within 30 days, the admins are told to look for the cause. Analytics lists these.
12. **Follow live**: counters, lists and the timeline update over a WebSocket stream, limited by role.

Also: search and sort, comments in the timeline, analytics for admins, a **kanban board** for admins (switch with List / Board on the dashboard), an offline banner, a wide layout with a side rail for tablets and the web.

## Architecture

```mermaid
flowchart LR
  subgraph Client["Flutter app (Android, web)"]
    UI["Screens and widgets"]
    RP["Riverpod providers and cache"]
    GC["Generated Serverpod client"]
    UI --> RP --> GC
  end

  subgraph Server["Serverpod server (one process)"]
    EP["Endpoints<br/>workspace, incident, task, admin,<br/>member, upload, auth check"]
    WS["watchWorkspace stream"]
    SV["Services<br/>triage, duplicates, assignment,<br/>state machine, escalation"]
    BUS["Event bus<br/>session.messages"]
    SCH["Scheduler and sweeper"]
    WEB["Web server<br/>Flutter web build, gzip"]
    EP --> SV
    SV --> BUS --> WS
    SCH --> SV
  end

  DB[("PostgreSQL")]
  ST[("Private file storage<br/>photos")]

  GC -- "typed RPC over HTTPS" --> EP
  GC -- "WebSocket stream" --> WS
  SV --> DB
  EP --> ST
  Client -. "web build is served by" .-> WEB
```

### How one report travels

```mermaid
sequenceDiagram
  participant R as Reporter app
  participant S as Server
  participant A as Admin app
  participant W as Responder app
  R->>S: createIncident (text, zone, photos)
  S->>S: triage rules, duplicate check
  S->>S: assign best responder (3 min accept deadline)
  S-->>A: stream event: incident_created, assigned
  S-->>W: stream event: task_assigned
  W->>S: accept, start, resolve (proof photo, note)
  S-->>A: stream event: resolved
  A->>S: verify (or reopen with a reason)
  S-->>R: stream event: verified
```

Every status change goes through one state machine (`incident_state_machine.dart`) and writes a timeline event.

## Serverpod feature map

| Serverpod feature                             | Where it is used                                                                                              |
| --------------------------------------------- | ------------------------------------------------------------------------------------------------------------- |
| Endpoints and generated typed client          | 9 endpoints in `relayops_server/lib/src/endpoints/`; the app never builds a URL or parses JSON                 |
| Models (`.spy.yaml`) and the ORM              | 37 models; tables for workspaces, members, incidents, tasks, timeline events, notices and categories           |
| Migrations                                    | `relayops_server/migrations/`, applied at start with `--apply-migrations`                                      |
| Built-in authentication (email)               | Sign-up with a code, sign-in, session persistence; the demo accounts are created through the same service      |
| `requireLogin` and per-endpoint guards        | `WorkspaceGuard` checks membership and role before any data is read; stranger access returns "not found"      |
| Streaming endpoints and `session.messages`    | `watchWorkspace` pushes the changed report itself by workspace channel, filtered by role                       |
| Database transactions                         | Assignment, duplicate merging and demo seeding run in transactions, so simultaneous requests stay consistent   |
| Private cloud storage                         | Incident and proof photos: uploaded to storage directly and downloaded from it through 5-minute links, given only to people who can see the incident |
| Future calls                                  | Accept-deadline escalation, where the plan allows them; timers in the server where it does not                |
| Web server and middleware                     | Serves the Flutter web build with a gzip middleware (3.7 MB to 1.1 MB)                                         |
| Serverpod Cloud (`scloud`)                    | Deployment, logs, variables                                                                                    |
| Server cache (`session.caches.local`)         | Member rows (15 s) and workspace rules (10 min), cleared on every instance when they change                     |
| Testing tools (`withServerpod`)               | 110 tests, most of them against a real database, plus an opt-in load test, a Redis test and a two-server check     |

## Performance choices

The main priority of the project is performance and smoothness, using only Flutter and Serverpod.

- **Few database statements per call** (measured, see below): the dashboard is one SQL query, analytics is one SQL query, the first screen of a workspace is one request, and lists use keyset paging (`beforeId`), not offsets; search is a single escaped `ilike`.
- **Server cache**: who the caller is (their member row) and the workspace rules (categories, zones, skills) are cached in the server, and cleared on every change that affects them, so a demoted admin is refused on the next call.
- **Report creation does one transaction**: triage runs first and the report is saved already sorted, with a lock per zone and category instead of a lock on the whole zone; assignment locks only the candidate responders it can use right now (`FOR UPDATE SKIP LOCKED`).
- **Realtime without polling or reload storms**: one stream per open workspace. An event carries the changed report, so every open list and board column updates without a request, however many admins are watching. Counters are read again at most every 4 seconds. After a disconnect the app reads everything again, at a slightly random moment, so a server restart is not followed by all clients at once.
- **Notifications cost one statement**: a single `INSERT ... SELECT` finds the readers and saves their notices in the transaction of the change itself, so there is never one without the other. They travel inside the live event, and the first unread count comes with the workspace, so the bell sends no requests of its own.
- **One timer for all countdowns**: the time left on every card on screen ticks from one shared timer that stops when no card shows it.
- **App**: cached providers, skeleton loaders, `const` widgets, sliver lists, a hand-painted analytics chart (no chart package), Latin-only Inter fonts (1.3 MB to 175 KB), page transitions kept short.
- **First load through the CDN**: Serverpod Cloud's proxy unpacks gzip and does not pack WebAssembly again, so the app file arrived at 3.4 MB. It is now sent as deflate (1.26 MB) and the CDN keeps it, and keeps the page too, so a sleeping server no longer delays the splash. An unused font is no longer downloaded. Measured in Chrome from India on the live site: first visit 3.2 to 1.3 s (median of 4 and 6), next visits 1.8 to 0.3 s.
- **Web**: WebAssembly build, gzip on the server, inline splash screen. Local Lighthouse (mobile): performance 96, accessibility 100, SEO 100, best practices 81. The best-practices warning comes from Flutter's own `Intl.v8BreakIterator` use and is not in this code.

### Load test

`relayops_server/test/load/load_test.dart` measures each call on its own (with the number of database statements it sends, counted from `pg_stat_statements`), then files reports from many reporters at the same moment and reads the lists and the dashboard from everyone. It checks that no report is lost and every responder's task counter matches the tasks they hold. It calls the endpoint methods directly against the test database, so it covers server logic and PostgreSQL but not the network.

```sh
cd relayops_server
docker compose up -d
RELAYOPS_LOAD=1 dart test test/load --concurrency=1      # LOAD_REPORTERS / LOAD_RESPONDERS change the size
```

Results on a development laptop (saved in `test/load/last_run.txt`). **Database statements per call, one call at a time:**

| Call                          | Before | After |
| ----------------------------- | -----: | ----: |
| createIncident                |     30 |    21 |
| listIncidents                 |      2 |     1 |
| dashboardSummary              |      6 |     1 |
| getIncident                   |      5 |     4 |
| acceptTask                    |     12 |     9 |
| myTasks                       |      3 |     3 |

**200 reporters, 30 responders, 200 simultaneous reports** (20 originals, 180 merged as duplicates; the same outcome before and after):

| Call                            | Before p50 (ms) | After p50 (ms) | After p95 (ms) |
| ------------------------------- | --------------: | -------------: | -------------: |
| createIncident (all at once)    |            1080 |            467 |            682 |
| listIncidents (reporter)        |             144 |             41 |             51 |
| listIncidents (admin, search)   |             177 |             69 |             84 |
| dashboardSummary                |             261 |             97 |            106 |
| getIncident                     |             316 |            176 |            197 |

All 200 reports were triaged, de-duplicated and assigned in 0.72 seconds (1.15 s before), and the counts stayed consistent. These requests all start at the same moment, so each time includes waiting in the database connection queue; one request on its own takes 1 to 16 ms. Runs vary by about 10 to 15 percent. `getIncident` still sends 4 statements, so it gained little under load.

The burst table was measured on 24 December. After notifications and target times were added (26 December, one more statement per change), four runs saved all 200 reports in 0.88 to 1.0 seconds. The laptop was slower that day: calls that had not changed took about 40 percent longer too.

On Serverpod Cloud the time a user feels is mostly the network. The project runs in Frankfurt, the only region offered. From India the edge is 31 ms away, but every request, and even a ping on an open WebSocket, takes about 400 ms to come back, and roughly 1 in 10 to 1 in 4 takes about 1.5 s. Our handlers take 1 to 14 ms of that. A WebSocket does not beat it. The app works around it instead:

- **Instant taps**: buttons change the screen at once and save in the background.
- **Instant screens**: opening a report shows what the list already had, and the details of the first reports on a list are loaded a moment after the list shows.
- **One request to open a workspace** instead of two after another.
- **Browser permission checks are remembered** for two hours (`browser_permission.dart`). The web app and the API have different addresses, so a browser asks before calling each method, which costs a full round trip.
- **Slow reads are tried twice** in the phone app (`HedgedClient`): a read still waiting after 550 ms is sent again and the first answer wins. Measured on the live server over 120 reads: mean 492 to 461 ms, 90th percentile 483 to 466 ms; of 8 retried reads, 4 finished in 0.6 to 1.05 s instead of about 1.5 s and 4 were still slow, because a slow spell often hits both tries. Only reads are repeated.

## Test

```sh
cd relayops_server
docker compose up -d
dart test
```

Two real servers acting as one (needs Redis; uses a throwaway database):

```sh
cd relayops_server && docker compose --profile cluster up -d
cd ../relayops_flutter && dart run tool/cluster_check.dart    # --no-redis shows what breaks without it
```

App tests: `flutter test` in `relayops_flutter`. (They need `flutter_tester.exe`, which Windows Smart App Control can block.)

## API documentation

The page at `/docs` and its OpenAPI file are made from Serverpod's generated client and the models, without extra packages. After changing an endpoint or a model:

```
cd relayops_server
dart run tool/openapi.dart
```

A test fails while the file is out of date or a method is missing from it.

## Deploy

```sh
# web build without the localhost address, so it talks to the cloud server
cd relayops_flutter
flutter build web --wasm --base-href / --source-maps --output ../relayops_server/web/app
# delete relayops_server/web/app/canvaskit

cd ../relayops_server
scloud deploy
```

Release builds of the app use the cloud server; debug builds use a local one (`SERVER_URL` overrides both).

## Demo data

`relayops_server/lib/src/seed/demo_seed.dart` creates the demo workspace in one transaction when the server starts. It does nothing if the demo admin already exists, and a failure is logged without stopping the server. Set the environment variable `RELAYOPS_DEMO=off` to disable it.

The demo passwords are public by design so judges can try the app. Anything created in the demo workspace is visible to everyone who uses it, so the demo admin has **Profile > Reset demo data**: it re-creates the scripted reports and gives the scripted people their roles, skills and availability back. The button only appears in the demo workspace, and the server refuses a reset anywhere else. The server also resets it by itself: 30 minutes after a visitor's last change, and otherwise once it is six hours old.

## Known limits (deliberate trade-offs for this version)

- **One instance in production.** The Starter plan runs one, so several were only tested locally: two real server processes on one database, linked by Redis (`relayops_flutter/tool/cluster_check.dart`). A report filed on one reached an admin on the other in 70 ms, a demoted admin was refused on the other server after 56 ms, and the report limit held across both. With Redis off, live updates and role changes do not cross servers (a cached role then lasts up to 15 s), so Redis is required for more than one. It is off by default (`redis.enabled`).
- **Events are not durable.** A client that misses an event refetches on reconnect. If the server restarts while a task waits for acceptance, the sweeper (runs every minute) escalates it when the server is back.
- **Escalation timers on the Starter plan.** Future calls are not available there, so timers inside the server do the job. The server also sleeps when idle, so the first request after a quiet period can take about 16 seconds.
- **Rate limits use a fixed window**, counted in the database for all instances together. Around the moment a window ends, up to twice the limit can pass.
- **Rule-based triage.** Keywords, not machine learning. It is predictable and testable, and it handles the vocabulary of the built-in templates only.
- **Sign-up reveals whether an email is registered**, so the app can say "already registered" instead of silently sending a code. The check is rate limited per visitor, with a higher limit for everyone together.
- **Notifications stay inside the app.** Phone push and email need outside services, and this project uses only Flutter and Serverpod. Notices are deleted after 30 days. Reports filed before 26 December have no target time.
- **Demo accounts are public.**

## Next steps and scale plan

1. Enable Redis when running more than one instance.
2. Durable scheduling for escalation (future calls on a paid plan) instead of in-process timers; the sweeper already runs safely on several instances.
3. Smaller photo versions for lists, so a phone does not download the full picture.
4. Keep counters in a summary table, and move old resolved reports to an archive, so the dashboard costs the same at a million reports.
5. A read replica for the dashboards and analytics.
6. Observability: structured logs and metrics, and a load test over the network (the current one calls the endpoints in-process).
7. Target times that each workspace can set, more workspace templates, push notifications, and drag and drop on the board.
