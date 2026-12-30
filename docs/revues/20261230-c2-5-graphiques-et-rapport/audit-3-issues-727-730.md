# Audit léger, `83642ff5..6351201e` (#730, #727) : **conforme**

Aucun constat bloquant ni majeur. Trois mineurs, sans correction demandée. Le md5 de `R/engine.R` est le même aux trois commits (`9749b198…`) : aucun résultat ne change. Dépôt intact : seul `docs/revues/20261230-c2-5-graphiques-et-rapport/` est non suivi, et il l'était déjà.

## #730, `note_bandes()`
- **Textes** : les huit chaînes de `.TEXTES_BANDES`, entités HTML décodées, sont identiques (`identical()`) à celles extraites d'`actuary-1`.
- **Choix du texte**, d'après les références versionnées :

| Cas | Texte H2 / H3 |
|---|---|
| `premium_interieur` (V3b) | 1 / 1 |
| `premium` (V1) | 3 / 3 |
| V3b, bornes conditionnelles mises à `NA`, bandes inconditionnelles tracées | 2 / 2 |
| V1 à B = 199 (rapport généré) | 4 / 4 |

  Les volumes constants, l'objet ancien, le graphique vide et `reserve2` sont couverts par les tests, qui passent.
- **V3b sans aucune bande tracée** : `NULL` pour les deux graphiques, alors que le tableau donne le texte 2.
  - Cet écart est acceptable. Le texte 2 parle des « bandes en aplat », absentes ici, et le sous-titre dit déjà « aucune bande » et « aucun contour (…) ».
  - D'après le code, il faudrait moins de 20 réplications exploitables en tout (`ENVELOPPE_QQ_B_MIN` = 20) alors que B ≥ 99. Je n'ai pas reproduit ce cas par un calcul réel, seulement en posant les bornes à `NA`.
  - L'en-tête de la fonction le documente (« aucune bande tracée »). À mentionner d'une ligne dans la PR.

## #727, impression partagée
- **Script** : identique à l'ancien, `\u00e0` et `\u2019` compris, sauf deux espaces après le dernier saut de ligne (6 868 contre 6 866 caractères). `node --check` passe sur le script extrait du rapport.
- **CSS** : aucune règle perdue ni modifiée. Seuls deux commentaires sont reformulés, et un second `@media print` est ouvert. L'ordre change dans la feuille, sans conflit de sélecteurs à la lecture.
- **Source unique** : `app.R` ne contient plus ni règle ni script. Dans l'en-tête de l'application, chacun figure une fois (assertion Shiny).
- **HTML interactif** :
  - ni `</script`, ni `</style`, ni `<!--` dans les constantes, qui sont en ASCII pur ;
  - une balise ouvrante et une fermante de plus par type, un seul script d'impression ;
  - aucun `src` ni `href` externe ;
  - UTF-8 valide.
- **Rapport PNG** : identique hors horodatage entre `7903387e` et `6351201e` (même md5), sans script. Depuis `83642ff5`, seules les deux notes de #730 s'ajoutent.
- **Avertissement sous la case** : exact. La capture part 800 ms après le rendu, une mention remplace l'image si elle n'est pas prête, et la version figée n'a aucun script.

## Tests

| Fichier exécuté | Au commit audité | Sur l'ancien code |
|---|---|---|
| `test_application.R` | 199 / 199 | 7 échecs (code de `83642ff5`) |
| `test_application_partie_2.R` | 266 / 266 | non lancé |
| `test_rapport_html.R` | 362 / 362 | 9 échecs (`83642ff5`) ; les 2 de #727 seuls (`7903387e`) |

- **Portée de #566 et #576 conservée** : mêmes motifs, cherchés dans les constantes. Les deux motifs `.bloc > h4` restent cherchés dans `app.R`, où sont leurs règles. L'emploi des constantes par l'application est vérifié à part, dans le source et dans l'en-tête rendu.
- **Contrôles qui peuvent échouer** : `ifnotfound = ""` donne un échec, non un faux succès, quand les constantes manquent. C'est vérifié par exécution.

## Mineurs (ADR 0018 : aucun critère)
1. `R/display_helpers.R`, `note_bandes()` : écart au tableau d'`actuary-1` décrit plus haut, sans cas réel connu.
2. `app.R`, `output$bloc_export` : sans le paquet plotly, l'avertissement parle de graphiques interactifs que le rapport n'aura pas. Lu dans le code, non exécuté ; le rapport signale lui-même l'absence du paquet.
3. `tests/unitaires/test_application.R:354` et `:373` : les assertions cherchent la ligne exacte `", CSS_IMPRESSION_GRAPHES, CSS_IMPRESSION_DETAIL)))),`. Une simple remise en forme les ferait échouer (faux échec, jamais faux succès).

## Non vérifié
- **Navigateur** : critère « PDF A4 des trois méthodes, rien de coupé ». Il revient à `app-review`, et #727 en dépend.
- **Batterie complète, reproductibilité et concordance** : non lancées, selon la consigne.

**Questions pour `actuary`** : aucune. Le diff ne touche aucun `detail` ni `reference` du registre des tests.

Mesures : `/tmp/claude-0/s/806248881350/scratchpad/audit-3` (`cmp.R`, `rap.R`, `nb.R`, journaux `new-*.log`, `mut*.log`).
