-- =============================================================================
-- La Liga Filipina and the Revolution
-- From "Rizal's Masonry and Revolution connections": La Liga Filipina, the Masons
-- who were also Liga members, and the Katipunan's visit to Dapitan.
-- Rizal founded the Liga on July 3, 1892, in Tondo; it later split into the
-- Cuerpo de Compromisarios and the Katipunan.
--
-- Load after schema.sql and 01, 02 and 04.
-- Years marked "year added" are not from the research notes: each says where it
-- comes from, so confirm it before submitting. NULL means no year could be confirmed.
-- =============================================================================

USE mga_sangay_ni_pepe;
-- Match the schema's collation so slug and citation lookups compare cleanly.
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

-- ---------------------------------------------------------------- entities
INSERT INTO entities (slug, name, type, category, start_year, end_year, bio) VALUES
  ('la-liga-filipina', 'La Liga Filipina', 'organization', 'la_liga', 1892, NULL,
   'Civic society Rizal founded on July 3, 1892, in Tondo. It later split into the Cuerpo de Compromisarios and the Katipunan.'),
  ('cuerpo-de-compromisarios', 'Cuerpo de Compromisarios', 'organization', 'la_liga', NULL, NULL,
   'One of the two groups the Liga split into after Rizal’s arrest.'),
  ('katipunan', 'Katipunan', 'organization', 'revolution', NULL, NULL,
   'Secret revolutionary society founded by Andrés Bonifacio; the other group the Liga split into.'),
  ('doroteo-ongjunco', 'Doroteo Ongjunco', 'person', 'la_liga', NULL, NULL,
   'Chinese mestizo living in Tondo, whose house hosted the founding of the Liga.'),
  -- ⚠ weak source (weak source: confirm against a stronger one)
  ('jose-ma-basa', 'José Ma. Basa', 'person', 'la_liga', NULL, NULL,
   'Filipino reformist.'),
  -- ⚠ weak source (weak source: confirm against a stronger one)
  ('ambrosio-salvador', 'Ambrosio Salvador', 'person', 'la_liga', NULL, NULL,
   'Liga officer; President of the Liga.'),
  -- ⚠ weak source (weak source: confirm against a stronger one)
  ('agustin-de-la-rosa', 'Agustín de la Rosa', 'person', 'la_liga', NULL, NULL,
   'Liga officer; Fiscal of the Liga.'),
  -- ⚠ weak source (weak source: confirm against a stronger one)
  ('bonifacio-arevalo', 'Bonifacio Arevalo', 'person', 'la_liga', NULL, NULL,
   'Liga officer and Mason; Treasurer of the Liga.'),
  ('deodato-arellano', 'Deodato Arellano', 'person', 'la_liga', NULL, NULL,
   'Mason and reformist; Secretary of the Liga.'),
  -- ⚠ weak source (weak source: confirm against a stronger one)
  ('domingo-franco', 'Domingo Franco', 'person', 'la_liga', NULL, NULL,
   'Liga member in Manila who helped lead the reorganized Liga after Rizal’s arrest.'),
  -- ⚠ weak source (weak source: confirm against a stronger one)
  ('isidro-francisco', 'Isidro Francisco', 'person', 'la_liga', NULL, NULL,
   'Liga member in Manila who helped lead the reorganized Liga after Rizal’s arrest.'),
  -- ⚠ weak source (weak source: confirm against a stronger one)
  ('timoteo-paez', 'Timoteo Paez', 'person', 'la_liga', NULL, NULL,
   'Mason and Liga member in Manila who helped lead the reorganized Liga after Rizal’s arrest.'),
  ('moises-salvador', 'Moises Salvador', 'person', 'la_liga', NULL, NULL,
   'Mason in Manila and member of the Liga.'),
  ('numeriano-adriano', 'Numeriano Adriano', 'person', 'la_liga', NULL, NULL,
   'Mason in Manila and member of the Liga.'),
  ('apolinario-mabini', 'Apolinario Mabini', 'person', 'la_liga', NULL, NULL,
   'Lawyer and political thinker; a Mason and later secretary of the reorganized Liga.'),
  ('eulogio-despujol', 'Eulogio Despujol', 'person', 'la_liga', NULL, NULL,
   'Spanish Governor-General of the Philippines who decreed Rizal’s deportation to Dapitan.'),
  ('andres-bonifacio', 'Andrés Bonifacio', 'person', 'revolution', NULL, NULL,
   'Mason and founder of the Katipunan, who had been a member of Rizal’s Liga.'),
  ('pio-valenzuela', 'Pío Valenzuela', 'person', 'revolution', NULL, NULL,
   'Physician and Katipunan leader, sent to Dapitan as the Katipunan’s emissary to Rizal.'),
  ('emilio-jacinto', 'Emilio Jacinto', 'person', 'revolution', NULL, NULL,
   'Katipunan leader who formed its secret chamber with Bonifacio and Valenzuela.'),
  -- ⚠ weak source (weak source: confirm against a stronger one)
  ('raymundo-mata', 'Raymundo Mata', 'person', 'revolution', NULL, NULL,
   'Blind man from Manila whom Valenzuela brought to Dapitan as cover for the visit.'),
  -- ⚠ weak source (weak source: confirm against a stronger one)
  ('guillermo-masangkay', 'Guillermo Masangkay', 'person', 'revolution', NULL, NULL,
   'Katipunero.'),
  ('emilio-aguinaldo', 'Emilio Aguinaldo', 'person', 'revolution', NULL, NULL,
   'Katipunan leader, later president of the revolutionary government.');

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
            SELECT 'rizal' AS src, 'la-liga-filipina' AS tgt, 'founded' AS rel_type, 'founded, in Tondo,' AS label, 1892 AS year
  UNION ALL SELECT 'doroteo-ongjunco', 'la-liga-filipina', 'hosted', 'hosted in his house the founding meeting of', 1892
  UNION ALL SELECT 'jose-ma-basa', 'la-liga-filipina', 'received', 'received, and probably had printed, Rizal’s draft constitution for', 1892  -- year added: Rizal drafted the constitution in Hong Kong, 1891–92
  UNION ALL SELECT 'ambrosio-salvador', 'la-liga-filipina', 'officer', 'was President of', 1892
  UNION ALL SELECT 'agustin-de-la-rosa', 'la-liga-filipina', 'officer', 'was Fiscal of', 1892
  UNION ALL SELECT 'bonifacio-arevalo', 'la-liga-filipina', 'officer', 'was Treasurer of', 1892
  UNION ALL SELECT 'deodato-arellano', 'la-liga-filipina', 'officer', 'was elected Secretary of', 1892
  UNION ALL SELECT 'domingo-franco', 'la-liga-filipina', 'leader', 'helped lead, after Rizal’s arrest, the reorganized', 1893  -- year added: approximate: reorganized after Rizal’s 1892 arrest; confirm
  UNION ALL SELECT 'isidro-francisco', 'la-liga-filipina', 'leader', 'helped lead, after Rizal’s arrest, the reorganized', 1893  -- year added: approximate: reorganized after Rizal’s 1892 arrest; confirm
  UNION ALL SELECT 'juan-zulueta', 'la-liga-filipina', 'leader', 'helped lead, after Rizal’s arrest, the reorganized', 1893  -- year added: approximate: reorganized after Rizal’s 1892 arrest; confirm
  UNION ALL SELECT 'timoteo-paez', 'la-liga-filipina', 'leader', 'helped lead, after Rizal’s arrest, the reorganized', 1893  -- year added: approximate: reorganized after Rizal’s 1892 arrest; confirm
  UNION ALL SELECT 'apolinario-mabini', 'la-liga-filipina', 'officer', 'later served as secretary of', 1893  -- year added: approximate: secretary of the reorganized Liga; confirm
  UNION ALL SELECT 'eulogio-despujol', 'rizal', 'deported', 'decreed, four days after the Liga was founded, the deportation to Dapitan of', 1892
  UNION ALL SELECT 'la-liga-filipina', 'cuerpo-de-compromisarios', 'split_into', 'later split, giving rise to', 1894  -- year added: Cuerpo organized September 1894
  UNION ALL SELECT 'la-liga-filipina', 'katipunan', 'split_into', 'later split, giving rise to', 1892  -- year added: Katipunan founded July 7, 1892
  UNION ALL SELECT 'apolinario-mabini', 'freemasonry', 'member', 'was initiated, at Logia Balagtas No. 149, into', 1892  -- year added: initiated September 1892 (philippinemasonry.org)
  UNION ALL SELECT 'deodato-arellano', 'freemasonry', 'member', 'was a member of', NULL
  UNION ALL SELECT 'andres-bonifacio', 'freemasonry', 'member', 'was a member of', 1892  -- year added: Taliba Lodge No. 165, 1892 (The Cabletow)
  UNION ALL SELECT 'andres-bonifacio', 'la-liga-filipina', 'member', 'was a member of', 1892  -- year added: year the Liga was founded
  UNION ALL SELECT 'timoteo-paez', 'freemasonry', 'member', 'was a member of', NULL
  UNION ALL SELECT 'jose-a-ramos', 'la-liga-filipina', 'member', 'was a member of', 1892  -- year added: year the Liga was founded
  UNION ALL SELECT 'moises-salvador', 'freemasonry', 'member', 'was a member of', NULL
  UNION ALL SELECT 'moises-salvador', 'la-liga-filipina', 'member', 'was a member of', 1892  -- year added: year the Liga was founded
  UNION ALL SELECT 'bonifacio-arevalo', 'freemasonry', 'member', 'was a member of', NULL
  UNION ALL SELECT 'numeriano-adriano', 'freemasonry', 'member', 'was a member of', NULL
  UNION ALL SELECT 'numeriano-adriano', 'la-liga-filipina', 'member', 'was a member of', 1892  -- year added: year the Liga was founded
  UNION ALL SELECT 'andres-bonifacio', 'katipunan', 'founded', 'founded', 1892  -- year added: July 7, 1892
  UNION ALL SELECT 'andres-bonifacio', 'rizal', 'rescue_plan', 'planned, in exchange for his support, to rescue', 1896
  UNION ALL SELECT 'rizal', 'katipunan', 'refused', 'refused, having given the Spanish his word of honor, to be rescued by', 1896
  UNION ALL SELECT 'katipunan', 'pio-valenzuela', 'sent', 'sent to Dapitan, after the Bitukang Manok assembly,', 1896
  UNION ALL SELECT 'pio-valenzuela', 'rizal', 'emissary', 'met in Dapitan on June 21–22, 1896, as the Katipunan’s emissary,', 1896
  UNION ALL SELECT 'emilio-jacinto', 'katipunan', 'leader', 'formed with Bonifacio and Valenzuela the secret chamber of', 1896  -- year added: the secret chamber’s leaders took office January 1, 1896
  UNION ALL SELECT 'raymundo-mata', 'pio-valenzuela', 'cover', 'went to Dapitan as cover for the visit of', 1896
  UNION ALL SELECT 'guillermo-masangkay', 'pio-valenzuela', 'received', 'received the report of Rizal’s answer from', 1896
  UNION ALL SELECT 'emilio-aguinaldo', 'katipunan', 'leader', 'was a leader of', 1895  -- year added: year Aguinaldo joined the Katipunan
  UNION ALL SELECT 'emilio-aguinaldo', 'rizal', 'rescue_plan', 'described his own plan to rescue', 1896  -- year added: the rescue plans date from Rizal’s last months in exile
) AS r;

