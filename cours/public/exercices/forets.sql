-- Gestion des forêts · base de l'examen type final
-- Modélisation de Données · HEIG-VD / COMEM+
--
-- Structure et données d'essai, pour s'entraîner sur ordinateur.
-- À l'examen final, aucune base n'est fournie : tout se fait sur papier.
--
-- Exécution, depuis le terminal :
--   sqlite3 forets.db
--   sqlite> .read forets.sql
--
-- À chaque nouvelle connexion, réactiver les clés étrangères :
--   sqlite> PRAGMA foreign_keys = ON;
--
-- Le script se relance autant de fois que nécessaire :
-- il supprime les tables avant de les recréer.
-- Toutes les personnes et tous les lieux sont fictifs.

PRAGMA foreign_keys = ON;

-- Suppression, dans l'ordre inverse de la création

DROP VIEW IF EXISTS heures_par_foret;
DROP TABLE IF EXISTS forets_interventions;
DROP TABLE IF EXISTS interventions;
DROP TABLE IF EXISTS arbres;
DROP TABLE IF EXISTS forets;
DROP TABLE IF EXISTS agents;
DROP TABLE IF EXISTS essences;
DROP TABLE IF EXISTS zones;

-- Tables sans clé étrangère

CREATE TABLE zones (
  id INTEGER PRIMARY KEY,
  nom TEXT NOT NULL,
  date_classement TEXT
);

CREATE TABLE essences (
  id INTEGER PRIMARY KEY,
  nom TEXT NOT NULL UNIQUE
);

CREATE TABLE agents (
  id INTEGER PRIMARY KEY,
  nom TEXT NOT NULL,
  prenom TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  telephone TEXT
);

-- Tables qui les référencent

CREATE TABLE forets (
  id INTEGER PRIMARY KEY,
  nom TEXT NOT NULL UNIQUE,
  surface REAL NOT NULL CHECK (surface > 0),
  zone_id INTEGER
    REFERENCES zones(id)
    ON DELETE SET NULL
);

CREATE TABLE arbres (
  foret_id INTEGER NOT NULL
    REFERENCES forets(id),
  numero INTEGER NOT NULL,
  hauteur REAL NOT NULL,
  annee_plantation INTEGER,
  essence_id INTEGER NOT NULL
    REFERENCES essences(id),
  observations TEXT
    CHECK (json_valid(observations)),
  PRIMARY KEY (foret_id, numero)
);

CREATE TABLE interventions (
  id INTEGER PRIMARY KEY,
  date_intervention TEXT NOT NULL,
  terminee INTEGER NOT NULL DEFAULT 0
    CHECK (terminee IN (0, 1)),
  agent_id INTEGER NOT NULL
    REFERENCES agents(id)
    ON DELETE RESTRICT
);

-- Table de liaison

CREATE TABLE forets_interventions (
  foret_id INTEGER NOT NULL
    REFERENCES forets(id)
    ON DELETE RESTRICT,
  intervention_id INTEGER NOT NULL
    REFERENCES interventions(id)
    ON DELETE CASCADE,
  heures REAL CHECK (heures > 0),
  PRIMARY KEY (foret_id, intervention_id)
);

-- Données

INSERT INTO zones (id, nom, date_classement) VALUES
  (1, 'Crêtes', '1998-06-12'),
  (2, 'Marais', '2005-03-01'),
  (3, 'Gorges', '2019-09-20');

INSERT INTO essences (id, nom) VALUES
  (1, 'Chêne'),
  (2, 'Hêtre'),
  (3, 'Épicéa'),
  (4, 'Pin sylvestre'),
  (5, 'Pin noir'),
  (6, 'Mélèze');

INSERT INTO agents (id, nom, prenom, email, telephone) VALUES
  (1, 'Martin', 'Léa', 'lea.martin@exemple.ch', '079 111 22 33'),
  (2, 'Rossi', 'Marco', 'marco.rossi@exemple.ch', NULL),
  (3, 'Weber', 'Anna', 'anna.weber@exemple.ch', '078 222 33 44'),
  (4, 'Dubois', 'Sacha', 'sacha.dubois@exemple.ch', NULL);

INSERT INTO forets (id, nom, surface, zone_id) VALUES
  (1, 'Combes', 240.5, 1),
  (2, 'Grand Bois', 512.0, 1),
  (3, 'Sapelle', 86.3, 2),
  (4, 'Fontaines', 131.8, NULL),
  (5, 'Pré-Neuf', 12.4, NULL),
  (6, 'Bois-Noir', 305.0, 2),
  (7, 'Joux-Derrière', 158.2, 1);

INSERT INTO arbres (foret_id, numero, hauteur, annee_plantation, essence_id, observations) VALUES
  (1, 1, 31.5, 1902, 1, '{"etat": "sain", "circonference_cm": 410}'),
  (1, 2, 24.0, NULL, 2, '{"etat": "malade", "circonference_cm": 280, "nids": ["pic noir"]}'),
  (1, 3, 38.2, 1950, 3, NULL),
  (2, 1, 42.0, NULL, 3, '{"etat": "sain", "circonference_cm": 350}'),
  (2, 2, 18.5, 1988, 4, '{"etat": "malade", "circonference_cm": 190}'),
  (3, 1, 27.0, 1921, 1, '{"etat": "sain", "circonference_cm": 330, "nids": ["chouette hulotte", "pic vert"]}'),
  (3, 2, 22.4, NULL, 5, NULL),
  (3, 3, 29.9, 1960, 2, '{"etat": "malade", "circonference_cm": 300}'),
  (4, 1, 35.1, 1935, 3, '{"etat": "sain"}'),
  (4, 2, 26.3, 1979, 2, NULL),
  (6, 1, 33.7, 1940, 3, '{"etat": "sain", "circonference_cm": 360}');

INSERT INTO interventions (id, date_intervention, terminee, agent_id) VALUES
  (1, '2025-10-14', 1, 1),
  (2, '2025-11-03', 1, 1),
  (3, '2026-02-17', 1, 1),
  (4, '2026-04-22', 0, 1),
  (5, '2026-03-09', 1, 2),
  (6, '2026-06-30', 0, 2),
  (7, '2025-12-01', 1, 3),
  (8, '2027-01-12', 0, 1),
  (9, '2026-09-05', 0, 2),
  (10, '2026-11-18', 1, 1),
  (11, '2026-05-27', 1, 2),
  (12, '2026-08-11', 1, 3),
  (14, '2026-12-02', 0, 1);

INSERT INTO forets_interventions (foret_id, intervention_id, heures) VALUES
  (1, 1, 6.0),
  (2, 1, 4.5),
  (1, 2, 8.0),
  (3, 3, 12.0),
  (1, 4, 3.0),
  (4, 4, NULL),
  (2, 5, 10.0),
  (6, 5, 5.5),
  (3, 6, 7.0),
  (2, 7, 9.0),
  (3, 8, 2.0),
  (5, 9, 4.0),
  (2, 10, 6.5),
  (6, 11, 3.5),
  (7, 12, 5.0),
  (3, 14, 4.0),
  (6, 14, NULL);
