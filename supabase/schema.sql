-- LeesQuest – database voor ouders, kinderen en beheerders (Supabase / PostgreSQL)
-- Plak dit hele bestand in Supabase → SQL Editor → New query → Run.
-- Je kunt het veilig opnieuw draaien.

create extension if not exists pgcrypto with schema extensions;

-- ---------- Tabellen ----------
create table if not exists public.profiles(
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  full_name text,
  role text not null default 'parent' check (role in ('parent','admin')),
  created_at timestamptz not null default now()
);

create table if not exists public.children(
  id uuid primary key default gen_random_uuid(),
  username text not null unique check (username ~ '^[a-z0-9_.-]{3,30}$'),
  pass_hash text not null,
  display_name text not null check (length(display_name) between 1 and 30),
  birth_year int check (birth_year is null or birth_year between 1990 and 2100),
  level int not null default 1 check (level between 1 and 4),
  state jsonb not null default '{}'::jsonb,
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.parent_children(
  parent_id uuid not null references public.profiles(id) on delete cascade,
  child_id uuid not null references public.children(id) on delete cascade,
  primary key (parent_id, child_id)
);

create table if not exists public.invites(
  id uuid primary key default gen_random_uuid(),
  email text not null,
  child_id uuid references public.children(id) on delete cascade,
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now()
);

create table if not exists public.kid_sessions(
  token text primary key,
  child_id uuid not null references public.children(id) on delete cascade,
  expires_at timestamptz not null
);

alter table public.profiles enable row level security;
alter table public.children enable row level security;
alter table public.parent_children enable row level security;
alter table public.invites enable row level security;
alter table public.kid_sessions enable row level security;

-- ---------- Hulpfuncties ----------
create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists(select 1 from public.profiles where id = auth.uid() and role = 'admin');
$$;

create or replace function public.is_my_child(c uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists(select 1 from public.parent_children where parent_id = auth.uid() and child_id = c);
$$;

-- ---------- Rechten: lezen via RLS, schrijven alleen via functies ----------
revoke all on public.profiles, public.children, public.parent_children, public.invites, public.kid_sessions from anon, authenticated;
grant select on public.profiles, public.parent_children, public.invites to authenticated;
grant update (full_name) on public.profiles to authenticated;
-- het wachtwoord-hash van kinderen is nooit leesbaar
grant select (id, username, display_name, birth_year, level, state, created_at, updated_at) on public.children to authenticated;

drop policy if exists profiles_read on public.profiles;
create policy profiles_read on public.profiles for select to authenticated using (id = auth.uid() or public.is_admin());
drop policy if exists profiles_update on public.profiles;
create policy profiles_update on public.profiles for update to authenticated using (id = auth.uid()) with check (id = auth.uid());

drop policy if exists children_read on public.children;
create policy children_read on public.children for select to authenticated using (public.is_my_child(id) or public.is_admin());

drop policy if exists links_read on public.parent_children;
create policy links_read on public.parent_children for select to authenticated using (parent_id = auth.uid() or public.is_admin());

drop policy if exists invites_read on public.invites;
create policy invites_read on public.invites for select to authenticated using (public.is_admin());

-- ---------- Nieuwe gebruiker → profiel + uitnodigingen verwerken ----------
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles(id, email, full_name)
  values (new.id, new.email, coalesce(new.raw_user_meta_data->>'full_name', new.raw_user_meta_data->>'name', ''))
  on conflict (id) do nothing;
  insert into public.parent_children(parent_id, child_id)
    select new.id, i.child_id from public.invites i
    where lower(i.email) = lower(new.email) and i.child_id is not null
  on conflict do nothing;
  delete from public.invites where lower(email) = lower(new.email);
  return new;
end $$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------- Functies voor ouders ----------
create or replace function public.create_child(p_username text, p_password text, p_display_name text,
  p_birth_year int default null, p_level int default 1, p_parent uuid default null, p_link boolean default true)
returns uuid language plpgsql security definer set search_path = public, extensions as $$
declare cid uuid; target uuid;
begin
  if auth.uid() is null then raise exception 'Niet ingelogd'; end if;
  if p_parent is not null and p_parent <> auth.uid() and not public.is_admin() then
    raise exception 'Geen toestemming'; end if;
  if length(coalesce(p_password,'')) < 6 then raise exception 'Wachtwoord moet minstens 6 tekens hebben'; end if;
  insert into public.children(username, pass_hash, display_name, birth_year, level, created_by)
  values (lower(trim(p_username)), crypt(p_password, gen_salt('bf')), trim(p_display_name), p_birth_year,
          greatest(1, least(4, coalesce(p_level,1))), auth.uid())
  returning id into cid;
  target := coalesce(p_parent, auth.uid());
  if p_link then
    insert into public.parent_children(parent_id, child_id) values (target, cid) on conflict do nothing;
  end if;
  return cid;
end $$;

create or replace function public.set_child_password(p_child uuid, p_password text) returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  if not (public.is_my_child(p_child) or public.is_admin()) then raise exception 'Geen toestemming'; end if;
  if length(coalesce(p_password,'')) < 6 then raise exception 'Wachtwoord moet minstens 6 tekens hebben'; end if;
  update public.children set pass_hash = crypt(p_password, gen_salt('bf')) where id = p_child;
  delete from public.kid_sessions where child_id = p_child;
end $$;

create or replace function public.set_child_level(p_child uuid, p_level int) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not (public.is_my_child(p_child) or public.is_admin()) then raise exception 'Geen toestemming'; end if;
  update public.children set level = greatest(1, least(4, p_level)), updated_at = now() where id = p_child;
end $$;

-- ---------- Functies voor beheerders ----------
create or replace function public.admin_link(p_parent uuid, p_child uuid) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not public.is_admin() then raise exception 'Alleen voor beheerders'; end if;
  insert into public.parent_children(parent_id, child_id) values (p_parent, p_child) on conflict do nothing;
end $$;

create or replace function public.admin_unlink(p_parent uuid, p_child uuid) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not public.is_admin() then raise exception 'Alleen voor beheerders'; end if;
  delete from public.parent_children where parent_id = p_parent and child_id = p_child;
end $$;

create or replace function public.admin_set_role(p_user uuid, p_role text) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not public.is_admin() then raise exception 'Alleen voor beheerders'; end if;
  if p_role not in ('parent','admin') then raise exception 'Onbekende rol'; end if;
  if p_user = auth.uid() then raise exception 'Je kunt je eigen rol niet wijzigen'; end if;
  update public.profiles set role = p_role where id = p_user;
end $$;

create or replace function public.admin_invite(p_email text, p_child uuid default null) returns void
language plpgsql security definer set search_path = public as $$
declare existing uuid;
begin
  if not public.is_admin() then raise exception 'Alleen voor beheerders'; end if;
  select id into existing from public.profiles where lower(email) = lower(trim(p_email));
  if existing is not null then
    if p_child is not null then
      insert into public.parent_children(parent_id, child_id) values (existing, p_child) on conflict do nothing;
    end if;
    return;
  end if;
  insert into public.invites(email, child_id, created_by) values (lower(trim(p_email)), p_child, auth.uid());
end $$;

create or replace function public.admin_delete_child(p_child uuid) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not public.is_admin() then raise exception 'Alleen voor beheerders'; end if;
  delete from public.children where id = p_child;
end $$;

-- ---------- Functies voor kinderen (inloggen met gebruikersnaam + wachtwoord) ----------
create or replace function public.kid_login(p_username text, p_password text) returns json
language plpgsql security definer set search_path = public, extensions as $$
declare c public.children; tok text;
begin
  select * into c from public.children where username = lower(trim(p_username));
  if c.id is null or c.pass_hash <> crypt(p_password, c.pass_hash) then
    perform pg_sleep(0.6);
    raise exception 'Onjuiste gebruikersnaam of wachtwoord';
  end if;
  delete from public.kid_sessions where expires_at < now();
  tok := encode(gen_random_bytes(24), 'hex');
  insert into public.kid_sessions(token, child_id, expires_at) values (tok, c.id, now() + interval '60 days');
  return json_build_object('token', tok, 'child',
    json_build_object('id', c.id, 'display_name', c.display_name, 'level', c.level, 'state', c.state));
end $$;

create or replace function public.kid_save(p_token text, p_state jsonb, p_level int) returns void
language plpgsql security definer set search_path = public as $$
declare cid uuid;
begin
  select child_id into cid from public.kid_sessions where token = p_token and expires_at > now();
  if cid is null then raise exception 'Sessie verlopen'; end if;
  if pg_column_size(p_state) > 600000 then raise exception 'Gegevens te groot'; end if;
  update public.children set state = p_state, level = greatest(1, least(4, coalesce(p_level,1))), updated_at = now()
  where id = cid;
end $$;

create or replace function public.kid_load(p_token text) returns json
language plpgsql security definer set search_path = public as $$
declare c public.children;
begin
  select ch.* into c from public.children ch join public.kid_sessions s on s.child_id = ch.id
  where s.token = p_token and s.expires_at > now();
  if c.id is null then raise exception 'Sessie verlopen'; end if;
  return json_build_object('id', c.id, 'display_name', c.display_name, 'level', c.level, 'state', c.state);
end $$;

create or replace function public.kid_logout(p_token text) returns void
language sql security definer set search_path = public as $$
  delete from public.kid_sessions where token = p_token;
$$;

-- Wie mag welke functie aanroepen
revoke execute on all functions in schema public from public, anon;
grant execute on function public.kid_login(text,text), public.kid_save(text,jsonb,int), public.kid_load(text), public.kid_logout(text) to anon, authenticated;
grant execute on function public.create_child(text,text,text,int,int,uuid,boolean), public.set_child_password(uuid,text), public.set_child_level(uuid,int),
  public.admin_link(uuid,uuid), public.admin_unlink(uuid,uuid), public.admin_set_role(uuid,text), public.admin_invite(text,uuid), public.admin_delete_child(uuid),
  public.is_admin(), public.is_my_child(uuid) to authenticated;

-- ---------- Eerste beheerder ----------
-- Draai dit NA je eerste login met het beheerders-e-mailadres (pas het adres aan):
-- update public.profiles set role = 'admin' where email = 'jouw@email.nl';
