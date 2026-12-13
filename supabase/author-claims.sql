-- Optional audit of who confirmed (verified) or denied (declined) authorship.
select p.label, p.doi, a.verified, a.declined, a.user_name, u.email, a.created_at, a.paper_id, a.user_id
from authorships a
join papers p on p.id = a.paper_id
join auth.users u on u.id = a.user_id
order by a.verified, a.created_at desc;

-- To override, paste the two ids from a row above (set true or false):
-- update authorships set verified = true where paper_id = '...' and user_id = '...';
