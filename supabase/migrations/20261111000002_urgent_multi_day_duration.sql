-- Allow one urgent coverage request to span up to three days. The existing
-- public RPC signature stays compatible; only duration validation grows.
alter table public.urgent_requests
  drop constraint if exists urgent_requests_duration_hours_check;
alter table public.urgent_requests
  add constraint urgent_requests_duration_hours_check
  check (duration_hours in (2,4,8,12,24,48,72));

do $$
declare
  v_definition text;
  v_original text;
begin
  select pg_catalog.pg_get_functiondef(
    'private.create_urgent_request(uuid,text,timestamptz,integer,integer,text)'::regprocedure
  ) into v_definition;
  v_original := v_definition;
  v_definition := pg_catalog.replace(
    v_definition,
    'p_duration_hours <> ALL (ARRAY[2, 4, 8, 12])',
    'p_duration_hours <> ALL (ARRAY[2, 4, 8, 12, 24, 48, 72])'
  );
  v_definition := pg_catalog.replace(
    v_definition,
    'p_duration_hours not in (2,4,8,12)',
    'p_duration_hours not in (2,4,8,12,24,48,72)'
  );
  if v_definition = v_original then
    raise exception 'Unable to extend private.create_urgent_request duration validation';
  end if;
  execute v_definition;
end;
$$;
