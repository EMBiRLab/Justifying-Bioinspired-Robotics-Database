-- Contribution views for the Supabase Table Editor / SQL editor (owner-only; not exposed to the public API).
create or replace view activity_log with (security_invoker = true) as
  select created_at, author_name, author_id, 'paper submitted' as action, label as paper, doi as detail from papers where not seed
  union all select c.created_at, c.author_name, c.author_id, 'comment', p.label, left(c.body, 80) from comments c left join papers p on p.id = c.paper_id
  union all select s.created_at, s.author_name, s.author_id, 'classification', p.label, null from suggestions s left join papers p on p.id = s.paper_id where s.author_name <> 'seed';
create or replace view contributions with (security_invoker = true) as
  select author_name, author_id,
    count(*) filter (where action = 'paper submitted') as papers,
    count(*) filter (where action = 'comment') as comments,
    count(*) filter (where action = 'classification') as classifications,
    count(*) as total, max(created_at)::date as last_active
  from activity_log group by author_name, author_id order by total desc;
