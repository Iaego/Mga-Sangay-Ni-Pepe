-- =============================================================================
-- Family
-- From "PI 100 FINAL PROJECT", Family section: Rizal’s parents and siblings.
-- Parent and sibling links start in the later of 1861 (Rizal’s birth) and the
-- sibling’s birth year. The document cites its sources for the whole family;
-- which page backs which person is matched by page title, so confirm it.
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
  -- the document gives her death as 1911/1913; 1911 is the usual year: confirm
  ('teodora-alonso', 'Teodora Alonso', 'person', 'family', 1827, 1911,
   'Rizal’s mother and first teacher. She taught him to read, to pray and to recite Spanish poetry by age three. Her two and a half years of unjust imprisonment on a fabricated poisoning charge instilled his hatred of colonial injustice, and her failing eyesight led him to study ophthalmology. He operated on her cataracts in Calamba (1887) and Hong Kong (1892).'),
  ('francisco-mercado', 'Francisco Mercado', 'person', 'family', 1818, 1898,
   'Rizal’s father, an industrious Calamba landowner who leased Dominican estate land to pay for his son’s education in Manila and Europe. Rizal called him “a model of fathers”. He lost his home and land in the Calamba agrarian dispute.'),
  ('saturnina-rizal', 'Saturnina Rizal', 'person', 'family', 1850, 1913,
   'Called “Neneng”. Eldest sister, married to Manuel Timoteo Hidalgo, who was repeatedly deported. She co-founded the first Philippine women’s Masonic lodge, joined the society Walana (1893), gave José a diamond ring for his 1882 departure to Spain, supported him during his Dapitan exile, and in 1909 published Pascual Poblete’s Tagalog translation of Noli Me Tángere.'),
  ('paciano-rizal', 'Paciano Rizal', 'person', 'family', 1851, 1930,
   'Only brother, ten years older, and lifelong confidant. Having lived with Fr. José Burgos, he advised José to enroll at the Ateneo as “Rizal” in 1872 to avoid suspicion. He paid for the 1882 voyage to Spain and sent a monthly allowance. In 1896 he was deported to Mindoro and tortured without implicating José; he became a revolutionary general in Laguna and retired as a farmer in Los Baños.'),
  ('narcisa-rizal', 'Narcisa Rizal', 'person', 'family', 1852, 1939,
   'Called “Sisa”. Sister, married to Antonio Lopez; a schoolteacher and musician who pawned her jewelry to fund José’s studies in Europe. After his execution she found his unmarked grave at Paco Cemetery, had the gravedigger mark it with a slab bearing his initials reversed (“RPJ”), and in August 1898 won permission to exhume his remains.'),
  ('olympia-rizal', 'Olympia Rizal', 'person', 'family', 1855, 1887,
   'Called “Ypia”. Sister and confidante who teased José about her La Concordia classmate Segunda Katigbak. Her husband, Silvestre Ubaldo, a Manila telegraph operator, relayed political and family news to José abroad. She died in childbirth in September 1887, during José’s first homecoming.'),
  ('lucia-rizal', 'Lucia Rizal', 'person', 'family', 1857, 1919,
   'Sister, married to Mariano Herbosa. In June 1892 customs officials planted anti-friar leaflets (Pobres Frailes) in her luggage from Hong Kong, the pretext for José’s arrest and exile to Dapitan.'),
  ('maria-rizal', 'María Rizal', 'person', 'family', 1859, 1945,
   'Called “Biang”. Sister, married to Daniel Faustino Cruz, and José’s closest confidante about his romances: he told her of his plan to marry Josephine Bracken. She carried letters between José and his contacts in the Philippines.'),
  ('concepcion-rizal', 'Concepción Rizal', 'person', 'family', 1862, 1865,
   'Called “Concha”. Younger sister and José’s first playmate. Her death at three, when he was four, was his first great grief.'),
  ('josefa-rizal', 'Josefa Rizal', 'person', 'family', 1865, 1945,
   'Called “Panggoy”. Unmarried sister who lived with epilepsy. She joined the Katipunan alongside Gregoria de Jesús and became president of its women’s chapter. She visited José in Fort Santiago on December 29, 1896, and kept his belongings and writings safe.'),
  -- the document also says she helped deliver the poem to Andrés Bonifacio in Cavite; left out of the bio: confirm before adding
  ('trinidad-rizal', 'Trinidad Rizal', 'person', 'family', 1868, 1951,
   'Called “Trining”. Unmarried sister and the last of the immediate family to die. On the eve of his execution José gave her an alcohol stove, whispering in English that something was inside: the manuscript of “Mi Último Adiós”. She cared for Josephine Bracken afterwards and joined the Katipunan women’s chapter.'),
  ('soledad-rizal', 'Soledad Rizal', 'person', 'family', 1870, 1929,
   'Called “Choleng”. Youngest sister, married to Pantaleon Quintero, and a schoolteacher whom José mentored on education and morality. When she married without her parents’ consent he wrote her a firm but loving letter on family honor.'),
  ('mariano-herbosa', 'Mariano Herbosa', 'person', 'family', NULL, 1889,
   'Lucia Rizal’s husband. When he died of cholera in 1889 friars refused him a Christian burial because of his tie to Rizal.'),
  -- year added: the essay appeared in La Solidaridad in 1890
  ('una-profanacion', 'Una Profanación', 'work', 'family', 1890, NULL,
   'Rizal’s La Solidaridad essay protesting the burial denied to his brother-in-law Mariano Herbosa.'),
  ('calamba-dispute', 'Calamba hacienda dispute', 'event', 'family', 1887, 1891,
   'Conflict between the Calamba tenants and the Dominican estate, in which the Rizal family was evicted in retaliation for José’s writings.'),
  ('dapitan-exile', 'Exile in Dapitan', 'event', 'family', 1892, 1896,
   'Rizal’s exile in Dapitan, where he practised medicine, built a school and waterworks, and corresponded with European scientists.');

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
            SELECT 'teodora-alonso' AS src, 'rizal' AS tgt, 'parent' AS rel_type, 'is the mother and first teacher of' AS label, 1861 AS year
  UNION ALL SELECT 'francisco-mercado', 'rizal', 'parent', 'is the father of', 1861
  UNION ALL SELECT 'francisco-mercado', 'teodora-alonso', 'married', 'married', 1848  -- year added: Rizal’s parents married in 1848
  UNION ALL SELECT 'rizal', 'teodora-alonso', 'operated', 'operated, in 1887 and 1892, on the cataracts of', 1887
  UNION ALL SELECT 'francisco-mercado', 'calamba-dispute', 'evicted', 'lost his home and land in the', 1887
  UNION ALL SELECT 'rizal', 'calamba-dispute', 'provoked', 'brought Spanish retaliation on his family in the', 1887
  UNION ALL SELECT 'saturnina-rizal', 'rizal', 'sibling', 'is the eldest sister of', 1861
  UNION ALL SELECT 'paciano-rizal', 'rizal', 'sibling', 'is the only brother and lifelong confidant of', 1861
  UNION ALL SELECT 'paciano-rizal', 'rizal', 'funded', 'paid for the 1882 voyage to Spain of', 1882
  UNION ALL SELECT 'narcisa-rizal', 'rizal', 'sibling', 'is the sister, who pawned her jewelry for his studies, of', 1861
  UNION ALL SELECT 'olympia-rizal', 'rizal', 'sibling', 'is the sister and confidante of', 1861
  UNION ALL SELECT 'lucia-rizal', 'rizal', 'sibling', 'is the sister of', 1861
  UNION ALL SELECT 'maria-rizal', 'rizal', 'sibling', 'is the sister and closest confidante of', 1861
  UNION ALL SELECT 'concepcion-rizal', 'rizal', 'sibling', 'is the younger sister, who died at three, of', 1862
  UNION ALL SELECT 'josefa-rizal', 'rizal', 'sibling', 'is the younger sister of', 1865
  UNION ALL SELECT 'trinidad-rizal', 'rizal', 'sibling', 'is the younger sister of', 1868
  UNION ALL SELECT 'soledad-rizal', 'rizal', 'sibling', 'is the youngest sister of', 1870
  UNION ALL SELECT 'saturnina-rizal', 'noli-me-tangere', 'published', 'published, in 1909, a Tagalog translation by Pascual Poblete of', 1909
  UNION ALL SELECT 'saturnina-rizal', 'freemasonry', 'member', 'co-founded the first Philippine women’s lodge in', NULL
  UNION ALL SELECT 'narcisa-rizal', 'execution', 'found_grave', 'found Rizal’s unmarked grave at Paco Cemetery after the', 1896
  UNION ALL SELECT 'lucia-rizal', 'dapitan-exile', 'pretext', 'had leaflets planted in her luggage, the pretext for the', 1892
  UNION ALL SELECT 'mariano-herbosa', 'lucia-rizal', 'married', 'married', NULL
  UNION ALL SELECT 'rizal', 'una-profanacion', 'authored', 'wrote', 1890  -- year added: the essay appeared in La Solidaridad in 1890
  UNION ALL SELECT 'una-profanacion', 'la-solidaridad', 'published_in', 'appeared in', 1890  -- year added: the essay appeared in La Solidaridad in 1890
  UNION ALL SELECT 'una-profanacion', 'mariano-herbosa', 'protested', 'protested the Christian burial denied to', 1890  -- year added: the essay appeared in La Solidaridad in 1890
  UNION ALL SELECT 'josefa-rizal', 'katipunan', 'member', 'was president of the women’s chapter of the', NULL
  UNION ALL SELECT 'trinidad-rizal', 'mi-ultimo-adios', 'saved', 'received, hidden in an alcohol stove, the manuscript of', 1896
  UNION ALL SELECT 'trinidad-rizal', 'katipunan', 'member', 'joined the women’s chapter of the', NULL
  UNION ALL SELECT 'rizal', 'dapitan-exile', 'exiled', 'was sent into the', 1892
) AS r;

