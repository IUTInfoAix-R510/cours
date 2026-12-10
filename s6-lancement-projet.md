---
marp: true
theme: r510
paginate: true
lang: fr
title: "Séance 6 : lancement du projet"
description: "R5.Real.10, lancement du projet : l'Almanach des prénoms (INSEE 1900–2025), barème, réflexes techniques et démarrage pas à pas"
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
p.clin { font-size: 0.66em; color: var(--orange-fonce); margin-top: 0.4em; }
</style>

# Lancer le projet

**R5.Real.10 - Nouveaux paradigmes de base de données**

Séance 6 · le projet · semaine du 7 décembre 2026

<p class="question">Comment passer des fichiers INSEE bruts à l'Almanach : une application web et un serveur MCP fiables, testés et expliqués ?</p>

<p class="clin">« La Greffe ne juge pas un prénom : elle l'enregistre. »</p>

<!--
(30 s)

Présentation complète de lancement du projet (environ 15 à 18 minutes, 15 diapos + crédits) :
- Temps 1 (diapos 2 à 7, ~7 min) : le projet lui-même (données, ce qu'on construit, ce qui est fourni, les 7 sceaux, les 12 quêtes secondaires, les Veillées, le trésor Neo4j, le barème, le Grand Tableau, les rendus et les questions individuelles).
- Temps 2 (diapos 8 à 12, ~5 min) : les 4 réflexes techniques essentiels (une vérité / quatre fenêtres, statuts HTTP et ordre D17, pièges pilote MongoDB, boucle tests d'acceptation).
- Temps 3 (diapos 13 à 15, ~3 min) : vos 2 premières heures en 5 paliers (guide demarrage-pas-a-pas.md), les 13 guides, questions.
-->

---

<!-- header: Le projet · sujet -->

<!-- _class: aere z110 -->

## Le sujet : l'Almanach des prénoms (1900–2025)

<style scoped>
.g2 code { white-space: nowrap; }
</style>

<div class="g2" style="font-size: 0.74em; align-items: stretch;">
<div class="carte">
<b class="t">📊 Les données (Actes)</b>

- **Fichier des prénoms de l'INSEE** (édition 2025, Licence Ouverte) : toutes les naissances en France de **1900 à 2025**
- 3 échelles : **national** (`725 k`), **régional** (`1,9 M`), **départemental** (`4,0 M` lignes)
- **40 influences** datées en France (`influences-e.json` : films, séries, livres, sportifs…)
- **Extraits Wikidata** (pour le trésor Neo4j)

</div>
<div class="carte vert">
<b class="t">🏛️ Ce que fait votre application</b>

On tape un prénom dans l'**Almanach** et on découvre sa vie :
- son **podium** et sa place dans son époque
- sa **courbe** en part des naissances, son **zénith** et son **déclin**
- sa **carte** par département
- les **échos** (influences potentielles) autour de ses vagues
- un **Oracle (serveur MCP)** qu'un agent IA (Copilot, Claude Code, Codex…) interroge à votre place

</div>
</div>

<div class="bandeau" style="margin-top: 0.5rem; font-size: 0.78em; text-align: left;">
⚖️ <b>Règle de la Greffe</b> : aucun prénom réel d'étudiant dans le code ou les tests, aucune journalisation des prénoms consultés, et toujours « influence potentielle » (jamais une cause prouvée).
</div>

<!--
(1 min 15)

Raconter en 30 s le point de départ : les Actes de l'INSEE de 1900 à 2025, le récit de la Greffe-Haute (issue 00 « Le Banquet ») qui pose des idées reçues sur les prénoms (mode, fléau, signe des temps, légende d'Adolphe…) que les chiffres seuls permettent de trancher.

Insister sur la règle d'éthique et de vie privée : aucun prénom réel de membre ou de proche dans les tests ou captures, aucun stockage/journal des prénoms consultés (le journal des requêtes Javalin est coupé dans le gabarit), et corrélation ≠ causalité.
-->

---

<!-- header: Le projet · environnement -->

<!-- _class: aere z105 -->

## Pile technique : ce qui est fourni, ce que vous construisez

<div class="g2" style="font-size: 0.72em; align-items: stretch;">
<div class="carte">
<b class="t">📦 Fourni dans votre gabarit</b>

- **Codespace prêt** : Java 25, MongoDB 9.0, `./mvnw` (liste de dépendances **fermée**)
- **Chargeur des Archives** (`seed`) → `brut_nat`, `brut_dpt`, `brut_reg` + Chimères publiques
- **Routes Javalin déjà branchées** (répondent `501` tant que le service reste à écrire)
- **Plomberie prête** : `Cle.de`, `Parametres` (D2/D17), `ErreurMetier`, serveur `/mcp`, `Enveloppe`, `Oracle.decrire`/`parSexe`, ressource Codex
- **Composants front** (`courbe.js`, fonds SVG `carte.js`) et **tests d'acceptation** `@Disabled`

</div>
<div class="carte vert">
<b class="t">🔨 À construire par votre équipe</b>

Pour chaque mission, une **tranche verticale** complète :

1. **Modèle & pipeline MongoDB** (`seed`, `precalcul`, agrégations : le calcul vit dans MongoDB)
2. **Service Java** dans la classe de la mission (`p1/Forge.java`, `p2/Podium.java`…)
3. **Outil MCP** en parité exacte avec la route (`outils()`)
4. **Vue du tableau de bord** (`api.js`, `almanach.js`)
5. **Documentation & tests** (Veillées V1 à V7)

</div>
</div>

<p class="petit" style="margin-top: 0.35rem; font-size: 0.74em;">Commandes figées (appelées par le correcteur automatique) :<br><code style="white-space: nowrap;">./mvnw -q package -DskipTests</code> · <code style="white-space: nowrap;">java -jar target/app.jar seed | precalcul --quetes … | serve --port 7070</code></p>

<!--
(1 min)

Rassurer les étudiants : ils ne partent pas d'une feuille blanche. Tout ce qui est répétitif ou fragile (chargeur CSV/ZIP, serveur Javalin, gestionnaire d'erreurs, validation Parametres, transport MCP Streamable HTTP, helpers Oracle.decrire / Oracle.parSexe, dessin SVG courbe.js et carte.js) est déjà écrit et testé.

