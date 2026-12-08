BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "expense_claim" (
    "id" bigserial PRIMARY KEY,
    "employeeCode" text NOT NULL,
    "employeeName" text NOT NULL,
    "title" text NOT NULL,
    "category" text NOT NULL,
    "amount" double precision NOT NULL,
    "expenseDate" timestamp without time zone NOT NULL,
    "notes" text,
    "status" text NOT NULL,
    "reviewedBy" text,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "expense_claim_emp_idx" ON "expense_claim" USING btree ("employeeCode");
CREATE INDEX "expense_claim_status_idx" ON "expense_claim" USING btree ("status");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "onboarding_task" (
    "id" bigserial PRIMARY KEY,
    "employeeCode" text NOT NULL,
    "employeeName" text NOT NULL,
    "flowType" text NOT NULL,
    "taskTitle" text NOT NULL,
    "assignedTo" text,
    "isCompleted" boolean NOT NULL,
    "completedAt" timestamp without time zone,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "onboarding_task_emp_idx" ON "onboarding_task" USING btree ("employeeCode");
CREATE INDEX "onboarding_task_type_idx" ON "onboarding_task" USING btree ("flowType");


--
-- MIGRATION VERSION FOR hrms
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('hrms', '20261205132731379', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261205132731379', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20260129180959368', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260129180959368', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20260213194423028', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260213194423028', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20260129181112269', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260129181112269', "timestamp" = now();


COMMIT;
