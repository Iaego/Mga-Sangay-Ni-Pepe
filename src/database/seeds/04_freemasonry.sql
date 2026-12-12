-- =============================================================================
-- Freemasonry
-- From "Rizal's Masonry and Revolution connections", Freemasonry sections.
-- Background for the cluster: Schumacher, "Philippine Masonry to 1890".
-- The notes name websites, not pages, so most sources have no URL yet.
--
-- Load after schema.sql and 01 and 02.
-- Years marked "year added" are not from the research notes: each says where it
-- comes from, so confirm it before submitting. NULL means no year could be confirmed.
-- =============================================================================

USE mga_sangay_ni_pepe;
-- Match the schema's collation so slug and citation lookups compare cleanly.
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

-- ---------------------------------------------------------------- entities
INSERT INTO entities (slug, name, type, category, start_year, end_year, bio) VALUES
  ('freemasonry', 'Freemasonry', 'organization', 'freemasonry', NULL, NULL,
   'Fraternal order whose Spanish lodges took in Rizal and many of his fellow reformists, who used them to spread their ideas.'),
  ('logia-acacia', 'Logia Acacia No. 9', 'organization', 'freemasonry', NULL, NULL,
   'Masonic lodge in Madrid.'),
  ('logia-solidaridad', 'Logia Solidaridad No. 53', 'organization', 'freemasonry', 1890, NULL,
   'Madrid lodge chartered under the Gran Oriente Español on May 15, 1890.'),
  ('logia-revolucion', 'Logia Revolución', 'organization', 'freemasonry', 1889, NULL,
   'Barcelona lodge founded in 1889 by Graciano López Jaena under the Gran Oriente Español.'),
  ('gran-oriente-espanol', 'Gran Oriente Español', 'organization', 'freemasonry', NULL, NULL,
   'The Spanish Masonic body, led by Miguel Morayta, that chartered the Filipino lodges.'),
  ('logia-nilad', 'Logia Nilad No. 144', 'organization', 'freemasonry', NULL, NULL,
   'The first Filipino lodge, in Manila. It grew out of a plan del Pilar and Rizal made in Spain in 1890.'),
  -- ⚠ weak source (weak source: confirm against a stronger one)
  ('miguel-morayta', 'Miguel Morayta', 'person', 'freemasonry', NULL, NULL,
   'Spanish historian and politician; Grand Master of the Gran Oriente Español.'),
  ('julio-llorente', 'Julio Llorente', 'person', 'freemasonry', NULL, NULL,
   'Filipino in the Madrid reform circle who revived Logia Solidaridad and served as its Master.'),
  ('teodoro-sandico', 'Teodoro Sandico', 'person', 'freemasonry', NULL, NULL,
   'Filipino propagandist in Spain.'),
  ('galicano-apacible', 'Galicano Apacible', 'person', 'freemasonry', NULL, NULL,
   'Physician and propagandist from Batangas.'),
  ('jose-alejandrino', 'José Alejandrino', 'person', 'freemasonry', NULL, NULL,
   'Engineer, later a revolutionary general.'),
  ('pedro-serrano-laktaw', 'Pedro Serrano Laktaw', 'person', 'freemasonry', NULL, NULL,
   'Teacher and lexicographer.'),
  ('jose-a-ramos', 'José A. Ramos', 'person', 'freemasonry', NULL, NULL,
   'Manila businessman; first Venerable Master of Logia Nilad.'),
  ('ambrosio-flores', 'Ambrosio Flores', 'person', 'freemasonry', NULL, NULL,
   'Mason in Manila, later a revolutionary general.'),
  ('juan-zulueta', 'Juan Zulueta', 'person', 'freemasonry', NULL, NULL,
   'Reformist in Manila.');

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
            SELECT 'rizal' AS src, 'logia-acacia' AS tgt, 'member' AS rel_type, 'joined, at 22, while studying at the Universidad Central,' AS label, 1883 AS year
  UNION ALL SELECT 'gran-oriente-espanol', 'logia-solidaridad', 'chartered', 'chartered', 1890
  UNION ALL SELECT 'rizal', 'logia-solidaridad', 'member', 'was raised a Master Mason at', 1890
  UNION ALL SELECT 'graciano-lopez-jaena', 'logia-revolucion', 'founded', 'founded and served as Master of', 1889
  UNION ALL SELECT 'logia-revolucion', 'gran-oriente-espanol', 'chartered_by', 'was founded under', 1889
  UNION ALL SELECT 'marcelo-del-pilar', 'rizal', 'planned', 'planned the Filipino lodges with', 1890
  UNION ALL SELECT 'rizal', 'logia-nilad', 'officer', 'was made Honorary Worshipful Master of', 1892
  UNION ALL SELECT 'miguel-morayta', 'gran-oriente-espanol', 'leader', 'was Grand Master of', 1889  -- year added: Grand Master from the body’s founding, 1889
  UNION ALL SELECT 'miguel-morayta', 'rizal', 'teacher', 'taught history in Madrid to', 1882  -- year added: year Rizal entered the Universidad Central
  UNION ALL SELECT 'miguel-morayta', 'freemasonry', 'recruited', 'is said by Jorge Bocobo to have drawn Rizal into', 1883  -- year added: year Rizal joined Masonry
  UNION ALL SELECT 'rizal', 'freemasonry', 'member', 'took the Masonic name “Dimasalang” in', 1883  -- year added: year Rizal joined Logia Acacia
  UNION ALL SELECT 'julio-llorente', 'logia-solidaridad', 'leader', 'revived and served as Master of', 1890  -- year added: year the lodge was chartered
  UNION ALL SELECT 'marcelo-del-pilar', 'logia-solidaridad', 'officer', 'was Senior Warden of', 1890  -- year added: year the lodge was chartered
  UNION ALL SELECT 'antonio-luna', 'logia-solidaridad', 'member', 'was a member of', 1890  -- year added: year the lodge was chartered
  UNION ALL SELECT 'teodoro-sandico', 'logia-solidaridad', 'member', 'was a member of', 1890  -- year added: year the lodge was chartered
  UNION ALL SELECT 'mariano-ponce', 'logia-revolucion', 'officer', 'was Secretary of', 1889  -- year added: year the lodge was founded
  UNION ALL SELECT 'galicano-apacible', 'logia-revolucion', 'initiated', 'was initiated at', 1889  -- year added: year the lodge was founded
  UNION ALL SELECT 'jose-alejandrino', 'logia-revolucion', 'initiated', 'was initiated at', 1889  -- year added: year the lodge was founded
  UNION ALL SELECT 'pedro-serrano-laktaw', 'logia-nilad', 'planned', 'carried to Manila the lodge plan that became', 1891
  UNION ALL SELECT 'jose-a-ramos', 'logia-nilad', 'leader', 'was the first Venerable Master of', 1892  -- year added: Nilad founded January 6, 1892
  UNION ALL SELECT 'ambrosio-flores', 'freemasonry', 'leader', 'led the Grand Regional Council that organized the Filipino lodges of', 1893
  UNION ALL SELECT 'marcelo-del-pilar', 'juan-zulueta', 'correspondence', 'wrote that Masonry in Spain was a means of propaganda to', NULL
  UNION ALL SELECT 'logia-acacia', 'freemasonry', 'part_of', 'was a lodge of', 1883  -- year added: year Rizal joined it
  UNION ALL SELECT 'logia-solidaridad', 'freemasonry', 'part_of', 'was a lodge of', 1890  -- year added: year it was chartered
  UNION ALL SELECT 'logia-nilad', 'freemasonry', 'part_of', 'was a lodge of', 1892  -- year added: year it was founded
) AS r;

