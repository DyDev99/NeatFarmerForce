-- The server side of Neat FarmerForce.
--
-- Every row belongs to one user. Row level security lets a user read and
-- write only their own rows. The app sends changes through push_changes() and
-- reads changed rows from the tables. docs/OFFLINE_SYNC.md explains the rules.

-- ---------------------------------------------------------------- tables

create table public.settings (
  owner_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id text not null check (id in ('app', 'profile')),
  data jsonb not null default '{}' check (jsonb_typeof(data) = 'object' and pg_column_size(data) < 8000),
  -- The phone that made the last change, and the place in its outbox.
  device text check (char_length(device) <= 80),
  seq bigint,
  changed_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  primary key (owner_id, id)
);

create table public.farms (
  owner_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id text not null check (char_length(id) between 1 and 80),
  name text not null check (char_length(name) between 1 and 80),
  crop text not null check (char_length(crop) <= 40),
  land text not null check (char_length(land) <= 40),
  hectares double precision not null check (hectares >= 0 and hectares < 1000000),
  planted_on timestamptz,
  plants integer check (plants >= 0),
  plants_with_fruit integer check (plants_with_fruit >= 0),
  status text not null check (char_length(status) <= 40),
  -- Corners in order: [[latitude, longitude], ...]
  border jsonb not null default '[]' check (jsonb_typeof(border) = 'array' and pg_column_size(border) < 200000),
  added_at timestamptz not null,
  -- The phone that made the last change, and the place in its outbox.
  device text check (char_length(device) <= 80),
  seq bigint,
  changed_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  primary key (owner_id, id)
);

create table public.records (
  owner_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id text not null check (char_length(id) between 1 and 80),
  farm_id text not null,
  kind text not null check (char_length(kind) <= 40),
  amount integer not null,
  at timestamptz not null,
  cost bigint not null default 0,
  income bigint not null default 0,
  title text check (char_length(title) <= 500),
  changed_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  primary key (owner_id, id),
  foreign key (owner_id, farm_id) references public.farms (owner_id, id) on delete cascade
);

create table public.jobs (
  owner_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id text not null check (char_length(id) between 1 and 80),
  farm_id text not null,
  need text not null check (char_length(need) <= 40),
  title text check (char_length(title) <= 200),
  day timestamptz not null,
  done boolean not null,
  -- The phone that made the last change, and the place in its outbox.
  device text check (char_length(device) <= 80),
  seq bigint,
  changed_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  primary key (owner_id, id),
  foreign key (owner_id, farm_id) references public.farms (owner_id, id) on delete cascade
);

-- The picture itself is at Cloudinary. See photo_upload_ticket().
create table public.photos (
  owner_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id text not null check (char_length(id) between 1 and 80),
  farm_id text not null,
  record_id text not null,
  taken_at timestamptz not null,
  changed_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  primary key (owner_id, id),
  foreign key (owner_id, farm_id) references public.farms (owner_id, id) on delete cascade,
  foreign key (owner_id, record_id) references public.records (owner_id, id) on delete cascade
);

-- The app asks for "changed since", so each table needs this order.
create index settings_changes on public.settings (owner_id, updated_at, id);
create index farms_changes on public.farms (owner_id, updated_at, id);
create index records_changes on public.records (owner_id, updated_at, id);
create index jobs_changes on public.jobs (owner_id, updated_at, id);
create index photos_changes on public.photos (owner_id, updated_at, id);
create index records_by_farm on public.records (owner_id, farm_id);
create index jobs_by_farm on public.jobs (owner_id, farm_id);
create index photos_by_farm on public.photos (owner_id, farm_id);
create index photos_by_record on public.photos (owner_id, record_id);

-- ------------------------------------------------------------ server time

-- updated_at is always the time of the server, whatever a phone sends.
-- changed_at is when the farmer made the change, and never in the future.
create function public.stamp_row() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.updated_at := clock_timestamp();
  new.changed_at := least(new.changed_at, clock_timestamp());
  return new;
end $$;

create trigger stamp before insert or update on public.settings for each row execute function public.stamp_row();
create trigger stamp before insert or update on public.farms for each row execute function public.stamp_row();
create trigger stamp before insert or update on public.records for each row execute function public.stamp_row();
create trigger stamp before insert or update on public.jobs for each row execute function public.stamp_row();
create trigger stamp before insert or update on public.photos for each row execute function public.stamp_row();

