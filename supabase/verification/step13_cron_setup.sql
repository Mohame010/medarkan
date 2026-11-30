-- Schedule bounded urgent-request expiry after applying Step 13.
-- No URL or secret is needed because the database function performs no network call.
select cron.schedule(
  'expire-urgent-requests',
  '*/5 * * * *',
  $cron$select private.expire_urgent_requests();$cron$
);

select cron.schedule(
  'cleanup-urgent-notification-usage',
  '23 3 * * *',
  $cron$select private.cleanup_urgent_notification_usage(500);$cron$
);
