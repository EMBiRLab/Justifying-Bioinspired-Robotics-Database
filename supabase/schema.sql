-- ============================================================================
-- schema.sql — Postgres schema for the Bio-Inspired Design Atlas (Supabase)
--
-- This is the "real" backend that replaces the browser-localStorage prototype.
-- The table shapes intentionally mirror js/store.js so the front-end swap is
-- mechanical (see README.md → "Going live with Supabase").
--
-- Run this in the Supabase SQL editor. Auth (Google / ORCID) is configured in
-- the Supabase dashboard, not here — see README.md.
-- ============================================================================

-- ---- Papers ----------------------------------------------------------------
create table if not exists papers (
  id           uuid primary key default gen_random_uuid(),
  doi          text,
  title        text,
  first_author text,
  label        text not null,     -- compact citation, e.g. "Kriegman et al. (2020)"
  year         int,
  link         text,
  blurb        text,
  author_id    uuid references auth.users (id) on delete set null,
  author_name  text,
  seed         boolean not null default false,
  created_at   timestamptz not null default now()
);
-- Prevent duplicate submissions of the same paper (case-insensitive DOI).
-- Seed rows have a null DOI, which is exempt from uniqueness.
create unique index if not exists papers_doi_unique on papers (lower(doi)) where doi is not null;

-- ---- Comments (self-referential thread) -----------------------------------
create table if not exists comments (
  id          uuid primary key default gen_random_uuid(),
  paper_id    uuid not null references papers (id) on delete cascade,
  parent_id   uuid references comments (id) on delete cascade,
  body        text not null default '',
  author_id   uuid references auth.users (id) on delete set null,
  author_name text,
  deleted     boolean not null default false,
  created_at  timestamptz not null default now()
);
create index if not exists comments_paper_idx on comments (paper_id);
create index if not exists comments_parent_idx on comments (parent_id);

-- ---- Classification suggestions (drive the map position) ------------------
create table if not exists suggestions (
  id          uuid primary key default gen_random_uuid(),
  paper_id    uuid not null references papers (id) on delete cascade,
  comment_id  uuid references comments (id) on delete cascade,
  x           real not null check (x >= 0 and x <= 1),  -- 0=Science .. 1=Engineering
  y           real not null check (y >= 0 and y <= 1),  -- 0=Low bio  .. 1=High bio
  categories  text[] not null default '{}',
  author_id   uuid references auth.users (id) on delete set null,
  author_name text,
  created_at  timestamptz not null default now()
);
create index if not exists suggestions_paper_idx on suggestions (paper_id);

-- ---- Comment votes (one row per user per comment) -------------------------
create table if not exists votes (
  comment_id  uuid not null references comments (id) on delete cascade,
  user_id     uuid not null references auth.users (id) on delete cascade,
  dir         smallint not null check (dir in (-1, 1)),
  created_at  timestamptz not null default now(),
  primary key (comment_id, user_id)
);

-- ---- Derived view: mean position + counts per paper -----------------------
create or replace view paper_positions as
select
  p.id                                                                    as paper_id,
  (select count(*) from suggestions s where s.paper_id = p.id)            as suggestion_count,
  (select avg(s.x) from suggestions s where s.paper_id = p.id)::real      as x,
  (select avg(s.y) from suggestions s where s.paper_id = p.id)::real      as y,
  (select count(*) from comments c
     where c.paper_id = p.id and not c.deleted)                          as comment_count
from papers p;

-- ---- Derived view: category tally per paper -------------------------------
create or replace view paper_category_tally as
select
  s.paper_id,
  cat            as category_id,
  count(*)::int  as votes
from suggestions s
cross join lateral unnest(s.categories) as cat
group by s.paper_id, cat;

-- ============================================================================
-- Row-Level Security
--   * anyone (even anonymous) may READ
--   * only signed-in users may INSERT, and only as themselves
--   * users may UPDATE/DELETE only their own rows
-- ============================================================================
alter table papers      enable row level security;
alter table comments    enable row level security;
alter table suggestions enable row level security;
alter table votes       enable row level security;

-- Policies are dropped-if-exists first so this whole file is safe to re-run.
-- Papers
drop policy if exists "papers readable"     on papers;
drop policy if exists "papers insert own"   on papers;
drop policy if exists "papers update own"   on papers;
drop policy if exists "papers delete own"   on papers;
create policy "papers readable"        on papers    for select using (true);
create policy "papers insert own"      on papers    for insert with check (auth.uid() = author_id);
create policy "papers update own"      on papers    for update using (auth.uid() = author_id);
create policy "papers delete own"      on papers    for delete using (auth.uid() = author_id);

