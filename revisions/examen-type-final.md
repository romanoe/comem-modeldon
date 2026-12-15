---
title: "Examen type · Final"
lang: fr
---

![](logo.png)

# Modélisation de données (ModelDon)

## Examen type · Final

**Programme :** cours 05 à 09\
**Durée :** 2h00, sur papier\
**Documents autorisés :** une feuille A4 recto-verso manuscrite

> L'examen final se déroule sur papier : aucune exécution de requête SQL n'est possible. Il s'agit d'évaluer votre capacité à interroger, relier, analyser et optimiser une base existante, et à manipuler des données semi-structurées.
>
> Lisez chaque question jusqu'au bout : chaque mot de l'énoncé compte. Répondez dans les cadres prévus. Si l'espace est insuffisant, poursuivez sur une feuille de brouillon en indiquant votre nom, votre prénom et votre classe sur chaque feuille jointe à la copie.

> **Entraînement :** exceptionnellement, pour cet examen type, la base est fournie afin de vérifier vos requêtes sur ordinateur : [forets.sql](https://comem-modeldon.onrender.com/exercices/forets.sql), à lancer avec `.read forets.sql`. À l'examen final, aucune base n'est fournie : tout se fait sur papier.

---

## Barème

| Partie | Points |
|---|:---:|
| Partie 1 : Interroger | 12 |
| Partie 2 : Connecter | 15 |
| Partie 3 : Analyser | 16 |
| Partie 4 : Optimiser | 11 |
| Partie 5 : Données semi-structurées | 11 |
| Partie 6 : QCM | 15 |
| **TOTAL** | **80** |

## Modèle de la base {.nouvelle-page}

Le service forestier du canton a mis en service la base de données conçue à l'examen intermédiaire. Toutes les questions des parties 1 à 5 portent sur ce modèle logique.

![](images/mld-forets.svg){.diagramme}

### Informations sur la base

- La base est en **SQLite**. `DECIMAL` y devient `REAL`, `VARCHAR` devient `TEXT`.
- Les dates sont stockées en `TEXT`, au format `AAAA-MM-JJ` : elles se comparent et se trient comme des dates.
- `terminee` vaut `0` (non terminée) ou `1` (terminée).
- Depuis l'examen intermédiaire, `arbres` porte une colonne de plus, `observations`, de type `TEXT`. Elle contient une fiche JSON, ou reste vide. Elle refuse un JSON invalide. Exemple de fiche :

```json
{"etat": "malade", "circonference_cm": 280, "nids": ["pic noir"]}
```

- Modes de suppression : la suppression d'une zone conserve ses forêts (`SET NULL`), un·e agent·e qui a des interventions ne peut pas être supprimé·e (`RESTRICT`), la suppression d'une intervention supprime le détail de ses forêts (`CASCADE`).

### Consignes

- Une requête par question, terminée par un point-virgule.
- Afficher seulement les colonnes demandées. Les alias sont libres.

## Partie 1 : Interroger · 12 points {.nouvelle-page}

2 points par question.

### Question 1.1

Les agent·e·s qui n'ont pas donné de téléphone : nom, prénom et adresse e-mail, par ordre alphabétique de nom.

::: {.zone .zone-s}
:::

### Question 1.2

Les interventions non terminées du premier semestre 2026 : identifiant et date.

::: {.zone .zone-s}
:::

### Question 1.3

Les arbres dont l'année de plantation est inconnue ou antérieure à 1930 : forêt, numéro et année de plantation.

::: {.zone .zone-s}
:::

### Question 1.4 {.nouvelle-page}

L'agente Lina Rochat rejoint le service. Son adresse est `lina.rochat@exemple.ch`, elle n'a pas encore de téléphone. Écrire l'ajout.

::: {.zone .zone-s}
:::

### Question 1.5

Sur l'intervention 14, la forêt 6 a finalement demandé 6 heures de travail. Écrire la modification.

::: {.zone .zone-s}
:::

### Question 1.6

L'agente 3 quitte le service. Écrire la suppression, puis dire en une phrase ce qui se passe si elle a déjà mené des interventions.

::: {.zone .zone-m}
:::

## Partie 2 : Connecter · 15 points {.nouvelle-page}

### Question 2.1 · 3 points

Toutes les forêts avec le nom de leur zone, y compris les forêts qui n'appartiennent à aucune zone.

::: {.zone .zone-m}
:::

### Question 2.2 · 4 points

Les agent·e·s qui n'ont aucune intervention en cours (non terminée) : nom et prénom.

::: {.zone .zone-m}
:::

### Question 2.3 · 4 points {.nouvelle-page}

Les arbres plus hauts que la hauteur moyenne de tous les arbres : forêt, numéro et hauteur.

::: {.zone .zone-m}
:::

### Question 2.4 · 4 points

La liste des forêts concernées par au moins une intervention non terminée : nom. Écrire la requête avec une CTE nommée `en_cours`.

::: {.zone .zone-t}
:::

## Partie 3 : Analyser · 16 points {.nouvelle-page}

### Question 3.1 · 4 points

Pour chaque forêt : son nom, son nombre d'arbres et la hauteur moyenne de ses arbres, arrondie à une décimale. Toutes les forêts apparaissent.

::: {.zone .zone-t}
:::

### Question 3.2 · 4 points {.nouvelle-page}

Les agent·e·s qui ont mené au moins trois interventions terminées : nom, prénom et nombre d'interventions terminées.

::: {.zone .zone-t}
:::

### Question 3.3 · 4 points

L'accueil consulte chaque semaine le total des heures passées dans chaque forêt. Créer la vue `heures_par_foret` (nom de la forêt, total des heures), puis écrire la lecture de cette vue qui ne garde que les forêts de plus de 20 heures.

::: {.zone .zone-t}
:::

### Question 3.4 · 4 points {.nouvelle-page}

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

::: {.zone .zone-m}
:::

## Partie 4 : Optimiser · 11 points {.nouvelle-page}

### Question 4.1 · 4 points

La recherche des arbres d'une essence (`WHERE essence_id = 3`) devient lente. Écrire l'index, puis la commande qui affiche le plan de cette recherche sans l'exécuter. Quel mot du plan confirme que l'index est utilisé ?

::: {.zone .zone-m}
:::

### Question 4.2 · 4 points

Le service consulte souvent les forêts d'une intervention :

```sql
SELECT foret_id, heures
FROM forets_interventions
WHERE intervention_id = 14;
```

a) La clé primaire de `forets_interventions` est le couple (`foret_id`, `intervention_id`). Le plan affiche-t-il `SCAN` ou `SEARCH` ? Justifier en une phrase. (3 points)

