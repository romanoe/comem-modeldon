---
title: "Examen type final · Corrigé"
lang: fr
---

![](logo.png)

# Corrigé · Examen type final ModelDon (Gestion des forêts)

Toutes les requêtes ont été testées sur SQLite, avec la base d'entraînement [forets.sql](https://comem-modeldon.onrender.com/exercices/forets.sql). Les résultats indiqués sont ceux de cette base. Toute requête équivalente est juste : les alias, l'ordre des colonnes et la mise en page sont libres.

## Partie 1 : Interroger · 12 points

### Question 1.1

:::: consigne
Les agent·e·s qui n'ont pas donné de téléphone : nom, prénom et adresse e-mail, par ordre alphabétique de nom.
::::

```sql
SELECT nom, prenom, email
FROM agents
WHERE telephone IS NULL
ORDER BY nom;
```

Résultat : Dubois, Rossi. `= NULL` ne renvoie aucune ligne : une comparaison avec `NULL` n'est jamais vraie.

### Question 1.2

:::: consigne
Les interventions non terminées du premier semestre 2026 : identifiant et date.
::::

```sql
SELECT id, date_intervention
FROM interventions
WHERE terminee = 0
  AND date_intervention BETWEEN '2026-01-01' AND '2026-06-30';
```

Résultat : interventions 4 et 6. `>= ... AND <= ...` est aussi juste.

### Question 1.3

:::: consigne
Les arbres dont l'année de plantation est inconnue ou antérieure à 1930 : forêt, numéro et année de plantation.
::::

```sql
SELECT foret_id, numero, annee_plantation
FROM arbres
WHERE annee_plantation IS NULL
   OR annee_plantation < 1930;
```

Résultat : 5 arbres, dont 3 sans année.

### Question 1.4

:::: consigne
L'agente Lina Rochat rejoint le service. Son adresse est `lina.rochat@exemple.ch`, elle n'a pas encore de téléphone. Écrire l'ajout.
::::

```sql
INSERT INTO agents (nom, prenom, email)
VALUES ('Rochat', 'Lina', 'lina.rochat@exemple.ch');
```

`id` omis : numéro attribué automatiquement. `telephone` omis, ou `NULL` écrit explicitement : les deux sont justes. Même ordre dans les deux listes.

### Question 1.5

:::: consigne
Sur l'intervention 14, la forêt 6 a finalement demandé 6 heures de travail. Écrire la modification.
::::

```sql
UPDATE forets_interventions
SET heures = 6
WHERE foret_id = 6
  AND intervention_id = 14;
```

### Question 1.6

:::: consigne
L'agente 3 quitte le service. Écrire la suppression, puis dire en une phrase ce qui se passe si elle a déjà mené des interventions.
::::

```sql
DELETE FROM agents
WHERE id = 3;
```

La suppression est refusée (`RESTRICT`) : l'agente et ses interventions restent en base. Sur la base d'entraînement : `FOREIGN KEY constraint failed`.

## Partie 2 : Connecter · 15 points {.nouvelle-page}

### Question 2.1

:::: consigne
Toutes les forêts avec le nom de leur zone, y compris les forêts qui n'appartiennent à aucune zone.
::::

```sql
SELECT f.nom AS foret, z.nom AS zone
FROM forets AS f
LEFT JOIN zones AS z
  ON f.zone_id = z.id;
```

Résultat : 7 lignes, Fontaines et Pré-Neuf avec une zone vide. `INNER JOIN` les écarte. `zones RIGHT JOIN forets` est aussi juste.

### Question 2.2

:::: consigne
Les agent·e·s qui n'ont aucune intervention en cours (non terminée) : nom et prénom.
::::

```sql
SELECT nom, prenom
FROM agents
WHERE id NOT IN (SELECT agent_id
                 FROM interventions
                 WHERE terminee = 0);
```

Résultat : Weber et Dubois (et Rochat, si la question 1.4 a été exécutée). Un `LEFT JOIN` sur une CTE des interventions non terminées est aussi juste.

### Question 2.3

:::: consigne
Les arbres plus hauts que la hauteur moyenne de tous les arbres : forêt, numéro et hauteur.
::::

```sql
SELECT foret_id, numero, hauteur
FROM arbres
WHERE hauteur > (SELECT AVG(hauteur)
                 FROM arbres);
```

Résultat : 6 arbres, la moyenne vaut environ 29,9 m. Le nom de la forêt, par une jointure, est aussi juste.

### Question 2.4

