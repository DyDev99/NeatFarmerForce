-- The photo of the farmer. Its id is in the profile: settings 'profile' has
-- {"photo": "<id>"}. The picture is at Cloudinary like the photos of work, in
-- the folder of the user, so the same two functions sign for it.

-- Stops when the photo is not one of the user's own.
create or replace function private.own_photo(photo_id text) returns text
language plpgsql stable security definer set search_path = '' as $$
declare
  me uuid := auth.uid();
begin
  if me is null or photo_id is null or photo_id !~ '^[A-Za-z0-9_-]{1,80}$' or not (
    exists (select 1 from public.photos p where p.owner_id = me and p.id = photo_id and p.deleted_at is null)
    or exists (select 1 from public.settings s where s.owner_id = me and s.id = 'profile' and s.data ->> 'photo' = photo_id)
  ) then
    raise exception 'not your photo' using errcode = '42501';
  end if;
  return 'nff/' || me || '/' || photo_id;
end $$;
