-- =============================================================================
-- Foreign friends and scholars
-- From "PI 100 FOREIGN FRIENDS". European scholars Rizal knew and wrote to.
--
-- Load after schema.sql and 01_rizal_and_works.sql.
-- Years marked "year added" are not from the research notes: each says where it
-- comes from, so confirm it before submitting. NULL means no year could be confirmed.
-- =============================================================================

USE mga_sangay_ni_pepe;
-- Match the schema's collation so slug and citation lookups compare cleanly.
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

-- ---------------------------------------------------------------- entities
INSERT INTO entities (slug, name, type, category, start_year, end_year, bio) VALUES
  ('ferdinand-blumentritt', 'Ferdinand Blumentritt', 'person', 'friends_and_scholars', NULL, NULL,
   'Austrian teacher who studied the Philippines without ever setting foot there. After meeting Rizal in person for only four days, he became Rizal’s closest friend in Europe.'),
  ('rudolf-virchow', 'Rudolf Virchow', 'person', 'friends_and_scholars', NULL, NULL,
   'German scholar called the “father of modern pathology”, whom Rizal admired.'),
  ('fedor-jagor', 'Fedor Jagor', 'person', 'friends_and_scholars', NULL, NULL,
   'German ethnologist whom Rizal met during his travels in Germany.'),
  ('die-cellularpathologie', 'Die Cellularpathologie', 'work', 'friends_and_scholars', 1858, NULL,
   'Rudolf Virchow’s book on cellular pathology, published in 1858. Rizal kept a personal copy.'),
  ('reisen-in-den-philippinen', 'Reisen in den Philippinen', 'work', 'friends_and_scholars', NULL, NULL,
   'Fedor Jagor’s account of his travels in the Philippines. Rizal found its Spanish translation inadequate and wanted to translate it himself.'),
  ('berlin-museum-of-ethnology', 'Berlin Museum of Ethnology', 'organization', 'friends_and_scholars', NULL, NULL,
   'Museum in Berlin to which Rizal donated 21 pieces of Philippine material culture through Fedor Jagor.');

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
            SELECT 'rizal' AS src, 'ferdinand-blumentritt' AS tgt, 'correspondence' AS rel_type, 'exchanged 210 letters and postcards over ten years with' AS label, 1886 AS year  -- year added: first letter, July 1886
  UNION ALL SELECT 'ferdinand-blumentritt', 'sucesos-annotated', 'contributed', 'wrote the introduction to', 1890
  UNION ALL SELECT 'ferdinand-blumentritt', 'el-filibusterismo', 'quoted_in', 'is quoted on the front of', 1891
  UNION ALL SELECT 'rudolf-virchow', 'die-cellularpathologie', 'authored', 'wrote', 1858
  UNION ALL SELECT 'rizal', 'die-cellularpathologie', 'owned', 'kept a personal copy of', NULL
  UNION ALL SELECT 'rizal', 'rudolf-virchow', 'met', 'offered, at a dinner in Berlin, to be studied ethnographically by', 1887  -- year added: Rizal’s Berlin stay, 1886–87
  UNION ALL SELECT 'rudolf-virchow', 'mi-ultimo-adios', 'received', 'received, with the news of Rizal’s death, a copy of', 1897  -- year added: news of the December 1896 execution reached Berlin in 1897
  UNION ALL SELECT 'rudolf-virchow', 'rizal', 'eulogized', 'eulogized before fellow scholars, a year after his death,', 1897
  UNION ALL SELECT 'rizal', 'fedor-jagor', 'met', 'met during his travels in Germany', 1886  -- year added: Berlin, 1886; Mojares places the first meeting in Paris
  UNION ALL SELECT 'fedor-jagor', 'reisen-in-den-philippinen', 'authored', 'wrote', 1873  -- year added: published 1873
  UNION ALL SELECT 'rizal', 'reisen-in-den-philippinen', 'translated', 'wanted to translate from the German', NULL
  UNION ALL SELECT 'rizal', 'berlin-museum-of-ethnology', 'donated', 'donated 21 pieces of Philippine material culture, through Fedor Jagor, to', 1888  -- year added: sent from London with a letter of July 3, 1888 (Berliner Blätter)
) AS r;