-- ----------------------------------------------------------------- sources
-- Skips a source another file already added, so files can share one.
INSERT INTO sources (citation, url)
SELECT c.citation, c.url
FROM (
            SELECT 'joserizal.ph' AS citation, NULL AS url
  UNION ALL SELECT 'Blog citing Blair & Robertson (weak source: confirm against a stronger one)', NULL
  UNION ALL SELECT 'oocities (weak source: confirm against a stronger one)', NULL
  UNION ALL SELECT 'Wikipedia', NULL
  UNION ALL SELECT 'UP Main Library', NULL
  UNION ALL SELECT 'philippinemasonry.org', NULL
  UNION ALL SELECT 'Inquirer', NULL
  UNION ALL SELECT 'Wikipedia mirror (weak source: confirm against a stronger one)', NULL
  UNION ALL SELECT 'Blog (weak source: confirm against a stronger one)', NULL
) AS c
WHERE NOT EXISTS (SELECT 1 FROM sources x WHERE x.citation = c.citation);

-- ---------------------------------------------------------- entity_sources
-- An unknown slug or citation fails the same way as in relationships.
INSERT INTO entity_sources (entity_id, source_id)
SELECT (SELECT e.id FROM entities e WHERE e.slug = x.slug),
       (SELECT src.id FROM sources src WHERE src.citation = x.citation)
