-- Step 10b DEV setup. Run once after deploying send-push-notifications.
-- Replace placeholders only in the SQL Editor. Never commit the edited SQL.

create schema if not exists extensions;
create schema if not exists vault;
create extension if not exists pg_net with schema extensions;
create extension if not exists pg_cron;
create extension if not exists supabase_vault with schema vault;

do $setup$
declare
  v_url text := 'https://lkuxrujmwefnfdcwmdjv.supabase.co/functions/v1/send-push-notifications';
  v_secret text := '7f78b399dec3b3fb39e65fdacd2e921560671f91ef563ae42e399d14e2cbeb1c';
begin
  if v_url not like 'https://%.supabase.co/functions/v1/send-push-notifications'
     or v_secret like 'REPLACE_%' or length(v_secret) < 64 then
    raise exception 'replace_cron_placeholders';
  end if;
  perform vault.create_secret(v_url, 'send_push_function_url');
  perform vault.create_secret(v_secret, 'send_push_cron_secret');
end;
$setup$;

select cron.schedule(
  'send-push-notifications',
  '* * * * *',
  $cron$
    select net.http_post(
      url := (select decrypted_secret from vault.decrypted_secrets
              where name = 'send_push_function_url'),
      headers := jsonb_build_object(
        'Content-Type', 'application/json',
        'x-push-secret', (select decrypted_secret from vault.decrypted_secrets
                          where name = 'send_push_cron_secret')
      ),
      body := '{}'::jsonb,
      timeout_milliseconds := 30000
    );
  $cron$
);