b) Écrire l'index qui accélère cette recherche. (1 point)

::: {.zone .zone-m}
:::

### Question 4.3 · 3 points {.nouvelle-page}

Pour afficher plus vite la fiche d'une forêt, un·e collègue propose d'ajouter une colonne `nb_arbres` à `forets`. Répondre en une phrase par point.

a) Comment s'appelle cette pratique ?

::: {.zone .zone-xs}
:::

b) Quel risque fait-elle courir aux données ?

::: {.zone .zone-s}
:::

c) Que faut-il faire avant de la décider ?

::: {.zone .zone-s}
:::

## Partie 5 : Données semi-structurées · 11 points

### Question 5.1 · 3 points

Un·e agent·e a observé l'arbre 2 de la forêt 4 : il est sain, sa circonférence est de 260 cm, et un pic vert y niche. Écrire l'enregistrement de cette fiche dans `observations`, au format de l'exemple donné avec le modèle.

::: {.zone .zone-m}
:::

### Question 5.2 · 4 points {.nouvelle-page}

Les arbres dont l'état est « malade » : nom de la forêt, numéro de l'arbre et circonférence.

::: {.zone .zone-m}
:::

### Question 5.3 · 4 points

L'application de terrain reçoit, pour la forêt 3, un seul document JSON : le nom de la forêt et la liste des numéros de ses arbres. Écrire la requête qui produit ce document :

```json
{"foret": "Sapelle", "arbres": [1, 2, 3]}
```

::: {.zone .zone-t}
:::

## Partie 6 : QCM · 15 points {.nouvelle-page}

Une seule bonne réponse par question. 1 point par bonne réponse, aucun point retiré en cas d'erreur.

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

- [ ] a) Rossi et Weber
- [ ] b) Weber
- [ ] c) Martin, Rossi et Weber
- [ ] d) Aucune ligne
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

- [ ] a) 5
- [ ] b) 2
- [ ] c) 3
- [ ] d) 4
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