-- ----------------------------------------------------------------- sources
-- Skips a source another file already added, so files can share one.
INSERT INTO sources (citation, url)
SELECT c.citation, c.url
FROM (
            SELECT 'Rizal and Blumentritt, joserizal.com' AS citation, 'https://www.joserizal.com/people/rizal-and-blumentritt/' AS url
  UNION ALL SELECT 'Fedor Jagor, Rizal in the National Museum', 'https://rizal.nationalmuseum.gov.ph/scholar/fedor-jagor/'
  UNION ALL SELECT 'Rudolf Virchow, Rizal in the National Museum', 'https://rizal.nationalmuseum.gov.ph/scholar/rudolf-virchow/'
  UNION ALL SELECT 'Rizal in Germany, Rizal in the National Museum', 'https://rizal.nationalmuseum.gov.ph/rizal-in-germany/'
) AS c
WHERE NOT EXISTS (SELECT 1 FROM sources x WHERE x.citation = c.citation);

-- ---------------------------------------------------------- entity_sources
-- An unknown slug or citation fails the same way as in relationships.
INSERT INTO entity_sources (entity_id, source_id)
SELECT (SELECT e.id FROM entities e WHERE e.slug = x.slug),
       (SELECT src.id FROM sources src WHERE src.citation = x.citation)
FROM (
            SELECT 'ferdinand-blumentritt' AS slug, 'Rizal and Blumentritt, joserizal.com' AS citation
  UNION ALL SELECT 'rudolf-virchow', 'Rudolf Virchow, Rizal in the National Museum'
  UNION ALL SELECT 'die-cellularpathologie', 'Rudolf Virchow, Rizal in the National Museum'
  UNION ALL SELECT 'fedor-jagor', 'Fedor Jagor, Rizal in the National Museum'
  UNION ALL SELECT 'reisen-in-den-philippinen', 'Fedor Jagor, Rizal in the National Museum'
  UNION ALL SELECT 'berlin-museum-of-ethnology', 'Fedor Jagor, Rizal in the National Museum'
  UNION ALL SELECT 'berlin-museum-of-ethnology', 'Rizal in Germany, Rizal in the National Museum'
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
            SELECT 'rizal' AS src, 'ferdinand-blumentritt' AS tgt, 'correspondence' AS rel_type, 'Rizal and Blumentritt, joserizal.com' AS citation
  UNION ALL SELECT 'ferdinand-blumentritt', 'sucesos-annotated', 'contributed', 'Rizal and Blumentritt, joserizal.com'
  UNION ALL SELECT 'ferdinand-blumentritt', 'el-filibusterismo', 'quoted_in', 'Rizal and Blumentritt, joserizal.com'
  UNION ALL SELECT 'rudolf-virchow', 'die-cellularpathologie', 'authored', 'Rudolf Virchow, Rizal in the National Museum'
  UNION ALL SELECT 'rizal', 'die-cellularpathologie', 'owned', 'Rudolf Virchow, Rizal in the National Museum'
  UNION ALL SELECT 'rizal', 'rudolf-virchow', 'met', 'Rudolf Virchow, Rizal in the National Museum'
  UNION ALL SELECT 'rizal', 'rudolf-virchow', 'met', 'Rizal in Germany, Rizal in the National Museum'
  UNION ALL SELECT 'rudolf-virchow', 'mi-ultimo-adios', 'received', 'Rudolf Virchow, Rizal in the National Museum'
  UNION ALL SELECT 'rudolf-virchow', 'rizal', 'eulogized', 'Rudolf Virchow, Rizal in the National Museum'
  UNION ALL SELECT 'rizal', 'fedor-jagor', 'met', 'Fedor Jagor, Rizal in the National Museum'
  UNION ALL SELECT 'rizal', 'fedor-jagor', 'met', 'Rizal in Germany, Rizal in the National Museum'
  UNION ALL SELECT 'fedor-jagor', 'reisen-in-den-philippinen', 'authored', 'Fedor Jagor, Rizal in the National Museum'
  UNION ALL SELECT 'rizal', 'reisen-in-den-philippinen', 'translated', 'Fedor Jagor, Rizal in the National Museum'
  UNION ALL SELECT 'rizal', 'berlin-museum-of-ethnology', 'donated', 'Fedor Jagor, Rizal in the National Museum'
  UNION ALL SELECT 'rizal', 'berlin-museum-of-ethnology', 'donated', 'Rizal in Germany, Rizal in the National Museum'
) AS x;

