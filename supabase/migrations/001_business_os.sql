-- =====================================================================
-- EziMyoli Productions — Business OS Schema
-- Projects, People (promoters/crew), Clients, Suppliers, Finance,
-- Accounting (double-entry), Assets, Documents
-- Idempotent — safe to run multiple times
-- =====================================================================

-- ═══════════════════════════════════════════════════════════════
-- SECTION A: ENUMS
-- ═══════════════════════════════════════════════════════════════

do $$ begin
  if not exists (select 1 from pg_type where typname = 'project_status') then
    create type project_status as enum ('lead','quoted','confirmed','production','event','wrap','invoiced','paid','cancelled');
  end if;
  if not exists (select 1 from pg_type where typname = 'project_type') then
    create type project_type as enum ('creative','staffing','pm','mixed');
  end if;
  if not exists (select 1 from pg_type where typname = 'person_type') then
    create type person_type as enum ('promoter','ambassador','mc','crew','driver','carpenter');
  end if;
  if not exists (select 1 from pg_type where typname = 'rate_basis') then
    create type rate_basis as enum ('hour','day','event');
  end if;
  if not exists (select 1 from pg_type where typname = 'client_type') then
    create type client_type as enum ('direct','agency');
  end if;
  if not exists (select 1 from pg_type where typname = 'quote_status') then
    create type quote_status as enum ('draft','sent','accepted','rejected','expired');
  end if;
  if not exists (select 1 from pg_type where typname = 'invoice_status') then
    create type invoice_status as enum ('draft','sent','paid','partially_paid','overdue','cancelled');
  end if;
  if not exists (select 1 from pg_type where typname = 'expense_status') then
    create type expense_status as enum ('draft','approved','paid');
  end if;
  if not exists (select 1 from pg_type where typname = 'payment_status') then
    create type payment_status as enum ('pending','approved','paid');
  end if;
  if not exists (select 1 from pg_type where typname = 'batch_status') then
    create type batch_status as enum ('draft','approved','exported','paid');
  end if;
  if not exists (select 1 from pg_type where typname = 'account_type') then
    create type account_type as enum ('asset','liability','equity','revenue','cogs','expense');
  end if;
  if not exists (select 1 from pg_type where typname = 'journal_status') then
    create type journal_status as enum ('draft','posted','voided');
  end if;
  if not exists (select 1 from pg_type where typname = 'doc_type') then
    create type doc_type as enum ('contract','brief','quote','invoice','receipt','id_doc','tax_doc','photo','other');
  end if;
end $$;

-- ═══════════════════════════════════════════════════════════════
-- SECTION B: CLIENTS
-- ═══════════════════════════════════════════════════════════════

create table if not exists clients (
  id uuid default gen_random_uuid() primary key,
  created_at timestamptz default now(),
  name text not null,
  type client_type default 'direct',
  contact_person text,
  email text,
  phone text,
  address text,
  vat_number text,
  payment_terms text default '30 days',
  notes text,
  active boolean default true
);

-- ═══════════════════════════════════════════════════════════════
-- SECTION C: PROJECTS
-- ═══════════════════════════════════════════════════════════════

create table if not exists projects (
  id serial primary key,
  created_at timestamptz default now(),
  updated_at timestamptz default now(),
  title text not null,
  client_id uuid references clients(id),
  agency_id uuid references clients(id),
  type project_type default 'mixed',
  event_date date,
  start_date date,
  end_date date,
  venue text,
  status project_status default 'lead',
  budget_quoted numeric(12,2) default 0,
  budget_actual numeric(12,2) default 0,
  description text,
  notes text
);

create table if not exists project_timeline (
  id uuid default gen_random_uuid() primary key,
  project_id integer references projects(id) on delete cascade not null,
  milestone text not null,
  date date,
  completed boolean default false,
  notes text
);

-- ═══════════════════════════════════════════════════════════════
-- SECTION D: PEOPLE (promoters, crew, drivers, carpenters)
-- ═══════════════════════════════════════════════════════════════

