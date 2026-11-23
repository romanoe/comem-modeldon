-- Musée · jointures · corrigé du TP de la semaine 6
-- Modélisation de Données · HEIG-VD / COMEM+
--
-- À exécuter sur une base neuve, pour retrouver les nombres de lignes annoncés :
--   sqlite3 musee-corrige.db
--   sqlite> .read musee.sql
--   sqlite> .read musee-donnees.sql
--   sqlite> .read musee-jointures-corrige.sql

PRAGMA foreign_keys = ON;

-- 1. Chaque œuvre avec le nom de son artiste
-- Résultat : 18 lignes

SELECT o.titre, a.nom
FROM oeuvres AS o
INNER JOIN artistes AS a
  ON o.artiste_id = a.id;

-- 2. Œuvres d'une exposition choisie, avec son titre
-- Résultat : 5 lignes

SELECT e.titre AS exposition, o.titre AS oeuvre
FROM expositions AS e
INNER JOIN expositions_oeuvres AS eo
  ON eo.exposition_id = e.id
INNER JOIN oeuvres AS o
  ON eo.oeuvre_id = o.id
WHERE e.titre = 'Femmes artistes';

-- 3. Billets avec leur tarif, y compris sans tarif
-- Résultat : 18 lignes, dont le billet 7 sans tarif
-- INNER JOIN en perdrait une : 17 lignes

SELECT b.id, b.date_visite, t.nom AS tarif, t.prix
FROM billets AS b
LEFT JOIN type_tarif AS t
  ON b.type_tarif_id = t.id;

-- 4. Ajouter une technique, puis œuvres et techniques sans correspondance
-- Toutes les techniques ont une œuvre : sans ajout, FULL OUTER JOIN = LEFT JOIN
-- Résultat : 3 lignes, 2 œuvres sans technique et 1 technique sans œuvre

INSERT INTO techniques (nom)
VALUES ('aquarelle');

SELECT o.titre, t.nom AS technique
FROM oeuvres AS o
FULL OUTER JOIN techniques AS t
  ON o.technique_id = t.id
WHERE o.id IS NULL
   OR t.id IS NULL;

-- 5. Œuvres jamais exposées, avec LEFT JOIN puis RIGHT JOIN
-- Résultat : 3 lignes dans les deux cas

SELECT o.titre
FROM oeuvres AS o
LEFT JOIN expositions_oeuvres AS eo
  ON eo.oeuvre_id = o.id
WHERE eo.oeuvre_id IS NULL;

SELECT o.titre
FROM expositions_oeuvres AS eo
RIGHT JOIN oeuvres AS o
  ON eo.oeuvre_id = o.id
WHERE eo.oeuvre_id IS NULL;

-- 6. Œuvres plus anciennes que La Nuit étoilée
-- Résultat : 4 lignes

SELECT titre, annee
FROM oeuvres
WHERE annee < (
  SELECT annee
  FROM oeuvres
  WHERE titre = 'La Nuit étoilée'
);

-- 7. Expositions sans aucun financement
-- Résultat : Collection permanente

SELECT titre
FROM expositions
WHERE id NOT IN (
  SELECT exposition_id
  FROM financement
);

-- 8. Artistes présent·e·s dans Femmes artistes
-- Résultat : 4 lignes

SELECT nom, prenom
FROM artistes
WHERE id IN (
  SELECT o.artiste_id
  FROM oeuvres AS o
  INNER JOIN expositions_oeuvres AS eo
    ON eo.oeuvre_id = o.id
  INNER JOIN expositions AS e
    ON eo.exposition_id = e.id
  WHERE e.titre = 'Femmes artistes'
);

-- 9. Financements non payés, avec partenaire et exposition, par une CTE
-- Résultat : 4 lignes, dont une sans montant connu

WITH non_payes AS (
  SELECT partenaire_id, exposition_id, montant
  FROM financement
  WHERE paye = 0
)
SELECT p.nom AS partenaire, e.titre AS exposition, np.montant
FROM non_payes AS np
INNER JOIN partenaires AS p
  ON np.partenaire_id = p.id
INNER JOIN expositions AS e
  ON np.exposition_id = e.id;

-- 10. Refaire une sous-requête avec une jointure, comparer les résultats
-- Question 8 reprise. Résultat : les mêmes 4 lignes
-- DISTINCT obligatoire : Frida Kahlo a deux œuvres dans l'exposition

SELECT DISTINCT a.nom, a.prenom
FROM artistes AS a
INNER JOIN oeuvres AS o
  ON o.artiste_id = a.id
INNER JOIN expositions_oeuvres AS eo
  ON eo.oeuvre_id = o.id
INNER JOIN expositions AS e
  ON eo.exposition_id = e.id
WHERE e.titre = 'Femmes artistes';
