-- DOIs and titles for the original Fig. 2 papers, so they can't be submitted twice.
-- Titles are from the reference list of arXiv 2605.19840; DOIs matched on Crossref.
-- Safe to re-run. Libby (2012) is handled by merge-libby.sql.
set statement_timeout = '5min';

update papers set title = 'The artificial muscle of McKibben', first_author = 'Agerholm', doi = '10.1016/s0140-6736(61)91676-2', link = 'https://doi.org/10.1016/s0140-6736(61)91676-2'
  where seed and doi is null and label = 'Agerholm & Lord (1961)';
-- Asbeck (2006) is replaced by fix-two-papers.sql
update papers set title = 'Design and characterization of an open-source robotic leg prosthesis', first_author = 'Azocar', doi = '10.1109/biorob.2018.8488057', link = 'https://doi.org/10.1109/biorob.2018.8488057'
  where seed and doi is null and label = 'Azocar et al. (2018)';
update papers set title = 'Biomimetic design and development of an oryctodromeus-inspired robotic dinosaur skeleton', first_author = 'Bingham', doi = '10.1115/imece2024-147121', link = 'https://doi.org/10.1115/imece2024-147121'
  where seed and doi is null and label = 'Bingham et al. (2024)';
update papers set title = 'Bio-hybrid cell-based actuators for microsystems', first_author = 'Carlsen', doi = '10.1002/smll.201400384', link = 'https://doi.org/10.1002/smll.201400384'
  where seed and doi is null and label = 'Carlsen & Sitti (2014)';
update papers set title = 'Feed Me: Robotic Infiltration of Poison Frog Families', first_author = 'Chen', doi = '10.1007/978-3-031-39504-8_20', link = 'https://doi.org/10.1007/978-3-031-39504-8_20'
  where seed and doi is null and label = 'Chen et al. (2023)';
update papers set title = 'Bite-bot: a robotic platform for studying envenomation', first_author = 'Cieply', doi = '10.1093/icb/icag089', link = 'https://doi.org/10.1093/icb/icag089'
  where seed and doi is null and label = 'Cieply & Moore (2026)';
update papers set title = 'Emulating duration and curvature of coral snake anti-predator thrashing behaviors using a soft-robotic platform', first_author = 'Danforth', doi = '10.1109/icra40945.2020.9197549', link = 'https://doi.org/10.1109/icra40945.2020.9197549'
  where seed and doi is null and label = 'Danforth et al. (2020)';
update papers set title = 'Recent biological invasion shapes species recognition and aggressive behaviour in a native species: a behavioural experiment using robots in the field', first_author = 'Dufour', doi = '10.1111/1365-2656.13223', link = 'https://doi.org/10.1111/1365-2656.13223'
  where seed and doi is null and label = 'Dufour et al. (2020)';
update papers set title = 'The anthroform biorobotic arm: a system for the study of spinal circuits', first_author = 'Hannaford', doi = '10.1007/bf02584440', link = 'https://doi.org/10.1007/bf02584440'
  where seed and doi is null and label = 'Hannaford et al. (1995)';
update papers set title = 'SKOOTR: A SKating, Omni-Oriented, Tripedal Robot', first_author = 'Hung', doi = '10.1109/icra55743.2025.11127357', link = 'https://doi.org/10.1109/icra55743.2025.11127357'
  where seed and doi is null and label = 'Hung et al. (2025)';
update papers set title = 'Cockroaches traverse crevices, crawl rapidly in confined spaces, and inspire a soft, legged robot', first_author = 'Jayaram', doi = '10.1073/pnas.1514591113', link = 'https://doi.org/10.1073/pnas.1514591113'
  where seed and doi is null and label = 'Jayaram & Full (2016)';
update papers set title = 'Smooth vertical surface climbing with directional adhesion', first_author = 'Kim', doi = '10.1109/tro.2007.909786', link = 'https://doi.org/10.1109/tro.2007.909786'
  where seed and doi is null and label = 'Kim et al. (2008)';
update papers set title = 'A scalable pipeline for designing reconfigurable organisms', first_author = 'Kriegman', doi = '10.1073/pnas.1910837117', link = 'https://doi.org/10.1073/pnas.1910837117'
  where seed and doi is null and label = 'Kriegman et al. (2020)';
update papers set title = 'Grip and grasp: lizard claw inspired robotic manipulators', first_author = 'Lee', doi = '10.1002/adrr.202500183', link = 'https://doi.org/10.1002/adrr.202500183'
  where seed and doi is null and label = 'Lee et al. (2025)';
update papers set title = 'Reverse engineering the control law for schooling in zebrafish using virtual reality', first_author = 'Li', doi = '10.1126/scirobotics.adq6784', link = 'https://doi.org/10.1126/scirobotics.adq6784'
  where seed and doi is null and label = 'Li et al. (2025)';
