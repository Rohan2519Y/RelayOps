RelayOps — Master Build Prompt
Universal real-time operations coordination platform. Flutter + Serverpod. Hand this entire document to an AI coding agent as the single source of truth.
0. How the AI agent must use this document
• Treat this as a complete specification. Build exactly what is described; do not invent extra features.
• Work in the Build Order of Section 21. Finish and verify each phase before the next. Keep the app deployable at all times.
• Make minimal, targeted changes; never rewrite working files. Edit in place, no v2/v3 duplicates.
• Serverpod APIs change between versions. Before writing code, check the current official Serverpod docs (models .spy.yaml, endpoints, streaming methods, future calls, file upload, authentication module, Serverpod Cloud CLI) and adapt syntax. The behaviour in this spec is fixed; the syntax follows current docs.
• When something is ambiguous, choose the simplest option, state the assumption in a short comment, and continue.
• Every task ends with: how to run it, how to test it, and what is still missing.
Additional Engineering Rules
1.  Before implementing a phase, inspect the existing repository, current dependencies, generated Serverpod code and the official documentation.
2.  Never assume a Serverpod API exists from memory or outdated examples. Verify its current signature and usage.
3.  Do not implement multiple phases in one step. Complete, run, test and verify the current phase before proceeding.
4.  Never claim a feature works unless it has been executed and tested.
5.  For operations touching several related records, use transactions and enforce workspace consistency.
6.  Never keep a database transaction open while waiting for an external API.
7.  Treat all client input, uploaded files and stream subscriptions as untrusted.
8.  Add tests for authorization, tenant isolation, concurrency and failure recovery before marking a backend phase complete.
9.  If a requirement is incompatible with the current Serverpod version, explain the issue and propose the smallest compatible implementation. Never silently drop the requirement.
10.  Prioritize a complete, stable end-to-end workflow over implementing every screen or optional feature.
Main Priority: Performance and App Smoothness
11. Use only Flutter for the app and Serverpod for the backend. No other backend, backend service or app framework. The app uses no AI models or AI services.
12. Keep the app smooth: build long lists lazily, use const widgets, rebuild only what changed, keep current data on screen while refreshing, never block the UI thread, resize images before upload and decode them at display size, and bundle fonts in the app instead of downloading them at run time.
13. Keep the server fast: page every list that can grow, index every query, avoid one query per list row, and never hold a transaction open during an external call.
14. Judge smoothness in profile or release builds on a real device, never in debug builds. Scrolling, navigation and animations should not drop frames. Check this before marking a phase complete.
1. Project Overview & Vision
Name: RelayOps. Tagline: From scattered reports to coordinated real-world action.
RelayOps converts real-world problems into trackable, assigned, verified tasks with real-time coordination. It is industry-agnostic: businesses, NGOs, communities, field-service teams, facility management, event organizers and emergency teams can all run on it. The MVP targets no single industry. Branding contains no college, company or event name. Industry flavour comes only from seeded workspace templates.
Core workflow: Report issue → automatic triage (category, priority, summary, skills, zone) → smart assignment → real-time progress → verified resolution with photo evidence.
This is not a generic complaint app. It is an action-taking workflow engine: rules classify, the backend decides, humans execute, everything is audited.
Context: Built for Flutter Hackathon 2.0 (individual entry, Flutter only, Serverpod backend mandatory and deployed on Serverpod Cloud, submission window 20–26 Dec 2026). Priorities: deep and visible use of Serverpod and Flutter, good performance, polished design and a working deployed demo. Solving a real-world problem is secondary. The entrant’s $5 Serverpod Cloud credit is to pay for the deployment.
2. Problem Statement
Operational issues (a leak, a medical need, a shortage, a security concern) are handled through WhatsApp groups and phone calls: no priority, no ownership, duplicate reports, no proof of completion, no audit trail, no live view. RelayOps provides one system where anyone reports, the system sorts the report, the best available responder is assigned automatically, admins see everything live, and resolution is verified with evidence.
3. Goals & Non-Goals
Goals (MVP, all must work end to end):
1.  Authentication with role-based access control.
2.  Workspace create/join via invite code, with strict isolation.
3.  Incident reporting (text + photo).
4.  Rule-based triage: category, priority, required skills and summary.
5.  Duplicate detection.
6.  Smart assignment (skill match, availability, least busy) with manual override.
7.  Real-time updates via Serverpod streams.
8.  Admin live dashboard.
9.  Photo proof of resolution and full incident timeline.
10.  Escalation of unaccepted tasks via Future Calls.
11.  Deployed on Serverpod Cloud.
Non-Goals (do NOT build): offline sync, custom rule builder UI, custom category/priority/skill admin UI, GPS/maps, pgvector, PostGIS, payments, AI features, voice input, push notification infrastructure beyond in-app streams, web admin panel, analytics beyond simple counters. Configurability exists in the data model and seed data only.
4. Target Users & Roles
Role	Capabilities
Admin	Create workspace, see invite code, view live dashboard, see all incidents, manually assign/reassign, verify resolutions, manage member roles and responder skills, view timelines.
Responder	Set availability (Available / Busy / Offline), receive real-time task assignments, accept/decline, update progress, upload proof, resolve. Sees only own tasks plus incidents they reported.
Reporter	Submit incidents (text/photo), view status and timeline of own incidents only.
A user has one role per workspace (membership). A user may belong to several workspaces. The workspace creator is Admin. Joining via invite code defaults to Reporter; Admin can promote to Responder/Admin.
Permission matrix (enforced server-side):
Action	Admin	Responder	Reporter
Create incident	Yes	Yes	Yes
View all incidents in the workspace	Yes	No	No
View an incident and its photos	Any in workspace	Own reports and own tasks only	Own reports only
Set own availability and zone	Yes	Yes	No
Accept, decline, start, resolve a task	No	Own tasks only	No
Assign or reassign manually	Yes	No	No
Verify or reject a resolution	Yes	No	No
Cancel an incident	Any	No	Own, before it is accepted
Manage members, roles, skills, invite code	Yes	No	No
Receive stream events	All workspace events	Own tasks and counters	Own incidents only
5. Tech Stack & Constraints
• Frontend: Flutter (latest stable), Dart. State management: Riverpod (or Provider if simpler). Material 3, custom dark-first theme, go_router navigation.
• Backend: Serverpod (latest stable) on Dart. PostgreSQL via Serverpod ORM. Redis not required.
• Auth: Serverpod authentication module (email + Google sign-in if time permits; email first).
• Storage: Serverpod file upload (private storage with authorized access for incident/proof photos).
• Deployment: Serverpod Cloud (mandatory). Client points to the deployed API URL for release builds.
• Constraints: Flutter only on the client; one developer; 7-day build; every feature must be demonstrable.
6. System Architecture
Flutter App (Reporter / Responder / Admin UI)
   │  generated Serverpod client (typed endpoints + streams)
   ▼
