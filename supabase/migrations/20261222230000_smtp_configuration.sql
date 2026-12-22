create extension if not exists supabase_vault with schema vault;

alter table public.email_settings
  add column if not exists smtp_enabled boolean not null default false,
  add column if not exists smtp_host text not null default '',
  add column if not exists smtp_port integer not null default 587,
  add column if not exists smtp_username text not null default '',
  add column if not exists smtp_from text not null default 'Chime <support@chaincola.com>',
  add column if not exists smtp_secure boolean not null default false,
  add column if not exists smtp_password_set boolean not null default false;

create or replace function public.save_email_smtp_settings(
  p_host text,
  p_port integer,
  p_username text,
  p_password text default '',
  p_from text default 'Chime <support@chaincola.com>',
  p_secure boolean default false,
  p_enabled boolean default false
)
returns boolean
language plpgsql
security definer
set search_path = public, vault
as $$
declare
  secret_id uuid;
  safe_host text := lower(trim(coalesce(p_host, '')));
  safe_username text := trim(coalesce(p_username, ''));
  safe_from text := btrim(coalesce(p_from, ''));
  safe_port integer := coalesce(p_port, 587);
begin
  if not public.is_admin() then
    raise exception 'Only admins can update SMTP settings';
  end if;
  if safe_host = '' and p_enabled then
    raise exception 'SMTP host is required';
  end if;
  if safe_port < 1 or safe_port > 65535 then
    raise exception 'SMTP port must be between 1 and 65535';
  end if;
  if safe_from = '' then
    safe_from := 'Chime <support@chaincola.com>';
  end if;

  if length(coalesce(p_password, '')) > 0 then
    select id into secret_id
    from vault.decrypted_secrets
    where name = 'chime_smtp_password'
    order by updated_at desc
    limit 1;

    if secret_id is null then
      perform vault.create_secret(p_password, 'chime_smtp_password', 'Chime application SMTP password');
    else
      perform vault.update_secret(secret_id, p_password, 'chime_smtp_password', 'Chime application SMTP password');
    end if;
  end if;

  update public.email_settings
  set
    smtp_enabled = p_enabled,
    smtp_host = safe_host,
    smtp_port = safe_port,
    smtp_username = safe_username,
    smtp_from = safe_from,
    smtp_secure = p_secure,
    smtp_password_set = smtp_password_set or length(coalesce(p_password, '')) > 0,
    updated_at = now()
  where id = 1;

  return true;
end;
$$;

create or replace function public.get_email_smtp_config()
returns jsonb
language plpgsql
security definer
set search_path = public, vault
as $$
declare
  result jsonb;
begin
  select jsonb_build_object(
    'enabled', smtp_enabled,
    'host', smtp_host,
    'port', smtp_port,
    'username', smtp_username,
    'from', smtp_from,
    'secure', smtp_secure,
    'password', (
      select decrypted_secret
      from vault.decrypted_secrets
      where name = 'chime_smtp_password'
      order by updated_at desc
      limit 1
    )
  )
  into result
  from public.email_settings
  where id = 1;

  return coalesce(result, '{}'::jsonb);
end;
$$;

revoke all on function public.save_email_smtp_settings(text, integer, text, text, text, boolean, boolean) from public;
revoke all on function public.get_email_smtp_config() from public;
grant execute on function public.save_email_smtp_settings(text, integer, text, text, text, boolean, boolean) to authenticated;
grant execute on function public.get_email_smtp_config() to service_role;
