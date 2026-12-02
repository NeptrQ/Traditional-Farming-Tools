-- Archive dump made 2026-12-02 15:30 UTC
-- Your schemas, tables, functions, policies, triggers, grants and rows, plus storage bucket settings and policies.
-- No user accounts, no keys, no photo files. Email columns are replaced with placeholders.
begin;
set local check_function_bodies = off;
set local search_path = public, extensions;

create extension if not exists pgcrypto with schema extensions;
create extension if not exists "uuid-ossp" with schema extensions;

CREATE OR REPLACE FUNCTION public.is_reviewer()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select exists (select 1 from public.reviewers where user_id = (select auth.uid()));
$function$
;

CREATE OR REPLACE FUNCTION public.review_entry(entry_id uuid, decision text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if not public.is_reviewer() then
    return false;
  end if;
  if decision not in ('published', 'returned') then
    return false;
  end if;
  update public.entries set status = decision
    where id = entry_id and status = 'pending';
  return found;
end;
$function$
;

create table public.entries (
  id uuid default gen_random_uuid() not null,
  created_at timestamp with time zone default now() not null,
  owner uuid not null,
  title text not null,
  description text not null,
  contributor text not null,
  place text not null,
  photo_url text,
  status text default 'pending'::text not null,
  constraint entries_pkey PRIMARY KEY (id)
);

create table public.reviewers (
  user_id uuid not null,
  constraint reviewers_pkey PRIMARY KEY (user_id)
);

insert into public.entries (id, created_at, owner, title, description, contributor, place, photo_url, status) overriding system value select id, created_at, owner, title, description, contributor, place, photo_url, status from json_populate_recordset(null::public.entries, E'[{"id":"85cdcf95-729d-47e0-a9c5-6164438624f9","created_at":"2026-10-06T07:21:35.345905+00:00","owner":"1ade3fe0-584c-4c43-bd49-fa8bee7241b9","title":"Feet","description":"j","contributor":"me@gmail.com","place":"pp","photo_url":"https://ujvfapzidqfgzjlposyd.supabase.co/storage/v1/object/public/photos/1ade3fe0-584c-4c43-bd49-fa8bee7241b9/1791271294393.jpg","status":"published"}, 
 {"id":"411c610e-97ae-493d-ad64-359508be7f01","created_at":"2026-10-06T07:22:17.218125+00:00","owner":"1ade3fe0-584c-4c43-bd49-fa8bee7241b9","title":"j","description":"kj","contributor":"m","place":"m","photo_url":"https://ujvfapzidqfgzjlposyd.supabase.co/storage/v1/object/public/photos/1ade3fe0-584c-4c43-bd49-fa8bee7241b9/1791271336475.png","status":"published"}, 
 {"id":"32d34b77-afcb-4088-b953-e77204e160b6","created_at":"2026-09-25T07:29:59.514987+00:00","owner":"83fe6f35-7196-4b75-90d6-0fa46f364e7f","title":"នឹម (Yoke)","description":"ឧបករណ៍ធ្វើពីឈើ ដែលប្រើសម្រាប់ដាក់លើកករបស់សត្វគោ ឬក្របីពីរក្បាល ដើម្បីទាញនង្គ័ល រនាស់ ឬរទេះ។","contributor":"ជីតា និង ជីដូនរបស់ខ្ញុំ","place":"ខេត្តកំពង់ចាម ប្រទេសកម្ពុជា","photo_url":"https://upload.wikimedia.org/wikipedia/commons/thumb/6/6f/Plough_and_yoke.jpg/640px-Plough_and_yoke.jpg","status":"published"}, 
 {"id":"6ebe1471-9f6d-4014-a291-2b817f0b5755","created_at":"2026-09-25T07:29:59.514987+00:00","owner":"83fe6f35-7196-4b75-90d6-0fa46f364e7f","title":"កណ្ដៀវ (Sickle)","description":"ឧបករណ៍កសិកម្មបុរាណដែលមានដងឈើ និងផ្លែកោងមានធ្មេញល្អិត ប្រើសម្រាប់ច្រូតកាត់ស្រូវ និងស្មៅ។","contributor":"ជីតា និង ជីដូនរបស់ខ្ញុំ","place":"ខេត្តកំពង់ចាម ប្រទេសកម្ពុជា","photo_url":"https://upload.wikimedia.org/wikipedia/commons/thumb/1/14/Sickle_%28PSF%29.png/640px-Sickle_%28PSF%29.png","status":"published"}, 
 {"id":"eb2d63ea-1ac0-4570-8d54-3f98ab3ccdd5","created_at":"2026-09-25T07:29:59.514987+00:00","owner":"83fe6f35-7196-4b75-90d6-0fa46f364e7f","title":"នង្គ័ល (Plough)","description":"ឧបករណ៍ធ្វើពីឈើមានផ្លែដែកមុត ប្រើសម្រាប់ភ្ជួររាស់ដីស្រែឱ្យផុស និងត្រឡប់ដីមុនពេលព្រោះឬស្ទូង។","contributor":"ជីតា និង ជីដូនរបស់ខ្ញុំ","place":"ខេត្តកំពង់ចាម ប្រទេសកម្ពុជា","photo_url":"https://upload.wikimedia.org/wikipedia/commons/thumb/c/c5/Cambodian_oxen_plowing_rice_field.jpg/640px-Cambodian_oxen_plowing_rice_field.jpg","status":"published"}, 
 {"id":"9d3d4295-8105-42a3-aecd-a85e073dcbbf","created_at":"2026-09-25T07:29:59.514987+00:00","owner":"83fe6f35-7196-4b75-90d6-0fa46f364e7f","title":"រនាស់ (Harrow)","description":"ឧបករណ៍ដែលមានធ្មេញឈើ ឬដែកជាជួរ ប្រើសម្រាប់រាស់បំបែកដីដុំៗឱ្យល្អិត និងពង្រាបដីស្រែឱ្យរាបស្មើ។","contributor":"ជីតា និង ជីដូនរបស់ខ្ញុំ","place":"ខេត្តកំពង់ចាម ប្រទេសកម្ពុជា","photo_url":"https://upload.wikimedia.org/wikipedia/commons/thumb/8/87/Harrowing_rice_fields.jpg/640px-Harrowing_rice_fields.jpg","status":"published"}, 
 {"id":"c9626540-ffae-4c24-b7c0-964d76d5287a","created_at":"2026-09-25T07:29:59.514987+00:00","owner":"83fe6f35-7196-4b75-90d6-0fa46f364e7f","title":"ត្បាល់ជាន់ (Foot Mortar)","description":"ត្បាល់បុរាណដែលប្រើកម្លាំងជើងជាន់ដងឈើឱ្យក្បាលត្បាល់ធ្លាក់បុកស្រូវ ដើម្បីកិនយកអង្ករ ឬបុកម្សៅ។","contributor":"ជីតា និង ជីដូនរបស់ខ្ញុំ","place":"ខេត្តកំពង់ចាម ប្រទេសកម្ពុជា","photo_url":"https://upload.wikimedia.org/wikipedia/commons/thumb/0/07/Mortar_and_pestle_Cambodia.jpg/640px-Mortar_and_pestle_Cambodia.jpg","status":"published"}, 
 {"id":"eb83aca9-f2c7-4030-8233-1528a4bad8a1","created_at":"2026-09-25T07:29:59.514987+00:00","owner":"83fe6f35-7196-4b75-90d6-0fa46f364e7f","title":"រហាត់បក់ស្រូវ (Winnowing Fan)","description":"ឧបករណ៍ប្រើសម្រាប់បក់កង្ហារយកកំទេចកំទី ធ្យូង ឬគ្រាប់ស្រូវស្កកចេញពីគ្រាប់ស្រូវពេញ។","contributor":"ជីតា និង ជីដូនរបស់ខ្ញុំ","place":"ខេត្តកំពង់ចាម ប្រទេសកម្ពុជា","photo_url":"https://upload.wikimedia.org/wikipedia/commons/thumb/9/90/Winnowing_fan.jpg/640px-Winnowing_fan.jpg","status":"published"}, 
 {"id":"ee098f5c-1ef6-4437-b4a2-33b55c6c6b8c","created_at":"2026-09-25T07:29:59.514987+00:00","owner":"83fe6f35-7196-4b75-90d6-0fa46f364e7f","title":"ស្នប់បាចទឹក / ធុងបាចទឹក (Water Scoop)","description":"ឧបករណ៍ធ្វើពីឫស្សី ឬដែកសម្រាប់ទាញបាចទឹកពីប្រឡាយចូលក្នុងស្រែនៅពេលខ្វះខាតទឹក។","contributor":"ជីតា និង ជីដូនរបស់ខ្ញុំ","place":"ខេត្តកំពង់ចាម ប្រទេសកម្ពុជា","photo_url":"https://upload.wikimedia.org/wikipedia/commons/thumb/8/8f/Water_scoop_irrigation.jpg/640px-Water_scoop_irrigation.jpg","status":"published"}, 
 {"id":"f9f10673-a658-4fc3-ba1b-7484fb3ecb8e","created_at":"2026-09-25T07:29:59.514987+00:00","owner":"83fe6f35-7196-4b75-90d6-0fa46f364e7f","title":"កញ្ជើ (Harvest Basket)","description":"ប្រដាប់ត្បាញពីបន្ទះឫស្សីរាងមូល មានមាត់ធំ ប្រើសម្រាប់ដាក់ស្រូវ គ្រាប់ធញ្ញជាតិ ឬផ្លែឈើក្នុងពេលប្រមូលផល។","contributor":"ជីតា និង ជីដូនរបស់ខ្ញុំ","place":"ខេត្តកំពង់ចាម ប្រទេសកម្ពុជា","photo_url":"https://upload.wikimedia.org/wikipedia/commons/thumb/a/a2/Bamboo_basket_harvest.jpg/640px-Bamboo_basket_harvest.jpg","status":"published"}, 
 {"id":"bf0c1446-0df4-46a2-9a6a-40f2026ee145","created_at":"2026-09-25T07:29:59.514987+00:00","owner":"83fe6f35-7196-4b75-90d6-0fa46f364e7f","title":"ជង្រុកស្រូវ (Paddy Granary)","description":"សំណង់ឈើ ឬកន្លែងសម្រាប់ស្តុកទុកស្រូវក្រោយពេលប្រមូលផលឱ្យមានសុវត្ថិភាពពីទឹកភ្លៀង និងសត្វល្អិត។","contributor":"ជីតា និង ជីដូនរបស់ខ្ញុំ","place":"ខេត្តកំពង់ចាម ប្រទេសកម្ពុជា","photo_url":"https://upload.wikimedia.org/wikipedia/commons/thumb/d/d3/Traditional_rice_barn.jpg/640px-Traditional_rice_barn.jpg","status":"published"}, 
 {"id":"ab7261a3-5414-49f4-bd8e-dbc77eb208f9","created_at":"2026-09-25T07:29:59.514987+00:00","owner":"83fe6f35-7196-4b75-90d6-0fa46f364e7f","title":"រទេះគោ (Ox Cart)","description":"មធ្យោបាយដឹកជញ្ជូនបុរាណទាញដោយគោ ឬក្របី ប្រើសម្រាប់ដឹកស្រូវ ចំបើង ជី និងកសិផលផ្សេងៗពីស្រែមកផ្ទះ។","contributor":"ជីតា និង ជីដូនរបស់ខ្ញុំ","place":"ខេត្តកំពង់ចាម ប្រទេសកម្ពុជា","photo_url":"https://upload.wikimedia.org/wikipedia/commons/thumb/7/7b/Ox_cart_Cambodia.jpg/640px-Ox_cart_Cambodia.jpg","status":"published"}, 
 {"id":"2baf5b53-82ba-414f-9e29-6a5663abec56","created_at":"2026-11-19T14:21:47.11427+00:00","owner":"0216d6a9-2738-4f61-a5d5-6ae9fb06710f","title":"ពូថៅ","description":"[Category: ភ្ជួររាស់ដី (Soil Preparation)]\\n\\nាសដថងហញក","contributor":"ដថងហញ","place":"ដថងហញ","photo_url":"https://ujvfapzidqfgzjlposyd.supabase.co/storage/v1/object/public/photos/0216d6a9-2738-4f61-a5d5-6ae9fb06710f/51bed840-a18e-4810-b772-c6906609a1ca.png","status":"pending"}]');

insert into public.reviewers (user_id) overriding system value select user_id from json_populate_recordset(null::public.reviewers, '[{"user_id":"83fe6f35-7196-4b75-90d6-0fa46f364e7f"}]');

alter table public.entries add constraint title_length_check CHECK (((char_length(TRIM(BOTH FROM title)) > 0) AND (char_length(TRIM(BOTH FROM title)) <= 200))) NOT VALID;
alter table public.entries add constraint description_length_check CHECK (((char_length(TRIM(BOTH FROM description)) > 0) AND (char_length(TRIM(BOTH FROM description)) <= 3000))) NOT VALID;
alter table public.entries add constraint contributor_not_empty CHECK ((char_length(TRIM(BOTH FROM contributor)) > 0)) NOT VALID;
alter table public.entries add constraint place_not_empty CHECK ((char_length(TRIM(BOTH FROM place)) > 0)) NOT VALID;
alter table public.entries add constraint entries_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'published'::text, 'returned'::text]))) NOT VALID;
alter table public.entries add constraint entries_owner_fkey FOREIGN KEY (owner) REFERENCES auth.users(id) NOT VALID;
alter table public.reviewers add constraint reviewers_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) NOT VALID;