:::: consigne
La liste des forêts concernées par au moins une intervention non terminée : nom. Écrire la requête avec une CTE nommée `en_cours`.
::::

```sql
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
```

Résultat : Combes, Sapelle, Fontaines, Pré-Neuf, Bois-Noir.

## Partie 3 : Analyser · 16 points {.nouvelle-page}

### Question 3.1

:::: consigne
Pour chaque forêt : son nom, son nombre d'arbres et la hauteur moyenne de ses arbres, arrondie à une décimale. Toutes les forêts apparaissent.
::::

```sql
SELECT f.nom,
       COUNT(a.numero) AS nb_arbres,
       ROUND(AVG(a.hauteur), 1) AS hauteur_moyenne
FROM forets AS f
LEFT JOIN arbres AS a
  ON a.foret_id = f.id
GROUP BY f.id, f.nom;
```

Résultat : 7 forêts, dont Pré-Neuf et Joux-Derrière avec 0 arbre et une moyenne vide. Toute colonne obligatoire de `arbres` convient dans `COUNT`.

### Question 3.2

:::: consigne
Les agent·e·s qui ont mené au moins trois interventions terminées : nom, prénom et nombre d'interventions terminées.
::::

```sql
SELECT ag.nom, ag.prenom, COUNT(*) AS nb_terminees
FROM agents AS ag
INNER JOIN interventions AS i
  ON i.agent_id = ag.id
WHERE i.terminee = 1
GROUP BY ag.id, ag.nom, ag.prenom
HAVING COUNT(*) >= 3;
```

Résultat : Martin, 4 interventions terminées.

### Question 3.3

:::: consigne
L'accueil consulte chaque semaine le total des heures passées dans chaque forêt. Créer la vue `heures_par_foret` (nom de la forêt, total des heures), puis écrire la lecture de cette vue qui ne garde que les forêts de plus de 20 heures.
::::

```sql
CREATE VIEW heures_par_foret AS
SELECT f.nom, SUM(fi.heures) AS total_heures
FROM forets AS f
INNER JOIN forets_interventions AS fi
  ON fi.foret_id = f.id
GROUP BY f.id, f.nom;

SELECT *
FROM heures_par_foret
WHERE total_heures > 20;
```

Résultat : Grand Bois (30 h), Sapelle (25 h). La vue se lit comme une table : le filtre est un simple `WHERE`. `CREATE TABLE ... AS` ne convient pas : c'est une copie figée, fausse dès la prochaine intervention.

### Question 3.4

:::: consigne
Le service veut le nombre de forêts de chaque zone, zéro compris. Cette requête s'exécute sans erreur, mais son résultat est faux.

```sql
SELECT z.nom, COUNT(*) AS nb_forets
FROM zones AS z
LEFT JOIN forets AS f
  ON f.zone_id = z.id
GROUP BY z.id, z.nom;
```

a) Quelle ligne du résultat est fausse, et pourquoi ? (1 point)

b) Écrire la correction. (3 points)
::::

a) La zone Gorges affiche 1 forêt au lieu de 0. Sans forêt, le `LEFT JOIN` garde une ligne de `NULL`, et `COUNT(*)` compte toutes les lignes.

b) Compter une colonne de la table de droite :

```sql
SELECT z.nom, COUNT(f.id) AS nb_forets
FROM zones AS z
LEFT JOIN forets AS f
  ON f.zone_id = z.id
GROUP BY z.id, z.nom;
```

Remplacer le `LEFT JOIN` par un `INNER JOIN` ne corrige rien : Gorges disparaît du résultat.

## Partie 4 : Optimiser · 11 points {.nouvelle-page}

### Question 4.1

:::: consigne
La recherche des arbres d'une essence (`WHERE essence_id = 3`) devient lente. Écrire l'index, puis la commande qui affiche le plan de cette recherche sans l'exécuter. Quel mot du plan confirme que l'index est utilisé ?
::::

```sql
CREATE INDEX idx_arbres_essence
ON arbres (essence_id);

EXPLAIN QUERY PLAN
SELECT foret_id, numero
FROM arbres
WHERE essence_id = 3;
-- SEARCH arbres USING INDEX idx_arbres_essence (essence_id=?)
```

`SEARCH` confirme que l'index est utilisé. Le nom de l'index est libre.

### Question 4.2

:::: consigne
Le service consulte souvent les forêts d'une intervention :

```sql
SELECT foret_id, heures
FROM forets_interventions
WHERE intervention_id = 14;
```

