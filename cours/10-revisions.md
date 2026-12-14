---
theme: pixel
number: "10"
title: "Révisions"
subtitle: "Modélisation de Données"
author: "Noemi Romano"
email: "noemi.romano@heig-vd.ch"
github: "https://github.com/romanoe/comem-modeldon"
breadcrumb: "Modélisation de Données"
logos:
  - src: /images/logo-heig-vd.svg
    height: 60px
  - src: /images/logo-hes-so.png
    height: 79px

download: true
mdc: true
layout: cover
---

---
layout: default
---

# Cours précédent

- **Trois formes** : structurée, semi-structurée, non structurée
- Formats d'échange : **CSV, JSON, XML, YAML**
- `.import --csv` : **importer**, puis vérifier avec `typeof`
- **Imbrication ou référence** : éviter la copie
- `->>`, `json_object`, `json_group_array` : **lire et produire**

<br>

<Card title="Aujourd'hui" color="#e92528">
<template #icon><pixelarticons-notes /></template>
Révision des cours 05 à 09 en questions : lire, corriger, choisir. Puis quatre requêtes sur le musée.
</Card>

---
layout: grid
cols: 4fr 1fr 4fr 1fr 4fr
align: stretch
content: center
---

# Où on en est

<Card title="Semi-structuré" footer="cours 09 · fait">
<template #icon><pixelarticons-braces /></template>
Échanger des données en CSV, JSON, XML ou YAML.
</Card>
<pixelarticons-arrow-right class="text-3xl self-center" />
<Card title="Révisions" color="#e92528" footer="cours 10 · ce cours">
<template #icon><pixelarticons-notes /></template>
Réviser les cours 05 à 09 en questions.
</Card>
<pixelarticons-arrow-right class="text-3xl self-center" />
<Card title="Examen final" footer="28 janvier">
<template #icon><pixelarticons-check /></template>
Sur papier, du cours 05 au 09.
</Card>

---
layout: grid
cols: 4fr 1fr 4fr 1fr 4fr 1fr 4fr
align: stretch
content: center
---

# Vue d'ensemble

<Card title="Conceptuel" footer="cours 02">
<template #icon><pixelarticons-lightbulb /></template>
Entités, attributs, relations et cardinalités.
</Card>
<pixelarticons-arrow-right class="text-3xl self-center" />
<Card title="Logique" footer="cours 03">
<template #icon><pixelarticons-layout /></template>
Tables, clés étrangères et normalisation.
</Card>
<pixelarticons-arrow-right class="text-3xl self-center" />
<Card title="Physique" footer="cours 04">
<template #icon><pixelarticons-database /></template>
<code>CREATE TABLE</code>, types et contraintes.
</Card>
<pixelarticons-arrow-right class="text-3xl self-center" />
<Card title="Interroger" footer="cours 05">
<template #icon><pixelarticons-search /></template>
Lire, filtrer, trier et modifier les lignes.
</Card>
<Card title="Connecter" footer="cours 06">
<template #icon><pixelarticons-git-merge /></template>
Jointures, sous-requêtes et CTE.
</Card>
<pixelarticons-arrow-right class="text-3xl self-center" />
<Card title="Analyser" footer="cours 07">
<template #icon><pixelarticons-chart /></template>
Compter, additionner et regrouper les lignes.
</Card>
<pixelarticons-arrow-right class="text-3xl self-center" />
<Card title="Optimiser" footer="cours 08">
<template #icon><pixelarticons-zap /></template>
Index, plan d'exécution et dénormalisation.
</Card>
<pixelarticons-arrow-right class="text-3xl self-center" />
<Card title="Semi-structuré" footer="cours 09">
<template #icon><pixelarticons-braces /></template>
Échanger des données en CSV, JSON, XML ou YAML.
</Card>

---
layout: two-cols
---

::title::
# Base de la bibliothèque

::left::

- Questions sur la **bibliothèque**, TP sur le **musée**
- Tables : `livres`, `auteurs`, `lecteurs`, `emprunts`
- Aussi : `rayons`, `genres`, `livres_genres`
- **Pas d'ordinateur** pour répondre
- Réponses sur **papier**, comme à l'examen

::right::

<Figure
  class="framed"
  src="/images/03/mld-complet.svg"
  alt="Modèle logique de la bibliothèque"
/>

---
layout: section
---

# Prédiction

---
layout: two-cols
class: compact
---

::title::
# Prédiction 1 : *lecteurs*

::left::

### Données

`lecteurs`

| id | nom | telephone |
|---|---|---|
| 1 | Bovet | 079 111 22 33 |
| 2 | Rochat | NULL |
| 3 | Favre | 078 222 33 44 |
| 5 | Perret | NULL |

