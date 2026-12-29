-- Capital Guide Supabase setup
-- Paste this whole file into Supabase SQL Editor and run it once.
-- It is safe to run again if a previous attempt stopped halfway.

create extension if not exists pgcrypto;

do $$
begin
  if not exists (select 1 from pg_type where typname = 'user_role') then
    create type public.user_role as enum ('user', 'admin', 'advisor');
  end if;

  if not exists (select 1 from pg_type where typname = 'risk_profile_type') then
    create type public.risk_profile_type as enum (
      'conservative',
      'moderate',
      'aggressive'
    );
  end if;

  if not exists (select 1 from pg_type where typname = 'instrument_type') then
    create type public.instrument_type as enum (
      'equity',
      'mutual_fund',
      'gold',
      'government_scheme',
      'debt_fund'
    );
  end if;

  if not exists (select 1 from pg_type where typname = 'transaction_type') then
    create type public.transaction_type as enum ('buy', 'sell');
  end if;
end $$;

create table if not exists public.user_profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text not null unique,
  full_name text not null,
  phone text,
  role public.user_role not null default 'user',
  avatar_url text,
  age_group text,
  monthly_income numeric(12, 2),
  savings_range text,
  investment_horizon text,
  financial_goals text[],
  risk_tolerance text,
  investment_knowledge text,
  investment_capacity text,
  risk_score integer not null default 0,
  risk_profile public.risk_profile_type,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.financial_instruments (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  symbol text unique,
  instrument_type public.instrument_type not null,
  description text,
  current_price numeric(12, 2),
  expected_return numeric(5, 2),
  risk_rating integer check (risk_rating between 1 and 5),
  min_investment numeric(12, 2),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.user_portfolios (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.user_profiles(id) on delete cascade,
  instrument_id uuid not null references public.financial_instruments(id) on delete cascade,
  quantity numeric(12, 4) not null,
  average_buy_price numeric(12, 2) not null,
  current_value numeric(12, 2),
  profit_loss numeric(12, 2),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(user_id, instrument_id)
);

create table if not exists public.investment_recommendations (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.user_profiles(id) on delete cascade,
  instrument_id uuid not null references public.financial_instruments(id) on delete cascade,
  recommended_allocation numeric(5, 2),
  rationale text,
  priority integer not null default 1,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.user_profiles(id) on delete cascade,
  instrument_id uuid not null references public.financial_instruments(id) on delete cascade,
  transaction_type public.transaction_type not null,
  quantity numeric(12, 4) not null,
  price numeric(12, 2) not null,
  total_amount numeric(12, 2) not null,
  transaction_date timestamptz not null default now(),
  created_at timestamptz not null default now()
);

create index if not exists idx_user_profiles_risk_profile
  on public.user_profiles(risk_profile);

create index if not exists idx_financial_instruments_type
  on public.financial_instruments(instrument_type);

create index if not exists idx_user_portfolios_user_id
  on public.user_portfolios(user_id);

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.user_profiles (
    id,
    email,
    full_name,
    phone,
    role,
    avatar_url
  )
  values (
    new.id,
    coalesce(new.email, ''),
    coalesce(new.raw_user_meta_data->>'full_name', split_part(coalesce(new.email, ''), '@', 1), 'User'),
    new.raw_user_meta_data->>'phone',
    coalesce((new.raw_user_meta_data->>'role')::public.user_role, 'user'),
    new.raw_user_meta_data->>'avatar_url'
  )
  on conflict (id) do update
  set
    email = excluded.email,
    full_name = excluded.full_name,
    phone = coalesce(excluded.phone, public.user_profiles.phone),
    avatar_url = coalesce(excluded.avatar_url, public.user_profiles.avatar_url),
    updated_at = now();

  return new;
end;
$$;

create or replace function public.update_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

alter table public.user_profiles enable row level security;
alter table public.financial_instruments enable row level security;
alter table public.user_portfolios enable row level security;
alter table public.investment_recommendations enable row level security;
alter table public.transactions enable row level security;

drop policy if exists "users_manage_own_user_profiles" on public.user_profiles;
create policy "users_manage_own_user_profiles"
on public.user_profiles
for all
to authenticated
using (id = auth.uid())
with check (id = auth.uid());

drop policy if exists "public_can_read_financial_instruments" on public.financial_instruments;
create policy "public_can_read_financial_instruments"
on public.financial_instruments
for select
to anon, authenticated
using (true);

drop policy if exists "admin_manage_financial_instruments" on public.financial_instruments;
create policy "admin_manage_financial_instruments"
on public.financial_instruments
for all
to authenticated
using (
  exists (
    select 1
    from public.user_profiles up
    where up.id = auth.uid()
      and up.role = 'admin'
  )
)
with check (
  exists (
    select 1
    from public.user_profiles up
    where up.id = auth.uid()
      and up.role = 'admin'
  )
);

drop policy if exists "users_manage_own_portfolios" on public.user_portfolios;
create policy "users_manage_own_portfolios"
on public.user_portfolios
for all
to authenticated
using (user_id = auth.uid())
with check (user_id = auth.uid());

drop policy if exists "users_manage_own_recommendations" on public.investment_recommendations;
create policy "users_manage_own_recommendations"
on public.investment_recommendations
for all
to authenticated
using (user_id = auth.uid())
with check (user_id = auth.uid());

drop policy if exists "users_manage_own_transactions" on public.transactions;
create policy "users_manage_own_transactions"
on public.transactions
for all
to authenticated
using (user_id = auth.uid())
with check (user_id = auth.uid());

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

drop trigger if exists update_user_profiles_updated_at on public.user_profiles;
create trigger update_user_profiles_updated_at
before update on public.user_profiles
for each row execute function public.update_updated_at();

drop trigger if exists update_financial_instruments_updated_at on public.financial_instruments;
create trigger update_financial_instruments_updated_at
before update on public.financial_instruments
for each row execute function public.update_updated_at();

drop trigger if exists update_portfolios_updated_at on public.user_portfolios;
create trigger update_portfolios_updated_at
before update on public.user_portfolios
for each row execute function public.update_updated_at();

insert into public.user_profiles (id, email, full_name)
select
  id,
  coalesce(email, ''),
  coalesce(raw_user_meta_data->>'full_name', split_part(coalesce(email, ''), '@', 1), 'User')
from auth.users
on conflict (id) do nothing;