update papers set title = 'Giraffe Neck Robot: First Step Toward a Powerful and Flexible Robot Prototyping Based on Giraffe Anatomy', first_author = 'Niikura', doi = '10.1109/lra.2022.3146611', link = 'https://doi.org/10.1109/lra.2022.3146611'
  where seed and doi is null and label = 'Niikura et al. (2022)';
update papers set title = 'Reverse-engineering the locomotion of a stem amniote', first_author = 'Nyakatura', doi = '10.1038/s41586-018-0851-2', link = 'https://doi.org/10.1038/s41586-018-0851-2'
  where seed and doi is null and label = 'Nyakatura et al. (2019)';
update papers set title = 'Tactical allocation of effort among multiple signals in sage grouse: an experiment with a robotic female', first_author = 'Patricelli', doi = '10.1093/beheco/arp155', link = 'https://doi.org/10.1093/beheco/arp155'
  where seed and doi is null and label = 'Patricelli & Krakauer (2010)';
update papers set title = 'A biomimetic robotic platform to study flight specializations of bats', first_author = 'Ramezani', doi = '10.1126/scirobotics.aal2505', link = 'https://doi.org/10.1126/scirobotics.aal2505'
  where seed and doi is null and label = 'Ramezani et al. (2017)';
update papers set title = 'Biomimetic strategies in kinetic architecture: a comparative analysis of nature-inspired roof and façade designs', first_author = 'Razoki', doi = '10.18280/ijdne.200608', link = 'https://doi.org/10.18280/ijdne.200608'
  where seed and doi is null and label = 'Razoki et al. (2025)';
update papers set title = 'Aesthetic of prosthetic devices: from medical equipment to a work of design', first_author = 'Sansoni', doi = '10.1007/978-3-319-29433-9_5', link = 'https://doi.org/10.1007/978-3-319-29433-9_5'
  where seed and doi is null and label = 'Sansoni et al. (2016)';
update papers set title = 'RHex: A simple and highly mobile hexapod robot', first_author = 'Saranli', doi = '10.1177/02783640122067570', link = 'https://doi.org/10.1177/02783640122067570'
  where seed and doi is null and label = 'Saranli et al. (2001)';
update papers set title = 'Emergent Sequential Motion Through Compliant Auxetic Shells', first_author = 'Sedal', doi = '10.1109/iros55552.2023.10341387', link = 'https://doi.org/10.1109/iros55552.2023.10341387'
  where seed and doi is null and label = 'Sedal et al. (2023)';
update papers set title = 'Luminance-dependent visual processing enables moth flight in low light', first_author = 'Sponberg', doi = '10.1126/science.aaa3042', link = 'https://doi.org/10.1126/science.aaa3042'
  where seed and doi is null and label = 'Sponberg et al. (2015)';
update papers set title = 'A physical model of mantis shrimp for exploring the dynamics of ultrafast systems', first_author = 'Steinhardt', doi = '10.1073/pnas.2026833118', link = 'https://doi.org/10.1073/pnas.2026833118'
  where seed and doi is null and label = 'Steinhardt et al. (2021)';
update papers set title = 'A sensorized blackberry proxy for learning soft fruit harvesting', first_author = 'VanAtter', doi = '10.1109/robosoft67810.2026.11522859', link = 'https://doi.org/10.1109/robosoft67810.2026.11522859'
  where seed and doi is null and label = 'VanAtter et al. (2026)';
update papers set title = 'SpiRobs: logarithmic spiral-shaped robots for versatile grasping across scales', first_author = 'Wang', doi = '10.1016/j.device.2024.100646', link = 'https://doi.org/10.1016/j.device.2024.100646'
  where seed and doi is null and label = 'Wang et al. (2025)';
update papers set title = 'Necrobotics: Biotic Materials as Ready-to-Use Actuators', first_author = 'Yap', doi = '10.1002/advs.202201174', link = 'https://doi.org/10.1002/advs.202201174'
  where seed and doi is null and label = 'Yap et al. (2022)';
update papers set title = 'Compliant suction gripper with seamless deployment and retraction for robust picking against depth and tilt errors', first_author = 'Yoo', doi = '10.1109/lra.2023.3238903', link = 'https://doi.org/10.1109/lra.2023.3238903'
  where seed and doi is null and label = 'Yoo et al. (2023)';
update papers set title = 'Design and characterisation of a tendon-driven artificial pelvic floor muscle', first_author = 'Zekaria', doi = '10.1109/robosoft67810.2026.11522944', link = 'https://doi.org/10.1109/robosoft67810.2026.11522944'
  where seed and doi is null and label = 'Zekaria et al. (2026)';
update papers set title = 'Launching engineered prototypes to better understand the factors that influence click beetle jump capacity', first_author = 'Zhang', doi = '10.1109/ccta54093.2023.10252639', link = 'https://doi.org/10.1109/ccta54093.2023.10252639'
  where seed and doi is null and label = 'Zhang et al. (2023)';

select label, title from papers where coalesce(doi, '') = '' order by label;
