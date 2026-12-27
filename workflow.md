in the

# RelayOps workflow

Work window: **20–26 December 2026**. Full specification: [PROMPT.md](PROMPT.md).

`[x]` done and checked · `[ ]` not done · **(you)** needs you · *(optional)* cut first if behind

## What matters

1. Good use of Serverpod and Flutter
2. Good performance
3. Good design

Solving a real-world problem comes second.

## Deployment and $5 credit

Live server: [https://relayops.api.serverpod.space](https://relayops.api.serverpod.space) (project `relayops`). It is the address in the README.

- [X] Backend deployed on Serverpod Cloud (latest: 21 December 15:20, everything through Phase 9 prep: demo data, board, reset, search, comments, analytics, web version)
- [X] **(you)** Redeem the $5 credit under Billing in the Serverpod console
- [ ] **(you)** Check the trial end date (Settings > Plan)
- [X] **(you)** Save a screenshot of the console showing the project and the credit

**Correction (21 December):** this file used to say the Starter plan allows only 5 server deploys a month. That was wrong. The "5 per month" on the Starter plan is for **Flutter app builds** (Serverpod Cloud shipping the app to Google Play and the App Store; the console shows "0 of 5 builds this month, resets on Jan 19"). The pricing page states no monthly cap on server deploys. So the server can be deployed again when needed (for example to check the new features on the cloud before the final version); each deploy still needs an explicit go-ahead from the owner.

The 5 app builds are unused so far (0 of 5). Linking the Android app in the console (Set up) would use them.

The Starter plan does not run Serverpod future calls ([recovery guide](https://docs.serverpod.dev/cloud/guides/recover-from-a-failed-deploy)). `Scheduler` uses them where they are available and timers inside the server where they are not. The server also sleeps when idle: the first request after that took 16 seconds.

## Schedule (target)

| December | Work                          |
| -------- | ----------------------------- |
| 20       | Design foundation, Phase 2    |
| 21       | Phases 3 and 4                |
| 22       | Phases 5 and 6, deploy 3      |
| 23       | Phase 7                       |
| 24       | Phase 8                       |
| 25       | Phase 9, final deploy         |
| 26       | Spare day                     |

## Progress

| Phase                          | Status                                                                       |
| ------------------------------ | ---------------------------------------------------------------------------- |
| 1. Foundation                  | Built and deployed; final checks left                                        |
| Design foundation              | Done; checked on the emulator                                                |
| 2. Incident reporting          | Done; checked on the emulator                                                |
| 3. Triage rules                | Done; checked on the emulator                                                |
| 4. Duplicates and assignment   | Done; checked on the emulator                                                |
| 5. Live updates and escalation | Done; checked on the emulator                                                |
| 6. Responder                   | Deployed; signed-in cloud check left                                         |
| 7. Admin                       | Done; checked on the emulator                                                |
| 8. Polish                      | Smoothness check on a phone left                                             |
| 9. Final checks                | README, demo data and buttons done and deployed; device check left           |
| 10. Backend speed and scale    | Days 1-3 done, tested and deployed (report creation 2x faster under load) |

## Phase 1: Foundation

- [X] Serverpod and Flutter project in the root folder
- [X] Data models and database migration
- [X] Email sign-up and sign-in
- [X] Workspace access guard
- [X] Create workspace with the two seeded templates
- [X] Join with invite code, with a limit on wrong attempts
- [X] Replace invite code
- [X] Screens: sign-in, workspace list, create, join, workspace home
- [X] Server tests for access and isolation (10 passing)
- [X] Server deployed to Serverpod Cloud
- [X] Sign-up, create and join tried on the emulator (local server)
- [X] **(you)** Sign up on the cloud server with a real email
- [X] **(you)** Try on a real phone
- [X] Run the app widget tests
- [ ] Google sign-in *(optional)*

## Design foundation (do first)

- [X] Font bundled in the app
- [X] Colours, spacing and priority colours (priority labels first appear on screen in Phase 2)
- [X] Shared cards, buttons, chips and form fields
- [X] Shared loading, empty and error states
- [X] Sign-in and workspace screens updated to match (join screen not viewed)

## Phase 2: Incident reporting

- [X] Endpoints: create, view, list and cancel incidents, limited by role
- [X] Zone and category pickers (zone picker done; category is set by triage, the admin picker comes in Phase 7)
- [X] Private photo upload with type, size and ownership checks
- [X] Photos served only to people allowed to see them
- [X] Timeline entry for each change
- [X] Limit of 10 reports per minute per user
- [X] Screens: reporter home, report issue, incident detail (seen as admin; reporter view covered by server tests only)
- [X] Tests for access and isolation
- [X] Try on the emulator (local server)
- [X] Several photos per report *(optional)* (up to 3; only one tried on the emulator, camera not tried)

## Phase 3: Triage rules

- [X] Keyword rules for category and priority, on the server
- [X] Required skills and summary filled in
- [X] Retry of incidents stuck before triage
- [X] Triage result card in the app
- [X] Tests: keyword matching, ties, no match, life-safety words
- [X] Try on the emulator (local server)

## Phase 4: Duplicates and assignment

- [X] State machine for all status changes
- [X] Duplicate detection, safe for simultaneous reports
- [X] Automatic assignment with a visible score reason
- [X] Accept deadline and "needs manual assignment" flag
- [X] Tests: allowed changes, scoring, simultaneous assignments
- [X] Try on the emulator (local server)
- [X] Undo a wrong merge *(optional)*

## Phase 5: Live updates and escalation

- [X] Live event stream, limited by role
- [X] Reconnect with a "Live" indicator
- [X] Escalation when a task is not accepted in time (checked with future calls on and off)
- [X] Tests: stream isolation, escalation
- [X] Try on the emulator (local server)
- [X] Reminder to admins about slow incidents *(optional)*

## Phase 6: Responder

- [X] Availability and zone
- [X] Incoming task card with countdown, accept and decline (decline covered by server tests, not tapped on the emulator)
- [X] Start a task
- [X] Resolve with proof photo and note
- [X] Deploy 3 (rollout succeeded, endpoints answer, logs clean, release build opens)
- [X] **(you)** Sign in on the cloud server and run one report to verified
- [ ] Task history *(optional)* (built, not tried on the emulator)

## Phase 7: Admin

- [X] Live counters and incident feed with filters ("Needs attention" filter tried; the others not)
- [X] Manual assign and reassign
- [X] Verify or reject a resolution (reject covered by server tests, not tapped on the emulator)
- [X] Team screen: roles, skills, invite code
- [X] Manual correction of triage
- [X] Profile screen
- [X] Try on the emulator (local server)
- [X] Kanban board *(optional)* (see Phase 9)

## Phase 8: Polish

- [X] Splash and onboarding
- [X] Loading skeletons, empty states, error handling
- [X] **(you)** Smoothness checked in a profile or release build on a real device (`relayops_flutter/build/app/outputs/flutter-apk/app-release.apk`)
- [X] Failure drills: ignored task, no responder, duplicate, lost connection
- [X] Animations and tablet layout *(optional)* (small transitions; wide layout with side rail and two-column list)

## Phase 8b: Extra features and the web version

Built and tested locally on 21 December and **deployed the same day** (15:20, rollout succeeded; web app answers at https://relayops.serverpod.space/).

- [X] Search and sort (newest/oldest) on the incident list (server `ilike`, debounced in the app)
- [X] Comments on an incident, live in the timeline (no new table: a timeline event)
- [X] Reopen a verified or cancelled report (admin, with a reason); cancel already existed
- [X] Offline banner after 4 s without the live connection; refresh button for mouse users
- [X] Analytics screen for admins: 14-day chart, categories, top responders (one request)
- [X] Wide layout: side rail, two columns, centred screens
- [X] Flutter web build served by the Serverpod web server (`web/app`), checked in Chrome: sign up, sign in, join, report with photo, responder flow, admin verify and reopen
- [X] "Already registered" shown on sign-up (`AuthCheckEndpoint`)
- [X] Web performance: gzip middleware (3.7 MB to 1.1 MB), Inter fonts cut to Latin (1.3 MB to 175 KB), splash screen, WebAssembly build. Lighthouse (local, mobile): performance 67 to 96, SEO 100, accessibility 100. Best practices stays 81: Flutter's own `Intl.v8BreakIterator` warning.
- [X] Server tests 67/67 (8 new)
- [X] (done 21 December, ready to deploy) Before the final deploy: build the web app without the localhost address (`flutter build web --wasm --base-href / --source-maps` in `relayops_flutter`, output to `relayops_server/web/app`), delete `web/app/canvaskit`, then deploy

## Phase 9: Final checks

- [X] Cloud check on 21 December (`dart run tool/cloud_check.dart` in `relayops_flutter`, demo logins): live events arrive; a dropped stream reconnects and later events still arrive; the report made while disconnected is found after the refetch; an unaccepted task timed out 1 s after its deadline (Starter plan, in-server timer) and was flagged for manual assignment because no other plumber was free; the demo was reset afterwards
- [X] README with architecture diagram, Serverpod feature map, run/test/deploy, known limits and scale plan (live web address checked 21 December: it serves the app)
- [X] Demo data: "Greenfield Campus", 13 people, 23 reports, created by the server at first start (`demo_seed.dart`; checked in the local database)
- [X] Demo buttons on the sign-in screen (Admin, Responder, Reporter), below the email form, with a short "what is RelayOps" block and three steps above it: tried in Chrome against the local server at 360 px wide
- [X] Reset demo data (admin, Profile; demo workspace only; checked in Chrome: roles and 23 reports restored)
- [X] Kanban board for admins (List / Board switch on the dashboard; checked in Chrome on a phone and a wide window)
- [X] Dashboard averages computed by one SQL query (new test); server tests 69 passing
- [X] Load test (`RELAYOPS_LOAD=1 dart test test/load`): 200 simultaneous reports in 1.15 s, counts consistent; numbers in the README
- [X] Stream hardening: the member's role is read again on any event about that member (not only availability)
- [X] Deploy 21 December (rollout succeeded; demo login and web app checked on the cloud). Deploy again only if the code changes.
- [X] New release APK built 21 December (version 1.1.0+2, new app icon, old APKs deleted)
- [ ] Release APK tested on a real device
- [ ] **(you)** Mock operation with 10–15 people
- [ ] **(you)** 3-minute demo video

## Tap speed (22 December)
- Real phone: every tap took 1-2 s. Cause measured: the Cloud project runs in Europe and every request, even a 404, takes about 0.5 s or 1.6 s to the first byte from India. Our handlers log under 1 s.
- App fix (built, checked on the emulator against the cloud, not yet on the real phone): task buttons, availability, zone, comment, verify, cancel, reopen and member edits now update the screen at once and save in the background; photos upload in parallel. APK 1.1.2+4, installed and checked on the real phone (Redmi, Android): tap to new screen state about 0.4 s.

## Phase 10: Backend speed and scale (22-25 December)

The judges look at API optimization and Serverpod integration, and only the web app and the API are judged (no APK). Every step is measured with the load test (`RELAYOPS_LOAD=1 dart test test/load --concurrency=1` in `relayops_server`, Docker test database): a burst of 200 simultaneous reports, then each call made alone with the statements it sends (pg_stat_statements, enabled on the test database in `docker-compose.yaml`).

### Day 1 (22 December): report creation

Measured first: 200 reports at once waited on locks, not on the 10-connection pool (40 connections made it slower: 1.6 s), and each report sent 30 statements in three transactions.

- [X] Load test extended: one-call-at-a-time phase with statements per call, originals and duplicates counted, a 3 s pause so reads are not measured on the tail of the write burst
- [X] Triage runs before saving: a new report is saved already triaged and merged in one transaction (timeline still shows "created" then "triaged"); the sweeper keeps the old path for older rows
- [X] Duplicate sorting locks per zone and category (Postgres transaction lock, works across server instances) instead of the whole zone
- [X] Assignment locks only eligible responders, skipping ones another report holds (`SKIP LOCKED`); waits only when all are held. Eligibility still decided on skills over everyone available.
- [X] Workload counted by one grouped SQL query instead of two queries reading up to 500 task rows; the counter is set directly under the lock instead of counted again
- [X] Same results: 20 originals, 180 duplicates, 5 left for an admin, before and after; every responder's counter matches; server tests 69/69

| Report creation                  | Before   | After    |
| -------------------------------- | -------- | -------- |
| Statements per report            | 30       | 21       |
| One report alone (p50)           | 15-19 ms | 10-12 ms |
| 200 at once, median wait         | 1.0-1.1 s| 0.50-0.54 s |
| 200 at once, all done            | 1.07-1.12 s | 0.83-0.84 s |

Not proven yet: the burst is mostly duplicates (20 originals), so it shows little of the assignment change on its own.

### Day 2 (23 December): fewer statements, one request to open

- [X] Analytics counted in one SQL query (no rows read into Dart; the 2000-row cap is gone); dashboard counts in one SQL query
- [X] Serverpod cache (`session.caches.local`) for the caller's member row (15 s) and the workspace rules (10 min), cleared in the same code that changes them; a test shows a demoted admin is refused on the very next call
- [X] Accepting or starting a task no longer recounts the responder's open tasks (only moves into or out of the open set do)
- [X] One request to open a workspace (`openWorkspace`): the workspace plus the first screen of the role. The app takes each part once, and falls back to its own request when a part is missing or older than 30 s
- [X] `getIncident` reads in parallel with the timeline joined to actor names. Measured: still 4 statements and the same time under load (197 ms), so no gain; kept because it is simpler
- [X] Server tests 73/73 (dashboard counts, analytics, cache demotion, `openWorkspace` per role)

| Call (one at a time) | Statements before | Statements after |
| -------------------- | ----------------: | ---------------: |
| createIncident       |                30 |               19 |
| listIncidents        |                 2 |                1 |
| dashboardSummary     |                 6 |                1 |
| getIncident          |                 5 |                4 |
| acceptTask           |                12 |                8 |

| 200 at once (p50)             | Before  | After  |
| ----------------------------- | ------: | -----: |
| createIncident                | 1080 ms | 501 ms |
| listIncidents (reporter)      |  144 ms |  55 ms |
| listIncidents (admin, search) |  177 ms |  90 ms |
| dashboardSummary              |  261 ms | 124 ms |
| getIncident                   |  316 ms | 197 ms |

Not measured on the phone or on the cloud: the saving from `openWorkspace` (one request instead of two after another) is a network saving, so it shows on the real network, not in the in-process load test.

### Day 3 (24 December): several instances

- [X] The sweeper (stuck reports and overdue tasks) runs under a Postgres advisory lock: one instance sweeps at a time, the others skip the tick. Tested with three sweeps at once and a slow step: one ran, one triage. Without the lock all three ran (checked). Task timers stay safe because `timeOut` locks the incident and re-checks the task status.
- [X] Redis behind a setting: `redis:` block in `config/development.yaml` (`enabled: false`), opt-in Redis service in `docker-compose.yaml`. The live channels already use `MessageScope.auto`. Tested: a message published on one connection reached another in 8 ms (`RELAYOPS_REDIS=1 dart test test/cluster`)
- [X] README: before/after tables, performance choices, scale path
- [X] One deploy (23 December): cloud build and rollout succeeded, logs clean; the live `openWorkspace` answers for admin, responder and reporter (about 0.45-0.9 s typical against 0.9-2.0 s for the two calls it replaces; the platform's own delay varies from 0.5 to 1.6 s). The new web app was not clicked through in a browser
- Not tested: two full server processes running together; more than one instance on Serverpod Cloud (the Starter plan runs one)

## Waiting on the network (23 December)

Measured from India to the live server: ping to the edge 31 ms, TCP connect 44 ms, but every request (and a ping on an open WebSocket) takes about 400-430 ms, and some take about 1.5 s with no new connection. Handlers take 1-14 ms. So the wait is the platform's path to Frankfurt, which cannot be changed from the code; a WebSocket gives no gain.

- [X] Screens open at once from the list's data (already built for lists, tasks and the board; added for a report just filed)
- [X] Details of the first 3 reports on the plain list (2 on a responder's task list) load 0.4 s after the list shows; ones already loaded are skipped, failures ignored; unit tests
- [X] `HedgedClient`: a read still waiting after 550 ms is sent again, first answer wins, a failed read is tried once more; writes and photos never repeated; 6 unit tests. Live result over 120 reads: mean 492 to 461 ms, p90 483 to 466 ms; 4 of 8 retried reads escaped the 1.5 s spike
- [X] Deployed 23 December (rollout succeeded, live bundle matches the build, logs clean). Not tried in a running app or on the phone (unit tests, analyzer and live API checks only)

## Architecture review fixes (24 December)

- [X] Cached roles and rules are cleared on every server instance through Redis; changing people's roles never trusts a cached role
- [X] Rate limits counted in the database (`rate_limit` table, one statement): shared by all instances, no growing memory, expired rows removed by the sweeper
- [X] Live events carry the changed report: lists and board columns update without a request; counters read at most every 4 s; reconnects are spread out
- [X] Opening a workspace no longer reloads everything when the live stream connects (`since` / `changed`): 1 request plus the detail preloads, checked in Chrome for all three roles
- [X] Photos download straight from storage through 5-minute links, with the old way as a fallback; the size is checked before a file is loaded
- [X] Two real server processes with Redis (`dart run tool/cluster_check.dart` in `relayops_flutter`): live update across servers 70 ms, demoted admin refused after 56 ms, limit of 10 held over both. Without Redis the first two fail, as expected
- [X] Clicked through in Chrome against a local server as admin, responder and reporter: sign in, file a report (admin sees it after 232 ms), start work, proof photo, resolve (admin sees it after 124 ms), open the photo; no console errors
- [X] Server tests 79, app tests 17, load test: no slower (one more statement per report, for the shared limit)
- [X] Deployed 24 December (rollout succeeded, live bundle matches the build). Checked in Chrome on the live site as admin and responder: live update after 1.1 s, photo loaded straight from Google storage, no console errors
- [x] Browser reads were sent twice on the live site, because each needed a permission check first and passed the 550 ms retry limit. Browsers now remember the check for 2 hours and the retry is phone-only. Deployed 24 December; repeat requests in Chrome went from a median of 1844 ms to 469 ms (8 samples each, network spikes of about 1.5 s remain)
- [x] A responder's report list is matched inside the database: one query less, and no limit of 500 tasks
- [x] The sign-up email check is limited per visitor (60 a minute) and in total (600), so one person cannot use it up for everyone; checked on a real local server
- [x] An admin changing a role no longer overwrites an availability change saved at the same moment (the new test fails without the lock)
- [x] Server tests 81, analyzer clean
- [x] Deployed 24 December (evening, rollout succeeded). Checked in Chrome on the live site as admin and responder: live update, photo from storage, no browser errors. Serverpod's start-up database check timed out once on the temporary rollout copy (1 of 24 starts); the running server started cleanly

## Zones, demo reset and first load (25 December)

- [x] Analytics by zone, in the same single query; seen on the live site
- [x] The demo resets itself 30 minutes after a visitor's last change, and when it is six hours old; renamed people get their names back. Checked by 4 tests and on a real local server, not yet watched on the live site
- [x] Web app file 3.4 to 1.26 MB and kept by the CDN, page kept by the CDN, unused font gone. Live, in Chrome: first visit 3.2 to 1.3 s, next visits 1.8 to 0.3 s
- [x] Server tests 85, app tests 17, analyzers clean; deployed 25 December, logs clean
- [x] Analytics is a tab for admins (bottom bar, side menu on wide screens) instead of an icon at the top; checked in Chrome on both sizes, deployed 25 December

## Home page, target times and notifications (26 December)

- [x] Home page before sign-in: what the app does, an example report going through its steps, three demo buttons and features (the speed numbers were taken off again at the owner's request). No images or packages added. It replaces the three introduction slides. Fits from 320 to 1440 wide and with large text (tests), looked at in Chrome
- [x] Target time per priority, time left or "late" on every card, overdue counter and filter, "fixed in time" share; the server marks a late report once and tells the admins and the assignee. The mark does not count as a visitor, so it does not trigger the demo reset (test)
- [x] Notifications: one statement per change, private to each reader (tests), live unread count on the bell, mark one or all as read, deleted after 30 days
- [x] Upgrade tried on a database made from the previous version's schema; it only adds columns and a table
- [x] Clicked through in Chrome against a local server as admin and responder: both bells changed live, overdue filter, open a notification and go back, mark all as read
- [x] Server tests 98, app tests 27, analyzers clean. Load test: one more statement per change, 200 reports in 0.88 to 1.0 s
- [x] Deployed 26 December (rollout succeeded, live app file matches the build). Checked in Chrome on the live site as admin and responder: a new critical report changed the bell at the same moment the sender got their answer, and opened from the list; no browser errors. First visit 0.76 s (median of 4), next visits 0.34 s

## Me too, stars and repeat problems (26 December)

- [x] "Me too": open problems in the chosen zone under a new report, one tap to join, counted once per person; every third person raises the priority, never to critical; those who joined hear about progress but cannot open the report (tests)
- [x] A notice about a merged report now opens the reader's own report; before, it pointed to one they may not see (test)
- [x] Stars from the reporter once the work is verified, taken back when it is reopened; average in Analytics
- [x] Repeat problem alert at the third report in 30 days of one category in one zone, then every fifth; list in Analytics
- [x] Upgrade tried on a database made from the previous version's schema; it only adds columns and a table
- [x] Clicked through in Chrome against a local server as reporter and admin: the admin saw a "Me too" and the raised priority after about 0.1 s, no browser errors
- [x] Server tests 110, app tests 31, analyzers clean; load test run again
- [x] Deployed 26 December (rollout succeeded, live app file matches the build, migration applied, no errors in the log). Checked in Chrome on the live site as reporter and admin: "Me too" reached the admin after 1.2 s with the raised priority, stars, repeat list and alert; no browser errors

## Fixes from testing as a visitor (27 December)

- [x] Form errors go away as soon as the field is put right, and not before the first try (test)
- [x] Sign-in says what can be put right, such as a wrong password, instead of "Sign-in failed" (test)
- [x] App tests 34, analyzer clean. Deployed 27 December (live app file matches the build); both checked in Chrome on the live site, no browser or server log errors

## API documentation and stuck live connections (27 December)

- [x] `/docs`: all 60 methods and the live stream, with a demo sign-in to try them, and `openapi.json` for Swagger and Postman. Made from Serverpod's generated client and the models, no package added; the file passes an OpenAPI validator, and a test fails when it is out of date
- [x] A live connection that hangs while opening is closed after 6 seconds, so the next try can go through. In Chrome against a local proxy that never answers: back after 7 s with one stuck try and 25 s with three; before, it never came back after two
- [x] Server tests 116, app tests 34, analyzers clean. Deployed 27 December (live files match the build); on the live site the page works and 15 of 15 openings went live, no errors in the log