### Question

Combien de lignes, lesquelles ?

::right::

```sql
SELECT nom
FROM lecteurs
WHERE telephone <> '079 111 22 33';
```

<v-click>

`résultat`

| nom |
|---|
| Favre |

- **Une seule ligne**
- `NULL` : comparaison **jamais vraie**
- Rochat et Perret : **écarté·e·s**

</v-click>

---
layout: two-cols
class: compact
---

::title::
# Prédiction 2 : *lecteurs* et *emprunts*

::left::

### Données

`lecteurs`

| id | nom |
|---|---|
| 1 | Bovet |
| 8 | Monnier |
| 10 | Golay |

`emprunts`

| livre_id | lecteur_id |
|---|---|
| 1 | 1 |
| 6 | 1 |
| 6 | 8 |
| 18 | 1 |

::right::

```sql
SELECT l.nom, e.livre_id
FROM lecteurs AS l
LEFT JOIN emprunts AS e
  ON e.lecteur_id = l.id;
```

<v-click>

`résultat`

| nom | livre_id |
|---|---|
| Bovet | 1 |
| Bovet | 6 |
| Bovet | 18 |
| Monnier | 6 |
| Golay | NULL |

- **Cinq lignes**, Golay avec `NULL`

</v-click>

---
layout: two-cols
class: compact
---

::title::
# Prédiction 3 : *livres*

::left::

### Données

`livres`

| titre | auteur_id | rayon_id |
|---|---|---|
| L'Assommoir | 5 | 2 |
| Au Bonheur des Dames | 5 | 2 |
| Germinal | 5 | NULL |
| L'Étranger | 8 | 2 |
| La Peste | 8 | NULL |
| Les Années | 10 | NULL |

### Question

Les trois nombres ?

::right::

```sql
SELECT COUNT(*),
       COUNT(rayon_id),
       COUNT(DISTINCT auteur_id)
FROM livres;
```

<v-click>

`résultat`

| COUNT(*) | COUNT(rayon_id) | COUNT(DISTINCT auteur_id) |
|---|---|---|
| 6 | 3 | 3 |

- `COUNT(*)` : **toutes les lignes**
- `COUNT(colonne)` : **ignore** les `NULL`
- `DISTINCT` : **valeurs différentes**

</v-click>

---
layout: two-cols
class: compact
---

::title::
# Prédiction 4 : *emprunts*

::left::

### Données

`emprunts`

| livre_id | lecteur_id | rendu |
|---|---|---|
| 1 | 1 | 1 |
| 6 | 1 | 1 |
| 18 | 1 | 0 |
| 15 | 3 | 1 |
| 14 | 3 | 0 |
| 2 | 4 | 0 |
| 18 | 4 | 1 |

### Question

Quel résultat ?

::right::

```sql
SELECT lecteur_id, COUNT(*) AS nb
FROM emprunts
WHERE rendu = 1
GROUP BY lecteur_id
HAVING COUNT(*) >= 2;
```

<v-click>

`résultat`

| lecteur_id | nb |
|---|---|
| 1 | 2 |

- `WHERE` : **avant** le regroupement
- `HAVING` : **après** le regroupement
- Lecteur·rice·s 3 et 4 : **un seul rendu**

</v-click>

---
layout: two-cols
class: compact
---

::title::
# Prédiction 5 : *livres*

::left::

### Données

`livres`

| titre | nb_pages |
|---|---|
| La Mare au diable | 160 |
| Madame Bovary | 470 |
| Vingt mille lieues sous les mers | 600 |
| Derborence | 190 |

### Question

Combien de lignes, lesquelles ?

::right::

```sql
SELECT titre
FROM livres
WHERE nb_pages > (SELECT AVG(nb_pages)
                  FROM livres);
```

<v-click>

`résultat`

| titre |
|---|
| Madame Bovary |
| Vingt mille lieues sous les mers |

- Sous-requête : **une valeur**, 355
- **Calculée d'abord**, comparée ensuite

</v-click>

---
layout: section
---

# Correction

---
layout: two-cols
---

::title::
# Correction 1 : *emprunts*

::left::

### Besoins

> « Chaque emprunt avec le nom de la personne. »

### Question

Quelle erreur, quelle correction ?

::right::

```sql
SELECT l.nom, e.date_emprunt
FROM emprunts AS e
INNER JOIN lecteurs AS l;
```

<v-click>

```sql {4,5}
SELECT l.nom, e.date_emprunt
FROM emprunts AS e
INNER JOIN lecteurs AS l
  -- ON : chaque emprunt avec sa personne
  ON e.lecteur_id = l.id;
```

