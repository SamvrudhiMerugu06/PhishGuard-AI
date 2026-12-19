BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "extracted_entity" (
    "id" bigserial PRIMARY KEY,
    "reportId" bigint NOT NULL,
    "type" text NOT NULL,
    "value" text NOT NULL,
    "vtMalicious" bigint,
    "safeBrowsingHit" boolean
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "review_queue_item" (
    "id" bigserial PRIMARY KEY,
    "reportId" bigint NOT NULL,
    "reason" text NOT NULL,
    "resolved" boolean NOT NULL,
    "finalVerdict" text,
    "reviewerNote" text,
    "createdAt" timestamp without time zone NOT NULL
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "scam_report" (
    "id" bigserial PRIMARY KEY,
    "jobId" text NOT NULL,
    "userId" bigint,
    "rawMessage" text NOT NULL,
    "senderInfo" text,
    "status" text NOT NULL,
    "verdict" text,
    "riskScore" bigint,
    "category" text,
    "explanation" text,
    "errorMessage" text,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "job_id_idx" ON "scam_report" USING btree ("jobId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "trending_scam" (
    "id" bigserial PRIMARY KEY,
    "category" text NOT NULL,
    "sampleText" text NOT NULL,
    "reportCount" bigint NOT NULL,
    "lastSeen" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "category_idx" ON "trending_scam" USING btree ("category");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "extracted_entity"
    ADD CONSTRAINT "extracted_entity_fk_0"
    FOREIGN KEY("reportId")
    REFERENCES "scam_report"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "review_queue_item"
    ADD CONSTRAINT "review_queue_item_fk_0"
    FOREIGN KEY("reportId")
    REFERENCES "scam_report"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR phishguard
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('phishguard', '20261219102250159', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219102250159', "timestamp" = now();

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