Rappel ferme : ne pas ajouter de dépendance au pom.xml (le correcteur compile avec le sien) et ne rien modifier dans .github/.
-->

---

<!-- header: Le projet · quête principale -->

<!-- _class: aere -->

## La quête principale : les 7 sceaux de l'Almanach (40 pts)

<style scoped>
table { display: table; width: 100%; font-size: 0.68em; }
td, th { padding: 0.25em 0.5em; }
td:first-child { white-space: nowrap; }
</style>

| Sceau | Jalon | Ce que vous construisez | Points |
|---|---|---|---:|
| **P1 · La Forge** | **S6** | Socle `prenoms` (graphies fusionnées) + `totaux` + index ; autocomplétion, fiche dense, année, stats | **7** |
| **P2 · Le Podium** | **S6** | Podium d'une période (`$facet`, `partTop10`, `k50`, rang D11) et position d'un prénom | **6** |
| **P3 · La Courbe** | **S6** | Série dense 1900–2025 en part du même sexe, lissage 3 ans, croissances `r1` et `r5` (`$densify` + fenêtre) | **6** |
| **P4 · Le Zénith** | **S7** | Cycle de vie : pic, montée, demi-vie, censure à gauche/droite (Astres montants) | **5** |
| **P5 · La Carte** | **S7** | Modèle départemental justifié + indice géographique + carte coloriée *(facultatif en binôme)* | **6** |
| **P6 · Le Grimoire** | **S7** | Collection `influences` (validateur `$jsonSchema` + `$expr` dans MongoDB), CRUD, avant/après | **6** |
| **P7 · L'Oracle** | **S7** | Outil composite `comparer_prenoms`, ressource Codex, 3 conversations réelles (`ORACLE.md`) | **4** |

<div class="box" style="margin-top: 0.4rem; font-size: 0.69em;">
🔑 <b>P1 débloque tous les autres sceaux</b> : dès que <code>prenoms</code> et <code>totaux</code> sont forgés, P2 et P3 (puis P4 à P6) se font <b>en parallèle</b>.
</div>

<!--
(1 min 15)

Parcourir rapidement les 7 sceaux pour donner la vue d'ensemble :
- S6 (cette semaine) : P1, P2, P3 (que des lectures + construction du socle P1).
- S7 (semaine prochaine) : P4 à P7 (dont les écritures + validateur MongoDB en P6 et le serveur MCP complet avec Copilot, Claude Code ou Codex en P7).
- Sur les 40 pts : 34 vérifiés par le correcteur automatique + 6 points lus (1 par sceau P2 à P7 pour la vue ou ORACLE.md).
- Binômes : dispensés de P5 dans le socle (ramené sur 40), et peuvent prendre P5 comme quête secondaire.
-->

---

<!-- header: Le projet · quêtes, Veillées, trésor -->

<!-- _class: aere -->

