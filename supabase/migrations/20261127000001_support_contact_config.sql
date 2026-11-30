insert into public.app_config (key, value_ar, value_en)
values
  ('support_whatsapp', '01033912891', '01033912891'),
  ('support_email', 'medarkan.app@gmail.com', 'medarkan.app@gmail.com')
on conflict (key) do update
set value_ar = excluded.value_ar,
    value_en = excluded.value_en,
    updated_at = now();