FROM (
            SELECT 'la-liga-filipina' AS slug, 'Wikipedia' AS citation
  UNION ALL SELECT 'cuerpo-de-compromisarios', 'Wikipedia'
  UNION ALL SELECT 'katipunan', 'Wikipedia'
  UNION ALL SELECT 'doroteo-ongjunco', 'joserizal.ph'
  UNION ALL SELECT 'jose-ma-basa', 'Blog citing Blair & Robertson (weak source: confirm against a stronger one)'
  UNION ALL SELECT 'ambrosio-salvador', 'oocities (weak source: confirm against a stronger one)'
  UNION ALL SELECT 'agustin-de-la-rosa', 'oocities (weak source: confirm against a stronger one)'
  UNION ALL SELECT 'bonifacio-arevalo', 'oocities (weak source: confirm against a stronger one)'
  UNION ALL SELECT 'deodato-arellano', 'Wikipedia'
  UNION ALL SELECT 'domingo-franco', 'oocities (weak source: confirm against a stronger one)'
  UNION ALL SELECT 'isidro-francisco', 'oocities (weak source: confirm against a stronger one)'
  UNION ALL SELECT 'timoteo-paez', 'oocities (weak source: confirm against a stronger one)'
  UNION ALL SELECT 'moises-salvador', 'UP Main Library'
  UNION ALL SELECT 'numeriano-adriano', 'UP Main Library'
  UNION ALL SELECT 'apolinario-mabini', 'philippinemasonry.org'
  UNION ALL SELECT 'apolinario-mabini', 'UP Main Library'
  UNION ALL SELECT 'eulogio-despujol', 'joserizal.ph'
  UNION ALL SELECT 'andres-bonifacio', 'Wikipedia'
  UNION ALL SELECT 'pio-valenzuela', 'Inquirer'
  UNION ALL SELECT 'emilio-jacinto', 'Wikipedia'
  UNION ALL SELECT 'raymundo-mata', 'Wikipedia mirror (weak source: confirm against a stronger one)'
  UNION ALL SELECT 'guillermo-masangkay', 'Blog (weak source: confirm against a stronger one)'
  UNION ALL SELECT 'emilio-aguinaldo', 'Inquirer'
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
            SELECT 'rizal' AS src, 'la-liga-filipina' AS tgt, 'founded' AS rel_type, 'joserizal.ph' AS citation
  UNION ALL SELECT 'doroteo-ongjunco', 'la-liga-filipina', 'hosted', 'joserizal.ph'
  UNION ALL SELECT 'jose-ma-basa', 'la-liga-filipina', 'received', 'Blog citing Blair & Robertson (weak source: confirm against a stronger one)'
  UNION ALL SELECT 'ambrosio-salvador', 'la-liga-filipina', 'officer', 'oocities (weak source: confirm against a stronger one)'
  UNION ALL SELECT 'agustin-de-la-rosa', 'la-liga-filipina', 'officer', 'oocities (weak source: confirm against a stronger one)'
  UNION ALL SELECT 'bonifacio-arevalo', 'la-liga-filipina', 'officer', 'oocities (weak source: confirm against a stronger one)'
  UNION ALL SELECT 'deodato-arellano', 'la-liga-filipina', 'officer', 'oocities (weak source: confirm against a stronger one)'
  UNION ALL SELECT 'deodato-arellano', 'la-liga-filipina', 'officer', 'Wikipedia'
  UNION ALL SELECT 'domingo-franco', 'la-liga-filipina', 'leader', 'oocities (weak source: confirm against a stronger one)'
  UNION ALL SELECT 'isidro-francisco', 'la-liga-filipina', 'leader', 'oocities (weak source: confirm against a stronger one)'
  UNION ALL SELECT 'juan-zulueta', 'la-liga-filipina', 'leader', 'oocities (weak source: confirm against a stronger one)'
  UNION ALL SELECT 'timoteo-paez', 'la-liga-filipina', 'leader', 'oocities (weak source: confirm against a stronger one)'
  UNION ALL SELECT 'apolinario-mabini', 'la-liga-filipina', 'officer', 'oocities (weak source: confirm against a stronger one)'
  UNION ALL SELECT 'apolinario-mabini', 'la-liga-filipina', 'officer', 'UP Main Library'
  UNION ALL SELECT 'eulogio-despujol', 'rizal', 'deported', 'joserizal.ph'
  UNION ALL SELECT 'la-liga-filipina', 'cuerpo-de-compromisarios', 'split_into', 'Wikipedia'
  UNION ALL SELECT 'la-liga-filipina', 'katipunan', 'split_into', 'Wikipedia'
  UNION ALL SELECT 'apolinario-mabini', 'freemasonry', 'member', 'philippinemasonry.org'
  UNION ALL SELECT 'apolinario-mabini', 'freemasonry', 'member', 'UP Main Library'
  UNION ALL SELECT 'deodato-arellano', 'freemasonry', 'member', 'Wikipedia'
  UNION ALL SELECT 'andres-bonifacio', 'freemasonry', 'member', 'Wikipedia'
  UNION ALL SELECT 'andres-bonifacio', 'la-liga-filipina', 'member', 'Wikipedia'
  UNION ALL SELECT 'timoteo-paez', 'freemasonry', 'member', 'UP Main Library'
  UNION ALL SELECT 'jose-a-ramos', 'la-liga-filipina', 'member', 'UP Main Library'
  UNION ALL SELECT 'moises-salvador', 'freemasonry', 'member', 'UP Main Library'
  UNION ALL SELECT 'moises-salvador', 'la-liga-filipina', 'member', 'UP Main Library'
  UNION ALL SELECT 'bonifacio-arevalo', 'freemasonry', 'member', 'UP Main Library'
  UNION ALL SELECT 'numeriano-adriano', 'freemasonry', 'member', 'UP Main Library'
  UNION ALL SELECT 'numeriano-adriano', 'la-liga-filipina', 'member', 'UP Main Library'
  UNION ALL SELECT 'andres-bonifacio', 'katipunan', 'founded', 'Wikipedia'
  UNION ALL SELECT 'andres-bonifacio', 'rizal', 'rescue_plan', 'Wikipedia'
  UNION ALL SELECT 'rizal', 'katipunan', 'refused', 'Wikipedia'
  UNION ALL SELECT 'katipunan', 'pio-valenzuela', 'sent', 'Inquirer'
  UNION ALL SELECT 'pio-valenzuela', 'rizal', 'emissary', 'Inquirer'
  UNION ALL SELECT 'emilio-jacinto', 'katipunan', 'leader', 'Wikipedia'
  UNION ALL SELECT 'raymundo-mata', 'pio-valenzuela', 'cover', 'Wikipedia mirror (weak source: confirm against a stronger one)'
  UNION ALL SELECT 'guillermo-masangkay', 'pio-valenzuela', 'received', 'Blog (weak source: confirm against a stronger one)'
  UNION ALL SELECT 'emilio-aguinaldo', 'katipunan', 'leader', 'Inquirer'
  UNION ALL SELECT 'emilio-aguinaldo', 'rizal', 'rescue_plan', 'Inquirer'
) AS x;

