-- =============================================================================
-- Uncles who shaped his childhood
-- From "PI 100 FINAL PROJECT", "Uncles who shaped his childhood (Calamba/Biñan)".
-- The links start at Rizal’s birth (1861): the document gives no years.
--
-- Load after schema.sql and 01.
-- Years marked "year added" are not from the research notes: each says where it
-- comes from, so confirm it before submitting. NULL means no year could be confirmed.
-- =============================================================================

USE mga_sangay_ni_pepe;
-- Match the schema's collation so slug and citation lookups compare cleanly.
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

-- ---------------------------------------------------------------- entities
INSERT INTO entities (slug, name, type, category, start_year, end_year, bio) VALUES
  ('tio-gregorio', 'Tío Gregorio', 'person', 'uncles', NULL, NULL,
   'Book-loving uncle who gave young José a passion for reading, critical thinking and hard work.'),
  ('tio-jose-alberto', 'Tío José Alberto', 'person', 'uncles', NULL, NULL,
   'Uncle educated in British India who nurtured José’s skill in sketching, painting and sculpture.'),
  ('tio-manuel', 'Tío Manuel', 'person', 'uncles', NULL, NULL,
   'Athletic uncle who trained the frail young José in exercise, swimming, fencing and wrestling.');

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
            SELECT 'tio-gregorio' AS src, 'rizal' AS tgt, 'uncle' AS rel_type, 'is the uncle who gave a love of reading to' AS label, 1861 AS year
  UNION ALL SELECT 'tio-jose-alberto', 'rizal', 'uncle', 'is the uncle who taught drawing, painting and sculpture to', 1861
  UNION ALL SELECT 'tio-manuel', 'rizal', 'uncle', 'is the uncle who taught swimming, fencing and wrestling to', 1861
) AS r;

-- ----------------------------------------------------------------- sources
-- Skips a source another file already added, so files can share one.
INSERT INTO sources (citation, url)
SELECT c.citation, c.url
FROM (
            SELECT 'Rizal family background, joserizal.com' AS citation, 'https://www.joserizal.com/life/rizal-family-background/' AS url
) AS c
WHERE NOT EXISTS (SELECT 1 FROM sources x WHERE x.citation = c.citation);

-- ---------------------------------------------------------- entity_sources
-- An unknown slug or citation fails the same way as in relationships.
INSERT INTO entity_sources (entity_id, source_id)
SELECT (SELECT e.id FROM entities e WHERE e.slug = x.slug),
       (SELECT src.id FROM sources src WHERE src.citation = x.citation)
FROM (
            SELECT 'tio-gregorio' AS slug, 'Rizal family background, joserizal.com' AS citation
  UNION ALL SELECT 'tio-jose-alberto', 'Rizal family background, joserizal.com'
  UNION ALL SELECT 'tio-manuel', 'Rizal family background, joserizal.com'
) AS x;

-- ---------------------------------------------------- relationship_sources
-- Each row must name a relationship above exactly (src, tgt, rel_type) and a listed citation.
INSERT INTO relationship_sources (relationship_id, source_id)
SELECT (SELECT rel.id FROM relationships rel
          JOIN entities a ON a.id = rel.source_id
          JOIN entities b ON b.id = rel.target_id
         WHERE a.slug = x.src AND b.slug = x.tgt AND rel.rel_type = x.rel_type),
       (SELECT src.id FROM sources src WHERE src.citation = x.citation)
FROM (
            SELECT 'tio-gregorio' AS src, 'rizal' AS tgt, 'uncle' AS rel_type, 'Rizal family background, joserizal.com' AS citation
  UNION ALL SELECT 'tio-jose-alberto', 'rizal', 'uncle', 'Rizal family background, joserizal.com'
  UNION ALL SELECT 'tio-manuel', 'rizal', 'uncle', 'Rizal family background, joserizal.com'
) AS x;

