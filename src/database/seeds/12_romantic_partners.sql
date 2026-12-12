-- =============================================================================
-- Romantic partners and personal ties
-- From "PI 100 FINAL PROJECT", "Romantic partners & personal ties". Josephine Bracken is
-- already in 01: this file fills in her years and bio.
-- The document lists sources only for the family sections, so nothing here is
-- cited yet: add sources before submitting.
--
-- Load after schema.sql and 01, 06 and 08.
-- Years marked "year added" are not from the research notes: each says where it
-- comes from, so confirm it before submitting. NULL means no year could be confirmed.
-- =============================================================================

USE mga_sangay_ni_pepe;
-- Match the schema's collation so slug and citation lookups compare cleanly.
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

-- ---------------------------------------------------------------- entities
INSERT INTO entities (slug, name, type, category, start_year, end_year, bio) VALUES
  ('leonor-rivera', 'Leonor Rivera', 'person', 'romance', 1867, 1893,
   'Rizal’s cousin from Camiling, Tarlac, and his longest attachment (11 years); the model for María Clara in Noli Me Tángere. Their engagement ended when her mother intercepted their letters and married her to the Englishman Henry Kipping.'),
  ('segunda-katigbak', 'Segunda Katigbak', 'person', 'romance', NULL, NULL,
   'Rizal’s first love, in Manila in 1877, and his sister Olympia’s classmate at La Concordia College.'),
  ('consuelo-ortiga', 'Consuelo Ortiga y Pérez', 'person', 'romance', NULL, NULL,
   'Daughter of the liberal Spanish official Don Pablo Ortiga in Madrid. Rizal dedicated a poem to her, then stepped back out of loyalty to Leonor Rivera and to his friend Eduardo de Lete.'),
  ('o-sei-san', 'O-Sei-San (Seiko Usui)', 'person', 'romance', NULL, NULL,
   'Samurai’s daughter who was Rizal’s interpreter, guide and companion in Japan in 1888.'),
  ('gertrude-beckett', 'Gertrude Beckett', 'person', 'romance', NULL, NULL,
   'Called “Gettie”. Daughter of Rizal’s London landlord, who helped with his sculptures in 1888; he left London rather than deepen the attachment.'),
  ('suzanne-jacoby', 'Suzanne Jacoby', 'person', 'romance', NULL, NULL,
   'Niece of Rizal’s landladies in Belgium, with whom he had a brief romance in 1890 while writing El Filibusterismo.'),
  ('nellie-boustead', 'Nellie Boustead', 'person', 'romance', NULL, NULL,
   'Wealthy Anglo-Filipina whom Rizal seriously thought of marrying in Biarritz in 1891; the match failed over her demand that he convert and her mother’s doubts.');

-- ------------------------------------------------- entities from other files
-- Josephine Bracken was added in 01 with no years.
UPDATE entities SET start_year = 1876, end_year = 1902,
  bio = 'Irish woman from Hong Kong who brought her blind adoptive father, George Taufer, to Dapitan for eye treatment in 1895. She became Rizal’s common-law wife, the “dulce extranjera” of Mi Último Adiós, stayed with him until his execution, and later joined the revolutionary forces in Cavite.'
WHERE slug = 'josephine-bracken';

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
            SELECT 'leonor-rivera' AS src, 'rizal' AS tgt, 'romance' AS rel_type, 'was engaged for eleven years to' AS label, 1879 AS year  -- year added: an 11-year attachment that ended with her 1890 marriage
  UNION ALL SELECT 'leonor-rivera', 'noli-me-tangere', 'inspired', 'was the model for María Clara in', 1887  -- year added: year Noli Me Tángere was published
  UNION ALL SELECT 'segunda-katigbak', 'rizal', 'romance', 'was the first love, in Manila, of', 1877
  UNION ALL SELECT 'segunda-katigbak', 'olympia-rizal', 'classmate', 'was a La Concordia classmate of', 1877
  UNION ALL SELECT 'consuelo-ortiga', 'rizal', 'romance', 'received a poem, in Madrid, from', 1882
  UNION ALL SELECT 'o-sei-san', 'rizal', 'romance', 'was the guide and companion, in Tokyo, of', 1888
  UNION ALL SELECT 'gertrude-beckett', 'rizal', 'romance', 'helped, in London, with the sculptures of', 1888
  UNION ALL SELECT 'suzanne-jacoby', 'rizal', 'romance', 'had a brief romance, in Belgium, with', 1890
  UNION ALL SELECT 'nellie-boustead', 'rizal', 'romance', 'nearly became engaged, in Biarritz, to', 1891
  UNION ALL SELECT 'josephine-bracken', 'mi-ultimo-adios', 'named_in', 'is the “dulce extranjera” of', 1896
) AS r;