create table if not exists people (
  id uuid default gen_random_uuid() primary key,
  created_at timestamptz default now(),
  updated_at timestamptz default now(),
  name text not null,
  phone text,
  email text,
  id_number text,
  type person_type default 'promoter',
  tier integer default 1 check (tier between 1 and 3),
  skills text[] default '{}',
  rate_default numeric(10,2) default 0,
  rate_basis rate_basis default 'hour',
  bank_name text,
  bank_account text,
  bank_branch text,
  bank_type text default 'savings',
  rating integer default 0 check (rating between 0 and 5),
  active boolean default true,
  notes text,
  id_doc_url text,
  tax_doc_url text
);

create table if not exists project_team (
  id uuid default gen_random_uuid() primary key,
  created_at timestamptz default now(),
  project_id integer references projects(id) on delete cascade not null,
  person_id uuid references people(id) on delete cascade not null,
  role text,
  tier integer,
  rate numeric(10,2) default 0,
  rate_basis rate_basis default 'hour',
  hours_or_days numeric(6,2) default 0,
  total numeric(12,2) default 0,
  confirmed boolean default false,
  checked_in boolean default false,
  checked_out boolean default false,
  notes text
);

create table if not exists people_availability (
  id uuid default gen_random_uuid() primary key,
  person_id uuid references people(id) on delete cascade not null,
  date date not null,
  available boolean default true,
  project_id integer references projects(id),
  unique (person_id, date)
);

-- ═══════════════════════════════════════════════════════════════
-- SECTION E: SUPPLIERS & ASSETS
-- ═══════════════════════════════════════════════════════════════

create table if not exists suppliers (
  id uuid default gen_random_uuid() primary key,
  created_at timestamptz default now(),
  name text not null,
  contact_person text,
  phone text,
  email text,
  what_they_supply text,
  rental_rates_notes text,
  rating integer default 0 check (rating between 0 and 5),
  active boolean default true,
  notes text
);

create table if not exists supplier_bookings (
  id uuid default gen_random_uuid() primary key,
  created_at timestamptz default now(),
  supplier_id uuid references suppliers(id) on delete cascade not null,
  project_id integer references projects(id) on delete cascade not null,
  item_description text not null,
  dates text,
  cost numeric(12,2) default 0,
  status text default 'booked'
);

create table if not exists assets (
  id uuid default gen_random_uuid() primary key,
  created_at timestamptz default now(),
  name text not null,
  type text, -- carpentry, lighting, staging, deco, other
  owned boolean default true,
  supplier_id uuid references suppliers(id),
  purchase_cost numeric(12,2),
  current_value numeric(12,2),
  condition text default 'good',
  location text,
  notes text
);

-- ═══════════════════════════════════════════════════════════════
-- SECTION F: FINANCE — Quotes, Invoices, Expenses
-- ═══════════════════════════════════════════════════════════════

create table if not exists quotes (
  id serial primary key,
  created_at timestamptz default now(),
  number text generated always as ('QT-' || lpad(id::text, 5, '0')) stored,
  project_id integer references projects(id),
  client_id uuid references clients(id) not null,
  line_items jsonb default '[]'::jsonb,
  subtotal numeric(12,2) default 0,
  vat numeric(12,2) default 0,
  total numeric(12,2) default 0,
  status quote_status default 'draft',
  valid_until date,
  notes text
);

create table if not exists invoices (
  id serial primary key,
  created_at timestamptz default now(),
  number text generated always as ('INV-' || lpad(id::text, 5, '0')) stored,
  project_id integer references projects(id),
  client_id uuid references clients(id) not null,
  quote_id integer references quotes(id),
  line_items jsonb default '[]'::jsonb,
  subtotal numeric(12,2) default 0,
  vat numeric(12,2) default 0,
  total numeric(12,2) default 0,
  status invoice_status default 'draft',
  due_date date,
  paid_at timestamptz,
  notes text
);

create table if not exists expenses (
  id uuid default gen_random_uuid() primary key,
  created_at timestamptz default now(),
  project_id integer references projects(id),
  date date not null default current_date,
  category text not null,
  description text not null,
  supplier_name text,
  amount numeric(12,2) not null,
  vat numeric(12,2) default 0,
  total numeric(12,2) not null,
  receipt_url text,
  payment_method text default 'eft',
  status expense_status default 'approved',
  notes text
);

-- ═══════════════════════════════════════════════════════════════
-- SECTION G: PEOPLE PAYMENTS
-- ═══════════════════════════════════════════════════════════════