-- ----------------------------------------------------------------- sources
-- Skips a source another file already added, so files can share one.
INSERT INTO sources (citation, url)
SELECT c.citation, c.url
FROM (
            SELECT 'Rizal family background, joserizal.com' AS citation, 'https://www.joserizal.com/life/rizal-family-background/' AS url
  UNION ALL SELECT 'Rizal siblings, joserizal.com', 'https://www.joserizal.com/life/rizal-siblings/'
  UNION ALL SELECT 'Rizal family background, Scribd presentation (weak source: confirm against a stronger one)', 'https://www.scribd.com/presentation/503491813/rizal-family-background'
  UNION ALL SELECT 'The Rizal family, bayaningrizal.pairserver.com', 'http://bayaningrizal.pairserver.com/jru/rizalfamily.html'
  UNION ALL SELECT 'José Rizal family tree, Philippine Folklife Museum', 'https://www.philippinefolklifemuseum.org/exhibitions/jose-rizal/family-tree/'
) AS c
WHERE NOT EXISTS (SELECT 1 FROM sources x WHERE x.citation = c.citation);

-- ---------------------------------------------------------- entity_sources
-- An unknown slug or citation fails the same way as in relationships.
INSERT INTO entity_sources (entity_id, source_id)
SELECT (SELECT e.id FROM entities e WHERE e.slug = x.slug),
       (SELECT src.id FROM sources src WHERE src.citation = x.citation)
