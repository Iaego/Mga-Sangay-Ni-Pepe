-- =============================================================================
-- Essays and letters for reform
-- Filipinas dentro de cien años and the letter to the young women of Malolos.
-- Not from the group's research documents: researched from the sources below
-- and approved before adding. The fuller source on the women is Nicanor
-- Tiongson, The Women of Malolos (Ateneo de Manila University Press, 2004):
-- cite it instead if the group can consult it.
--
-- Load after schema.sql and 01, 02, 03 and 04.
-- Years marked "year added" are not from the research notes: each says where it
-- comes from, so confirm it before submitting. NULL means no year could be confirmed.
-- =============================================================================

USE mga_sangay_ni_pepe;
-- Match the schema's collation so slug and citation lookups compare cleanly.
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

-- ---------------------------------------------------------------- entities
INSERT INTO entities (slug, name, type, category, start_year, end_year, bio) VALUES
  ('filipinas-dentro-de-cien-anos', 'Filipinas dentro de cien años', 'work', 'essays_and_letters', 1889, 1890,
   'Rizal’s essay “The Philippines a Century Hence”, published in four parts in La Solidaridad from September 1889 to January 1890. It asks Spain for reform, warns that bloody uprisings may follow if nothing changes, and weighs what other powers, the United States among them, might do if the islands broke away. It supplements his two novels.'),
  -- one Manila Bulletin article dates it February 1888; the petition it answers was in December 1888, so 1889 is used
  ('letter-to-women-of-malolos', 'Letter to the Young Women of Malolos', 'work', 'essays_and_letters', 1889, NULL,
   '“Sa mga Kababayang Dalaga sa Malolos”, the letter in Tagalog that Rizal wrote in London on February 22, 1889, at Marcelo H. del Pilar’s urging, praising the women of Malolos for asking to be educated and advising Filipino women.'),
  ('malolos-petition', 'Petition of the women of Malolos', 'event', 'essays_and_letters', 1888, NULL,
   'On December 12, 1888, twenty young women of Malolos petitioned Governor-General Valeriano Weyler for a night school where they could learn Spanish. The town’s friar curate opposed it; Weyler later signed the request.'),
  ('women-of-malolos', 'Women of Malolos', 'organization', 'essays_and_letters', 1888, NULL,
   'The twenty young women of Malolos, Bulacan, who petitioned for a school in 1888 and to whom Rizal addressed his letter: Elisea Tantoco Reyes, Juana Tantoco Reyes, Basilia Villariño Tantoco, Eugenia Mendoza Tanchanco, Aurea Mendoza Tanchanco, Leoncia Santos Reyes, Rufina Tengco Reyes, Olympia San Agustin Reyes, Teresa Tiongson Tantoco, Maria Tiongson Tantoco, Anastacia Maclang Tiongson, Basilia Reyes Tiongson, Aleja Reyes Tiongson, Paz Reyes Tiongson, Mercedes Reyes Tiongson, Agapita Reyes Tiongson, Filomena Oliveros Tiongson, Cecilia Oliveros Tiongson, Feliciana Oliveros Tiongson and Alberta Santos Uitangcoy.'),
  -- sources give her birth year as 1865 or 1867, and one says Basilia Tantoco and Mercedes Tiongson handed over the petition with her
  ('alberta-uitangcoy', 'Alberta Uitangcoy', 'person', 'essays_and_letters', NULL, NULL,
   'One of the women of Malolos, remembered for handing the petition to Governor-General Weyler while the others kept the friars away. Her house in Malolos is now a museum.'),
  ('valeriano-weyler', 'Valeriano Weyler', 'person', 'essays_and_letters', NULL, NULL,
   'Spanish Governor-General of the Philippines, to whom the women of Malolos addressed their petition for a school.');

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
            SELECT 'rizal' AS src, 'filipinas-dentro-de-cien-anos' AS tgt, 'authored' AS rel_type, 'wrote' AS label, 1889 AS year
  UNION ALL SELECT 'filipinas-dentro-de-cien-anos', 'la-solidaridad', 'published_in', 'appeared in four parts, 1889–1890, in', 1889
  UNION ALL SELECT 'reisen-in-den-philippinen', 'filipinas-dentro-de-cien-anos', 'inspired', 'supplied the prediction about America in', 1889
  UNION ALL SELECT 'filipinas-dentro-de-cien-anos', 'noli-me-tangere', 'supplements', 'supplements', 1889
  UNION ALL SELECT 'filipinas-dentro-de-cien-anos', 'el-filibusterismo', 'supplements', 'supplements', 1889
  UNION ALL SELECT 'rizal', 'letter-to-women-of-malolos', 'authored', 'wrote, in London,', 1889
  UNION ALL SELECT 'marcelo-del-pilar', 'letter-to-women-of-malolos', 'requested', 'urged Rizal to write the', 1889
  UNION ALL SELECT 'letter-to-women-of-malolos', 'women-of-malolos', 'addressed_to', 'is addressed to the', 1889
  UNION ALL SELECT 'women-of-malolos', 'malolos-petition', 'presented', 'signed and presented the', 1888
  UNION ALL SELECT 'teodoro-sandico', 'malolos-petition', 'drafted', 'drafted the', 1888
  UNION ALL SELECT 'teodoro-sandico', 'women-of-malolos', 'teacher', 'taught Spanish to the', 1888
  UNION ALL SELECT 'malolos-petition', 'valeriano-weyler', 'addressed_to', 'was presented to Governor-General', 1888
  UNION ALL SELECT 'alberta-uitangcoy', 'malolos-petition', 'presented', 'handed to Governor-General Weyler the', 1888
  UNION ALL SELECT 'alberta-uitangcoy', 'women-of-malolos', 'member', 'was one of the', 1888
  UNION ALL SELECT 'graciano-lopez-jaena', 'women-of-malolos', 'wrote_about', 'wrote in La Solidaridad about the', 1889
) AS r;