-- Comments
drop policy if exists "comments readable"   on comments;
drop policy if exists "comments insert own" on comments;
drop policy if exists "comments update own" on comments;
drop policy if exists "comments delete own" on comments;
create policy "comments readable"      on comments  for select using (true);
create policy "comments insert own"    on comments  for insert with check (auth.uid() = author_id);
create policy "comments update own"    on comments  for update using (auth.uid() = author_id);
create policy "comments delete own"    on comments  for delete using (auth.uid() = author_id);

-- Suggestions
drop policy if exists "suggestions readable"   on suggestions;
drop policy if exists "suggestions insert own" on suggestions;
drop policy if exists "suggestions delete own" on suggestions;
create policy "suggestions readable"   on suggestions for select using (true);
create policy "suggestions insert own" on suggestions for insert with check (auth.uid() = author_id);
create policy "suggestions delete own" on suggestions for delete using (auth.uid() = author_id);

-- Votes
drop policy if exists "votes readable"   on votes;
drop policy if exists "votes upsert own" on votes;
drop policy if exists "votes update own" on votes;
drop policy if exists "votes delete own" on votes;
create policy "votes readable"         on votes     for select using (true);
create policy "votes upsert own"       on votes     for insert with check (auth.uid() = user_id);
create policy "votes update own"       on votes     for update using (auth.uid() = user_id);
create policy "votes delete own"       on votes     for delete using (auth.uid() = user_id);

-- ============================================================================
-- Table-level GRANTs (REQUIRED — RLS alone is not enough)
-- PostgREST talks to the DB as `anon` (logged-out) or `authenticated` (signed
-- in). Those roles need table privileges before RLS row rules even apply.
-- Supabase usually auto-grants these; this makes it explicit and portable.
-- ============================================================================
grant usage on schema public to anon, authenticated;

-- everyone (incl. logged-out) may READ the tables and the two views
grant select on papers, comments, suggestions, votes to anon, authenticated;
grant select on paper_positions, paper_category_tally to anon, authenticated;

-- only signed-in users may WRITE (RLS further restricts them to their own rows)
grant insert, update, delete on papers, comments, suggestions, votes to authenticated;