</v-click>

---
layout: two-cols
---

::title::
# Correction 2 : *lecteurs*

::left::

### Besoins

> « Les personnes sans numéro de téléphone, pour les rappeler par courriel. »

### Question

Quelle erreur, quelle correction ?

::right::

```sql
SELECT nom, prenom
FROM lecteurs
WHERE telephone = NULL;
```

<v-click>

```sql {3,4}
SELECT nom, prenom
FROM lecteurs
-- NULL ne se compare pas : IS NULL
WHERE telephone IS NULL;
```

</v-click>

---
layout: two-cols
---

::title::
# Correction 3 : *genres*

::left::

### Besoins

> « Les genres qui regroupent au moins trois livres. »

### Question

Quelle erreur, quelle correction ?

::right::

```sql
SELECT g.nom, COUNT(*) AS nb
FROM genres AS g
INNER JOIN livres_genres AS lg
  ON lg.genre_id = g.id
WHERE COUNT(*) >= 3
GROUP BY g.id, g.nom;
```

<v-click>

```sql {6,7}
SELECT g.nom, COUNT(*) AS nb
FROM genres AS g
INNER JOIN livres_genres AS lg
  ON lg.genre_id = g.id
GROUP BY g.id, g.nom
-- Condition sur un agrégat : HAVING
HAVING COUNT(*) >= 3;
```

</v-click>

---
layout: two-cols
---

::title::
# Correction 4 : *lecteurs*

::left::

### Besoins

> « Le nombre d'emprunts de chaque personne, zéro compris. »

### Question

Quelle erreur, quelle correction ?

::right::

```sql
SELECT l.nom, COUNT(*) AS nb
FROM lecteurs AS l
LEFT JOIN emprunts AS e
  ON e.lecteur_id = l.id
GROUP BY l.id, l.nom;
```

<v-click>

```sql {1,2}
-- COUNT(colonne) ignore la ligne de NULL
SELECT l.nom, COUNT(e.livre_id) AS nb
FROM lecteurs AS l
LEFT JOIN emprunts AS e
  ON e.lecteur_id = l.id
GROUP BY l.id, l.nom;
```

</v-click>

---
layout: two-cols
---

::title::
# Correction 5 : *livres*

::left::

### Besoins

> « Les livres parus avant 1850, du plus ancien au plus récent. »

### Question

Quelle erreur, quelle correction ?

::right::

```sql
SELECT titre, annee
FROM livres
ORDER BY annee
WHERE annee < 1850;
```

<v-click>

```sql {3,4}
SELECT titre, annee
FROM livres
-- WHERE avant ORDER BY
WHERE annee < 1850
ORDER BY annee;
```

</v-click>

---
layout: two-cols
---

::title::
# Correction 6 : *emprunts*

::left::

### Besoins

> « Léa Bovet vient de rendre L'Étranger. »

### Question

Quelle erreur, quelle correction ?

::right::

```sql
UPDATE emprunts
SET rendu = 1;
```

<v-click>

```sql {3-5}
UPDATE emprunts
SET rendu = 1
-- WHERE : un seul emprunt modifié
WHERE livre_id = 18
  AND lecteur_id = 1;
```

</v-click>

---
layout: two-cols
---

::title::
# Correction 7 : fiche JSON

::left::

### Besoins

> « L'application mobile refuse cette fiche. »

### Question

Combien d'erreurs, lesquelles ?

::right::

```json
{
  titre: 'La Peste',
  "annee": 1947,
  "genres": ["roman",],
}
```

<v-click>

```json {2,4}
{
  "titre": "La Peste",
  "annee": 1947,
  "genres": ["roman"]
}
```

</v-click>

---
layout: section
---

# Choix

---
layout: two-cols
class: reponse-b
---

::title::
# Choix 1 : *auteurs*

::left::

### Besoins

> « Tous les auteur·rice·s, même sans livre au catalogue. »

### Question

Quelle jointure ?

::right::

| Option | Proposition |
|---|---|
| A | `auteurs INNER JOIN livres` |
| B | `auteurs LEFT JOIN livres` |
| C | `livres LEFT JOIN auteurs` |
| D | `auteurs, livres` sans `ON` |

<v-click>

- Table **à garder entière** : à gauche

</v-click>

---
layout: two-cols
class: reponse-b
---

::title::
# Choix 2 : *livres*

::left::

### Besoins

> « Les auteur·rice·s qui ont plus de deux livres. »

### Question

Quelle clause porte la condition ?

::right::

