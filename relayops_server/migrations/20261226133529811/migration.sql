BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "incident" ADD COLUMN "dueAt" timestamp without time zone;
ALTER TABLE "incident" ADD COLUMN "overdueAt" timestamp without time zone;
CREATE INDEX "incident_due_idx" ON "incident" USING btree ("status", "dueAt");
--
-- ACTION CREATE TABLE
--
CREATE TABLE "notice" (
    "id" bigserial PRIMARY KEY,
    "workspaceId" bigint NOT NULL,
    "memberId" bigint NOT NULL,
    "incidentId" bigint NOT NULL,
    "type" text NOT NULL,
    "title" text NOT NULL,
    "actorName" text,
    "detail" text,
    "isRead" boolean NOT NULL DEFAULT false,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX "notice_member_idx" ON "notice" USING btree ("workspaceId", "memberId", "id");
CREATE INDEX "notice_unread_idx" ON "notice" USING btree ("memberId", "isRead");
CREATE INDEX "notice_incident_idx" ON "notice" USING btree ("incidentId");
CREATE INDEX "notice_created_idx" ON "notice" USING btree ("createdAt");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "notice"
    ADD CONSTRAINT "notice_fk_0"
    FOREIGN KEY("workspaceId")
    REFERENCES "workspace"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "notice"
    ADD CONSTRAINT "notice_fk_1"
    FOREIGN KEY("incidentId")
    REFERENCES "incident"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR relayops
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('relayops', '20261226133529811', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261226133529811', "timestamp" = now();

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