-- ----------------------------------------------------------------- safety

alter table public.settings enable row level security;
alter table public.farms enable row level security;
alter table public.records enable row level security;
alter table public.jobs enable row level security;
alter table public.photos enable row level security;

-- Nobody without an account gets in, and nobody really deletes: the app only
-- marks rows as deleted.
revoke all on public.settings, public.farms, public.records, public.jobs, public.photos from anon, authenticated;
grant select, insert, update on public.settings, public.farms, public.records, public.jobs, public.photos to authenticated;

create policy own_rows on public.settings for all to authenticated
  using (owner_id = (select auth.uid())) with check (owner_id = (select auth.uid()));
create policy own_rows on public.farms for all to authenticated
  using (owner_id = (select auth.uid())) with check (owner_id = (select auth.uid()));
create policy own_rows on public.records for all to authenticated
  using (owner_id = (select auth.uid())) with check (owner_id = (select auth.uid()));
create policy own_rows on public.jobs for all to authenticated
  using (owner_id = (select auth.uid())) with check (owner_id = (select auth.uid()));
create policy own_rows on public.photos for all to authenticated
  using (owner_id = (select auth.uid())) with check (owner_id = (select auth.uid()));

-- ---------------------------------------------------------- sending changes

-- One change: {"entity", "id", "action": "save" | "remove", "age_ms", "device",
-- "seq", "data"}.
--
-- age_ms is how long ago the farmer made the change. With it the server finds
-- the time on its own clock, so a phone with a wrong clock does no harm.
--
-- * The newest change wins. Two changes of the same phone follow the order of
--   its outbox (seq), however long each message was on its way.
-- * A removal wins over an older change, and over one of the same moment.
-- * A change that is newer than the removal brings the row back.
-- * Work records are only added. A second copy changes nothing.
--
-- It runs with the rights of the user, so row level security holds here too.
create function public.change_wins(
  old_at timestamptz, old_device text, old_seq bigint, old_gone timestamptz,
  new_at timestamptz, new_device text, new_seq bigint) returns boolean
language sql immutable set search_path = '' as $$
  select case when old_device = new_device and old_seq is not null and new_seq is not null
    then new_seq >= old_seq
    else new_at > old_at or (new_at = old_at and old_gone is null) end
$$;

create function public.push_change(change jsonb) returns jsonb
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
      (owner_id, id, name, crop, land, hectares, planted_on, plants, plants_with_fruit, status, border, added_at, changed_at, device, seq)
    values
      (me, row_id, d ->> 'name', d ->> 'crop', d ->> 'land', (d ->> 'hectares')::double precision,
       (d ->> 'planted_on')::timestamptz, (d ->> 'plants')::integer, (d ->> 'plants_with_fruit')::integer,
       d ->> 'status', coalesce(d -> 'border', '[]'), (d ->> 'added_at')::timestamptz, made, phone, place)
    on conflict (owner_id, id) do update set
      name = excluded.name, crop = excluded.crop, land = excluded.land, hectares = excluded.hectares,
      planted_on = excluded.planted_on, plants = excluded.plants, plants_with_fruit = excluded.plants_with_fruit,
      status = excluded.status, border = excluded.border, device = excluded.device, seq = excluded.seq,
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

-- A batch. One bad change does not stop the others. The answer has the same
-- order: {"ok": true, "row": {...}} or {"ok": false, "code": "23514"}.
create function public.push_changes(changes jsonb) returns jsonb
language plpgsql security invoker set search_path = '' as $$
declare
  change jsonb;
  answers jsonb := '[]';
begin
  if auth.uid() is null then
    raise exception 'not signed in' using errcode = '42501';
  end if;
  if jsonb_typeof(changes) <> 'array' or jsonb_array_length(changes) > 50 then
    raise exception 'send 1 to 50 changes' using errcode = '22023';
  end if;
  for change in select value from jsonb_array_elements(changes) loop
    begin
      answers := answers || jsonb_build_array(jsonb_build_object('ok', true, 'row', public.push_change(change)));
    exception when others then
      -- Only the code: a message could hold the farmer's data.
      answers := answers || jsonb_build_array(jsonb_build_object('ok', false, 'code', sqlstate));
    end;
  end loop;
  return answers;