FROM (
            SELECT 'teodora-alonso' AS slug, 'Rizal family background, joserizal.com' AS citation
  UNION ALL SELECT 'teodora-alonso', 'Rizal family background, Scribd presentation (weak source: confirm against a stronger one)'
  UNION ALL SELECT 'teodora-alonso', 'The Rizal family, bayaningrizal.pairserver.com'
  UNION ALL SELECT 'teodora-alonso', 'José Rizal family tree, Philippine Folklife Museum'
  UNION ALL SELECT 'francisco-mercado', 'Rizal family background, joserizal.com'
  UNION ALL SELECT 'francisco-mercado', 'Rizal family background, Scribd presentation (weak source: confirm against a stronger one)'
  UNION ALL SELECT 'francisco-mercado', 'The Rizal family, bayaningrizal.pairserver.com'
  UNION ALL SELECT 'francisco-mercado', 'José Rizal family tree, Philippine Folklife Museum'
  UNION ALL SELECT 'saturnina-rizal', 'Rizal siblings, joserizal.com'
  UNION ALL SELECT 'saturnina-rizal', 'The Rizal family, bayaningrizal.pairserver.com'
  UNION ALL SELECT 'saturnina-rizal', 'José Rizal family tree, Philippine Folklife Museum'
  UNION ALL SELECT 'paciano-rizal', 'Rizal siblings, joserizal.com'
  UNION ALL SELECT 'paciano-rizal', 'The Rizal family, bayaningrizal.pairserver.com'
  UNION ALL SELECT 'paciano-rizal', 'José Rizal family tree, Philippine Folklife Museum'
  UNION ALL SELECT 'narcisa-rizal', 'Rizal siblings, joserizal.com'
  UNION ALL SELECT 'narcisa-rizal', 'The Rizal family, bayaningrizal.pairserver.com'
  UNION ALL SELECT 'narcisa-rizal', 'José Rizal family tree, Philippine Folklife Museum'
  UNION ALL SELECT 'olympia-rizal', 'Rizal siblings, joserizal.com'
  UNION ALL SELECT 'olympia-rizal', 'The Rizal family, bayaningrizal.pairserver.com'
  UNION ALL SELECT 'olympia-rizal', 'José Rizal family tree, Philippine Folklife Museum'
  UNION ALL SELECT 'lucia-rizal', 'Rizal siblings, joserizal.com'
  UNION ALL SELECT 'lucia-rizal', 'The Rizal family, bayaningrizal.pairserver.com'
  UNION ALL SELECT 'lucia-rizal', 'José Rizal family tree, Philippine Folklife Museum'
  UNION ALL SELECT 'maria-rizal', 'Rizal siblings, joserizal.com'
  UNION ALL SELECT 'maria-rizal', 'The Rizal family, bayaningrizal.pairserver.com'
  UNION ALL SELECT 'maria-rizal', 'José Rizal family tree, Philippine Folklife Museum'
  UNION ALL SELECT 'concepcion-rizal', 'Rizal siblings, joserizal.com'
  UNION ALL SELECT 'concepcion-rizal', 'The Rizal family, bayaningrizal.pairserver.com'
  UNION ALL SELECT 'concepcion-rizal', 'José Rizal family tree, Philippine Folklife Museum'
  UNION ALL SELECT 'josefa-rizal', 'Rizal siblings, joserizal.com'
  UNION ALL SELECT 'josefa-rizal', 'The Rizal family, bayaningrizal.pairserver.com'
  UNION ALL SELECT 'josefa-rizal', 'José Rizal family tree, Philippine Folklife Museum'
  UNION ALL SELECT 'trinidad-rizal', 'Rizal siblings, joserizal.com'
  UNION ALL SELECT 'trinidad-rizal', 'The Rizal family, bayaningrizal.pairserver.com'
  UNION ALL SELECT 'trinidad-rizal', 'José Rizal family tree, Philippine Folklife Museum'
  UNION ALL SELECT 'soledad-rizal', 'Rizal siblings, joserizal.com'
  UNION ALL SELECT 'soledad-rizal', 'The Rizal family, bayaningrizal.pairserver.com'
  UNION ALL SELECT 'soledad-rizal', 'José Rizal family tree, Philippine Folklife Museum'
  UNION ALL SELECT 'mariano-herbosa', 'Rizal siblings, joserizal.com'
  UNION ALL SELECT 'calamba-dispute', 'Rizal family background, joserizal.com'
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
            SELECT 'teodora-alonso' AS src, 'rizal' AS tgt, 'parent' AS rel_type, 'Rizal family background, joserizal.com' AS citation
  UNION ALL SELECT 'teodora-alonso', 'rizal', 'parent', 'José Rizal family tree, Philippine Folklife Museum'
  UNION ALL SELECT 'francisco-mercado', 'rizal', 'parent', 'Rizal family background, joserizal.com'
  UNION ALL SELECT 'francisco-mercado', 'rizal', 'parent', 'José Rizal family tree, Philippine Folklife Museum'
  UNION ALL SELECT 'francisco-mercado', 'teodora-alonso', 'married', 'Rizal family background, joserizal.com'
  UNION ALL SELECT 'rizal', 'teodora-alonso', 'operated', 'Rizal family background, joserizal.com'
  UNION ALL SELECT 'francisco-mercado', 'calamba-dispute', 'evicted', 'Rizal family background, joserizal.com'
  UNION ALL SELECT 'rizal', 'calamba-dispute', 'provoked', 'Rizal family background, joserizal.com'
  UNION ALL SELECT 'saturnina-rizal', 'rizal', 'sibling', 'Rizal siblings, joserizal.com'
  UNION ALL SELECT 'saturnina-rizal', 'rizal', 'sibling', 'José Rizal family tree, Philippine Folklife Museum'
  UNION ALL SELECT 'paciano-rizal', 'rizal', 'sibling', 'Rizal siblings, joserizal.com'
  UNION ALL SELECT 'paciano-rizal', 'rizal', 'sibling', 'José Rizal family tree, Philippine Folklife Museum'
  UNION ALL SELECT 'paciano-rizal', 'rizal', 'funded', 'Rizal siblings, joserizal.com'
  UNION ALL SELECT 'narcisa-rizal', 'rizal', 'sibling', 'Rizal siblings, joserizal.com'
  UNION ALL SELECT 'narcisa-rizal', 'rizal', 'sibling', 'José Rizal family tree, Philippine Folklife Museum'
  UNION ALL SELECT 'olympia-rizal', 'rizal', 'sibling', 'Rizal siblings, joserizal.com'
  UNION ALL SELECT 'olympia-rizal', 'rizal', 'sibling', 'José Rizal family tree, Philippine Folklife Museum'
  UNION ALL SELECT 'lucia-rizal', 'rizal', 'sibling', 'Rizal siblings, joserizal.com'
  UNION ALL SELECT 'lucia-rizal', 'rizal', 'sibling', 'José Rizal family tree, Philippine Folklife Museum'
  UNION ALL SELECT 'maria-rizal', 'rizal', 'sibling', 'Rizal siblings, joserizal.com'
  UNION ALL SELECT 'maria-rizal', 'rizal', 'sibling', 'José Rizal family tree, Philippine Folklife Museum'
  UNION ALL SELECT 'concepcion-rizal', 'rizal', 'sibling', 'Rizal siblings, joserizal.com'
  UNION ALL SELECT 'concepcion-rizal', 'rizal', 'sibling', 'José Rizal family tree, Philippine Folklife Museum'
  UNION ALL SELECT 'josefa-rizal', 'rizal', 'sibling', 'Rizal siblings, joserizal.com'
  UNION ALL SELECT 'josefa-rizal', 'rizal', 'sibling', 'José Rizal family tree, Philippine Folklife Museum'
  UNION ALL SELECT 'trinidad-rizal', 'rizal', 'sibling', 'Rizal siblings, joserizal.com'
  UNION ALL SELECT 'trinidad-rizal', 'rizal', 'sibling', 'José Rizal family tree, Philippine Folklife Museum'
  UNION ALL SELECT 'soledad-rizal', 'rizal', 'sibling', 'Rizal siblings, joserizal.com'
  UNION ALL SELECT 'soledad-rizal', 'rizal', 'sibling', 'José Rizal family tree, Philippine Folklife Museum'
  UNION ALL SELECT 'saturnina-rizal', 'noli-me-tangere', 'published', 'Rizal siblings, joserizal.com'
  UNION ALL SELECT 'saturnina-rizal', 'freemasonry', 'member', 'Rizal siblings, joserizal.com'
  UNION ALL SELECT 'narcisa-rizal', 'execution', 'found_grave', 'Rizal siblings, joserizal.com'
  UNION ALL SELECT 'lucia-rizal', 'dapitan-exile', 'pretext', 'Rizal siblings, joserizal.com'
  UNION ALL SELECT 'mariano-herbosa', 'lucia-rizal', 'married', 'Rizal siblings, joserizal.com'
  UNION ALL SELECT 'una-profanacion', 'mariano-herbosa', 'protested', 'Rizal siblings, joserizal.com'
  UNION ALL SELECT 'josefa-rizal', 'katipunan', 'member', 'Rizal siblings, joserizal.com'
  UNION ALL SELECT 'trinidad-rizal', 'mi-ultimo-adios', 'saved', 'Rizal siblings, joserizal.com'
  UNION ALL SELECT 'trinidad-rizal', 'katipunan', 'member', 'Rizal siblings, joserizal.com'
) AS x;

