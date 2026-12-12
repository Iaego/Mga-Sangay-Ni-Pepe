-- =============================================================================
-- The retraction controversy
-- From "Rizal's Masonry and Revolution connections", Retraction section.
-- A document said to be Rizal's retraction, renouncing Masonry, surfaced after his
-- execution. Historians still dispute whether it is genuine.
--
-- Load after schema.sql and 01 and 04.
-- Years marked "year added" are not from the research notes: each says where it
-- comes from, so confirm it before submitting. NULL means no year could be confirmed.
-- =============================================================================

USE mga_sangay_ni_pepe;
-- Match the schema's collation so slug and citation lookups compare cleanly.
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

-- ---------------------------------------------------------------- entities
INSERT INTO entities (slug, name, type, category, start_year, end_year, bio) VALUES
  ('retraction', 'Rizal’s retraction', 'work', 'retraction', 1896, NULL,
   'Document said to be Rizal’s retraction of Masonry, which surfaced after his execution. Historians still dispute whether it is genuine.'),
  ('bernardino-nozaleda', 'Bernardino Nozaleda', 'person', 'retraction', NULL, NULL,
   'Dominican Archbishop of Manila.'),
  ('vicente-balaguer', 'Vicente Balaguer, S.J.', 'person', 'retraction', NULL, NULL,
   'Jesuit priest who befriended Rizal in Dapitan and became the main eyewitness to the retraction.'),
  ('pio-pi', 'Pío Pi, S.J.', 'person', 'retraction', NULL, NULL,
   'Jesuit, Balaguer’s superior.'),
  ('jose-vilaclara', 'José Vilaclara, S.J.', 'person', 'retraction', NULL, NULL,
   'Jesuit priest who visited Rizal on his last day.'),
  ('federico-faura', 'Federico Faura, S.J.', 'person', 'retraction', NULL, NULL,
   'Jesuit priest who visited Rizal on his last day.'),
  ('estanislao-march', 'Estanislao March, S.J.', 'person', 'retraction', NULL, NULL,
   'Jesuit priest who visited Rizal on his last day.'),
  ('manuel-garcia', 'Manuel Garcia, C.M.', 'person', 'retraction', NULL, NULL,
   'Vincentian priest who found the “original” retraction in 1935.'),
  ('h-otley-beyer', 'H. Otley Beyer', 'person', 'retraction', NULL, NULL,
   'American anthropologist.'),
  ('rafael-palma', 'Rafael Palma', 'person', 'retraction', NULL, NULL,
   'Filipino writer and Rizal biographer.'),
  ('ricardo-pascual', 'Ricardo Pascual', 'person', 'retraction', NULL, NULL,
   'Filipino scholar.');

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
            SELECT 'retraction' AS src, 'freemasonry' AS tgt, 'renounces' AS rel_type, 'renounces' AS label, 1896 AS year
  UNION ALL SELECT 'bernardino-nozaleda', 'retraction', 'drafted', 'sent the first draft, which Rizal reportedly rejected as too long, of', 1896
  UNION ALL SELECT 'vicente-balaguer', 'rizal', 'friend', 'befriended in Dapitan', NULL
  UNION ALL SELECT 'vicente-balaguer', 'retraction', 'witnessed', 'was the main eyewitness to', 1896
  UNION ALL SELECT 'vicente-balaguer', 'retraction', 'published', 'anonymously wrote the account in La Juventud (February 14, 1897) of', 1897
  UNION ALL SELECT 'vicente-balaguer', 'pio-pi', 'correspondence', 'wrote about the “exact copy” of the retraction to', 1910
  UNION ALL SELECT 'jose-vilaclara', 'rizal', 'visited', 'visited on his last day', 1896
  UNION ALL SELECT 'federico-faura', 'rizal', 'visited', 'visited on his last day', 1896
  UNION ALL SELECT 'estanislao-march', 'rizal', 'visited', 'visited on his last day', 1896
  UNION ALL SELECT 'josephine-bracken', 'rizal', 'married', 'is said by the Jesuits and a police report, though no certificate has been found, to have married', 1896
  UNION ALL SELECT 'manuel-garcia', 'retraction', 'found', 'found, on May 18, 1935, an “original”, differing from the Jesuits’ copies, of', 1935
  UNION ALL SELECT 'h-otley-beyer', 'retraction', 'authenticated', 'examined the handwriting and judged genuine', 1935  -- year added: examined after the document surfaced in 1935
  UNION ALL SELECT 'rafael-palma', 'retraction', 'disputed', 'called a forgery', 1949  -- year added: in his Biografía de Rizal, published 1949
  UNION ALL SELECT 'ricardo-pascual', 'retraction', 'disputed', 'compared with Rizal’s last writings and questioned', 1950  -- year added: in Rizal Beyond the Grave, 1950
) AS r;