a) La clé primaire de `forets_interventions` est le couple (`foret_id`, `intervention_id`). Le plan affiche-t-il `SCAN` ou `SEARCH` ? Justifier en une phrase. (3 points)

b) Écrire l'index qui accélère cette recherche. (1 point)
::::

a) `SCAN`. L'index de la clé composite est trié par sa première colonne, `foret_id` : il ne sert pas pour `intervention_id` seul.

b)

```sql
CREATE INDEX idx_forets_interventions_intervention
ON forets_interventions (intervention_id);
```

Le plan devient alors `SEARCH forets_interventions USING INDEX ...`.

### Question 4.3

:::: consigne
Pour afficher plus vite la fiche d'une forêt, un·e collègue propose d'ajouter une colonne `nb_arbres` à `forets`. Répondre en une phrase par point.

a) Comment s'appelle cette pratique ?

b) Quel risque fait-elle courir aux données ?

c) Que faut-il faire avant de la décider ?
::::

a) La dénormalisation.

b) `nb_arbres` est un attribut dérivé stocké : il faut le mettre à jour à chaque arbre ajouté ou supprimé, sinon il devient faux.

c) Mesurer d'abord : afficher le plan de la requête actuelle, essayer un index. La requête qui compte les arbres d'une forêt passe déjà par la clé primaire de `arbres`, dont `foret_id` est la première colonne : le compteur est inutile.

## Partie 5 : Données semi-structurées · 11 points

### Question 5.1

:::: consigne
Un·e agent·e a observé l'arbre 2 de la forêt 4 : il est sain, sa circonférence est de 260 cm, et un pic vert y niche. Écrire l'enregistrement de cette fiche dans `observations`, au format de l'exemple donné avec le modèle.
::::

```sql
UPDATE arbres
SET observations =
  '{"etat": "sain", "circonference_cm": 260, "nids": ["pic vert"]}'
WHERE foret_id = 4
  AND numero = 2;
```

Le JSON prend des guillemets doubles, sans virgule finale. Tout le texte se place entre apostrophes SQL. `nids` est un tableau, la circonférence un nombre. Les deux colonnes de la clé figurent dans `WHERE`. `"nids": "pic vert"` est aussi juste.

### Question 5.2

:::: consigne
Les arbres dont l'état est « malade » : nom de la forêt, numéro de l'arbre et circonférence.
::::

```sql
SELECT f.nom AS foret,
       a.numero,
       a.observations ->> '$.circonference_cm' AS circonference
FROM arbres AS a
INNER JOIN forets AS f
  ON a.foret_id = f.id
WHERE a.observations ->> '$.etat' = 'malade';
```

Résultat : Combes 2 (280), Grand Bois 2 (190), Sapelle 3 (300).

### Question 5.3

:::: consigne
L'application de terrain reçoit, pour la forêt 3, un seul document JSON : le nom de la forêt et la liste des numéros de ses arbres. Écrire la requête qui produit ce document :

```json
{"foret": "Sapelle", "arbres": [1, 2, 3]}
```
::::

```sql
SELECT json_object(
  'foret', f.nom,
  'arbres', json_group_array(a.numero)
) AS fiche
FROM forets AS f
INNER JOIN arbres AS a
  ON a.foret_id = f.id
WHERE f.id = 3
GROUP BY f.id, f.nom;
```

Résultat : `{"foret":"Sapelle","arbres":[1,2,3]}`.

## Partie 6 : QCM · 15 points {.nouvelle-page}

Une seule bonne réponse par question. La bonne réponse est en gras. Chaque autre réponse est suivie de la raison pour laquelle elle est fausse.

::: question
**1.** Table `agents` :

| nom | telephone |
|---|---|
| Martin | 079 111 22 33 |
| Rossi | `NULL` |
| Weber | 078 222 33 44 |

Quelles lignes renvoie la requête suivante ?

```sql
SELECT nom FROM agents
WHERE telephone <> '079 111 22 33';
```

- [ ] a) Rossi et Weber : une comparaison avec `NULL` n'est jamais vraie, Rossi est écarté.
- [x] **b) Weber** : Martin a ce numéro, Rossi n'en a aucun.
- [ ] c) Martin, Rossi et Weber : Martin a exactement ce numéro, la condition l'écarte.
- [ ] d) Aucune ligne : Weber a un autre numéro, la condition est vraie pour lui.
:::

::: question
**2.** Table `arbres` :

