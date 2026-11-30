-- Repair Auth users created before the profile trigger was available, or by
-- an Auth flow that did not create the profile row.
insert into public.profiles (id)
select u.id
from auth.users as u
left join public.profiles as p on p.id = u.id
where p.id is null
on conflict (id) do nothing;

-- Keep the trigger present and idempotent for future email/phone signups.
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function private.handle_new_user();
