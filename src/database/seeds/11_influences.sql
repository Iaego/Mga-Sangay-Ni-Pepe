-- =============================================================================
-- Influences
-- From "PI 100 FINAL PROJECT", Influences section: the Gomburza priests and Antonio de Morga.
-- The document lists sources only for the family sections, so nothing here is
-- cited yet: add sources before submitting.
--
-- Load after schema.sql and 01 and 08.
-- Years marked "year added" are not from the research notes: each says where it
-- comes from, so confirm it before submitting. NULL means no year could be confirmed.
-- =============================================================================

USE mga_sangay_ni_pepe;
-- Match the schema's collation so slug and citation lookups compare cleanly.
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

-- ---------------------------------------------------------------- entities
INSERT INTO entities (slug, name, type, category, start_year, end_year, bio) VALUES
  ('gomburza-execution', 'Execution of Gomburza', 'event', 'influences', 1872, NULL,
   'On February 17, 1872, three Filipino secular priests were garroted at Bagumbayan after being falsely implicated in the Cavite Mutiny. Their execution awakened ten-year-old Rizal’s political conscience, and he dedicated El Filibusterismo to their memory.'),
  ('mariano-gomez', 'Mariano Gómez', 'person', 'influences', 1799, 1872,
   'Parish priest of Bacoor, Cavite; the eldest of the three, and a steadfast advocate for the rights of Filipino priests.'),
  ('jose-burgos', 'José Burgos', 'person', 'influences', 1837, 1872,
   'Priest who championed the secularization of Philippine parishes and racial equality in the clergy. He was Paciano Rizal’s mentor and housemate in Manila.'),
  ('jacinto-zamora', 'Jacinto Zamora', 'person', 'influences', 1835, 1872,
   'Parish priest of Marikina, implicated through an intercepted note about “powder and munitions”, gamblers’ slang for money.'),
  ('antonio-de-morga', 'Antonio de Morga', 'person', 'influences', 1559, 1636,
   'Spanish colonial official whose Sucesos de las Islas Filipinas (1609) recorded pre-colonial Filipino trade, government, literacy and craft. Rizal annotated it at the British Museum (1888–1889) to show that Filipino civilization predated Spanish rule.');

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
            SELECT 'mariano-gomez' AS src, 'gomburza-execution' AS tgt, 'executed' AS rel_type, 'was garroted at Bagumbayan in the' AS label, 1872 AS year
  UNION ALL SELECT 'jose-burgos', 'gomburza-execution', 'executed', 'was garroted at Bagumbayan in the', 1872
  UNION ALL SELECT 'jacinto-zamora', 'gomburza-execution', 'executed', 'was garroted at Bagumbayan in the', 1872
  UNION ALL SELECT 'gomburza-execution', 'rizal', 'influenced', 'awakened the political conscience of the ten-year-old', 1872
  UNION ALL SELECT 'el-filibusterismo', 'gomburza-execution', 'dedicated', 'is dedicated to the three priests of the', 1891
  UNION ALL SELECT 'jose-burgos', 'paciano-rizal', 'mentor', 'mentored, and shared a Manila house with,', NULL
  UNION ALL SELECT 'antonio-de-morga', 'sucesos-annotated', 'authored', 'wrote, in 1609, the chronicle Rizal reissued as', 1609
) AS r;

