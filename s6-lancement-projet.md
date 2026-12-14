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
.couv { display: grid; grid-template-columns: 1.45fr 0.75fr; gap: 1.4rem; align-items: center; margin-top: -2.2em; }
.couv > img { width: 100%; height: auto; max-height: 420px; object-fit: contain; }
</style>

<div class="couv">
<div>

# Lancer le projet

**R5.Real.10 - Nouveaux paradigmes de base de données**

Séance 6 · le projet · semaine du 7 décembre 2026

<p class="question">Comment passer des fichiers INSEE bruts à l'Almanach : une application web et un serveur MCP fiables, testés et expliqués ?</p>

<p class="clin">« La Greffe ne juge pas un prénom : elle l'enregistre. »</p>

</div>
<img src="assets/illustrations/s6-couverture.jpg" alt="Illustration : à l'aube, trois jeunes clercs descendent les marches de la tour de la Greffe-Haute vers la ville ; l'un tient une lanterne, un autre un rouleau, le troisième un registre, et un long parchemin vierge se déroule devant eux.">
</div>

<!--
(30 s)

Présentation complète de lancement du projet (environ 20 à 23 minutes, 20 diapos + crédits) :
- Temps 0 (diapos 2 à 6, ~5 min) : l'univers et le résultat (le Banquet, l'appel aux Clercs et le lexique, la fiche d'un prénom, le podium, la carte et le Grimoire, une vraie conversation avec l'Oracle).
- Temps 1 (diapos 7 à 12, ~7 min) : le projet lui-même (données, ce qu'on construit, ce qui est fourni, les 7 sceaux, les 12 quêtes secondaires, les Veillées, le trésor Neo4j, le barème, le Grand Tableau, les rendus et les questions individuelles).
- Temps 2 (diapos 13 à 17, ~5 min) : les 4 réflexes techniques essentiels (une vérité / quatre fenêtres, statuts HTTP et ordre D17, pièges pilote MongoDB, boucle tests d'acceptation).
- Temps 3 (diapos 18 à 20, ~3 min) : vos 2 premières heures en 5 paliers (guide demarrage-pas-a-pas.md), les 13 guides, questions.
-->

---

<!-- header: Le projet · l'univers -->

<!-- _class: aere -->

## Le Banquet de la Greffe-Haute

<style scoped>
.recit { display: grid; grid-template-columns: 0.66fr 1.34fr; gap: 1.1rem; align-items: stretch; }
.recit > img { width: 100%; height: 100%; max-height: 535px; object-fit: cover; border-radius: 10px; box-shadow: 0 2px 8px rgba(0, 0, 0, 0.25); }
.recit .texte { font-size: 0.68em; display: flex; flex-direction: column; gap: 0.55rem; }
.recit .texte p { margin: 0; }
.recit .carte ul { margin: 0; }
</style>

<div class="recit">
<img src="assets/illustrations/s6-banquet.jpg" alt="Illustration : un soir de givre, dans une cuisine aux murs de pierre, quatre convives se disputent autour d'une soupe de châtaignes. La greffière en chef, plume à l'oreille, son frère marchand de cartes au sourire malicieux, son époux maître de rhétorique qui vient de reposer son verre si fort que le vin a sauté, et un contrôleur à lunettes qui tient son carnet à souches.">
<div class="texte">

**Nommelande** tient le compte de ses enfants depuis 1900. Chaque année, chaque prénom, chaque bailliage : tout est inscrit dans les **Actes**, qui dorment aux Archives de la Greffe-Haute.

Un soir de givre, chez Ermengarde, greffière en chef, son frère Bertolde annonce le prénom de son fils à naître : **Attila**. Le ton monte autour de la soupe de châtaignes.

<div class="carte orange">
<b class="t">🍷 Trois sentences restent sur la table</b>

« C'est **une mode**, elle passera. » « C'est **un fléau**. » « C'est **un signe des temps**. » Chacun est sûr de lui, et personne ne peut rien prouver.

</div>

<div class="carte vert">
<b class="t">📜 Le lendemain, Ermengarde ouvre les Actes</b>

- ATTILA : **255** garçons depuis 1900, dont **20 en 2024**, son plus haut niveau
- avec ATILLA (565) et ATILA (115), le prénom est près de **4 fois** plus porté qu'on ne le croyait
- ARYA : **725** filles pour la seule année 2025

</div>
</div>
</div>

<!--
(1 min 15)

Raconter l'issue 00 « Le Banquet », qui est le point de départ du dépôt de chaque équipe : à lire en entier avant d'écrire une ligne de code.

Le ressort : quatre convives cultivés, sûrs d'eux, qui se disputent sur des prénoms… et aucun ne peut prouver ce qu'il avance. Les chiffres de la carte verte viennent des Actes (fichier INSEE 2025) : chacun avait un peu raison et beaucoup tort.

Garder pour la suite la dernière légende d'Anselin (« plus personne ne s'appelle Adolphe depuis la guerre ») : ne pas la trancher ici, c'est le travail du Carnet des légendes (Veillée V5).
-->

---

<!-- header: Le projet · l'univers -->

<!-- _class: aere -->

## Clercs, la Greffe vous appelle

<style scoped>
.appel { display: grid; grid-template-columns: 0.62fr 1.38fr; gap: 1.1rem; align-items: start; }
.appel > div:first-child { display: flex; flex-direction: column; gap: 0.5rem; }
.appel img { width: 100%; border-radius: 10px; box-shadow: 0 2px 8px rgba(0, 0, 0, 0.25); }
.appel .mission { font-size: 0.62em; }
.appel .mission p { margin: 0; }
.appel table { display: table; width: 100%; font-size: 0.6em; }
.appel td, .appel th { padding: 0.22em 0.5em; }
.appel td:first-child { white-space: nowrap; }
</style>

<div class="appel">
<div>
<img src="assets/illustrations/s6-sceaux.jpg" alt="Illustration : un grand almanach relié de cuir, fermé par des rubans et scellé de sept sceaux de cire rouge, chacun frappé d'un symbole : une enclume, un podium, une courbe, un soleil, une carte, un grimoire et un œil. Une bougie, une plume et un encrier sont posés à côté.">
<div class="carte vert mission">
<b class="t">🎯 Votre quête</b>

Ouvrir l'**Almanach**, scellé par sept sceaux, pour que chacun y lise la vie d'un prénom. Puis tenir le **Carnet des légendes** et choisir vos **quêtes secondaires**.

</div>
</div>
<div>

| Dans le récit | Dans le projet |
|---|---|
| **Les Actes**, **les Archives** | le fichier des prénoms de l'INSEE ; les collections `brut_*` de MongoDB |
| **Clercs**, **études** | vous, vos équipes |
| **L'Almanach** et ses **sept sceaux** | votre application ; les missions P1 à P7 de la quête principale |
| **L'Oracle** | votre serveur MCP sur `/mcp`, qu'interroge un agent IA |
| **Le Grimoire**, **un écho** | la collection `influences` ; une influence **potentielle**, jamais une cause |
| **Le Voile** | le secret statistique : prénoms rares absents, valeurs arrondies à 5 |
| **Les Chimères**, **les Miroirs** | des prénoms inventés pièges ; le jeu public E et le jeu privé E′ |
| **Le Carnet**, **les Veillées** | `CARNET.md`, des idées reçues tranchées ; la documentation et les tests (V1 à V7) |

<div class="bandeau" style="margin-top: 0.45rem; font-size: 0.66em; text-align: left;">
⚖️ <b>La Greffe ne juge pas un prénom : elle l'enregistre.</b> Le récit est pour le plaisir, le contrat pour le travail : aucun terme du récit n'apparaît dans un contrat.
</div>

</div>
</div>

<!--
(1 min)

Le lexique complet est dans l'issue 00. Ici, seulement les mots qu'ils entendront dès cette séance.

Insister sur la dernière ligne : les issues parlent deux langues. Le récit donne envie, le contrat dit ce qui est noté. En cas de doute, c'est le contrat de l'issue (et ses errata datés) qui fait foi, jamais le récit.
-->

---

<!-- header: Le projet · le résultat -->

<!-- _class: aere -->

## Le résultat : la vie d'un prénom, en une page

<style scoped>
.resultat { display: grid; grid-template-columns: 0.72fr 1.28fr; gap: 1.1rem; align-items: start; }
.resultat > div:first-child { display: flex; flex-direction: column; gap: 0.5rem; font-size: 0.64em; }
.resultat > div:first-child p { margin: 0; }
.resultat img { width: 100%; border-radius: 10px; box-shadow: 0 2px 8px rgba(0, 0, 0, 0.25); }
.resultat ul { margin: 0; padding-left: 1.1em; }
</style>

<div class="resultat">
<div>
<img src="assets/illustrations/s6-ouvert.jpg" alt="Illustration : l'almanach grand ouvert, ses sept sceaux brisés éparpillés sur la table. Sur ses pages de parchemin, dessinés à l'encre : une courbe qui monte jusqu'à un sommet puis redescend, la carte d'un pays découpé en provinces teintées de bleu et un podium à trois marches.">

On tape un prénom, l'Almanach raconte sa vie :

- combien de naissances, et quand (**P1**)
- sa **courbe** en part des naissances (**P3**)
- son **zénith** et son déclin, ou sa montée (**P4**)

</div>
<div>
<img src="assets/captures/s6-fiche-arya.jpg" alt="Capture de la fiche d'ARYA (filles) dans l'Almanach de référence : badge « Astre montant », 5 670 naissances de 1997 à 2025, zénith en 2025 à 2,50 ‰ (part lissée), montée en 8 ans, pas encore de demi-vie (censure à droite). La courbe en part des naissances du même sexe, brute et lissée, reste à zéro jusqu'en 2010 puis monte en flèche jusqu'à 2025, avec la ligne de mi-hauteur.">
<p class="legende">Capture de l'Almanach de référence, sur les vraies données. Le vôtre peut être plus sobre : il doit être juste, cohérent et expliqué.</p>
</div>
</div>

<!--
(1 min)

Montrer que la fiche répond déjà à la dispute du Banquet : ARYA n'est pas « une mode qui passe », c'est un astre montant, qui n'a pas encore atteint son zénith en 2025.

Préciser que ces captures viennent de la solution de référence : elles donnent une idée du résultat, pas un modèle graphique à copier. Le tableau de bord n'a pas d'exigence graphique forte ; ce qui compte, c'est la justesse des calculs, les unités affichées et la cohérence entre les vues.
-->

---

<!-- header: Le projet · le résultat -->

<!-- _class: aere -->

## Et aussi : le podium, la carte et le Grimoire

<style scoped>
.vues { display: grid; grid-template-columns: 0.78fr 1.22fr; gap: 1rem; align-items: start; }
.vues .pile { display: flex; flex-direction: column; gap: 0.6rem; }
.vues figure { margin: 0; }
.vues img { width: 100%; border-radius: 8px; box-shadow: 0 2px 8px rgba(0, 0, 0, 0.25); }
.vues figcaption { font-size: 0.56em; margin-top: 0.3rem; line-height: 1.3; }
</style>

<div class="vues">
<figure>
<img src="assets/captures/s6-carte-arya.jpg" alt="Capture de la carte d'ARYA (filles) de 2015 à 2025 : les départements sont coloriés selon l'indice géographique, du bleu (moins qu'en moyenne) au rouge (plus qu'en moyenne), avec les départements d'outre-mer en vignettes et un zoom sur Paris et la petite couronne.">
<figcaption><b>P5 · Carte</b> : où un prénom est plus ou moins donné qu'ailleurs, département par département.</figcaption>
</figure>
<div class="pile">
<figure>
<img src="assets/captures/s6-podium.jpg" alt="Capture de la vue Podium de 1900 à 2025, tous sexes : le top 10 rassemble 10,5 % des 87 686 660 naissances recensées ; MARIE (2 230 220), JEAN, PIERRE, MICHEL, ANDRE, JEANNE, LOUIS, PHILIPPE, RENE et ALAIN.">
<figcaption><b>P2 · Podium</b> : les prénoms les plus donnés d'une période, et la place d'un prénom dans son année.</figcaption>
</figure>
<figure>
<img src="assets/captures/s6-grimoire.jpg" alt="Capture du Grimoire : « Échos de ARYA (F) : influence potentielle », Game of Thrones arrivé en France en 2011, part moyenne 0,01 ‰ les 5 ans avant et 0,19 ‰ les 3 ans après.">
<figcaption><b>P6 · Grimoire</b> : les échos d'un prénom (avant, après) et le catalogue des influences, qu'on peut modifier.</figcaption>
</figure>
<div class="box" style="margin: 0; font-size: 0.6em;">
🔗 Toutes les vues parlent du <b>même prénom</b> : on passe de la fiche à la carte et aux échos sans le retaper. C'est la <b>cohérence</b> qui fait l'aboutissement, et elle compte dans la note.
</div>
</div>
</div>

<!--
(1 min)

Parcourir les trois vues, toujours avec ARYA quand c'est possible :
- le podium répond à « qu'est-ce qui était à la mode à telle époque ? » et situe un prénom dans son année (rien n'est conservé de ce qu'on tape) ;
- la carte (P5, facultative en binôme) montre un indice géographique, pas un nombre de naissances ;
- le Grimoire relie ARYA à Game of Thrones : 0,01 ‰ avant, 0,19 ‰ après. Toujours dire « influence potentielle » : la série n'est pas une cause prouvée.
-->

---

<!-- header: Le projet · le résultat -->

<!-- _class: aere -->

## L'Oracle consulte l'Almanach à votre place

<style scoped>
.oracle { display: grid; grid-template-columns: 0.6fr 1.4fr; gap: 1.1rem; align-items: start; }
.oracle > img { width: 100%; border-radius: 10px; box-shadow: 0 2px 8px rgba(0, 0, 0, 0.25); }
.conv { font-size: 0.62em; display: flex; flex-direction: column; gap: 0.5rem; }
.conv p { margin: 0; }
.conv .outils code { white-space: nowrap; }
</style>

<div class="oracle">
<img src="assets/illustrations/s6-oracle.jpg" alt="Illustration : dans une petite salle d'archives, une sphère de cristal bleu lumineuse repose sur un piédestal de pierre ; des fils de lumière en partent vers un almanach ouvert couvert de courbes et vers les rayonnages de registres. Un jeune clerc en robe simple, debout à côté, lui pose une question.">
<div class="conv">

<div class="carte violet">
<b class="t">🧑 La question, posée à un agent IA dans le codespace</b>

« Mon oncle dit que le prénom Arya, pour une fille, c'est une mode passagère qui va retomber. Qu'en disent les Actes de l'Almanach ? »

</div>

<p class="outils">🔧 L'agent choisit seul deux outils de l'Oracle : <code>cycle_prenom</code> (P4), puis <code>verdicts_prenoms</code> (quête secondaire S-PARENT).</p>

<div class="carte vert">
<b class="t">🔮 La réponse</b>

« D'après les Actes de l'Almanach (fichier INSEE 1900-2025), Arya chez les filles n'a pas encore atteint son sommet : son point le plus haut est en 2025, la dernière année connue. […] Sa montée s'étale sur environ 8 ans et l'Almanach ne la classe pas comme une « mode éclair ». Comme le prénom monte encore, les données ne permettent pas de mesurer la vitesse à laquelle il retombera : votre oncle n'a donc ni tort ni raison pour l'instant. »

</div>

<p class="legende">Conversation réelle : Claude Code relié à l'Oracle de la solution de référence, le 10/12/2026. Copilot et Codex se branchent de la même façon (guide <code>mcp-et-agent.md</code>).</p>

</div>
</div>

<!--
(1 min)

C'est le sceau P7 et la Veillée V4 : vos outils MCP rendent le même JSON que vos routes, et un agent IA s'en sert pour répondre à une question en français. Les trois conversations de ORACLE.md seront de cette forme.

Faire remarquer la prudence de la réponse : l'agent ne dit que ce que les outils lui ont rendu. Si vos outils sont faux, la réponse sera fausse avec la même assurance : d'où les tests de parité entre route et outil.
-->

---

<!-- header: Le projet · sujet -->

<!-- _class: aere z110 -->

## Le sujet : l'Almanach des prénoms (1900–2025)

<style scoped>
.sujet { display: grid; grid-template-columns: 0.5fr 1fr 1fr; gap: 0.9rem; align-items: stretch; font-size: 0.68em; }
.sujet code { white-space: nowrap; }
.sujet > img { width: 100%; height: 100%; object-fit: cover; border-radius: 10px; box-shadow: 0 2px 8px rgba(0, 0, 0, 0.25); }
</style>

<div class="sujet">
<img src="assets/illustrations/s6-archives.jpg" alt="Illustration : Ermengarde, greffière en chef, une lanterne à la main, descend l'escalier de pierre des Archives de la Greffe-Haute : de hautes voûtes, des rayonnages sans fin chargés de registres reliés, et sur un pupitre un grand registre ouvert couvert de colonnes.">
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

Le récit vient d'être posé (diapos 2 et 3) : ici, ce qu'il y a de réel derrière les Actes, le fichier INSEE de 1900 à 2025, et ce que l'application en fait. Les idées reçues du Banquet (mode, fléau, signe des temps, légende d'Adolphe…) ne se tranchent qu'avec ces chiffres.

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

