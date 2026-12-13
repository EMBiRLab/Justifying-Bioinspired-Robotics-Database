-- Correct two of the original entries: Asbeck (2006) and Lynch (2002).
-- Comments and classifications on the entry are kept.
update papers set
  label = 'Kim et al. (2005)',
  year = 2005,
  first_author = 'Kim',
  title = 'SpinybotII: climbing hard walls with compliant microspines',
  doi = '10.1109/ICAR.2005.1507470',
  link = 'https://doi.org/10.1109/ICAR.2005.1507470',
  blurb = 'SpinybotII — wall climbing with compliant microspines, inspired by insect attachment.'
where seed and label = 'Asbeck et al. (2006)';

update papers set
  label = 'Lynch et al. (2022)',
  year = 2022,
  first_author = 'Lynch',
  title = 'Autonomous Actuation of Flapping Wing Robots Inspired by Asynchronous Insect Muscle',
  doi = '10.1109/ICRA46639.2022.9812028',
  link = 'https://doi.org/10.1109/ICRA46639.2022.9812028',
  blurb = 'Flapping-wing actuation inspired by asynchronous insect flight muscle.'
where seed and label = 'Lynch et al. (2002)';

select label, year, doi, title from papers
where doi in ('10.1109/ICAR.2005.1507470', '10.1109/ICRA46639.2022.9812028') order by year;
