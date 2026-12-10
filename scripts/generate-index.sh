#!/bin/bash
# Génère _site/index.html, la page d'accueil du site Pages.
#
# Une ligne de tableau par séance (S1 à S8). Le support d'une séance est
# le premier fichier s<N>-*.md trouvé à la racine du dépôt : s'il existe,
# la ligne donne les liens HTML et PDF ; sinon, elle indique « À venir ».
#
# Appelé par :
# - .github/workflows/marp-pages.yml (étape Generate index page)
# - scripts/build-all.sh (build local complet)

set -euo pipefail

cd "$(dirname "$0")/.."
mkdir -p _site

# Nom (sans .md) du support de la séance $1, ou chaîne vide.
support_de() {
  local f
  for f in s"$1"-*.md; do
    if [ -f "$f" ]; then
      echo "${f%.md}"
      return 0
    fi
  done
  echo ""
}

seance_row() {
  local num="$1" semaine="$2" titre="$3" tp="$4" slug
  slug=$(support_de "$num")
  if [ -n "$slug" ]; then
    cat <<ROW
      <tr>
        <td class="seance">S${num}</td>
        <td class="sem">${semaine}</td>
        <td><a href="${slug}.html">${titre}</a></td>
        <td class="tp">${tp}</td>
        <td class="formats"><a href="${slug}.html">HTML</a><a href="${slug}.pdf">PDF</a></td>
      </tr>
ROW
  else
    cat <<ROW
      <tr>
        <td class="seance">S${num}</td>
        <td class="sem">${semaine}</td>
        <td>${titre}</td>
        <td class="tp">${tp}</td>
        <td class="a-venir">À venir</td>
      </tr>
ROW
  fi
}

ROWS=$(
  seance_row 1 "23/11" "MongoDB, documents et CRUD"                                  "TP1"
  seance_row 2 "23/11" "Documents imbriqués, tableaux, initiation à l'agrégation"    "TP1 (suite)"
  seance_row 3 "30/11" "Requêtes avancées, pipeline d'agrégation, index"             "TP2"
  seance_row 4 "30/11" "Modéliser à partir des requêtes, patterns de conception"      "TP3"
  seance_row 5 "7/12"  "Du relationnel au graphe : Neo4j et Cypher"                  "TP4 (Neo4j)"
  seance_row 6 "7/12"  "Lancement du projet : une vérité, un contrat, un test (missions P1 à P3)" "Projet"
  seance_row 7 "14/12" "Point d'étape ; missions P4 à P7, agent IA"                   "Projet"
  seance_row 8 "14/12" "Consignes des questions individuelles"                       "Projet"
)

cat > _site/index.html <<HTMLEOF
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Points cours · R5.Real.10</title>
  <link rel="preload" href="/charte/polices/space-grotesk.woff2" as="font" type="font/woff2" crossorigin>
  <link rel="preload" href="/charte/polices/figtree.woff2" as="font" type="font/woff2" crossorigin>
  <!-- Charte commune des pages du module : dépôt IUTInfoAix-R510/charte. -->
  <link rel="stylesheet" href="/charte/charte.css">
  <style>
    .r5-texte table { display: table; width: 100%; }
    .r5-texte td.seance { font-family: var(--r5-titre); font-weight: 600; color: var(--r5-encre); white-space: nowrap; }
    .r5-texte td.sem, .r5-texte td.tp { white-space: nowrap; }
    .r5-texte td.formats a + a::before { content: "·"; display: inline-block; margin: 0 .45rem; color: var(--r5-doux); }
    .a-venir { color: var(--r5-doux); font-style: italic; }
    .r5-licence { font-size: .9rem; color: var(--r5-doux); }
  </style>
</head>
<body class="r5-doc">
<nav class="r5-nav" aria-label="Navigation du module">
  <div class="r5-barre">
    <a class="r5-marque" href="/"><b>R5.10</b>Nouveaux paradigmes de BD</a>
    <ul>
      <li><a href="/syllabus/">Syllabus</a></li>
      <li><a href="/cours/" aria-current="page">Points cours</a></li>
      <li><a href="/#travaux">TP et projet</a></li>
      <li><a href="/#calendrier">Calendrier</a></li>
    </ul>
    <ul class="r5-droite">
      <li><a class="r5-externe" href="https://classroom50.org/">Classroom 50</a></li>
      <li><a class="r5-externe" href="https://github.com/IUTInfoAix-R510">GitHub</a></li>
    </ul>
  </div>
</nav>

<div class="r5-cadre sans-toc">
  <main class="r5-texte">
    <h1>Points cours</h1>
    <h2>Chaque séance de 4 h commence par un point cours : les notions à connaître avant d'attaquer le TP. L'énoncé du TP reste la référence.</h2>

    <table>
      <thead>
        <tr><th>Séance</th><th>Semaine du</th><th>Point cours</th><th>Travail</th><th>Diapositives</th></tr>
      </thead>
      <tbody>
${ROWS}
      </tbody>
    </table>

    <p>Énoncés en ligne : <a href="/tp1/">TP1</a>, <a href="/tp2/">TP2</a>, <a href="/tp3/">TP3</a>, <a href="/tp4/">TP4</a>, <a href="/projet/">projet</a>.
       Calendrier, évaluation et environnement de travail : <a href="/syllabus/">syllabus</a>. Tous les liens du module : <a href="/">page d'accueil</a>.</p>

    <p class="r5-licence">Supports générés depuis les sources Markdown avec <a href="https://marp.app/">Marp</a>.
       Ils sont diffusés sous licence <a href="https://creativecommons.org/licenses/by-nc-sa/4.0/deed.fr">CC BY-NC-SA 4.0</a>
       et reprennent des éléments de MongoDB for Academia (CC BY-NC-SA 3.0) :
       voir <a href="https://github.com/IUTInfoAix-R510/cours/blob/main/ATTRIBUTION.md">ATTRIBUTION.md</a>.
       <a href="https://github.com/IUTInfoAix-R510/cours">Dépôt source</a>.</p>
  </main>
</div>

<footer class="r5-pied">
  <div>
    <span>R5.Real.10 · BUT Informatique · IUT d'Aix-Marseille</span>
    <a href="/">Page d'accueil</a>
    <a href="/syllabus/">Syllabus</a>
    <a href="/cours/">Points cours</a>
  </div>
</footer>
</body>
</html>
HTMLEOF