## Travail en équipe, rendus et questions individuelles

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
- Clôture : **lun. 18 janvier 2027, 23&nbsp;h&nbsp;59** (heure du push)

</div>
<div class="carte violet">
<b class="t">🎤 Questions individuelles</b>

- **25 et 26 janvier** : **6 minutes**, dans votre codespace, **sans IA ni autre aide**
- Expliquer puis **modifier** n'importe quelle fonctionnalité **écrite ou relue** (historique arrêté **au rendu**)
- **Note** = min(100, équipe × (0,6 + 0,5&nbsp;q))
- `q` = 70 % questions + 30 % contributions (git/PR)

</div>
</div>

<p class="petit" style="margin-top: 0.4rem;">🤖 <b>IA autorisée</b> (Copilot en mode agent, Claude Code, Codex… documentés dans <code>IA.md</code>). Un détecteur d'IA peut déclencher un entretien, jamais une pénalité automatique : c'est votre compréhension qui compte.</p>

<!--
(1 min 15)

Points de vigilance à bien marteler :
1. Relire une PR « LGTM » sans comprendre engage le relecteur : aux questions individuelles, tout ce qu'on a écrit OU relu peut être demandé.
2. L'historique pour les questions individuelles est arrêté à la date de rendu, le lundi 18 janvier : le travail livré après S8 et avant cette date compte pleinement.
3. Ne jamais fermer ni fusionner la PR « Feedback » ouverte par Classroom 50.
-->

