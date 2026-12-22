create table public.coinemail_contacts (
  id uuid primary key default gen_random_uuid(),
  email text not null unique check (email = lower(trim(email)) and email ~ '^[^[:space:]@]+@[^[:space:]@]+\.[^[:space:]@]+$'),
  name text not null default '',
  consent_note text not null check (length(trim(consent_note)) > 0),
  consent_recorded_at timestamptz not null default now(),
  consent_recorded_by uuid not null references auth.users (id),
  opted_out_at timestamptz,
  created_at timestamptz not null default now()
);

create table public.coinemail_templates (
  id uuid primary key default gen_random_uuid(),
  name text not null check (length(trim(name)) > 0),
  subject text not null check (length(trim(subject)) > 0),
  body text not null check (length(trim(body)) > 0),
  updated_at timestamptz not null default now()
);

create table public.coinemail_messages (
  id uuid primary key default gen_random_uuid(),
  contact_id uuid references public.coinemail_contacts (id) on delete set null,
  recipient text not null,
  subject text not null,
  body text not null,
  delivery_status text not null default 'sending' check (delivery_status in ('sending', 'sent', 'failed', 'unknown')),
  delivery_error text,
  resend_id text,
  created_by uuid not null references auth.users (id),
  created_at timestamptz not null default now(),
  sent_at timestamptz
);

create index coinemail_messages_created_idx on public.coinemail_messages (created_at desc);

alter table public.coinemail_contacts enable row level security;
alter table public.coinemail_templates enable row level security;
alter table public.coinemail_messages enable row level security;

create policy "Admins can view CoinEmail contacts" on public.coinemail_contacts
  for select to authenticated using (public.is_admin());
create policy "Admins can add CoinEmail contacts" on public.coinemail_contacts
  for insert to authenticated with check (public.is_admin() and consent_recorded_by = auth.uid());
create policy "Admins can update CoinEmail contacts" on public.coinemail_contacts
  for update to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "Admins can delete CoinEmail contacts" on public.coinemail_contacts
  for delete to authenticated using (public.is_admin());

create policy "Admins can manage CoinEmail templates" on public.coinemail_templates
  for all to authenticated using (public.is_admin()) with check (public.is_admin());

create policy "Admins can view CoinEmail history" on public.coinemail_messages
  for select to authenticated using (public.is_admin());

grant select, insert, update, delete on public.coinemail_contacts, public.coinemail_templates to authenticated;
grant select on public.coinemail_messages to authenticated;
grant all on public.coinemail_contacts, public.coinemail_templates, public.coinemail_messages to service_role;
