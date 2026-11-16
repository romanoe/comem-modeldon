-- Musée · requêtes · corrigé du TP de la semaine 5
-- Modélisation de Données · HEIG-VD / COMEM+
--
-- À exécuter sur une base neuve, car ce script modifie les données :
--   sqlite3 musee-corrige.db
--   sqlite> .read musee.sql
--   sqlite> .read musee-donnees.sql
--   sqlite> .read musee-requetes-corrige.sql
--
-- Les erreurs des questions 9 et 10 sont attendues : les contraintes refusent.
-- Le choix d'un·e artiste, d'une lettre ou d'une exposition est libre.

PRAGMA foreign_keys = ON;

-- 1. Œuvres d'un·e artiste, de la plus ancienne à la plus récente
-- Résultat : 3 lignes

SELECT titre, annee
FROM oeuvres
WHERE artiste_id = 1
ORDER BY annee ASC;

-- 2. Œuvres sans technique renseignée
-- Résultat : 2 lignes

SELECT titre
FROM oeuvres
WHERE technique_id IS NULL;

-- 3. Expositions qui commencent en 2027
-- Résultat : 2 lignes

SELECT titre, date_debut
FROM expositions
WHERE date_debut BETWEEN '2027-01-01' AND '2027-12-31';

-- 4. Artistes dont le nom commence par une lettre choisie
-- Résultat : 2 lignes

SELECT nom, prenom
FROM artistes
WHERE nom LIKE 'K%';

-- 5. Les trois tarifs les plus chers
-- Résultat : plein, groupe, réduit

SELECT nom, prix
FROM type_tarif
ORDER BY prix DESC
LIMIT 3;

-- 6. Billets d'une exposition, triés par date de visite
-- Résultat : 6 lignes

SELECT id, date_visite, type_tarif_id
FROM billets
WHERE exposition_id = 3
ORDER BY date_visite ASC;

-- 7. Ajouter une œuvre, puis corriger son année
-- id omis : numéro 19 attribué automatiquement

INSERT INTO oeuvres (titre, annee, statut, technique_id, courant_id, artiste_id)
VALUES ('Les Coquelicots', 1872, 'en réserve', 1, 1, 1);

SELECT id, titre, annee
FROM oeuvres
WHERE titre = 'Les Coquelicots';

UPDATE oeuvres
SET annee = 1873
WHERE titre = 'Les Coquelicots';

-- 8. Marquer un financement comme payé
-- Clé composite : les deux colonnes dans WHERE

SELECT partenaire_id, exposition_id, paye
FROM financement
WHERE partenaire_id = 3
  AND exposition_id = 3;

UPDATE financement
SET paye = 1
WHERE partenaire_id = 3
  AND exposition_id = 3;

-- 9. Supprimer un billet, puis une exposition qui a des billets
-- Le billet disparaît. L'exposition reste : RESTRICT sur billets.exposition_id

SELECT id, date_visite
FROM billets
WHERE id = 18;

DELETE FROM billets
WHERE id = 18;

DELETE FROM expositions
WHERE id = 2;

-- 10. Provoquer un refus par contrainte
-- Quatre erreurs attendues, aucune ligne ajoutée

-- NOT NULL : artistes.nom obligatoire
INSERT INTO artistes (prenom)
VALUES ('Claude');

-- UNIQUE : techniques.nom existe déjà
INSERT INTO techniques (nom)
VALUES ('bronze');

-- CHECK : type_tarif.prix négatif
INSERT INTO type_tarif (nom, prix)
VALUES ('erreur', -5);

-- REFERENCES : aucun artiste 99
INSERT INTO oeuvres (titre, artiste_id)
VALUES ('Sans artiste', 99);
