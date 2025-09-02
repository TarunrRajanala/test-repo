-- Schema for email_configs table
-- This describes the existing table structure in your database

-- EmailConfigType enum
CREATE TYPE "public"."EmailConfigType" AS ENUM ('TRANSACTIONAL', 'CAMPAIGN');

-- email_configs table structure
CREATE TABLE "public"."email_configs" (
    "id" int4 NOT NULL DEFAULT nextval('email_configs_id_seq'::regclass),
    "uuid" text NOT NULL,
    "type" "public"."EmailConfigType" NOT NULL DEFAULT 'TRANSACTIONAL'::"EmailConfigType",
    "agencyId" text NOT NULL,
    "providerId" text NOT NULL,
    "ipPoolName" text NOT NULL DEFAULT 'default'::text,
    "fromEmail" text,
    "fromDomain" text NOT NULL DEFAULT 'send.avtal.com'::text,
    "replyToEmail" text NOT NULL DEFAULT 'dev@send.avtal.com'::text,
    "emailApiKey" text,
    "createTime" timestamp(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updateTime" timestamp(3) NOT NULL,
    "createTimeL" int8 NOT NULL,
    "updateTimeL" int8 NOT NULL,
    "deletedAt" timestamp(3),
    "active" bool NOT NULL DEFAULT true,
    "registeredAt" timestamp(3)
);