## Au-delà du socle : quêtes secondaires, Veillées et trésor

<style scoped>
.g3 code { white-space: nowrap; }
.g3 li { margin: 0.06em 0; }
</style>

<div class="g3" style="font-size: 0.63em; align-items: stretch;">
<div class="carte vert">
<b class="t">🎯 12 quêtes secondaires</b>

Au choix, déclarées dans `quetes.yml` avec un **porteur** :
- **★ Apprenti** (6 pts) : `S-OMBRES`, `S-SUZERAINS`
- **★★ Compagnon** (9 pts) : `S-COURONNES`, `S-RADAR`, `S-SONS`, `S-MIXITE`, `S-FEUX`, `S-PARENT`, `S-ENQUETE`, `S-TERROIRS`
- **★★★ Maître** (12 pts) : `S-EXPLOSIONS`, `S-REVENANTS`

**Emplacements** : `2` (binôme), `3` (trio), `4` (quatuor). Plafond **25 pts**.

</div>
<div class="carte">
<b class="t">🕯️ 7 Veillées (V1 à V7)</b>

Qualité et documentation (**35 pts**) :
- **V1** `ARCHITECTURE.md` (modèles, tailles, décisions)
- **V2** `INDEX.md` (`explain` avant/après, ESR)
- **V3** Honnêteté (unités, limites, ton)
- **V4** `ORACLE.md` (3 conversations MCP)
- **V5** `CARNET.md` (légendes tranchées)
- **V6** `IA.md`, `CONTRIBUTIONS.md`, essai à froid
- **V7** Tests sur petit jeu, code propre

</div>
<div class="carte violet">
<b class="t">💎 Trésor Neo4j (bonus)</b>

`S-GRAPHE` · **La Toile des Échos** (★★★) :
- **Hors emplacements** (à part dans `quetes.yml`)
- Relie les Actes aux extraits **Wikidata** (œuvres, personnages, célébrités) dans **Neo4j** (`r510-neo4j start`)
- Jusqu'à **+10 points** (plafonné à 100)

</div>
</div>

<div class="warn" style="margin-top: 0.35rem; font-size: 0.68em;">
⚠️ <b>Deux conditions pour toucher 100 % des quêtes secondaires</b> : atteindre <b>24/40 sur les 7 sceaux</b> (sinon prorata, ex. ÷ 2 à 12/40) et livrer une application <b>cohérente</b> (note d'aboutissement /15 → coefficient de 40 % à 100 %).
</div>

<!--
(1 min 15)

Expliquer l'esprit :
- Pas besoin de tout faire : un trio choisit 3 quêtes secondaires (issue s0 donne des parcours types : Prudent, Équilibré, Ambitieux, Grand Œuvre).
- Mieux vaut 3 quêtes bien intégrées dans l'Almanach (atteignables depuis la fiche d'un prénom, avec unités et explications) que 3 quêtes dures mais décousues.
- Exemple chiffré à donner à l'oral pour 20 pts réussis en quêtes secondaires (formule S × min(1, QP/24) × (0,4 + 0,6 × Ab/15)) :
  - 30/40 aux sceaux + 15/15 en aboutissement → 20 × 1 × 1,0 = 20 pts ;
  - 30/40 aux sceaux + 0/15 (appli décousue) → 20 × 1 × 0,4 = 8 pts ;
  - 12/40 aux sceaux + 15/15 en aboutissement → 20 × 0,5 × 1,0 = 10 pts.
- Les Veillées V1 à V7 ne se font pas le 2 janvier à minuit : elles se remplissent au fil de l'eau (tailles collStats après P1, explain après P1/P3, IA.md dès aujourd'hui).
-->

---

<!-- header: Le projet · évaluation -->

<!-- _class: aere z105 -->

## Évaluation, deux Miroirs et Grand Tableau

<style scoped>
table { display: table; width: 100%; font-size: 0.72em; }
td, th { padding: 0.25em 0.5em; }
</style>