-- ----------------------------------------------------------------- sources
-- Skips a source another file already added, so files can share one.
INSERT INTO sources (citation, url)
SELECT c.citation, c.url
FROM (
            SELECT 'Varsitarian' AS citation, NULL AS url
  UNION ALL SELECT 'joserizal.ph', NULL
  UNION ALL SELECT 'joserizal.com', NULL
  UNION ALL SELECT 'Escalante, Kyoto Review', NULL
) AS c
WHERE NOT EXISTS (SELECT 1 FROM sources x WHERE x.citation = c.citation);

-- ---------------------------------------------------------- entity_sources
-- An unknown slug or citation fails the same way as in relationships.
INSERT INTO entity_sources (entity_id, source_id)
SELECT (SELECT e.id FROM entities e WHERE e.slug = x.slug),
       (SELECT src.id FROM sources src WHERE src.citation = x.citation)
FROM (
            SELECT 'retraction' AS slug, 'Varsitarian' AS citation
  UNION ALL SELECT 'bernardino-nozaleda', 'Varsitarian'
  UNION ALL SELECT 'vicente-balaguer', 'Varsitarian'
  UNION ALL SELECT 'vicente-balaguer', 'joserizal.ph'
  UNION ALL SELECT 'pio-pi', 'joserizal.ph'
  UNION ALL SELECT 'jose-vilaclara', 'joserizal.com'
  UNION ALL SELECT 'federico-faura', 'joserizal.com'
  UNION ALL SELECT 'estanislao-march', 'joserizal.com'
  UNION ALL SELECT 'manuel-garcia', 'joserizal.ph'
  UNION ALL SELECT 'h-otley-beyer', 'joserizal.com'
  UNION ALL SELECT 'rafael-palma', 'joserizal.com'
  UNION ALL SELECT 'ricardo-pascual', 'Escalante, Kyoto Review'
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
            SELECT 'bernardino-nozaleda' AS src, 'retraction' AS tgt, 'drafted' AS rel_type, 'Varsitarian' AS citation
  UNION ALL SELECT 'vicente-balaguer', 'rizal', 'friend', 'Varsitarian'
  UNION ALL SELECT 'vicente-balaguer', 'rizal', 'friend', 'joserizal.ph'
  UNION ALL SELECT 'vicente-balaguer', 'retraction', 'witnessed', 'Varsitarian'
  UNION ALL SELECT 'vicente-balaguer', 'retraction', 'witnessed', 'joserizal.ph'
  UNION ALL SELECT 'vicente-balaguer', 'retraction', 'published', 'Varsitarian'
  UNION ALL SELECT 'vicente-balaguer', 'retraction', 'published', 'joserizal.ph'
  UNION ALL SELECT 'vicente-balaguer', 'pio-pi', 'correspondence', 'joserizal.ph'
  UNION ALL SELECT 'jose-vilaclara', 'rizal', 'visited', 'joserizal.com'
  UNION ALL SELECT 'federico-faura', 'rizal', 'visited', 'joserizal.com'
  UNION ALL SELECT 'estanislao-march', 'rizal', 'visited', 'joserizal.com'
  UNION ALL SELECT 'josephine-bracken', 'rizal', 'married', 'joserizal.com'
  UNION ALL SELECT 'manuel-garcia', 'retraction', 'found', 'joserizal.ph'
  UNION ALL SELECT 'h-otley-beyer', 'retraction', 'authenticated', 'joserizal.com'
  UNION ALL SELECT 'rafael-palma', 'retraction', 'disputed', 'joserizal.com'
  UNION ALL SELECT 'ricardo-pascual', 'retraction', 'disputed', 'Escalante, Kyoto Review'
) AS x;