Serverpod Server (Dart)
 ├─ Endpoints: Workspace, Membership, Incident, Task, Admin, Upload
 ├─ Services: WorkspaceGuard, TriageService, DuplicateService,
 │            AssignmentService, IncidentStateMachine, EventBus
 ├─ Streaming: per-workspace incident/task event channels
 ├─ Future Calls: escalation, auto-reassign
 └─ PostgreSQL (multi-tenant data) + File Storage (photos)
Principles: (1) Backend is the single authority; the client is untrusted. (2) Triage follows fixed, explainable rules. (3) Every state change goes through one state machine and writes a timeline event. (4) Every query passes through the workspace guard.
7. Project Structure
relayops/
├─ relayops_server/
│  ├─ lib/src/
│  │  ├─ endpoints/        workspace_endpoint.dart, incident_endpoint.dart,
│  │  │                    task_endpoint.dart, admin_endpoint.dart, upload_endpoint.dart
│  │  ├─ services/         workspace_guard.dart, triage_service.dart, duplicate_service.dart,
│  │  │                    assignment_service.dart, incident_state_machine.dart, event_bus.dart
│  │  ├─ futurecalls/      escalation_call.dart
│  │  ├─ models/           *.spy.yaml
│  │  ├─ seed/             templates.dart (Facility Team, Event Crew)
│  │  └─ util/             validators.dart, invite_code.dart
│  └─ config/              development.yaml, production.yaml, passwords.yaml (gitignored)
├─ relayops_client/        (generated)
├─ relayops_flutter/
│  └─ lib/
│     ├─ core/             theme, router, api client, constants
│     ├─ features/         auth, workspace, incidents, tasks, dashboard, profile
│     └─ widgets/          shared components
└─ README.md               architecture diagram, Serverpod feature map, demo guide
8. Data Models (Serverpod .spy.yaml)
All tenant tables carry workspaceId. Add indexes on workspaceId plus the noted columns. Use enums for states.
Cross-table workspace consistency: a foreign key alone does not guarantee that related rows share a workspace. Whenever a row references another (Task → Incident, Task → WorkspaceMember, TimelineEvent → Incident, Incident → reporter/assignee member, duplicateOfId), the server must load the referenced row and verify its workspaceId equals the row’s workspaceId inside the same transaction before saving. Put this in one helper (assertSameWorkspace) and add database indexes on (workspaceId, id) lookups. Never accept a referenced id from the client without this check.
Workspace — id, name, inviteCode (unique, 8 chars, uppercase alphanumeric), templateKey (string), createdByUserId, createdAt.
WorkspaceMember — id, workspaceId, userInfoId, displayName, role (enum: admin, responder, reporter), availability (enum: available, busy, offline), skills (list<String>), zone (String?, current zone), activeTaskCount (int), joinedAt. Unique index (workspaceId, userInfoId).
Category — id, workspaceId, key, label, defaultPriority, defaultSkills (list<String>), isActive. (Seeded, no UI.)
Zone — id, workspaceId, name, isActive. (Seeded.)
SkillDef — id, workspaceId, key, label. (Seeded.)
Incident — id, workspaceId, reporterMemberId, title, description, rawText, categoryKey, priority (enum: low, medium, high, critical), summary, requiredSkills (list<String>), zoneName, status (enum: reported, triaged, assigned, accepted, inProgress, resolved, verified, rejected, cancelled), duplicateOfId (int?), duplicateCount (int, default 0), triageSource (enum: rules, manual), photoUrls (list<String>), assignedMemberId (int?), createdAt, updatedAt, resolvedAt, verifiedAt. Indexes: (workspaceId, status), (workspaceId, zoneName, categoryKey, createdAt).
Task — id, workspaceId, incidentId, assigneeMemberId, assignedByMemberId (null = auto), assignmentScore (double), status (enum: pending, accepted, declined, timedOut, inProgress, completed, reassigned), assignedAt, acceptedAt, startedAt, completedAt, acceptDeadline (DateTime), proofPhotoUrls (list<String>), resolutionNote (String?), attempt (int).
TimelineEvent — id, workspaceId, incidentId, actorMemberId (int?, null = system), actorType (enum: user, system), fromStatus, toStatus, eventType (string: created, triaged, duplicate_merged, assigned, accepted, declined, timed_out, started, resolved, verified, reassigned, escalated, comment), message, metadata (JSON string), createdAt. Append-only; never updated or deleted.
Comment (optional, only if time) — id, workspaceId, incidentId, authorMemberId, body, createdAt.
Streaming event message (non-table .spy.yaml) — WorkspaceEvent: eventType, workspaceId, incidentId, taskId?, status?, payload (JSON string), createdAt.
9. Incident Lifecycle & State Machine
REPORTED → TRIAGED → ASSIGNED → ACCEPTED → IN_PROGRESS → RESOLVED → VERIFIED
              ▲          │  declined / timed out
              └──────────┘ (back to TRIAGED, re-run assignment, attempt+1)
   any pre-RESOLVED state → CANCELLED (reporter/admin)
   no eligible responder / max attempts → stays TRIAGED, flagged "Needs manual assignment"
   RESOLVED → IN_PROGRESS (admin rejects proof)