-- ============================================================================
-- Verified paper authors. Safe to re-run. Run in the Supabase SQL Editor
-- (takes up to a minute: it fetches every paper's author list once).
--   * the database stores each paper's author list from Crossref
--   * a signed-in user whose GOOGLE name is on a list is asked to confirm/deny
--   * confirm => verified; their classifications count 3x (keep in step with
--     BID.AUTHOR_WEIGHT in js/data.js)
-- The last result should show failed_name_tests = 0.
-- ============================================================================
set statement_timeout = '5min';

create table if not exists authorships (
  paper_id   uuid not null references papers (id) on delete cascade,
  user_id    uuid not null references auth.users (id) on delete cascade,
  user_name  text,
  verified   boolean not null default false,
  created_at timestamptz not null default now(),
  primary key (paper_id, user_id)
);

alter table authorships add column if not exists declined boolean not null default false;
alter table authorships enable row level security;
drop policy if exists "authorships readable"   on authorships;
drop policy if exists "authorships claim own"  on authorships;
drop policy if exists "authorships delete own" on authorships;
create policy "authorships readable"   on authorships for select using (true);
create policy "authorships delete own" on authorships for delete using (auth.uid() = user_id);
-- No insert/update policy on purpose: rows are only created by the functions
-- below, so users cannot verify themselves.

revoke all on authorships from anon, authenticated;
grant select on authorships to anon, authenticated;
grant delete on authorships to authenticated;

-- ---- Weighted views (replace the unweighted ones) --------------------------
create or replace view paper_positions as
with w as (
  select s.paper_id, s.x, s.y,
         case when a.user_id is null then 1 else 3 end as weight
  from suggestions s
  left join authorships a
    on a.paper_id = s.paper_id and a.user_id = s.author_id and a.verified
)
select
  p.id                                                          as paper_id,
  (select count(*) from w where w.paper_id = p.id)              as suggestion_count,
  (select sum(w.x * w.weight) / sum(w.weight) from w where w.paper_id = p.id)::real as x,
  (select sum(w.y * w.weight) / sum(w.weight) from w where w.paper_id = p.id)::real as y,
  (select count(*) from comments c
     where c.paper_id = p.id and not c.deleted)                 as comment_count
from papers p;

create or replace view paper_category_tally as
select
  s.paper_id,
  cat as category_id,
  sum(case when a.user_id is null then 1 else 3 end)::int as votes
from suggestions s
left join authorships a
  on a.paper_id = s.paper_id and a.user_id = s.author_id and a.verified
cross join lateral unnest(s.categories) as cat
group by s.paper_id, cat;

grant select on paper_positions, paper_category_tally to anon, authenticated;

-- ---- Automatic author check ------------------------------------------------
create extension if not exists http with schema extensions;
create extension if not exists unaccent with schema extensions;

create or replace function author_name_matches(user_name text, given text, family text)
returns boolean language plpgsql stable set search_path = public, extensions as $$
declare
  n text := trim(regexp_replace(lower(unaccent(coalesce(user_name, ''))), '[^a-z]+', ' ', 'g'));
  g text := split_part(trim(regexp_replace(lower(unaccent(coalesce(given, ''))), '[^a-z]+', ' ', 'g')), ' ', 1);
  f text := trim(regexp_replace(lower(unaccent(coalesce(family, ''))), '[^a-z]+', ' ', 'g'));
  u text;
begin
  if n = '' or g = '' or f = '' then return false; end if;
  -- surname last ("Talia Moore") or first ("Zhang Wei")
  if n like '% ' || f then u := split_part(left(n, length(n) - length(f) - 1), ' ', 1);
  elsif n like f || ' %' then u := split_part(substr(n, length(f) + 2), ' ', 1);
  else return false;
  end if;
  return u = g
      or (length(g) = 1 and left(u, 1) = g)
      or (length(u) = 1 and left(g, 1) = u);
end $$;

-- Author lists, fetched by the database itself (never supplied by a browser).
-- No policies or grants: only the functions below can touch it.
create table if not exists paper_author_lists (
  paper_id   uuid primary key references papers (id) on delete cascade,
  doi        text not null,
  authors    jsonb,            -- null = lookup failed, retried next day
  fetched_at timestamptz not null default now()
);
alter table paper_author_lists enable row level security;
revoke all on paper_author_lists from anon, authenticated;

create or replace function refresh_author_list(p_paper_id uuid)
returns jsonb language plpgsql security definer set search_path = public, extensions as $$
declare
  v_doi text;
  res extensions.http_response;
  v_authors jsonb;
begin
  select doi into v_doi from papers where id = p_paper_id;
  if coalesce(v_doi, '') = '' then
    delete from paper_author_lists where paper_id = p_paper_id;
    return null;
  end if;
  select authors into v_authors from paper_author_lists
    where paper_id = p_paper_id and lower(doi) = lower(v_doi)
      and (authors is not null or fetched_at > now() - interval '1 day');
  if found then return v_authors; end if;
  begin
    perform http_set_curlopt('CURLOPT_TIMEOUT_MS', '3000');
    res := http_get('https://api.crossref.org/works/' || urlencode(v_doi));
    if res.status = 200 then
      v_authors := coalesce(res.content::jsonb #> '{message,author}', '[]'::jsonb);
    elsif res.status = 404 then
      v_authors := '[]'::jsonb;
    end if;
  exception when others then
    v_authors := null;
  end;
  insert into paper_author_lists (paper_id, doi, authors)
  values (p_paper_id, v_doi, v_authors)
  on conflict (paper_id) do update
    set doi = excluded.doi, authors = excluded.authors, fetched_at = now();
  return v_authors;
end $$;

-- The signed-in user's Google name. identity_data comes from Google and cannot
-- be edited through the API (unlike user_metadata).
create or replace function my_google_name()
returns text language sql stable security definer set search_path = public as $$
  select coalesce(identity_data->>'full_name', identity_data->>'name')
  from auth.identities where user_id = auth.uid() and provider = 'google'
  order by updated_at desc limit 1
$$;

-- Papers that list the signed-in user and that they haven't answered yet.
create or replace function my_author_matches()
returns table (paper_id uuid, label text, title text)
language plpgsql security definer set search_path = public, extensions as $$
#variable_conflict use_column
declare
  v_name text := my_google_name();
  r record;
begin
  if auth.uid() is null or v_name is null then return; end if;
  -- catch up on at most two missing lists per call, to stay fast
  for r in
    select p.id from papers p
    left join paper_author_lists l on l.paper_id = p.id
    where coalesce(p.doi, '') <> ''
      and (l.paper_id is null or lower(l.doi) <> lower(p.doi)
           or (l.authors is null and l.fetched_at < now() - interval '1 day'))
    limit 2
  loop
    perform refresh_author_list(r.id);
  end loop;
  return query
    select p.id, p.label, p.title
    from papers p
    join paper_author_lists l on l.paper_id = p.id and lower(l.doi) = lower(p.doi)
    where not exists (select 1 from authorships a
                      where a.paper_id = p.id and a.user_id = auth.uid())
      and exists (select 1 from jsonb_array_elements(coalesce(l.authors, '[]'::jsonb)) as x
                  where author_name_matches(v_name, x->>'given', x->>'family'))
    order by p.label;
end $$;

-- "Yes, I'm an author". The name is re-checked here. Returns 'verified',
-- 'no_match' or 'lookup_failed'.
create or replace function claim_authorship(p_paper_id uuid)
returns text language plpgsql security definer set search_path = public, extensions as $$
declare
  v_name text := my_google_name();
  v_authors jsonb;
  ok boolean;
begin
  if auth.uid() is null then raise exception 'Please sign in first.'; end if;
  if not exists (select 1 from papers where id = p_paper_id) then
    raise exception 'Unknown paper.';
  end if;
  v_authors := refresh_author_list(p_paper_id);
  if v_authors is null then return 'lookup_failed'; end if;
  select exists (select 1 from jsonb_array_elements(v_authors) as x
                 where author_name_matches(v_name, x->>'given', x->>'family')) into ok;
  if not ok then return 'no_match'; end if;
  insert into authorships (paper_id, user_id, user_name, verified, declined)
  values (p_paper_id, auth.uid(), v_name, true, false)
  on conflict (paper_id, user_id)
  do update set verified = true, declined = false, user_name = excluded.user_name;
  return 'verified';
end $$;

-- "No, that's not me" (also used to take back a confirmation).
create or replace function decline_authorship(p_paper_id uuid)
returns void language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is null then raise exception 'Please sign in first.'; end if;
  insert into authorships (paper_id, user_id, user_name, verified, declined)
  values (p_paper_id, auth.uid(), my_google_name(), false, true)
  on conflict (paper_id, user_id) do update set verified = false, declined = true;
end $$;

revoke all on function refresh_author_list(uuid) from public, anon, authenticated;
revoke all on function my_google_name() from public, anon, authenticated;
revoke all on function my_author_matches() from public, anon;
revoke all on function claim_authorship(uuid) from public, anon;
revoke all on function decline_authorship(uuid) from public, anon;
grant execute on function my_author_matches() to authenticated;
grant execute on function claim_authorship(uuid) to authenticated;
grant execute on function decline_authorship(uuid) to authenticated;

-- New or edited DOI: fetch its author list; drop answers about the old one.
create or replace function on_paper_doi_change()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'UPDATE' then
    if lower(coalesce(old.doi, '')) is not distinct from lower(coalesce(new.doi, '')) then
      return new;
    end if;
    delete from authorships where paper_id = new.id;
  end if;
  perform refresh_author_list(new.id);
  return new;
end $$;
drop trigger if exists papers_doi_change on papers;
create trigger papers_doi_change after insert or update of doi on papers
  for each row execute function on_paper_doi_change();
drop function if exists reset_authorships_on_doi_change();

-- ---- Fetch every existing paper's author list ------------------------------
select count(refresh_author_list(id)) from papers where coalesce(doi, '') <> '';

-- ---- Report + self-test ----------------------------------------------------
select
  (select count(*) from paper_author_lists where jsonb_array_length(authors) > 0) as papers_with_author_list,
  (select count(*) from papers where coalesce(doi, '') <> '') as papers_with_doi,
  (select count(*) from (values
      ('Talia Moore',    'Talia Y.', 'Moore', true),
      ('Talia Y. Moore', 'T. Y.',    'Moore', true),
      ('Zhang Wei',      'Wei',      'Zhang', true),
      ('José Pérez',     'Jose',     'Perez', true),
      ('Sam Moore',      'Talia',    'Moore', false),
      ('Talia Morris',   'Talia',    'Moore', false),
      ('Moore',          'Talia',    'Moore', false)
    ) as t(user_name, given, family, expected)
    where author_name_matches(user_name, given, family) <> expected) as failed_name_tests;
