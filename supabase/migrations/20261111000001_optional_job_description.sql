-- Job descriptions are optional. Keep an empty string for backwards-compatible
-- RPC result shapes while preserving all existing validation when supplied.
alter table public.jobs drop constraint if exists jobs_description_length_check;
alter table public.jobs add constraint jobs_description_length_check
  check (char_length(description) = 0 or char_length(description) between 20 and 2000);

create or replace function private.validate_job_payload(
  p_title text, p_description text, p_target_role text,
  p_employment_type text, p_area text,
  p_salary_min_piasters integer, p_salary_max_piasters integer,
  p_salary_period text, p_housing_provided boolean,
  p_transport_allowance boolean
) returns table (
  normalized_title text, normalized_description text,
  normalized_target_role text, normalized_employment_type text,
  normalized_area text, normalized_salary_min_piasters integer,
  normalized_salary_max_piasters integer, normalized_salary_period text,
  normalized_housing_provided boolean,
  normalized_transport_allowance boolean
) language plpgsql immutable set search_path = '' as $$
declare
  v_title text;
  v_description text := '';
  v_description_digits text := '';
  v_area text;
begin
  if p_title is null or p_title ~ '[[:cntrl:]]' then
    raise exception 'invalid_title';
  end if;
  v_title := private.clean_text(p_title);
  if char_length(v_title) not between 5 and 100 then
    raise exception 'invalid_title';
  end if;

  if p_description is not null then
    if p_description ~ '[[:cntrl:]]' then
      raise exception 'invalid_description';
    end if;
    v_description := private.clean_text(p_description);
    v_description_digits := pg_catalog.translate(
      v_description,
      '٠١٢٣٤٥٦٧٨٩۰۱۲۳۴۵۶۷۸۹',
      '01234567890123456789'
    );
    if char_length(v_description) > 0
       and char_length(v_description) not between 20 and 2000 then
      raise exception 'invalid_description';
    end if;
    if v_description_digits ~ '[0-9]{4,}' then
      raise exception 'invalid_description';
    end if;
  end if;

  if p_area is not null then
    if p_area ~ '[[:cntrl:]]' then
      raise exception 'invalid_area';
    end if;
    v_area := private.clean_text(p_area);
    if char_length(v_area) not between 2 and 80 then
      raise exception 'invalid_area';
    end if;
  end if;

  if private.job_contains_contact_info(v_title)
     or private.job_contains_contact_info(v_description)
     or private.job_contains_contact_info(v_area) then
    raise exception 'contact_info_not_allowed';
  end if;
  if p_target_role is null
     or p_target_role not in ('pharmacist', 'intern', 'both') then
    raise exception 'invalid_target_role';
  end if;
  if p_employment_type is null
     or p_employment_type not in ('full_time', 'part_time', 'shift') then
    raise exception 'invalid_employment_type';
  end if;
  if (p_salary_min_piasters is not null and p_salary_min_piasters not between 1 and 100000000)
     or (p_salary_max_piasters is not null and p_salary_max_piasters not between 1 and 100000000)
     or (p_salary_min_piasters is not null and p_salary_max_piasters is not null and p_salary_min_piasters > p_salary_max_piasters)
     or (p_salary_min_piasters is null and p_salary_max_piasters is null and p_salary_period is not null)
     or ((p_salary_min_piasters is not null or p_salary_max_piasters is not null)
       and (p_salary_period is null or p_salary_period not in ('month', 'shift'))) then
    raise exception 'invalid_salary';
  end if;

  return query select v_title, v_description, p_target_role,
    p_employment_type, v_area, p_salary_min_piasters,
    p_salary_max_piasters, p_salary_period,
    coalesce(p_housing_provided, false), coalesce(p_transport_allowance, false);
end;
$$;
