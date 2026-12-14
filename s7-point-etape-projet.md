---
marp: true
theme: r510
paginate: true
lang: fr
title: "Séance 7 : point d'étape du projet"
description: "R5.Real.10, point d'étape de la séance 7 (projet, sceaux P4 à P7)"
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
.couv { display: grid; grid-template-columns: 1.45fr 0.75fr; gap: 1.4rem; align-items: center; margin-top: -2.2em; }
.couv > img { width: 100%; height: auto; max-height: 420px; object-fit: contain; }
</style>

<div class="couv">
<div>

# Point d'étape

**R5.Real.10 - Nouveaux paradigmes de base de données**

Séance 7 · le projet · semaine du 14 décembre 2026

<p class="question">L'Almanach sera-t-il ouvert mercredi soir ?</p>

</div>
<img src="assets/illustrations/s7-couverture.jpg" alt="Illustration : le soir, trois jeunes clercs penchés sur l'Almanach, un grand livre fermé par sept sceaux de cire rouge ; les trois premiers sont brisés, et l'un des clercs pose le doigt sur le quatrième, à la lueur d'une bougie, sous un croissant de lune.">
</div>

<!--
(15 s)

Pas de point cours en S7 : une démonstration en direct de 15 minutes (diapo 2), l'annonce du code de départ (diapo 3, 2 min), puis un point d'étape de 5 à 10 minutes (diapo 4). Le fond (écritures en Java, validateur, MCP, explain, statistiques) est dans les guides du projet (docs/guides/ du dépôt de chaque équipe).

