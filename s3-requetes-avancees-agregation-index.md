---
marp: true
theme: r510
paginate: true
lang: fr
title: "Séance 3 : requêtes avancées, agrégation, index"
description: "R5.Real.10, point cours de la séance 3 (TP2, parties 1 à 6)"
---


<!-- _class: lead -->
<!-- _paginate: false -->

<style scoped>
section {
  background-image: url('assets/logo.png');
  background-repeat: no-repeat;
  background-position: bottom 40px center;
  background-size: 340px;
}
h1 { font-size: 1.9em; }
</style>

<div class="couv">
<div>

# Requêtes avancées, agrégation, index

**R5.Real.10 - Nouveaux paradigmes de base de données**

Séance 3 · TP2 · semaine du 30 novembre 2026

<p class="question">Le tableau de bord d'une cinémathèque : quelles questions lui poser, comment y répondre vite, comment le servir ?</p>

</div>
<img src="assets/illustrations/s3-couverture.jpg" alt="Illustration : devant un grand tableau mural couvert de petits tableaux épinglés, un jeune clerc tend une réponse roulée à la greffière en chef, pendant qu'un autre, sur une échelle, épingle un nouveau tableau.">
</div>

<!--
(20 s)

Question directrice de la séance, posée ici, reprise en sous-titre de chaque intercalaire et conclue dans les deux « À retenir ». Ses trois morceaux suivent le TP : quelles questions (parties 1 à 3), y répondre vite (partie 4), le servir (partie 6, en Java). La partie 5 (« où ? ») ajoute une question de plus au tableau de bord.

Le point cours se fait en deux temps (somme des durées notées en tête de chaque diapo) :
- premier temps, en début de séance, 43 min 15 en tout : ouverture (diapos 1 et 2), rattrapage du pipeline de la séance 2 (diapos 3 à 19, 15 min 40), puis le tableau de bord : intercalaire, films, grille, parties 1 à 4 et « À retenir » (diapos 20 à 48, 24 min 10), enfin les restaurants du TP et les deux diapos « À vous » (diapos 49 à 51, 2 min 5) ;
- second temps, quand la majorité du groupe attaque la partie 5 : diapos 52 à 62 (géospatial, Java et Javalin, « À retenir », « Des questions ? ») en 7 min 50. Les diapos Java servent aussi de référence pour la partie 6, faite en autonomie.

Si le temps manque : les diapos 16 (variante B, une moyenne par capteur), 49 (les restaurants, décrits dans l'énoncé) et 45 (le schéma de l'index composé, que la règle ESR reprend) se lisent vite.

Le rattrapage est le second temps de la séance 2, qui n'a pas pu être fait : ses diapos sont celles du support S2 (diapos 25 à 41), reprises telles quelles sur les capteurs, avec leurs renvois aux exercices 60 à 67 du TP1. Il installe la lecture qui sert ensuite toute la séance : avant chaque étape, combien de documents entrent, combien sortent, de quelle forme.

Le fil du premier temps est la grille de la diapo 22 : onze questions du tableau de bord, chacune résolue par une étape nouvelle. Chaque diapo des parties 1 à 4 porte une étiquette « 🎯 Question N », avec le nombre de documents qui entrent et qui sortent ; « À retenir » (diapo 48) est la grille remplie.

Les prédictions (diapo question, puis diapo réponse) : diapos 7-8 au rattrapage, 26-27, 30-31, 43-44, puis 54-55 et 59-60 au second temps.

L'annexe, après les Crédits, n'est pas projetée : champs et documents, rangs ($denseRank), fenêtre en image, index et lecture d'un plan, comptage par $cond, règles secondaires de $bucket, lecture d'un $facet, erreurs du géospatial, pilote Java, paramètres et statuts d'une route, types BSON. $merge (bonus 4 du TP2) et $jsonSchema (TP3) sont enseignés au point cours S4 : ils ne sont plus dans ce support.

Les exemples portent sur les capteurs de la séance 2 (rattrapage, base demo) puis sur les films de l'énoncé (collections films et realisateurs, base tp2), jamais sur les exercices ; seules la diapo des données et celle d'explain() montrent les restaurants, comme l'énoncé. Tout a été exécuté sur MongoDB 9.0.4 et les résultats affichés sont ceux obtenus. Le script des capteurs est dans les notes de la diapo 4, celui des films dans les notes de la diapo 21.
-->

---

<!-- header: Séance 3 · objectifs -->

<!-- _class: aere -->

## Un tableau de bord pour une cinémathèque

<div class="bandeau" style="font-size: 0.9em;">

❔ Quelles **questions** lui poser, comment y répondre **vite**, comment le **servir** ?

</div>

<div class="g2" style="margin-top: 0.9rem; font-size: 0.84em; align-items: stretch;">
<div class="carte vert">
<b class="t">🎯 À la fin de la séance, vous saurez</b>

1. **construire** un pipeline (partie 7 du TP1), puis **filtrer**, **calculer** et **joindre** (parties 1 à 3) ;
2. **mesurer** une requête et choisir son index (partie 4) ;
3. **localiser** : des lieux dans une zone, la zone d'un lieu (partie 5) ;
4. **servir** le tableau de bord en Java (partie 6).

</div>
<div class="carte">
<b class="t">Déjà vu au TP1 (séances 1 et 2)</b>

- `find` : filtre, projection, tri ;
- `$elemMatch` : deux conditions, **un même** élément ;
- embarquer ou référencer ;
- les films : Chihiro, les Glaneurs, La Haine, Amélie.

</div>
</div>

<!--
(1 min)

Lire la question directrice : elle donne l'ordre de la séance. Le tableau de bord n'est pas un exercice : c'est le fil des exemples (les films d'une cinémathèque) ; le TP fait la même chose sur les restaurants de New York.

Le pipeline d'agrégation (partie 7 du TP1) n'a pas pu être présenté en séance 2 : on commence par lui (objectif 1), tel qu'il était prévu, sur les capteurs. Le reste de la séance ajoute des étapes à ce pipeline, et chacune se lit de la même façon : combien de documents entrent, combien sortent, de quelle forme.

Les objectifs 1 à 4 reprennent les « Objectif » des parties de l'énoncé, regroupés en quatre verbes : construire puis filtrer, calculer et joindre ; mesurer ; localiser ; servir. $elemMatch revient tel quel à l'exercice 1 : sur les films, { "notes.source": "public", "notes.note": 5 } en trouve 2, $elemMatch 0 (énoncé, partie 1).
-->

---

<!-- header: Le pipeline -->

<!-- _class: lead -->
<!-- _header: "" -->

# ⚙️ Premiers pipelines d'agrégation

<div class="vignette"><img src="assets/illustrations/s2-pipelines.jpg" alt="Illustration : sur une longue table, des feuillets passent d'un clerc à l'autre : le premier les tamise, le deuxième les range en piles, le troisième compte au boulier et écrit le résultat."></div>

<style scoped>
.g2 { margin-top: 1.6rem; font-size: 0.8em; align-items: stretch; }
.g2 p { margin: 0.4em 0; }
.box { margin-top: 1.4rem; }
</style>

Comment calculer une **moyenne** sur des mesures rangées dans un tableau ?


<div class="box" style="font-size: 0.85em;">

**Le second temps de la séance 2**, repris ici : `find` rend les documents tels qu'ils sont rangés ; un **pipeline** les fait passer par des étapes, pour calculer.

</div>

<div class="g2">
<div class="carte">
<b class="t">Déjà vu</b>
<p><code>find</code> · notation pointée · <code>&#36;elemMatch</code> · tableaux de documents</p>
</div>
<div class="carte vert">
<b class="t">Nouveau</b>
<p>les étapes <code>&#36;match</code> · <code>&#36;group</code> · <code>&#36;unwind</code> · <code>&#36;project</code> · <code>&#36;sort</code> · <code>&#36;limit</code><br>les accumulateurs <code>&#36;sum</code>, <code>&#36;avg</code>, <code>&#36;first</code> · <code>&#36;round</code></p>
</div>
</div>

<!--
(20 s)

Le second temps de la séance 2, qui n'a pas pu être fait : diapos 3 à 19, 15 min 40, reprises du support S2 (diapos 25 à 41). C'est la partie 7 de l'énoncé du TP1 (ex. 60 à 67), à rendre au plus tard le dimanche 6 décembre ; c'est aussi le socle de toute la séance 3.

Le fil : une seule question (la température moyenne de chaque pièce, triée), à laquelle le pipeline répond une étape à la fois (diapos 5 à 14). Chaque diapo de cette ligne porte une étiquette « Étape N » (« Premier essai » pour le $group sans $unwind, « Le pipeline complet » pour la dernière) avec le nombre de documents qui entrent et qui sortent : 5 → 4 → 9 → 3 → 3 → 3. Viennent ensuite trois variantes de la question, sur les mêmes capteurs (diapos 15 à 17) : filtrer les groupes, une moyenne par capteur, les deux mesures les plus chaudes. La suite de la séance garde ce compte « N → M documents » sur chaque nouvelle étape.
-->

---

<!-- _class: aere -->

## Cinq capteurs, une journée, une question

<div>

```js
{ _id: "C1", piece: "Salon",   etage: 0, type: "temperature",
  mesures: [ { h: 8, v: 19.5 }, { h: 12, v: 21 }, { h: 18, v: 22.5 } ] }
{ _id: "C2", piece: "Salon",   etage: 0, type: "humidite",    mesures: [ … ] }
{ _id: "C3", piece: "Cuisine", etage: 0, type: "temperature",
  mesures: [ { h: 8, v: 18 }, { h: 12, v: 23 } ] }
{ _id: "C4", piece: "Salon",   etage: 0, type: "temperature", mesures: [ { h: 8, v: 20 } ] }
{ _id: "C5", piece: "Chambre", etage: 1, type: "temperature",
  mesures: [ { h: 8, v: 17 }, { h: 12, v: 17.5 }, { h: 18, v: 18 } ] }
```

</div>

<div class="cols" style="align-items: stretch; margin-top: 1rem; font-size: 1.1em;">
<div>

- Séance 1 : la **dernière** mesure ; ici, **une journée**, embarquée.
- → TP3 : un document par capteur **et par jour** (Bucket).

</div>
<div class="box">

❓ Quelle est la **température moyenne de chaque pièce**, de la plus chaude à la plus froide ?

</div>
</div>

<!--
(1 min)

Les capteurs de la séance 1 (upsert), avec un étage, et une journée de mesures au lieu de la seule dernière (champ derniere). Le capteur du garage, créé par l'upsert de la séance 1, n'est pas repris. C2 mesure l'humidité (ses deux mesures, 55 et 48, sont abrégées à l'écran : le script ci-dessous les donne) ; le Salon a deux capteurs de température (C1 et C4).

Une journée de mesures par capteur : le nombre de mesures par document est borné, d'où l'embarquement (ligne 1 du tableau des critères ; « toutes les mesures d'un capteur », sans limite, se référenceraient). Pour garder plusieurs jours, on ferait un document par capteur et par jour, avec la date dans le document (et dans l'_id, par exemple "C1-2026-11-23") : c'est le pattern Bucket du TP3. Ici, une seule journée, d'où l'_id du capteur.

Lire la question avant le code : c'est elle qui dictera les étapes.

Pour rejouer (essais.mongodb.js) :

use('demo');
db.capteurs.deleteMany({});
db.capteurs.insertMany([
  { _id: "C1", piece: "Salon", etage: 0, type: "temperature",
    mesures: [ { h: 8, v: 19.5 }, { h: 12, v: 21 }, { h: 18, v: 22.5 } ] },
  { _id: "C2", piece: "Salon", etage: 0, type: "humidite",
    mesures: [ { h: 8, v: 55 }, { h: 18, v: 48 } ] },
  { _id: "C3", piece: "Cuisine", etage: 0, type: "temperature",
    mesures: [ { h: 8, v: 18 }, { h: 12, v: 23 } ] },
  { _id: "C4", piece: "Salon", etage: 0, type: "temperature",
    mesures: [ { h: 8, v: 20 } ] },
  { _id: "C5", piece: "Chambre", etage: 1, type: "temperature",
    mesures: [ { h: 8, v: 17 }, { h: 12, v: 17.5 }, { h: 18, v: 18 } ] }
]);

Montrer la démarche en direct : on écrit l'étape 1, on sélectionne, Ctrl+Alt+S, on regarde ; on ajoute l'étape suivante, on réexécute, on regarde. Tous les résultats des diapos suivantes ont été obtenus ainsi sur MongoDB 9.0.4.
-->

---

<!-- _class: aere -->

<p class="etiquette">⚙️ Étape 1 · filtrer · 5 → 4 documents</p>

## Un pipeline enchaîne des étapes

<style scoped>
pre { font-size: 0.82em; }
</style>

<img src="assets/schemas/s2-pipeline-principe.svg" alt="Dans le serveur MongoDB, les documents d'une collection traversent des étapes successives. L'étape 1, $match, filtre : il en reste moins. Les étapes suivantes restent à trouver, marquées d'un point d'interrogation, jusqu'au résultat. Chaque étape reçoit les documents de la précédente et en produit de nouveaux." style="display:block; width:100%; margin:0.2em auto 0;">

<div class="cols-62" style="align-items: center;">
<div>

```js
db.capteurs.aggregate([                // un TABLEAU d'étapes
  { $match: { type: "temperature" } }  // étape 1 : filtrer
])
// 4 documents : C1, C3, C4, C5
```

</div>
<div>

Chaque étape lit les documents produits par la précédente, comme `grep | sort | head`. `$match` filtre comme `find`.

</div>
</div>

<!--
(1 min)

Le besoin : find({ type: "temperature" }) rend bien les 4 capteurs utiles, mais pas une moyenne par pièce. Il faudrait rapatrier toutes les mesures dans l'application et calculer en JavaScript. Le pipeline fait ce calcul dans le serveur, et seul le résultat revient.

Le parallèle avec le shell : chaque commande lit la sortie de la précédente ; une étape d'agrégation lit les documents produits par l'étape d'avant. Le schéma ne nomme que la première étape : les suivantes, marquées d'un point d'interrogation, se construisent dans les diapos qui suivent, à partir de ce qui échoue.

$match prend un filtre écrit comme celui de find, avec les mêmes opérateurs ($gt, $in…). Il se place le plus tôt possible : les étapes suivantes traitent moins de documents, et un $match en tête peut utiliser un index (TP2). C'est le WHERE du SQL.

mongosh accepte une étape isolée, aggregate({ $match: ... }), mais la documentation et les pilotes, dont le pilote Java du TP2 et du projet, passent toujours un tableau : prendre dès maintenant l'habitude de aggregate([ ... ]).
-->

---

<!-- _class: aere -->

<p class="etiquette">⚙️ Premier essai · regrouper · 4 → 3 documents</p>

## Regrouper par pièce avec `$group`

<div class="cols" style="grid-template-columns: 1fr 1.15fr; align-items: stretch;">
<div>

```js
db.capteurs.aggregate([
  { $match: { type: "temperature" } },
  { $group: {
      _id: "$piece",            // la clé
      nb_capteurs: { $sum: 1 }  // un accumulateur
  } }
])
// [ { _id: 'Chambre', nb_capteurs: 1 },
//   { _id: 'Salon', nb_capteurs: 2 },
//   { _id: 'Cuisine', nb_capteurs: 1 } ]
```

<p class="petit" style="margin: 0.5rem 0 0.2rem;">En SQL :</p>

```sql
SELECT piece, COUNT(*) AS nb_capteurs
FROM capteurs
WHERE type = 'temperature'
GROUP BY piece;
```

</div>
<div class="carte vert" style="font-size: 0.86em; margin-top: 0.3em; margin-bottom: 0.3em;">
<b class="t">Ce que fait <code>&#36;group</code>, en trois temps</b>

1. Il **range** les documents qui entrent selon la valeur de `_id`, ici `"$piece"` : C1 et C4 dans Salon, C3 dans Cuisine, C5 dans Chambre.
2. Pour chaque groupe, il **calcule** les autres champs avec un **accumulateur** : `$sum: 1` ajoute 1 par document.
3. Il **rend un document par groupe**, la clé dans `_id`, dans un ordre quelconque.

</div>
</div>

<!--
(1 min)

Avant la moyenne, le regroupement le plus simple : combien de capteurs de température dans chaque pièce ? Il présente $group sur un calcul qui marche ; le piège de la moyenne vient à la diapo suivante.

