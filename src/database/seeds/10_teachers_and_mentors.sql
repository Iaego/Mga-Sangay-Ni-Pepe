-- =============================================================================
-- Teachers and mentors
-- From "PI 100 FINAL PROJECT", Teachers and mentors section. Fedor Jagor and Rudolf Virchow
-- are already in 03: this file adds their links, and Jagor’s book’s year.
-- The document lists sources only for the family sections, so nothing here is
-- cited yet: add sources before submitting.
--
-- Load after schema.sql and 01, 03 and 08.
-- Years marked "year added" are not from the research notes: each says where it
-- comes from, so confirm it before submitting. NULL means no year could be confirmed.
-- =============================================================================

USE mga_sangay_ni_pepe;
-- Match the schema's collation so slug and citation lookups compare cleanly.
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

-- ---------------------------------------------------------------- entities
INSERT INTO entities (slug, name, type, category, start_year, end_year, bio) VALUES
  ('justiniano-aquino-cruz', 'Justiniano Aquino Cruz', 'person', 'teachers_and_mentors', NULL, NULL,
   'Biñan schoolmaster (1869–1871) who taught Rizal Spanish and Latin grammar under strict discipline, then told Francisco Mercado that José had outgrown Biñan and belonged in Manila.'),
  ('ateneo-municipal', 'Ateneo Municipal de Manila', 'organization', 'teachers_and_mentors', NULL, NULL,
   'Jesuit school in Manila where Rizal studied from 1872.'),
  ('francisco-de-paula-sanchez', 'Francisco de Paula Sánchez, S.J.', 'person', 'teachers_and_mentors', NULL, NULL,
   'Rizal’s favorite Jesuit professor at the Ateneo, who honed his poetry, rhetoric and Spanish composition. He publicly defended Noli Me Tángere, and visited Rizal in Dapitan, where they built a giant relief map of Mindanao in the town plaza.'),
  ('louis-de-wecker', 'Louis de Wecker', 'person', 'teachers_and_mentors', NULL, NULL,
   'Leading Paris ophthalmologist who took Rizal on as a clinical assistant (1885–1886). Rizal learned advanced eye surgery, including cataract extraction, treating dozens of patients a day.'),
  ('otto-becker', 'Otto Becker', 'person', 'teachers_and_mentors', NULL, NULL,
   'German ophthalmologist and director of the University Eye Hospital in Heidelberg, who taught Rizal eye pathology and diagnosis in 1886.'),
  ('a-las-flores-de-heidelberg', 'A las Flores de Heidelberg', 'work', 'teachers_and_mentors', 1886, NULL,
   '“To the Flowers of Heidelberg”, the poem Rizal wrote while studying in Heidelberg.'),
  ('berlin-anthropological-society', 'Berlin Anthropological Society', 'organization', 'teachers_and_mentors', NULL, NULL,
   'Learned society in Berlin that Rizal joined with Rudolf Virchow’s sponsorship.');

-- ------------------------------------------------- entities from other files
-- The document dates Jagor's Travels in the Philippines to 1873.
UPDATE entities SET start_year = 1873 WHERE slug = 'reisen-in-den-philippinen' AND start_year IS NULL;

-- ----------------------------------------------------------- relationships
-- Each label reads as a sentence: "<source> <label> <target>".
-- A misspelled or not-yet-loaded slug makes its lookup NULL, and the NOT NULL id
-- columns stop the load: "Column 'source_id' (or 'target_id') cannot be null".
-- The error names the column, not the row: check that column's slugs below, then
-- rerun seed_all.sql (it rebuilds the tables, so nothing is inserted twice).
INSERT INTO relationships (source_id, target_id, rel_type, label, year)
SELECT (SELECT e.id FROM entities e WHERE e.slug = r.src),
       (SELECT e.id FROM entities e WHERE e.slug = r.tgt),
       r.rel_type, r.label, r.year
FROM (
            SELECT 'justiniano-aquino-cruz' AS src, 'rizal' AS tgt, 'teacher' AS rel_type, 'taught Spanish and Latin, at Biñan,' AS label, 1869 AS year
  UNION ALL SELECT 'rizal', 'ateneo-municipal', 'studied', 'enrolled, as “Rizal”, at the', 1872
  UNION ALL SELECT 'francisco-de-paula-sanchez', 'rizal', 'teacher', 'taught poetry and rhetoric, at the Ateneo,', 1875  -- year added: Sánchez taught Rizal in his later Ateneo years, from about 1875: confirm
  UNION ALL SELECT 'francisco-de-paula-sanchez', 'noli-me-tangere', 'defended', 'publicly defended', 1887  -- year added: the novel was published, and attacked, in 1887
  UNION ALL SELECT 'francisco-de-paula-sanchez', 'dapitan-exile', 'visited', 'visited Rizal, and built a relief map of Mindanao, during the', 1892
  UNION ALL SELECT 'louis-de-wecker', 'rizal', 'teacher', 'trained in eye surgery, in Paris,', 1885
  UNION ALL SELECT 'otto-becker', 'rizal', 'teacher', 'taught eye pathology, in Heidelberg,', 1886
  UNION ALL SELECT 'rizal', 'a-las-flores-de-heidelberg', 'authored', 'wrote, in Heidelberg,', 1886
  UNION ALL SELECT 'reisen-in-den-philippinen', 'rizal', 'inspired', 'inspired, with its prediction of Spain’s fall and America’s rise,', 1886  -- year added: the document dates Rizal’s Berlin mentors to 1886–1887
  UNION ALL SELECT 'rudolf-virchow', 'rizal', 'sponsored', 'sponsored the induction into the Berlin Anthropological Society of', 1887  -- year added: the document dates Rizal’s Berlin mentors to 1886–1887; the induction was in 1887
  UNION ALL SELECT 'rizal', 'berlin-anthropological-society', 'member', 'was inducted into the', 1887  -- year added: the document dates Rizal’s Berlin mentors to 1886–1887; the induction was in 1887
) AS r;