Rules
• All transitions go through IncidentStateMachine.transition(session, incidentId, toStatus, actor, message).
• Allowed transitions are a hard-coded map; illegal transitions throw and return a clear error.
• Each transition runs in a database transaction that: updates the incident, updates the task, adjusts the responder activeTaskCount/availability, inserts a TimelineEvent (timestamp + actor), then publishes a stream event after commit.
• Only the assignee may accept/decline/start/resolve. Only Admin may verify, reassign, cancel others’ incidents.
• Accept deadline default: 3 minutes (configurable constant). Max assignment attempts: 3, then manual-assignment flag.
Rejected proof: when Admin rejects a resolution, the incident returns to IN_PROGRESS and the task returns from completed to inProgress for the same assignee. Their activeTaskCount is incremented again, the reason is saved in the timeline, and if that assignee is no longer available Admin reassigns manually.
10. Workspace & Multi-Tenant Isolation (critical)
workspaceId columns alone are not security. Implement WorkspaceGuard:
class WorkspaceGuard {
  // Resolves the caller's membership in the workspace or throws.
  static Future<WorkspaceMember> requireMember(Session s, int workspaceId);
  static Future<WorkspaceMember> requireRole(Session s, int workspaceId, Set<MemberRole> roles);
}
Rules:
1.  Every endpoint method taking a workspace/incident/task id first calls the guard. No exceptions.
2.  Never trust workspaceId from the client for authorization; derive membership from the authenticated user id and verify.
3.  Every query includes workspaceId in its where clause. Fetching an incident by id must also check incident.workspaceId == member.workspaceId; otherwise respond as not found (do not leak existence).
4.  Stream subscriptions are authorized per workspace; a user can never receive another workspace’s events.
5.  Role checks happen server-side; hiding buttons in Flutter is cosmetic only.
6.  Write tests: user in workspace A cannot read/modify/stream anything in workspace B; reporter cannot call admin methods; responder cannot see others’ tasks.
11. Authentication & RBAC
• Use the Serverpod auth module: email sign-up/sign-in with verification disabled or logged-to-console in dev; add Google sign-in only if time remains.
• All endpoints requireLogin = true except sign-in flows.
• After login the app shows the user’s workspaces; empty state offers Create workspace or Join with code.
• Create workspace: name + template choice (Facility Team / Event Crew) → seeds categories, zones, skills; creator becomes Admin; invite code generated.
• Join: validate invite code, create membership as Reporter, rate-limit failed attempts.
• Admin can change a member’s role, skills, and zone from a Team screen.
12. Triage Rules
Principle: deterministic and explainable. Triage sets category, priority, summary, required skills and zone from fixed rules. It never touches authorization, roles, assignment or state.
Flow: on createIncident, save as REPORTED → call TriageService.triage() → transition to TRIAGED → run duplicate check → run assignment.
• Category: every seeded category has a keyword list in seed/templates.dart. The category with the most whole-word, case-insensitive matches wins; a tie goes to the higher default priority; no match means general.
• Priority: the category default, raised to critical when the report has a life-safety word (for example fire, smoke, unconscious, bleeding, weapon, gas leak).
• Required skills: the category default. Zone: the reporter’s choice. Summary: the first 120 characters of the report.
• Store triageSource = rules and the timeline message “Triage rules applied”. Admin can correct category, priority and zone (triageSource = manual).
• Limit report text to 1000 characters.
Transaction boundaries and failure recovery: (1) a short transaction inserts the incident as REPORTED plus its timeline event, then commits; (2) a second applies triage, moves to TRIAGED and runs duplicate detection; (3) a third performs assignment. If a step fails, the incident stays in its last committed state and is never lost. A Future Call sweeper runs every minute, retries incidents stuck in REPORTED or TRIAGED for more than 60 seconds (max 3 retries), then flags needsManualAssignment.
13. Duplicate Detection
Runs inside the short post-triage transaction and re-checks candidates under a lock, so two simultaneous duplicate reports cannot both become originals.
• Candidate: same workspaceId, same zoneName, same categoryKey, status not in (verified, cancelled, rejected), createdAt within the last 30 minutes.
• If a candidate exists and a lightweight text similarity (normalized token overlap / Jaccard ≥ 0.4, or same required skills) passes → mark new incident duplicateOfId = original.id, increment original.duplicateCount, add timeline events on both, do not create a second task, notify the reporter: “Already reported and being handled.”
• Admin can “unmerge” a wrongly merged incident, which re-runs assignment.
• No pgvector in MVP.
14. Assignment Engine
AssignmentService.assign(session, incident) — deterministic and explainable.
Eligibility: member in same workspace, role responder (admins optionally), availability == available, not already attempted on this incident (declined/timed-out), has all required skills (if none match, relax to any required skill; if still none, eligible set is empty).
Score (higher is better):
score = 50*skillMatchRatio + 20*zoneMatch(1 if responder.zone == incident.zone) + 30*(1 - min(activeTaskCount, 5)/5)
Pick highest score; ties broken by fewest activeTaskCount, then longest idle time. Persist the score and a human-readable reason in the Task and timeline (“Assigned to Ravi: skill match 100%, 0 active tasks”).
Skill matching rules: skillMatchRatio = matched required skills / required skills; with no required skills it is 1.0 for everyone. Exact candidates (ratio 1.0) are always preferred. Only when none exist are relaxed candidates (ratio above 0) scored, with their skill term multiplied by 0.6 and a “partial skill match” note in the timeline. A ratio of 0 is never auto-assigned. Inside the assignment transaction, recompute activeTaskCount by counting the responder’s open tasks instead of trusting the stored counter, so two simultaneous assignments cannot both read a stale value.
Transaction: lock the chosen member row (SELECT … FOR UPDATE or equivalent optimistic check), re-verify availability, create Task (status pending, acceptDeadline = now + 3 min), set incident ASSIGNED, increment activeTaskCount, schedule the escalation Future Call, publish events.
No eligible responder: keep TRIAGED, flag needsManualAssignment, notify admins on the live dashboard.
Manual override: Admin picks any responder (shows skill/availability warnings), which cancels the current pending task, creates a new one with assignedByMemberId = admin.
Responder actions: accept (before deadline) → ACCEPTED; decline (optional reason) → Task declined, decrement count, re-run assignment excluding them; start → IN_PROGRESS; resolve with ≥1 proof photo + note → RESOLVED, count decremented.
15. Real-time Streaming
Use Serverpod streaming endpoint methods (WebSocket).
• WorkspaceStreamEndpoint.watchWorkspace(session, workspaceId) → Stream<WorkspaceEvent>. On connect: guard-check membership. Admins receive all events; responders receive events for their tasks and workspace-wide counters; reporters receive events only for their own incidents.
• EventBus (single-instance safe for the MVP; verify multi-instance delivery in the current docs (it may require Redis), and the database stays the source of truth so a missed event never corrupts state, using Serverpod message central postMessage/listenToChannel on channel ws:{workspaceId}) publishes after DB commit.
• Events: incident_created, incident_triaged, duplicate_merged, task_assigned, task_accepted, task_declined, task_timed_out, status_changed, proof_uploaded, resolved, verified, member_availability_changed, needs_manual_assignment.
• Flutter: one stream connection per active workspace with auto-reconnect and exponential backoff; on reconnect, re-fetch current state (streams are a hint, DB is truth). Show a small “Live” / “Reconnecting…” indicator.
16. Future Calls — Escalation
• On assignment: futureCallWithDelay('escalation', {taskId, attempt}, Duration(minutes: 3)).
• Handler: reload task; if still pending and attempt matches → mark timedOut, timeline event, decrement count, re-run assignment excluding that responder; after 3 attempts set needsManualAssignment and raise priority one level (max critical) with timeline message “Escalated”.
• Handler must be idempotent and safe if the task was accepted/cancelled meanwhile.
• Optional second call: remind admins of incidents ASSIGNED/ACCEPTED too long.
Implementation note: the call name and signature above are illustrative. The agent must use the current Serverpod future call API verified in the official docs, and must keep the behaviour described here.
17. File Storage — Incident & Proof Photos
• Use Serverpod file upload to private storage where supported; path workspaces/{workspaceId}/incidents/{incidentId}/{uuid}.jpg.
• Flutter: image_picker, compress to ≤1600px / ~80% quality before upload; max 3 photos per incident, 5 per proof; limit 5 MB each; images only.
• Server verifies caller membership and incident ownership/assignment before generating the upload description and again when attaching the URL.
• Proof photos are required to resolve. Admin reviews proof → Verify or Reject (with reason → back to IN_PROGRESS).
Privacy: photos may show medical or security incidents. Never expose guessable public URLs. Serve photos only through a guard-checked endpoint (short-lived URL or bytes) that applies the permission matrix: reporters see only their own incidents’ photos, responders only photos of incidents they reported or are assigned to.
18. API Endpoints (server contract)
All return typed models; all start with the guard.
WorkspaceEndpoint — createWorkspace(name, templateKey), joinWorkspace(inviteCode), listMyWorkspaces(), getWorkspace(id), regenerateInviteCode(id) (admin).
MemberEndpoint — listMembers(workspaceId) (admin), updateMemberRole(workspaceId, memberId, role) (admin), updateMemberSkills(workspaceId, memberId, skills) (admin), setMyAvailability(workspaceId, availability), setMyZone(workspaceId, zone).
IncidentEndpoint — createIncident(workspaceId, rawText, zoneHint, photoUrls) (runs triage→dedupe→assign, returns incident), getIncident(workspaceId, incidentId) (with timeline), listIncidents(workspaceId, filter, paging) (scoped by role), cancelIncident, unmergeDuplicate (admin), updateTriage(incidentId, category, priority, zone) (admin manual fix).
TaskEndpoint — myTasks(workspaceId), acceptTask(taskId), declineTask(taskId, reason), startTask(taskId), resolveTask(taskId, note, proofUrls).
AdminEndpoint — dashboardSummary(workspaceId) (counts by status/priority/zone, average time-to-assign, average time-to-resolve, open critical), assignManually(incidentId, memberId), verifyResolution(incidentId), rejectResolution(incidentId, reason), workspaceMetadata(workspaceId) (categories/zones/skills for pickers).
UploadEndpoint — getUploadDescription(workspaceId, incidentId, purpose), verifyUpload(...).
Streaming — watchWorkspace(workspaceId).
Validation everywhere: length limits, enum checks, rate limits (e.g. 10 incidents/min/user), meaningful exceptions mapped to user-friendly messages.
19. Flutter App — Screens & UX
Design language: dark-first, deep navy/charcoal background, electric-blue primary accent, priority colours (critical red, high orange, medium amber, low green), rounded cards, subtle animations, skeleton loaders, empty states with illustrations, haptics on key actions. Clean typography (Inter, bundled in the app). Responsive for phone and tablet/web.
Screens
1.  Splash / Onboarding — logo, tagline, 3 intro cards.
2.  Sign in / Sign up — email, validation, error states.
3.  Workspace picker — list, Create, Join with code.
4.  Create workspace — name + template cards (Facility Team / Event Crew).
5.  Reporter home — big “Report an issue” button, my incidents list with status chips.
6.  Report issue — text field, zone dropdown, photo attach (up to 3), submit; after submit show the triage result card (category, priority, summary) with live status.
7.  Incident detail — header with priority/status, summary, photos, assignee, duplicate info, vertical timeline (actor + time), role-specific action buttons.
8.  Responder home — availability toggle, zone selector, incoming task card with countdown to deadline (Accept/Decline), active task, history.
9.  Task execution — Start, add proof photos, resolution note, Resolve.
10.  Admin dashboard — live counters (open, critical, unassigned, avg time-to-assign/resolve), incidents-by-status board (Kanban columns or tabs), live incident feed with “Live” indicator, filters by priority/zone/category, needs-manual-assignment banner.
11.  Admin assign sheet — responders ranked by score with skills/availability/active tasks.
12.  Verify screen — view proof photos + note, Verify or Reject.
13.  Team screen — members, roles, skills, availability, invite code with copy/share.
14.  Profile / settings — name, sign out, switch workspace.
UX rules: role-based bottom navigation; optimistic UI only where safe; every async action shows loading/success/error; no dead ends; all text through a small constants file (easy to rebrand); accessibility labels on buttons.
20. Seed Data & Templates (no template UI)
Seed on createWorkspace(templateKey).
facility — Facility Team
• Categories: maintenance (default high? → medium), electrical (high), plumbing (high), hvac (medium), cleaning (low), security (high), medical (critical), general (low).
• Skills: plumbing, electrical, hvac, cleaning, security, first_aid, general.
• Zones: Block A, Block B, Lobby, Parking, Rooftop, Cafeteria.
event — Event Crew
• Categories: medical (critical), security (high), crowd_control (high), resource_shortage (medium), logistics (medium), tech_support (medium), general (low).
• Skills: first_aid, security, crowd_management, logistics, av_tech, general.
• Zones: Main Gate, Stage, Food Court, Parking, Registration, Backstage.
Demo seed script (dev-only command): creates one demo workspace per template with 1 admin, 5 responders with varied skills, 3 reporters, and ~12 historical incidents across all statuses so the dashboard is never empty. Provide demo login credentials in the README.
Both templates use the same engine and same code paths; only data differs. Do not build template-editing UI.
21. Deployment, Testing, Demo, Build Order & Acceptance Criteria
Build order (keep deployable)
Before the Phase 2 screens, build the design foundation: bundled font, theme and shared components.
1.  Foundation: create Serverpod project, models, migrations, auth, WorkspaceGuard, workspace create/join + invite code, seed templates. Deploy to Serverpod Cloud immediately and point the Flutter app at it.
2.  Incident reporting + DB + photo upload + timeline.
3.  Rule-based triage.
4.  Duplicate detection + assignment engine + state machine transactions.
5.  Streaming events + escalation Future Call.
6.  Responder interface (availability, accept/decline, execute, proof).
7.  Admin dashboard, assign sheet, verify flow, team screen.
8.  Polish: theme, animations, empty states, error handling.
9.  README, architecture diagram, demo seed, release APK, demo video.
Working minimum per phase (a phase is done when this passes locally, and again on the deployed build at the next deployment milestone in workflow.md; everything in the last column is cut first when behind):
Phase	Working minimum	Defer if behind
1 Foundation	Email sign-in, create and join workspace, seeded template, API deployed and reachable from a phone	Google sign-in, regenerate invite code
2 Reporting	Text report with zone saved, listed, timeline entry, one photo	Multiple photos, comments
3 Triage	Keyword rules set category and priority	Admin triage correction
4 Duplicates and assignment	Auto-assign with accept and decline	Manual override polish, unmerge
5 Realtime and escalation	Dashboard and responder update without refresh, one working escalation	Admin reminder call
6 Responder	Availability, accept, start, resolve with proof	History screen
7 Admin	Live counters, incident list, verify and reject	Kanban board (use a filtered list), team editing
8 Polish and submit	README, APK, demo video	Animations, tablet layout
Day-3 gate: if report → triage → assign → accept → resolve is not working end to end on the deployed build by the end of day 3, cut everything in the Defer column and merge screens (skip onboarding, combine reporter and responder homes) rather than adding features.
Deployment
• Use the current Serverpod Cloud CLI to create project, set secrets (any passwords), run migrations, deploy. Re-deploy at the milestones in workflow.md (each one on the owner's go-ahead). The Starter plan's monthly limit of 5 applies to Flutter app builds, not to server deploys.
• Separate dev/prod config; no secrets in the repo; passwords.yaml gitignored.
• Build a release APK pointing to the production URL; test on a real device.
Testing (minimum)
• Server unit tests: state machine transitions (legal/illegal), assignment scoring and tie-breaks, duplicate detection, triage keyword and priority rules, escalation idempotency.
• Isolation tests: cross-workspace access denied for every endpoint and stream; role restrictions enforced.
• Manual end-to-end script: report → triage → assign → accept → start → resolve with photo → verify, with two phones plus admin on screen.
• Failure drills: responder ignores task, no eligible responder, duplicate report, stream disconnect.
Concurrency and recovery tests: two incidents assigned to one responder at the same moment (count stays correct, no double assignment), rate limit, a failed step (the incident survives and recovers via the sweeper), duplicate reports submitted simultaneously, rejected proof restoring the task, and a reporter attempting to read another user’s incident or photo.
Demo plan (3 min video + live)
1.  15s: problem + pitch. 2. Admin dashboard live on one screen. 3. Reporter submits a text+photo issue; triage result card appears. 4. Task instantly appears on the best responder’s phone with countdown. 5. Responder ignores a second task → escalation fires and reassigns. 6. Duplicate report gets merged. 7. Responder resolves with proof; admin verifies; timeline shown. 8. Switch to the second workspace template to show same engine, different domain. 9. Show architecture slide with Serverpod features used (auth, ORM, streams, future calls, file storage, transactions, logging). Run a mock operation with 10–15 real people beforehand and quote real numbers (incidents handled, average time-to-assign).
Definition of done / Acceptance criteria
[ ] Deployed on Serverpod Cloud and usable from a release APK.
[ ] Sign up, create workspace, join by invite code, role-based UI.
[ ] An incident reported by text (and photo) gets a category and priority from the triage rules.
[ ] Duplicates within the same zone/category/30 min are merged.
[ ] Best responder is auto-assigned with a visible score reason; manual override works.
[ ] Responder receives the task in real time; accept/decline/timeout/escalation all work.
[ ] Resolution requires photo proof; admin verifies or rejects.
[ ] Every transition has a timeline entry with timestamp and actor.
[ ] Admin dashboard updates live without refresh.
[ ] No cross-workspace data leakage in any endpoint or stream.
[ ] Both seeded templates run on identical code.
[ ] README with architecture diagram, setup steps, Serverpod feature map and demo credentials.
Final instruction to the agent
Build phase by phase. After each phase, report: what was built, how to run/test it, known gaps, and the exact next step. Keep changes minimal and targeted, never rename or rewrite working code without being asked, and never add features outside this specification.