create table if not exists people_payments (
  id uuid default gen_random_uuid() primary key,
  created_at timestamptz default now(),
  person_id uuid references people(id) on delete cascade not null,
  project_id integer references projects(id),
  amount numeric(12,2) not null,
  rate numeric(10,2),
  hours_or_days numeric(6,2),
  status payment_status default 'pending',
  batch_id integer,
  paid_at timestamptz,
  reference text,
  notes text
);

create table if not exists payment_batches (
  id serial primary key,
  created_at timestamptz default now(),
  total numeric(12,2) default 0,
  count integer default 0,
  status batch_status default 'draft',
  exported_at timestamptz,
  paid_at timestamptz,
  notes text
);

-- ═══════════════════════════════════════════════════════════════
-- SECTION H: ACCOUNTING (Double-Entry Ledger)
-- ═══════════════════════════════════════════════════════════════

create table if not exists chart_of_accounts (
  code text primary key,
  name text not null,
  account_type account_type not null,
  parent_code text references chart_of_accounts(code),
  is_header boolean default false,
  active boolean default true
);

create table if not exists journal_entries (
  id serial primary key,
  created_at timestamptz default now(),
  number text generated always as ('JE-' || lpad(id::text, 5, '0')) stored,
  entry_date date not null default current_date,
  status journal_status default 'draft',
  description text,
  reference_type text,
  reference_id text,
  posted_at timestamptz
);

create table if not exists journal_entry_lines (
  id uuid default gen_random_uuid() primary key,
  journal_entry_id integer references journal_entries(id) on delete cascade not null,
  account_code text references chart_of_accounts(code) not null,
  description text,
  debit numeric(12,2) default 0,
  credit numeric(12,2) default 0,
  check (debit >= 0 and credit >= 0),
  check (debit > 0 or credit > 0)
);

-- ═══════════════════════════════════════════════════════════════
-- SECTION I: DOCUMENTS
-- ═══════════════════════════════════════════════════════════════

create table if not exists documents (
  id uuid default gen_random_uuid() primary key,
  created_at timestamptz default now(),
  name text not null,
  type doc_type default 'other',
  file_url text not null,
  project_id integer references projects(id),
  client_id uuid references clients(id),
  person_id uuid references people(id),
  notes text
);

-- ═══════════════════════════════════════════════════════════════
-- SECTION J: TRIGGERS
-- ═══════════════════════════════════════════════════════════════

create or replace function update_updated_at() returns trigger as $$
begin new.updated_at = now(); return new; end;
$$ language plpgsql;

drop trigger if exists trg_projects_updated on projects;
create trigger trg_projects_updated before update on projects for each row execute function update_updated_at();

drop trigger if exists trg_people_updated on people;
create trigger trg_people_updated before update on people for each row execute function update_updated_at();

-- ═══════════════════════════════════════════════════════════════
-- SECTION K: RLS
-- ═══════════════════════════════════════════════════════════════

do $$
declare t text;
begin
  for t in select unnest(array[
    'clients','projects','project_timeline','people','project_team','people_availability',
    'suppliers','supplier_bookings','assets','quotes','invoices','expenses',
    'people_payments','payment_batches','chart_of_accounts','journal_entries',
    'journal_entry_lines','documents'
  ]) loop
    execute format('alter table %I enable row level security', t);
    execute format('drop policy if exists "Allow all %I" on %I', t, t);
    execute format('create policy "Allow all %I" on %I for all using (true)', t, t);
  end loop;
end $$;

-- ═══════════════════════════════════════════════════════════════
-- SECTION L: INDEXES
-- ═══════════════════════════════════════════════════════════════

create index if not exists idx_projects_status on projects(status);
create index if not exists idx_projects_client on projects(client_id);
create index if not exists idx_people_type on people(type);
create index if not exists idx_people_active on people(active);
create index if not exists idx_project_team_project on project_team(project_id);
create index if not exists idx_project_team_person on project_team(person_id);
create index if not exists idx_expenses_project on expenses(project_id);
create index if not exists idx_expenses_date on expenses(date);
create index if not exists idx_invoices_status on invoices(status);
create index if not exists idx_invoices_client on invoices(client_id);
create index if not exists idx_people_payments_person on people_payments(person_id);
create index if not exists idx_people_payments_status on people_payments(status);
create index if not exists idx_documents_project on documents(project_id);

