-- Papers and comments per student (by U-M uniqname) since 2026-09-30, Ann Arbor time.
-- Run in the Supabase SQL Editor, then use the download button to save a CSV.
with p as (
  select author_id::text as id, count(*) as n from papers
  where not seed and created_at >= '2026-09-30 00:00 America/Detroit' group by 1
), c as (
  select author_id::text as id, count(*) as n from comments
  where created_at >= '2026-09-30 00:00 America/Detroit' group by 1
)
select split_part(u.email, '@', 1) as uniqname,
       u.email,
       u.raw_user_meta_data->>'full_name' as name,
       coalesce(p.n, 0) as papers,
       coalesce(c.n, 0) as comments
from auth.users u
left join p on p.id = u.id::text
left join c on c.id = u.id::text
where p.n is not null or c.n is not null
order by uniqname;
