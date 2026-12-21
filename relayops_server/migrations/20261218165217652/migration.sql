BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "ai_triage_log" (
    "id" bigserial PRIMARY KEY,
    "workspaceId" bigint NOT NULL,
    "incidentId" bigint NOT NULL,
    "promptVersion" text NOT NULL,
    "rawResponse" text NOT NULL,
    "parsedOk" boolean NOT NULL,
    "validationErrors" text,
    "latencyMs" bigint NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX "ai_triage_log_incident_idx" ON "ai_triage_log" USING btree ("workspaceId", "incidentId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "category" (
    "id" bigserial PRIMARY KEY,
    "workspaceId" bigint NOT NULL,
    "key" text NOT NULL,
    "label" text NOT NULL,
    "defaultPriority" text NOT NULL,
    "defaultSkills" json NOT NULL,
    "isActive" boolean NOT NULL DEFAULT true
);

-- Indexes
CREATE UNIQUE INDEX "category_key_idx" ON "category" USING btree ("workspaceId", "key");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "incident" (
    "id" bigserial PRIMARY KEY,
    "workspaceId" bigint NOT NULL,
    "reporterMemberId" bigint NOT NULL,
    "title" text NOT NULL,
    "description" text NOT NULL,
    "rawText" text NOT NULL,
    "categoryKey" text,
    "priority" text NOT NULL DEFAULT 'medium'::text,
    "summary" text,
    "requiredSkills" json NOT NULL,
    "zoneName" text,
    "status" text NOT NULL DEFAULT 'reported'::text,
    "duplicateOfId" bigint,
    "duplicateCount" bigint NOT NULL DEFAULT 0,
    "triageSource" text,
    "triageConfidence" double precision,
    "photoUrls" json NOT NULL,
    "assignedMemberId" bigint,
    "needsManualAssignment" boolean NOT NULL DEFAULT false,
    "sweeperRetryCount" bigint NOT NULL DEFAULT 0,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "resolvedAt" timestamp without time zone,
    "verifiedAt" timestamp without time zone
);

-- Indexes
CREATE INDEX "incident_status_idx" ON "incident" USING btree ("workspaceId", "status");
CREATE INDEX "incident_duplicate_idx" ON "incident" USING btree ("workspaceId", "zoneName", "categoryKey", "createdAt");
CREATE INDEX "incident_ws_id_idx" ON "incident" USING btree ("workspaceId", "id");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "skill_def" (
    "id" bigserial PRIMARY KEY,
    "workspaceId" bigint NOT NULL,
    "key" text NOT NULL,
    "label" text NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "skill_def_key_idx" ON "skill_def" USING btree ("workspaceId", "key");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "task" (
    "id" bigserial PRIMARY KEY,
    "workspaceId" bigint NOT NULL,
    "incidentId" bigint NOT NULL,
    "assigneeMemberId" bigint NOT NULL,
    "assignedByMemberId" bigint,
    "assignmentScore" double precision NOT NULL,
    "status" text NOT NULL DEFAULT 'pending'::text,
    "assignedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "acceptedAt" timestamp without time zone,
    "startedAt" timestamp without time zone,
    "completedAt" timestamp without time zone,
    "acceptDeadline" timestamp without time zone NOT NULL,
    "proofPhotoUrls" json NOT NULL,
    "resolutionNote" text,
    "attempt" bigint NOT NULL DEFAULT 1
);

-- Indexes
CREATE INDEX "task_assignee_idx" ON "task" USING btree ("workspaceId", "assigneeMemberId", "status");
CREATE INDEX "task_incident_idx" ON "task" USING btree ("workspaceId", "incidentId");
CREATE INDEX "task_ws_id_idx" ON "task" USING btree ("workspaceId", "id");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "timeline_event" (
    "id" bigserial PRIMARY KEY,
    "workspaceId" bigint NOT NULL,
    "incidentId" bigint NOT NULL,
    "actorMemberId" bigint,
    "actorType" text NOT NULL,
    "fromStatus" text,
    "toStatus" text,
    "eventType" text NOT NULL,
    "message" text NOT NULL,
    "metadata" text,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX "timeline_incident_idx" ON "timeline_event" USING btree ("workspaceId", "incidentId", "createdAt");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "workspace" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "inviteCode" text NOT NULL,
    "templateKey" text NOT NULL,
    "createdByUserId" uuid NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "workspace_invite_code_idx" ON "workspace" USING btree ("inviteCode");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "workspace_member" (
    "id" bigserial PRIMARY KEY,
    "workspaceId" bigint NOT NULL,
    "authUserId" uuid NOT NULL,
    "displayName" text NOT NULL,
    "role" text NOT NULL,
    "availability" text NOT NULL DEFAULT 'offline'::text,
    "skills" json NOT NULL,
    "zone" text,
    "activeTaskCount" bigint NOT NULL DEFAULT 0,
    "joinedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "workspace_member_user_idx" ON "workspace_member" USING btree ("workspaceId", "authUserId");
CREATE INDEX "workspace_member_auth_user_idx" ON "workspace_member" USING btree ("authUserId");
CREATE INDEX "workspace_member_ws_id_idx" ON "workspace_member" USING btree ("workspaceId", "id");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "zone" (
    "id" bigserial PRIMARY KEY,
    "workspaceId" bigint NOT NULL,
    "name" text NOT NULL,
    "isActive" boolean NOT NULL DEFAULT true
);

-- Indexes
CREATE UNIQUE INDEX "zone_name_idx" ON "zone" USING btree ("workspaceId", "name");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "ai_triage_log"
    ADD CONSTRAINT "ai_triage_log_fk_0"
    FOREIGN KEY("workspaceId")
    REFERENCES "workspace"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "ai_triage_log"
    ADD CONSTRAINT "ai_triage_log_fk_1"
    FOREIGN KEY("incidentId")
    REFERENCES "incident"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "category"
    ADD CONSTRAINT "category_fk_0"
    FOREIGN KEY("workspaceId")
    REFERENCES "workspace"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "incident"
    ADD CONSTRAINT "incident_fk_0"
    FOREIGN KEY("workspaceId")
    REFERENCES "workspace"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "incident"
    ADD CONSTRAINT "incident_fk_1"
    FOREIGN KEY("reporterMemberId")
    REFERENCES "workspace_member"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "incident"
    ADD CONSTRAINT "incident_fk_2"
    FOREIGN KEY("assignedMemberId")
    REFERENCES "workspace_member"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "skill_def"
    ADD CONSTRAINT "skill_def_fk_0"
    FOREIGN KEY("workspaceId")
    REFERENCES "workspace"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "task"
    ADD CONSTRAINT "task_fk_0"
    FOREIGN KEY("workspaceId")
    REFERENCES "workspace"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "task"
    ADD CONSTRAINT "task_fk_1"
    FOREIGN KEY("incidentId")
    REFERENCES "incident"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "task"
    ADD CONSTRAINT "task_fk_2"
    FOREIGN KEY("assigneeMemberId")
    REFERENCES "workspace_member"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "task"
    ADD CONSTRAINT "task_fk_3"
    FOREIGN KEY("assignedByMemberId")
    REFERENCES "workspace_member"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "timeline_event"
    ADD CONSTRAINT "timeline_event_fk_0"
    FOREIGN KEY("workspaceId")
    REFERENCES "workspace"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "timeline_event"
    ADD CONSTRAINT "timeline_event_fk_1"
    FOREIGN KEY("incidentId")
    REFERENCES "incident"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "timeline_event"
    ADD CONSTRAINT "timeline_event_fk_2"
    FOREIGN KEY("actorMemberId")
    REFERENCES "workspace_member"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "workspace_member"
    ADD CONSTRAINT "workspace_member_fk_0"
    FOREIGN KEY("workspaceId")
    REFERENCES "workspace"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "zone"
    ADD CONSTRAINT "zone_fk_0"
    FOREIGN KEY("workspaceId")
    REFERENCES "workspace"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR relayops
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('relayops', '20261218165217652', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261218165217652', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20261125164232178', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261125164232178', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20261016112140362', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112140362', "timestamp" = now();


COMMIT;
