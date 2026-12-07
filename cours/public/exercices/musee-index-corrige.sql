-- Musée · index · corrigé du TP de la semaine 8
-- Modélisation de Données · HEIG-VD / COMEM+
--
-- À exécuter sur une base neuve, pour retrouver les plans annoncés :
--   sqlite3 musee-corrige.db
--   sqlite> .read musee.sql
--   sqlite> .read musee-donnees.sql
--   sqlite> .read musee-index-corrige.sql
--
-- Le script se relance : chaque index est supprimé avant d'être recréé.

PRAGMA foreign_keys = ON;

DROP INDEX IF EXISTS idx_oeuvres_artiste;
DROP INDEX IF EXISTS idx_billets_exposition;
DROP INDEX IF EXISTS idx_oeuvres_annee;
DROP INDEX IF EXISTS idx_expositions_oeuvres_exposition;

-- 1. Index existants
-- Résultat : 7 index, tous sqlite_autoindex_..., créés par SQLite
-- Un par contrainte UNIQUE (salles, courants, techniques, type_tarif)
-- Un par clé primaire composite (financement et les deux tables de liaison)
-- Aucun pour INTEGER PRIMARY KEY : la clé est déjà l'ordre de la table

SELECT name, tbl_name
FROM sqlite_master
WHERE type = 'index';

-- 2. Œuvres d'un·e artiste
-- Avant : SCAN oeuvres
-- Après : SEARCH oeuvres USING INDEX idx_oeuvres_artiste (artiste_id=?)

EXPLAIN QUERY PLAN
SELECT titre
FROM oeuvres
WHERE artiste_id = 1;

CREATE INDEX idx_oeuvres_artiste
ON oeuvres (artiste_id);

EXPLAIN QUERY PLAN
SELECT titre
FROM oeuvres
WHERE artiste_id = 1;

-- 3. Billets d'une exposition
-- Avant : SCAN billets
-- Après : SEARCH billets USING INDEX idx_billets_exposition (exposition_id=?)

EXPLAIN QUERY PLAN
SELECT date_visite
FROM billets
WHERE exposition_id = 1;

CREATE INDEX idx_billets_exposition
ON billets (exposition_id);

EXPLAIN QUERY PLAN
SELECT date_visite
FROM billets
WHERE exposition_id = 1;

-- 4. Jointure entre billets et expositions
-- Sans filtre : SCAN b, puis SEARCH e USING INTEGER PRIMARY KEY
-- Tous les billets sont lus : le SCAN est normal, aucun index ne l'évite
-- Avec un filtre sur l'exposition : SEARCH e, puis SEARCH b USING INDEX
-- idx_billets_exposition, posé à la question 3

EXPLAIN QUERY PLAN
SELECT e.titre, b.date_visite
FROM billets AS b
INNER JOIN expositions AS e
  ON b.exposition_id = e.id;

EXPLAIN QUERY PLAN
SELECT e.titre, b.date_visite
FROM expositions AS e
INNER JOIN billets AS b
  ON b.exposition_id = e.id
WHERE e.id = 1;

-- 5. Œuvres triées par année
-- Avant : SCAN oeuvres, puis USE TEMP B-TREE FOR ORDER BY
-- Après : SCAN oeuvres USING INDEX idx_oeuvres_annee, sans tri temporaire
-- Le SCAN reste : toutes les œuvres sont demandées, l'index fournit l'ordre

EXPLAIN QUERY PLAN
SELECT titre, annee
FROM oeuvres
ORDER BY annee;

CREATE INDEX idx_oeuvres_annee
ON oeuvres (annee);

EXPLAIN QUERY PLAN
SELECT titre, annee
FROM oeuvres
ORDER BY annee;

-- 6. Œuvres d'une exposition, expositions d'une œuvre
-- Expositions d'une œuvre : SEARCH eo USING COVERING INDEX
--   sqlite_autoindex_expositions_oeuvres_1 (oeuvre_id=?)
--   oeuvre_id est la première colonne de la clé composite
-- Œuvres d'une exposition : SCAN eo
--   exposition_id n'est que la deuxième colonne de la clé composite

EXPLAIN QUERY PLAN
SELECT e.titre
FROM expositions_oeuvres AS eo
INNER JOIN expositions AS e
  ON e.id = eo.exposition_id
WHERE eo.oeuvre_id = 1;

EXPLAIN QUERY PLAN
SELECT o.titre
FROM expositions_oeuvres AS eo
INNER JOIN oeuvres AS o
  ON o.id = eo.oeuvre_id
WHERE eo.exposition_id = 1;

-- 7. Index manquant sur expositions_oeuvres
-- Après : SEARCH eo USING INDEX idx_expositions_oeuvres_exposition
--   (exposition_id=?), puis SEARCH o USING INTEGER PRIMARY KEY
-- Index sur exposition_id seul : la clé composite couvre déjà oeuvre_id

CREATE INDEX idx_expositions_oeuvres_exposition
ON expositions_oeuvres (exposition_id);

EXPLAIN QUERY PLAN
SELECT o.titre
FROM expositions_oeuvres AS eo
INNER JOIN oeuvres AS o
  ON o.id = eo.oeuvre_id
WHERE eo.exposition_id = 1;

-- 8. Index sur statut : contre
-- 4 valeurs pour 18 œuvres, dont exposée 8 et en réserve 8
-- Un filtre sur statut renvoie souvent près de la moitié de la table
-- L'index coûterait à chaque écriture pour un gain faible

SELECT statut, COUNT(*) AS nb_oeuvres
FROM oeuvres
GROUP BY statut;

-- 9. Recherche d'un titre avec LIKE '%...%'
-- Résultat : La Nuit étoilée
-- Plan : SCAN oeuvres, même avec un index sur titre
-- Le % en tête empêche l'accès direct : on ne sait pas par où commencer

EXPLAIN QUERY PLAN
SELECT titre
FROM oeuvres
WHERE titre LIKE '%nuit%';

SELECT titre
FROM oeuvres
WHERE titre LIKE '%nuit%';

-- 10. Compteur de billets sur expositions : contre
-- COUNT(*) passe déjà par idx_billets_exposition, posé à la question 3
-- Plan : SEARCH billets USING COVERING INDEX idx_billets_exposition
-- Résultat : 4 billets pour l'exposition 1
-- Le compteur devrait être mis à jour à chaque vente, sans gain mesuré

EXPLAIN QUERY PLAN
SELECT COUNT(*) AS nb_billets
FROM billets
WHERE exposition_id = 1;

SELECT COUNT(*) AS nb_billets
FROM billets
WHERE exposition_id = 1;