« L'Almanach est ouvert » quand les sept sceaux sont brisés : c'est le nom du jalon S7 (« S7 · L'Almanach ouvert », P4 à P7, échéance le mercredi 16/12 à 23 h 59, le même soir que l'arrêt de l'historique des questions individuelles).
-->

---

<!-- header: Séance 7 · une mission de bout en bout -->

<!-- _class: aere -->

## Toutes les missions ont la même forme

<style scoped>
table { display: table; width: 100%; font-size: 0.66em; }
td, th { padding: 0.3em 0.5em; }
td code { white-space: nowrap; }
td:first-child { white-space: nowrap; }
</style>

| Mission | 1 · Pipeline : à quelle question répond-il ? | 2 · Route (déjà écrite) | 3 · Ce qui s'affiche | 4 · Outil MCP |
|---|---|---|---|---|
| **P1** · la démo | Combien de prénoms dans les Actes ? | `/api/stats` | le bandeau | aucun |
| **P1** · la recherche | Quels prénoms commencent par MAE ? | `/api/prenoms` | les suggestions | `chercher_prenoms` |
| **P2** | Qui domine une période ? | `/api/podium` | le podium | `podium` |
| **P3** | Quelle part des naissances, chaque année ? | `/api/prenoms/…/serie` | la courbe | `serie_prenom` |
| **P4** | Quand est le sommet ? | `/api/prenoms/…/cycle` | le zénith sur la courbe | `cycle_prenom` |
| **P5** | Où le prénom est-il donné ? | `/api/carte/…` | la carte | `carte_prenom` |
| **P6** | Quels échos autour du prénom ? | `/api/prenoms/…/influences` | les échos sur la courbe | `influences_prenom` |

<div class="g2" style="margin-top: 0.5rem; font-size: 0.68em; align-items: stretch;">
<div class="box">

🔁 **À chaque fois** : le pipeline dans un playground, puis dans le **service** Java&nbsp;; un `curl`&nbsp;; la **vue** dans `api.js` et `almanach.js` ; enfin l'**outil MCP**, qui appelle le même service.

</div>
<div class="warn">

⚠️ **Le socle est à part** : `prenoms` et `totaux` sont construits une seule fois, par `seed`. Ils n'ont ni route ni vue : ils servent à toutes les missions.

</div>
</div>

<!--
(15 min, démonstration en direct ; garder la diapo affichée pendant que les équipes travaillent)

But : montrer UNE mission minuscule, du pipeline jusqu'à l'écran, puis faire reconnaître la même forme dans P2 à P6.

Départ : un dépôt où le socle est fini et où stats() répond encore 501. Déroulé répété le 13/12 sur le gabarit étudiant.

1. (2 min) L'écran d'abord. Ouvrir le tableau de bord et passer par les onglets « Un prénom », « Podium » et « Carte » : chaque exemple factice dit quelle route il attend (« cette courbe attend la série de GET /api/prenoms/{sexe}/{cle}/serie (P3) »). Question à la salle : « Que faut-il pour que cet écran montre de vrais chiffres ? »
   Puis : curl -si localhost:7070/api/stats → 501, « P1 : à faire ». La route existe, c'est le calcul qui manque.

2. (4 min) Le pipeline, dans un playground : d'abord le premier $group seul, pour montrer un document par clé, puis le second. Résultat : 46 493 couples, 43 477 clés, de 1900 à 2025. Puis la somme de totaux : 87 686 660 naissances.
   Le code complet (pipelines, service, vue) est au § 3.1 du guide de démarrage : le copier de là pendant la démo.

3. (4 min) Le service : recopier les deux pipelines dans Forge.stats() et renvoyer le Document. Ne pas toucher à routes(...) : montrer seulement la ligne qui appelle stats(). Reconstruire, relancer, refaire le même curl : 200, avec les vrais chiffres.

4. (3 min) La vue : stats() dans api.js, bandeauStats() dans almanach.js, l'appel au démarrage. Reconstruire, relancer, Ctrl+Maj+R : « 46 493 prénoms, de 1900 à 2025 ». Faire remarquer que le JavaScript n'a fait aucun calcul.

5. (2 min) Revenir au tableau, cacher les colonnes de droite avec la main et demander pour P2 puis P4 : « Quelle question ? Quelle route ? Qu'est-ce qui s'affiche ? » C'est une équipe qui répond, pas l'enseignant.

L'outil MCP ne fait pas partie de la démo : /api/stats n'en a pas. Dire seulement qu'il appelle le même service que la route, et que chercher_prenoms (§ 4.2 du guide) sera le premier. P7 réunit tous ces outils.

Ensuite : chaque équipe qui a fini son socle refait cette tranche (§ 3.1 du guide), tous les membres devant le même écran, avant de se répartir P2 et P3. Réunir les équipes bloquées sur le socle et monter le pipeline de prenoms avec elles, une étape à la fois (§ 2.2 du guide).
-->

---

<!-- header: Séance 7 · le code de départ -->

<!-- _class: aere -->

## P2 à P7 : un code de départ à compléter

<style scoped>
table { display: table; width: 100%; font-size: 0.95em; }
td, th { padding: 0.25em 0.5em; }
td:first-child { white-space: nowrap; }
pre { font-size: 0.95em; margin: 0.4rem 0 0.8rem; }
</style>

<div class="g2" style="font-size: 0.7em; align-items: stretch;">
<div class="box" style="font-size: 1em;">

**Déjà écrit, à copier** : les contrôles, la route, l'outil MCP et l'écran.

**À vous** : les étapes marquées `À VOUS`. Le guide donne le résultat attendu de chacune.

| Mission | Il vous reste |
|---|---|
| **P2** · le podium | 4 étapes |
| **P3** · la courbe | 3 étapes |
| **P4** · le zénith, après P3 | 2 étapes |
| **P5** · la carte | 2 étapes, et le modèle à justifier |
| **P6** · le Grimoire | 6 petites étapes |
| **P7** · l'Oracle, après P4 | 4 étapes, et 3 conversations |

</div>
<div class="carte"><b class="t">Pour l'avoir</b>

Dans votre codespace, sur votre branche :

```bash
r510-sauver
git fetch
git merge --no-edit origin/main
```

Reconstruisez le jar et relancez `serve`. Si P1 n'est pas branchée, la page affiche « **Il manque ici : …** » à la place de son chiffre.

Puis suivez le guide `docs/guides/code-de-depart.md`.

Il est aussi sur la page « Énoncé », onglet « Guides ».

</div>
</div>

<div class="warn" style="margin-top: 0.6rem; font-size: 0.7em;">

⚠️ **Mission déjà commencée ?** Gardez votre code : ce départ est facultatif, et le copier **écrase** votre fichier Java.

</div>

<!--
(2 min, juste après la démonstration)

Le message : la démonstration vient de montrer les quatre morceaux d'une mission. Pour P2 à P6, trois sont donnés ; il reste le cœur du pipeline. P7 n'a pas de route : il reste la somme, la part, les avertissements et la description de l'outil, puis les trois conversations d'ORACLE.md, que personne ne peut écrire à la place de l'équipe.

Montrer le fichier docs/guides/exemples/depart/Courbe.java et un commentaire « À VOUS », puis le tableau du § 3 du guide : chaque étape a sa valeur à obtenir. On écrit une étape, on reconstruit, on compare, on passe à la suivante.

À dire :
- La même fusion apporte le message « Il manque ici : « ? prénoms, de ? à ? » », envoyé à toutes les équipes le 14/12 : c'est le manque montré dans la démonstration. Il disparaît dès que le bandeau du § 3.1 du guide de démarrage est branché. Sans la fusion, une équipe qui travaille sur feat/p1-socle ne le voit pas.
- Copier ne suffit pas : tant que les étapes sont vides, l'application répond, mais ses réponses sont fausses ou incomplètes.
- Le code fourni doit être compris : il peut être demandé aux questions individuelles.
- Il est commun à toutes les équipes, et n'entre donc pas dans la comparaison entre équipes.
- Ce code suppose que le socle de P1 est fini.
- P4 et la dernière étape de P6 réutilisent la série de P3 : commencer par P3. P7 appelle le service de P4.

Les fichiers sont dans le dépôt de chaque équipe depuis le 13/12. Les issues P2 à P7 y renvoient, dans leur encadré « En bref ».
-->

---

<!-- header: Séance 7 · point d'étape -->

<!-- _class: aere -->

## Où en êtes-vous ? Les sceaux d'abord

<div class="g3" style="font-size: 0.66em; align-items: stretch;">
<div class="carte"><b class="t">Où en êtes-vous ?</b>

- P1 à P3 : tests d'acceptation **verts** chez vous, `seed` relancé
- Jalon « L'Almanach ouvert » : **P4 à P7**, mer. 16/12 au soir
- Sous **24/40** sur les sceaux, les quêtes secondaires comptent moins : les sceaux d'abord
- Le **contrat** d'une mission : son issue et ses **errata datés** ; en cas d'écart avec la page Énoncé, l'issue fait foi

</div>
<div class="carte"><b class="t">Aujourd'hui</b>

- P6 : le validateur est **dans MongoDB** (guide `mongodb-java.md`)
- P7 : client JUnit ou inspecteur MCP d'abord, Copilot ensuite (crédits limités)
- `quetes.yml` : quêtes secondaires déclarées, avec leur porteur
- Veillées V1 et V2 commencées

</div>
<div class="carte orange"><b class="t">📅 Dates</b>

- Un **premier rendu** ce soir : `r510-rendre` (cinq au plus)
- Historique des questions individuelles arrêté le **mer. 16/12 au soir** : chacun auteur ou relecteur, avec des PR **relues pour de vrai**

</div>
</div>

<div class="bandeau" style="margin-top: 0.7rem; font-size: 0.8em; text-align: left;">Un sceau est brisé quand son test d'acceptation passe sans rien en dur : le correcteur automatique le rejoue sur le jeu privé E′.</div>

<!--
(5 à 8 min, avec les questions)

Faire lever la main : combien d'équipes ont P1, P2 et P3 verts en local ? Qui a déjà fait un rendu ? Si le Grand Tableau est en ligne, montrer qu'on y lit sa rangée (sceaux acquis, motif bloquant) ; sinon, s'appuyer sur les tests d'acceptation locaux. Le Grand Tableau ne donne jamais de note.

Les trois erreurs vues en S6 (à remplir le jour même, à la main) :
1. …
2. …
3. …

Rappels, sans les détailler (ils sont dans les issues et les guides) :
- P6 écrit dans la base : le validateur ($jsonSchema et $expr, validationAction "error") est déclaré dans MongoDB, pas seulement en Java ; écritures et getMatchedCount dans le guide mongodb-java.md.
- P7 : tester les outils avec le client JUnit fourni ou l'inspecteur MCP, et ne solliciter Copilot en mode agent qu'une fois les outils justes (ORACLE.md demande trois conversations réelles).
- Les deux lots de quêtes secondaires sont publiés depuis le lancement ; seules les quêtes déclarées dans quetes.yml sont évaluées.
- Questions individuelles en S8 : tout ce que chacun a écrit ou relu, d'après l'historique arrêté le mercredi 16/12 au soir, peut lui être demandé, sans assistant IA. Une PR approuvée sans lecture se voit vite.
- Rendu final le dimanche 3 janvier 2027 à 23 h 59 : dernier tag submit/… poussé avant cette heure, cinq rendus au plus.
-->

---

<!-- header: "" -->

## Crédits

<div class="petit">

**Ce support** : R5.Real.10, IUT d'Aix-Marseille, sous licence [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.fr).

**Le projet** : issues, Codex et guides du dépôt de chaque équipe (`docs/guides/`) ; données du fichier des prénoms de l'INSEE (Licence Ouverte).

**Illustration** (`assets/illustrations/s7-couverture.jpg`) : générée par IA avec Magnific pour ce cours, d'après le récit de l'issue 00 du projet.

</div>

<!--
(Hors minutage.)
-->
