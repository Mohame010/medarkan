-- Run once in a trusted SQL session after enabling pg_cron.
-- The service function is bounded and idempotent; clients have no EXECUTE.
select cron.schedule(
  'expire-legal-consultation-requests',
  '*/5 * * * *',
  $$select public.expire_legal_requests(100);$$
);