| Option | Proposition |
|---|---|
| A | `WHERE` |
| B | `HAVING` |
| C | `ORDER BY` |
| D | `DISTINCT` |

<v-click>

- Condition sur un **agrégat** : `HAVING`

</v-click>

---
layout: two-cols
class: reponse-c
---

::title::
# Choix 3 : indicateur

::left::

### Besoins

> « Chaque matin, l'écran d'accueil affiche le nombre d'emprunts par personne. »

### Question

Quel outil ?

::right::

| Option | Proposition |
|---|---|
| A | `CREATE TABLE ... AS SELECT` |
| B | Une CTE, `WITH` |
| C | `CREATE VIEW` |
| D | Une sous-requête |

<v-click>

- Vue : **enregistrée**, toujours à jour
- Table : **copie figée**

</v-click>

---
layout: two-cols
class: reponse-c
---

::title::
# Choix 4 : index composite

::left::

### Besoins

> « La clé de emprunts est (livre_id, lecteur_id). »

### Question

Quelle recherche donne un `SCAN` ?

::right::

| Option | Proposition |
|---|---|
| A | `WHERE livre_id = 18` |
| B | `WHERE livre_id = 18 AND lecteur_id = 1` |
| C | `WHERE lecteur_id = 1` |
| D | Aucune des trois |

<v-click>

- Index trié par la **première colonne**

</v-click>

---
layout: two-cols
class: reponse-d
---

::title::
# Choix 5 : index

::left::

### Besoins

> « Les jointures entre livres et auteurs sont lentes. »

### Question

Quel index créer ?

::right::

| Option | Proposition |
|---|---|
| A | `livres (id)` |
| B | `lecteurs (email)` |
| C | `emprunts (rendu)` |
| D | `livres (auteur_id)` |

<v-click>

- Clé étrangère : **index à poser** soi-même
- `rendu` : **deux valeurs**, index inutile

</v-click>

---
layout: two-cols
class: reponse-b
---

::title::
# Choix 6 : plan d'exécution

::left::

### Besoins

> « Un index existe sur titre. On cherche les titres qui contiennent Terre (... LIKE '%Terre%'). »

### Question

Que donne `EXPLAIN QUERY PLAN` ?

::right::

| Option | Proposition |
|---|---|
| A | `SEARCH` avec l'index |
| B | `SCAN` de la table |
| C | Une erreur |
| D | Un index créé automatiquement |

<v-click>

- `LIKE '%Terre%'` : **début inconnu**
- Index trié par le **début du texte**

</v-click>

---
layout: two-cols
class: reponse-b
---

::title::
# Choix 7 : dénormalisation

::left::

### Besoins

> « Afficher le nombre d'emprunts de chaque livre devient lent. »

### Question

Quand dénormaliser ?

::right::

| Option | Proposition |
|---|---|
| A | Dès la création du modèle |
| B | Après une mesure de lenteur en lecture |
| C | Pour écrire moins de jointures |
| D | Sur une table surtout écrite |

<v-click>

- **Mesure d'abord**, compromis ensuite
- Copie à **maintenir** à chaque écriture

</v-click>

---
layout: two-cols
class: reponse-d
---

::title::
# Choix 8 : format

::left::

### Besoins

> « Les réglages des prêts sont édités à la main, avec des commentaires. »

### Question

Quel format ?

::right::

| Option | Proposition |
|---|---|
| A | CSV |
| B | JSON |
| C | XML |
| D | YAML |

<v-click>

- **Lisible**, indentation et commentaires `#`
- JSON : **aucun commentaire**

</v-click>

---
layout: two-cols
class: reponse-b
---

::title::
# Choix 9 : colonne JSON

::left::

### Besoins

> « Chaque recherche du catalogue filtre sur le format : papier, audio, numérique. »

### Question

Où ranger le format ?

::right::

| Option | Proposition |
|---|---|
| A | Clé `format` d'une colonne JSON |
| B | Une vraie colonne `format` |
| C | Un fichier YAML à part |
| D | Dans le titre du livre |

<v-click>

- Champ **souvent filtré** : une vraie colonne
- Colonne JSON : **parcours complet**

</v-click>

---
layout: default
class: compact
---

# À retenir

| Piège | Symptôme | Correction |
|---|---|---|
| Oubli de `ON` | Toutes les combinaisons | `ON` sur la clé étrangère |
| `= NULL` | Résultat vide | `IS NULL` |
| Agrégat dans `WHERE` | Erreur | `HAVING` |
| `COUNT(*)` et `LEFT JOIN` | 1 au lieu de 0 | `COUNT(colonne)` |
| `UPDATE` sans `WHERE` | Toutes les lignes modifiées | `SELECT` d'abord, même `WHERE` |
| `LIKE '%...'` | `SCAN` malgré l'index | Valeur exacte |
| JSON invalide | Fiche refusée | Guillemets doubles, virgules entre valeurs |