-- ═══════════════════════════════════════════════════════════════
-- SECTION M: STORAGE BUCKETS
-- ═══════════════════════════════════════════════════════════════

insert into storage.buckets (id, name, public) values ('receipts', 'receipts', false) on conflict (id) do nothing;
insert into storage.buckets (id, name, public) values ('documents', 'documents', false) on conflict (id) do nothing;
insert into storage.buckets (id, name, public) values ('id-docs', 'id-docs', false) on conflict (id) do nothing;

-- ═══════════════════════════════════════════════════════════════
-- SECTION N: SEED CHART OF ACCOUNTS
-- ═══════════════════════════════════════════════════════════════

insert into chart_of_accounts (code, name, account_type, parent_code, is_header) values
  ('1000', 'Assets', 'asset', null, true),
  ('1100', 'FNB Business Account', 'asset', '1000', false),
  ('1200', 'Accounts Receivable', 'asset', '1000', false),
  ('1300', 'Petty Cash', 'asset', '1000', false),
  ('1400', 'Equipment & Assets', 'asset', '1000', false),
  ('1500', 'VAT Input', 'asset', '1000', false),
  ('2000', 'Liabilities', 'liability', null, true),
  ('2100', 'Accounts Payable', 'liability', '2000', false),
  ('2200', 'Promoter/Crew Payments Due', 'liability', '2000', false),
  ('2300', 'VAT Output', 'liability', '2000', false),
  ('2400', 'Client Deposits Held', 'liability', '2000', false),
  ('3000', 'Equity', 'equity', null, true),
  ('3100', 'Owner Equity', 'equity', '3000', false),
  ('3200', 'Retained Earnings', 'equity', '3000', false),
  ('4000', 'Revenue', 'revenue', null, true),
  ('4100', 'Creative Production Income', 'revenue', '4000', false),
  ('4200', 'Staffing Income', 'revenue', '4000', false),
  ('4300', 'Project Management Fees', 'revenue', '4000', false),
  ('4400', 'Equipment Rental Income', 'revenue', '4000', false),
  ('5000', 'Cost of Sales', 'cogs', null, true),
  ('5100', 'Promoter & Crew Payments', 'cogs', '5000', false),
  ('5200', 'Supplier Costs (Equipment Rental)', 'cogs', '5000', false),
  ('5300', 'Materials & Supplies', 'cogs', '5000', false),
  ('5400', 'Transport & Logistics', 'cogs', '5000', false),
  ('5500', 'Carpentry & Fabrication Materials', 'cogs', '5000', false),
  ('6000', 'Operating Expenses', 'expense', null, true),
  ('6100', 'Office & Admin', 'expense', '6000', false),
  ('6200', 'Software & Subscriptions', 'expense', '6000', false),
  ('6300', 'Insurance', 'expense', '6000', false),
  ('6400', 'Professional Fees (Accountant/Legal)', 'expense', '6000', false),
  ('6500', 'Marketing & Portfolio', 'expense', '6000', false),
  ('6600', 'Bank Charges', 'expense', '6000', false),
  ('6700', 'Communication (Data/Airtime)', 'expense', '6000', false)
on conflict (code) do nothing;

-- ═══════════════════════════════════════════════════════════════
-- SECTION O: SEED SAMPLE CLIENTS
-- ═══════════════════════════════════════════════════════════════

insert into clients (name, type, notes) values
  ('Toyota', 'direct', 'Motor vehicle manufacturer'),
  ('Kaizer Chiefs', 'direct', 'Football club'),
  ('Capitec', 'direct', 'Banking'),
  ('1stForWomen Insurance', 'direct', 'Insurance'),
  ('KFC', 'direct', 'QSR'),
  ('Portia M', 'direct', 'Celebrity/Brand'),
  ('Nirox Foundation Trust', 'direct', 'Arts foundation — DSAC events'),
  ('Have You Heard', 'agency', 'Events agency'),
  ('Pernod Ricard', 'agency', 'Spirits — brand activations'),
  ('Irvin Partners', 'agency', 'Agency partner')
on conflict do nothing;