end $$;

revoke all on function public.push_change(jsonb), public.push_changes(jsonb), public.stamp_row(),
  public.change_wins(timestamptz, text, bigint, timestamptz, timestamptz, text, bigint) from public, anon, authenticated;
grant execute on function public.push_change(jsonb), public.push_changes(jsonb),
  public.change_wins(timestamptz, text, bigint, timestamptz, timestamptz, text, bigint) to authenticated;

-- ----------------------------------------------------------------- photos

-- The pictures are at Cloudinary, in the folder nff/<owner_id>. They are
-- "authenticated" there: nobody can open one without a signed link.
--
-- The secret of Cloudinary is in the vault of this database and never leaves
-- it. supabase/tools/setup.mjs puts it there. The app gets a signature for one
-- photo at a time, and only for a photo of its own.

create schema private;
revoke all on schema private from public, anon, authenticated;

create function private.cloudinary(what text) returns text
language plpgsql stable security definer set search_path = '' as $$
declare
  found_value text;
begin
  select decrypted_secret into found_value from vault.decrypted_secrets where name = what;
  if found_value is null then
    raise exception 'photos are not set up' using errcode = '55000';
  end if;
  return found_value;
end $$;

-- Cloudinary wants the values in the order of their names, then the secret.
create function private.sign(params text) returns text
language sql stable security definer set search_path = '' as $$
  select encode(extensions.digest(params || private.cloudinary('cloudinary_api_secret'), 'sha1'), 'hex')
$$;

revoke all on function private.cloudinary(text), private.sign(text) from public, anon, authenticated;

-- Stops when the photo is not one of the user's own.
create function private.own_photo(photo_id text) returns text
language plpgsql stable security definer set search_path = '' as $$
declare
  me uuid := auth.uid();
begin
  if me is null or not exists (
    select 1 from public.photos p where p.owner_id = me and p.id = photo_id and p.deleted_at is null
  ) or photo_id !~ '^[A-Za-z0-9_-]{1,80}$' then
    raise exception 'not your photo' using errcode = '42501';
  end if;
  return 'nff/' || me || '/' || photo_id;
end $$;

revoke all on function private.own_photo(text) from public, anon, authenticated;

-- The form fields for one upload. Cloudinary accepts them for one hour.
-- overwrite=false makes sending twice harmless, and Cloudinary shrinks what
-- is bigger than the app should send.
create function public.photo_upload_ticket(photo_id text) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  public_id text := private.own_photo(photo_id);
  stamp text := floor(extract(epoch from clock_timestamp()))::bigint::text;
  formats constant text := 'jpg,png,webp';
  shrink constant text := 'c_limit,h_1280,w_1280';
begin
  return jsonb_build_object(
    'cloud_name', private.cloudinary('cloudinary_cloud_name'),
    'fields', jsonb_build_object(
      'allowed_formats', formats,
      'overwrite', 'false',
      'public_id', public_id,
      'timestamp', stamp,
      'transformation', shrink,
      'type', 'authenticated',
      'api_key', private.cloudinary('cloudinary_api_key'),
      'signature', private.sign('allowed_formats=' || formats || '&overwrite=false&public_id=' || public_id
        || '&timestamp=' || stamp || '&transformation=' || shrink || '&type=authenticated')));
end $$;

-- A link to one photo that works for ten minutes.
create function public.photo_download_link(photo_id text) returns text
language plpgsql security definer set search_path = '' as $$
declare
  public_id text := private.own_photo(photo_id);
  now_s bigint := floor(extract(epoch from clock_timestamp()))::bigint;
  params text := 'expires_at=' || (now_s + 600) || '&format=jpg&public_id=' || public_id
    || '&timestamp=' || now_s || '&type=authenticated';
begin
  return 'https://api.cloudinary.com/v1_1/' || private.cloudinary('cloudinary_cloud_name') || '/image/download?'
    || replace(params, '/', '%2F') || '&api_key=' || private.cloudinary('cloudinary_api_key')
    || '&signature=' || private.sign(params);
end $$;

revoke all on function public.photo_upload_ticket(text), public.photo_download_link(text) from public, anon, authenticated;
grant execute on function public.photo_upload_ticket(text), public.photo_download_link(text) to authenticated;
