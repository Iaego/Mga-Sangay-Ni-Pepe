-- =============================================================================
-- Propaganda Movement
-- From "PI 100 PROPAGANDA MOVEMENT". The Filipino reformists in Spain and their paper.
-- The NHCP book is listed for Ventura, del Pilar and Antonio Luna: the notes do not
-- say which entries it supports, so check that.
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
  ('propaganda-movement', 'Propaganda Movement', 'organization', 'propaganda_movement', NULL, NULL,
   'Campaign by Filipino reformists, mostly in Spain, for reforms in the Philippines under Spanish rule.'),
  ('la-solidaridad', 'La Solidaridad', 'organization', 'propaganda_movement', NULL, NULL,
   'Newspaper of the Propaganda Movement, founded by Graciano López Jaena.'),
  ('maximo-viola', 'Máximo Viola', 'person', 'propaganda_movement', NULL, NULL,
   'Physician from Bulacan who funded and saw through the publication of Noli Me Tángere.'),
  ('valentin-ventura', 'Valentín Ventura', 'person', 'propaganda_movement', NULL, NULL,
   'Friend of Rizal who financially supported the publication of El Filibusterismo.'),
  ('marcelo-del-pilar', 'Marcelo H. del Pilar', 'person', 'propaganda_movement', NULL, NULL,
   'Reformist lawyer and editor of La Solidaridad, its principal contributor.'),
  ('graciano-lopez-jaena', 'Graciano López Jaena', 'person', 'propaganda_movement', NULL, NULL,
   'Orator and founder of the newspaper La Solidaridad; one of the Propaganda Movement’s “Great Triumvirate” with Rizal and del Pilar.'),
  ('mariano-ponce', 'Mariano Ponce', 'person', 'propaganda_movement', NULL, NULL,
   'Physician and propagandist; a core member of the Propaganda Movement in Spain and a regular contributor to La Solidaridad.'),
  ('juan-luna', 'Juan Luna', 'person', 'propaganda_movement', NULL, NULL,
   'Acclaimed painter, praised by Rizal in his Brindis speech.'),
  ('felix-resurreccion-hidalgo', 'Félix Resurrección Hidalgo', 'person', 'propaganda_movement', NULL, NULL,
   'Painter praised alongside Juan Luna in Rizal’s Brindis speech.'),
  ('antonio-luna', 'Antonio Luna', 'person', 'propaganda_movement', NULL, NULL,
   'Pharmacist and scientist who wrote for La Solidaridad, later a general in the war against the United States.');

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
            SELECT 'rizal' AS src, 'propaganda-movement' AS tgt, 'member' AS rel_type, 'was one of the “Great Triumvirate” of' AS label, 1882 AS year  -- year added: year Rizal arrived in Spain
  UNION ALL SELECT 'marcelo-del-pilar', 'propaganda-movement', 'member', 'was one of the “Great Triumvirate” of', 1888  -- year added: year del Pilar left for Spain
  UNION ALL SELECT 'graciano-lopez-jaena', 'propaganda-movement', 'member', 'was one of the “Great Triumvirate” of', 1880  -- year added: year López Jaena arrived in Spain
  UNION ALL SELECT 'rizal', 'graciano-lopez-jaena', 'admired', 'called the most talented Filipino he had ever known', NULL
  UNION ALL SELECT 'graciano-lopez-jaena', 'la-solidaridad', 'founded', 'founded', 1889  -- year added: first issue, February 15, 1889
  UNION ALL SELECT 'maximo-viola', 'noli-me-tangere', 'funded', 'funded and saw through the publication of', 1887
  UNION ALL SELECT 'maximo-viola', 'propaganda-movement', 'member', 'supported and worked with members of', 1887  -- year added: year Viola was with Rizal in Europe
  UNION ALL SELECT 'valentin-ventura', 'el-filibusterismo', 'funded', 'financially supported the publication of', 1891
  UNION ALL SELECT 'valentin-ventura', 'rizal', 'friend', 'lived for a time in Paris with', 1889  -- year added: July 1889 to January 1890, 45 Rue de Maubeuge (RTVM)
  UNION ALL SELECT 'marcelo-del-pilar', 'el-amor-patrio', 'translated', 'translated into Tagalog', 1882  -- year added: printed in Diariong Tagalog, 1882
  UNION ALL SELECT 'marcelo-del-pilar', 'la-solidaridad', 'contributed', 'was the principal contributor to', 1889  -- year added: paper founded 1889; del Pilar editor from December 1889
  UNION ALL SELECT 'mariano-ponce', 'propaganda-movement', 'member', 'was a core member of', 1887  -- year added: year Ponce went to Spain to study medicine
  UNION ALL SELECT 'mariano-ponce', 'la-solidaridad', 'contributed', 'regularly wrote for', 1889  -- year added: year the paper was founded
  UNION ALL SELECT 'brindis', 'juan-luna', 'praised', 'praised', 1884
  UNION ALL SELECT 'brindis', 'felix-resurreccion-hidalgo', 'praised', 'praised', 1884
  UNION ALL SELECT 'antonio-luna', 'la-solidaridad', 'contributed', 'wrote for', 1889  -- year added: year the paper was founded
) AS r;