---
layout: two-cols
---

::title::
# Examen final

::left::

- **50 %** de la note
- **28 janvier**
- Format **papier**
- **Questions ouvertes et QCM**

::right::

### Matière

- **SQL** : cours 05 à 07
- **Optimisation** : cours 08
- **Semi-structuré** : cours 09

---
layout: section
---

# Travaux pratiques

---
layout: two-cols
routeAlias: tp
---

::title::
# TP · Semaine 10

::left::

1. En groupes, **ordinateurs fermés**

2. Quatre requêtes sur le musée, **à la main**

3. **20 minutes** d'écriture

4. Vérification dans `sqlite3`, sur `musee.db`

5. Comparaison avec le **corrigé**

::right::

### Questions

1. Nombre de billets par exposition, expositions sans billet comprises

2. Recette par exposition, de la plus forte à la plus faible

3. Œuvres jamais exposées

4. Index qui accélère la question 1

---
layout: two-cols
routeAlias: corrige-semaine-10
class: compact
---

::title::
# Corrigé 1 : *billets*

::left::

### Besoins

> « Le nombre de billets vendus par exposition, même celles qui n'en ont encore aucun. »

<v-click at="2">

- `LEFT JOIN` : **expositions sans billet** gardées
- `COUNT(b.id)` : **0**, pas 1

</v-click>

::right::

<v-click>

```sql
SELECT x.titre, COUNT(b.id) AS nb_billets
FROM expositions AS x
LEFT JOIN billets AS b
  ON b.exposition_id = x.id
GROUP BY x.id, x.titre;
```

</v-click>

<v-click>

`résultat`

| titre | nb_billets |
|---|---|
| Collection permanente | 4 |
| Lumières impressionnistes | 7 |
| Femmes artistes | 6 |
| Regards suisses | 1 |
| L'art dans la rue | 0 |

</v-click>

---
layout: two-cols
class: compact
---

::title::
# Corrigé 2 : recette

::left::

### Besoins

> « La recette de chaque exposition, de la plus forte à la plus faible. »

<v-click at="2">

- **Deux jointures** : tarif et exposition
- Billet sans tarif : **écarté** par `INNER JOIN`
- L'art dans la rue : **aucun billet**

</v-click>

::right::

<v-click>

```sql
SELECT x.titre, SUM(t.prix) AS recette
FROM billets AS b
INNER JOIN type_tarif AS t
  ON b.type_tarif_id = t.id
INNER JOIN expositions AS x
  ON b.exposition_id = x.id
GROUP BY x.id, x.titre
ORDER BY recette DESC;
```

</v-click>

<v-click>

`résultat`

| titre | recette |
|---|---|
| Lumières impressionnistes | 78.0 |
| Femmes artistes | 64.0 |
| Collection permanente | 42.0 |
| Regards suisses | 18.0 |

</v-click>

---
layout: two-cols
class: compact
---

::title::
# Corrigé 3 : *oeuvres*

::left::

### Besoins

> « Les œuvres qui n'ont jamais été montrées dans une exposition. »

<v-click at="2">

- `NOT IN` : **absent·e·s** de la table de liaison
- Variante : `LEFT JOIN` puis `IS NULL`

</v-click>

::right::

<v-click>

```sql
SELECT titre
FROM oeuvres
WHERE id NOT IN (SELECT oeuvre_id
                 FROM expositions_oeuvres);
```

</v-click>

<v-click>

`résultat`

| titre |
|---|
| Les Tournesols |
| L'Âge mûr |
| Ad Parnassum |

</v-click>

---
layout: two-cols
class: compact
---

::title::
# Corrigé 4 : index

::left::

### Besoins

> « La liste des billets par exposition s'affiche à chaque ouverture de la caisse. »

<v-click at="2">

- `exposition_id` : **clé étrangère** jointe
- `REFERENCES` : **aucun index** créé
- Plan : `SEARCH` **avec l'index**

</v-click>

::right::

<v-click>

```sql
CREATE INDEX idx_billets_exposition
ON billets (exposition_id);

EXPLAIN QUERY PLAN
SELECT x.titre, COUNT(b.id)
FROM expositions AS x
LEFT JOIN billets AS b
  ON b.exposition_id = x.id
GROUP BY x.id, x.titre;
-- SEARCH b USING COVERING INDEX
--   idx_billets_exposition
```

</v-click>
