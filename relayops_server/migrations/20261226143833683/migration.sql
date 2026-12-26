BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "incident" ADD COLUMN "supportCount" bigint NOT NULL DEFAULT 0;
ALTER TABLE "incident" ADD COLUMN "rating" bigint;
--
-- ACTION CREATE TABLE
--
CREATE TABLE "incident_support" (
    "id" bigserial PRIMARY KEY,
    "workspaceId" bigint NOT NULL,
    "incidentId" bigint NOT NULL,
    "memberId" bigint NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "incident_support_once_idx" ON "incident_support" USING btree ("incidentId", "memberId");

--
-- ACTION ALTER TABLE
--
ALTER TABLE "notice" ADD COLUMN "canOpen" boolean NOT NULL DEFAULT true;
--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "incident_support"
    ADD CONSTRAINT "incident_support_fk_0"
    FOREIGN KEY("workspaceId")
    REFERENCES "workspace"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "incident_support"
    ADD CONSTRAINT "incident_support_fk_1"
    FOREIGN KEY("incidentId")
    REFERENCES "incident"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR relayops
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('relayops', '20261226143833683', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261226143833683', "timestamp" = now();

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
