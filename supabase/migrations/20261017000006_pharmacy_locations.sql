-- Step 8a: PostGIS-backed pharmacy locations.

create extension if not exists postgis with schema extensions;

do $$
begin
  if not exists (
    select 1
    from pg_catalog.pg_extension e
    join pg_catalog.pg_namespace n on n.oid = e.extnamespace
    where e.extname = 'postgis'
      and n.nspname = 'extensions'
  ) then
    raise exception 'postgis must be installed in the extensions schema';
  end if;
end;
$$;

alter table public.pharmacies
  add column location extensions.geography(POINT, 4326),
  add column location_set boolean
    generated always as (location is not null) stored;

create index idx_pharmacies_location
  on public.pharmacies using gist (location);

-- Replace the old table-level grant with the current explicit column list plus
-- location_set. Coordinates remain server-only.
revoke select on public.pharmacies from authenticated;
grant select (
  id, owner_id, name, license_holder_name, manager_name, license_number,
  governorate_id, address, status, location_set, created_at, updated_at
) on public.pharmacies to authenticated;
