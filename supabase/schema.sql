-- الصق هذا الملف كاملاً في Supabase → SQL Editor ثم Run.

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  name text not null default 'مستخدم',
  handle text not null unique,
  bio text not null default '',
  color_value bigint not null default 4285152752,
  created_at timestamptz not null default now()
);

create table public.posts (
  id uuid primary key default gen_random_uuid(),
  author_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  text text not null check (char_length(text) between 1 and 280),
  image_url text,
  created_at timestamptz not null default now()
);

create table public.likes (
  post_id uuid not null references public.posts(id) on delete cascade,
  user_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  primary key (post_id, user_id)
);

-- إنشاء الملف الشخصي تلقائياً عند التسجيل
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
declare h text;
begin
  h := lower(coalesce(nullif(new.raw_user_meta_data->>'handle',''), split_part(new.email,'@',1)));
  if exists (select 1 from public.profiles where handle = h) then
    h := h || floor(random()*1000)::int::text;
  end if;
  insert into public.profiles (id, name, handle, color_value)
  values (new.id,
          coalesce(nullif(new.raw_user_meta_data->>'name',''), 'مستخدم'),
          h,
          coalesce((new.raw_user_meta_data->>'color')::bigint, 4285152752));
  return new;
end $$;

create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

-- عرض الخلاصة (يراعي صلاحيات المستخدم)
create or replace view public.posts_feed with (security_invoker = true) as
select p.id, p.text, p.image_url, p.created_at,
       pr.id as author_id, pr.name as author_name,
       pr.handle as author_handle, pr.color_value as author_color,
       (select count(*) from public.likes l where l.post_id = p.id)::int as like_count,
       0 as comment_count,
       exists (select 1 from public.likes l
               where l.post_id = p.id and l.user_id = auth.uid()) as liked_by_me
from public.posts p
join public.profiles pr on pr.id = p.author_id;

grant select on public.posts_feed to authenticated;

-- الأمان (RLS)
alter table public.profiles enable row level security;
alter table public.posts enable row level security;
alter table public.likes enable row level security;

create policy "profiles read" on public.profiles for select to authenticated using (true);
create policy "profiles update own" on public.profiles for update to authenticated
  using (id = auth.uid()) with check (id = auth.uid());

create policy "posts read" on public.posts for select to authenticated using (true);
create policy "posts insert own" on public.posts for insert to authenticated
  with check (author_id = auth.uid());
create policy "posts delete own" on public.posts for delete to authenticated
  using (author_id = auth.uid());

create policy "likes read" on public.likes for select to authenticated using (true);
create policy "likes insert own" on public.likes for insert to authenticated
  with check (user_id = auth.uid());
create policy "likes delete own" on public.likes for delete to authenticated
  using (user_id = auth.uid());