-- ----------------------------------------------------------------- sources
-- Skips a source another file already added, so files can share one.
INSERT INTO sources (citation, url)
SELECT c.citation, c.url
FROM (
            SELECT 'Máximo Viola, Provincial Government of Bulacan' AS citation, 'https://bulacan.gov.ph/general-info/maximo-viola/' AS url
  UNION ALL SELECT 'Today in Philippine history: October 17, 1857, Máximo Viola was born, Kahimyang', 'https://kahimyang.com/kauswagan/articles/691/today-in-philippine-history-october-17-1857-maximo-viola-was-born'
  UNION ALL SELECT 'Filipinos in History, vol. 2, National Historical Commission of the Philippines', 'https://nhcp-nmp-stg.beesites.net/nhcpmp/wp-content/uploads/_pda/2024/12/Filipinos-in-History-v.2.pdf'
  UNION ALL SELECT 'Graciano López Jaena: the birth of Filipino reform, Kahimyang', 'https://kahimyang.com/articles/3378/graciano-lopez-jaena-the-birth-of-filipino-reform'
  UNION ALL SELECT 'March 23, 1863: Mariano Ponce was born in Baliuag, Bulacan, Kahimyang', 'https://kahimyang.com/kauswagan/articles/1029/march-23-1863-mariano-ponce-was-born-in-baliuag-bulacan'
  UNION ALL SELECT 'Rizal’s Brindis speech, joserizal.com', 'https://www.joserizal.com/history/rizal-brindis-speech/'
  UNION ALL SELECT 'philippinemasonry.org', NULL
) AS c
WHERE NOT EXISTS (SELECT 1 FROM sources x WHERE x.citation = c.citation);

-- ---------------------------------------------------------- entity_sources
-- An unknown slug or citation fails the same way as in relationships.
INSERT INTO entity_sources (entity_id, source_id)
SELECT (SELECT e.id FROM entities e WHERE e.slug = x.slug),
       (SELECT src.id FROM sources src WHERE src.citation = x.citation)
FROM (
            SELECT 'maximo-viola' AS slug, 'Máximo Viola, Provincial Government of Bulacan' AS citation
  UNION ALL SELECT 'maximo-viola', 'Today in Philippine history: October 17, 1857, Máximo Viola was born, Kahimyang'
  UNION ALL SELECT 'valentin-ventura', 'Filipinos in History, vol. 2, National Historical Commission of the Philippines'
  UNION ALL SELECT 'marcelo-del-pilar', 'Filipinos in History, vol. 2, National Historical Commission of the Philippines'
  UNION ALL SELECT 'antonio-luna', 'Filipinos in History, vol. 2, National Historical Commission of the Philippines'
  UNION ALL SELECT 'graciano-lopez-jaena', 'Graciano López Jaena: the birth of Filipino reform, Kahimyang'
  UNION ALL SELECT 'mariano-ponce', 'March 23, 1863: Mariano Ponce was born in Baliuag, Bulacan, Kahimyang'
  UNION ALL SELECT 'juan-luna', 'Rizal’s Brindis speech, joserizal.com'
  UNION ALL SELECT 'felix-resurreccion-hidalgo', 'Rizal’s Brindis speech, joserizal.com'
  UNION ALL SELECT 'brindis', 'Rizal’s Brindis speech, joserizal.com'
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
            SELECT 'rizal' AS src, 'propaganda-movement' AS tgt, 'member' AS rel_type, 'Graciano López Jaena: the birth of Filipino reform, Kahimyang' AS citation
  UNION ALL SELECT 'marcelo-del-pilar', 'propaganda-movement', 'member', 'Filipinos in History, vol. 2, National Historical Commission of the Philippines'
  UNION ALL SELECT 'graciano-lopez-jaena', 'propaganda-movement', 'member', 'Graciano López Jaena: the birth of Filipino reform, Kahimyang'
  UNION ALL SELECT 'rizal', 'graciano-lopez-jaena', 'admired', 'Graciano López Jaena: the birth of Filipino reform, Kahimyang'
  UNION ALL SELECT 'graciano-lopez-jaena', 'la-solidaridad', 'founded', 'philippinemasonry.org'
  UNION ALL SELECT 'maximo-viola', 'noli-me-tangere', 'funded', 'Máximo Viola, Provincial Government of Bulacan'
  UNION ALL SELECT 'maximo-viola', 'noli-me-tangere', 'funded', 'Today in Philippine history: October 17, 1857, Máximo Viola was born, Kahimyang'
  UNION ALL SELECT 'maximo-viola', 'propaganda-movement', 'member', 'Máximo Viola, Provincial Government of Bulacan'
  UNION ALL SELECT 'valentin-ventura', 'el-filibusterismo', 'funded', 'Filipinos in History, vol. 2, National Historical Commission of the Philippines'
  UNION ALL SELECT 'valentin-ventura', 'rizal', 'friend', 'Filipinos in History, vol. 2, National Historical Commission of the Philippines'
  UNION ALL SELECT 'marcelo-del-pilar', 'el-amor-patrio', 'translated', 'Filipinos in History, vol. 2, National Historical Commission of the Philippines'
  UNION ALL SELECT 'marcelo-del-pilar', 'la-solidaridad', 'contributed', 'Filipinos in History, vol. 2, National Historical Commission of the Philippines'
  UNION ALL SELECT 'mariano-ponce', 'propaganda-movement', 'member', 'March 23, 1863: Mariano Ponce was born in Baliuag, Bulacan, Kahimyang'
  UNION ALL SELECT 'mariano-ponce', 'la-solidaridad', 'contributed', 'March 23, 1863: Mariano Ponce was born in Baliuag, Bulacan, Kahimyang'
  UNION ALL SELECT 'brindis', 'juan-luna', 'praised', 'Rizal’s Brindis speech, joserizal.com'
  UNION ALL SELECT 'brindis', 'felix-resurreccion-hidalgo', 'praised', 'Rizal’s Brindis speech, joserizal.com'
  UNION ALL SELECT 'antonio-luna', 'la-solidaridad', 'contributed', 'Filipinos in History, vol. 2, National Historical Commission of the Philippines'
) AS x;