alter table public.entries enable row level security;
alter table public.reviewers enable row level security;

drop policy if exists "anyone can read published entries" on public.entries;
create policy "anyone can read published entries" on public.entries as PERMISSIVE for SELECT to public
  using (((status = 'published'::text) OR (( SELECT auth.uid() AS uid) = owner) OR ( SELECT is_reviewer() AS is_reviewer)));

drop policy if exists "owners add their own entries" on public.entries;
create policy "owners add their own entries" on public.entries as PERMISSIVE for INSERT to authenticated
  with check (((( SELECT auth.uid() AS uid) = owner) AND (status = 'pending'::text)));

drop policy if exists "owners delete their own entries" on public.entries;
create policy "owners delete their own entries" on public.entries as PERMISSIVE for DELETE to public
  using ((auth.uid() = owner));

drop policy if exists "owners edit their own entries" on public.entries;
create policy "owners edit their own entries" on public.entries as PERMISSIVE for UPDATE to authenticated
  using ((( SELECT auth.uid() AS uid) = owner))
  with check (((( SELECT auth.uid() AS uid) = owner) AND ((status = 'pending'::text) OR ( SELECT is_reviewer() AS is_reviewer))));

drop policy if exists "contributors delete their own photos" on storage.objects;
create policy "contributors delete their own photos" on storage.objects as PERMISSIVE for DELETE to authenticated
  using (((bucket_id = 'photos'::text) AND ((storage.foldername(name))[1] = ( SELECT (auth.uid())::text AS uid))));

drop policy if exists "contributors upload into their own folder" on storage.objects;
create policy "contributors upload into their own folder" on storage.objects as PERMISSIVE for INSERT to authenticated
  with check (((bucket_id = 'photos'::text) AND ((storage.foldername(name))[1] = ( SELECT (auth.uid())::text AS uid))));

revoke all on table public.entries from anon, authenticated;
grant delete, insert, maintain, references, select, trigger, truncate, update on table public.entries to anon;
grant delete, insert, maintain, references, select, trigger, truncate, update on table public.entries to authenticated;
revoke all on table public.reviewers from anon, authenticated;
grant delete, insert, maintain, references, select, trigger, truncate, update on table public.reviewers to anon;
grant delete, insert, maintain, references, select, trigger, truncate, update on table public.reviewers to authenticated;

revoke all on function is_reviewer() from public, anon, authenticated;
grant execute on function is_reviewer() to public;
grant execute on function is_reviewer() to anon;
grant execute on function is_reviewer() to authenticated;
revoke all on function review_entry(uuid,text) from public, anon, authenticated;
grant execute on function review_entry(uuid,text) to authenticated;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values ('photos', 'photos', 't', '5242880', '{image/jpeg,image/png,image/webp}') on conflict (id) do nothing;

commit;



here
