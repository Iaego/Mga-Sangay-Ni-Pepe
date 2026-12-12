-- Rebuilds the database and loads every seed file, in order.
-- Run from this folder (src/database) with the mysql client:
--   mysql -u root -p < seed_all.sql
-- With XAMPP the client is not on your PATH, and root has no password:
--   /Applications/XAMPP/xamppfiles/bin/mysql -u root < seed_all.sql
-- SOURCE is a mysql client command: in MySQL Workbench, open and run each file
-- in this order instead.

SOURCE schema.sql;
SOURCE seeds/01_rizal_and_works.sql;
SOURCE seeds/02_propaganda_movement.sql;
SOURCE seeds/03_friends_and_scholars.sql;
SOURCE seeds/04_freemasonry.sql;
SOURCE seeds/05_revolution_and_laliga.sql;
SOURCE seeds/06_retraction_controversy.sql;
SOURCE seeds/07_trial_and_execution.sql;
SOURCE seeds/08_family.sql;
SOURCE seeds/09_uncles.sql;
SOURCE seeds/10_teachers_and_mentors.sql;
SOURCE seeds/11_influences.sql;
SOURCE seeds/12_romantic_partners.sql;
SOURCE seeds/13_essays_and_letters.sql;
