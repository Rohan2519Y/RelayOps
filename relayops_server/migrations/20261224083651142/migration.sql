BEGIN;

--
-- ACTION ALTER TABLE
--
CREATE INDEX "incident_updated_idx" ON "incident" USING btree ("workspaceId", "updatedAt");
--
-- ACTION CREATE TABLE
--
CREATE TABLE "rate_limit" (
    "id" bigserial PRIMARY KEY,
    "key" text NOT NULL,
    "hits" bigint NOT NULL,
    "resetsAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "rate_limit_key_idx" ON "rate_limit" USING btree ("key");
CREATE INDEX "rate_limit_resets_idx" ON "rate_limit" USING btree ("resetsAt");


--
-- MIGRATION VERSION FOR relayops
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('relayops', '20261224083651142', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261224083651142', "timestamp" = now();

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
