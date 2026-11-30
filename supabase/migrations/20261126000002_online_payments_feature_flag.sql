insert into public.app_config (key, value_ar, value_en)
values (
  'online_payments_enabled',
  'false',
  'false'
)
on conflict (key) do nothing;

grant select on public.app_config to anon;
create policy app_config_public_gate_read on public.app_config
  for select to anon
  using (
    key in (
      'force_update_enabled',
      'force_update_store_url',
      'maintenance_enabled',
      'maintenance_message',
      'maintenance_expected_time'
    )
  );

insert into public.app_config (key, value_ar, value_en)
values
  ('force_update_enabled', 'false', 'false'),
  ('force_update_store_url', '', ''),
  ('maintenance_enabled', 'false', 'false'),
  ('maintenance_message', 'التطبيق متاح قريبًا. حاول مرة أخرى لاحقًا.', 'The app will be available shortly. Please try again later.'),
  ('maintenance_expected_time', '', '')
on conflict (key) do nothing;