| id | foret_id | essence_id |
|---|---|---|
| 1 | 1 | 1 |
| 2 | 1 | 2 |
| 3 | 1 | 2 |
| 4 | 2 | 3 |
| 5 | 2 | 3 |

Combien de lignes renvoie `SELECT DISTINCT foret_id, essence_id FROM arbres;` ?

- [ ] a) 5 : `DISTINCT` retire les couples en double.
- [ ] b) 2 : ce serait `DISTINCT foret_id` seul. Ici, c'est le couple qui compte.
- [x] **c) 3** : (1, 1), (1, 2) et (2, 3).
- [ ] d) 4 : seul un doublon serait retiré, or il y en a deux.
:::

::: question
**3.** Table `essences` :

| id | nom |
|---|---|
| 1 | Chêne |
| 2 | Hêtre |
| 3 | Épicéa |
| 4 | Pin sylvestre |
| 5 | Pin noir |

Que garde `WHERE nom LIKE '%e'` ?

- [x] **a) Chêne, Hêtre et Pin sylvestre** : `%` remplace tout ce qui précède, le nom doit finir par « e ».
- [ ] b) Chêne et Hêtre : Pin sylvestre finit aussi par « e ».
- [ ] c) Aucune ligne : `%` se place où l'on veut, ici seul au début.
- [ ] d) Toutes les essences : le « e » final reste exigé, Épicéa et Pin noir ne finissent pas par « e ».
:::

::: question
**4.** La table `forets` compte 3 lignes, la table `zones` 2 lignes. Combien de lignes renvoie cette requête ?

```sql
SELECT f.nom, z.nom
FROM forets AS f
INNER JOIN zones AS z;
```

- [ ] a) 2 : sans `ON`, rien ne relie une forêt à sa zone.
- [ ] b) 3 : ce serait le cas avec `ON f.zone_id = z.id`, et toutes les forêts dans une zone.
- [ ] c) Une erreur : SQLite accepte la jointure sans `ON`.
- [x] **d) 6** : sans `ON`, toutes les combinaisons, 3 × 2.
:::

::: question
**5.** Quelle jointure donne les mêmes lignes que `zones LEFT JOIN forets` ?

- [ ] a) `forets LEFT JOIN zones` : elle garde toutes les forêts, pas toutes les zones.
- [ ] b) `zones INNER JOIN forets` : elle perd les zones sans forêt.
- [x] **c) `forets RIGHT JOIN zones`** : la table gardée entière, `zones`, passe à droite de `RIGHT JOIN`.
- [ ] d) `zones RIGHT JOIN forets` : elle garde toutes les forêts.
:::

::: question
**6.** Table `arbres` :

| id | annee_plantation | essence_id |
|---|---|---|
| 1 | 1902 | 1 |
| 2 | `NULL` | 1 |
| 3 | 1950 | 2 |
| 4 | `NULL` | 3 |
| 5 | 1988 | 1 |

Que renvoie la requête suivante ?

```sql
SELECT COUNT(*), COUNT(annee_plantation),
       COUNT(DISTINCT essence_id)
FROM arbres;
```

- [x] **a) 5, 3, 3** : toutes les lignes, les années connues, les essences différentes.
- [ ] b) 5, 3, 5 : `DISTINCT` ne compte que trois essences différentes.
- [ ] c) 5, 5, 3 : `COUNT(annee_plantation)` ignore les deux `NULL`.
- [ ] d) 3, 3, 3 : `COUNT(*)` compte toutes les lignes, `NULL` compris.
:::

::: question
**7.** Que produit cette requête ?

```sql
SELECT agent_id, COUNT(*)
FROM interventions
WHERE COUNT(*) >= 3
GROUP BY agent_id;
```

- [ ] a) Les agent·e·s qui ont au moins trois interventions : il faudrait `HAVING`, après `GROUP BY`.
- [x] **b) Une erreur** : un agrégat ne s'écrit pas dans `WHERE`, qui filtre avant le regroupement.
- [ ] c) Toutes les interventions : la requête ne s'exécute pas.
- [ ] d) Une seule ligne, le total : la requête ne s'exécute pas.
:::

::: question
**8.** Table `forets_interventions` :

| foret_id | intervention_id | heures |
|---|---|---|
| 1 | 14 | 6 |
| 2 | 14 | `NULL` |
| 6 | 14 | 3 |

Que renvoie `SELECT AVG(heures) FROM forets_interventions WHERE intervention_id = 14;` ?

