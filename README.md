# <img src="assets/logo.png" alt="Logo d'Aix-Marseille Université" class="logo" width="120"/> R5.Real.10 - Nouveaux paradigmes de base de données

### IUT d'Aix-Marseille, département Informatique, Aix-en-Provence

* **Ressource :** [R5.Real.10](https://www.enseignementsup-recherche.gouv.fr/sites/default/files/2023-12/informatique-30855.pdf#page=160) (programme national du BUT Informatique, fiche p. 160)
* **Équipe pédagogique :**
  * [Sébastien Nedjar](mailto:sebastien.nedjar@univ-amu.fr), responsable de la ressource, groupe GA1
  * [Leïla Sakli Miled](mailto:leila.SAKLI@univ-amu.fr), groupe GA2
* **Page d'accueil du module :** [iutinfoaix-r510.github.io](https://iutinfoaix-r510.github.io/) : tous les liens sur une seule page
* **Syllabus :** [syllabus R5.Real.10](https://iutinfoaix-r510.github.io/syllabus/) : calendrier, évaluation, environnement de travail
* **Besoin d'aide ?**
  * Consultez ou créez une [issue](https://github.com/IUTInfoAix-R510/syllabus/issues) sur le dépôt du syllabus.
  * Pour une question d'ordre privé, écrivez à l'enseignant de votre groupe.

## Points cours

Il n'y a pas de cours magistral séparé. Chacune des 5 séances de TP commence par un **point cours** : il présente les notions à connaître avant d'attaquer le TP. Les 3 séances de projet commencent plus brièvement : un point cours de lancement (S6, 15 à 20 min), une démonstration et un point d'étape (S7, 20 à 25 min), les consignes des questions individuelles des 25 et 26 janvier (S8, 5 min) ; le reste est dans les guides du projet. Ce n'est pas un corrigé. Les exemples portent sur d'autres données que les exercices (films, recettes, capteurs...) et l'énoncé du TP reste la référence.

Les supports sont publiés sur https://iutinfoaix-r510.github.io/cours/.

| Séance | Semaine du | Point cours | TP | Support |
|---|---|---|---|---|
| S1 | 23/11 | MongoDB, documents et CRUD | TP1 | [diapositives](https://iutinfoaix-r510.github.io/cours/s1-ressource-et-mongodb.html) · [PDF](https://iutinfoaix-r510.github.io/cours/s1-ressource-et-mongodb.pdf) |
| S2 | 23/11 | Documents imbriqués, tableaux, initiation à l'agrégation | TP1 (suite) | [diapositives](https://iutinfoaix-r510.github.io/cours/s2-imbrication-tableaux-agregation.html) · [PDF](https://iutinfoaix-r510.github.io/cours/s2-imbrication-tableaux-agregation.pdf) |
| S3 | 30/11 | Requêtes avancées, pipeline d'agrégation, index | TP2 | [diapositives](https://iutinfoaix-r510.github.io/cours/s3-requetes-avancees-agregation-index.html) · [PDF](https://iutinfoaix-r510.github.io/cours/s3-requetes-avancees-agregation-index.pdf) |
| S4 | 30/11 | Modéliser à partir des requêtes, patterns de conception | TP3 | [diapositives](https://iutinfoaix-r510.github.io/cours/s4-modelisation-patterns.html) · [PDF](https://iutinfoaix-r510.github.io/cours/s4-modelisation-patterns.pdf) |
| S5 | 7/12 | Du relationnel au graphe : Neo4j et Cypher | TP4 (Neo4j) | [diapositives](https://iutinfoaix-r510.github.io/cours/s5-graphe-neo4j-cypher.html) · [PDF](https://iutinfoaix-r510.github.io/cours/s5-graphe-neo4j-cypher.pdf) |
| S6 | 7/12 | Lancement du projet : architecture, contrats d'API, pilote en lecture, tests d'acceptation (missions P1 à P3) | Projet | [diapositives](https://iutinfoaix-r510.github.io/cours/s6-lancement-projet.html) · [PDF](https://iutinfoaix-r510.github.io/cours/s6-lancement-projet.pdf) |
| S7 | 14/12 | Une mission de bout en bout, en direct (15 min), annonce du code de départ de P2 à P7, puis point d'étape (5 à 10 min) ; missions P4 à P7 ; écritures, MCP, index et statistiques dans les guides du projet | Projet | [diapositives](https://iutinfoaix-r510.github.io/cours/s7-point-etape-projet.html) · [PDF](https://iutinfoaix-r510.github.io/cours/s7-point-etape-projet.pdf) |
| S8 | 14/12 | Consignes des questions individuelles (5 min) | Projet | [diapositives](https://iutinfoaix-r510.github.io/cours/s8-questions-individuelles.html) · [PDF](https://iutinfoaix-r510.github.io/cours/s8-questions-individuelles.pdf) |

Les jours et horaires de chaque groupe sont dans ADE.

### Énoncés des TP

- [TP1 : MongoDB, documents, CRUD, documents imbriqués, initiation à l'agrégation](https://iutinfoaix-r510.github.io/tp1/) (S1-S2)
- [TP2 : MongoDB, requêtes avancées, agrégation, index, géospatial, pilote Java](https://iutinfoaix-r510.github.io/tp2/) (S3)
- [TP3 : MongoDB, modéliser à partir des requêtes, patterns de conception, séries temporelles, pilote Java](https://iutinfoaix-r510.github.io/tp3/) (S4)
- [TP4 : Neo4j, du relationnel au graphe, Cypher, chemins, recommandation](https://iutinfoaix-r510.github.io/tp4/) (S5)
- [Projet : application en équipe, Java, Javalin, MongoDB, outils MCP ; bonus Neo4j](https://iutinfoaix-r510.github.io/projet/) (S6-S8)

### Environnement

Les supports suivent l'environnement des TP : GitHub Codespaces uniquement, avec MongoDB 9.0 lancé dans le codespace, `mongosh` et l'extension MongoDB pour VS Code (playgrounds `*.mongodb.js`). Pas de compte Atlas, pas de Compass. Chaque exemple de code d'un support est exécuté sur MongoDB 9.0.4, et le résultat affiché est celui obtenu.

## Format des supports

Les supports sont écrits en Markdown avec un en-tête [Marp](https://marp.app/), un fichier par séance : `s<N>-<sujet>.md`. Ils se lisent directement sur GitHub et se modifient dans VS Code avec l'extension Marp (aperçu en direct).

Commandes disponibles après `npm ci` :

| Commande | Effet |
|---|---|
| `npm run dev` | Serveur Marp avec rechargement automatique |
| `npm run preview` | Aperçu des supports dans une fenêtre |
| `npm run build:html` | Diapositives HTML dans `_site/` (rapide) |
| `npm run build:all` | Chaîne complète : HTML, PDF, page d'index et assets, comme le [workflow de publication](.github/workflows/marp-pages.yml) |

Le PDF demande un navigateur Chrome ou Chromium. À défaut, `npx playwright install chromium` en installe un.

La publication sur GitHub Pages se fait à chaque push sur `main`.

## Organisation du dépôt

```
cours/
├── s1-ressource-et-mongodb.md             # S1 : point cours du TP1
├── s2-imbrication-tableaux-agregation.md  # S2 : point cours du TP1 (suite)
├── s3-requetes-avancees-agregation-index.md  # S3 : point cours du TP2
├── s4-modelisation-patterns.md               # S4 : point cours du TP3
├── s5-graphe-neo4j-cypher.md                 # S5 : point cours du TP4 (Neo4j)
├── s6-lancement-projet.md                    # S6 : lancement du projet (15 min)
├── s7-point-etape-projet.md                  # S7 : démonstration, code de départ et point d'étape du projet (trois diapos)
├── s8-questions-individuelles.md             # S8 : consignes des questions individuelles (une diapo)
├── themes/
│   └── r510.css                           # thème Marp commun (« theme: r510 »)
├── assets/
│   ├── logo.png, logo-amu.png             # logo d'Aix-Marseille Université
│   ├── schemas/                           # schémas SVG faits pour le cours (préfixe sN- par séance)
│   ├── illustrations/                     # illustrations générées par IA (Magnific), préfixe sN-
│   └── captures/                          # captures d'écran (Almanach de référence en S6), préfixe sN-
├── .vscode/settings.json                  # déclare le thème pour l'aperçu Marp de VS Code
├── scripts/
│   ├── build-all.sh                       # build local complet (miroir du workflow)
│   └── generate-index.sh                  # page d'accueil _site/index.html
└── ATTRIBUTION.md                         # licences du dépôt, sources et éléments repris
```

Un élément repris de MongoDB for Academia irait dans `assets/mongodb-academia/`, selon la règle de citation d'[ATTRIBUTION.md](ATTRIBUTION.md). Il n'y en a aucun pour l'instant.

### Structure d'un support

Un support est une **construction**, pas un catalogue : chaque notion naît d'un besoin que les notions déjà vues ne satisfont pas.

**Le fil**
- Une **question directrice** par support, posée dès l'ouverture, reprise en sous-titre de chaque intercalaire et conclue dans « À retenir ».
- En ouverture, après la page de titre : les **objectifs** (3 ou 4 verbes, ceux de l'énoncé), un encadré **« Déjà vu »** (ce que la séance réutilise, avec la séance d'origine), puis les données (celles du TP, celles des exemples).
- Une diapo d'intercalaire `_class: lead` « Partie N - … » par partie de l'énoncé : un émoji repère et, en sous-titre, la question de la partie (pas une liste d'opérateurs).

**Une partie**
1. Le **besoin** : une question sur les données d'exemple, tentée avec ce qu'on sait déjà ; l'échec ou le coût se voit (résultat faux, erreur, `explain`).
2. La **notion** qui y répond, nommée seulement maintenant.
3. L'**exemple déroulé**, avec la forme du document (ou des lignes) entre les étapes.
4. Le **piège**, et le pont avec SQL ou une séance précédente : ce qui se transpose, et où l'analogie casse.
5. Le **renvoi** au TP (numéros d'exercices), sans en donner la réponse.

Une **prédiction** par partie : une diapo « question » (« combien de documents ? », « que renvoie cette étape ? »), puis une diapo « réponse ». Le titre d'une diapo est une question ou un constat, pas « C'est quoi ? ».

**Ce qui ne va pas à l'écran**
- Les réponses aux questions ✍️ de l'énoncé (elles restent dans les notes, pour la mise en commun).
- Ce qui ne sert qu'aux bonus, à la culture ou à la complétude : il va en **annexe**.
- Les exemples ne portent jamais sur les données des exercices, ni sur une question qui reprend un exercice sous un autre nom.

**L'ordre du fichier est l'ordre de projection**
1. Premier temps, puis « À retenir » du premier temps.
2. « À vous » : la séance (lien de l'énoncé, minutage, rendu, date du rendu final), puis la carte **« Nouveau dans ce TP »** (les skills propres au TP, par exemple `lire-mon-explain` ou `dessiner-mon-motif`, et `interroge-moi` pour préparer les questions individuelles).
3. Second temps, s'il y en a un, ouvert par un intercalaire « Reprise : partie N », et fermé par son « À retenir ».
4. « Des questions ? » (enseignants, liens, bandeau « Dès maintenant » : ce qu'on fait **en sortant** de la séance), puis les Crédits.
5. **Annexe** : un intercalaire `_class: lead` « Annexe », puis les diapos de référence. Elle n'est pas projetée, mais elle reste dans le PDF : les énoncés y renvoient.

**Facture**
- Une idée par diapo, sans diapo vide ni surchargée (au plus environ 120 mots à l'écran, code compris), avec des cartes de même hauteur.
- Pour un processus (un pipeline, par exemple) : une diapo pour les données, puis une diapo par étape.
- Le code ne descend pas sous 0,62 em (classe `dense`) : en dessous, couper la diapo.
- Une diapo dont le contenu laisse le bas libre prend la classe `aere` (`<!-- _class: aere -->`) : l'espace est réparti entre les blocs, au lieu de tasser le contenu en haut.
- Le texte d'un schéma reste lisible une fois projeté (au moins 18 px une fois rendu).
- La durée de chaque diapo dans ses notes, le total de chaque temps dans les notes de « À vous ».
- Le résultat d'une requête en commentaire `// …` sous la requête, dans le même bloc de code, recopié de la sortie réelle (apostrophes simples de mongosh). Le détail document par document, s'il en faut un, dans un tableau. Une erreur dans un bloc `err` (fond rouge), jamais dans un bloc vert.
- Les données d'exemple sont présentées sur une diapo, et le script qui les recharge est dans les notes.
- Un renvoi vers une autre diapo (vers l'annexe, et le retour) est un lien **par nom**, jamais par numéro. La diapo cible porte un marqueur `<span id="ancre-NOM"></span>` (à la fin de son titre), et le lien s'écrit `<a href="#ancre-NOM">en annexe</a>`. À la construction, `marp.config.js` remplace le nom par le numéro de la diapo ; un nom inconnu, ou défini deux fois, fait échouer la construction.

**Repères communs à tous les supports**
- Les critères « embarquer ou référencer » sont toujours ceux de l'énoncé du TP1 (Modéliser la médiathèque), mot pour mot.
- Les exemples MongoDB de S1 à S3 portent sur **une même collection `films`**, qui s'enrichit d'une séance à l'autre : plate en S1, avec documents imbriqués et tableaux en S2, référencée vers `realisateurs` en S3. Ce sont aussi les films d'entraînement des skills du tuteur.

Les émojis servent de repères sur les étiquettes et les remarques (🎯, 📅, 🧪, 🧠, ❓, 🤖), pas sur chaque titre. 🧪 marque un exemple sur les données d'essai, et l'émoji des données du TP (🚲, 📦…) marque un renvoi au TP.

### Thème commun

Tous les supports utilisent `theme: r510` (fichier `themes/r510.css`, déclaré dans `marp.config.js`). Le thème reprend le vocabulaire visuel des cours de R2.03 et R2.02, avec le vert MongoDB pour les titres. Pas de bloc `<style>` global dans un support : un réglage propre à une diapo va dans un `<style scoped>`.

| Classe | Usage |
|---|---|
| `cols`, `g2`, `g3`, `cols-62`, `cols-38` | grilles à 2 ou 3 colonnes |
| `carte` (+ `vert`, `orange`, `violet`, `rouge`) | carte à en-tête coloré : `<div class="carte vert"><b class="t">Titre</b> texte</div>` ; en-têtes foncés, texte blanc lisible au vidéoprojecteur |
| `recap` | récapitulatif d'opérateurs : cartes empilées, chacune avec un tableau sans bordure |
| `dense` | code au plus petit corps admis (0,62 em), sur le `pre` ou sur son conteneur |
| `box` (+ `vert`, `violet`), `warn`, `alerte` | remarque à bordure gauche : bleue (neutre), verte, violette, orange, rouge (dans une grille, sans marge haute : inutile d'écrire `margin-top: 0`) |
| `z105` à `z130` | avec `aere` : agrandit de 5 à 30 % le contenu d'une diapo qui a de la place (`<!-- _class: aere z120 -->`), sauf les schémas et les renvois ; le code dont les lignes sont longues ne grossit pas : couper ses lignes |
| `aere`, `egal` | diapo qui répartit son espace libre (`<!-- _class: aere -->`) ; colonnes de même hauteur (`<div class="cols egal">`) |
| `renvoi` | lien vers une autre diapo (« En annexe : … », « ↩ Retour à … »), en haut à droite, hors du flux : `<p class="renvoi">…</p>` |
| `question`, `a-trouver`, `surligne` | question directrice de la page de titre ; « ? » d'une prédiction ; ligne de tableau mise en évidence (`<tr class="surligne">`) |
| `bandeau` | bandeau bleu nuit : lien, appel à l'action, message à retenir |
| `err` | bloc de code d'erreur (fond rouge) |
| `res`, `res-titre` | ancien bloc de résultat : ne plus l'utiliser, le résultat va en commentaire `// …` sous la requête |
| `etiquette`, `legende`, `note`, `petit`, `centre` | petits textes |

### Charte graphique : une couleur, un usage

Inspirée de R2.03. Une couleur dit le **rôle** de ce qu'elle porte, d'une diapo et d'une séance à l'autre. Jamais de couleur pour décorer ni pour distinguer des items parallèles : ceux-là restent bleus. Seule exception : les cartes des skills du tuteur (« Nouveau dans ce TP ») gardent leur palette tournante, plus lisible pour une galerie d'outils.

| Couleur | Rôle | Composants | Exemples |
|---|---|---|---|
| bleu | neutre : besoin, fait, rappel, notion | `box`, `carte` | « Ce qu'on veut », « Déjà vu », les cartes d'un « À retenir », les skills du tuteur |
| vert | ce qui marche | `box vert`, `carte vert` | ✅ la bonne écriture, le remède, les objectifs, « Nouveau » |
| orange | attention | `warn`, `carte orange` | le piège, le coût d'un choix, 📅 l'échéance |
| rouge | erreur | `alerte`, `carte rouge`, `err` | ❌ la mauvaise écriture, le résultat faux, le message d'erreur, l'action irréversible |
| violet | à vous | `box violet`, `carte violet`, `a-trouver` | ❓ la prédiction et ses « ? », 🎤 interroge-moi, les questions individuelles |
| bleu nuit | message structurant | `bandeau` | la question directrice, la règle à retenir en bas de diapo (un bandeau par diapo au plus) |

Règles :

- une paire bon / mauvais se montre en carte verte ✅ et carte rouge ❌ ; un piège seul, en `warn` ;
- une prédiction est toujours un encadré `box violet` qui commence par ❓, et ce que la salle doit trouver est marqué `a-trouver` ;
- émojis de rôle : ❔ pour la question directrice sur fond foncé, ❓ pour une prédiction, ✅ / ❌ pour juste / faux (pas ✔ ni ✘ ; ✓ seulement pour cocher une case de tableau), ❗ pour une consigne du correcteur automatique, 🤖 pour l'assistant IA seulement, 🧪 pour les essais, 📅 pour une échéance ;
- pas de couleur écrite en dur dans un support : une variable du thème (`var(--violet)`), ou une classe ;
- schémas : bleu (`#4a90d9`, fond `#eaf2fb`) pour ce qui vient des données, ambre (`#e8a838`, texte `#9a6400`, fond `#fff8e1`) pour ce qui est écrit dans la requête ou en base, vert (`#13aa52`, fond `#e3f4ee`) pour le résultat retenu, rouge (`#c0392b`, fond `#fdecea`) pour l'écarté ou l'erreur, violet (`#8e44ad`, fond `#ede5f7`) pour l'index ou la référence ; des catégories sans rôle (pièces, années, tranches, types de relation, ①②③) prennent les trois tons gris-bleu de catégorie, dans cet ordre : `#34495e` sur `#e6ebf0`, `#6b8299` sur `#eef2f6`, `#9aabbd` sur `#f6f8fa` (au-delà, le style du trait les distingue : tirets, pointillés) ; un même type de relation garde le même ton d'un graphe à l'autre.

Les marges négatives s'écrivent en `em` : Marp réécrit `-1rem` en `-calc(…)`, que le navigateur ignore.

Le signe `$` des opérateurs MongoDB peut déclencher le moteur de formules de Marp. Dans le texte Markdown, Marp met en formule ce qui se trouve entre deux `$` : `$match puis $group$` devient une formule. Ce texte-là compte aussi comme du Markdown :

- une balise HTML écrite dans un paragraphe ou une liste Markdown : `- <b>$sum</b> et <b>$avg</b>` ;
- du Markdown placé dans un `<div>` entre deux lignes vides.

D'où la règle :

- dans le Markdown, les opérateurs vont entre backticks (`` `$match` ``) ; les blocs de code, les notes et les attributs `alt` gardent le `$` tel quel ;
- dans tout HTML brut (cartes, `p.petit`, `p.etiquette`, `<code>` écrit en HTML), le `$` s'écrit `&#36;` ;
- jamais `\$`, qui s'afficherait tel quel dans du HTML.

Pour vérifier un support, compter les `<mjx-container` dans le HTML construit (hors `<style>`) : il doit y en avoir zéro.

## Pour aller plus loin

Les présentations officielles du programme **MongoDB for Academia** servaient de support de cours jusqu'en 2025. Nos supports n'en reprennent aucun schéma ; le support S2 en reformule deux passages (voir [ATTRIBUTION.md](ATTRIBUTION.md)). Les présentations complètes restent utiles pour approfondir, avec trois précautions :

- elles sont **en anglais** ;
- elles ont été écrites pour MongoDB Atlas et l'ancien shell `mongo` : les résultats s'affichent autrement dans votre codespace ;
- certaines utilisent des méthodes obsolètes. Dans les TP, on écrit `countDocuments()` et non `count()`, `updateOne()` / `updateMany()` et non `update()`, `deleteOne()` / `deleteMany()` et non `remove()`, `insertOne()` / `insertMany()` et non `insert()`.

| Présentation | Thèmes | Séances |
|---|---|---|
| [MongoDB 101: Non-Relational for Beginners](https://docs.google.com/presentation/d/1b_4GoeSsdtL-B4Qvm6Bo1Ml9G4IIEkRxbZq4Wa6f7O4/edit?usp=sharing) | du relationnel au NoSQL, familles NoSQL, modèle document, embarquer ou référencer | S1, S2 |
| [Querying in Relational and Non-Relational Databases](https://docs.google.com/presentation/d/1G9WdYIkQzSCszzrHqhlHbSjYxjY7qwrIfJVhaz9GTNA/edit?usp=sharing) | modèle tabulaire et modèle document | S1 |
| [The MongoDB Query Language (MQL)](https://docs.google.com/presentation/d/1Clw2TMYSVAXLKJO35y_n4OTkHyZ34f91hXzhrLYHSpM/edit?usp=sharing) | `find`, opérateurs de comparaison et logiques, CRUD | S1 |
| [Querying Data with Operators and Compound Conditions](https://docs.google.com/presentation/d/1sW52E0YZ4DhGhEQQa29yEBuWNqZBHzzaaRuix7jZFmY/edit?usp=sharing) | conditions composées, `$expr` | S1, S3 |
| [Inserting and Updating Data in MongoDB](https://docs.google.com/presentation/d/19BrnUsVLjZmk-rR3n0EtKHGKszFkaGmA9xY2aCrUlnU/edit?usp=sharing) | insertion, mise à jour, idempotence | S1 |
| [Deleting Data in MongoDB](https://docs.google.com/presentation/d/1SUuvsPBjzcxPnPJlzaUjdXNTHA0CkBobN0shralGBN4/edit?usp=sharing) | `deleteOne`, `deleteMany`, `drop`, index TTL | S1, S4 |
| [Querying Complex Data in MongoDB with MQL](https://docs.google.com/presentation/d/16rfnVscMzr8PLD9nRDvm-1zDQaYeBRKk1NrJeVj2Wrs/edit?usp=sharing) | documents imbriqués, notation pointée, tableaux, `$elemMatch`, projection | S2 |
| [The MongoDB Aggregation Framework](https://docs.google.com/presentation/d/1skcbXmW62Mk_fkq99h1K2RPErmYT1flZ2b36DChFGy0/edit?usp=sharing) | pipeline, étapes, `$group`, `$addFields`, `$out`, `$merge` | S2, S3 |
| [Querying Data with the MongoDB Aggregation Framework](https://docs.google.com/presentation/d/13RojmrfLRe6WLVxQjB9eC1g_kDPeCKpS18DCUawE07g/edit?usp=sharing) | `$match`, `$project`, `$unwind`, `$facet`, `$bucket` | S2, S3 |
| [Data Modeling and Schema Design Patterns](https://docs.google.com/presentation/d/1gmU38CZRgmVOYs66E16wvDO_ystf8jKJN2QEoBM2oX4/edit?usp=sharing) | embarquer ou référencer, patterns Polymorphic, Schema Versioning, Attribute, Bucket, Subset | S4 |

Autres références :

- [Manuel MongoDB](https://www.mongodb.com/docs/manual/), la référence complète ;
- [MongoDB University](https://learn.mongodb.com/), cours gratuits en anglais ;
- les autres ressources du [syllabus](https://iutinfoaix-r510.github.io/syllabus/).

## Licences

Les supports sont sous [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.fr), les éléments repris de MongoDB for Academia restent sous CC BY-NC-SA 3.0, et les scripts sous [GPL-3.0](LICENSE). Le détail, les sources et la liste des éléments repris sont dans [ATTRIBUTION.md](ATTRIBUTION.md).
