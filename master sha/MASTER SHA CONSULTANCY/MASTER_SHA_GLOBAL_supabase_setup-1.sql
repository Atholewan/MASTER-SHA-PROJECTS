-- MASTER SHA GLOBAL: Supabase database setup
-- Run this entire script in Supabase Dashboard > SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table if not exists public.enquiries (
  id uuid primary key default gen_random_uuid(),
  full_name text not null check (char_length(full_name) between 2 and 100),
  email text not null check (char_length(email) <= 254),
  phone text not null check (char_length(phone) between 7 and 30),
  study_level text not null check (char_length(study_level) between 2 and 40),
  preferred_university text not null check (char_length(preferred_university) between 2 and 150),
  message text not null default '' check (char_length(message) <= 3000),
  status text not null default 'new' check (status in ('new','contacted','closed')),
  created_at timestamptz not null default now()
);

create table if not exists public.reviews (
  id uuid primary key default gen_random_uuid(),
  display_name text not null check (char_length(display_name) between 2 and 70),
  course text not null default '' check (char_length(course) <= 100),
  rating smallint not null check (rating between 1 and 5),
  review_text text not null check (char_length(review_text) between 15 and 1000),
  consent boolean not null default false check (consent = true),
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  created_at timestamptz not null default now(),
  approved_at timestamptz
);

alter table public.admin_users enable row level security;
alter table public.enquiries enable row level security;
alter table public.reviews enable row level security;

-- Security-definer helper avoids recursive RLS when checking admin membership.
create or replace function public.is_master_sha_admin()
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.admin_users a where a.user_id = (select auth.uid()));
$$;
revoke all on function public.is_master_sha_admin() from public;
grant execute on function public.is_master_sha_admin() to authenticated;

-- Remove policies on re-run to keep setup repeatable.
drop policy if exists "admin can read own admin record" on public.admin_users;
drop policy if exists "public can submit enquiries" on public.enquiries;
drop policy if exists "admins manage enquiries" on public.enquiries;
drop policy if exists "public can submit reviews" on public.reviews;
drop policy if exists "public can read approved reviews" on public.reviews;
drop policy if exists "admins manage reviews" on public.reviews;

create policy "admin can read own admin record" on public.admin_users
for select to authenticated using (user_id = (select auth.uid()));

create policy "public can submit enquiries" on public.enquiries
for insert to anon, authenticated with check (status = 'new');
create policy "admins manage enquiries" on public.enquiries
for all to authenticated using (public.is_master_sha_admin()) with check (public.is_master_sha_admin());

create policy "public can submit reviews" on public.reviews
for insert to anon, authenticated with check (status = 'pending' and consent = true and approved_at is null);
create policy "public can read approved reviews" on public.reviews
for select to anon, authenticated using (status = 'approved');
create policy "admins manage reviews" on public.reviews
for all to authenticated using (public.is_master_sha_admin()) with check (public.is_master_sha_admin());

grant usage on schema public to anon, authenticated;
grant insert on public.enquiries to anon, authenticated;
grant select, insert on public.reviews to anon, authenticated;
grant select on public.admin_users to authenticated;
grant select, update, delete on public.enquiries to authenticated;
grant select, update, delete on public.reviews to authenticated;

-- IMPORTANT: create your first admin user in Supabase Authentication > Users,
-- then run the following separately, replacing the UUID with that user's ID:
-- insert into public.admin_users (user_id) values ('PASTE-AUTH-USER-UUID-HERE');
