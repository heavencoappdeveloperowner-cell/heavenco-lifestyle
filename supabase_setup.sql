-- Heavenco Lifestyle: run once in Supabase SQL Editor
create extension if not exists pgcrypto;

create table if not exists public.hl_profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  phone text unique not null,
  full_name text not null default 'ব্যবহারকারী',
  account_type text not null default 'general',
  role text not null default 'user' check (role in ('user','admin')),
  status text not null default 'trial' check (status in ('trial','pending','active','suspended','expired')),
  trial_started_at timestamptz not null default now(),
  trial_ends_at timestamptz not null default (now() + interval '7 days'),
  paid_until timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.hl_app_data (
  user_id uuid primary key references auth.users(id) on delete cascade,
  payload jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

create table if not exists public.hl_payment_requests (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  phone text not null,
  package_name text not null,
  amount numeric not null,
  payment_method text not null,
  payer_number text not null,
  transaction_id text not null,
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  created_at timestamptz not null default now(),
  reviewed_at timestamptz,
  reviewed_by uuid references auth.users(id)
);

create or replace function public.hl_is_admin()
returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.hl_profiles p where p.id=auth.uid() and p.role='admin'); $$;

create or replace function public.hl_can_use_app()
returns boolean language sql stable security definer set search_path=public
as $$ select exists(
  select 1 from public.hl_profiles p where p.id=auth.uid() and
  (p.role='admin' or (p.status in ('trial','pending') and now() < p.trial_ends_at) or (p.status='active' and p.paid_until > now()))
); $$;

create or replace function public.hl_new_user_profile()
returns trigger language plpgsql security definer set search_path=public
as $$
begin
  insert into public.hl_profiles(id,phone,full_name,account_type)
  values(
    new.id,
    coalesce(new.raw_user_meta_data->>'phone', new.phone, ''),
    coalesce(new.raw_user_meta_data->>'full_name','ব্যবহারকারী'),
    coalesce(new.raw_user_meta_data->>'account_type','general')
  )
  on conflict(id) do nothing;
  return new;
end; $$;
drop trigger if exists hl_auth_user_created on auth.users;
create trigger hl_auth_user_created after insert on auth.users for each row execute procedure public.hl_new_user_profile();

alter table public.hl_profiles enable row level security;
alter table public.hl_app_data enable row level security;
alter table public.hl_payment_requests enable row level security;

drop policy if exists "profile read self or admin" on public.hl_profiles;
create policy "profile read self or admin" on public.hl_profiles for select to authenticated using (id=auth.uid() or public.hl_is_admin());
drop policy if exists "profile update self safe or admin" on public.hl_profiles;
drop policy if exists "profile update admin only" on public.hl_profiles;
-- Only admins may update account role, trial dates, subscription status, or paid_until.
create policy "profile update admin only" on public.hl_profiles
for update to authenticated
using (public.hl_is_admin())
with check (public.hl_is_admin());

-- App data is only available while trial/subscription is valid (admin always allowed).
drop policy if exists "app data own active" on public.hl_app_data;
create policy "app data own active" on public.hl_app_data for all to authenticated using ((user_id=auth.uid() and public.hl_can_use_app()) or public.hl_is_admin()) with check ((user_id=auth.uid() and public.hl_can_use_app()) or public.hl_is_admin());

drop policy if exists "payment own insert" on public.hl_payment_requests;
create policy "payment own insert" on public.hl_payment_requests for insert to authenticated with check (user_id=auth.uid() and phone=(select phone from public.hl_profiles where id=auth.uid()));
drop policy if exists "payment own read or admin" on public.hl_payment_requests;
create policy "payment own read or admin" on public.hl_payment_requests for select to authenticated using (user_id=auth.uid() or public.hl_is_admin());
drop policy if exists "payment admin update" on public.hl_payment_requests;
create policy "payment admin update" on public.hl_payment_requests for update to authenticated using (public.hl_is_admin()) with check (public.hl_is_admin());

-- First admin promotion: run AFTER the owner has created an account in the app.
-- update public.hl_profiles set role='admin', status='active', paid_until='infinity' where phone='+8801349459394';
