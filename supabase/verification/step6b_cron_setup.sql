-- Step 6b DEV setup. Run once in the dev SQL Editor after deploying the function.
-- Replace placeholders only in the SQL Editor. Never commit the edited SQL.
-- The URL is the full https://.../functions/v1/purge-verification-files URL.
-- Use the same 32-byte-or-longer random secret as PURGE_CRON_SECRET.

create schema if not exists extensions;
create schema if not exists vault;
create extension if not exists pg_net with schema extensions;
create extension if not exists pg_cron;
create extension if not exists supabase_vault with schema vault;

do $setup$
declare
  v_url text := 'https://lkuxrujmwefnfdcwmdjv.supabase.co/functions/v1/purge-verification-files';
  v_secret text := '2a77256c8449a9367a5bfd003162ef800fe57c756af1563976b19032049b15e8';
begin
  if v_url not like 'https://%/functions/v1/purge-verification-files'
     or v_secret like 'REPLACE_%' or length(v_secret) < 64 then
    raise exception 'replace_cron_placeholders';
  end if;
  perform vault.create_secret(v_url, 'verification_purge_function_url_dev');
  perform vault.create_secret(v_secret, 'verification_purge_cron_secret_dev');
end;
$setup$;

-- Job command stores only Vault names, never the plaintext secret or URL.
select cron.schedule(
  'purge-verification-files-dev',
  '*/10 * * * *',
  $cron$
    select net.http_post(
      url := (select decrypted_secret from vault.decrypted_secrets
              where name = 'verification_purge_function_url_dev'),
      headers := jsonb_build_object(
        'Content-Type', 'application/json',
        'x-purge-secret', (select decrypted_secret from vault.decrypted_secrets
                           where name = 'verification_purge_cron_secret_dev')
      ),
      body := '{}'::jsonb,
      timeout_milliseconds := 35000
    );
  $cron$
);