-- ----------------------------------------------------------------- sources
-- Skips a source another file already added, so files can share one.
INSERT INTO sources (citation, url)
SELECT c.citation, c.url
FROM (
            SELECT 'philippinemasonry.org' AS citation, NULL AS url
  UNION ALL SELECT 'Grand Lodge of the Philippines, The Cabletow', NULL
  UNION ALL SELECT 'Iligan Lodge blog (weak source: confirm against a stronger one)', NULL
  UNION ALL SELECT 'Wikipedia', NULL
  UNION ALL SELECT 'UP Main Library', NULL
  UNION ALL SELECT 'Schumacher, “Philippine Masonry to 1890”', NULL
) AS c
WHERE NOT EXISTS (SELECT 1 FROM sources x WHERE x.citation = c.citation);

-- ---------------------------------------------------------- entity_sources
-- An unknown slug or citation fails the same way as in relationships.
INSERT INTO entity_sources (entity_id, source_id)
SELECT (SELECT e.id FROM entities e WHERE e.slug = x.slug),
       (SELECT src.id FROM sources src WHERE src.citation = x.citation)
FROM (
            SELECT 'freemasonry' AS slug, 'Schumacher, “Philippine Masonry to 1890”' AS citation
  UNION ALL SELECT 'logia-acacia', 'philippinemasonry.org'
  UNION ALL SELECT 'logia-solidaridad', 'philippinemasonry.org'
  UNION ALL SELECT 'logia-revolucion', 'philippinemasonry.org'
  UNION ALL SELECT 'gran-oriente-espanol', 'philippinemasonry.org'
  UNION ALL SELECT 'logia-nilad', 'Grand Lodge of the Philippines, The Cabletow'
  UNION ALL SELECT 'miguel-morayta', 'Iligan Lodge blog (weak source: confirm against a stronger one)'
  UNION ALL SELECT 'julio-llorente', 'philippinemasonry.org'
  UNION ALL SELECT 'teodoro-sandico', 'philippinemasonry.org'
  UNION ALL SELECT 'galicano-apacible', 'philippinemasonry.org'
  UNION ALL SELECT 'jose-alejandrino', 'philippinemasonry.org'
  UNION ALL SELECT 'pedro-serrano-laktaw', 'Grand Lodge of the Philippines, The Cabletow'
  UNION ALL SELECT 'jose-a-ramos', 'philippinemasonry.org'
  UNION ALL SELECT 'ambrosio-flores', 'Wikipedia'
  UNION ALL SELECT 'juan-zulueta', 'UP Main Library'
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
            SELECT 'rizal' AS src, 'logia-acacia' AS tgt, 'member' AS rel_type, 'philippinemasonry.org' AS citation
  UNION ALL SELECT 'gran-oriente-espanol', 'logia-solidaridad', 'chartered', 'philippinemasonry.org'
  UNION ALL SELECT 'rizal', 'logia-solidaridad', 'member', 'philippinemasonry.org'
  UNION ALL SELECT 'graciano-lopez-jaena', 'logia-revolucion', 'founded', 'philippinemasonry.org'
  UNION ALL SELECT 'logia-revolucion', 'gran-oriente-espanol', 'chartered_by', 'philippinemasonry.org'
  UNION ALL SELECT 'marcelo-del-pilar', 'rizal', 'planned', 'philippinemasonry.org'
  UNION ALL SELECT 'marcelo-del-pilar', 'rizal', 'planned', 'Grand Lodge of the Philippines, The Cabletow'
  UNION ALL SELECT 'rizal', 'logia-nilad', 'officer', 'Grand Lodge of the Philippines, The Cabletow'
  UNION ALL SELECT 'miguel-morayta', 'gran-oriente-espanol', 'leader', 'philippinemasonry.org'
  UNION ALL SELECT 'miguel-morayta', 'rizal', 'teacher', 'Iligan Lodge blog (weak source: confirm against a stronger one)'
  UNION ALL SELECT 'miguel-morayta', 'freemasonry', 'recruited', 'Iligan Lodge blog (weak source: confirm against a stronger one)'
  UNION ALL SELECT 'rizal', 'freemasonry', 'member', 'Iligan Lodge blog (weak source: confirm against a stronger one)'
  UNION ALL SELECT 'julio-llorente', 'logia-solidaridad', 'leader', 'philippinemasonry.org'
  UNION ALL SELECT 'marcelo-del-pilar', 'logia-solidaridad', 'officer', 'philippinemasonry.org'
  UNION ALL SELECT 'antonio-luna', 'logia-solidaridad', 'member', 'philippinemasonry.org'
  UNION ALL SELECT 'teodoro-sandico', 'logia-solidaridad', 'member', 'philippinemasonry.org'
  UNION ALL SELECT 'mariano-ponce', 'logia-revolucion', 'officer', 'philippinemasonry.org'
  UNION ALL SELECT 'galicano-apacible', 'logia-revolucion', 'initiated', 'philippinemasonry.org'
  UNION ALL SELECT 'jose-alejandrino', 'logia-revolucion', 'initiated', 'philippinemasonry.org'
  UNION ALL SELECT 'pedro-serrano-laktaw', 'logia-nilad', 'planned', 'Grand Lodge of the Philippines, The Cabletow'
  UNION ALL SELECT 'jose-a-ramos', 'logia-nilad', 'leader', 'philippinemasonry.org'
  UNION ALL SELECT 'ambrosio-flores', 'freemasonry', 'leader', 'Wikipedia'
  UNION ALL SELECT 'marcelo-del-pilar', 'juan-zulueta', 'correspondence', 'UP Main Library'
) AS x;

