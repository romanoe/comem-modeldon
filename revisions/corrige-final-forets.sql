-- Gestion des forêts · corrigé de l'examen type final
-- Modélisation de Données · HEIG-VD / COMEM+
--
-- Exécution, depuis le terminal, sur la base de l'examen type :
--   sqlite3 forets.db
--   sqlite> .read forets.sql
--   sqlite> .read corrige-final-forets.sql
--
-- Les modifications (INSERT, UPDATE, DELETE) changent la base :
-- relancer .read forets.sql pour repartir des données d'origine.

.headers on
.mode column

-- Les clés étrangères se réactivent à chaque connexion
PRAGMA foreign_keys = ON;

-- Partie 1 · Interroger

-- 1.1
SELECT nom, prenom, email
FROM agents
WHERE telephone IS NULL
ORDER BY nom;

-- 1.2
SELECT id, date_intervention
FROM interventions
WHERE terminee = 0
  AND date_intervention BETWEEN '2026-01-01' AND '2026-06-30';

-- 1.3
SELECT foret_id, numero, annee_plantation
FROM arbres
WHERE annee_plantation IS NULL
   OR annee_plantation < 1930;

-- 1.4
INSERT INTO agents (nom, prenom, email)
VALUES ('Rochat', 'Lina', 'lina.rochat@exemple.ch');

-- 1.5
UPDATE forets_interventions
SET heures = 6
WHERE foret_id = 6
  AND intervention_id = 14;

-- 1.6 : refusé, l'agent·e 3 a mené des interventions (RESTRICT)
DELETE FROM agents
WHERE id = 3;

-- Partie 2 · Connecter

-- 2.1
SELECT f.nom AS foret, z.nom AS zone
FROM forets AS f
LEFT JOIN zones AS z
  ON f.zone_id = z.id;

-- 2.2
SELECT nom, prenom
FROM agents
WHERE id NOT IN (SELECT agent_id
                 FROM interventions
                 WHERE terminee = 0);

-- 2.3
SELECT foret_id, numero, hauteur
FROM arbres
WHERE hauteur > (SELECT AVG(hauteur)
                 FROM arbres);

-- 2.4
WITH en_cours AS (
  SELECT id
  FROM interventions
  WHERE terminee = 0
)
SELECT DISTINCT f.nom
FROM en_cours AS ec
INNER JOIN forets_interventions AS fi
  ON fi.intervention_id = ec.id
INNER JOIN forets AS f
  ON fi.foret_id = f.id;

-- Partie 3 · Analyser

-- 3.1
SELECT f.nom,
       COUNT(a.numero) AS nb_arbres,
       ROUND(AVG(a.hauteur), 1) AS hauteur_moyenne
FROM forets AS f
LEFT JOIN arbres AS a
  ON a.foret_id = f.id
GROUP BY f.id, f.nom;

-- 3.2
SELECT ag.nom, ag.prenom, COUNT(*) AS nb_terminees
FROM agents AS ag
INNER JOIN interventions AS i
  ON i.agent_id = ag.id
WHERE i.terminee = 1
GROUP BY ag.id, ag.nom, ag.prenom
HAVING COUNT(*) >= 3;

-- 3.3
CREATE VIEW heures_par_foret AS
SELECT f.nom, SUM(fi.heures) AS total_heures
FROM forets AS f
INNER JOIN forets_interventions AS fi
  ON fi.foret_id = f.id
GROUP BY f.id, f.nom;

SELECT *
FROM heures_par_foret
WHERE total_heures > 20;

-- 3.4, requête fausse : la zone Gorges compte 1 forêt
SELECT z.nom, COUNT(*) AS nb_forets
FROM zones AS z
LEFT JOIN forets AS f
  ON f.zone_id = z.id
GROUP BY z.id, z.nom;

-- 3.4, correction
SELECT z.nom, COUNT(f.id) AS nb_forets
FROM zones AS z
LEFT JOIN forets AS f
  ON f.zone_id = z.id
GROUP BY z.id, z.nom;

-- Partie 4 · Optimiser

-- 4.1
CREATE INDEX idx_arbres_essence
ON arbres (essence_id);

EXPLAIN QUERY PLAN
SELECT foret_id, numero
FROM arbres
WHERE essence_id = 3;

-- 4.2
EXPLAIN QUERY PLAN
SELECT foret_id, heures
FROM forets_interventions
WHERE intervention_id = 14;

CREATE INDEX idx_forets_interventions_intervention
ON forets_interventions (intervention_id);

EXPLAIN QUERY PLAN
SELECT foret_id, heures
FROM forets_interventions
WHERE intervention_id = 14;

-- Partie 5 · Semi-structuré

-- 5.1
UPDATE arbres
SET observations =
  '{"etat": "sain", "circonference_cm": 260, "nids": ["pic vert"]}'
WHERE foret_id = 4
  AND numero = 2;

-- 5.2
SELECT f.nom AS foret,
       a.numero,
       a.observations ->> '$.circonference_cm' AS circonference
FROM arbres AS a
INNER JOIN forets AS f
  ON a.foret_id = f.id
WHERE a.observations ->> '$.etat' = 'malade';

-- 5.3
SELECT json_object(
  'foret', f.nom,
  'arbres', json_group_array(a.numero)
) AS fiche
FROM forets AS f
INNER JOIN arbres AS a
  ON a.foret_id = f.id
WHERE f.id = 3
GROUP BY f.id, f.nom;