| Composante | Points | Comment c'est vérifié |
|---|---:|---|
| **7 sceaux (P1 à P7)** | **40** | Correcteur automatique (34 pts) + 6 pts lus (vues P2–P6, `ORACLE.md` P7) |
| **Quêtes secondaires** (3 en trio) | **25** | Valeur × justesse × **cohérence** (40 à 100 %, selon l'aboutissement /15) × prorata si sceaux < 24/40 |
| **Note technique et artistique** | **35** | 20 pts qualité technique + 15 pts aboutissement (35 critères dans V1–V7) |
| **Bonus graphe (Neo4j)** | **+10** | Hors emplacements, note d'équipe plafonnée à 100 |

<div class="g2" style="margin-top: 0.5rem; font-size: 0.7em; align-items: stretch;">
<div class="carte orange">
<b class="t">🪞 Deux Miroirs : E ∪ Ɛ et E′</b>

Vos calculs sont joués deux fois : sur le **jeu public** (Actes + Chimères publiques Ɛ) puis sur un **jeu privé E′** (autres totaux, autres Chimères). Toute valeur écrite en dur échoue.

</div>
<div class="carte">
<b class="t">📋 Le Grand Tableau</b>

Mis à jour chaque jour : affiche vos **sceaux** (acquis / confirmés), vos **motifs bloquants**, vos tests et votre activité git. Ce sont des **repères, jamais une note**.

</div>
</div>

<!--
(1 min 10)

Clarifier les deux notions clés :
1. Les Chimères publiques (Ɛ) sont déjà dans donnees/ et chargées par seed : ce sont des prénoms inventés (OSMERINE, ORVYN, LAEVINE…) qui testent les cas limites (pic en 1900, trous, ex aequo, fusion de graphies). Le jeu privé E′ contient d'autres Chimères et change les totaux N : impossible de tricher.
2. Le Grand Tableau (https://iutinfoaix-r510.github.io/grand-tableau/) permet de repérer tôt un problème bloquant (compilation, délai de seed, dépendance non autorisée) ; la note officielle est calculée hors ligne après la clôture.
-->

---

<!-- header: Le projet · organisation -->

<!-- _class: aere z105 -->

## Travail en équipe, rendus et questions individuelles (S8)

<style scoped>
.g3 code { white-space: nowrap; }
</style>

<div class="g3" style="font-size: 0.68em; align-items: stretch;">
<div class="carte">
<b class="t">🌿 Branches, issues et PR</b>

- **30 issues** créées automatiquement dans votre dépôt d'équipe
- Un **auteur** et un **relecteur** par mission (notés en commentaire)
- **1 branche** par morceau (`feat/p1-socle`), commits clairs, **PR relue pour de vrai** (`Refs #N` / `Closes #N`)
- `quetes.yml` + `IA.md` à tenir dès aujourd'hui
- **Contrat** : l'issue et ses **errata datés** ; elle fait foi

</div>
<div class="carte orange">
<b class="t">📅 Sauvegarder & rendre</b>

- `r510-sauver "msg"` : sauvegarde sur GitHub (**pas** un rendu)
- `r510-rendre` (depuis `main`) : pose un tag `submit/…` → accusé de réception dans **Releases** (ce n'est pas une note)
- **5 rendus au plus** (fin S7, fin S8, puis final)
- Clôture : **dim. 3 janvier 2027, 23&nbsp;h&nbsp;59** (heure du push)

</div>
<div class="carte violet">
<b class="t">🎤 Questions individuelles</b>

- **Séance S8** : **6 minutes**, dans votre codespace, **sans IA ni autre aide**
- Expliquer puis **modifier** n'importe quelle fonctionnalité **écrite ou relue** (historique arrêté le **mer. 16/12 au soir**)
- **Note** = min(100, équipe × (0,6 + 0,5&nbsp;q))
- `q` = 70 % questions + 30 % contributions (git/PR)

</div>
</div>

<p class="petit" style="margin-top: 0.4rem;">🤖 <b>IA autorisée</b> (Copilot en mode agent, Claude Code, Codex… documentés dans <code>IA.md</code>). Un détecteur d'IA peut déclencher un entretien, jamais une pénalité automatique : c'est votre compréhension qui compte.</p>

<!--
(1 min 15)

Points de vigilance à bien marteler :
1. Relire une PR « LGTM » sans comprendre engage le relecteur : en S8, tout ce qu'on a écrit OU relu peut être demandé.
2. L'historique pour les questions individuelles est arrêté mercredi 16/12 au soir, mais le travail livré après S8 et jusqu'au 3 janvier compte pleinement dans la note d'équipe.
3. Ne jamais fermer ni fusionner la PR « Feedback » ouverte par Classroom 50.
-->

---

<!-- header: Réflexes techniques -->

<!-- _class: lead -->
<!-- _header: "" -->

# 4 réflexes techniques pour bien coder

Architecture · Contrats D17 · Pilote MongoDB · Tests d'acceptation

<!--
(10 s)

Transition vers le deuxième temps (~5 minutes) : les 4 réflexes techniques qui évitent 90 % des blocages pendant S6 et S7. Tout le reste est détaillé dans les guides.
-->

---

<!-- header: Réflexe 1 · architecture -->

<!-- _class: aere -->

## 1. Un seul service pour l'API, la vue, l'agent IA et les tests

<img src="assets/schemas/s6-une-verite.svg" alt="Un seul service pour quatre usages (une vérité, quatre fenêtres). À gauche, le calcul est écrit une seule fois : un pipeline MongoDB exécuté par un service Java (Forge.fiche). Au centre, deux accès appellent ce même service sans rien recalculer : la route REST GET /api/prenoms/{sexe}/{cle} (déjà fournie) et l'outil MCP fiche_prenom (à écrire), qui produisent le même JSON. À droite, les consommateurs : le tableau de bord dans le navigateur, l'agent IA (Copilot, Claude Code, Codex) et le test d'acceptation qui vérifie la route et la parité entre la route et l'outil MCP." style="display:block; width:100%; margin:0.05rem auto 0;">

<div class="g2" style="margin-top: 0.35rem; font-size: 0.7em; align-items: stretch;">
<div class="box">

✅ **Une vérité, quatre fenêtres** : 1 pipeline + 1 service → la route (fournie) et l'outil MCP appellent le même code et renvoient le même JSON.

</div>
<div class="warn">

❌ **À éviter** : recopier la requête ou arrondir autrement dans l'outil MCP → les réponses divergent, le test de **parité** échoue. 📜 `architecture.md`.

</div>
</div>

<!--
(1 min 15)

Suivre le schéma de gauche à droite :
- Le calcul vit dans MongoDB (pipeline d'agrégation, jamais de boucle Java sur les documents).
- Le service Java reçoit ses paramètres en texte, rend un org.bson.Document (ou lève ErreurMetier).
- La route (fournie dans Forge, Podium, Courbe…) et l'outil MCP appellent le MÊME service et passent par le même Json.MAPPER : la parité route / outil est garantie automatiquement.
- Exemple déjà branché dans le gabarit : ServiceSante → GET /api/sante + outil MCP sante.
-->

---

<!-- header: Réflexe 2 · contrats D17 -->

<!-- _class: aere z105 -->

## 2. Statuts HTTP : qui renvoie quoi ? (Codex D17)

<style scoped>
table { display: table; width: 100%; font-size: 0.67em; }
td, th { padding: 0.32em 0.45em; }
td:first-child { white-space: nowrap; font-weight: bold; text-align: center; }
td code { white-space: nowrap; }
.s400 { color: #c0392b; }
.s200 { color: #00684a; }
.cols-statuts { display: grid; grid-template-columns: 1.28fr 0.92fr; gap: 1rem; align-items: stretch; }
.pile { display: flex; flex-direction: column; gap: 0.55rem; font-size: 0.68em; }
.pile pre { font-size: 0.88em; margin: 0.25em 0 0; }
</style>

<div class="cols-statuts">
<div>

| Statut | Quand (ordre D17) | Exemple du projet |
|---|---|---|
| <span class="s400">400</span> | Paramètre refusé par le contrat ou incohérent | `limite=0`, `sexe=X`, `debut > fin` |
| <span class="s400">422</span> | Valide, mais hors des données `[1900, 2025]` | `annee=2026`, `r5` avant `1905` |
| <span class="s400">404</span> | Prénom ou identifiant inconnu | `/api/prenoms/F/ZZYZX` |
| <span class="s200">200</span> | Réponse normale (**même liste vide**) | `debut=XQZ` → `{"resultats": []}` |

<p class="petit" style="margin-top: 0.35rem;">Les statuts <b>201</b> (création) et <b>204</b> (suppression) de P6 sont déjà posés par la route fournie.</p>

</div>
<div class="pile">

<div class="carte vert">
<b class="t">📦 <code>Parametres</code> fait 400 et 422 pour vous</b>

```java
int a = Parametres.dansLesActes(
    Parametres.entier(annee, "annee"), "annee");
```

Même contrôle pour la route et l'outil MCP (qui renvoie `isError: true`, `donnees: null`).

</div>

<div class="carte">
<b class="t">⚙️ Réponses automatiques du gabarit</b>

- **501** : service pas encore écrit (`Sceau.aFaire`)
- **500** : exception imprévue (voir la trace)
- **503** : requête refusée par MongoDB

</div>

</div>
</div>

<div class="warn" style="margin-top: 0.35rem; font-size: 0.7em;">
⚠️ <b>Deux pièges classiques</b> : ne ramenez jamais une borne en silence (<code>limite=0</code> → <b>400</b>, pas <code>1</code>) ; une recherche sans résultat renvoie <b>200</b>, jamais 404. 📜 <code>docs/guides/api-http.md</code>.
</div>

<!--
(1 min 15)

Insister sur trois points simples :
1. La différence 400 vs 422 : 400 quand le contrat refuse la forme, le domaine ou la cohérence (limite=0, debut > fin) ; 422 quand la valeur est bien formée mais hors des données [1900, 2025] (annee=2026).
2. La bonne nouvelle : la classe Parametres est fournie dans le gabarit (sexe, entier, entierEntre, dansLesActes, periode, cle). En l'appelant dans le service, les erreurs 400 et 422 sortent dans le bon ordre D17, et Oracle.outil les traduit automatiquement en isError: true côté MCP.
3. Un 501 au départ est tout à fait normal (le service lève encore Sceau.aFaire) ; un 503 signale en général un opérateur MongoDB mal écrit dans un Document.parse.
-->

---

<!-- header: Réflexe 3 · pilote MongoDB -->

<!-- _class: aere -->

## 3. Du playground à Java : 3 pièges à éviter dès P1

<style scoped>
.cols-code { display: grid; grid-template-columns: 0.92fr 1.08fr; gap: 0.9rem; align-items: stretch; }
.cols-code > div { display: flex; flex-direction: column; }
.cols-code .etiquette code { text-transform: none; }
.cols-code pre { font-size: 0.58em; line-height: 1.32; flex: 1; margin-bottom: 0; }
.g3-pieges { display: grid; grid-template-columns: 0.94fr 1.18fr 0.88fr; gap: 0.85rem; align-items: stretch; font-size: 0.66em; }
.g3-pieges code { white-space: nowrap; }
</style>

<div class="cols-code">
<div>

<p class="etiquette">1. prototyper dans VS Code (<code>Ctrl+Alt+R</code>)</p>

```js
db.brut_nat.aggregate([
  { $match: { rares: { $ne: true } } },
  { $group: {
      _id: { cle: "$cle", sexe: "$sexe" },
      total: { $sum: "$n" } } }
])
```

</div>
<div>

<p class="etiquette">2. porter en Java (classes d'aide ou <code>Document.parse</code>)</p>

```java
brut.aggregate(List.of(
    Aggregates.match(Filters.ne("rares", true)),
    Document.parse("""
        {$group: {_id: {cle: '$cle', sexe: '$sexe'},
                  total: {$sum: '$n'}}}"""),
    new Document("$out", "prenoms")
)).allowDiskUse(true).toCollection();
```

</div>
</div>

<div class="g3-pieges" style="margin-top: 0.45rem;">
<div class="carte rouge">
<b class="t">① Toujours <code>.toCollection()</code></b>
Sans <code>toCollection()</code> après <code>&#36;out</code> ou <code>&#36;merge</code>, rien n'est exécuté : collection vide, zéro erreur.
</div>
<div class="carte orange">
<b class="t">② Loi du Régulateur</b>
✅ <code>find({_id: {cle, sexe}})</code> → <b>IXSCAN</b><br>
❌ <code>find({"_id.cle": …})</code> → <b>COLLSCAN</b> (refusé)
</div>
<div class="carte">
<b class="t">③ Calcul dans MongoDB</b>
Jamais de boucle Java sur les documents (exigé par la DoD et le délai <code>seed</code> de 4 min).
</div>
</div>

<p class="petit" style="margin-top: 0.3rem;">📜 Guides <code>docs/guides/mongodb-java.md</code> (pipelines, écritures P6) et <code>regulateur-et-explain.md</code> (index, <code>explain</code>).</p>

<!--
(1 min 15)

Rappeler que Document.parse("""…""") accepte directement la syntaxe du playground (clés sans guillemets, apostrophes), mais qu'une faute de frappe dans un opérateur ne se voit qu'à l'exécution (503).

Insister sur les 3 pièges de P1 :
1. .toCollection() obligatoire pour exécuter $out / $merge (et .allowDiskUse(true) pour les gros tris/groupes).
2. La Loi du Régulateur (issue Codex) : le correcteur active le profileur pendant les routes ciblées (autocomplétion, fiche, série, carte, influences…) et vérifie l'absence de COLLSCAN.
3. Les écritures (insertOne, replaceOne, getMatchedCount, validateur 121) ne servent qu'à partir de P6 en S7 : tout est dans mongodb-java.md.
-->

---

<!-- header: Réflexe 4 · tests d'acceptation -->

<!-- _class: aere -->

## 4. Du rouge au vert : les tests d'acceptation

<style scoped>
.cols-test { display: grid; grid-template-columns: 1.32fr 0.88fr; gap: 0.9rem; align-items: stretch; font-size: 0.68em; }
.cols-test .etiquette code { text-transform: none; }
.cols-test .err pre { font-size: 0.84em; margin: 0.2em 0 0.35em; white-space: pre; }
.cols-test .carte p.ref { margin: 0.35em 0 0; }
</style>

<img src="assets/schemas/s6-rouge-vert.svg" alt="Boucle des tests d'acceptation, du rouge au vert. 1 : retirer @Disabled. 2 : construire le jar et lancer seed. 3 : lancer ./mvnw test -Dgroups=P1. Si rouge : corriger puis relancer 3 si seul le service a changé, ou repasser par 2 si seed a changé. Si vert : 4, PR relue puis fusion sur main." style="display:block; width:100%; margin:0.05rem auto 0;">

<div class="cols-test" style="margin-top: 0.35rem;">
<div class="err">

<p class="etiquette">lire un échec en 5 secondes (<code>P1ForgeAcceptationTest</code>)</p>

```text
Cas P1-annee-2024 (GET /api/annees/2024) : 1 écart
  - $.naissances.F : attendu 293980, obtenu 293985
```

1<sup>re</sup> ligne : le **cas** et l'**URL** à rejouer au `curl` ; le chemin JSON pointe l'écart. Au départ, `501` est normal.

</div>
<div class="carte orange">
<b class="t">🪞 Miroir privé E′</b>

Le correcteur automatique joue **sa propre copie** des tests, sur `E ∪ Ɛ` **et** sur `E′` : rien en dur, ne modifiez pas les tests livrés.

<p class="ref">📜 <code>docs/guides/tests.md</code></p>
</div>
</div>

<!--
(1 min)

Insister sur la boucle de rétroaction :
- Retirer @Disabled → ./mvnw test -Dgroups=P1 → lire la 1re ligne d'un échec → corriger le service → relancer.
- Piège classique : si vous modifiez Forge.construire (dans seed), il faut refaire ./mvnw -q package -DskipTests ET java -jar target/app.jar seed avant de relancer le test !
- Ne pas paniquer devant « 107 échecs » au tout début sur P1 : ils passent au vert par blocs (stats/annee → autocompletion → fiche) au fil des 5 paliers.
-->

---

<!-- header: Démarrer maintenant -->

<!-- _class: aere z105 -->

## Vos 2 premières heures : P1 en 5 paliers guidés

<div class="bandeau" style="font-size: 0.84em; padding: 0.4rem 1rem; text-align: left;">
🧭 Suivez <code>docs/guides/demarrage-pas-a-pas.md</code> dans l'ordre : un point de contrôle à chaque palier !
</div>

<style scoped>
table { display: table; width: 100%; font-size: 0.67em; }
td, th { padding: 0.28em 0.45em; }
td:first-child, td:nth-child(2), td code { white-space: nowrap; }
</style>

| Palier | Durée | Ce que vous faites | Vérification immédiate |
|---|---:|---|---|
| **0 · Prise en main** | 15 min | `package`, `seed`, `serve`, `quetes.yml`, branche `feat/p1-socle` | `/api/sante` 200 · `-Dgroups=gabarit` vert (57 tests) |
| **1 · Socle P1** | 30 min | Playground `explorer-archives.mongodb.js` → `Forge.construire` + `seed` | `mongosh` : `46 493` prénoms, `252` totaux |
| **2 · 1<sup>res</sup> routes** | 20 min | `Forge.stats()` + `Forge.annee()` (avec `Parametres`), retirer `@Disabled` | `curl` + **premiers cas P1 verts !** |
| **3 · Recherche + MCP** | 30 min | `autocompletion()` + index `{cle, sexe}` + 1<sup>er</sup> outil `chercher_prenoms` | Barre de recherche vivante · `IXSCAN` |
| **4 · Fiche + PR** | 30 min | `fiche()` (densifié) + `fiche_prenom` (`Oracle.parSexe`) + bandeau front | **`P1` 100 % vert** · 1<sup>re</sup> PR relue → **P2 & P3 en parallèle** |

<p class="petit" style="margin-top: 0.3rem;">Avant de sortir : <code>r510-sauver "feat(p1): ..."</code> et renseignez <code>IA.md</code> dès aujourd'hui.</p>

<!--
(1 min 15)

Insister sur l'approche progressive :
- Ne pas essayer de tout lire ni de tout coder d'un coup.
- Le Palier 0 prend 15 min et valide que tout marche.
- Le Palier 1 démarre dans un playground VS Code exactement comme aux TP1–TP3 (explorer-archives.mongodb.js) avant de porter le pipeline dans Forge.construire.
- Dès le Palier 2, on a déjà des tests d'acceptation verts ; au Palier 3, le tableau de bord prend vie en direct ; au Palier 4, P1 est fusionné et l'équipe se sépare sur P2 et P3 en parallèle.
-->

---

<!-- header: Les guides -->

<!-- _class: aere z120 -->

## Treize guides dans `docs/guides/`

<style scoped>
.g3 > div { font-size: 0.69em; }
.g3 ul { margin: 0.15em 0 0; padding-left: 1.05em; }
.g3 li { margin: 0.34em 0; line-height: 1.32; }
.g3 code { white-space: nowrap; }
</style>

<p class="petit" style="margin: 0 0 0.4rem;">Des exemples exécutés sur votre gabarit, cités section par section dans chaque issue.</p>

<div class="g3" style="align-items: stretch;">
<div class="carte vert"><b class="t">Démarrer</b>

- **`demarrage-pas-a-pas.md`** : les 5 paliers
- `lancement.md` : `seed`, `serve`, base propre
- `architecture.md` : couches, `ARCHITECTURE.md`
- `equipe-et-rendu.md` : PR, `quetes.yml`, rendu

</div>
<div class="carte"><b class="t">Coder</b>

- `api-http.md` : contrats, statuts D17, `curl`
- `mongodb-java.md` : pilote, `$out`, écritures
- `tests.md` : tests d'acceptation et vos tests
- `front.md` : `api.js`, `courbe.js`, `carte.js`

</div>
<div class="carte"><b class="t">Approfondir</b>

- `mcp-et-agent.md` : outils MCP, agents IA
- `regulateur-et-explain.md` : index, `explain`
- `statistiques.md` : parts, lissage, seuils
- `unicode-et-cle.md` : accents, `Cle.de`

</div>
</div>

<p class="petit" style="margin-top: 0.4rem;">Et pour préparer la séance S8 : <code>questions-individuelles.md</code>.</p>

<!--
(30 s)

Les 13 guides remplacent les annexes de cours. Insister sur le premier en vert : demarrage-pas-a-pas.md est celui à ouvrir dès maintenant.
-->

---

<!-- header: "" -->
<!-- _class: lead -->

# Des questions ?

**Sébastien Nedjar** (GA1) · **Leïla Sakli Miled** (GA2)
IUT d'Aix-Marseille, département Informatique

<div style="margin-top: 1.2rem; font-size: 0.85em;">

[iutinfoaix-r510.github.io/projet](https://iutinfoaix-r510.github.io/projet/)
sebastien.nedjar@univ-amu.fr · leila.SAKLI@univ-amu.fr

</div>

<div class="bandeau" style="margin-top: 1.6rem; text-align: left; font-size: 0.88em;">

🎯 **Dès maintenant** : ouvrir le codespace, lire l'issue `00` puis suivre <code style="white-space: nowrap;">docs/guides/demarrage-pas-a-pas.md</code> (Palier 0 vert dans les 15 premières minutes, <code style="white-space: nowrap;">r510-sauver</code> avant de sortir).

</div>

<!--
(20 s)

Laisser place aux questions sur la constitution des équipes, le fonctionnement de GitHub Classroom, le barème ou le démarrage, puis lancer les équipes sur le Palier 0.
-->

---

## Crédits

<div class="petit">

**Ce support** : R5.Real.10, IUT d'Aix-Marseille, sous licence [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.fr). Schémas (`assets/schemas/s6-*.svg`) conçus pour ce cours ; pile technique : Java 25, MongoDB 9.0.4, pilote Java `mongodb-driver-sync` 5.14.0, Javalin 7.2.4, SDK MCP 2.1.0.

**Données du projet** : fichier des prénoms de l'INSEE, édition 2025 (Licence Ouverte) ; extraits Wikidata (CC0) ; fonds de carte IGN.

**Pour aller plus loin** : [pilote Java, agrégation](https://www.mongodb.com/docs/drivers/java/sync/current/aggregation/) · [`$merge`](https://www.mongodb.com/docs/manual/reference/operator/aggregation/merge/) · [codes de statut HTTP (MDN)](https://developer.mozilla.org/fr/docs/Web/HTTP/Status) · [Model Context Protocol](https://modelcontextprotocol.io/) · [JUnit 5](https://docs.junit.org/current/user-guide/)

</div>

<!--
(Hors minutage : diapo de référence, laissée en fin de support.)
-->