---

<!-- header: Réflexes techniques -->

<!-- _class: lead -->
<!-- _header: "" -->

<style scoped>
.titre-img { display: grid; grid-template-columns: 1.1fr 0.9fr; gap: 1.6rem; align-items: center; }
.titre-img ol { font-size: 0.95em; margin-top: 0.6em; }
.titre-img > img { width: 100%; height: auto; max-height: 420px; object-fit: contain; }
</style>

<div class="titre-img">
<div>

# 4 réflexes techniques pour bien coder

1. Architecture
2. Contrats D17
3. Pilote MongoDB
4. Tests d'acceptation

</div>
<img src="assets/illustrations/s6-reflexes.jpg" alt="Illustration : l'établi d'un clerc, éclairé à la bougie, où sont rangés côte à côte quatre instruments : un compas sur un plan de façade, une balance, un trousseau de clés scellé et une loupe posée sur une liste de cases cochées.">
</div>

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

| Palier | Durée | Ce que vous faites | C'est réussi quand… |
|---|---:|---|---|
| **0 · Prise en main** | 15 min | Chacun construit l'application, charge les données et lance le serveur | le tableau de bord s'ouvre |
| **1 · Le socle** | 30 min | Réunir les lignes de l'INSEE : **un document par prénom et par sexe**. Le code est donné, à comprendre étape par étape | `seed` annonce `46493` prénoms et `252` totaux |
| **2 · Une mission complète** | 30 min | Compter les prénoms : un **pipeline**, une **route**, un **écran** | « 46 493 prénoms » s'affiche en haut de la page |
| **3 · La recherche** | 30 min | Trouver les prénoms qui commencent par `MAE`, à l'écran puis pour l'agent IA | les suggestions apparaissent quand on tape |
| **4 · La fiche** | 30 min | Montrer la vie d'un prénom, année par année | un clic ouvre la fiche, et les tests de P1 sont verts |

