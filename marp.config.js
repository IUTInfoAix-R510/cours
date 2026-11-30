// Configuration Marp partagée par `npm run dev`, les scripts de build et le workflow Pages.
// Les supports utilisent des blocs HTML (mise en page, encadrés) : `html: true` les autorise.
// themeSet charge le thème commun des supports (themes/r510.css, « theme: r510 »).
//
// Liens internes par nom (ancres) : la navigation de Marp ne connaît que le numéro
// de diapo (#71). Pour ne pas écrire de numéro à la main, une diapo cible porte un
// marqueur <span id="ancre-NOM"></span>, et un lien vise href="#ancre-NOM". Au rendu,
// chaque lien est remplacé par le numéro de la diapo qui porte le marqueur. Un nom
// sans marqueur, ou présent deux fois, fait échouer la construction.

function resoudreAncres(html) {
    const ancres = new Map();
    const diapo = /<section\b[^>]*?\bid="(\d+)"[^>]*>([\s\S]*?)<\/section>/g;
    for (const [, numero, contenu] of html.matchAll(diapo)) {
        for (const [, nom] of contenu.matchAll(/\bid="ancre-([\w-]+)"/g)) {
            if (ancres.has(nom)) throw new Error(`Ancre « ${nom} » définie deux fois`);
            ancres.set(nom, numero);
        }
    }
    return html.replace(/href="#ancre-([\w-]+)"/g, (_, nom) => {
        if (!ancres.has(nom)) throw new Error(`Lien vers une ancre inconnue : « ${nom} »`);
        return `href="#${ancres.get(nom)}"`;
    });
}

module.exports = {
    html: true,
    themeSet: ['./themes'],
    engine: ({ marp }) => {
        const render = marp.render.bind(marp);
        marp.render = (markdown, env) => {
            const resultat = render(markdown, env);
            return { ...resultat, html: resoudreAncres(resultat.html) };
        };
        return marp;
    },
};
