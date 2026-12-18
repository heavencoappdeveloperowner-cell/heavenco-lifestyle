-- Heavenco Lifestyle: migrate existing Supabase project to mobile + password without SMS OTP
-- Run this once in Supabase SQL Editor AFTER the original setup SQL.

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
  on conflict(id) do update set
    phone=excluded.phone,
    full_name=excluded.full_name,
    account_type=excluded.account_type;
  return new;
end; $$;

-- Do not enable Supabase Phone provider. Keep Email provider enabled and turn OFF Confirm email.
-- App users enter their mobile number; the app converts it internally to a private login alias.
-- Never put a Supabase service_role/secret key in the app.
