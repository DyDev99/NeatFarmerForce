-- Where a farm is, for the weather: from GPS or a chosen district. Both or none.
alter table public.farms
  add column latitude double precision check (latitude between -90 and 90),
  add column longitude double precision check (longitude between -180 and 180),
  add constraint farms_place_whole check ((latitude is null) = (longitude is null));

-- The same as before, with the two new columns of a farm.
create or replace function public.push_change(change jsonb) returns jsonb
language plpgsql security invoker set search_path = '' as $$
declare
  me uuid := auth.uid();
  entity text := change ->> 'entity';
  row_id text := change ->> 'id';
  d jsonb := coalesce(change -> 'data', '{}');
  made timestamptz := clock_timestamp()
    - make_interval(secs => greatest(coalesce((change ->> 'age_ms')::double precision, 0), 0) / 1000);
  phone text := change ->> 'device';
  place bigint := (change ->> 'seq')::bigint;
  gone timestamptz;
  result jsonb;
begin
  if me is null then
    raise exception 'not signed in' using errcode = '42501';
  end if;

  if change ->> 'action' = 'remove' then
    if entity <> 'farms' then
      raise exception 'only farms can be removed' using errcode = '22023';
    end if;
    update public.farms f set deleted_at = clock_timestamp(), changed_at = greatest(f.changed_at, made), device = phone, seq = place
      where f.owner_id = me and f.id = row_id and f.deleted_at is null
        and public.change_wins(f.changed_at, f.device, f.seq, null, made, phone, place)
      returning f.deleted_at into gone;
    if gone is not null then
      update public.records r set deleted_at = gone where r.owner_id = me and r.farm_id = row_id and r.deleted_at is null;
      update public.jobs j set deleted_at = gone where j.owner_id = me and j.farm_id = row_id and j.deleted_at is null;
      update public.photos p set deleted_at = gone where p.owner_id = me and p.farm_id = row_id and p.deleted_at is null;
    end if;
    select to_jsonb(f) into result from public.farms f where f.owner_id = me and f.id = row_id;
    return result;
  end if;

  -- What is added to a removed farm is removed with it.
  if entity in ('records', 'jobs', 'photos') then
    select f.deleted_at into gone from public.farms f where f.owner_id = me and f.id = d ->> 'farm_id';
  end if;

  case entity
  when 'settings' then
    insert into public.settings as s (owner_id, id, data, changed_at, device, seq)
    values (me, row_id, d -> 'data', made, phone, place)
    on conflict (owner_id, id) do update set data = excluded.data, device = excluded.device, seq = excluded.seq,
      changed_at = greatest(s.changed_at, excluded.changed_at)
      where public.change_wins(s.changed_at, s.device, s.seq, null, made, phone, place);
    select to_jsonb(s) into result from public.settings s where s.owner_id = me and s.id = row_id;

  when 'farms' then
    select f.deleted_at into gone from public.farms f where f.owner_id = me and f.id = row_id for update;
    insert into public.farms as f
      (owner_id, id, name, crop, land, hectares, planted_on, plants, plants_with_fruit, status, border, latitude, longitude, added_at, changed_at, device, seq)
    values
      (me, row_id, d ->> 'name', d ->> 'crop', d ->> 'land', (d ->> 'hectares')::double precision,
       (d ->> 'planted_on')::timestamptz, (d ->> 'plants')::integer, (d ->> 'plants_with_fruit')::integer,
       d ->> 'status', coalesce(d -> 'border', '[]'),
       (d ->> 'latitude')::double precision, (d ->> 'longitude')::double precision, (d ->> 'added_at')::timestamptz, made, phone, place)
    on conflict (owner_id, id) do update set
      name = excluded.name, crop = excluded.crop, land = excluded.land, hectares = excluded.hectares,
      planted_on = excluded.planted_on, plants = excluded.plants, plants_with_fruit = excluded.plants_with_fruit,
      status = excluded.status, border = excluded.border,
      -- An older app does not send the place, and must not erase it.
      latitude = case when d ? 'latitude' then excluded.latitude else f.latitude end,
      longitude = case when d ? 'longitude' then excluded.longitude else f.longitude end,
      device = excluded.device, seq = excluded.seq,
      changed_at = greatest(f.changed_at, excluded.changed_at), deleted_at = null
      where public.change_wins(f.changed_at, f.device, f.seq, f.deleted_at, made, phone, place);
    select to_jsonb(f) into result from public.farms f where f.owner_id = me and f.id = row_id;
    if gone is not null and result ->> 'deleted_at' is null then
      -- The farm came back, so its diary does too.
      update public.records r set deleted_at = null where r.owner_id = me and r.farm_id = row_id and r.deleted_at = gone;
      update public.jobs j set deleted_at = null where j.owner_id = me and j.farm_id = row_id and j.deleted_at = gone;
      update public.photos p set deleted_at = null where p.owner_id = me and p.farm_id = row_id and p.deleted_at = gone;
    end if;

  when 'records' then
    insert into public.records (owner_id, id, farm_id, kind, amount, at, cost, income, title, changed_at, deleted_at)
    values (me, row_id, d ->> 'farm_id', d ->> 'kind', (d ->> 'amount')::integer, (d ->> 'at')::timestamptz,
       (d ->> 'cost')::bigint, (d ->> 'income')::bigint, d ->> 'title', made, gone)
    on conflict (owner_id, id) do nothing;
    select to_jsonb(r) into result from public.records r where r.owner_id = me and r.id = row_id;

  when 'jobs' then
    insert into public.jobs as j (owner_id, id, farm_id, need, title, day, done, changed_at, deleted_at, device, seq)
    values (me, row_id, d ->> 'farm_id', d ->> 'need', d ->> 'title', (d ->> 'day')::timestamptz,
       (d ->> 'done')::boolean, made, gone, phone, place)
    on conflict (owner_id, id) do update set done = excluded.done, device = excluded.device, seq = excluded.seq,
      changed_at = greatest(j.changed_at, excluded.changed_at)
      where public.change_wins(j.changed_at, j.device, j.seq, null, made, phone, place);
    select to_jsonb(j) into result from public.jobs j where j.owner_id = me and j.id = row_id;

  when 'photos' then
    insert into public.photos (owner_id, id, farm_id, record_id, taken_at, changed_at, deleted_at)
    values (me, row_id, d ->> 'farm_id', d ->> 'record_id', (d ->> 'taken_at')::timestamptz, made, gone)
    on conflict (owner_id, id) do nothing;
    select to_jsonb(p) into result from public.photos p where p.owner_id = me and p.id = row_id;

  else
    raise exception 'unknown entity' using errcode = '22023';
  end case;
  return result;
end $$;