Dérouler les trois temps sur les capteurs : le $match a gardé C1, C3, C4 et C5 ; $group les range par valeur de piece (C2, l'humidité, est déjà écarté), compte les documents de chaque groupe, et rend un document par pièce, avec le nom de la pièce dans _id. Résultat obtenu sur MongoDB 9.0.4 ; l'ordre des groupes change d'une exécution à l'autre (Chambre, Salon, Cuisine, puis Cuisine, Salon, Chambre) : on le fixera avec $sort.

Le $ en tête d'une chaîne désigne la valeur d'un champ du document entrant : vu en séance 2 (partie 5), dans la projection de find. Hors de _id, chaque champ de $group est un accumulateur : $sum, $avg, $min, $max, $first. Avec _id: null, un seul groupe pour tous les documents.
-->

---

<!-- _class: aere -->

<p class="etiquette">⚙️ Premier essai · regrouper, suite · 4 → 3 documents</p>

## Moyenne par pièce : que vaut `moyenne` ?

<div class="dense">

```js
db.capteurs.aggregate([
  { $match: { type: "temperature" } },
  { $group: { _id: "$piece",
              moyenne: { $avg: "$mesures.v" } } }  // la moyenne des valeurs
])
```

</div>

<p class="petit" style="margin: 0.4rem 0 0.2rem;">Le groupe Salon reçoit ces <b>2 documents</b> :</p>

<div class="cols" style="grid-template-columns: 1.15fr 1fr; align-items: stretch;">
<div>

```js
{ _id: "C1", piece: "Salon",
  mesures: [ { h: 8, v: 19.5 },
             { h: 12, v: 21 },
             { h: 18, v: 22.5 } ] }
{ _id: "C4", piece: "Salon",
  mesures: [ { h: 8, v: 20 } ] }
```

</div>
<div class="carte" style="font-size: 0.82em; margin: 0.3em 0;">
<b class="t">Ce que reçoit <code>&#36;avg</code></b>

**Une valeur par document** du groupe, celle de `"$mesures.v"`. Que vaut-elle pour C1 ?

</div>
</div>

<div class="box violet" style="margin-top: 0.6rem;">

❓ **À vous de prédire** : que vaut `moyenne` pour le Salon ?

</div>

<!--
(45 s)

Prédiction du rattrapage. Faire lire les deux documents du Salon (C2, l'humidité, a été écarté par le $match) : $avg reçoit une valeur par document du groupe, celle de "$mesures.v", soit deux valeurs pour le Salon, pas quatre. Laisser la salle répondre à la question de la carte, sans la trancher : pour C1, "$mesures.v" est le tableau [19.5, 21, 22.5], pas un nombre.

Réponses fréquentes à la prédiction : 20.75, le GROUP BY du SQL, (19.5 + 21 + 22.5 + 20) / 4 ; ou 20.5, la moyenne de 21 (C1) et de 20 (C4). La réponse, null, est à la diapo suivante : ne pas la donner.
-->

---

<!-- _class: aere -->

<p class="etiquette">⚙️ Premier essai · regrouper, suite · 4 → 3 documents</p>

## Moyenne par pièce : `null`, `$avg` n'a reçu aucun nombre

<div class="cols" style="grid-template-columns: 1fr 1fr; align-items: stretch;">
<div>

```js
// étapes $match, $group :
// [ { _id: 'Chambre', moyenne: null },
//   { _id: 'Salon', moyenne: null },
//   { _id: 'Cuisine', moyenne: null } ]
```

</div>
<div class="warn" style="margin: 0.3em 0;">

**Aucune erreur, un résultat faux** : `$avg` ignore ce qui n'est pas un nombre.

</div>
</div>

<div class="g2" style="margin-top: 0.7rem; align-items: stretch; font-size: 0.86em;">
<div class="carte rouge">
<b class="t">Ce que reçoit <code>&#36;avg</code> pour le Salon</b>

- C1 : `"$mesures.v"` vaut `[19.5, 21, 22.5]`
- C4 : `"$mesures.v"` vaut `[20]`

**2 tableaux**, aucun nombre : `moyenne: null`.

</div>
<div class="carte vert">
<b class="t">Ce qu'il lui faudrait</b>

- `19.5`, `21`, `22.5` pour C1
- `20` pour C4

**4 nombres**, un par mesure : `moyenne: 20.75`.

</div>
</div>

<div class="bandeau" style="margin-top: 0.7rem; font-size: 0.85em;">

Pour que `$avg` reçoive les mesures une à une, il faut **un document par mesure**.

</div>

<!--
(1 min)

Réponse à la prédiction, sortie réelle sur MongoDB 9.0.4 : trois groupes, mais moyenne: null. Le tableau dit pourquoi : "$mesures.v" désigne, pour chaque document, le tableau des valeurs v de ses mesures (vérifié par un $project sur 9.0.4 : C1 [19.5, 21, 22.5], C4 [20]). Dans $group, $avg calcule sur les valeurs qu'il reçoit, une par document du groupe, et ignore celles qui ne sont pas des nombres. Aucun nombre : null.

Pas d'erreur, un résultat faux : c'est l'erreur la plus fréquente en agrégation, une mauvaise idée de la forme du document qui entre dans l'étape. Ne pas encore montrer $unwind : la diapo suivante lui est consacrée.
-->

---

<!-- _class: aere -->

<p class="etiquette">⚙️ Étape 2 · découper · 4 → 9 documents</p>

## `$unwind` : un document par élément du tableau

<div class="cols" style="grid-template-columns: 0.62fr 1.38fr; align-items: center;">
<div>

```js
db.capteurs.aggregate([
  { $match: {
      type: "temperature" } },
  { $unwind: "$mesures" }
])
// 9 documents : 3 + 2 + 1 + 3
```

<div style="font-size: 0.85em;">

- **Un document par élément**, les autres champs recopiés.
- Le Salon : **4 documents**, chacun avec **un seul nombre**.
- En SQL : une ligne par mesure.

</div>

</div>
<div>

<img src="assets/schemas/s2-unwind.svg" alt="$unwind sur les deux capteurs de température du Salon. Avant : 2 documents. C1 a un tableau mesures de 3 éléments (h 8 v 19.5, h 12 v 21, h 18 v 22.5) ; C4 un tableau d'un élément (h 8 v 20). Après $unwind : 4 documents, un par élément. Chacun garde _id et piece, et son champ mesures contient une seule mesure. &quot;$mesures.v&quot; vaut alors un nombre : 19.5, 21 et 22.5 pour les trois documents C1, 20 pour le document C4." style="display: block; width: 100%; margin: 0 auto;">

</div>
</div>

<!--
(1 min 15)

La solution : un document par mesure. Le schéma reprend les deux documents du Salon de la diapo précédente (champs etage et type omis) ; vérifié sur MongoDB 9.0.4 : 3 documents d'_id C1, avec mesures { h: 8, v: 19.5 }, { h: 12, v: 21 }, { h: 18, v: 22.5 } ; en tout, 9 documents pour les 4 capteurs ; pour le Salon, les valeurs 19.5, 21, 22.5 (C1) et 20 (C4). Le même _id apparaît plusieurs fois, ce qui est normal à l'intérieur d'un pipeline. Équivalent SQL : la jointure capteurs JOIN mesures, une ligne par mesure.

Un document dont le tableau est vide ou absent disparaît à cette étape : on y revient en partie 3, avec $lookup (preserveNullAndEmptyArrays).

Renvoi au TP1 : ex. 60, 63 et 64 (« il faut d'abord un document par couple... »).
-->

---

<!-- _class: aere -->

<p class="etiquette">⚙️ Étape 3 · regrouper · 9 → 3 documents</p>

## Après `$unwind`, `$group` donne la bonne moyenne

<div class="cols" style="grid-template-columns: 1.15fr 1fr; align-items: center;">
<div class="dense">

```js
  { $group: {
      _id: "$piece",           // la clé
      moyenne: { $avg: "$mesures.v" },
      nb: { $sum: 1 }
  } }
// [ { _id: 'Cuisine', moyenne: 20.5, nb: 2 },
//   { _id: 'Salon', moyenne: 20.75, nb: 4 },
//   { _id: 'Chambre', moyenne: 17.5, nb: 3 } ]
```

</div>
<div class="petit">

- Le Salon reçoit **4 documents**, donc 4 nombres : (19.5 + 21 + 22.5 + 20) / 4 = **20.75**.
- `nb` compte maintenant les **mesures** : 4 pour le Salon (2 capteurs avant `$unwind`).
- Les groupes sortent dans un ordre **quelconque**.

</div>
</div>

<img src="assets/schemas/s2-group.svg" alt="$group : les 9 documents issus de $unwind sont rangés par pièce. Salon reçoit 19.5, 21, 22.5 et 20 ; Cuisine 18 et 23 ; Chambre 17, 17.5 et 18. Chaque groupe donne un document : Salon moyenne 20.75, nb 4 ; Cuisine moyenne 20.5, nb 2 ; Chambre moyenne 17.5, nb 3." style="display: block; margin: 0.2em auto 0; width:100%;">

<!--
(1 min 15)

Après $match et $unwind (étapes inchangées, non recopiées). La fin du piège : c'est le $group de la diapo « Moyenne par pièce : que vaut `moyenne` ? », qui reçoit maintenant des mesures. Le Salon a 4 mesures : 3 du capteur C1 et 1 du capteur C4, soit (19.5 + 21 + 22.5 + 20) / 4 = 20.75. C'est la valeur de la carte verte de la diapo « moyenne: null ». Le même $sum: 1 donnait 2 pour le Salon avant $unwind (nb_capteurs, diapo « Regrouper par pièce ») : ce qu'il compte dépend des documents qui entrent. Le capteur d'humidité C2 a été écarté par le $match. Les documents d'entrée du schéma sont abrégés (champs h, etage et type omis).

Sortie obtenue sur MongoDB 9.0.4 ; l'ordre des groupes change d'une exécution à l'autre (on y revient avec $sort).

Le tableau des accumulateurs et de leur équivalent SQL est dans l'énoncé du TP1, partie 7. C'est le GROUP BY piece du SQL.
-->

---

<p class="etiquette">⚙️ Étape 3 · regrouper, suite · 9 → 3 documents</p>

## Garder l'étage de chaque pièce : `$first`

<style scoped>
table { display: table; width: 100%; margin: 0; }
table th, table td { padding: 0.2em 0.8em; }
.carte pre { font-size: 0.95em; margin: auto 0 0; }
.carte p { margin: 0 0 0.5em; }
.g2 > .carte { display: flex; flex-direction: column; }
.cols > div:first-child { justify-content: center; }
</style>

<p class="petit" style="margin: 0 0 0.3rem;">Le groupe Salon reçoit <b>4 documents</b>, donc 4 étages, pour <b>un seul</b> document en sortie : lequel garder ?</p>

<div class="cols egal">
<div>

| `_id` | `piece` | `etage` | `mesures.v` |
|---|---|---|---|
| C1 | Salon | **0** | 19.5 |
| C1 | Salon | **0** | 21 |
| C1 | Salon | **0** | 22.5 |
| C4 | Salon | **0** | 20 |

</div>
<div class="dense" style="display: flex; flex-direction: column;">

```js
  { $group: { _id: "$piece",
      etage: { $first: "$etage" },
      moyenne: { $avg: "$mesures.v" },
      nb: { $sum: 1 } } }
// [ { _id: 'Chambre', etage: 1,
//     moyenne: 17.5, nb: 3 },
//   { _id: 'Salon', etage: 0,
//     moyenne: 20.75, nb: 4 },
//   { _id: 'Cuisine', etage: 0,
//     moyenne: 20.5, nb: 2 } ]
```

</div>
</div>

<div class="g2" style="align-items: stretch; font-size: 0.8em; margin-top: 0.5rem;">
<div class="carte">
<b class="t">Un accumulateur par champ</b>
<p>Hors de <code>_id</code>, chaque champ réduit le groupe à <b>une seule valeur</b>. Les 4 étages valent 0 : la première suffit.</p>

```js
etage: { $first: "$etage" }
```

</div>
<div class="carte">
<b class="t">Plusieurs champs dans la clé</b>
<p>Comme <code style="white-space: nowrap;">GROUP BY piece, etage</code> ; on lit ensuite <code>"&#36;_id.piece"</code>.</p>

```js
_id: { piece: "$piece", etage: "$etage" }
```

</div>
</div>

<!--
(45 s)

Le besoin : afficher aussi l'étage de chaque pièce. Partir du tableau : après $unwind, le groupe Salon contient 4 documents (C1 trois fois, C4 une fois), chacun avec son etage ; $group doit en faire un seul document, il faut donc dire quelle valeur garder. C'est le rôle d'un accumulateur : $sum additionne, $avg fait la moyenne, $first prend la valeur du premier document du groupe. Tous les capteurs d'une pièce ont le même étage : le premier suffit.

Le réflexe, écrire etage: "$etage" comme dans une projection, échoue : « The field 'etage' must be an accumulator object » (obtenu sur MongoDB 9.0.4).

À droite, l'autre écriture, celle du SQL (GROUP BY piece, etage) : une clé à plusieurs champs. Vérifié sur MongoDB 9.0.4, après $match et $unwind, avec { $group: { _id: { piece: "$piece", etage: "$etage" }, moyenne: { $avg: "$mesures.v" }, nb: { $sum: 1 } } } : { _id: { piece: 'Salon', etage: 0 }, moyenne: 20.75, nb: 4 }, et de même pour la Cuisine et la Chambre. La clé est un document, rangé tout entier dans _id : à l'étape suivante, on lit "$_id.piece", pas "$piece". Le pipeline des diapos suivantes garde $first.

Sortie obtenue sur MongoDB 9.0.4, après $match et $unwind (ordre des groupes quelconque).

Renvoi au TP1 : ex. 64 (« gardez son nom avec un accumulateur »). Ne pas en dire plus.
-->

---

<p class="etiquette">⚙️ Étape 4 · mettre en forme · 3 → 3 documents</p>

## Le résultat s'appelle `_id` : renommer et arrondir

<style scoped>
.box pre { font-size: 0.86em; margin: 0.5em 0 0; }
</style>

<p class="petit" style="margin: 0 0 0.2rem;">Après <code>&#36;group</code>, la pièce s'appelle <code>_id</code> et la moyenne du Salon vaut 20.75 : on veut <code>piece</code>, et une décimale.</p>

<div class="cols" style="grid-template-columns: 1.45fr 1fr; align-items: stretch;">
<div>

```js
  { $project: {
      _id: 0,                               // retire _id
      piece: "$_id",                        // la valeur de _id
      etage: "$etage",                      // recopie
      moyenne: { $round: ["$moyenne", 1] }, // arrondi
      nb: "$nb"
  } }
// [ { piece: 'Chambre', etage: 1, moyenne: 17.5, nb: 3 },
//   { piece: 'Salon', etage: 0, moyenne: 20.8, nb: 4 }, … ]
```

</div>
<div class="box" style="margin: 0.3em 0; font-size: 0.82em;">

**Avec une clé à plusieurs champs** (diapo précédente), chaque champ se lit dans `_id` :

```js
piece: "$_id.piece",
etage: "$_id.etage"
```

</div>
</div>

<img src="assets/schemas/s2-project.svg" alt="$project sur le document du Salon. En entrée : _id Salon, etage 0, moyenne 20.75, nb 4. En sortie : piece Salon, renommé depuis _id ; etage 0, recopié ; moyenne 20.8, calculée par $round ; nb 4, recopié. Le champ _id, exclu, disparaît." style="display: block; width: 100%; margin: 0.4em auto 0;">

<p class="petit centre" style="margin-top: 0.3rem;"><code>&#36;project</code>, c'est le <code>SELECT</code> : le nombre de documents ne change pas, leur <b>forme</b> si. Un champ non cité disparaît.</p>

<!--
(45 s)

Après les étapes $match, $unwind et $group (avec $first). "$_id" désigne la valeur du champ _id produit par $group, ici le nom de la pièce : piece: "$_id" la recopie sous un nom parlant ; _id: 0 retire le champ d'origine, sinon la pièce apparaîtrait deux fois.

À droite, la clé à plusieurs champs de la diapo précédente, _id: { piece: "$piece", etage: "$etage" } : vérifié sur MongoDB 9.0.4, { $project: { _id: 0, piece: "$_id.piece", etage: "$_id.etage", moyenne: { $round: ["$moyenne", 1] }, nb: 1 } } donne { nb: 4, piece: 'Salon', etage: 0, moyenne: 20.8 } (nb, inclus, sort en tête). C'est le chemin "$_id.x" qui revient avec les films en partie 2 de la séance 3.

$round arrondit 20.75 à 20.8. Les moyennes de $group restent exactes ; l'arrondi ne sert qu'à l'affichage, d'où sa place en fin de pipeline.

Sortie obtenue sur MongoDB 9.0.4 (trois documents, dans un ordre quelconque ; le troisième est { piece: 'Cuisine', etage: 0, moyenne: 20.5, nb: 2 }). Détail : avec etage: 1 et nb: 1 (inclusion) au lieu de "$etage" et "$nb", le résultat est le même, mais les champs inclus sortent en tête : { etage: 1, nb: 3, piece: 'Chambre', moyenne: 17.5 } (vérifié sur 9.0.4).
-->

---

<!-- _class: aere -->

<p class="etiquette">⚙️ Étape 5 · trier · 3 → 3 documents</p>

## Trier les pièces : `$sort`

<div class="cols egal" style="grid-template-columns: 1fr 1fr;">
<div>

<p class="petit" style="margin: 0 0 0.3rem;">Après <code>&#36;project</code> : un ordre <b>quelconque</b></p>

```js
// [ { piece: 'Chambre', etage: 1,
//     moyenne: 17.5, nb: 3 },
//   { piece: 'Salon', etage: 0,
//     moyenne: 20.8, nb: 4 },
//   { piece: 'Cuisine', etage: 0,
//     moyenne: 20.5, nb: 2 } ]
```

</div>
<div>

<p class="petit" style="margin: 0 0 0.3rem;">On ajoute <code>{ &#36;sort: { moyenne: -1 } }</code> :</p>

```js
// [ { piece: 'Salon', etage: 0,
//     moyenne: 20.8, nb: 4 },
//   { piece: 'Cuisine', etage: 0,
//     moyenne: 20.5, nb: 2 },
//   { piece: 'Chambre', etage: 1,
//     moyenne: 17.5, nb: 3 } ]
```

</div>
</div>

<div class="g2" style="align-items: stretch;">
<div class="box">

`-1` : décroissant, `1` : croissant, comme `sort()` de `find`. Une seconde clé départage les ex aequo, par exemple la pièce après la moyenne.

</div>
<div class="warn">

Sans `$sort`, l'ordre des groupes **change d'une exécution à l'autre**. Les bons documents dans le mauvais ordre : 🟡, la moitié des points au TP1, 2 sur 5 au TP2.

</div>
</div>

<!--
(40 s)

Dernière étape : l'ordre des groupes de $group change d'une exécution à l'autre (sorties obtenues sur MongoDB 9.0.4 : Chambre, Salon, Cuisine, puis Cuisine, Salon, Chambre) ; { $sort: { moyenne: -1 } } le fixe : Salon, Cuisine, Chambre. Même convention 1 / -1 que sort() dans find : ORDER BY … ASC, DESC ; avec { moyenne: 1 }, Chambre, Cuisine, Salon (vérifié sur 9.0.4).

Lien avec le TP : pour un exercice qui impose un tri, les bons documents dans le mauvais ordre ne rapportent que la moitié des points au TP1, et 2 points sur 5 au TP2 (🟡 dans r510-verifier ; voir « Comment vous êtes évalués » dans l'énoncé du TP2).

Pour la pagination d'une API (projet), $skip: n saute les n premiers documents : $sort, puis $skip, puis $limit.
-->

---

<!-- _class: aere -->

<p class="etiquette">⚙️ Le pipeline complet · 5 → 4 → 9 → 3 → 3 → 3 documents</p>

## Le pipeline complet, et son équivalent SQL

<div class="cols egal" style="grid-template-columns: 1.15fr 1fr;">
<div style="display: flex; flex-direction: column;">

```js
db.capteurs.aggregate([
  { $match: { type: "temperature" } },   // WHERE
  { $unwind: "$mesures" },               // JOIN mesures
  { $group: { _id: "$piece",             // GROUP BY
      etage: { $first: "$etage" },
      moyenne: { $avg: "$mesures.v" },
      nb: { $sum: 1 } } },
  { $project: { _id: 0, piece: "$_id",   // SELECT
      etage: "$etage", nb: "$nb",
      moyenne: { $round: ["$moyenne", 1] } } },
  { $sort: { moyenne: -1 } }             // ORDER BY
])
// [ { piece: 'Salon', etage: 0, nb: 4, moyenne: 20.8 },
//   { piece: 'Cuisine', etage: 0, nb: 2, moyenne: 20.5 },
//   { piece: 'Chambre', etage: 1, nb: 3, moyenne: 17.5 } ]
```

</div>
<div style="display: flex; flex-direction: column;">

```sql
SELECT c.piece, c.etage,
       COUNT(*) AS nb,
       ROUND(AVG(m.v), 1) AS moyenne
FROM capteurs c
JOIN mesures m ON m.capteur = c.id -- $unwind
WHERE c.type = 'temperature'
GROUP BY c.piece, c.etage
ORDER BY moyenne DESC;
```

<div class="warn" style="font-size: 0.8em; margin: 0.5em 0 0; flex: 1;">

En SQL, l'ordre des clauses est fixé ; un pipeline exécute ses étapes **dans l'ordre écrit**.

</div>

</div>
</div>

<p class="petit centre"><code>HAVING</code> et <code>LIMIT</code> n'y sont pas : ce sont deux des variantes qui suivent.</p>

<!--
(1 min)

Le pipeline est complet : c'est lui qui répond à la question de la diapo « Cinq capteurs ». Lire les deux colonnes ensemble : les commentaires du pipeline donnent la clause SQL de chaque étape. C'est le repère des étudiants qui viennent du relationnel. Dans un schéma relationnel, les mesures seraient dans une table à part (capteur, h, v) : la jointure donne une ligne par mesure, comme $unwind. $first n'a pas d'équivalent : en SQL, on regroupe sur piece et etage.

Résultat obtenu sur MongoDB 9.0.4, recopié sous le pipeline. La requête SQL a été exécutée sur SQLite, avec les tables capteurs (id, piece, etage, type) et mesures (capteur, h, v) remplies des mêmes valeurs : Salon 0 4 20.8, Cuisine 0 2 20.5, Chambre 1 3 17.5.

L'étiquette se lit avec les étapes : la collection a 5 documents, $match en retire (4), $unwind en crée (9, un par mesure), $group les rassemble (3, un par pièce), $project et $sort changent leur forme et leur ordre, pas leur nombre. C'est la question à se poser avant chaque étape : combien de documents entrent, et de quelle forme ? Le schéma « document par document » est dans l'annexe du support S2.

Transition : HAVING et LIMIT ne sont pas dans ce pipeline. Ce sont deux des trois variantes qui suivent, chacune une autre question sur les mêmes capteurs.
-->

---

<p class="etiquette">🔀 Variante A · filtrer les groupes</p>

## Seulement les pièces à 20 °C ou plus ?

<div class="cols egal">
<div class="dense" style="display: flex; flex-direction: column;">

**Avant `$group` : rien ne sort**

```js
db.capteurs.aggregate([
  { $match: { type: "temperature" } },
  { $unwind: "$mesures" },
  { $match: { moyenne: { $gte: 20 } } }, // ici
  { $group: { _id: "$piece",
      moyenne: { $avg: "$mesures.v" },
      nb: { $sum: 1 } } }
])
// []
```

</div>
<div class="dense" style="display: flex; flex-direction: column;">

**Après `$group` : il filtre les groupes**

```js
db.capteurs.aggregate([
  { $match: { type: "temperature" } },
  { $unwind: "$mesures" },
  { $group: { _id: "$piece",
      moyenne: { $avg: "$mesures.v" },
      nb: { $sum: 1 } } },
  { $match: { moyenne: { $gte: 20 } } } // ici
])
// [ { _id: 'Cuisine', moyenne: 20.5, nb: 2 },
//   { _id: 'Salon', moyenne: 20.75, nb: 4 } ]
```

</div>
</div>

<div class="g2" style="align-items: stretch; margin-top: 0.6rem;">
<div class="warn">

Avant `$group`, chaque document est **une mesure** : aucun n'a de champ `moyenne`.

</div>
<div class="box">

Chaque document est **une pièce**, avec sa `moyenne` : la Chambre (17.5) est écartée.

</div>
</div>

<div class="bandeau" style="font-size: 0.85em; margin-top: 0.6rem;">

Un second `$match`, **après** `$group` : c'est le `HAVING` du SQL, `HAVING AVG(m.v) >= 20`.

</div>

<!--
(1 min)

Le besoin : on ne veut plus que les pièces dont la moyenne atteint 20 °C. Le réflexe : un $match, placé comme d'habitude en tête, avant le $group. Il ne renvoie rien : avant le $group, les documents sont des mesures, et aucun n'a de champ moyenne. Le filtre doit venir après l'étape qui produit le champ. La Chambre (17.5) est écartée.

Sorties obtenues sur MongoDB 9.0.4 (ordre des groupes quelconque). Les deux pipelines ne diffèrent que par la place du second $match, signalée par « // ici ».

C'est le WHERE et le HAVING du SQL : même étape $match, deux places, deux sens. Cette variante ne fait pas partie du pipeline final : la question des capteurs porte sur toutes les pièces.

Renvoi au TP1 : ex. 64 (« le seuil porte sur les groupes »). Ne pas en dire plus.
-->

---

<!-- _class: aere -->

<p class="etiquette">🔀 Variante B · une moyenne par capteur</p>

## Par document ou par groupe ?

<div class="cols egal">
<div class="dense" style="display: flex; flex-direction: column;">

**Par capteur : `$project`**, 4 → 4

```js
db.capteurs.aggregate([
  { $match: { type: "temperature" } },
  { $project: {
      nb: { $size: "$mesures" },
      moyenne: { $avg: "$mesures.v" } } }
])
// [ { _id: 'C1', nb: 3, moyenne: 21 },
//   { _id: 'C3', nb: 2, moyenne: 20.5 },
//   { _id: 'C4', nb: 1, moyenne: 20 },
//   { _id: 'C5', nb: 3, moyenne: 17.5 } ]
```

</div>
<div class="dense" style="display: flex; flex-direction: column;">

**Par pièce : `$unwind` + `$group`**, 4 → 9 → 3

```js
db.capteurs.aggregate([
  { $match: { type: "temperature" } },
  { $unwind: "$mesures" },
  { $group: { _id: "$piece",
      nb: { $sum: 1 },
      moyenne: { $avg: "$mesures.v" } } }
])
// [ { _id: 'Cuisine', nb: 2, moyenne: 20.5 },
//   { _id: 'Salon', nb: 4, moyenne: 20.75 },
//   { _id: 'Chambre', nb: 3, moyenne: 17.5 } ]
```

</div>
</div>

<div class="g2" style="align-items: stretch;">
<div class="box">

`$avg` et `$size` sont des **expressions** : calculées sur le tableau de **chaque document**.

</div>
<div class="box">

`$avg` est un **accumulateur** : calculé sur **les documents du groupe**, d'où `$unwind` avant.

</div>
</div>

<div class="bandeau" style="font-size: 0.82em;">

Le Salon : 21 pour C1 et 20 pour C4, mais **20.75** pour la pièce, la moyenne de ses 4 mesures.

</div>

<!--
(1 min 15)

Le même mot, $avg, deux rôles, sur deux pipelines complets (à droite, celui de la diapo « Après $unwind, $group donne la bonne moyenne », sans $first ; sortie obtenue sur MongoDB 9.0.4). La question à se poser avant d'écrire un pipeline : la statistique porte-t-elle sur un document (ses éléments de tableau) ou sur plusieurs documents ? C1 et C4 sont les deux capteurs du Salon : 21 pour C1, 20 pour C4, mais 20.75 pour la pièce, la moyenne de ses 4 mesures, pas celle des deux capteurs.

Sortie obtenue sur MongoDB 9.0.4.

$size exige un tableau : sur un document sans champ mesures, le pipeline s'arrête (« The argument to $size must be an array, but was of type: missing », vérifié en ajoutant un capteur sans mesures). Écarter d'abord ces documents avec un $match. $size en requête (dans find) et en expression : voir l'annexe du support S2.

Renvoi au TP1 : ex. 61 et 62 (« Ici, pas besoin de $group : chaque livre porte ses avis »). Ne pas en dire plus.
-->

---

<p class="etiquette">🔀 Variante C · les deux mesures les plus chaudes</p>

## Les deux mesures les plus chaudes : trier, puis limiter

<p class="petit" style="margin: 0 0 0.3rem;"><b>Ce qu'on veut</b> : les deux mesures les plus chaudes, toutes pièces confondues. Deux étapes, dans quel ordre ?</p>

<div class="cols" style="align-items: start;">
<div class="dense">

**`$limit` avant `$sort`** : faux

```js
db.capteurs.aggregate([
  { $match: { type: "temperature" } },
  { $unwind: "$mesures" },
  { $limit: 2 },                       // ici
  { $sort: { "mesures.v": -1 } },
  { $project: { _id: 0, piece: 1, v: "$mesures.v" } }
])
// [ { piece: 'Salon', v: 21 },
//   { piece: 'Salon', v: 19.5 } ]
```

</div>
<div class="dense">

**`$sort` avant `$limit`** : juste

```js
db.capteurs.aggregate([
  { $match: { type: "temperature" } },
  { $unwind: "$mesures" },
  { $sort: { "mesures.v": -1 } },
  { $limit: 2 },                       // ici
  { $project: { _id: 0, piece: 1, v: "$mesures.v" } }
])
// [ { piece: 'Cuisine', v: 23 },
//   { piece: 'Salon', v: 22.5 } ]
```

</div>
</div>

<div class="g2" style="margin-top: 0.4rem; align-items: stretch;">
<div class="warn">

`$limit` garde les deux **premières** mesures du flux, celles de C1 à 8 h et à 12 h : la Cuisine (23) manque.

</div>
<div class="box">

`$sort` range d'abord les 9 mesures ; `$limit` garde alors les deux **plus chaudes**.

</div>
</div>

<div class="bandeau" style="margin-top: 0.6rem; font-size: 0.82em;">

En séance 1, `find` triait toujours avant de limiter. Un pipeline exécute ses étapes **dans l'ordre écrit**.

</div>

<!--
(1 min)

Troisième question sur les mêmes capteurs : les deux mesures de température les plus chaudes de la journée. On repart de $match et $unwind (9 documents, une mesure chacun). Avec $limit en premier, le pipeline garde les deux premières mesures du flux, celles de C1 à 8 h et à 12 h, puis ne trie que ces deux-là : la Cuisine (23) manque. Avec $sort puis $limit, on obtient la bonne réponse.

Sorties obtenues sur MongoDB 9.0.4, sur les capteurs rechargés (le $unwind suit l'ordre de la collection et celui des tableaux). Les deux pipelines ne diffèrent que par l'ordre de $sort et $limit, signalé par « // ici ».

Le contraste avec la séance 1 : dans find, l'ordre d'appel de .limit() et .sort() ne compte pas, le serveur trie toujours avant de limiter.

Renvoi au TP1 : ex. 62 (« Les 3 plus gros emprunteurs »).
-->

---

<!-- _class: aere -->

## Un résultat faux, sans erreur : que vérifier ?<span id="ancre-resultat-faux"></span>

<style scoped>
table { display: table; width: 100%; font-size: 0.8em; }
td:nth-child(1) { white-space: nowrap; }
</style>

<div class="box" style="font-size: 0.85em; margin-top: 0;">

**Une étape à la fois.** On ajoute une étape, on exécute (sélection + `Ctrl+Alt+S`), on **regarde la forme** de ce qui sort, puis on écrit la suivante.

</div>

| Ce qu'on voit | Ce qu'il faut vérifier | Vu |
|---|---|---|
| `moyenne: null` | le tableau n'a pas été découpé : il manque `$unwind` | étape 2 |
| `[]` | un `$match` sur un champ qui n'existe pas encore, placé avant `$group` | variante A |
| pas les bons documents | `$limit` placé avant `$sort` | variante C |
| `[]` | `"$piece"` dans un `$match` : une chaîne, pas la valeur du champ | partie 1, juste après |

<div class="warn">

❗ **Pour le correcteur automatique** : la réponse se **termine** par le pipeline, et elle s'arrête à la **première erreur**. Une ancienne ligne fausse laissée au-dessus de la bonne vaut 0.

</div>

<!--
(1 min)

Les quatre erreurs du tableau ne lèvent aucune erreur : MongoDB renvoie un résultat faux, ou vide. Ce sont celles qui coûtent du temps. Chaque ligne renvoie à une diapo de la séquence : moyenne: null (étape 2, $unwind manquant), variante A ($match avant $group : aucun document n'a encore de champ moyenne), variante C ($limit avant $sort). La dernière : { $match: { piece: "$piece" } } compare piece à la chaîne "$piece" et ne renvoie aucun document (vérifié sur MongoDB 9.0.4). Comparer deux champs d'un même document demande $expr : c'est la partie 1, juste après.

La méthode « une étape à la fois » répond à toutes : on regarde la forme et le nombre des documents qui sortent de chaque étape, avant d'écrire la suivante. C'est aussi la démarche de la skill deboguer-ma-requete du tuteur.

Les fautes de frappe, elles, sont signalées par MongoDB, avec un message (obtenus sur MongoDB 9.0.4) :
- { $projection: … } : « Unrecognized pipeline stage name: '$projection' » ;
- { $project: { $piece: 1 } }, le $ dans la clé : « Invalid $project :: caused by :: … FieldPath field names may not start with '$', given '$piece'. » ;
- aggregate({ $match: … }) sans crochets : mongosh l'accepte pour une étape seule, mais la documentation et les pilotes (Java au TP2 et au projet) passent toujours un tableau.

Le correcteur automatique exécute toute la réponse, de haut en bas, et s'arrête à la première erreur : une ancienne ligne fausse gardée au-dessus de la bonne fait échouer l'exercice (règle ajoutée aux énoncés le 28/11, après le piège de l'exercice 52 du TP1). Le playground du TP1 propose pour chaque exercice de la partie 7 un squelette commenté, à compléter étape par étape. L'énoncé demande de ne pas laisser un aggregate([]) vide sous la réponse ; le correcteur automatique ignore d'ailleurs un squelette resté vide (il note la dernière instruction utile). En revanche, une réponse qui se termine par un find ou par un calcul en JavaScript après le pipeline vaut 0, avec l'un de ces messages : « Cet exercice demande un pipeline d'agrégation (aggregate) » ou « Terminez la réponse par le pipeline lui-même, db.….aggregate([...]) : un calcul en JavaScript après le pipeline vaut 0 ».
-->

---

<!-- header: Le pipeline · à retenir -->

<!-- _class: aere -->

## À retenir : le pipeline d'agrégation

<style scoped>
table { display: table; width: 100%; font-size: 0.74em; margin: 0; }
table th, table td { padding: 0.3em 0.7em; }
td:nth-child(1), td:nth-child(3) { white-space: nowrap; }
</style>

| Étape | Ce qu'elle fait | Documents | En SQL |
|---|---|---|---|
| `$match` | garde les documents qui passent le filtre | moins | `WHERE`, ou `HAVING` |
| `$unwind` | un document par élément d'un tableau | plus | une jointure |
| `$group` | un document par valeur de `_id`, avec des accumulateurs | moins | `GROUP BY` |
| `$project` | garde, renomme, calcule des champs | autant | `SELECT` |
| `$sort` | range les documents | autant | `ORDER BY` |
| `$limit` | garde les n premiers, dans l'ordre reçu | moins | `LIMIT` |

<div class="g2" style="margin-top: 0.6rem; align-items: stretch;">
<div class="box">

Avant chaque étape : **combien** de documents entrent, de **quelle forme** ?

</div>
<div class="warn">

L'ordre écrit est l'ordre exécuté : `$unwind` avant `$group`, `$sort` avant `$limit`.

</div>
</div>

<div class="bandeau" style="margin-top: 0.6rem; font-size: 0.82em;">

La séance 3 ajoute des étapes : elles se lisent de la même façon.

</div>

<!--
(40 s)

Fin du pipeline. Le tableau reprend les six étapes vues, avec ce que chacune fait au nombre de documents (la colonne « Documents » rejoint les étiquettes « N → M documents ») et son équivalent SQL. Les deux règles du bas résument les pièges : la forme des documents qui entrent (moyenne: null, variante A), l'ordre des étapes (variante C).

Transition vers la séance 3 : les nouvelles étapes ($expr dans un filtre, $addFields, fenêtres, $lookup, $bucket, $facet) portent toutes la même étiquette que les étapes des capteurs, avec le nombre de documents qui entrent et qui sortent.
-->

---

<!-- header: Séance 3 · le tableau de bord -->

<!-- _class: lead -->
<!-- _header: "" -->

# 📊 Le tableau de bord d'une cinémathèque

<div class="vignette"><img src="assets/illustrations/s3-cinematheque.jpg" alt="Illustration : dans une salle voûtée, des clercs préparent une séance de lanterne magique : l'image d'un château est projetée sur un drap, des plaques de verre peintes attendent dans une boîte."></div>

<style scoped>
.g2 { margin-top: 1.6rem; font-size: 0.8em; align-items: stretch; }
.g2 p { margin: 0.4em 0; }
.box { margin-top: 1.4rem; }
</style>

Quelles **questions** lui poser, comment y répondre **vite**, comment le **servir** ?


<div class="box" style="font-size: 0.85em;">

**La séance 3 commence** : les capteurs laissent la place aux films de la cinémathèque. Onze questions au tableau de bord, une étape nouvelle pour chacune.

</div>

<div class="g2">
<div class="carte">
<b class="t">Déjà vu</b>
<p>le pipeline d'agrégation, et pour chaque étape le compte « N → M documents »</p>
</div>
<div class="carte vert">
<b class="t">Nouveau</b>
<p>parties 1 à 4 : filtrer, calculer, joindre, indexer<br>partie 5 : où ? · partie 6 : servir en Java</p>
</div>
</div>

<!--
(20 s)

Fin du pipeline de la séance 2, début de la séance 3 proprement dite : la question directrice de la diapo 2 revient. Les exemples quittent les capteurs pour les films de la cinémathèque, que la grille de la diapo 22 interroge onze fois. Les restaurants du TP ne viennent qu'à la fin du premier temps, avant « À vous ».
-->

---

<!-- header: Séance 3 · les films -->
## Les films, désormais référencés

<style scoped>
table { display: table; width: 100%; font-size: 0.74em; }
.cols table { font-size: 0.95em; margin: 0; }
.cols p { margin: 0.2em 0; }
p.note-dates { font-size: 0.62em; margin: 0.35rem 0 0; }
</style>

<p class="petit">Les films de S1 et S2 (sans Totoro). En S2, la réalisation était <b>imbriquée</b> ; ici, le film ne garde que le nom, et le pays est rangé <b>une fois</b>, dans <code>realisateurs</code>.</p>

| titre | annee | duree | realisateur | notes : source note (date) |
|---|---|---|---|---|
| Le Voyage de Chihiro | 2001 | 125 | `"Miyazaki"` | presse 5 (14/01), public 4 (02/03) |
| Les Glaneurs et la Glaneuse | 2000 | 82 | `"Varda"` | presse 4 (28/01) |
| La Haine | 1995 | 98 | `"Kassovitz"` | presse 5 (09/02), public 2 (20/04) |
| Amélie Poulain | 2001 | 122 | `"Jeunet"` | *aucune* : `[]` |

<div class="cols" style="margin-top: 0.5rem; align-items: stretch;">
<div class="box" style="margin: 0;">
<p class="etiquette">La collection realisateurs</p>

| nom | pays |
|---|---|
| `"Miyazaki"` | Japon |
| `"Varda"` | France |
| `"Jeunet"` | France |

</div>
<div class="warn" style="margin: 0;">
<p class="etiquette">Kassovitz n'y est pas</p>
<p>La Haine désigne un réalisateur <b>absent</b> de cette collection.</p>
<p>MongoDB ne vérifie pas les références : pas de clé étrangère. La jointure de la partie 3 le montrera.</p>
</div>
</div>

<p class="note-dates">Les dates des notes sont de 2026. L'énoncé charge les mêmes films, <b>sans</b> ces dates.</p>

<!--
(40 s)

La même collection films qu'en S1 et S2, troisième état : plate en S1, imbriquée en S2 (realisation: { nom, pays }), référencée en S3 (realisateur: "Miyazaki", et le pays dans realisateurs). Ce sont aussi les films d'entraînement de l'énoncé et des skills du tuteur (approfondir-une-notion, quiz-thematique) ; Totoro n'y est pas. Chaque film a un _id ObjectId généré, que les diapos masquent.

Kassovitz manque exprès dans realisateurs : c'est le film sans correspondance de la jointure (diapo 37, « La Haine » reçoit un tableau vide). Le dire ici évite qu'on le prenne pour un oubli.

Les notes sont rangées de la plus ancienne à la plus récente (presse, puis public). Les dates ne servent qu'à la diapo 35 (les notes par mois) ; le bloc de l'énoncé, sans dates, suffit pour toutes les autres, et leurs résultats sont identiques.

Script à coller dans essais.mongodb.js pour rejouer toutes les diapos (il vide d'abord les deux collections) :

use('tp2');
db.films.deleteMany({});
db.films.insertMany([
  { titre: "Le Voyage de Chihiro", annee: 2001, duree: 125, realisateur: "Miyazaki", genres: ["animation", "fantastique"],
    notes: [{ source: "presse", note: 5, date: ISODate("2026-01-14") }, { source: "public", note: 4, date: ISODate("2026-03-02") }] },
  { titre: "Les Glaneurs et la Glaneuse", annee: 2000, duree: 82, realisateur: "Varda", genres: ["documentaire"],
    notes: [{ source: "presse", note: 4, date: ISODate("2026-01-28") }] },
  { titre: "La Haine", annee: 1995, duree: 98, realisateur: "Kassovitz", genres: ["drame"],
    notes: [{ source: "presse", note: 5, date: ISODate("2026-02-09") }, { source: "public", note: 2, date: ISODate("2026-04-20") }] },
  { titre: "Amélie Poulain", annee: 2001, duree: 122, realisateur: "Jeunet", genres: ["comédie", "romance"], notes: [] }
]);
db.realisateurs.deleteMany({});
db.realisateurs.insertMany([
  { nom: "Miyazaki", pays: "Japon" }, { nom: "Varda", pays: "France" }, { nom: "Jeunet", pays: "France" }
]);
-->

---

<!-- header: Séance 3 · le tableau de bord -->

## Onze questions au tableau de bord, une étape pour chacune

<style scoped>
table { display: table; width: 100%; font-size: 0.64em; }
td:nth-child(1), td:nth-child(2), td:nth-child(4), td:nth-child(5) { text-align: center; }
</style>

| Partie | N° | Question | Étape | Entrent → sortent |
|---|---|---|---|---|
| 🔎 1 | 1 | La presse a-t-elle mieux noté le film que le public ? | ? | ? |
| | 2 | Quelles fiches sont mal saisies ? | ? | ? |
| 🧮 2 | 3 | Combien de notes a chaque film ? | ? | ? |
| | 4 | Pour chaque source : combien d'années notées, quelle meilleure moyenne ? | ? | ? |
| | 5 | Quel rang a chaque film dans son année ? | ? | ? |
| | 6 | Combien de minutes au catalogue, sortie après sortie ? | ? | ? |
| | 7 | Combien de notes chaque mois ? | ? | ? |
| 🔗 3 | 8 | De quel pays est le réalisateur ? | ? | ? |
| | 9 | Combien de films courts, moyens, longs ? | ? | ? |
| | 10 | Tout l'écran d'accueil en une seule requête ? | ? | ? |
| ⚡ 4 | 11 | Pourquoi est-ce lent, et comment l'éviter ? | ? | ? |

<p class="petit centre" style="margin-top: 0.4rem;">Les deux colonnes se remplissent au fil des parties : l'<b>étape</b> qui répond, puis le <b>nombre de documents</b> qu'elle reçoit et qu'elle renvoie, comme « 5 → 4 » pour le filtre des capteurs.</p>

<!--
(45 s)

Le fil du premier temps : onze questions qu'une cinémathèque poserait à son tableau de bord, posées sur les quatre films. Chacune demande une étape nouvelle ; les deux colonnes vides se remplissent au fil des parties, et « À retenir » montre la grille remplie.

Lire seulement les questions, sans chercher les réponses : chaque diapo des parties 1 à 4 porte une étiquette « 🎯 Question N », suivie du nombre de documents qui entrent et qui sortent, comme les étiquettes « Étape N » du rattrapage. La question 11 se mesure sur les vraies données (25 359 restaurants) : sur 4 films, rien n'est lent.

Les questions suivent les parties de l'énoncé (1 et 2 : partie 1 ; 3 à 7 : partie 2 ; 8 à 10 : partie 3 ; 11 : partie 4), sans être celles des exercices.
-->

---

<!-- header: Partie 1 · filtrer -->

<!-- _class: lead -->
<!-- _header: "" -->

# Partie 1 - 🔎 Requêtes avancées

<div class="vignette"><img src="assets/illustrations/s3-p1.jpg" alt="Illustration : un jeune clerc pèse deux tablettes sur une petite balance et examine à la loupe une fiche tachée d'encre."></div>

<style scoped>
.g2 { margin-top: 1.6rem; font-size: 0.8em; align-items: stretch; }
.g2 p { margin: 0.4em 0; }
.box { margin-top: 1.4rem; }
</style>

Quels films la presse a-t-elle préférés au public ? Quelles fiches sont mal saisies ?


<div class="box" style="font-size: 0.85em;">

**D'abord `find`**, sans pipeline : un filtre compare un champ à une **constante**. Il faut maintenant comparer deux champs du même film, et repérer les fiches mal saisies.

</div>

<div class="g2">
<div class="carte">
<b class="t">Déjà vu</b>
<p><code>find</code> · <code>&#36;gt</code>, <code>&#36;gte</code> · notation pointée · <code>&#36;exists</code></p>
</div>
<div class="carte vert">
<b class="t">Nouveau</b>
<p><code>&#36;expr</code> : comparer deux champs du même document<br><code>&#36;arrayElemAt</code> : un élément d'un tableau, dans une expression<br><code>&#36;type</code> : tester le type d'un champ</p>
</div>
</div>

<!--
(20 s)

Même titre que la partie 1 de l'énoncé du TP2 (ex. 1 à 3). Deux premières questions au tableau de bord : elles demandent de comparer le document à lui-même, puis de repérer des données sales.
-->

---

<p class="etiquette">🎯 Question 1 · presse contre public · 4 → 0 document</p>

## Comparer deux notes du même film : le filtre renvoie `[]`

<style scoped>
table { display: table; width: 100%; font-size: 0.66em; margin: 0; }
td:nth-child(2), td:nth-child(3), td:nth-child(4) { text-align: center; }
.cols p.etiquette { margin: 0 0 0.25em; }
.cols table { flex: 1; }
.warn ul { margin: 0.2em 0 0; }
.warn p { margin: 0; }
</style>

<div class="cols egal">
<div>
<p class="etiquette">Ce qu'on attend : 2 films</p>

| titre | presse | public | attendu |
|---|---|---|---|
| Le Voyage de Chihiro | 5 | 4 | **oui** |
| Les Glaneurs et la Glaneuse | 4 | | non |
| La Haine | 5 | 2 | **oui** |
| Amélie Poulain | | | non |

</div>
<div>
<p class="etiquette">Le filtre du TP1, avec la notation pointée</p>

```js
db.films.find(
  { "notes.0.note": { $gt: "$notes.1.note" } },
  { _id: 0, titre: 1 })
// []
```

</div>
</div>

<div class="cols egal" style="margin-top: 0.6rem;">
<div>
<p class="etiquette">En SQL : deux colonnes de la même ligne</p>

```sql
SELECT titre FROM films
WHERE note_presse > note_public;   -- 2 lignes
```

</div>
<div>
<p class="etiquette">Ce que compare le filtre, pour Chihiro</p>

```js
5 > "$notes.1.note"   // une note et un texte
5 > 4                 // ce qu'on voulait
```

</div>
</div>

<div class="warn" style="margin-top: 0.7rem; padding-top: 0.5rem; padding-bottom: 0.5rem;">

**Ni erreur, ni résultat.**

- Dans un filtre, après `$gt`, on écrit une **valeur fixe** : `"$notes.1.note"` y reste un texte.
- Une note n'est jamais comparée à du texte : avec `$lt`, c'est aussi `[]`.
- Même piège que `"$piece"` dans un `$match` (<a href="#ancre-resultat-faux">en début de séance</a>).

</div>

<!--
(1 min)

Le besoin d'abord, avec le résultat attendu : 2 films (Chihiro, 5 contre 4 ; La Haine, 5 contre 2) ; les Glaneurs n'ont qu'une note, Amélie aucune. La traduction naïve de WHERE a > b : notes.0.note (la note d'indice 0, notation pointée du TP1) comparée à "$notes.1.note". Résultat obtenu sur MongoDB 9.0.4 : [], sans erreur. La même requête avec une constante, { "notes.0.note": { $gt: 4 } }, renvoie bien Chihiro et La Haine : c'est la comparaison à un autre champ qui ne marche pas. Avec $lt à la place de $gt, le résultat est aussi [] (vérifié sur 9.0.4) : MongoDB ne compare une valeur qu'aux valeurs du même type, un nombre n'est donc ni plus grand ni plus petit qu'une chaîne.

Le $ n'est interprété comme « valeur du champ » que dans une expression d'agrégation. Le rattrapage vient de l'annoncer (« Un résultat faux, sans erreur : que vérifier ? », dernière ligne du tableau) : comparer deux champs d'un même document demande $expr.
-->

---

<p class="etiquette">🎯 Question 1 · presse contre public · 4 → 2 documents</p>

## Comparer deux notes du même film : `$expr`

<img src="assets/schemas/s3-expr.svg" alt="Sur le même film, La Haine. À gauche, le filtre de la diapo 24, { &quot;notes.0.note&quot;: { $gt: &quot;$notes.1.note&quot; } }, compare une valeur du document (la première note, 5) à une constante écrite dans la requête, le texte &quot;$notes.1.note&quot; : faux, le film est écarté. À droite, { $expr: { $gt: [A, B] } } compare deux valeurs du même document : A, la première note (5), et B, la dernière (2) ; 5 > 2, vrai, le film est retenu." style="display:block; width:100%; margin:0 auto;">

<div class="dense">

```js
db.films.find(
  { $expr: { $gt: [
      { $arrayElemAt: ["$notes.note", 0] },    // A : la première note
      { $arrayElemAt: ["$notes.note", -1] }    // B : la dernière
  ] } },
  { _id: 0, titre: 1 })
// [ { titre: 'Le Voyage de Chihiro' }, { titre: 'La Haine' } ]
```

</div>

<style scoped>
.warn pre { margin: 0.2em 0 0; font-size: 1.05em; }
.warn p { margin: 0; }
</style>

<div class="warn" style="font-size: 0.74em; padding-top: 0.4em; padding-bottom: 0.4em;">

**Piège** : pas d'indice dans un chemin d'**expression** : `"$notes.0.note"` y vaut `[]`, sans erreur. Pour un élément, `$arrayElemAt` (`0` le premier, `-1` le dernier).

</div>

<!--
(1 min 15)

La réponse à la diapo 24, sur le même film. Lire le schéma par ses couleurs : en bleu, ce qui vient du document ; en ambre, ce qui est écrit dans la requête. À gauche, le filtre de la diapo 24 : une seule valeur vient du document (5), l'autre est le texte "$notes.1.note". À droite, avec $expr, les deux viennent du document : 5 > 2, La Haine est retenue.

$expr accepte les expressions du pipeline, celles de $project et $addFields : { $gt: [A, B] } compare deux valeurs calculées pour chaque document. "$notes.note" est le tableau des notes du film ([5, 4] pour Chihiro). C'est l'exemple de l'énoncé. Résultat obtenu sur MongoDB 9.0.4 ; par un $project avec les mêmes expressions : Chihiro A 5, B 4 ; Glaneurs A 4, B 4 (une seule note, A = B, faux) ; La Haine A 5, B 2 ; Amélie, tableau vide, $arrayElemAt ne renvoie rien et la comparaison est fausse.

Le piège, vérifié sur 9.0.4 : { $project: { a: "$notes.0.note" } } donne a: [] pour chaque film, et { $expr: { $gt: ["$notes.0.note", "$notes.1.note"] } } ne renvoie aucun film. La notation pointée avec indice ne vaut que dans un filtre ou une projection de find.

Le coût : $expr se calcule document par document et profite rarement d'un index ; une égalité classique à côté, dans le même filtre, réduit les documents à examiner. Dans les restaurants, grades est rangé de la plus récente à la plus ancienne inspection : l'indice 0 est la plus récente (exercice 2).
-->

---

<p class="etiquette">🎯 Question 2 · fiches mal saisies · 6 → ? documents</p>

## Fiches mal saisies : que trouve chaque filtre ?

<style scoped>
table { display: table; width: 100%; font-size: 0.7em; margin: 0; }
.predire table { font-size: 0.8em; }
td:nth-child(2), td:nth-child(3) { text-align: center; }
.predire td:nth-child(2) { text-align: left; }
.predire td:nth-child(3) { font-weight: bold; color: var(--violet); }
</style>

<div class="box" style="margin-top: 0; font-size: 0.82em;">

**Ce qu'on cherche** : les fiches qui fausseraient le tableau de bord **sans erreur**. Une durée manquante dans la durée moyenne, une année écrite en texte dans « les films depuis 1990 ».

</div>

<p class="etiquette" style="margin-top: 0.6rem;">Deux fiches ajoutées aux quatre films</p>

| titre | annee | duree |
|---|---|---|
| Film sans durée | `2003` | `null` |
| Film inconnu | `"1999"` | *pas de champ* |

<p class="etiquette" style="margin-top: 0.6rem;">Sur ces six films, que trouve chaque filtre ?</p>

<div class="predire">

| Filtre | Question | Prédiction |
|---|---|---|
| `{ duree: null }` | combien de films ? | ? |
| `{ duree: { $type: "null" } }` | combien de films ? | ? |
| `{ duree: { $exists: false } }` | combien de films ? | ? |
| `{ annee: { $gte: 1990 } }` | Film inconnu en fait-il partie ? | ? |

</div>

<!--
(45 s)

Prédiction de la partie 1. Commencer par le pourquoi (l'encadré du haut) : le tableau de bord calcule des moyennes et des comptes ; une fiche mal saisie les fausse sans qu'aucune erreur ne s'affiche. Puis laisser la salle répondre. Réponses fréquentes : 1, 1, 1, et « oui, 1999 ≥ 1990 ».

Les deux fiches, à ajouter aux films de la diapo 21 pour rejouer la diapo suivante :

db.films.insertMany([
  { titre: "Film sans durée", annee: 2003, duree: null, notes: [] },
  { titre: "Film inconnu", annee: "1999", notes: [] } ]);   // pas de duree

Ce n'est pas une question de l'énoncé : on montre les briques (null, absent, type), pas l'exercice 3.
-->

---

<p class="etiquette">🎯 Question 2 · fiches mal saisies · 6 → 2 ou 1 document</p>

## Fiches mal saisies : `null`, absent, ou d'un autre type<span id="ancre-fiches"></span>

<style scoped>
table { display: table; width: 100%; font-size: 0.68em; margin: 0; }
td:nth-child(1), td:nth-child(4) { text-align: center; }
.g3 { gap: 0.6rem; margin-top: 0.6rem; font-size: 0.72em; align-items: stretch; }
.g3 > div { margin: 0; }
.g3 p { margin: 0.2em 0; }
</style>

| | Filtre | Trouve | Sur les six films |
|---|---|---|---|
| A | `{ duree: null }` | `duree` vaut `null` **ou** n'existe pas | **2** |
| B | `{ duree: { $type: "null" } }` | `duree` existe et vaut `null` | 1 : Film sans durée |
| C | `{ duree: { $exists: false } }` | `duree` n'existe pas | 1 : Film inconnu |
| D | `{ annee: { $gte: 1990 } }` | un **nombre** ≥ 1990 ; `"1999"` est une chaîne | 5 films, **sans** Film inconnu |
| E | `{ annee: { $type: "string" } }` | `annee` écrite en texte | Film inconnu |

<div class="g3">
<div class="carte vert">
<b class="t">A · toutes les fiches sans durée</b>
<p>Une seule requête ramasse les deux cas : c'est la liste des fiches à compléter.</p>
</div>
<div class="carte orange">
<b class="t">B et C · savoir pourquoi</b>
<p>Saisie vide, ou jamais saisie : deux causes, deux corrections. L'exercice 3 en demande une.</p>
</div>
<div class="carte rouge">
<b class="t">D et E · le film qui disparaît</b>
<p>« Les films depuis 1990 » en compte 5 au lieu de 6, sans erreur. Seul le filtre sur le type le retrouve.</p>
</div>
</div>

<div class="bandeau" style="margin-top: 0.5rem; font-size: 0.74em; padding-top: 0.5em; padding-bottom: 0.5em;">

MongoDB enregistre ces fiches **sans erreur**, et les calculs se trompent **sans rien dire**.<br>Avant de calculer, on repère les **fiches mal saisies** : filtres **A à C** pour la durée, **E** pour l'année.

</div>

<p class="renvoi">En annexe : <a href="#ancre-annexe-bson" style="white-space: nowrap;">les noms des types BSON</a>.</p>

<!--
(1 min)

Réponses obtenues sur MongoDB 9.0.4 avec les deux films ajoutés : 2, 1, 1 ; le find renvoie les 4 films de l'énoncé et « Film sans durée », pas « Film inconnu » : $gte ne compare que des valeurs de même famille de types (ici les nombres). { annee: { $type: "string" } } ne trouve que « Film inconnu ». La liste des noms de types ($type: "int", "double", "date"...) est en annexe.

Penser à recharger les films (script de la diapo 21) avant la suite.

C'est l'exercice 3 : une consigne qui dit « enregistré à null (le champ existe et vaut null) » appelle une seule de ces écritures.
-->

---

<!-- header: Partie 2 · calculer -->

<!-- _class: lead -->
<!-- _header: "" -->

# Partie 2 - 🧮 Calculer

<div class="vignette"><img src="assets/illustrations/s3-p2.jpg" alt="Illustration : un jeune clerc fait glisser un cadre de bois, large de trois registres, le long d'une étagère de registres identiques ; un boulier attend sur la table."></div>

<style scoped>
.g2 { margin-top: 1.6rem; font-size: 0.8em; align-items: stretch; }
.g2 p { margin: 0.4em 0; }
.box { margin-top: 1.4rem; }
</style>

Pour chaque film : combien de notes, quel rang dans son année ? Et la tendance, mois après mois ?

<div class="box" style="font-size: 0.85em;">

**Retour au pipeline d'agrégation** du début de séance : la partie 1 filtrait avec `find`, la partie 2 **calcule** avec `aggregate`, une étape après l'autre.

</div>

<div class="g2">
<div class="carte">
<b class="t">Déjà vu</b>
<p><code>&#36;match</code> · <code>&#36;unwind</code> · <code>&#36;group</code> · <code>&#36;project</code> · <code>&#36;sort</code> · <code>&#36;limit</code></p>
</div>
<div class="carte vert">
<b class="t">Nouveau</b>
<p><code>&#36;addFields</code> : ajouter un calcul<br><code>&#36;setWindowFields</code> : calculer sans regrouper<br><code>window</code> : une fenêtre qui avance · <code>&#36;dateTrunc</code> : le mois d'une date</p>
</div>
</div>

<!--
(20 s)

Même titre que la partie 2 de l'énoncé (ex. 4 à 6) : $addFields et fenêtres. Le dire à voix haute : on quitte find (partie 1) et on revient au pipeline d'agrégation du début de séance, avec la même lecture, étape par étape, en comptant les documents qui entrent et qui sortent.
-->

---

<p class="etiquette">🎯 Question 3 · notes par film · 4 → 4 documents</p>

## Ajouter un calcul sans perdre les champs : `$addFields`

<style scoped>
.warn pre { margin: 0.25em 0 0; font-size: 0.8em; }
.warn p { margin: 0; }
</style>

<p class="petit" style="margin: 0 0 0.2rem;"><b>Ce qu'on veut</b> : le nombre de notes de chaque film, sans perdre ses autres champs.</p>

<img src="assets/schemas/s3-addfields.svg" alt="Le film Chihiro avant et après $addFields: { nb_notes: { $size: &quot;$notes&quot; } }. L'expression &quot;$notes&quot; donne la valeur du champ notes, un tableau de 2 documents ; $size donne sa taille, 2. Après l'étape, les champs du film sont toujours là, et nb_notes: 2 est ajouté à la fin." style="display:block; width:100%; margin:0 auto;">

<div class="dense">

```js
db.films.aggregate([
  { $addFields: { nb_notes: { $size: "$notes" } } },     // étape 1 : 4 → 4, un champ de plus
  { $project: { _id: 0, titre: 1, nb_notes: 1 } },       // étape 2 : 4 → 4, deux champs
  { $sort: { titre: 1 } } ])                             // étape 3 : 4 → 4, triés
// { titre: 'Amélie Poulain', nb_notes: 0 }        { titre: 'La Haine', nb_notes: 2 }
// { titre: 'Le Voyage de Chihiro', nb_notes: 2 }  { titre: 'Les Glaneurs et la Glaneuse', nb_notes: 1 }
```

</div>

<div class="warn" style="margin-top: 0.4rem; font-size: 0.78em; padding-top: 0.5em; padding-bottom: 0.5em;">

**Piège : `$project` d'abord.** Il ne garde que les champs qu'il cite : `notes` a disparu, et `$size` échoue.

```text
[ { $project: { titre: 1 } }, { $addFields: { nb_notes: { $size: "$notes" } } } ]
// MongoServerError: … $size must be an array, but was of type: missing
```

</div>

<!--
(1 min)

Le besoin : on veut le nombre de notes de chaque film, sans perdre ses autres champs. Première étape nouvelle du pipeline : $addFields, lu sur le schéma (avant, après), puis dans un pipeline de trois étapes, avec ce que chaque étape fait aux documents (4 → 4 à chaque fois : rien n'est filtré ni regroupé). Le piège ensuite : le réflexe $project choisit les champs ; placé avant, il retire notes, et le calcul échoue. Erreur obtenue sur MongoDB 9.0.4 (message complet : « Executor error during aggregate command on namespace: tp2.films :: caused by :: The argument to $size must be an array, but was of type: missing »).

$addFields ajoute (ou remplace) des champs et garde tous les autres, qui restent disponibles pour les étapes suivantes (un $match, un $sort...). En SQL : SELECT *, … plutôt que SELECT titre, …. Le $project vient après le calcul.

Résultat obtenu sur MongoDB 9.0.4. L'énoncé montre le même exemple, avec annee dans la projection.

$avg et $size calculent sur le tableau d'un document, comme dans le $project de la variante B du rattrapage (« Par document ou par groupe ? »). L'exercice 4 utilise $addFields, puis un filtre sur un champ calculé : ne pas en dire plus.
-->

---

<p class="etiquette">🎯 Question 4 · chaque source · 4 → 5 → 5 documents</p>

## Regrouper deux fois : où est passée la source ?

<style scoped>
.cols pre { margin: 0; }
.cols p.etiquette { margin-top: 0; }
.cols > div { display: flex; flex-direction: column; }
.cols > div > pre { flex: 1; }
table { display: table; width: 100%; font-size: 0.72em; margin: 0; }
td:nth-child(2) { text-align: center; font-weight: bold; color: var(--violet); }
</style>

<div class="box" style="font-size: 0.8em;">

**Ce qu'on veut**, pour la presse et pour le public : combien d'années de sortie sont notées, et la meilleure moyenne d'une année. Il faut **deux regroupements** : par source et par année, puis par source.

</div>

<div class="cols egal">
<div>
<p class="etiquette">Premier regroupement : par source et par année</p>

```js
db.films.aggregate([
  { $unwind: "$notes" },                 // 4 → 5
  { $group: {                            // 5 → 5
      _id: { source: "$notes.source",
             annee: "$annee" },
      moyenne: { $avg: "$notes.note" } } }
])
```

</div>
<div>
<p class="etiquette">Ce qui en sort : 5 documents</p>

```js
{ _id: { source: 'presse', annee: 1995 }, moyenne: 5 }
{ _id: { source: 'presse', annee: 2000 }, moyenne: 4 }
{ _id: { source: 'presse', annee: 2001 }, moyenne: 5 }
{ _id: { source: 'public', annee: 1995 }, moyenne: 2 }
{ _id: { source: 'public', annee: 2001 }, moyenne: 4 }
```

</div>
</div>

<div class="cols egal">
<div>
<p class="etiquette">Second regroupement, par source : quelle clé ?</p>

```js
{ $group: { _id: /* ? */,
            nb_annees: { $sum: 1 },
            meilleure: { $max: "$moyenne" } } }
```

</div>
<div style="justify-content: flex-end;">
<p class="etiquette">Que rend chacune ?</p>

| `_id` | Prédiction |
|---|---|
| `"$source"` | ? |
| `"$_id.source"` | ? |

</div>
</div>

<!--
(1 min)

Prédiction de la partie 2 : l'erreur de référence, la plus fréquente (lire la forme du document qui sort de l'étape, comme au rattrapage). Lire d'abord l'objectif, puis faire regarder la colonne de droite : chaque document qui sort n'a que deux champs, _id et moyenne ; source est rangé dans _id. Après le premier $group, il n'y a plus de champ source : il est dans _id. Compte des documents : 4 films, 5 après $unwind (une note chacun), 5 groupes (presse 1995, 2000, 2001 ; public 1995, 2001).

Résultat obtenu sur MongoDB 9.0.4. Laisser répondre : beaucoup choisissent "$source", et pensent qu'une erreur sera levée.
-->

---

<p class="etiquette">🎯 Question 4 · chaque source · 5 → 2 documents</p>

## Regrouper deux fois : la source est dans `_id`<span id="ancre-regrouper-id"></span>

<style scoped>
.cols pre { margin: 0; }
.cols p.etiquette { margin-top: 0; }
.cols p.petit { margin: 0.5em 0 0; font-size: 0.8em; }
.carte { font-size: 0.85em; }
.carte b.t { font-size: 1em; }
.carte pre { font-size: 1.15em; margin-top: 0.4em; }
.reponse table { display: table; width: 100%; font-size: 0.72em; margin: 0; }
.reponse td:nth-child(2), .reponse td:nth-child(3), .reponse th:nth-child(2), .reponse th:nth-child(3) { text-align: center; }
</style>

<div class="cols" style="align-items: stretch;">
<div class="carte vert" style="margin: 0;">
<b class="t">✅ <code>_id: "&#36;_id.source"</code> : 2 groupes</b>

```js
{ $group: { _id: "$_id.source",
    nb_annees: { $sum: 1 },
    meilleure: { $max: "$moyenne" } } },
{ $sort: { _id: 1 } }
// { _id: 'presse', nb_annees: 3, meilleure: 5 }
// { _id: 'public', nb_annees: 2, meilleure: 4 }
```

</div>
<div class="carte rouge" style="margin: 0;">
<b class="t">❌ <code>_id: "&#36;source"</code> : un seul groupe</b>

```js
{ $group: { _id: "$source", … } }
// { _id: null, nb_annees: 5, meilleure: 5 }
```

<p class="petit">Aucun document n'a de champ <code>source</code> : tous ont la même clé, « absente », d'où <b>un seul</b> groupe. Et <b>aucune erreur</b>.</p>

</div>
</div>

<p class="etiquette" style="margin-top: 0.7rem;">La réponse pour le tableau de bord</p>

<div class="reponse">

| source | années de sortie notées | meilleure moyenne d'une année |
|---|---|---|
| presse | 3 | 5 |
| public | 2 | 4 |

</div>

<div class="bandeau" style="margin-top: 0.7rem; font-size: 0.85em;">

Après un `$group`, **la clé est rangée dans `_id`** : l'étape suivante lit `"$_id.source"`.

</div>

<p class="renvoi">En annexe : <a href="#ancre-annexe-champs" style="white-space: nowrap;">quels champs, combien de documents</a>.</p>

<!--
(50 s)

Les deux sorties ont été obtenues sur MongoDB 9.0.4, avec le pipeline de la diapo précédente sans son $sort, suivi de ce second $group puis de { $sort: { _id: 1 } }. Avec "$_id.source" : la presse a noté 3 années de sortie, meilleure moyenne 5 ; le public 2, meilleure moyenne 4. Avec "$source" : un seul groupe, _id: null, qui mélange les 5 documents, sans erreur ni avertissement.

Un $group renomme tout : sa clé devient _id, comme "$_id" en début de séance (« renommer et arrondir »). Le schéma « quels champs, combien de documents » ($project ou $addFields, $group ou $setWindowFields) est en annexe.

La clé à plusieurs champs a été vue en début de séance (diapo 11, « Garder l'étage de chaque pièce ») : ici, on en lit un champ après le $group. Un _id composé sert aussi à l'exercice 5 (le TIP de l'énoncé le décrit en mots) : ne pas en dire plus.
-->

---

<!-- _class: aere -->

<p class="etiquette">🎯 Question 5 · rang dans l'année · 4 → 3 documents</p>

## Le rang de chaque film dans son année : `$group` ne suffit pas

<style scoped>
.cols pre { margin: 0; }
.cols p.etiquette { margin-top: 0; }
.cols > div { display: flex; flex-direction: column; }
.cols > div > pre { flex: 1; }
table { display: table; width: 100%; font-size: 0.72em; margin: 0; }
td:nth-child(2), td:nth-child(3), td:nth-child(4) { text-align: center; }
</style>

<div class="box" style="margin-top: 0; font-size: 0.8em;">

**Ce qu'on veut** : pour chaque film, son **rang** dans son année de sortie, du plus long au plus court. Les **4 films**, chacun avec son rang.

</div>

<div class="cols" style="margin-top: 0.5rem; align-items: stretch;">
<div>
<p class="etiquette">Ce qu'on attend : 4 films</p>

| titre | annee | duree | rang |
|---|---|---|---|
| La Haine | 1995 | 98 | 1 |
| Les Glaneurs et la Glaneuse | 2000 | 82 | 1 |
| Le Voyage de Chihiro | 2001 | 125 | 1 |
| Amélie Poulain | 2001 | 122 | **2** |

</div>
<div>
<p class="etiquette">Le réflexe : un regroupement par année</p>

```js
db.films.aggregate([
  { $group: { _id: "$annee",              // 4 → 3
              plus_long: { $max: "$duree" } } },
  { $sort: { _id: 1 } } ])
// { _id: 1995, plus_long: 98 }
// { _id: 2000, plus_long: 82 }
// { _id: 2001, plus_long: 125 }
```

</div>
</div>

<div class="warn" style="margin-top: 0.6rem; font-size: 0.8em;">

**3 documents au lieu de 4.** Un regroupement **fusionne** les films d'une même année : les titres ont disparu, et Amélie avec eux. Il faut calculer **sur le groupe**, sans fusionner les films.

</div>

<!--
(45 s)

Le besoin d'abord, avec le résultat attendu (exemple de l'énoncé) : 4 films, Amélie 2e de 2001 derrière Chihiro. Le réflexe, un $group par année, rend 3 documents (obtenu sur MongoDB 9.0.4) : le titre a disparu, et Amélie aussi. On veut un calcul sur le groupe sans fusionner les documents : c'est ce que fait la diapo suivante.
-->

---

<!-- _class: aere -->

<p class="etiquette">🎯 Question 5 · rang dans l'année · 4 → 4 documents</p>

## Le rang de chaque film dans son année : `$setWindowFields`<span id="ancre-rang-fenetre"></span>

<p class="petit" style="margin: 0 0 0.2rem;">Une <b>fenêtre</b> calcule sur le groupe <b>sans fusionner</b> les films, en trois temps : partitionner, trier, calculer.</p>

<img src="assets/schemas/s3-fenetre-rang.svg" alt="$setWindowFields en trois temps sur les 4 films. 1, partitionBy: &quot;$annee&quot; : trois groupes, 1995 (La Haine), 2000 (Glaneurs), 2001 (Amélie et Chihiro, dans un ordre quelconque). 2, sortBy: { duree: -1 } : en 2001, Chihiro (125 min) passe avant Amélie (122 min). 3, output: { rang: { $rank: {} } } : chaque film reçoit son rang dans son groupe, La Haine 1, Glaneurs 1, Chihiro 1, Amélie 2. En SQL : RANK() OVER (PARTITION BY annee ORDER BY duree DESC)." style="display:block; width:100%; margin:0.1rem auto 0;">

```js
{ $setWindowFields: { partitionBy: "$annee", sortBy: { duree: -1 },     // 4 → 4
                      output: { rang: { $rank: {} } } } }
```

<p class="petit">Les 4 films ressortent, avec tous leurs champs et <code>rang</code>. Deux ex aequo ont le même rang, puis un rang est sauté (<a href="#ancre-annexe-rangs" style="white-space: nowrap;">en annexe</a> : <code>&#36;denseRank</code>).</p>

<!--
(1 min)

La réponse à la diapo précédente : un calcul sur le groupe, sans fusionner les documents. En SQL, RANK() OVER (PARTITION BY annee ORDER BY duree DESC), les fonctions de fenêtre de R4.03.

Dérouler les trois temps de gauche à droite : partitionBy découpe en groupes (sans lui, un seul groupe), sortBy ordonne chaque groupe (avant le tri, Amélie et Chihiro arrivent dans un ordre quelconque), output nomme le champ ajouté et dit comment le calculer.

Avec { $project: { _id: 0, titre: 1, annee: 1, duree: 1, rang: 1 } } et { $sort: { annee: 1, rang: 1 } } derrière, MongoDB 9.0.4 renvoie : La Haine 1995 98 rang 1, Les Glaneurs et la Glaneuse 2000 82 rang 1, Le Voyage de Chihiro 2001 125 rang 1, Amélie Poulain 2001 122 rang 2 (exemple de l'énoncé). Ajouter un $sort si l'ordre de sortie compte.

L'exercice 5 demande $rank : deux ex aequo ont le même rang.
-->

---

<!-- _class: aere -->

<p class="etiquette">🎯 Question 6 · minutes au catalogue · 4 → 4 documents</p>

## Minutes au catalogue : une fenêtre qui avance<span id="ancre-fenetre-cumul"></span>

<style scoped>
.g2 { gap: 0.8rem; align-items: stretch; font-size: 0.85em; }
.g2 > div { margin: 0; }
.carte pre { margin: 0.3em 0 0; font-size: 0.92em; }
.carte p { margin: 0.4em 0 0; font-size: 0.85em; }
</style>

<div class="box" style="margin-top: 0; font-size: 0.8em;">

**Ce qu'on veut** : à chaque sortie, le total des minutes du catalogue, soit 98, puis 98 + 82 = 180, puis 302, puis 427. Encore `$setWindowFields`, sans partition cette fois : tous les films, dans l'ordre de sortie.

</div>

<div class="g2" style="margin-top: 0.5rem;">
<div class="carte rouge">
<b class="t">❌ Sans <code>window</code> : 427 partout</b>

```js
{ $setWindowFields: {
    sortBy: { annee: 1, titre: 1 },
    output: { duree_cumulee:
      { $sum: "$duree" } } } }
// { annee: 1995, duree: 98, duree_cumulee: 427 }
// { annee: 2000, duree: 82, duree_cumulee: 427 }
// { annee: 2001, duree: 122, duree_cumulee: 427 }
// { annee: 2001, duree: 125, duree_cumulee: 427 }
```

<p><code>&#36;sum</code> additionne <b>toute la partition</b>, ici tous les films.</p>
</div>
<div class="carte vert">
<b class="t">✅ <code>window</code> : du premier film au film courant</b>

```js
{ $setWindowFields: {
    sortBy: { annee: 1, titre: 1 },
    output: { duree_cumulee: {
      $sum: "$duree",
      window: { documents:
        ["unbounded", "current"] } } } } }
// { annee: 1995, duree: 98, duree_cumulee: 98 }
// { annee: 2000, duree: 82, duree_cumulee: 180 }
// { annee: 2001, duree: 122, duree_cumulee: 302 }
// { annee: 2001, duree: 125, duree_cumulee: 427 }
```

<p>Autre fenêtre : <code>[-2, 0]</code>, le film courant et les deux précédents. Le cumul en image : <a href="#ancre-annexe-cumul" style="white-space: nowrap;">en annexe</a>.</p>
</div>
</div>

<!--
(1 min)

Le lien avec la question 5 : la même étape, $setWindowFields, mais sans partitionBy (une seule partition, tous les films) et avec une fenêtre qui avance avec le document courant. Le besoin d'abord : combien de minutes de projection compte le catalogue, à mesure que les films sortent ?

À gauche, le réflexe : $sum sans window porte sur toute la partition, 427 pour chaque film. À droite, window: { documents: ["unbounded", "current"] } : du premier document (dans l'ordre de sortBy) au document courant, d'où le cumul. Les deux résultats ont été obtenus sur MongoDB 9.0.4, chacun suivi de { $project: { _id: 0, annee: 1, duree: 1, duree_cumulee: 1 } } : la durée de chaque film à côté du cumul fait voir l'addition (l'énoncé garde aussi le titre : { titre: 'La Haine', annee: 1995, duree: 98, duree_cumulee: 98 }...). Dans l'ordre : La Haine, les Glaneurs, Amélie, Chihiro. C'est l'exemple de l'énoncé. documents: [-2, 0] figure dans l'énoncé ; en début de série, la fenêtre contient moins de documents. Le schéma du cumul est en annexe.
-->

---

<!-- _class: aere -->

<p class="etiquette">🎯 Question 7 · notes par mois · 5 → 4 documents</p>

## Notes par mois : regrouper avec `$dateTrunc`

<style scoped>
.carte pre { margin: 0.3em 0 0; font-size: 0.95em; }
.warn p, .carte p { margin: 0.3em 0 0; }
</style>

<div class="box" style="margin-top: 0; font-size: 0.8em; padding-top: 0.5em; padding-bottom: 0.5em;">

**Ce qu'on veut** : le nombre de notes chaque mois. Regroupées sur la date exacte, les notes forment **5 groupes d'une note** : deux notes de janvier, deux jours différents, deux groupes. Il faut regrouper sur **le mois**.

</div>

<div class="carte vert" style="margin-top: 0.5rem; font-size: 0.85em;">
<b class="t">✅ <code>&#36;dateTrunc</code> ramène chaque date au 1<sup>er</sup> de son mois : un groupe par mois</b>

```js
{ $unwind: "$notes" },                            // 4 → 5
{ $group: { _id: { $dateTrunc:                    // 5 → 4
              { date: "$notes.date", unit: "month" } },
            nb: { $sum: 1 } } },
{ $sort: { _id: 1 } }
// { _id: ISODate('2026-01-01T00:00:00.000Z'), nb: 2 }
// { _id: ISODate('2026-02-01T00:00:00.000Z'), nb: 1 }
// { _id: ISODate('2026-03-01T00:00:00.000Z'), nb: 1 }
// { _id: ISODate('2026-04-01T00:00:00.000Z'), nb: 1 }
```

</div>

<!--
(1 min)

Le lien avec la question 6 : après le fil des sorties, le fil des notes. Et avec la question 4 : c'est un $group, mais sur une clé calculée. Le besoin : combien de notes chaque mois ?

En haut, le réflexe : un $group sur la date exacte donne un groupe par jour, 5 groupes d'une note ; avec $unwind avant et { $sort: { _id: 1 } } après, MongoDB 9.0.4 renvoie { _id: ISODate('2026-01-14T00:00:00.000Z'), nb: 1 }, puis 2026-01-28, 2026-02-09, 2026-03-02 et 2026-04-20, chacun nb: 1. En bas, $dateTrunc calcule, pour chaque note, le premier jour de son mois (unit: "month" ; aussi "week", "year"...), et devient la clé du $group : un groupe par mois. Les deux résultats ont été obtenus sur MongoDB 9.0.4.

L'exercice 6 a besoin de $dateTrunc et d'une fenêtre, sur une autre question : ne pas en dire plus, et ne pas assembler les deux briques devant la salle.
-->

---

<!-- header: Partie 3 · joindre et résumer -->

<!-- _class: lead -->
<!-- _header: "" -->

# Partie 3 - 🔗 Joindre, classer, résumer

<div class="vignette"><img src="assets/illustrations/s3-p3.jpg" alt="Illustration : deux tours d'archives reliées par une passerelle couverte, qu'un clerc traverse un dossier à la main ; au premier plan, trois paniers rangent les rouleaux par longueur."></div>

<style scoped>
.g2 { margin-top: 1.6rem; font-size: 0.8em; align-items: stretch; }
.g2 p { margin: 0.4em 0; }
.box { margin-top: 1.4rem; }
</style>

De quel pays sont les réalisateurs ? Combien de films courts, moyens, longs ? Et tout le tableau de bord en une requête ?


<div class="box" style="font-size: 0.85em;">

**Toujours dans le pipeline** : la partie 2 calculait sur chaque film ; la partie 3 va chercher dans une **autre collection**, range en **tranches**, et fait **plusieurs résumés** à la fois.

</div>

<div class="g2">
<div class="carte">
<b class="t">Déjà vu</b>
<p><code>&#36;match</code> · <code>&#36;unwind</code> · <code>&#36;group</code> · <code>&#36;project</code> · <code>&#36;sort</code> · <code>&#36;addFields</code> · <code>&#36;setWindowFields</code></p>
</div>
<div class="carte vert">
<b class="t">Nouvelles étapes</b>
<p><code>&#36;lookup</code> : joindre une autre collection<br><code>&#36;bucket</code> : ranger par tranches<br><code>&#36;facet</code> : plusieurs résumés en une requête</p>
</div>
</div>

<!--
(20 s)

Même titre que la partie 3 de l'énoncé (ex. 7 à 9) : les briques d'un tableau de bord.
-->

---

<p class="etiquette">🎯 Question 8 · pays du réalisateur · 4 → 4 documents</p>

## Pays du réalisateur : `$lookup` le range dans un tableau

<p class="petit" style="margin: 0 0 0.1rem;"><b>Ce qu'on veut</b> : le pays du réalisateur de chaque film, rangé dans une <b>autre collection</b>.</p>

<img src="assets/schemas/s3-lookup.svg" alt="Mécanisme de $lookup: { from: &quot;realisateurs&quot;, localField: &quot;realisateur&quot;, foreignField: &quot;nom&quot;, as: &quot;r&quot; }, sur deux films. 1, la valeur du champ realisateur du film est comparée au champ nom de chaque document de realisateurs ; 2, les documents égaux sont rangés dans le tableau r, ajouté au film. Le Voyage de Chihiro, &quot;Miyazaki&quot; : r contient { nom: &quot;Miyazaki&quot;, pays: &quot;Japon&quot; }. La Haine, &quot;Kassovitz&quot; : aucun nom égal, r est vide. r reçoit 0, 1 ou plusieurs documents, toujours dans un tableau." style="display:block; width:100%; margin:0.2rem auto 0;">

<style scoped>
.g2 { gap: 0.8rem; margin-top: 0.7rem; align-items: stretch; font-size: 0.82em; }
.carte { padding-bottom: 0.5em; }
.g2 > div { margin: 0; }
.g2 p { margin: 0.2em 0 0; }
.g2 pre { margin: 0.3em 0 0; font-size: 1.05em; }
</style>

<div class="g2">
<div class="carte">
<b class="t">En SQL : un <code>LEFT OUTER JOIN</code></b>
<p>Le film sans réalisateur trouvé <b>reste</b>, avec un tableau vide.</p>
</div>
<div class="carte orange">
<b class="t"><code>r</code> est toujours un tableau</b>

```js
"$r.pays"   // ["France"], pas "France"
```

</div>
</div>

<!--
(1 min 5)

Rappel oral, une phrase : critère de S2, « données modifiées souvent, indépendamment du document parent » → référencer (tableau des critères de l'énoncé du TP1, « Modéliser la médiathèque » ; le TP3 y revient). Le pays d'un réalisateur est écrit une fois, dans realisateurs (diapo 21) : $lookup le recolle au moment de la requête.

Dérouler le schéma en suivant les numéros : la valeur de localField (realisateur), la comparaison avec foreignField (nom) de chaque document de from, le tableau as. MongoDB ne vérifie pas la « clé étrangère » : Kassovitz n'a pas de document dans realisateurs.

Même avec un seul document trouvé, r est un tableau : $lookup ne sait pas d'avance combien il en trouvera (deux réalisateurs du même nom donneraient deux documents). Vérifié sur MongoDB 9.0.4 : avec { $project: { _id: 0, titre: 1, "r.nom": 1, "r.pays": 1 } }, Amélie donne r: [ { nom: 'Jeunet', pays: 'France' } ], La Haine r: [] ; { $concat: ["$titre", " (", "$r.pays", ")"] } fait échouer l'agrégation avec « $concat supports only strings ».

Dans le TP, la population de chaque borough est rangée à part, dans boroughs (exercice 7).
-->

---

<p class="etiquette">🎯 Question 8 · pays du réalisateur · 4 → 3 documents</p>

## Pays du réalisateur : `$unwind` le sort du tableau

<style scoped>
table { display: table; width: 100%; font-size: 0.72em; }
</style>

<p class="petit" style="margin: 0 0 0.4rem;">Pour sortir le pays du tableau, on déroule <code>r</code>, comme les mesures des capteurs : un document par élément. Le pays devient une valeur, <code>'France'</code>, et La Haine, dont <code>r</code> est vide, <b>disparaît</b>.</p>

<div class="cols" style="grid-template-columns: 1fr 1fr; align-items: start;">
<div class="dense">

```js
db.films.aggregate([
  { $lookup: { from: "realisateurs",
      localField: "realisateur",
      foreignField: "nom", as: "r" } },
  { $unwind: "$r" },
  { $project: { _id: 0, titre: 1,
                pays: "$r.pays" } },
  { $sort: { titre: 1 } }
])
// { titre: 'Amélie Poulain', pays: 'France' }
// { titre: 'Le Voyage de Chihiro', pays: 'Japon' }
// { titre: 'Les Glaneurs et la Glaneuse',
//   pays: 'France' }
```

</div>
<div>

| Film | `r` | après `$unwind` |
|---|---|---|
| Amélie | Jeunet | gardé |
| La Haine | `[]` | **retiré** |
| Chihiro | Miyazaki | gardé |
| Glaneurs | Varda | gardé |

<p class="petit"><b>3 films</b> : comme un <code>INNER JOIN</code>. Avec <code>preserveNullAndEmptyArrays: true</code>, La Haine revient, sans <code>pays</code>.</p>

</div>
</div>

<div class="warn" style="font-size: 0.78em; margin-top: 0.5rem; padding-top: 0.5em; padding-bottom: 0.5em;">

`$lookup` cherche dans `from` **pour chaque document** qui lui arrive. S'il suffit d'une valeur par groupe, **regrouper d'abord**, joindre ensuite : une recherche par groupe, au lieu d'une par document.

</div>

<!--
(45 s)

Le lien avec la diapo précédente : r est un tableau, "$r.pays" aussi ; $unwind en sort la valeur. Le $unwind du TP1 : un document par élément du tableau. Ici r contient au plus un document, donc $unwind « sort » la valeur du tableau ; un tableau vide ne donne rien, d'où la disparition de La Haine.

Vérifié sur MongoDB 9.0.4 : le résultat affiché ; avec { $unwind: { path: "$r", preserveNullAndEmptyArrays: true } }, La Haine revient sans champ pays (LEFT OUTER JOIN).

Le dernier encadré est l'idée du TIP de l'exercice 7, sans ses chiffres : ne pas donner le nombre de groupes ni de restaurants. Le borough « Missing » n'a pas de correspondance dans boroughs : il disparaît au $unwind, comme La Haine.
-->

---

<p class="etiquette">🎯 Question 9 · courts, moyens, longs · 4 → 3 documents</p>

## Courts, moyens, longs : ranger chaque film dans une tranche<span id="ancre-tranches"></span>

<div class="box" style="margin-top: 0; font-size: 0.8em;">

**Ce qu'on veut** : combien de films courts (moins de 90 min), moyens (de 90 à 119), longs (120 et plus) ? Le réflexe, un `$group` sur `duree`, fait un groupe par durée **exacte** : 4 groupes d'un film.

</div>

<p class="etiquette" style="margin-top: 0.5rem;">Avec <code>&#36;bucket</code> : des bornes découpent les durées en tranches</p>

<img src="assets/schemas/s3-bucket.svg" alt="Mécanisme de $bucket: { groupBy: &quot;$duree&quot;, boundaries: [0, 90, 120], default: &quot;long&quot;, output: { nb: { $sum: 1 } } }. Les bornes découpent l'axe des durées en deux tranches, de 0 inclus à 90 exclu et de 90 inclus à 120 exclu ; default reçoit le reste. Les Glaneurs, 82 minutes, tombent dans la tranche de 0 à 90 ; La Haine, 98, dans celle de 90 à 120 ; Amélie, 122, et Chihiro, 125, dans default. En sortie, un document par tranche : { _id: 0, nb: 1 }, { _id: 90, nb: 1 }, { _id: &quot;long&quot;, nb: 2 } ; l'_id est la borne basse, ou la valeur de default." style="display:block; width:100%; margin:0 auto;">

<div class="dense">

```js
db.films.aggregate([ { $bucket: { groupBy: "$duree", boundaries: [0, 90, 120],
                                  default: "long", output: { nb: { $sum: 1 } } } } ])
// { _id: 0, nb: 1 }, { _id: 90, nb: 1 }, { _id: 'long', nb: 2 }
```

</div>

<p class="petit">Borne <b>basse incluse</b>, borne <b>haute exclue</b> : « de 90 à 119 min » s'écrit avec 90 et 120. Les autres règles, et compter sans <code>&#36;bucket</code> : <a href="#ancre-annexe-bucket">en annexe</a>, <a href="#ancre-annexe-cond" style="white-space: nowrap;">et ici</a>.</p>

<!--
(1 min)

Le besoin : combien de films courts (moins de 90 min), moyens, longs (120 min et plus) ? Un $group sur la durée exacte donne un groupe par valeur (vérifié sur MongoDB 9.0.4 : 4 groupes d'un film) ; le comptage par $sum et $cond, une expression par tranche, est en annexe. Lire le schéma de haut en bas : les bornes découpent l'axe, chaque film tombe dans une tranche, chaque tranche donne un document. Les bornes et la valeur de default, en ambre, sont écrites dans la requête ; elles deviennent les _id. En SQL, il faudrait un GROUP BY sur un CASE WHEN.

Résultat réel sur MongoDB 9.0.4 : { _id: 0, nb: 1 }, { _id: 90, nb: 1 }, { _id: 'long', nb: 2 }. Sur une collection d'essai, un film de 90 min va dans la tranche 90, un film de 120 min dans default.

Règles en annexe : une tranche vide n'apparaît pas ; sans default, un document hors bornes fait échouer la requête ; sans output, un seul champ count ; groupBy accepte une expression. Prépare l'exercice 8, sans en donner les bornes.
-->

---

<p class="etiquette">🎯 Question 10 · écran d'accueil · 4 → 1 document</p>

## Écran d'accueil : plusieurs résumés en une requête<span id="ancre-facet"></span>

<div class="box" style="margin-top: 0; font-size: 0.8em; padding-top: 0.5em; padding-bottom: 0.5em;">

**Ce qu'on veut** : le nombre de films par année **et** le film le plus long, en **une seule** requête.

</div>

<p class="etiquette" style="margin-top: 0.4rem; margin-bottom: 0;">Avec <code>&#36;facet</code> : un sous-pipeline par résumé, un seul document en sortie</p>

<img src="assets/schemas/s3-facet.svg" alt="Mécanisme de $facet sur les 4 films. Le $facet donne une copie des 4 films à chacune de ses deux facettes. par_annee applique $group par année puis $sort ; plus_long applique $sort par durée décroissante, $limit 1, puis $project du titre. En sortie, un seul document, un champ par facette, chacun un tableau : par_annee vaut [ { _id: 1995, nb: 1 }, { _id: 2000, nb: 1 }, { _id: 2001, nb: 2 } ] et plus_long vaut [ { titre: 'Le Voyage de Chihiro' } ]." style="display:block; width:100%; margin:0 auto;">

<div class="dense">

```js
db.films.aggregate([ { $facet: {
    par_annee: [ { $group: { _id: "$annee", nb: { $sum: 1 } } },
                 { $sort: { _id: 1 } } ],
    plus_long: [ { $sort: { duree: -1 } }, { $limit: 1 },
                 { $project: { _id: 0, titre: 1 } } ] } } ])   // → le document du schéma
```

</div>

<p class="petit" style="margin-top: 0.2rem;">Chaque facette est un <b>tableau</b>, même avec un seul film. Pour en tirer les valeurs dans l'étape suivante : <a href="#ancre-annexe-facet">en annexe</a>.</p>

<!--
(1 min 10)

Le besoin d'abord : un écran d'accueil affiche plusieurs chiffres calculés sur les mêmes données ; deux requêtes, ce seraient deux allers-retours vers la base. $facet lance plusieurs sous-pipelines sur les mêmes documents et rend un seul document : un champ par facette, chacun un tableau.

Le schéma montre le $facet seul, sur les 4 films (exemple de l'énoncé : par_annee 1995, 2000, 2001 ; plus_long Chihiro). Chaque facette reçoit sa copie des documents : le $sort et le $limit de plus_long n'enlèvent rien à par_annee.

Le code est celui du schéma, résultat obtenu sur MongoDB 9.0.4 (le même que l'annexe « Lire le résultat d'un $facet »).

À dire à l'oral, sans l'écrire à l'écran : un filtre commun à toutes les facettes se place avant le $facet. Exemple vérifié sur 9.0.4 : avec { $match: { annee: { $gte: 2000 } } } avant, La Haine est retirée une seule fois, et le résultat devient { par_annee: [ { _id: 2000, nb: 1 }, { _id: 2001, nb: 2 } ], plus_long: [ { titre: 'Le Voyage de Chihiro', duree: 125 } ] } (avec duree dans la projection). Un $match placé dans chaque facette filtrerait tous les films dans chaque facette, sans index. Vérifié sur 9.0.4 : avec un index { annee: 1 }, explain() montre un IXSCAN pour le $match placé avant $facet, et un COLLSCAN (les 4 films examinés) pour le même $match placé dans une facette ; avec un $match qui ne garde aucun film, le résultat est { par_annee: [], plus_long: [] }. Lire ce document dans une étape suivante, ou en Java : annexe.

Lien avec l'exercice 9, le tableau de bord de Brooklyn : un filtre commun avant $facet (l'énoncé le dit dans son TIP).
-->

---

<!-- header: Partie 4 · indexer -->

<!-- _class: lead -->
<!-- _header: "" -->

# Partie 4 - ⚡ Index

<div class="vignette"><img src="assets/illustrations/s3-p4.jpg" alt="Illustration : guidé par un petit tiroir de fiches, un jeune clerc va droit au bon rayon, pendant qu'au fond un autre clerc, épuisé, lit des piles de livres une à une."></div>

<style scoped>
.g2 { margin-top: 1.6rem; font-size: 0.8em; align-items: stretch; }
.g2 p { margin: 0.4em 0; }
.box { margin-top: 1.4rem; }
</style>

Le tableau de bord rame : comment savoir ce qu'une requête **lit**, et lui éviter de tout lire ?


<div class="box" style="font-size: 0.85em;">

**Même résultat, autre coût** : on ne change plus ce que la requête rend, mais ce qu'elle lit. Sur 4 films, rien n'est lent ; sur les 25 359 restaurants du TP, si.

</div>

<div class="g2">
<div class="carte">
<b class="t">Déjà vu</b>
<p>les requêtes des parties 1 à 3 : <code>find</code>, <code>aggregate</code>, avec leurs filtres et leurs tris</p>
</div>
<div class="carte vert">
<b class="t">Nouveau</b>
<p><code>explain("executionStats")</code> : mesurer ce qui est lu<br><code>createIndex</code> : index simple, puis composé<br>la règle ESR : l'ordre des champs<br>la requête couverte : répondre avec l'index seul</p>
</div>
</div>

<!--
(20 s)

Même titre que la partie 4 de l'énoncé (ex. 10 à 12) : explain() et règle ESR. Deuxième morceau de la question directrice : répondre vite.
-->

---

<p class="etiquette">🎯 Question 11 · mesurer d'abord</p>

## Mesurer d'abord : `explain("executionStats")`<span id="ancre-explain"></span>

<p class="petit" style="margin: 0 0 0.2rem; font-size: 0.8em;">🗽 Sur 4 films, rien n'est lent. Pour cette diapo seulement, on mesure sur les données du TP : les <b>25 359 restaurants de New York</b>, dont 2 338 dans le Bronx. Retour aux films ensuite.</p>

<img src="assets/schemas/s3-explain.svg" alt="Extraits de db.restaurants.find({ borough: &quot;Bronx&quot; }).explain(&quot;executionStats&quot;). Sans index, winningPlan n'a qu'une étape, COLLSCAN ; nReturned 2338, totalKeysExamined 0, totalDocsExamined 25359 : 23 021 documents lus pour rien. Avec l'index { borough: 1 }, winningPlan a pour étape FETCH, dont l'entrée (inputStage) est IXSCAN sur l'index borough_1, exécutée en premier ; nReturned 2338, totalKeysExamined 2338, totalDocsExamined 2338 : aucun document lu pour rien." style="display:block; width:100%; margin:0 auto;">

<div class="dense">

```js
db.restaurants.find({ borough: "Bronx" }).explain("executionStats")   // sans index : à gauche
db.restaurants.createIndex({ borough: 1 })
db.restaurants.find({ borough: "Bronx" }).explain("executionStats")   // avec l'index : à droite
```

</div>

<style scoped>
.g2 > div { padding-top: 0.4em; padding-bottom: 0.4em; margin: 0; }
</style>

<div class="box" style="font-size: 0.76em; margin-top: 0.3rem; padding-top: 0.4em; padding-bottom: 0.4em;">

Un **index** : les valeurs du champ, **triées**, chacune avec l'adresse de son document. `IXSCAN` parcourt l'index, `FETCH` lit les documents pointés.

</div>

<p class="renvoi">En annexe : <a href="#ancre-annexe-index" style="white-space: nowrap;">ce que fait un index, sur les films</a>.</p>

<!--
(1 min 5)

Ici les vraies données, comme dans l'énoncé (Exemple C du playground) : sur 4 films, rien ne se voit ; sur 25 359 restaurants, si. La collection restaurants n'est présentée qu'à la diapo 49, avant « À vous » : la ligne 🗽 sous le titre suffit ici (les 25 359 restaurants de New York du TP, pour cette diapo seulement). Chiffres obtenus sur MongoDB 9.0.4, base tp2 : sans index, COLLSCAN, nReturned 2338, totalKeysExamined 0, totalDocsExamined 25359 ; avec { borough: 1 }, FETCH ← IXSCAN (index borough_1), 2338 partout. Plus de 90 % du travail était perdu sans index.

"executionStats" exécute la requête et compte ; explain() seul ne donne que le plan (vérifié : pas de champ executionStats). Lire le plan de l'intérieur vers l'extérieur : l'étape la plus imbriquée (inputStage) s'exécute en premier. executionTimeMillis varie d'une exécution à l'autre ; les compteurs, non.

Le mécanisme, dessiné sur les films (COLLSCAN contre IXSCAN puis FETCH), est en annexe. createIndex({ borough: 1 }) correspond à CREATE INDEX en SQL. À dire à l'oral : un index coûte de la place et du travail à chaque écriture, et il reste d'un exercice à l'autre. Exemple D du playground : getIndexes() et dropIndexes() ; un index de l'exercice 10 changerait le plan de l'exercice 11. Le correcteur automatique part toujours d'une base sans index. L'exercice 10 demande l'un de ces compteurs (executionStats.totalDocsExamined).
-->

---

<!-- _class: aere -->

<p class="etiquette">🎯 Question 11 · lus contre renvoyés</p>

## Une condition hors de l'index : combien de documents lus ?

<style scoped>
.cols { align-items: stretch; }
.cols p.etiquette { margin-top: 0; }
table { display: table; width: 100%; font-size: 0.74em; margin: 0; }
th, td { white-space: nowrap; }
.cols td, .cols th { padding-top: 0.45em; padding-bottom: 0.45em; }
.predire td, .predire th { text-align: center; }
.predire td { font-weight: bold; }
.predire td:nth-child(n+3) { color: var(--violet); }
.cols pre { margin: 0; }
</style>

<div class="box" style="font-size: 0.8em;">

**Ce qu'on cherche** : l'index ne porte que sur l'année, mais la requête filtre sur l'année **et** le réalisateur. Pour renvoyer un seul film, que lit MongoDB ?

</div>

<div class="cols egal">
<div>
<p class="etiquette">Les 4 films, dans l'ordre de l'index <code>annee</code></p>

| Clé `annee` | Film | `realisateur` |
|---|---|---|
| 1995 | La Haine | Kassovitz |
| 2000 | Les Glaneurs et la Glaneuse | Varda |
| 2001 | Le Voyage de Chihiro | Miyazaki |
| 2001 | Amélie Poulain | Jeunet |

</div>
<div>
<p class="etiquette">La requête</p>

```js
db.films.createIndex({ annee: 1 })
db.films.find({ annee: 2001,
                realisateur: "Jeunet" })
  .explain("executionStats")
  .executionStats
```

</div>
</div>

<div class="predire">

| Compteur | `nReturned` (renvoyés) | `totalKeysExamined` (clés lues) | `totalDocsExamined` (documents lus) |
|---|---|---|---|
| Prédiction | 1 | ? | ? |

</div>

<!--
(45 s)

Prédiction de la partie 4. Faire lire le tableau de gauche : l'index range les clés dans l'ordre, chacune pointe vers son film ; le réalisateur n'y est pas. Laisser répondre. Réponse fréquente : 1 et 1, « puisqu'un seul film est renvoyé ».
-->

---

<!-- _class: aere -->

<p class="etiquette">🎯 Question 11 · 2 lus pour 1 renvoyé</p>

## Une condition hors de l'index : des documents lus pour rien

<style scoped>
table { display: table; width: 100%; font-size: 0.72em; }
.g2 { gap: 0.8rem; margin-top: 0.6rem; align-items: stretch; font-size: 0.8em; }
.g2 > div { margin: 0; }
.g2 p { margin: 0.2em 0; }
</style>

<p class="petit" style="margin: 0 0 0.3rem;"><b>Réponse</b> : 2 clés lues, 2 documents lus, pour 1 film renvoyé.</p>

| Clé `annee` | Film | `IXSCAN` | document lu, puis test de `realisateur` |
|---|---|---|---|
| 1995 | La Haine | sautée | jamais lu |
| 2000 | Les Glaneurs et la Glaneuse | sautée | jamais lu |
| 2001 | Le Voyage de Chihiro | lue | Miyazaki : **lu pour rien** |
| 2001 | Amélie Poulain | lue | Jeunet : renvoyé |

<div class="g2">
<div class="carte orange">
<b class="t">Pourquoi : l'index ne connaît que l'année</b>
<p>Le réalisateur se vérifie <b>après</b> la lecture du document (<code>FETCH</code>) : chaque clé 2001 coûte une lecture.</p>
</div>
<div class="carte vert">
<b class="t">Le remède : un index composé</b>
<p><code>{ annee: 1, realisateur: 1 }</code> : 1 clé, 1 document, 1 renvoyé. L'ordre de ses champs compte : les deux diapos suivantes.</p>
</div>
</div>

<p class="petit" style="margin-top: 0.5rem;">À l'exercice 10, gardez l'index demandé : c'est ce coût qu'on mesure.</p>

<!--
(50 s)

Réponse à la prédiction : 2 et 2. Vérifié sur MongoDB 9.0.4 : avec { annee: 1 }, plan FETCH ← IXSCAN ; dans l'explain, le filtre { realisateur: { $eq: 'Jeunet' } } est attaché à l'étape FETCH, pas à l'IXSCAN. Avec { annee: 1, realisateur: 1 } : 1 clé, 1 document, 1 renvoyé.

La règle : totalDocsExamined compte les documents pointés par les clés lues, pas les documents renvoyés. Toute condition absente de l'index se vérifie après lecture.

C'est la question posée par l'exercice 10 : pourquoi le nombre de documents examinés n'est pas le nombre de pizzerias du Queens. Ne pas donner le nombre.
-->

---

<p class="etiquette">🎯 Question 11 · l'ordre des champs, 1 : trier</p>

## Ordre des champs d'un index : le tri vient après une égalité

<div class="box" style="margin-top: 0; font-size: 0.8em; padding-top: 0.5em; padding-bottom: 0.5em;">

**Ce qu'on veut** : trier par titre **sans** étape `SORT`, ce tri en mémoire qui charge tous les résultats avant de renvoyer le premier. Rangé par année puis par titre, l'index peut-il donner cet ordre ?

</div>

<img src="assets/schemas/s3-esr.svg" alt="L'index composé { annee: 1, titre: 1 } range ses clés par annee, puis par titre à annee égale : (1995, La Haine), (2000, Les Glaneurs et la Glaneuse), (2001, Amélie Poulain), (2001, Le Voyage de Chihiro). À gauche, une égalité, find({ annee: 2001 }).sort({ titre: 1 }) : les clés 2001 forment un seul bloc, déjà trié par titre ; plan FETCH ← IXSCAN, pas de tri. À droite, un intervalle, find({ annee: { $gte: 2000 } }).sort({ titre: 1 }) : deux blocs, 2000 puis 2001, chacun trié à part ; l'ordre de lecture n'est pas l'ordre des titres ; plan FETCH ← SORT ← IXSCAN, un tri en mémoire." style="display:block; width:100%; margin:0.2rem auto 0;">

<div class="bandeau" style="margin-top: 0.4rem; font-size: 0.8em; padding-top: 0.5em; padding-bottom: 0.5em;">

Après une **égalité**, le champ suivant de l'index est **déjà trié** : pas de `SORT`.<br>Après un **intervalle**, il faut retrier.

</div>

<!--
(50 s)

Le lien avec la diapo précédente : l'index composé ne sert pas qu'à filtrer, il range aussi ses clés dans un ordre ; une requête triée peut en profiter. Les clés sont rangées par le 1er champ, puis par le 2e à valeur égale. Analogie de l'annuaire, rangé par ville puis par nom : les Martin de Marseille sont consécutifs, et déjà rangés par prénom. Mais « toutes les villes de A à M, triées par nom » : chaque ville est rangée à part, il faut tout retrier.

Plans obtenus sur MongoDB 9.0.4, avec les 4 films et le seul index { annee: 1, titre: 1 } : égalité, FETCH ← IXSCAN (2 clés) ; intervalle, FETCH ← SORT ← IXSCAN (3 clés). Mettre titre en premier, { titre: 1, annee: 1 }, supprimerait le SORT mais ferait parcourir toutes les clés : c'est ce compromis que règle la diapo suivante.
-->

---

<p class="etiquette">🎯 Question 11 · l'ordre des champs, 2 : filtrer et trier</p>

## Ordre des champs d'un index : filtrer et trier à la fois

<style scoped>
table { display: table; width: 100%; font-size: 0.7em; }
td:nth-child(1) code, td:nth-child(3) code { white-space: nowrap; }
td code { font-size: 0.95em; }
</style>

<p class="petit" style="margin: 0 0 0.2rem;"><b>Ce qu'on veut</b> : une requête qui filtre par égalité, par intervalle, et qui trie. Dans quel ordre ranger les trois champs dans l'index ?</p>

<p class="centre" style="margin-top: 0;"><code>db.films.find({ annee: 2001, duree: { &#36;gt: 100 } }).sort({ titre: 1 })</code><br><span class="petit"><b style="color: var(--bleu-fonce)">E</b> : <code>annee</code> · <b style="color: var(--vert-mongo)">S</b> : <code>titre</code> · <b style="color: var(--orange-fonce)">R</b> : <code>duree</code></span></p>

| Index essayé | Ordre | Plan obtenu | Clés lues | Pourquoi |
|---|---|---|---|---|
| `{ annee: 1, duree: 1 }` | E R | `SORT ← FETCH ← IXSCAN` | 2 | tri en mémoire |
| `{ annee: 1, duree: 1, titre: 1 }` | E R S | `FETCH ← SORT ← IXSCAN` | 2 | tri en mémoire |
| `{ titre: 1, annee: 1, duree: 1 }` | S E R | `FETCH ← IXSCAN` | **4** | toutes les clés |
| `{ annee: 1, titre: 1, duree: 1 }` | **E S R** | `FETCH ← IXSCAN` | 2 | bloc déjà trié |

<div class="bandeau" style="margin-top: 0.6rem; font-size: 0.8em; text-align: left;">

La règle **ESR** : <b>É</b>galité, puis tri (<i><b>S</b>ort</i>), puis intervalle (<i><b>R</b>ange</i>).<br>**E** isole un seul bloc de clés · **S** vient ensuite, déjà trié dans ce bloc : pas de `SORT` · **R** en dernier, sinon il faut retrier.

</div>

<!--
(1 min)

La synthèse des deux diapos précédentes : l'égalité isole un bloc (diapo « des documents lus pour rien »), le tri vient après l'égalité (diapo précédente), l'intervalle en dernier. SORT charge tous les résultats avant de renvoyer le premier : lent, et limité à 100 Mo en mémoire. La même requête que l'énoncé (partie 4). Chaque ligne : la collection films avec ce seul index, exécutée sur MongoDB 9.0.4 ; plans et compteurs recopiés de explain("executionStats"), 2 documents lus et 2 renvoyés à chaque fois.

- Égalité d'abord : annee = 2001 désigne un seul bloc de clés (2 lues au lieu de 4).
- Tri ensuite : dans ce bloc, les clés sont déjà rangées par titre, pas de SORT.
- Intervalle à la fin : les bornes de l'IXSCAN incluent duree (100, inf] ; avec { annee: 1, titre: 1 } sans duree, le plan est le même (FETCH ← IXSCAN, 2 clés), mais la condition sur duree devient un filtre de FETCH : un film de 2001 trop court serait lu pour rien.
- Ligne 2 : après l'intervalle sur duree, titre n'est plus trié.

memLimit vaut 104857600 octets dans l'étape SORT ; au-delà, le tri passe par le disque. L'exercice 11 applique la règle aux restaurants : ne pas donner l'index.
-->

---

<p class="etiquette">🎯 Question 11 · 0 document lu</p>

## Requête couverte : répondre sans lire aucun document<span id="ancre-couverte"></span>

<style scoped>
.g2 { gap: 0.8rem; margin-top: 0.5rem; align-items: stretch; font-size: 0.72em; }
.g2 > div { margin: 0; }
.g2 p { margin: 0.2em 0; }
</style>

<div class="box" style="margin-top: 0; font-size: 0.8em; padding-top: 0.5em; padding-bottom: 0.5em;">

**Ce qu'on veut** : avec l'index ESR, chaque film renvoyé est encore **lu** (2 lus pour 2 renvoyés). Si l'index contient tous les champs demandés, MongoDB peut répondre avec les **clés seules** : 0 document lu.

</div>

<img src="assets/schemas/s3-couverte.svg" alt="Avec l'index { annee: 1, titre: 1, duree: 1 }, la requête find({ annee: 2001, duree: { $gt: 100 } }, projection).sort({ titre: 1 }) lit la clé (2001, Amélie Poulain, 122). À gauche, projection { _id: 0, titre: 1, duree: 1 } : titre et duree sont pris dans la clé, le résultat se construit sans document ; plan PROJECTION_COVERED ← IXSCAN, totalDocsExamined 0. À droite, projection { titre: 1, duree: 1 } : _id, projeté par défaut, est absent de la clé ; MongoDB lit le document (FETCH) pour le prendre ; plan PROJECTION_SIMPLE ← FETCH ← IXSCAN, totalDocsExamined 2." style="display:block; width:100%; margin:0.3rem auto 0;">

<div class="g2">
<div class="carte vert">
<b class="t">La règle</b>
<p>L'index contient tout ce qui est <b>filtré</b>, <b>trié</b> et <b>projeté</b>. Et <code>_id: 0</code> : <code>_id</code> est projeté par défaut, et il n'est pas dans l'index.</p>
</div>
<div class="carte">
<b class="t">❗ Exercices 11 et 12</b>
<p>Le correcteur automatique lit aussi le <b>plan</b>. Créez l'index, <b>puis</b> la requête, dans la même réponse. Pas de <code>Ctrl+Alt+R</code>.</p>
</div>
</div>

<p class="renvoi">En annexe : <a href="#ancre-annexe-plan" style="white-space: nowrap;">lire un plan, bon ou mauvais signe</a>.</p>

<!--
(1 min 10)

Le besoin, à l'écran : depuis le début de la partie, le meilleur plan lit autant de documents qu'il en renvoie. Peut-on n'en lire aucun ? Oui, si l'index contient tous les champs filtrés, triés et projetés : MongoDB construit le résultat avec les clés. C'est une requête couverte, comme le sommaire d'un livre.

Plans obtenus sur MongoDB 9.0.4 avec le seul index { annee: 1, titre: 1, duree: 1 } : avec { _id: 0, titre: 1, duree: 1 }, PROJECTION_COVERED ← IXSCAN, totalKeysExamined 2, totalDocsExamined 0 ; avec { titre: 1, duree: 1 }, PROJECTION_SIMPLE ← FETCH ← IXSCAN, totalDocsExamined 2. Sans projection du tout, FETCH ← IXSCAN. Pour le vérifier en séance (code exécuté tel quel, points-virgules compris : sans le « ; » après explain, mongosh lit la ligne suivante comme un accès à une propriété), mongosh affiche [ 'PROJECTION_COVERED', 0 ] :

db.films.createIndex({ annee: 1, titre: 1, duree: 1 });
const e = db.films.find({ annee: 2001, duree: { $gt: 100 } }, { _id: 0, titre: 1, duree: 1 })
                  .sort({ titre: 1 }).explain("executionStats");
[e.queryPlanner.winningPlan.stage, e.executionStats.totalDocsExamined]

Le correcteur automatique lit le profileur de MongoDB : il voit le plan réellement exécuté. Le bon résultat obtenu sans l'index demandé vaut 0 aux exercices 11 et 12. Exercice 11 : index utilisé, pas de SORT, documents lus = renvoyés. Exercice 12 : index utilisé, pas de SORT, totalDocsExamined à 0. La grille « bon ou mauvais signe » est en annexe. Ctrl+Alt+R exécuterait tout le playground et créerait tous les index d'un coup ; r510-recharger remet la base à zéro.
-->

---

<!-- header: Séance 3 · premier temps -->

## À retenir : la grille remplie

<style scoped>
table { display: table; width: 100%; font-size: 0.6em; }
td:nth-child(1), td:nth-child(4) { text-align: center; }
</style>

| N° | Question | Étape | Entrent → sortent | À retenir |
|---|---|---|---|---|
| 1 | Presse contre public | `$expr` | 4 → 2 | dans un filtre, `"$b"` est une chaîne |
| 2 | Fiches mal saisies | `$type`, `$exists` | 6 → 2 ou 1 | `null` trouve aussi l'absent |
| 3 | Notes par film | `$addFields` | 4 → 4 | ajoute un champ, garde les autres |
| 4 | Chaque source | `$group`, puis `$group` | 4 → 5 → 5 → 2 | la clé est dans `_id` : `"$_id.source"` |
| 5 | Rang dans l'année | `$setWindowFields` | 4 → 4 | `$group` aurait fusionné : 4 → 3 |
| 6 | Minutes au catalogue | `window` | 4 → 4 | du premier document au courant |
| 7 | Notes par mois | `$dateTrunc` | 5 → 4 | la date ramenée au 1<sup>er</sup> du mois |
| 8 | Pays du réalisateur | `$lookup` | 4 → 4 | un tableau ; `$unwind` ensuite : 4 → 3 |
| 9 | Courts, moyens, longs | `$bucket` | 4 → 3 | borne basse incluse |
| 10 | Écran d'accueil | `$facet` | 4 → 1 | un seul document, un tableau par facette |
| 11 | Pourquoi c'est lent | un index | lus = renvoyés, puis 0 lu | mesurer ; **E**, **S**, **R** ; couverte : `_id: 0` |

<div class="bandeau" style="margin-top: 0.5rem; font-size: 0.8em;">

Le tableau de bord : des questions écrites **étape par étape**, et un index **mesuré**, pas deviné.

</div>

<!--
(50 s)

La grille de la diapo 22, remplie : une ligne par question, avec l'étape qui y répond et le nombre de documents qui entrent et qui sortent. Faire relire la colonne « Entrent → sortent » : elle dit ce que fait chaque étape (filtrer, ajouter un champ, regrouper, résumer). Seule la question 11 se lit autrement : documents lus contre documents renvoyés.

Première moitié de la réponse à la question directrice : quelles questions poser (parties 1 à 3), comment y répondre vite (partie 4). Le troisième morceau, le servir, est l'objet du second temps (partie 6), avec la partie 5 (« où ? »).

Fin du premier temps : enchaîner sur les deux diapos « À vous », puis lancer le travail.
-->

---

<!-- header: Séance 3 · au TP -->

## Au TP : les mêmes questions, sur les restaurants de New York

<div style="margin-top: 0;">

<img src="assets/schemas/s3-donnees.svg" alt="Les trois collections de la base tp2. restaurants, 25 359 documents : address, document imbriqué qui contient coord (longitude, latitude) ; borough ; cuisine ; grades, tableau de documents date, grade, score ; name. neighborhoods, 195 documents : geometry, un Polygon GeoJSON, et name. boroughs, 5 documents : nom et population. Le champ borough des restaurants correspond au champ nom de boroughs ($lookup) ; les coordonnées d'un restaurant tombent dans la geometry d'un quartier ($geoWithin)." style="display:block; width:100%; margin:0.8rem auto 0 auto;">

</div>

<style scoped>
.g3 { gap: 0.8rem; margin-top: 0.8rem; align-items: stretch; font-size: 0.75em; }
.g3 > div { margin: 0; }
.g3 p { margin: 0.2em 0; }
</style>

<div class="g3">
<div class="carte">
<b class="t">Parties 1, 2 et 4</b>
<p><code>restaurants</code> seule : filtrer, calculer, indexer</p>
</div>
<div class="carte">
<b class="t">Partie 3</b>
<p>+ <code>boroughs</code>, rejointe par <code>&#36;lookup</code></p>
</div>
<div class="carte">
<b class="t">Partie 5</b>
<p>+ <code>neighborhoods</code>, par <code>&#36;geoWithin</code></p>
</div>
</div>

<div class="box" style="margin-top: 0.6rem; font-size: 0.85em; padding-top: 0.4em; padding-bottom: 0.4em;"><b>Des données réelles</b>, avec leurs défauts : les repérer fait partie du travail.</div>

<!--
(45 s)

Passage au TP : les questions du cours, posées sur les films, se posent maintenant sur un vrai jeu de données. Un vrai jeu de données, publié par MongoDB : les inspections sanitaires des restaurants de New York (NYC Open Data). Provenance et licences dans data/PROVENANCE.md du dépôt.

Faire lire la structure d'un restaurant : address est un document imbriqué, grades un tableau de documents, rangés de la plus récente à la plus ancienne inspection. Les notes A, B, C correspondent normalement aux scores 0-13, 14-27, 28 et plus.

Les défauts, comptés sur MongoDB 9.0.4 : 738 restaurants sans inspection, 13 scores à null, 51 restaurants au borough « Missing », des noms vides. Ne pas les montrer plus : l'exercice 3 les cherche.

boroughs a été construite pour le TP, avec des chiffres du US Census Bureau (5 documents : _id, le code FIPS ; nom ; comte ; population du recensement 2020 ; superficie_km2) ; elle sert au $lookup de la partie 3. neighborhoods (_id, name, geometry, un Polygon ou un MultiPolygon) sert au géospatial (partie 5). Dans restaurants, restaurant_id est une chaîne, et le score compte des points de pénalité : plus il est bas, mieux c'est. Les défauts à citer si on demande des exemples : restaurants jamais inspectés, scores à null, un borough « Missing ».
-->

---

<!-- header: "" -->

<!-- _class: aere -->

## À vous : la séance 3

<style scoped>
.g2 > div { display: flex; flex-direction: column; gap: 0.6rem; }
.g2 > div > .orange { margin-top: auto; }
</style>

<div class="bandeau" style="font-size: 1em; padding: 0.45rem 1.2rem;">
<a href="https://iutinfoaix-r510.github.io/tp2/">iutinfoaix-r510.github.io/tp2</a> : accepter le TP2, puis <code>r510-recharger</code>
</div>

<div class="g2" style="margin-top: 0.9rem; font-size: 0.78em; grid-template-columns: 1.1fr 1fr; align-items: stretch;">
<div>

1. Mise en place, `./mvnw -q compile` dans <code style="white-space: nowrap">requetes-java/</code> : **15 min**
2. Parties 1 et 2, filtrer et calculer : **50 min**
3. Partie 3, joindre et résumer : **35 min**
4. Partie 4, index : **30 min**
5. Point cours, puis partie 5 : **30 min**
6. **Premier rendu** : `r510-rendre`, **10 min**

<div class="carte orange">
<b class="t">📅 Rendu final du TP2</b>
dimanche 13 décembre 2026, 23&nbsp;h&nbsp;59. Trois rendus au plus.
</div>

</div>
<div>

<div class="carte">
<b class="t">Les points</b>
18 exercices à 5 points, dont 4 en Java : 90 points, 8&nbsp;% de la note.
</div>

<div class="carte">
<b class="t">En autonomie</b>
Partie 6, Java et Javalin (1 h à 1 h 15). Quatre bonus, hors barème.
</div>

<div class="carte">
<b class="t">Base abîmée ?</b>
<code>r510-recharger</code> vide la base <code>tp2</code> et recharge les données.
</div>

</div>
</div>

<!--
(50 s)

Fin du premier temps : diapos 1 à 49 en 41 min 55 (dont le rattrapage, 15 min 40, et les restaurants du TP, diapo 49), plus les deux diapos « À vous » (50 s + 30 s), soit 43 min 15. Second temps (diapos 52 à 62) : 7 min 50.

Trois rendus au plus : fin de séance 3, un rendu intermédiaire facultatif, puis le rendu final au plus tard le dimanche 13 décembre 2026 à 23 h 59. r510-sauver sauvegarde sans noter ; seul r510-rendre déclenche la correction.

Le minutage suppose le premier temps du point cours déjà fait (43 min 15, rattrapage compris) : 15 + 50 + 35 + 30 + 30 + 10 = 2 h 50 de travail, plus le point cours ; il reste un peu moins d'une demi-heure de marge sur les 4 heures (26 min 45, second temps de 7 min 50 compris dans le travail). La partie 6 (exercices 15 à 18) se termine en autonomie ; les diapos 57 à 60 et l'annexe servent de référence. Le bonus 4 ($merge) sera vu au point cours S4.

Lancer ./mvnw -q compile dès la mise en place : le premier lancement télécharge Maven et les dépendances (une à deux minutes).
-->

---

<!-- _class: aere -->

## Nouveau dans ce TP : le tuteur lit votre travail avec vous

<style scoped>
.g3 > .carte { font-size: 0.7em; }
.carte p { margin: 0.3em 0; }
</style>

<div class="g3" style="align-items: stretch;">
<div class="carte vert">
<b class="t">📋 faire-le-point</b>

Lit avec vous la sortie de <code style="white-space: nowrap;">r510-verifier</code>, et vous laisse choisir la suite.

« Fais le point. »

</div>
<div class="carte">
<b class="t">🔧 deboguer-ma-requete</b>

Un exercice ❌ ou 🟡 : vous exécutez étape par étape, et comparez à ce que vous attendiez.

« Aide-moi à déboguer ma requête de l'exercice 6. »

</div>
<div class="carte violet">
<b class="t">🎤 interroge-moi</b>

Un exercice ✅ : c'est **vous** qui l'expliquez. Le meilleur entraînement aux **questions individuelles**.

« Interroge-moi sur ma requête de l'exercice 7. »

</div>
<div class="carte orange">
<b class="t">⚡ lire-mon-explain</b>

Partie 4 : apprendre à lire le plan que vous collez.

« Aide-moi à lire mon explain(). »

</div>
<div class="carte rouge">
<b class="t">☕ lire-une-erreur-java</b>

Partie 6 : où regarder, et ce que dit le message.

« Aide-moi à lire cette erreur de ./mvnw. »

</div>
<div class="carte">
<b class="t">🧪 Vos essais</b>

Dans `essais.mongodb.js`, sur les films. **Jamais sous un <code style="white-space: nowrap;">// Votre réponse :</code>.**

</div>
</div>

<!--
(30 s)

Les skills propres au TP2, en plus de approfondir-une-notion et quiz-thematique (déjà au TP1). Elles se déclenchent sur une demande en langage naturel ; les invites sont celles de l'énoncé (section « Assistance IA »). Aucune n'écrit la requête ni le code Java d'un exercice ; sur un exercice, l'escalade du tuteur continue (explication, documentation, indice sur un autre exemple).

interroge-moi prépare les questions individuelles de la dernière séance du projet : c'est l'étudiant qui explique sa réponse, étape par étape ; en mode « épreuve blanche », le tuteur demande aussi une modification.

Les quiz de fin de partie restent dans l'énoncé (« Fais-moi un quiz sur… »).
-->

---

<!-- header: Partie 5 · localiser -->

<!-- _class: lead -->
<!-- _header: "" -->

# Reprise : partie 5 - 🗺️ Géospatial

<div class="vignette"><img src="assets/illustrations/s3-p5.jpg" alt="Illustration : penché sur un grand plan de la ville, un jeune clerc plante des épingles de laiton et tend un fil rouge autour d'un quartier, une boussole à côté."></div>

<style scoped>
.g2 { margin-top: 1.6rem; font-size: 0.8em; align-items: stretch; }
.g2 p { margin: 0.4em 0; }
.box { margin-top: 1.4rem; }
</style>

Une question de plus au tableau de bord : **où** ?


<div class="box" style="font-size: 0.85em;">

**Second temps de la séance** : la position devient une donnée comme une autre, décrite dans un format standard et interrogée par des opérateurs dédiés.

</div>

<div class="g2">
<div class="carte">
<b class="t">Déjà vu</b>
<p><code>find</code> et ses filtres · notation pointée · les index de la partie 4</p>
</div>
<div class="carte vert">
<b class="t">Nouveau</b>
<p>GeoJSON : <code>Point</code>, <code>Polygon</code><br><code>&#36;geoWithin</code> : les lieux dans une zone<br><code>&#36;geoIntersects</code> : les zones qui touchent un lieu</p>
</div>
</div>

<!--
(20 s)

Début du second temps : à projeter quand la majorité du groupe attaque la partie 5. Diapos 52 à 62, 7 min 50. Même titre que la partie 5 de l'énoncé (ex. 13 et 14).
-->

---

## Où ? D'abord décrire lieux et zones en GeoJSON

<div class="box" style="margin-top: 0; font-size: 0.78em; padding-top: 0.5em; padding-bottom: 0.5em;">

**Ce qu'on veut** : dans quel quartier est un lieu, quels lieux sont dans un quartier. Un quartier n'est pas un rectangle : il faut un format que MongoDB comprend.<br>🧪 Données d'essai : trois lieux et une zone d'Aix-en-Provence, inventés.

</div>

<img src="assets/schemas/s3-geojson.svg" alt="Décrire un lieu en GeoJSON, sur les lieux inventés d'Aix-en-Provence. À gauche, une carte : la longitude en abscisse (x), la latitude en ordonnée (y). La zone Centre est un rectangle, de longitude 5.440 à 5.455 et de latitude 43.525 à 43.535, coins numérotés de 1 à 4. La Mairie est dedans, la Gare juste au sud, l'IUT plus au sud. À droite, les documents : dans lieux, { nom: &quot;Mairie&quot;, position: { type: &quot;Point&quot;, coordinates: [5.4474, 43.5297] } }, la longitude d'abord ; dans zones, { nom: &quot;Centre&quot;, contour: { type: &quot;Polygon&quot;, coordinates: [ [ cinq points ] ] } }, le cinquième point répète le premier." style="display:block; width:100%; margin:0.1rem auto 0;">

<div class="g2" style="margin-top: 0.3rem; align-items: stretch; font-size: 0.85em;">
<div class="box">

Un `type` (`Point`, `Polygon`, `MultiPolygon`) et des `coordinates` en degrés.

</div>
<div class="warn">

**La longitude d'abord**, comme x avant y. Le contour se **referme** : sans le 5<sup>e</sup> point, la requête échoue (*Loop is not closed*).

</div>
</div>

<!--
(1 min)

Le besoin, à l'écran : « dans quel quartier est ce restaurant ? » et « quels restaurants sont dans ce quartier ? ». Pour que MongoDB y réponde, lieux et zones doivent être décrits dans un format qu'il comprend : GeoJSON.

Lire la carte comme un repère : la longitude est l'abscisse (est-ouest), la latitude l'ordonnée (nord-sud). D'où [longitude, latitude], l'inverse de l'habitude « latitude, longitude » des cartes en ligne. Un Polygon est une liste d'anneaux : le premier est le contour, les suivants seraient des trous ; d'où les doubles crochets.

Ce sont les lieux inventés de l'énoncé (partie 5). Script à coller dans essais.mongodb.js pour rejouer les diapos de la partie 5 :

use('tp2');
db.lieux.deleteMany({});
db.lieux.insertMany([
  { nom: "Mairie", position: { type: "Point", coordinates: [5.4474, 43.5297] } },
  { nom: "Gare", position: { type: "Point", coordinates: [5.4458, 43.5236] } },
  { nom: "IUT", position: { type: "Point", coordinates: [5.4401, 43.5141] } }
]);
db.zones.deleteMany({});
db.zones.insertOne({
  nom: "Centre",
  contour: { type: "Polygon", coordinates: [[[5.440, 43.525], [5.455, 43.525], [5.455, 43.535], [5.440, 43.535], [5.440, 43.525]]] }
});
 Vérifié sur MongoDB 9.0.4 : un Polygon sans le 5e point, passé à $geometry, fait échouer la requête (« Loop is not closed, first vertex does not equal last vertex »).

Dans les vraies données : neighborhoods.geometry est un Polygon (168 quartiers) ou un MultiPolygon (27) ; address.coord des restaurants est un couple [longitude, latitude] seul, que MongoDB accepte comme un point.
-->

---

<!-- _class: aere -->

## Interroger les lieux : deux questions inverses

<div class="box" style="margin-top: 0; font-size: 0.78em; padding-top: 0.5em; padding-bottom: 0.5em;">

**Ce qu'on veut** : quels lieux sont dans le Centre ? Et, dans l'autre sens, dans quelle zone est la Mairie ? Un opérateur pour chaque question.

</div>

<img src="assets/schemas/s3-geo.svg" alt="Deux opérateurs, deux questions inverses. À gauche, $geoWithin répond à « quels points sont dans la zone ? » : { position: { $geoWithin: { $geometry: centre } } } sur la collection lieux ; la zone est donnée dans la requête, la position est lue dans chaque document. La Mairie est dedans, retenue ; la Gare et l'IUT sont dehors. À droite, $geoIntersects répond à « quelles zones touchent le point ? » : { contour: { $geoIntersects: { $geometry: point } } } sur la collection zones ; le point est donné dans la requête, le contour est lu dans chaque document. Point de la Mairie : [ { nom: 'Centre' } ] ; point de la Gare : []." style="display:block; width:100%; margin:0.1rem auto 0;">

<div class="box violet" style="font-size: 0.8em; margin-top: 0.4rem;">

❓ **À vous de prédire** : la Mairie écrite `[43.5297, 5.4474]` dans `$geoIntersects`. Erreur, `[]`, ou `Centre` ?

</div>

<!--
(50 s)

Lire le schéma par ses couleurs, comme pour $expr : en bleu, le champ filtré, lu dans chaque document ; en ambre, la forme écrite dans la requête ($geometry). Les rôles s'inversent : à gauche les points sont dans les documents et la zone dans la requête ; à droite, c'est l'inverse. $geoWithin garde les documents entièrement dans la forme ; $geoIntersects, ceux qui ont au moins un point commun avec elle. Un point n'a pas d'intérieur : $geoWithin le refuse dans $geometry (« $within not supported with provided geometry », vérifié sur 9.0.4).

En SQL avec PostGIS : ST_Within et ST_Intersects.

Prédiction de la partie 5 : laisser répondre. Beaucoup attendent une erreur.

Exercice 14 : des points dans une zone. Exercice 13 : la zone d'un point.
-->

---

<!-- _class: aere -->

## Interroger les lieux : la forme vient d'un document<span id="ancre-lieux-forme"></span>

<style scoped>
pre { font-size: 0.88em !important; }
</style>


<p class="petit" style="margin: 0 0 0.3rem;"><b>Réponse</b> : <code>[]</code>, sans erreur, car inversée, la Mairie tombe en Éthiopie. Pour ne pas recopier les coordonnées à la main, on lit la forme dans le document qui la contient.</p>

<div>

```js
// une zone, lue dans zones
const centre = db.zones.findOne({ nom: "Centre" }).contour
db.lieux.find({ position: { $geoWithin: { $geometry: centre } } },
              { _id: 0, nom: 1 })
// [ { nom: 'Mairie' } ]
// un point, lu dans lieux
const gare = db.lieux.findOne({ nom: "Gare" }).position
db.zones.find({ contour: { $geoIntersects: { $geometry: gare } } },
              { _id: 0, nom: 1 })
// []
```

</div>

<p class="renvoi">En annexe : <a href="#ancre-annexe-geo-erreurs">trois erreurs, trois réponses</a>.</p>

<!--
(1 min)

findOne renvoie le document entier : la forme est un de ses champs (.contour, .position). On la range dans une variable, puis on s'en sert dans le filtre : le playground accepte plusieurs instructions, c'est la dernière qui affiche le résultat. Résultats obtenus sur MongoDB 9.0.4.

Réponse à la prédiction : [], sans erreur ; le point existe, ailleurs sur la Terre. Un résultat vide sans message doit faire vérifier l'ordre des coordonnées. Le tableau des trois erreurs (coordonnées inversées, hors bornes, forme sans .contour) est en annexe.

$geoWithin et $geoIntersects fonctionnent sans index ; un index 2dsphere les accélère et devient obligatoire pour $nearSphere (bonus 1).
-->

---

<!-- header: Partie 6 · coder -->

<!-- _class: lead -->
<!-- _header: "" -->

# Partie 6 - ☕ Du shell au code

<div class="vignette"><img src="assets/illustrations/s3-p6.jpg" alt="Illustration : à un guichet de bois, un jeune clerc reçoit une demande glissée par une main et rend une réponse scellée ; une tasse de café fume sur le comptoir."></div>

<style scoped>
.g2 { margin-top: 1.6rem; font-size: 0.8em; align-items: stretch; }
.g2 p { margin: 0.4em 0; }
.box { margin-top: 1.4rem; }
</style>

Comment **servir** le tableau de bord : une URL, une requête Java, une réponse JSON ?


<div class="box" style="font-size: 0.85em;">

**Les mêmes requêtes, depuis Java** : le pilote MongoDB traduit chaque étape du shell en un appel de méthode, et une route Javalin les sert sur une URL.

</div>

<div class="g2">
<div class="carte">
<b class="t">Déjà vu</b>
<p>les requêtes du shell : <code>find</code>, <code>aggregate</code> · Java</p>
</div>
<div class="carte vert">
<b class="t">Nouveau</b>
<p>le pilote : <code>Filters</code>, <code>Aggregates</code>, <code>into(…)</code><br>une route Javalin : URL → requête → statut et JSON</p>
</div>
</div>

<!--
(20 s)

Même titre que la partie 6 de l'énoncé (ex. 15 à 18), faite en autonomie. Troisième morceau de la question directrice : le servir. Les exemples portent sur les films ; ces routes et ces méthodes, écrites pour le cours, ne sont pas dans requetes-java/.
-->

---

## Servir le tableau de bord : du navigateur à la base, et retour

<p class="petit" style="margin: 0 0 0.2rem;"><b>Ce qu'on veut</b> : afficher le tableau de bord dans un navigateur, alors que le navigateur ne parle pas à MongoDB.</p>

<img src="assets/schemas/s3-api-aller-retour.svg" alt="L'aller-retour d'une requête dans le projet, sur les films, en six messages entre quatre acteurs : le navigateur, Javalin, Java avec le pilote MongoDB, et MongoDB. Aller : 1, le navigateur demande GET /api/annees/2001/films ; 2, la route Javalin appelle la méthode Java filmsDeLAnnee(2001) ; 3, le pilote envoie à MongoDB la requête find({ annee: 2001 }). Retour : 4, MongoDB renvoie 2 documents, Amélie et Chihiro ; 5, la méthode rend une List de Document de 2 éléments ; 6, Javalin répond avec le statut 200 et un corps JSON." style="display:block; width:100%; margin:0.1rem auto 0;">

<div class="g2" style="margin-top: 0.3rem; align-items: stretch; font-size: 0.9em;">
<div class="box">

**Javalin** associe une URL à une méthode Java. Le front du projet ne parle jamais à MongoDB : il demande une URL à une **API REST**.

</div>
<div class="box">

Le **pilote** MongoDB envoie depuis Java les requêtes du playground : c'est le JDBC de MongoDB.

</div>
</div>

<!--
(45 s)

Dérouler les six messages : trois à l'aller (traits pleins), trois au retour (pointillés). Suivre la valeur 2001 : elle arrive dans l'URL, devient l'argument de la méthode, puis la valeur du filtre.

Vérifié sur MongoDB 9.0.4, avec mongodb-driver-sync 5.14.0 et Javalin 7.2.4 (les versions de requetes-java/pom.xml) : la route config.routes.get("/api/annees/{annee}/films", ctx -> ctx.json(requetes.filmsDeLAnnee(Integer.parseInt(ctx.pathParam("annee"))))) renvoie exactement le JSON affiché.

Dans le TP : 3 méthodes à écrire dans RequetesRestaurants.java (exercices 15 à 17) et 1 route dans ApiRestaurants.java (exercice 18), vérifiées par le correcteur automatique (r510-verifier). Le projet part d'un squelette Java, Javalin et MongoDB : cette partie en est la première prise en main.
-->

---

<!-- _class: aere -->

## Servir le tableau de bord : un appel Java par étape du shell<span id="ancre-pilote"></span>

<p class="petit" style="margin: 0 0 0.2rem;"><b>Ce qu'on veut</b> : écrire en Java les requêtes du playground, sans rien changer à leur logique.</p>

<div class="cols egal">
<div class="dense" style="display: flex; flex-direction: column;">

<p class="etiquette">find</p>

```java
public List<Document> filmsDeLAnnee(int annee) {
    return films     // MongoCollection<Document>
        .find(Filters.eq("annee", annee))
        .projection(Projections.fields(
            Projections.excludeId(),
            Projections.include("titre", "duree")))
        .sort(Sorts.ascending("titre"))
        .into(new ArrayList<>());
}
// filmsDeLAnnee(2001) renvoie :
// [Document{{titre=Amélie Poulain, duree=122}},
//  Document{{titre=Le Voyage de Chihiro, duree=125}}]
```

</div>
<div class="dense" style="display: flex; flex-direction: column;">

<p class="etiquette">aggregate</p>

```java
films.aggregate(List.of(
    Aggregates.match(Filters.gte("annee", 2000)),
    Aggregates.group("$annee",
        Accumulators.avg("duree_moy", "$duree")),
    Aggregates.sort(Sorts.ascending("_id"))
)).into(new ArrayList<>());
// [Document{{_id=2000, duree_moy=82.0}},
//  Document{{_id=2001, duree_moy=123.5}}]
```

</div>
</div>

<div class="g2" style="align-items: stretch; font-size: 0.9em;">
<div class="warn">

**`find(…)` ne lance rien** : `into(…)` envoie. Le compilateur ne vérifie ni les noms de champs ni les types : `Filters.eq("annee", "2001")` ne trouve **rien**.

</div>
<div class="warn">

**Le `$` compte**, comme en mongosh : `"annee"` **nomme** un champ ; `"$annee"` **lit** sa valeur. Oublié : `group("annee", …)` rend un seul groupe.

</div>
</div>

<p class="renvoi">En annexe : <a href="#ancre-annexe-classes" style="white-space: nowrap;">les classes d'aide</a> · <a href="#ancre-annexe-shell-pilote" style="white-space: nowrap;">du shell au pilote, appel par appel</a>.</p>

<!--
(1 min 15)

Une méthode statique par opérateur : Filters.eq, Projections.include, Sorts.ascending, Aggregates.match... fabrique le document que vous écririez en mongosh (schéma et tableau des correspondances en annexe). Le tableau [ … ] d'un pipeline devient List.of(…), chaque étape { $match: … } un appel Aggregates.match(…). Un org.bson.Document est une Map.

Exécuté sur MongoDB 9.0.4 avec le pilote 5.14.0 : filmsDeLAnnee(2001) renvoie la liste affichée ; getString("titre") sur le premier donne "Amélie Poulain". Le pipeline Java donne les mêmes documents que { $match: { annee: { $gte: 2000 } } }, { $group: { _id: "$annee", duree_moy: { $avg: "$duree" } } }, { $sort: { _id: 1 } } en mongosh ; mongosh affiche 82, Java 82.0 (un double dans les deux cas). find(...) renvoie un FindIterable : rien n'est lu tant qu'on ne le parcourt pas (into, une boucle for). Filters.eq("annee", "2001") renvoie une liste vide : la chaîne "2001" n'est pas le nombre 2001 (partie 1).

Vérifié avec le pilote 5.14.0 : Aggregates.group("annee", Accumulators.avg("duree_moy", "$duree")) renvoie un seul document, { _id: "annee", duree_moy: 106.75 }, sans erreur ; Accumulators.avg("duree_moy", "duree") donne duree_moy null pour chaque année.

Méthode à conseiller pour les exercices 15 à 17 : écrire la requête dans essais.mongodb.js, la vérifier, puis la traduire étape par étape. restaurantsParCuisine, fournie, a la forme de filmsDeLAnnee : c'est le point de départ de l'exercice 15.
-->

---

<!-- _class: aere -->

## Une route Javalin : lire l'URL, choisir le statut<span id="ancre-route"></span>

<p class="petit" style="margin: 0 0 0.3rem;"><b>Ce qu'on veut</b> : une même route pour n'importe quelle durée ou n'importe quel titre. Elle lit l'URL, et répond même quand la demande est mauvaise.</p>

<div class="dense">

```java
config.routes.get("/api/films", ctx -> {                       // GET /api/films?duree_min=120
    int dureeMin = ctx.queryParamAsClass("duree_min", Integer.class).getOrDefault(0);
    ctx.json(requetes.filmsPlusLongsQue(dureeMin));
});
config.routes.get("/api/films/{titre}", ctx -> {               // GET /api/films/La%20Haine
    Document film = requetes.film(ctx.pathParam("titre"));
    if (film == null) {
        ctx.status(404).json(Map.of("message", "aucun film de ce titre"));  // décidé par la route
    } else {
        ctx.json(film);
    }
});
```

</div>

<div class="box violet" style="font-size: 0.8em; margin-top: 0.6rem;">

❓ **À vous de prédire** : quel statut, et quel corps, pour <code style="white-space: nowrap;">/api/films</code> sans paramètre ? pour <code style="white-space: nowrap;">/api/films?duree_min=long</code> ? pour <code style="white-space: nowrap;">/api/films/Titanic</code> ?

</div>

<p class="renvoi">En annexe : <a href="#ancre-annexe-parametres" style="white-space: nowrap;">paramètres de chemin et de requête</a>.</p>

<!--
(50 s)

Deux routes écrites pour le cours. filmsPlusLongsQue(n) est un find sur { duree: { $gte: n } }, trié par durée décroissante ; film(titre) un find(...) avec la projection { _id: 0, titre: 1, annee: 1, realisateur: 1 }, puis first(), qui renvoie null si aucun film n'a ce titre (d'où le corps de La Haine, diapo suivante).

Un paramètre de chemin ({titre}) désigne ce qu'on demande ; un paramètre de requête (?duree_min=) précise la demande et peut manquer. Les deux arrivent en String : queryParamAsClass le convertit, getOrDefault donne la valeur quand il manque.

Prédiction de la partie 6 : laisser répondre. Réponses fréquentes : une erreur sans paramètre, 500 pour « long », 200 avec null pour Titanic.
-->

---

<!-- _class: aere -->

## Une route Javalin : ce qu'elle renvoie, statut et corps<span id="ancre-statuts"></span>

<style scoped>
table { display: table; width: 100%; font-size: 0.74em; }
td code { white-space: nowrap; }
</style>

<p class="petit" style="margin: 0 0 0.3rem;"><b>Réponse</b>, URL par URL :</p>

| URL | Statut | Corps |
|---|---|---|
| `/api/films?duree_min=120` | **200** | Chihiro (125), puis Amélie (122), en JSON |
| `/api/films` | **200** | les 4 films : `duree_min` vaut 0 par défaut |
| `/api/films?duree_min=long` | **400** | conversion refusée par Javalin (`TYPE_CONVERSION_FAILED`) |
| `/api/films/La%20Haine` | **200** | `{"titre":"La Haine","annee":1995,"realisateur":"Kassovitz"}` |
| `/api/films/Titanic` | **404** | `{"message":"aucun film de ce titre"}` |

<div class="warn" style="margin-top: 0.7rem;">

Pour Javalin, une liste vide est une **réponse normale** (200). Le **404** est une décision de la route : `ctx.status(404)` change le statut, `json(…)` écrit le corps.

</div>

<div class="bandeau" style="margin-top: 0.6rem; font-size: 0.85em;">

Dans `requetes-java/` : `./mvnw -q compile exec:java`, puis l'onglet **Ports** (7070) : `/api/sante`

</div>

<p class="renvoi">En annexe : <a href="#ancre-annexe-statuts" style="white-space: nowrap;">les autres statuts</a>.</p>

<!--
(50 s)

Les cinq lignes ont été exécutées avec Javalin 7.2.4 et le pilote 5.14.0 sur MongoDB 9.0.4 : ce sont les réponses obtenues. Corps exact de la première : [{"titre":"Le Voyage de Chihiro","duree":125},{"titre":"Amélie Poulain","duree":122}] ; de la troisième : {"duree_min":[{"message":"TYPE_CONVERSION_FAILED","args":{},"value":"long"}]}.

L'exercice 18 combine ces briques autrement (un paramètre avec valeur par défaut, un 404 décidé par la route) : ne pas en dire plus. Autres statuts (500 d'une exception, 404 d'une route inconnue) : annexe.

Au premier ./mvnw, Maven télécharge ses dépendances (une à deux minutes). Ctrl+C arrête l'API. Une route qui lève une exception répond 500 : relancer sans -q pour voir l'exception.
-->

---

<!-- header: Séance 3 · second temps -->

<!-- _class: aere -->

## À retenir : où, et comment servir

<div class="g2" style="font-size: 0.86em; align-items: stretch;">
<div class="carte">
<b class="t">Où ?</b>

- GeoJSON : **longitude d'abord**, contour refermé.
- Des points dans une zone : `$geoWithin` ; la zone d'un point : `$geoIntersects`.
- La forme vient souvent d'un document : `findOne(…).champ`.
- Un résultat vide sans erreur : vérifier l'ordre des coordonnées.

</div>
<div class="carte">
<b class="t">Servir</b>

- Une étape, un appel : `Filters`, `Aggregates`, `Accumulators`…
- `"$champ"` pour lire une valeur, comme en mongosh.
- `find(…)` prépare, `into(…)` envoie.
- La route lit l'URL et **décide** du statut.

</div>
</div>

<div class="bandeau" style="margin-top: 0.9rem; font-size: 0.82em;">

Le tableau de bord : des questions écrites étape par étape, un index mesuré, et une route qui sert le **JSON**.

</div>

<!--
(30 s)

Fin de la réponse à la question directrice : poser les questions, y répondre vite, le servir. Le projet (S6 à S8) reprend tout cela en Java : $lookup, $facet, index, routes Javalin.
-->

---

<!-- header: "" -->

<!-- _class: lead -->

# Des questions ?

**Sébastien Nedjar** (GA1) · **Leïla Sakli Miled** (GA2)
IUT d'Aix-Marseille, département Informatique

<div style="margin-top: 1.2rem; font-size: 0.85em;">

[iutinfoaix-r510.github.io/tp2](https://iutinfoaix-r510.github.io/tp2/)
sebastien.nedjar@univ-amu.fr · leila.SAKLI@univ-amu.fr

</div>

<div class="bandeau" style="margin-top: 1.6rem; text-align: left; font-size: 0.95em;">

🎯 **Dès maintenant, et d'ici le dimanche 13 décembre, 23&nbsp;h&nbsp;59** : terminez la partie 6 en autonomie, demandez « Interroge-moi » sur vos exercices réussis, puis le rendu final avec <code style="white-space: nowrap;">r510-rendre</code>.

</div>

<!--
(10 s)

Questions sur le cours : en séance, ou par courriel à l'enseignant de son groupe ; pour la partie en autonomie, une issue sur le dépôt syllabus.
-->

---

## Crédits

<div class="petit">

**Ce support** : R5.Real.10, IUT d'Aix-Marseille, sous licence [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.fr). Exemples (films, lieux d'Aix-en-Provence) écrits pour ce cours ; tous exécutés sur MongoDB 9.0.4, le code Java avec le pilote 5.14.0 et Javalin 7.2.4.

**Illustrations** (`assets/illustrations/s3-*.jpg` et `s2-pipelines.jpg`) : générées par IA avec Magnific pour ce cours, dans l'univers de la Greffe-Haute du projet.

**Données du TP** : `sample_restaurants` de MongoDB, issu de *DOHMH New York City Restaurant Inspection Results* (NYC Open Data) ; quartiers *Pediacities NYC Neighborhoods* sous licence [ODC-By 1.0](https://opendatacommons.org/licenses/by/1-0/) ; populations et superficies du US Census Bureau (recensement de 2020). Détail : `data/PROVENANCE.md` du TP2.

**Pour aller plus loin** : [`$expr`](https://www.mongodb.com/docs/manual/reference/operator/query/expr/) · [`$setWindowFields`](https://www.mongodb.com/docs/manual/reference/operator/aggregation/setWindowFields/) · [`$dateTrunc`](https://www.mongodb.com/docs/manual/reference/operator/aggregation/dateTrunc/) · [`$lookup`](https://www.mongodb.com/docs/manual/reference/operator/aggregation/lookup/) · [`$bucket`](https://www.mongodb.com/docs/manual/reference/operator/aggregation/bucket/) · [`$facet`](https://www.mongodb.com/docs/manual/reference/operator/aggregation/facet/) · [résultats d'`explain()`](https://www.mongodb.com/docs/manual/reference/explain-results/) · [règle ESR](https://www.mongodb.com/docs/manual/tutorial/equality-sort-range-guideline/) · [géospatial](https://www.mongodb.com/docs/manual/geospatial-queries/) · [pilote Java](https://www.mongodb.com/docs/drivers/java/sync/current/fundamentals/builders/) · [Javalin](https://javalin.io/documentation)

</div>

<!--
(Hors minutage : diapo de référence.)

Ce support ne reprend aucun contenu de MongoDB for Academia. Pour les étudiants qui consultent les présentations officielles (en anglais, pensées pour Atlas et l'ancien shell) : « Querying Data with Operators and Compound Conditions » traite $expr, « The MongoDB Aggregation Framework » $addFields, « Querying Data with the MongoDB Aggregation Framework » $facet et $bucket. Liens dans le README du dépôt cours.
-->

---

<!-- header: Annexe -->

<!-- _class: lead -->
<!-- _header: "" -->

# Annexe

Référence, non projetée : champs et documents, rangs, fenêtre, index et plans, `$cond` et `$bucket`, `$facet`, pilote Java, routes, types BSON

<!--
(Hors minutage : l'annexe n'est pas projetée. Elle reste dans le PDF et en ligne : l'énoncé du TP2 renvoie aux diapositives pour la partie 6. $merge (bonus 4 du TP2) et $jsonSchema (TP3) sont au point cours S4.)
-->

---

<!-- _class: aere -->

## Quels champs, combien de documents ?<span id="ancre-annexe-champs"></span>

<img src="assets/schemas/s3-champs-documents.svg" alt="Deux questions à se poser à chaque étape. À gauche, quels champs restent : le film Chihiro, avec ses 6 champs, passe dans $project, qui ne garde que les champs cités (titre et nb_notes), ou dans $addFields, qui garde les 6 champs et ajoute nb_notes. À droite, combien de documents restent : les 4 films passent dans $group par année, qui rend 3 documents, un par année, ou dans $setWindowFields partitionné par année, qui rend les 4 films, chacun avec un champ calculé sur son année." style="display:block; width:100%; margin:0.4rem auto 0;">

<p class="petit" style="margin-top: 0.6rem;"><code>&#36;project</code> ne garde que les champs cités, <code>&#36;addFields</code> garde tout et ajoute. <code>&#36;group</code> rend un document par groupe, <code>&#36;setWindowFields</code> garde chaque document et lui ajoute un champ calculé sur son groupe.</p>

<!--
Diapo de référence : elle résume la partie 2 (questions 3 à 5 de la grille). Le schéma reprend Chihiro et les 4 films de la partie 2.
-->

<p class="renvoi"><a href="#ancre-regrouper-id">↩ Retour à « Regrouper deux fois »</a></p>


---

<!-- _class: aere -->

## `$rank`, `$denseRank`, `$documentNumber` : les égalités<span id="ancre-annexe-rangs"></span>

<style scoped>
table { display: table; width: 100%; font-size: 0.76em; }
</style>

<p class="petit">Quatre films fictifs, un seul groupe (sans <code>partitionBy</code>), triés par <code>{ duree: -1 }</code> :</p>

| Film | duree | `$rank` | `$denseRank` | `$documentNumber` |
|---|---|---|---|---|
| F1 | 125 | 1 | 1 | 1 |
| F2 | 122 | **2** | **2** | 2 |
| F3 | 122 | **2** | **2** | 3 |
| F4 | 98 | **4** | **3** | 4 |

<p class="petit">F2 et F3 ont la même durée. <code>&#36;rank</code> leur donne le même rang, puis saute un rang ; <code>&#36;denseRank</code> ne saute pas ; <code>&#36;documentNumber</code> numérote sans égalité (l'ordre entre F2 et F3 n'est alors pas garanti). Ces trois opérateurs exigent un <code>sortBy</code>, et n'ont pas de <code>window</code>.</p>

<p class="renvoi"><a href="#ancre-rang-fenetre">↩ Retour au rang dans l'année</a></p>

<!--
Diapo de référence. Tableau obtenu sur MongoDB 9.0.4, sur une collection d'essai de quatre films (F1 125, F2 122, F3 122, F4 98), sans partitionBy. L'exercice 5 demande $rank.
-->

---

<!-- _class: aere -->

## Une fenêtre en image : le cumul<span id="ancre-annexe-cumul"></span>

<img src="assets/schemas/s3-fenetre-cumul.svg" alt="Les 4 films triés par année puis titre ont pour durée 98 (La Haine), 82 (Glaneurs), 122 (Amélie) et 125 (Chihiro). Pour Amélie, document courant, la fenêtre documents: [&quot;unbounded&quot;, &quot;current&quot;] va du premier film jusqu'à elle : 98 + 82 + 122 = 302. Les durées cumulées valent 98, 180, 302 et 427." style="display:block; width:100%; margin:0.4rem auto 0;">

<p class="petit" style="margin-top: 0.6rem;">La fenêtre se définit par rapport au document <b>courant</b>, dans l'ordre de <code>sortBy</code>. Sans <code>window</code>, <code>&#36;sum</code> porte sur tout le groupe : 427 pour chaque film.</p>

<p class="renvoi"><a href="#ancre-fenetre-cumul">↩ Retour à « Minutes au catalogue »</a></p>

<!--
Diapo de référence. L'exemple de l'énoncé : { $setWindowFields: { sortBy: { annee: 1, titre: 1 }, output: { duree_cumulee: { $sum: "$duree", window: { documents: ["unbounded", "current"] } } } } } donne 98, 180, 302, 427 sur MongoDB 9.0.4 ; sans window, 427 pour chaque film. window accepte aussi range avec une unité de temps (range: [-2, 0], unit: "month") quand sortBy porte sur une date.
-->

---

<!-- _class: aere -->

## Ce que fait un index, sur les films<span id="ancre-annexe-index"></span>

<img src="assets/schemas/s3-collscan-ixscan.svg" alt="La requête db.films.find({ annee: 2001 }) exécutée de deux façons. Sans index, COLLSCAN : MongoDB lit les quatre films et teste annee sur chacun ; Chihiro et Amélie sont renvoyés, Glaneurs et La Haine lus pour rien : 4 documents lus, 2 renvoyés. Avec l'index { annee: 1 }, les clés sont rangées 1995, 2000, 2001, 2001 ; IXSCAN saute 1995 et 2000 et lit les deux clés 2001, puis FETCH lit seulement Chihiro et Amélie : 2 clés lues, 2 documents lus, 2 renvoyés." style="display:block; width:100%; margin:0.2rem auto 0;">

<p class="petit" style="margin-top: 0.5rem;"><code>COLLSCAN</code> lit toute la collection ; <code>IXSCAN</code> parcourt les clés triées et saute à celles qui conviennent ; <code>FETCH</code> lit les documents pointés. MongoDB crée toujours un index sur <code>_id</code>.</p>

<!--
Diapo de référence. Vérifié sur MongoDB 9.0.4 : sans index, COLLSCAN, totalDocsExamined 4, nReturned 2 ; avec { annee: 1 }, FETCH ← IXSCAN, totalKeysExamined 2, totalDocsExamined 2, nReturned 2.
-->

<p class="renvoi"><a href="#ancre-explain">↩ Retour à « Mesurer d'abord »</a></p>


---

<!-- _class: aere -->

## Lire un plan : bon ou mauvais signe ?<span id="ancre-annexe-plan"></span>

<style scoped>
table { display: table; width: 100%; font-size: 0.8em; }
</style>

| Dans `explain("executionStats")` | Mauvais signe | Bon signe |
|---|---|---|
| l'étape qui lit les données | `COLLSCAN` : toute la collection | `IXSCAN` : l'index |
| une étape `SORT` | présente : tri en mémoire | absente |
| `totalDocsExamined` | plus grand que `nReturned` | égal à `nReturned`, ou `0` si la requête est couverte |

<p class="petit" style="margin-top: 0.8rem;">Ce sont les trois questions que se pose le correcteur automatique aux exercices 11 et 12, sur le plan réellement exécuté. La skill <code>lire-mon-explain</code> apprend à lire le vôtre.</p>

<!--
Diapo de référence (ancienne diapo « Vérifier un plan avant de rendre »). Exercice 11 : index utilisé, pas de SORT, documents lus = renvoyés. Exercice 12 : index utilisé, pas de SORT, totalDocsExamined à 0.
-->

<p class="renvoi"><a href="#ancre-couverte">↩ Retour à « Requête couverte »</a></p>


---

<!-- _class: aere -->

## Compter par tranches, avec ce qu'on sait<span id="ancre-annexe-cond"></span>

<div class="cols" style="grid-template-columns: 0.9fr 1.1fr; align-items: start;">
<div>

**Un `$group` sur la durée**

```js
db.films.aggregate([
  { $group: { _id: "$duree",
              nb: { $sum: 1 } } },
  { $sort: { _id: 1 } } ])
// { _id: 82, nb: 1 }, { _id: 98, nb: 1 },
// { _id: 122, nb: 1 }, { _id: 125, nb: 1 }
```

</div>
<div>

**Un compteur par tranche : `$sum` et `$cond`**

```js
db.films.aggregate([
  { $group: { _id: null,
      courts: { $sum: { $cond:
        [{ $lt: ["$duree", 90] }, 1, 0] } },
      longs:  { $sum: { $cond:
        [{ $gte: ["$duree", 120] }, 1, 0] } } } } ])
// [ { _id: null, courts: 1, longs: 2 } ]
```

</div>
</div>

<div class="g2" style="margin-top: 0.4rem; align-items: stretch;">
<div class="warn">

Une valeur **continue** : un groupe par durée exacte, quatre groupes d'un film.

</div>
<div class="box">

`$cond` vaut 1 ou 0 : le `SUM(CASE WHEN … THEN 1 ELSE 0 END)` de SQL. Mais **une expression par tranche** : il faut un histogramme.

</div>
</div>

<!--
Diapo de référence. Le besoin : combien de films courts (moins de 90 min), moyens, longs (120 min et plus) ? Deux tentatives avec ce qu'on sait. À gauche, $group sur la durée exacte : un groupe par valeur. À droite, le comptage conditionnel : $cond: [condition, si vrai, si faux] vaut 1 ou 0 pour chaque film, et $sum additionne. Ça marche, mais il faut une expression par tranche, et la tranche « moyens » est déjà oubliée. Résultats obtenus sur MongoDB 9.0.4.

$sum + $cond reste utile pour compter sous condition dans un groupe (bonus 4 du TP2, projet).
-->

<p class="renvoi"><a href="#ancre-tranches">↩ Retour à « Courts, moyens, longs »</a></p>


---

<!-- _class: aere -->

## `$bucket` : quatre règles à connaître<span id="ancre-annexe-bucket"></span>

<style scoped>
.g2 { gap: 0.6em; align-items: stretch; }
.carte { font-size: 0.72em; }
.carte pre { font-size: 0.87em; margin: 0.3em 0 0 0; }
.carte p { margin: 0.2em 0; }
</style>

<div class="g2">
<div class="carte"><b class="t">Une tranche vide n'apparaît pas</b>

Aucun film de moins de 60 min : pas de tranche `0`.

```js
boundaries: [0, 60, 90, 120], default: "long"
// { _id: 60, nb: 1 }, { _id: 90, nb: 1 },
// { _id: 'long', nb: 2 }
```

</div>
<div class="carte rouge"><b class="t">Sans default, la requête échoue</b>

Dès qu'un document est hors bornes. Le message ne cite pas `$bucket` :

<div class="err">

```text
$switch could not find a matching branch
for an input, and no default was specified.
```

</div>

</div>
<div class="carte"><b class="t">output choisit les champs de chaque tranche</b>

Sans `output` : un seul champ, `count`.

```js
output: { nb: { $sum: 1 }, titres: { $push: "$titre" } }
// …, { _id: 'long', nb: 2, titres:
//   [ 'Le Voyage de Chihiro', 'Amélie Poulain' ] }
```

</div>
<div class="carte"><b class="t">groupBy accepte une expression</b>

Ici, l'âge du film, calculé pour chaque film.

```js
groupBy: { $subtract: [2026, "$annee"] },
boundaries: [0, 26, 30], default: "plus"
// { _id: 0, nb: 2 }, { _id: 26, nb: 1 },
// { _id: 'plus', nb: 1 }
```

</div>
</div>

<p class="renvoi"><a href="#ancre-tranches">↩ Retour à « Courts, moyens, longs »</a></p>

<!--
Diapo de référence. Tout est vérifié sur MongoDB 9.0.4, sur les 4 films : les résultats et le message d'erreur affichés (précédé de « Executor error during aggregate command on namespace: tp2.films :: caused by :: ») ; sans output, les tranches sont { _id: 0, count: 1 }, { _id: 90, count: 1 }, { _id: 'long', count: 2 }. Des bornes non triées sont refusées, et default doit être hors des bornes.

Exercice 8 : groupBy y est une valeur calculée pour chaque restaurant (l'énoncé le dit dans son TIP), et la dernière tranche est le default. $bucketAuto (bonus 3) choisit lui-même les bornes pour faire des tranches d'effectifs voisins.
-->

---

<!-- _class: aere -->

## Lire le résultat d'un `$facet`<span id="ancre-annexe-facet"></span>

<div>

```js
db.films.aggregate([
  { $facet: {
      par_annee: [ { $group: { _id: "$annee", nb: { $sum: 1 } } }, { $sort: { _id: 1 } } ],
      plus_long: [ { $sort: { duree: -1 } }, { $limit: 1 }, { $project: { _id: 0, titre: 1 } } ] } },
  { $project: {
      nb_annees: { $size: "$par_annee" },
      le_plus_long: { $first: "$plus_long.titre" } } }
])
// [ { nb_annees: 3, le_plus_long: 'Le Voyage de Chihiro' } ]
```

</div>

<div class="box" style="margin-top: 0.8rem;">

Le résultat du `$facet` est **un document**, que les étapes suivantes peuvent transformer. Chaque facette est **un tableau**, même avec un seul élément : `$first`, `$size`, `$arrayElemAt` ou `$unwind` en tirent les valeurs. En Java : `doc.getList("par_annee", Document.class)`. Une facette qui ne reçoit rien rend `[]`.

</div>

<p class="renvoi"><a href="#ancre-facet">↩ Retour à « Écran d'accueil »</a></p>

<!--
Diapo de référence. Résultat obtenu sur MongoDB 9.0.4 ; le $facet seul rend { par_annee: [ { _id: 1995, nb: 1 }, { _id: 2000, nb: 1 }, { _id: 2001, nb: 2 } ], plus_long: [ { titre: 'Le Voyage de Chihiro' } ] }. Avec un $match qui ne garde aucun film avant le $facet : { par_annee: [], plus_long: [] }.
-->

---

<!-- _class: aere -->

## Géospatial : trois erreurs, trois réponses<span id="ancre-annexe-geo-erreurs"></span>

<style scoped>
table { display: table; width: 100%; font-size: 0.9em; }
</style>

| Si l'on écrit… | MongoDB répond |
|---|---|
| `coordinates: [43.5297, 5.4474]`, la Mairie inversée | `[]`, **sans erreur** : un point en Éthiopie |
| `coordinates: [5.4474, 143.5297]` | *Longitude/latitude is out of bounds* |
| `$geometry: db.zones.findOne(…)`, sans `.contour` | *unknown GeoJSON type* |

<div class="warn">

Un résultat vide sans message : vérifier d'abord l'**ordre des coordonnées**, la longitude avant la latitude.

</div>

<p class="renvoi"><a href="#ancre-lieux-forme">↩ Retour à « Interroger les lieux »</a></p>

<!--
Diapo de référence. Les trois lignes ont été obtenues sur MongoDB 9.0.4 (messages complets : « Longitude/latitude is out of bounds, lng: 5.4474 lat: 143.53 » ; « unknown GeoJSON type (type field missing or not a string) »).
-->

---

<!-- _class: aere -->

## Les classes d'aide fabriquent le document<span id="ancre-annexe-classes"></span>

<img src="assets/schemas/s3-shell-vers-java.svg" alt="Le code Java Filters.and( Filters.gte(&quot;annee&quot;, 2000), Filters.gt(&quot;duree&quot;, 100) ) fabrique, appel par appel, le document { &quot;$and&quot;: [ { &quot;annee&quot;: { &quot;$gte&quot;: 2000 } }, { &quot;duree&quot;: { &quot;$gt&quot;: 100 } } ] }, de même sens que { annee: { $gte: 2000 }, duree: { $gt: 100 } } en mongosh. MongoDB l'applique aux 4 films : Chihiro et Amélie retenus, Glaneurs écarté par la durée, La Haine par l'année. Une classe d'aide par rôle : Filters, Projections, Sorts, Aggregates, Accumulators." style="display:block; width:100%; margin:0.2rem auto 0;">

<p class="petit" style="margin-top: 0.5rem;">Java n'a pas d'écriture <code>{ annee: 2001 }</code> : chaque méthode statique renvoie le morceau de document que vous écririez en mongosh. Le <b>compilateur</b> vérifie le nom de chaque méthode, mais <b>pas</b> les noms de champs : <code>"anee"</code> compile, et ne trouve rien.</p>

<!--
Diapo de référence. Le document du milieu est celui qu'affiche toBsonDocument().toJson() avec le pilote 5.14.0 : {"$and": [{"annee": {"$gte": 2000}}, {"duree": {"$gt": 100}}]}. En mongosh, le « et » est implicite ; le pilote écrit $and : même sens. Exécutée sur MongoDB 9.0.4, la requête renvoie Le Voyage de Chihiro et Amélie Poulain.
-->

<p class="renvoi"><a href="#ancre-pilote">↩ Retour à « Servir le tableau de bord »</a></p>


---

<!-- _class: aere -->

## Du shell au pilote, appel par appel<span id="ancre-annexe-shell-pilote"></span>

<style scoped>
table { display: table; width: 100%; font-size: 0.74em; }
td:nth-child(1) code { white-space: nowrap; }
</style>

| En Java | En mongosh |
|---|---|
| `find(Filters.eq("annee", 2001))` | `find({ annee: 2001 })` |
| `.projection(Projections.fields(…))` | le 2<sup>e</sup> argument de `find` |
| `.sort(Sorts.ascending("titre"))` | `.sort({ titre: 1 })` |
| `.into(new ArrayList<>())` | rien : le shell affiche tout seul ; ici, la requête part |
| `Aggregates.match(…)`, `Aggregates.group("$annee", …)` | `{ $match: … }`, `{ $group: { _id: "$annee", … } }` |

<div class="box" style="margin-top: 0.6rem; font-size: 0.9em;">

**Pas de classe d'aide** pour une expression (`$toUpper`, `$round`…) : on écrit le document.

```java
Aggregates.project(Projections.computed("titre_maj",
    new Document("$toUpper", "$titre")))
```

</div>

<!--
Diapo de référence. Vérifié avec le pilote 5.14.0 sur MongoDB 9.0.4 : Projections.computed("titre_maj", new Document("$toUpper", "$titre")) compile et donne LE VOYAGE DE CHIHIRO, LES GLANEURS ET LA GLANEUSE, LA HAINE... mais « AMéLIE POULAIN » : $toUpper ne passe en majuscule que les lettres sans accent (ASCII). L'énoncé (partie 6, « Du shell au pilote ») donne d'autres équivalents : Filters.size, Aggregates.lookup, Sorts.orderBy.
-->

<p class="renvoi"><a href="#ancre-pilote">↩ Retour à « Servir le tableau de bord »</a></p>


---

<!-- _class: aere -->

## Une route Javalin : paramètres de chemin et de requête<span id="ancre-annexe-parametres"></span>

<img src="assets/schemas/s3-javalin-route.svg" alt="Comment une route Javalin lit les paramètres d'une URL. À gauche, un paramètre de chemin, sur la route des films /api/annees/{annee}/films : le motif est comparé à l'URL /api/annees/2001/films, {annee} capte le segment 2001 ; ctx.pathParam(&quot;annee&quot;) renvoie la chaîne &quot;2001&quot;, que Integer.parseInt convertit en l'entier 2001. À droite, un paramètre de requête, sur la route fournie du TP /api/boroughs/{borough}/restaurants, appelée avec /api/boroughs/Bronx/restaurants?cuisine=Pizza : ctx.pathParam(&quot;borough&quot;) renvoie &quot;Bronx&quot;, ctx.queryParam(&quot;cuisine&quot;) renvoie &quot;Pizza&quot;, et null si l'URL n'a pas de ?cuisine=." style="display:block; width:100%; margin:0.2rem auto 0;">

<p class="petit" style="margin-top: 0.5rem;">Les deux arrivent en <code>String</code>. <code>ctx.pathParamAsClass("annee", Integer.class).get()</code> et <code>ctx.queryParamAsClass(…).getOrDefault(…)</code> convertissent, et répondent 400 si la conversion échoue.</p>

<!--
Diapo de référence. À gauche, la route des films de la diapo « Servir le tableau de bord : du navigateur à la base, et retour » ; à droite, la route fournie dans ApiRestaurants.java. Vérifié avec Javalin 7.2.4 sur MongoDB 9.0.4 : pathParam("annee") renvoie la chaîne "2001" ; queryParam("cuisine") renvoie "Pizza", ou null quand l'URL n'a pas de ?cuisine=.
-->

<p class="renvoi"><a href="#ancre-route">↩ Retour à « Une route Javalin »</a></p>


---

<!-- _class: aere -->

## Ce que renvoie une route : les autres statuts<span id="ancre-annexe-statuts"></span>

<style scoped>
table { display: table; width: 100%; font-size: 0.7em; }
td code { white-space: nowrap; }
</style>

| URL demandée | Statut | Corps de la réponse | Pourquoi |
|---|---|---|---|
| `/api/annees/2001/films` | **200** | `[{"titre":"Amélie Poulain",…},…]` | 2 films |
| `/api/annees/1990/films` | **200** | `[]` | une liste vide, pas une erreur |
| `/api/annees/deux-mille/films` | **500** | `Server Error` | `Integer.parseInt` lève une exception |
| `/api/realisateurs` | **404** | `Endpoint GET /api/realisateurs not found` | aucune route n'a ce motif |
| `/api/boroughs/Bronx/restaurants` | **200** | `[]` | sans `?cuisine`, le filtre cherche une cuisine `null` |

<div class="warn" style="margin-top: 0.6rem;">

**200** : tout va bien, même pour une liste vide. **400** : la demande est mal formée. **404** : rien à cette adresse, ou ressource inconnue (la route le décide). **500** : le serveur a levé une exception ; lancez l'API sans `-q` pour la voir.

</div>

<!--
Diapo de référence. Les lignes ont été exécutées avec Javalin 7.2.4 et le pilote 5.14.0 sur MongoDB 9.0.4 : la route des films par année écrite pour le cours, puis une URL sans route, puis la route fournie (ApiRestaurants.java). Avec ?cuisine=Pizza, cette dernière renvoie les pizzerias du Bronx ; sans, ctx.queryParam renvoie null et Filters.eq("cuisine", null) ne trouve aucun restaurant. Statuts du projet (201, 204, écriture) : séances 6 et 7.
-->

<p class="renvoi"><a href="#ancre-statuts">↩ Retour à « Une route Javalin »</a></p>


---

<!-- _class: aere -->

## Types BSON : les noms que `$type` connaît<span id="ancre-annexe-bson"></span>

<style scoped>
table { display: table; width: 100%; font-size: 0.74em; }
</style>

<div class="cols" style="grid-template-columns: 1.2fr 1fr; align-items: start;">
<div>

| `$type` | Exemple | Trouve |
|---|---|---|
| `"int"` | `1995` | entier écrit en mongosh |
| `"double"` | `124.5` | nombre décimal |
| `"number"` | `1995`, `124.5` | tout nombre |
| `"string"` | `"1999"` | texte |
| `"null"` | `null` | le champ existe et vaut `null` |
| `"array"` | `["drame"]` | un tableau |
| `"date"` | `ISODate(…)` | une date |

</div>
<div>

<p class="petit">Sur un tableau, <code>&#36;type</code> regarde aussi <b>chaque élément</b> : <code>{ genres: { &#36;type: "string" } }</code> trouve les 4 films, comme <code>{ genres: { &#36;type: "array" } }</code>.</p>

<p class="petit">En mongosh, <code>1995</code> part en <code>int</code> et <code>124.5</code> en <code>double</code> : <code>"number"</code> couvre les deux.</p>

</div>
</div>

<!--
Diapo de référence. Vérifié sur MongoDB 9.0.4 : une valeur 1995 insérée depuis mongosh est un int, 124.5 un double ($type en expression : 'int', 'double') ; sur les films (plus « Film sans durée » et « Film inconnu »), { annee: { $type: "int" } } en trouve 5, "number" 5, "string" 1 ; { genres: { $type: "array" } } 4, { genres: { $type: "string" } } 4 ; { "notes.date": { $type: "date" } } 3 (les films qui ont au moins une note datée).
-->

<p class="renvoi"><a href="#ancre-fiches">↩ Retour à « Fiches mal saisies »</a></p>

