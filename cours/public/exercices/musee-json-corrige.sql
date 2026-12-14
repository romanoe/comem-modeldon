-- Musée · données semi-structurées · corrigé du TP de la semaine 9
-- Modélisation de Données · HEIG-VD / COMEM+
--
-- À exécuter sur une base neuve, dans le dossier qui contient billetterie.csv :
--   sqlite3 musee-corrige.db
--   sqlite> .read musee.sql
--   sqlite> .read musee-donnees.sql
--   sqlite> .read musee-json-corrige.sql
--
-- La question 9 ajoute une colonne à oeuvres : le script ne se relance
-- que sur une base neuve.

PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS ventes;

-- 1. Import de billetterie.csv dans ventes
-- Table absente : SQLite la crée depuis la ligne d'en-tête
-- Résultat : 8 lignes, trois colonnes, toutes de type TEXT

.import --csv billetterie.csv ventes

SELECT COUNT(*) AS nb_ventes
FROM ventes;

-- 2. Ventes triées par prix
-- Ordre obtenu : 0, 10, 10, 12, 14, 18, 18, 6
-- typeof(prix) : text sur chaque ligne
-- Les prix se comparent comme des mots : '6' vient après '18'

SELECT date_visite, tarif, prix, typeof(prix) AS type_prix
FROM ventes
ORDER BY prix;

-- 3. Table ventes typée, import sans la ligne d'en-tête
-- Ordre obtenu : 0, 6, 10, 10, 12, 14, 18, 18
-- typeof(prix) : integer sur chaque ligne
-- Sans --skip 1, l'en-tête deviendrait une vente de plus

DROP TABLE ventes;

CREATE TABLE ventes (
  date_visite TEXT NOT NULL,
  tarif TEXT NOT NULL,
  prix INTEGER NOT NULL CHECK (prix >= 0)
);

.import --csv --skip 1 billetterie.csv ventes

SELECT date_visite, tarif, prix, typeof(prix) AS type_prix
FROM ventes
ORDER BY prix;

-- 4. Fiche JSON d'une œuvre, écrite à la main
-- Guillemets doubles autour des clés et des textes
-- Nombre sans guillemets, virgule entre les valeurs seulement
--
-- {
--   "titre": "La Nuit étoilée",
--   "annee": 1889,
--   "artiste": "van Gogh",
--   "technique": "huile sur toile"
-- }

-- 5. Vérification avec json_valid
-- Résultat : 1 pour la fiche de la question 4
-- Résultat : 0 pour la même fiche, clés sans guillemets et virgule finale

SELECT json_valid('{
  "titre": "La Nuit étoilée",
  "annee": 1889,
  "artiste": "van Gogh",
  "technique": "huile sur toile"
}') AS valide;

SELECT json_valid('{
  titre: "La Nuit étoilée",
  annee: 1889,
}') AS valide;

-- 6. Fiche d'une œuvre : titre, année, artiste, technique
-- Résultat : {"titre":"La Nuit étoilée","annee":1889,
--             "artiste":"van Gogh","technique":"huile sur toile"}
-- Même document qu'à la question 4, produit par la base

SELECT json_object(
  'titre', o.titre,
  'annee', o.annee,
  'artiste', a.nom,
  'technique', t.nom
) AS fiche
FROM oeuvres AS o
INNER JOIN artistes AS a
  ON o.artiste_id = a.id
LEFT JOIN techniques AS t
  ON o.technique_id = t.id
WHERE o.id = 6;

-- 7. Fiche d'une œuvre sans technique : Senecio
-- Avec INNER JOIN sur techniques : aucune ligne, donc aucune fiche
-- Avec LEFT JOIN : la fiche existe, "technique" vaut null
-- Résultat : {"titre":"Senecio","annee":1922,"artiste":"Klee","technique":null}

SELECT json_object(
  'titre', o.titre,
  'annee', o.annee,
  'artiste', a.nom,
  'technique', t.nom
) AS fiche
FROM oeuvres AS o
INNER JOIN artistes AS a
  ON o.artiste_id = a.id
INNER JOIN techniques AS t
  ON o.technique_id = t.id
WHERE o.id = 11;

SELECT json_object(
  'titre', o.titre,
  'annee', o.annee,
  'artiste', a.nom,
  'technique', t.nom
) AS fiche
FROM oeuvres AS o
INNER JOIN artistes AS a
  ON o.artiste_id = a.id
LEFT JOIN techniques AS t
  ON o.technique_id = t.id
WHERE o.id = 11;

-- 8. Fiche d'une exposition avec la liste de ses œuvres
-- Deux jointures pour traverser la table de liaison
-- GROUP BY : une ligne, donc un seul document, par exposition
-- Résultat : {"exposition":"Femmes artistes","oeuvres":["Le Berceau",
--             "La Valse","Tête Dada","Les Deux Frida",
--             "Autoportrait au collier d'épines"]}

SELECT json_object(
  'exposition', e.titre,
  'oeuvres', json_group_array(o.titre)
) AS fiche
FROM expositions AS e
INNER JOIN expositions_oeuvres AS eo
  ON eo.exposition_id = e.id
INNER JOIN oeuvres AS o
  ON eo.oeuvre_id = o.id
WHERE e.id = 3
GROUP BY e.id, e.titre;

-- 9. Colonne details sur oeuvres : deux formats, une clé lue
-- Une vidéo et une sculpture n'ont pas les mêmes besoins d'accrochage
-- Une seule colonne JSON, aucune colonne vide pour l'autre format
-- Résultat : Ever Is Over All|2

ALTER TABLE oeuvres
  ADD COLUMN details TEXT
  CHECK (json_valid(details));

UPDATE oeuvres
SET details = '{"format": "vidéo", "projecteurs": 2, "son": true}'
WHERE id = 17;

UPDATE oeuvres
SET details = '{"format": "sculpture", "socle": true}'
WHERE id = 7;

SELECT titre,
       details ->> '$.projecteurs' AS projecteurs
FROM oeuvres
WHERE details ->> '$.format' = 'vidéo';

-- 10. Relationnel ou JSON
-- Relationnel : artistes, œuvres, expositions, billets, tarifs
--   Liens entre tables, clés étrangères, filtres et calculs fréquents
--   Le relationnel vérifie la donnée : FK, NOT NULL, CHECK
-- JSON : details, propre à chaque format d'œuvre
--   Clés différentes d'une œuvre à l'autre, rarement filtrées
--   Nouveau format : aucun ALTER TABLE
-- JSON en sortie : les fiches des questions 6 à 8
--   Produites à la demande pour une application, jamais stockées
--   Les stocker recopierait le nom de l'artiste dans chaque fiche
