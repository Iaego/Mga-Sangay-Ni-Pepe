-- =============================================================================
-- Rizal and his works
-- The hub of the graph and the works the other files link to. Not from the
-- research documents: written for the graph, so check it before submitting.
--
-- Load after schema.sql.
-- Years marked "year added" are not from the research notes: each says where it
-- comes from, so confirm it before submitting. NULL means no year could be confirmed.
-- =============================================================================

USE mga_sangay_ni_pepe;
-- Match the schema's collation so slug and citation lookups compare cleanly.
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

-- ---------------------------------------------------------------- entities
INSERT INTO entities (slug, name, type, category, start_year, end_year, bio) VALUES
  ('rizal', 'José Rizal', 'person', 'core', 1861, 1896,
   'Filipino ophthalmologist, novelist and reformist whose writings exposed abuses under Spanish rule. He was executed in Manila on December 30, 1896.'),
  ('noli-me-tangere', 'Noli Me Tángere', 'work', 'works', 1887, NULL,
   'Rizal’s first novel, published in Berlin in 1887.'),
  ('el-filibusterismo', 'El Filibusterismo', 'work', 'works', 1891, NULL,
   'Rizal’s second novel and the sequel to Noli Me Tángere, published in Ghent in 1891.'),
  ('sucesos-annotated', 'Sucesos de las Islas Filipinas, annotated by Rizal', 'work', 'works', 1890, NULL,
   'Rizal’s edition of Antonio de Morga’s 1609 chronicle of the Philippines, with his notes, published in Paris in 1890.'),
  ('mi-ultimo-adios', 'Mi Último Adiós', 'work', 'works', 1896, NULL,
   'Farewell poem Rizal wrote before his execution.'),
  ('el-amor-patrio', 'El Amor Patrio', 'work', 'works', 1882, NULL,
   'Rizal’s essay on love of country, the first article he wrote in Spain.'),
  ('brindis', 'Brindis speech', 'work', 'works', 1884, NULL,
   'Rizal’s toast in Madrid honoring the prize-winning painters Juan Luna and Félix Resurrección Hidalgo.'),
  ('josephine-bracken', 'Josephine Bracken', 'person', 'personal', NULL, NULL,
   'Rizal’s partner in Dapitan.');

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
            SELECT 'rizal' AS src, 'noli-me-tangere' AS tgt, 'authored' AS rel_type, 'wrote' AS label, 1887 AS year
  UNION ALL SELECT 'rizal', 'el-filibusterismo', 'authored', 'wrote', 1891
  UNION ALL SELECT 'rizal', 'sucesos-annotated', 'authored', 'annotated', 1890
  UNION ALL SELECT 'rizal', 'mi-ultimo-adios', 'authored', 'wrote', 1896
  UNION ALL SELECT 'rizal', 'el-amor-patrio', 'authored', 'wrote', 1882
  UNION ALL SELECT 'rizal', 'brindis', 'authored', 'delivered', 1884
  UNION ALL SELECT 'rizal', 'josephine-bracken', 'partner', 'lived in Dapitan with', 1895  -- year added: Bracken arrived in Dapitan in 1895
) AS r;

