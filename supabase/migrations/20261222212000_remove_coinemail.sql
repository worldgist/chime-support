do $$
begin
  lock table public.coinemail_contacts, public.coinemail_templates, public.coinemail_messages in access exclusive mode;
  if exists (select 1 from public.coinemail_contacts)
    or exists (select 1 from public.coinemail_templates)
    or exists (select 1 from public.coinemail_messages) then
    raise exception 'CoinEmail tables are no longer empty; aborting removal';
  end if;
  drop table public.coinemail_messages;
  drop table public.coinemail_templates;
  drop table public.coinemail_contacts;
end;
$$;
