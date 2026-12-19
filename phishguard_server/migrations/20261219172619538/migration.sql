BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "extracted_entity" DROP COLUMN "vtMalicious";
ALTER TABLE "extracted_entity" DROP COLUMN "safeBrowsingHit";
ALTER TABLE "extracted_entity" ADD COLUMN "intel" text;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "scam_report" DROP COLUMN "riskScore";
ALTER TABLE "scam_report" DROP COLUMN "category";
ALTER TABLE "scam_report" ADD COLUMN "confidence" double precision;
ALTER TABLE "scam_report" ADD COLUMN "scamType" text;
ALTER TABLE "scam_report" ADD COLUMN "redFlags" json;

--
-- MIGRATION VERSION FOR phishguard
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('phishguard', '20261219172619538', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219172619538', "timestamp" = now();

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
