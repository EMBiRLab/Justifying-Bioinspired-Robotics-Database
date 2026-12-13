-- OPTIONAL. Libby et al. (2012) is in the atlas twice: the original entry and a
-- student submission. This moves the student's comment and classification onto
-- the original entry, then removes the second entry.
-- Note: that student's "papers submitted" count drops by one. Record extra
-- credit BEFORE running this.
do $$
declare
  keep uuid;
  dup  uuid;
begin
  select id into keep from papers where seed and label = 'Libby et al. (2012)';
  select id into dup  from papers where not seed and lower(doi) = '10.1038/nature10710';
  if keep is null or dup is null then
    raise notice 'Nothing to merge.';
    return;
  end if;
  update comments    set paper_id = keep where paper_id = dup;
  update suggestions set paper_id = keep where paper_id = dup;
  create temp table moved on commit drop as
    select user_id, user_name, verified, declined, created_at
    from authorships where paper_id = dup;
  delete from papers where id = dup;          -- frees the DOI
  update papers set
    doi = '10.1038/nature10710',
    link = 'https://doi.org/10.1038/nature10710',
    title = 'Tail-assisted pitch control in lizards, robots and dinosaurs',
    first_author = 'Libby'
  where id = keep;                            -- trigger fetches the author list
  insert into authorships (paper_id, user_id, user_name, verified, declined, created_at)
    select keep, user_id, user_name, verified, declined, created_at from moved;
end $$;