-- ----------------------------------------------------------------- sources
-- Skips a source another file already added, so files can share one.
INSERT INTO sources (citation, url)
SELECT c.citation, c.url
FROM (
            SELECT 'Filipinas dentro de cien años, Wikipedia' AS citation, 'https://en.wikipedia.org/wiki/Filipinas_dentro_de_cien_a%C3%B1os' AS url
  UNION ALL SELECT 'The Philippines a Century Hence, ed. Austin Craig (Manila, 1912), Project Gutenberg', 'https://gutenberg.org/files/35899/35899-h/35899-h.htm'
  UNION ALL SELECT 'Mga Kababayang Dalaga ng Malolos, Wikipedia', 'https://en.wikipedia.org/wiki/Mga_Kababayang_Dalaga_ng_Malolos'
  UNION ALL SELECT 'Who were the 20 women of Malolos?, Gemma Cruz Araneta, Manila Bulletin (2022)', 'https://mb.com.ph/2022/12/14/who-were-the-20-women-of-malolos'
  UNION ALL SELECT 'Rizal wrote to 20 women, Gemma Cruz Araneta, Manila Bulletin (2022)', 'https://mb.com.ph/2022/12/21/rizal-wrote-to-20-women'
  UNION ALL SELECT 'Alberta Uitangcoy-Santos, Wikipedia', 'https://en.wikipedia.org/wiki/Alberta_Uitangcoy-Santos'
  UNION ALL SELECT 'Malolos behind the letter, Jose B. Capino, Philstar (2004)', 'https://www.philstar.com/starweek-magazine/2004/08/29/263102/malolos-behind-letter'
) AS c
WHERE NOT EXISTS (SELECT 1 FROM sources x WHERE x.citation = c.citation);

-- ---------------------------------------------------------- entity_sources
-- An unknown slug or citation fails the same way as in relationships.
INSERT INTO entity_sources (entity_id, source_id)
SELECT (SELECT e.id FROM entities e WHERE e.slug = x.slug),
       (SELECT src.id FROM sources src WHERE src.citation = x.citation)
