-- name: CreateEmailConfig :one
INSERT INTO public.email_configs (
  uuid, type, "agencyId", "providerId", "ipPoolName",
  "fromEmail", "fromDomain", "replyToEmail", "emailApiKey",
  "updateTime", "createTimeL", "updateTimeL", "registeredAt"
) VALUES (
  sqlc.arg(uuid),
  sqlc.arg(type),
  sqlc.arg(agency_id),
  sqlc.arg(provider_id),
  sqlc.arg(ip_pool_name),
  sqlc.narg(from_email),
  sqlc.arg(from_domain),
  sqlc.arg(reply_to_email),
  sqlc.narg(email_api_key),
  CURRENT_TIMESTAMP,
  sqlc.arg(create_time_l),
  sqlc.arg(update_time_l),
  sqlc.narg(registered_at)
)
RETURNING *;

-- name: GetEmailConfigByUUID :one
SELECT * FROM public.email_configs
WHERE uuid = sqlc.arg(uuid) AND "deletedAt" IS NULL
LIMIT 1;

-- name: GetEmailConfigsByAgency :many
SELECT * FROM public.email_configs
WHERE "agencyId" = sqlc.arg(agency_id) AND "deletedAt" IS NULL
ORDER BY "createTime" DESC;

-- name: GetEmailConfigsByType :many
SELECT * FROM public.email_configs
WHERE type = sqlc.arg(type) AND "deletedAt" IS NULL
ORDER BY "createTime" DESC;

-- name: UpdateEmailConfig :one
UPDATE public.email_configs
SET
  type           = sqlc.arg(type),
  "ipPoolName"   = sqlc.arg(ip_pool_name),
  "fromEmail"    = sqlc.arg(from_email),
  "fromDomain"   = sqlc.arg(from_domain),
  "replyToEmail" = sqlc.arg(reply_to_email),
  "emailApiKey"  = sqlc.arg(email_api_key),
  "updateTime"   = CURRENT_TIMESTAMP,
  "updateTimeL"  = sqlc.arg(update_time_l),
  "registeredAt" = sqlc.arg(registered_at)
WHERE uuid = sqlc.arg(uuid) AND "deletedAt" IS NULL
RETURNING *;

-- name: SoftDeleteEmailConfig :one
UPDATE public.email_configs
SET
  "deletedAt"   = CURRENT_TIMESTAMP,
  "updateTime"  = CURRENT_TIMESTAMP,
  "updateTimeL" = sqlc.arg(update_time_l)
WHERE uuid = sqlc.arg(uuid) AND "deletedAt" IS NULL
RETURNING *;

-- name: ActivateEmailConfig :one
UPDATE public.email_configs
SET
  active        = TRUE,
  "updateTime"  = CURRENT_TIMESTAMP,
  "updateTimeL" = sqlc.arg(update_time_l)
WHERE uuid = sqlc.arg(uuid) AND "deletedAt" IS NULL
RETURNING *;

-- name: DeactivateEmailConfig :one
UPDATE public.email_configs
SET
  active        = FALSE,
  "updateTime"  = CURRENT_TIMESTAMP,
  "updateTimeL" = sqlc.arg(update_time_l)
WHERE uuid = sqlc.arg(uuid) AND "deletedAt" IS NULL
RETURNING *;

-- name: ListActiveEmailConfigs :many
SELECT * FROM public.email_configs
WHERE active = TRUE AND "deletedAt" IS NULL
ORDER BY "createTime" DESC;

-- name: GetEmailConfigsByDomainAndType :many
SELECT * FROM public.email_configs
WHERE "fromDomain" = sqlc.arg(from_domain)
  AND type         = sqlc.arg(type)
  AND "deletedAt" IS NULL
ORDER BY "createTime" DESC;