- [ ] a) Chêne, Hêtre et Pin sylvestre
- [ ] b) Chêne et Hêtre
- [ ] c) Aucune ligne : `%` doit encadrer le motif
- [ ] d) Toutes les essences
:::

::: question
**4.** La table `forets` compte 3 lignes, la table `zones` 2 lignes. Combien de lignes renvoie cette requête ?

```sql
SELECT f.nom, z.nom
FROM forets AS f
INNER JOIN zones AS z;
```

- [ ] a) 2
- [ ] b) 3
- [ ] c) Une erreur
- [ ] d) 6
:::

::: question
**5.** Quelle jointure donne les mêmes lignes que `zones LEFT JOIN forets` ?

- [ ] a) `forets LEFT JOIN zones`
- [ ] b) `zones INNER JOIN forets`
- [ ] c) `forets RIGHT JOIN zones`
- [ ] d) `zones RIGHT JOIN forets`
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

- [ ] a) 5, 3, 3
- [ ] b) 5, 3, 5
- [ ] c) 5, 5, 3
- [ ] d) 3, 3, 3
:::

::: question
**7.** Que produit cette requête ?

```sql
SELECT agent_id, COUNT(*)
FROM interventions
WHERE COUNT(*) >= 3
GROUP BY agent_id;
```

- [ ] a) Les agent·e·s qui ont au moins trois interventions
- [ ] b) Une erreur
- [ ] c) Toutes les interventions
- [ ] d) Une seule ligne, le total
:::

::: question
**8.** Table `forets_interventions` :

| foret_id | intervention_id | heures |
|---|---|---|
| 1 | 14 | 6 |
| 2 | 14 | `NULL` |
| 6 | 14 | 3 |

Que renvoie `SELECT AVG(heures) FROM forets_interventions WHERE intervention_id = 14;` ?

- [ ] a) 4,5
- [ ] b) 3
- [ ] c) `NULL`
- [ ] d) 9
:::

::: question
**9.** Lundi, on crée la table suivante. Mardi, cinq interventions sont ajoutées. Que contient `stats_agents` mardi soir ?

```sql
CREATE TABLE stats_agents AS
SELECT agent_id, COUNT(*) AS nb
FROM interventions
GROUP BY agent_id;
```

- [ ] a) Les chiffres à jour, interventions de mardi comprises
- [ ] b) Une erreur, car la table est périmée
- [ ] c) Aucune ligne
- [ ] d) Les chiffres de lundi, sans les interventions de mardi
:::

::: question
**10.** La clé primaire de `forets_interventions` est le couple (`foret_id`, `intervention_id`). Quelle recherche donne un `SCAN` ?

- [ ] a) `WHERE foret_id = 3`
- [ ] b) `WHERE foret_id = 3 AND intervention_id = 14`
- [ ] c) `WHERE intervention_id = 14`
- [ ] d) Aucune des trois
:::

::: question
**11.** La colonne `nom` de `essences` porte `UNIQUE`, donc un index. Que donne `EXPLAIN QUERY PLAN` pour `WHERE nom LIKE '%pin%'` ?

- [ ] a) `SEARCH` avec l'index
- [ ] b) `SCAN`, un parcours complet
- [ ] c) Une erreur
- [ ] d) Un nouvel index créé automatiquement
:::

::: question
**12.** Sans aucun `CREATE INDEX`, laquelle de ces colonnes est déjà indexée ?

- [ ] a) `interventions.agent_id`
- [ ] b) `arbres.essence_id`
- [ ] c) `forets.zone_id`
- [ ] d) `agents.email`
:::

::: question
**13.** Combien d'erreurs de syntaxe contient ce document JSON ?

```json
{
  etat: 'malade',
  "circonference_cm": 280,
}
```

- [ ] a) 1
- [ ] b) 3
- [ ] c) 2
- [ ] d) 4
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

- [ ] a) 12 et 30
- [ ] b) 12, 9 et 30
- [ ] c) 30 seulement
- [ ] d) Aucune ligne
:::

::: question
**15.** Que renvoie `WHERE observations ->> '$.eta' = 'malade'`, où le nom de la clé est mal orthographié ?

- [ ] a) Aucune ligne, et aucune erreur
- [ ] b) Une erreur de syntaxe
- [ ] c) Tous les arbres
- [ ] d) Les arbres malades : SQLite corrige la clé
:::

