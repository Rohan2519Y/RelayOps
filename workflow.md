in the

# RelayOps workflow

Submission window: **20–26 December 2026**. Full specification: [PROMPT.md](PROMPT.md).

`[x]` done and checked · `[ ]` not done · **(you)** needs you · *(optional)* cut first if behind

## What matters

1. Good use of Serverpod and Flutter
2. Good performance
3. Good design

Solving a real-world problem comes second.

## Deployment and $5 credit

Live server: [https://relayops.api.serverpod.space](https://relayops.api.serverpod.space) (project `relayops`). This address is what shows the judges it is deployed, so it goes in the README and the submission.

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
| 25       | Phase 9, final deploy, submit |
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
| 9. Submit                      | README, demo data and buttons done; deploy, device check and submission left |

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

## Phase 9: Submit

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
- [ ] **(you)** Submit the entry

## Tap speed (22 December)
- Real phone: every tap took 1-2 s. Cause measured: the Cloud project runs in Europe and every request, even a 404, takes about 0.5 s or 1.6 s to the first byte from India. Our handlers log under 1 s.
- App fix (built, checked on the emulator against the cloud, not yet on the real phone): task buttons, availability, zone, comment, verify, cancel, reopen and member edits now update the screen at once and save in the background; photos upload in parallel. APK 1.1.2+4, installed and checked on the real phone (Redmi, Android): tap to new screen state about 0.4 s.
