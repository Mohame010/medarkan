-- pgTAP coverage for server-backed Egyptian center and area lookups.
begin;
select * from no_plan();

-- Keep the test diagnostic when the migration was not applied. Direct table
-- references are parsed before pgTAP can report has_table(), causing 42P01.
create function pg_temp.egypt_location_check(p_check text)
returns boolean
language plpgsql
as $$
declare
  v_result boolean;
begin
  if to_regclass('public.egypt_centers') is null
     or to_regclass('public.egypt_areas') is null then
    return false;
  end if;

  case p_check
    when 'governorates' then
      execute 'select count(distinct governorate_id) = 27
               from public.egypt_centers'
        into v_result;
    when 'coverage' then
      execute 'select count(*) >= 180 from public.egypt_centers'
        into v_result;
    when 'areas' then
      execute 'select not exists (
                 select 1 from public.egypt_centers c
                 where not exists (
                   select 1 from public.egypt_areas a
                   where a.center_code = c.code
                 )
               )'
        into v_result;
    when 'permissions' then
      execute 'select
                 has_table_privilege(
                   ''anon'', ''public.egypt_centers'', ''select''
                 ) and
                 has_table_privilege(
                   ''authenticated'', ''public.egypt_areas'', ''select''
                 )'
        into v_result;
    else
      return false;
  end case;
  return coalesce(v_result, false);
end;
$$;

select has_table('public','egypt_centers','Egypt centers are server-backed');
select has_table('public','egypt_areas','Egypt areas are server-backed');
select ok(
  pg_temp.egypt_location_check('governorates'),
  'All 27 governorates have center or city options'
);
select ok(
  pg_temp.egypt_location_check('coverage'),
  'The catalog contains broad nationwide center coverage'
);
select ok(
  pg_temp.egypt_location_check('areas'),
  'Every center has at least one area option'
);
select ok(
  pg_temp.egypt_location_check('permissions'),
  'Location lookups are readable before and after authentication'
);
select ok(
  exists (
    select 1 from information_schema.columns
    where table_schema='public' and table_name='pharmacies'
      and column_name='center_code'
  ) and exists (
    select 1 from information_schema.columns
    where table_schema='public' and table_name='pharmacies'
      and column_name='area_code'
  ),
  'Pharmacies store inferred structured center and area codes'
);

select * from finish();
rollback;
