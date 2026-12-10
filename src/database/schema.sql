CREATE DATABASE IF NOT EXISTS mga_sangay_ni_pepe
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE mga_sangay_ni_pepe;

DROP TABLE IF EXISTS relationship_sources, entity_sources, relationships, sources, entities;

CREATE TABLE entities(
	id INT AUTO_INCREMENT PRIMARY KEY,
    slug VARCHAR(64) NOT NULL UNIQUE,
    name VARCHAR(255) NOT NULL,
    type ENUM('person', 'work', 'organization','event') NOT NULL,
	category VARCHAR(40) NOT NULL,
    start_year INT,
    end_year INT,
    bio TEXT,
    CHECK (end_year IS NULL OR start_year IS NULL OR end_year >= start_year)
);

CREATE TABLE relationships(
	id INT AUTO_INCREMENT PRIMARY KEY,
    source_id INT NOT NULL,
    target_id INT NOT NULL,
    rel_type VARCHAR(40) NOT NULL,
    label VARCHAR(255) NOT NULL,
    year int,
	FOREIGN KEY (source_id) REFERENCES entities(id) ON DELETE CASCADE,
    FOREIGN KEY (target_id) REFERENCES entities(id) ON DELETE CASCADE,
    CHECK (source_id <> target_id),
    UNIQUE (source_id, target_id, rel_type)
);

CREATE TABLE sources(
	id INT AUTO_INCREMENT PRIMARY KEY,
    citation TEXT NOT NULL,
    url VARCHAR(500)
);

CREATE TABLE relationship_sources(
	relationship_id INT NOT NULL,
    source_id INT NOT NULL,
    PRIMARY KEY (relationship_id, source_id),
    FOREIGN KEY (relationship_id) REFERENCES relationships(id) ON DELETE CASCADE,
    FOREIGN KEY (source_id) REFERENCES sources(id) ON DELETE CASCADE
);


CREATE TABLE entity_sources(
	entity_id INT NOT NULL,
    source_id INT NOT NULL,
    PRIMARY KEY (entity_id, source_id),
    FOREIGN KEY (entity_id) REFERENCES entities(id) ON DELETE CASCADE,
    FOREIGN KEY (source_id) REFERENCES sources(id) ON DELETE CASCADE
);