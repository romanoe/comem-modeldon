-- Musée · indicateurs · corrigé du TP de la semaine 7
-- Modélisation de Données · HEIG-VD / COMEM+
--
-- À exécuter sur une base neuve, pour retrouver les résultats annoncés :
--   sqlite3 musee-corrige.db
--   sqlite> .read musee.sql
--   sqlite> .read musee-donnees.sql
--   sqlite> .read musee-indicateurs-corrige.sql

PRAGMA foreign_keys = ON;

-- 1. Nombre total d'œuvres, puis d'œuvres exposées
-- Résultat : 18 œuvres, dont 15 présentes dans au moins une exposition
-- DISTINCT obligatoire : une œuvre exposée deux fois ne compte qu'une fois

SELECT COUNT(*) AS nb_oeuvres
FROM oeuvres;

SELECT COUNT(DISTINCT oeuvre_id) AS nb_exposees
FROM expositions_oeuvres;

-- 2. Nombre d'œuvres par statut
-- Résultat : 4 lignes, exposée 8, en réserve 8, en prêt 1, en restauration 1

SELECT statut, COUNT(*) AS nb_oeuvres
FROM oeuvres
GROUP BY statut;

-- 3. Nombre d'œuvres par artiste, du plus grand au plus petit
-- Résultat : 11 lignes, Monet en tête avec 3 œuvres

SELECT a.nom, COUNT(*) AS nb_oeuvres
FROM artistes AS a
INNER JOIN oeuvres AS o
  ON o.artiste_id = a.id
GROUP BY a.id, a.nom
ORDER BY nb_oeuvres DESC;

-- 4. Artistes ayant au moins deux œuvres
-- Résultat : 6 lignes, Monet avec 3, puis 5 artistes avec 2

SELECT a.nom, COUNT(*) AS nb_oeuvres
FROM artistes AS a
INNER JOIN oeuvres AS o
  ON o.artiste_id = a.id
GROUP BY a.id, a.nom
HAVING COUNT(*) >= 2
ORDER BY nb_oeuvres DESC;

-- 5. Prix moyen d'un billet, arrondi à deux décimales
-- Résultat : 11.88, calculé sur les 17 billets qui ont un tarif
-- AVG ignore le billet 7, sans tarif

SELECT ROUND(AVG(t.prix), 2) AS prix_moyen
FROM billets AS b
INNER JOIN type_tarif AS t
  ON b.type_tarif_id = t.id;

-- 6. Chiffre d'affaires par exposition, billets sans tarif compris
-- Résultat : 4 lignes, Lumières impressionnistes compte 7 billets pour 78.0
-- LEFT JOIN garde le billet 7 dans nb_billets, SUM ignore son prix NULL
-- INNER JOIN en perdrait un : 6 billets

SELECT e.titre,
       COUNT(*) AS nb_billets,
       SUM(t.prix) AS chiffre_affaires
FROM billets AS b
INNER JOIN expositions AS e
  ON b.exposition_id = e.id
LEFT JOIN type_tarif AS t
  ON b.type_tarif_id = t.id
GROUP BY e.id, e.titre;

-- 7. Fréquentation par salle, Atelier compris
-- Résultat : 5 lignes, Atelier à 0
-- COUNT(b.id) et non COUNT(*) : sinon Atelier compterait 1
-- Une exposition dans deux salles compte ses billets dans chacune

SELECT s.nom, COUNT(b.id) AS nb_billets
FROM salles AS s
LEFT JOIN expositions_salles AS es
  ON es.salle_id = s.id
LEFT JOIN billets AS b
  ON b.exposition_id = es.exposition_id
GROUP BY s.id, s.nom;

-- 8. Total des financements, payés et non payés
-- Résultat : 2 lignes, payé (1) 47000.0, non payé (0) 30500.0
-- SUM ignore le financement sans montant

SELECT paye, SUM(montant) AS total
FROM financement
GROUP BY paye;

-- 9. Nombre de financements sans montant connu
-- Résultat : 1
-- COUNT(*) compte les lignes, COUNT(montant) les montants connus

SELECT COUNT(*) - COUNT(montant) AS sans_montant
FROM financement;

-- 10. Vue chiffre_affaires, puis la lire triée
-- Résultat : 4 lignes, Lumières impressionnistes en tête
-- DROP VIEW permet de relancer le script

DROP VIEW IF EXISTS chiffre_affaires;

CREATE VIEW chiffre_affaires AS
SELECT e.titre,
       COUNT(*) AS nb_billets,
       SUM(t.prix) AS chiffre_affaires
FROM billets AS b
INNER JOIN expositions AS e
  ON b.exposition_id = e.id
LEFT JOIN type_tarif AS t
  ON b.type_tarif_id = t.id
GROUP BY e.id, e.titre;

SELECT *
FROM chiffre_affaires
ORDER BY chiffre_affaires DESC;