<div class="box" style="margin-top: 0.4rem; padding: 0.35rem 1rem; font-size: 0.68em;">👥 <b>Paliers 0 à 2 : toute l'équipe ensemble.</b> Ensuite, chacun prend sa part : la fin de P1, P2 ou P3. Avant de partir : <code>r510-sauver</code>.</div>

<!--
(1 min 15)

Insister sur l'approche progressive :
- Ne pas essayer de tout lire ni de tout coder d'un coup.
- Le Palier 0 prend 15 min et valide que tout marche.
- Les détails techniques (méthodes, commandes, tests) sont dans le guide, pas sur la diapo. Au Palier 2, ne pas oublier annee() et l'activation du test d'acceptation (§ 3.2 et 3.3). Rappeler de renseigner IA.md dès le premier jour.
- Le Palier 1 démarre dans un playground VS Code exactement comme aux TP1–TP3 : le code du socle est donné dans le guide (§ 2), à exécuter étape par étape et à savoir expliquer, avant de le porter dans Forge.construire.
- Le Palier 2 mène une première mission complète, /api/stats, du pipeline jusqu'au bandeau du tableau de bord, toute l'équipe ensemble : P2 à P6 ont la même forme. On a déjà des tests d'acceptation verts, la PR du socle est fusionnée et l'équipe se répartit la fin de P1, P2 et P3. Au Palier 3, la barre de recherche prend vie ; au Palier 4, P1 est terminé.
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

