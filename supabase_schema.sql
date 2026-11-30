-- NEXLIX V2.0 Supabase starter schema
-- Run in Supabase SQL Editor after creating a new project.
-- Security model: authenticated users can read their company data;
-- Admin-only writes/approvals should be enforced with RLS and trusted server-side logic.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  role text not null check (role in ('admin','staff','agent')),
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.business_units (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  parent_company text not null default 'NEXLIX',
  created_at timestamptz not null default now()
);

create table if not exists public.sales (
  id uuid primary key default gen_random_uuid(),
  business_unit_id uuid references public.business_units(id),
  created_by uuid references public.profiles(id),
  agent_id uuid references public.profiles(id),
  sale_date date not null default current_date,
  product text not null,
  quantity integer not null check (quantity > 0),
  unit_price numeric(12,2) not null check (unit_price >= 0),
  payment_method text,
  created_at timestamptz not null default now()
);

create table if not exists public.inventory (
  id uuid primary key default gen_random_uuid(),
  business_unit_id uuid references public.business_units(id),
  sku text,
  product text not null,
  quantity integer not null default 0,
  reorder_level integer not null default 0,
  updated_at timestamptz not null default now()
);

create table if not exists public.expenses (
  id uuid primary key default gen_random_uuid(),
  business_unit_id uuid references public.business_units(id),
  created_by uuid references public.profiles(id),
  expense_date date not null default current_date,
  category text not null,
  amount numeric(12,2) not null check (amount >= 0),
  description text,
  created_at timestamptz not null default now()
);

create table if not exists public.agent_commissions (
  id uuid primary key default gen_random_uuid(),
  agent_id uuid not null references public.profiles(id),
  sale_id uuid references public.sales(id) on delete set null,
  product text not null,
  bottles integer not null check (bottles > 0),
  rate_per_bottle numeric(12,2) not null default 8.00 check (rate_per_bottle = 8.00),
  amount numeric(12,2) generated always as (bottles * rate_per_bottle) stored,
  status text not null default 'pending' check (status in ('pending','approved','paid','rejected')),
  approved_by uuid references public.profiles(id),
  approved_at timestamptz,
  paid_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid references public.profiles(id),
  action text not null,
  table_name text,
  record_id uuid,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

insert into public.business_units(name) values ('HANKZ PARFUM')
on conflict (name) do nothing;

-- Enable RLS. Policies below are a safe baseline for authenticated access.
alter table public.profiles enable row level security;
alter table public.business_units enable row level security;
alter table public.sales enable row level security;
alter table public.inventory enable row level security;
alter table public.expenses enable row level security;
alter table public.agent_commissions enable row level security;
alter table public.audit_logs enable row level security;

-- Profile: users can read their own profile. Admin bootstrap and role assignment
-- should be done manually in Supabase dashboard by the project owner.
create policy "read own profile" on public.profiles
for select to authenticated using (id = auth.uid());

create policy "authenticated read business units" on public.business_units
for select to authenticated using (true);

-- Restrictive starter policies: records visible only to authenticated users.
-- Refine these policies before inviting staff/agents to production.
create policy "authenticated read sales" on public.sales
for select to authenticated using (true);
create policy "authenticated insert sales" on public.sales
for insert to authenticated with check (created_by = auth.uid());
create policy "authenticated read inventory" on public.inventory
for select to authenticated using (true);
create policy "authenticated read expenses" on public.expenses
for select to authenticated using (true);
create policy "authenticated insert expenses" on public.expenses
for insert to authenticated with check (created_by = auth.uid());
create policy "agent read own commissions" on public.agent_commissions
for select to authenticated using (agent_id = auth.uid());
create policy "authenticated insert own commission" on public.agent_commissions
for insert to authenticated with check (agent_id = auth.uid());
create policy "read own audit logs" on public.audit_logs
for select to authenticated using (actor_id = auth.uid());

-- IMPORTANT:
-- Do not expose the Supabase service_role key in index.html.
-- Admin approval/payment policies must be added only after role claims are configured.