FROM (
            SELECT 'filipinas-dentro-de-cien-anos' AS slug, 'Filipinas dentro de cien años, Wikipedia' AS citation
  UNION ALL SELECT 'filipinas-dentro-de-cien-anos', 'The Philippines a Century Hence, ed. Austin Craig (Manila, 1912), Project Gutenberg'
  UNION ALL SELECT 'letter-to-women-of-malolos', 'Mga Kababayang Dalaga ng Malolos, Wikipedia'
  UNION ALL SELECT 'letter-to-women-of-malolos', 'Rizal wrote to 20 women, Gemma Cruz Araneta, Manila Bulletin (2022)'
  UNION ALL SELECT 'malolos-petition', 'Mga Kababayang Dalaga ng Malolos, Wikipedia'
  UNION ALL SELECT 'malolos-petition', 'Rizal wrote to 20 women, Gemma Cruz Araneta, Manila Bulletin (2022)'
  UNION ALL SELECT 'malolos-petition', 'Alberta Uitangcoy-Santos, Wikipedia'
  UNION ALL SELECT 'women-of-malolos', 'Who were the 20 women of Malolos?, Gemma Cruz Araneta, Manila Bulletin (2022)'
  UNION ALL SELECT 'women-of-malolos', 'Mga Kababayang Dalaga ng Malolos, Wikipedia'
  UNION ALL SELECT 'alberta-uitangcoy', 'Alberta Uitangcoy-Santos, Wikipedia'
  UNION ALL SELECT 'alberta-uitangcoy', 'Who were the 20 women of Malolos?, Gemma Cruz Araneta, Manila Bulletin (2022)'
  UNION ALL SELECT 'valeriano-weyler', 'Mga Kababayang Dalaga ng Malolos, Wikipedia'
  UNION ALL SELECT 'valeriano-weyler', 'Alberta Uitangcoy-Santos, Wikipedia'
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
            SELECT 'rizal' AS src, 'filipinas-dentro-de-cien-anos' AS tgt, 'authored' AS rel_type, 'Filipinas dentro de cien años, Wikipedia' AS citation
  UNION ALL SELECT 'rizal', 'filipinas-dentro-de-cien-anos', 'authored', 'The Philippines a Century Hence, ed. Austin Craig (Manila, 1912), Project Gutenberg'
  UNION ALL SELECT 'filipinas-dentro-de-cien-anos', 'la-solidaridad', 'published_in', 'Filipinas dentro de cien años, Wikipedia'
  UNION ALL SELECT 'filipinas-dentro-de-cien-anos', 'la-solidaridad', 'published_in', 'The Philippines a Century Hence, ed. Austin Craig (Manila, 1912), Project Gutenberg'
  UNION ALL SELECT 'reisen-in-den-philippinen', 'filipinas-dentro-de-cien-anos', 'inspired', 'The Philippines a Century Hence, ed. Austin Craig (Manila, 1912), Project Gutenberg'
  UNION ALL SELECT 'filipinas-dentro-de-cien-anos', 'noli-me-tangere', 'supplements', 'The Philippines a Century Hence, ed. Austin Craig (Manila, 1912), Project Gutenberg'
  UNION ALL SELECT 'filipinas-dentro-de-cien-anos', 'el-filibusterismo', 'supplements', 'The Philippines a Century Hence, ed. Austin Craig (Manila, 1912), Project Gutenberg'
  UNION ALL SELECT 'rizal', 'letter-to-women-of-malolos', 'authored', 'Mga Kababayang Dalaga ng Malolos, Wikipedia'
  UNION ALL SELECT 'marcelo-del-pilar', 'letter-to-women-of-malolos', 'requested', 'Mga Kababayang Dalaga ng Malolos, Wikipedia'
  UNION ALL SELECT 'letter-to-women-of-malolos', 'women-of-malolos', 'addressed_to', 'Mga Kababayang Dalaga ng Malolos, Wikipedia'
  UNION ALL SELECT 'letter-to-women-of-malolos', 'women-of-malolos', 'addressed_to', 'Who were the 20 women of Malolos?, Gemma Cruz Araneta, Manila Bulletin (2022)'
  UNION ALL SELECT 'women-of-malolos', 'malolos-petition', 'presented', 'Mga Kababayang Dalaga ng Malolos, Wikipedia'
  UNION ALL SELECT 'women-of-malolos', 'malolos-petition', 'presented', 'Alberta Uitangcoy-Santos, Wikipedia'
  UNION ALL SELECT 'teodoro-sandico', 'malolos-petition', 'drafted', 'Alberta Uitangcoy-Santos, Wikipedia'
  UNION ALL SELECT 'teodoro-sandico', 'malolos-petition', 'drafted', 'Malolos behind the letter, Jose B. Capino, Philstar (2004)'
  UNION ALL SELECT 'teodoro-sandico', 'women-of-malolos', 'teacher', 'Rizal wrote to 20 women, Gemma Cruz Araneta, Manila Bulletin (2022)'
  UNION ALL SELECT 'teodoro-sandico', 'women-of-malolos', 'teacher', 'Malolos behind the letter, Jose B. Capino, Philstar (2004)'
  UNION ALL SELECT 'malolos-petition', 'valeriano-weyler', 'addressed_to', 'Mga Kababayang Dalaga ng Malolos, Wikipedia'
  UNION ALL SELECT 'malolos-petition', 'valeriano-weyler', 'addressed_to', 'Alberta Uitangcoy-Santos, Wikipedia'
  UNION ALL SELECT 'alberta-uitangcoy', 'malolos-petition', 'presented', 'Mga Kababayang Dalaga ng Malolos, Wikipedia'
  UNION ALL SELECT 'alberta-uitangcoy', 'malolos-petition', 'presented', 'Alberta Uitangcoy-Santos, Wikipedia'
  UNION ALL SELECT 'alberta-uitangcoy', 'women-of-malolos', 'member', 'Who were the 20 women of Malolos?, Gemma Cruz Araneta, Manila Bulletin (2022)'
  UNION ALL SELECT 'alberta-uitangcoy', 'women-of-malolos', 'member', 'Alberta Uitangcoy-Santos, Wikipedia'
  UNION ALL SELECT 'graciano-lopez-jaena', 'women-of-malolos', 'wrote_about', 'Mga Kababayang Dalaga ng Malolos, Wikipedia'
  UNION ALL SELECT 'graciano-lopez-jaena', 'women-of-malolos', 'wrote_about', 'Malolos behind the letter, Jose B. Capino, Philstar (2004)'
) AS x;