- [x] **a) 4,5** : `AVG` ignore le `NULL`, (6 + 3) / 2.
- [ ] b) 3 : ce serait (6 + 3) / 3, comme si `NULL` valait 0.
- [ ] c) `NULL` : un seul `NULL` ne rend pas la moyenne vide.
- [ ] d) 9 : c'est la somme, `SUM(heures)`.
:::

::: question
**9.** Lundi, on crée la table suivante. Mardi, cinq interventions sont ajoutées. Que contient `stats_agents` mardi soir ?

```sql
CREATE TABLE stats_agents AS
SELECT agent_id, COUNT(*) AS nb
FROM interventions
GROUP BY agent_id;
```

- [ ] a) Les chiffres à jour, interventions de mardi comprises : seule une vue se recalcule.
- [ ] b) Une erreur, car la table est périmée : SQLite ne le sait pas, la table se lit normalement.
- [ ] c) Aucune ligne : la table a été remplie lundi.
- [x] **d) Les chiffres de lundi, sans les interventions de mardi** : `CREATE TABLE ... AS` crée une copie figée.
:::

::: question
**10.** La clé primaire de `forets_interventions` est le couple (`foret_id`, `intervention_id`). Quelle recherche donne un `SCAN` ?

- [ ] a) `WHERE foret_id = 3` : première colonne de l'index, `SEARCH`.
- [ ] b) `WHERE foret_id = 3 AND intervention_id = 14` : les deux colonnes, `SEARCH`.
- [x] **c) `WHERE intervention_id = 14`** : deuxième colonne seule, l'index trié par `foret_id` ne sert pas.
- [ ] d) Aucune des trois : la réponse c donne un `SCAN`.
:::

::: question
**11.** La colonne `nom` de `essences` porte `UNIQUE`, donc un index. Que donne `EXPLAIN QUERY PLAN` pour `WHERE nom LIKE '%pin%'` ?

- [ ] a) `SEARCH` avec l'index : le début du texte est inconnu, l'index trié ne sait pas où commencer.
- [x] **b) `SCAN`, un parcours complet** : `%` en tête rend l'index inutilisable.
- [ ] c) Une erreur : la requête est valide.
- [ ] d) Un nouvel index créé automatiquement : `EXPLAIN QUERY PLAN` ne crée rien.
:::

::: question
**12.** Sans aucun `CREATE INDEX`, laquelle de ces colonnes est déjà indexée ?

- [ ] a) `interventions.agent_id` : clé étrangère, `REFERENCES` ne crée aucun index.
- [ ] b) `arbres.essence_id` : clé étrangère, même raison.
- [ ] c) `forets.zone_id` : clé étrangère, même raison.
- [x] **d) `agents.email`** : `UNIQUE` crée un index.
:::

::: question
**13.** Combien d'erreurs de syntaxe contient ce document JSON ?

```json
{
  etat: 'malade',
  "circonference_cm": 280,
}
```

- [ ] a) 1 : il y en a trois.
- [x] **b) 3** : clé `etat` sans guillemets, apostrophes autour de `malade`, virgule après la dernière valeur.
- [ ] c) 2 : la virgule finale compte aussi.
- [ ] d) 4 : `"circonference_cm": 280` est juste, un nombre ne prend pas de guillemets.
:::

::: question
**14.** Fichier `releves.csv` :

```
hauteur
12
9
30
```

On lance `.import --csv releves.csv releves` sans avoir créé la table `releves`. Que renvoie `SELECT hauteur FROM releves WHERE hauteur > 9;` ?

- [ ] a) 12 et 30 : ce serait le cas avec une colonne typée en nombre.
- [ ] b) 12, 9 et 30 : 9 n'est jamais plus grand que 9.
- [ ] c) 30 seulement : en texte, « 30 » vient avant « 9 ».
- [x] **d) Aucune ligne** : colonnes `TEXT`, comparaison de textes. « 12 », « 9 » et « 30 » ne dépassent pas « 9 » dans l'ordre du dictionnaire.
:::

::: question
**15.** Que renvoie `WHERE observations ->> '$.eta' = 'malade'`, où le nom de la clé est mal orthographié ?

- [x] **a) Aucune ligne, et aucune erreur** : la clé absente donne `NULL`, et la comparaison n'est jamais vraie.
- [ ] b) Une erreur de syntaxe : le chemin est valide, la clé n'existe simplement pas.
- [ ] c) Tous les arbres : la condition n'est vraie pour aucun.
- [ ] d) Les arbres malades : SQLite corrige la clé : SQLite ne corrige rien.
:::

