-- =============================================================================
-- Trial and execution
-- From "Rizal's Masonry and Revolution connections", Trial and execution section.
--
-- Load after schema.sql and 01 and 05.
-- Years marked "year added" are not from the research notes: each says where it
-- comes from, so confirm it before submitting. NULL means no year could be confirmed.
-- =============================================================================

USE mga_sangay_ni_pepe;
-- Match the schema's collation so slug and citation lookups compare cleanly.
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

-- ---------------------------------------------------------------- entities
INSERT INTO entities (slug, name, type, category, start_year, end_year, bio) VALUES
  ('court-martial', 'Court martial of Rizal', 'event', 'trial_and_execution', 1896, NULL,
   'Spanish military trial at which Rizal was sentenced to death.'),
  ('execution', 'Execution of Rizal', 'event', 'trial_and_execution', 1896, NULL,
   'Rizal was shot in Manila on December 30, 1896.'),
  ('manifesto-dec-1896', 'Manifesto of December 15, 1896', 'work', 'trial_and_execution', 1896, NULL,
   'Statement Rizal wrote while awaiting trial, condemning the uprising. The authorities kept it from being released.'),
  ('luis-taviel-de-andrade', 'Luis Taviel de Andrade', 'person', 'trial_and_execution', NULL, NULL,
   'Spanish army lieutenant; Rizal’s defense counsel and brother of his 1887 bodyguard.'),
  -- ⚠ weak source (weak source: confirm against a stronger one)
  ('jose-togores-arjona', 'José Togores Arjona', 'person', 'trial_and_execution', NULL, NULL,
   'Spanish army lieutenant colonel.'),
  ('camilo-de-polavieja', 'Camilo de Polavieja', 'person', 'trial_and_execution', NULL, NULL,
   'Spanish Governor-General of the Philippines.'),
  ('ramon-blanco', 'Ramón Blanco', 'person', 'trial_and_execution', NULL, NULL,
   'Spanish Governor-General of the Philippines, Polavieja’s predecessor.');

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
            SELECT 'rizal' AS src, 'court-martial' AS tgt, 'tried' AS rel_type, 'was tried by the' AS label, 1896 AS year
  UNION ALL SELECT 'court-martial', 'execution', 'led_to', 'sentenced Rizal to the', 1896
  UNION ALL SELECT 'rizal', 'execution', 'died', 'died in the', 1896
  UNION ALL SELECT 'luis-taviel-de-andrade', 'court-martial', 'defended', 'was Rizal’s defense counsel at the', 1896
  UNION ALL SELECT 'jose-togores-arjona', 'court-martial', 'presided', 'was president of the', 1896
  UNION ALL SELECT 'camilo-de-polavieja', 'rizal', 'sentenced', 'signed, on December 28, 1896, the death sentence of', 1896
  UNION ALL SELECT 'ramon-blanco', 'camilo-de-polavieja', 'preceded', 'was Governor-General, before Rizal’s case passed to', 1896
  UNION ALL SELECT 'rizal', 'manifesto-dec-1896', 'authored', 'wrote, while awaiting trial,', 1896
  UNION ALL SELECT 'manifesto-dec-1896', 'katipunan', 'condemned', 'condemned the uprising of', 1896
) AS r;

-- ----------------------------------------------------------------- sources
-- Skips a source another file already added, so files can share one.
INSERT INTO sources (citation, url)
SELECT c.citation, c.url
FROM (
            SELECT 'joserizal.com' AS citation, NULL AS url
  UNION ALL SELECT 'Blog (weak source: confirm against a stronger one)', NULL
  UNION ALL SELECT 'Inquirer', NULL
  UNION ALL SELECT 'Filipinas Heritage Library', NULL
) AS c
WHERE NOT EXISTS (SELECT 1 FROM sources x WHERE x.citation = c.citation);

-- ---------------------------------------------------------- entity_sources
-- An unknown slug or citation fails the same way as in relationships.
INSERT INTO entity_sources (entity_id, source_id)
SELECT (SELECT e.id FROM entities e WHERE e.slug = x.slug),
       (SELECT src.id FROM sources src WHERE src.citation = x.citation)
FROM (
            SELECT 'luis-taviel-de-andrade' AS slug, 'joserizal.com' AS citation
  UNION ALL SELECT 'jose-togores-arjona', 'Blog (weak source: confirm against a stronger one)'
  UNION ALL SELECT 'camilo-de-polavieja', 'joserizal.com'
  UNION ALL SELECT 'ramon-blanco', 'joserizal.com'
  UNION ALL SELECT 'manifesto-dec-1896', 'joserizal.com'
  UNION ALL SELECT 'manifesto-dec-1896', 'Inquirer'
  UNION ALL SELECT 'manifesto-dec-1896', 'Filipinas Heritage Library'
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
            SELECT 'luis-taviel-de-andrade' AS src, 'court-martial' AS tgt, 'defended' AS rel_type, 'joserizal.com' AS citation
  UNION ALL SELECT 'jose-togores-arjona', 'court-martial', 'presided', 'Blog (weak source: confirm against a stronger one)'
  UNION ALL SELECT 'camilo-de-polavieja', 'rizal', 'sentenced', 'joserizal.com'
  UNION ALL SELECT 'ramon-blanco', 'camilo-de-polavieja', 'preceded', 'joserizal.com'
  UNION ALL SELECT 'rizal', 'manifesto-dec-1896', 'authored', 'joserizal.com'
  UNION ALL SELECT 'rizal', 'manifesto-dec-1896', 'authored', 'Inquirer'
  UNION ALL SELECT 'rizal', 'manifesto-dec-1896', 'authored', 'Filipinas Heritage Library'
  UNION ALL SELECT 'manifesto-dec-1896', 'katipunan', 'condemned', 'joserizal.com'
  UNION ALL SELECT 'manifesto-dec-1896', 'katipunan', 'condemned', 'Inquirer'
  UNION ALL SELECT 'manifesto-dec-1896', 'katipunan', 'condemned', 'Filipinas Heritage Library'
) AS x;