<p class="petit" style="margin-top: 0.4rem;">Et pour préparer les questions individuelles : <code>questions-individuelles.md</code>.</p>

<!--
(30 s)

Les 13 guides remplacent les annexes de cours. Insister sur le premier en vert : demarrage-pas-a-pas.md est celui à ouvrir dès maintenant.
-->

---

<!-- header: "" -->
<!-- _class: lead -->

<style scoped>
.fin { display: grid; grid-template-columns: 1.25fr 0.75fr; gap: 1.2rem; align-items: center; }
.fin figure { margin: 0; text-align: center; }
.fin figure img { width: 100%; height: auto; max-height: 300px; object-fit: contain; }
.fin figcaption { font-size: 0.62em; font-style: italic; color: var(--gris, #5b6573); margin-top: 0.2em; }
</style>

<div class="fin">
<div>

# Des questions ?

**Sébastien Nedjar** (GA1) · **Leïla Sakli Miled** (GA2)
IUT d'Aix-Marseille, département Informatique

<div style="margin-top: 1.2rem; font-size: 0.85em;">

[iutinfoaix-r510.github.io/projet](https://iutinfoaix-r510.github.io/projet/)
sebastien.nedjar@univ-amu.fr · leila.SAKLI@univ-amu.fr

</div>
</div>
<figure>
<img src="assets/illustrations/s6-suite.jpg" alt="Illustration : le soir, trois jeunes clercs penchés sur l'Almanach, un grand livre fermé par sept sceaux de cire rouge ; les trois premiers sont brisés, et l'un des clercs pose le doigt sur le quatrième.">
<figcaption>En S7 : trois sceaux déjà brisés ?</figcaption>
</figure>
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

**Illustrations** (`assets/illustrations/s6-*.jpg`) : générées par IA avec Magnific pour ce cours, d'après le récit de l'issue 00 du projet. **Captures** (`assets/captures/s6-*.jpg`) : l'Almanach de la solution de référence du projet, sur les données ci-dessus.

**Pour aller plus loin** : [pilote Java, agrégation](https://www.mongodb.com/docs/drivers/java/sync/current/aggregation/) · [`$merge`](https://www.mongodb.com/docs/manual/reference/operator/aggregation/merge/) · [codes de statut HTTP (MDN)](https://developer.mozilla.org/fr/docs/Web/HTTP/Status) · [Model Context Protocol](https://modelcontextprotocol.io/) · [JUnit 5](https://docs.junit.org/current/user-guide/)

</div>

<!--
(Hors minutage : diapo de référence, laissée en fin de support.)
-->
