**Audit léger, #731 : conforme avec réserves.** Aucun constat bloquant ni majeur sur le code. Un critère de l'issue reste à faire avant la PR : l'annotation de l'ADR 0009. J'ai audité `/home/user/outil_usp/R/engine.R` au md5 `c795d05d403efd1beb71a89097e3c6c9`, inchangé en fin d'audit. Je n'ai rien écrit dans le dépôt ; mes essais sont dans `/tmp/claude-0/s/524208687384/scratchpad/audit-731/`.

## Reste à faire (hors du code)

- **ADR 0009, l. 28** : il décrit encore `saveRDS(res, version = 3, compress = FALSE)` et cite l'encodage natif parmi les causes de dépendance. L'annotation est un critère de #731 et n'est pas dans le diff.
- **`CONTEXT.md` l. 384 et `docs/latex/doc_tests_usp.tex` l. 23219-23221** : ils disent encore « objet sérialisé ». C'est la surface documentaire pour `docwriter` et `architect`.
- Si la branche se terminait sans ces corrections, ce serait une affirmation fausse de la documentation sur le code, donc un constat majeur.

## Points éprouvés

| Point | Mesure | Résultat |
|---|---|---|
| Collisions (`b.R`) | 72 objets choisis (attributs, noms, `NULL`, listes imbriquées, séparateurs, imitation d'un en-tête de nœud, NA texte et "NA", nom `NA` et "NA", facteurs, dates, data.frames, dimensions) | 72 empreintes |
| Collisions, au hasard | 2 585 objets imbriqués distincts | 2 585 empreintes |
| Tracés et rapport (`a.R`) | 26 fonctions `plot_*` (toutes sauf `plot_calibration`), en base R et en plotly, puis `rapport_html()` en PNG et en interactif ; primes, primes à δ̂ intérieur, réserve n° 1, réserve n° 2 | empreinte inchangée partout, et égale à celle écrite dans le rapport |
| Options hostiles (`OutDec = ","`, `scipen = 999`, `digits = 15`) | calcul, empreinte et rapport, sur les 4 cas | même empreinte, objet `identical()`, options restaurées |
| Restauration sur erreur | `test_outdec.R`, 19 points d'entrée, deux jeux d'options | 116 assertions sur 116 |
| `digits` et `scipen` sur un nombre rendu (`e.R`) | `engine_ecrire_csv()` sous `digits = 3`, `scipen = -10` | valeurs écrites en 17 chiffres, relues au bit près |
| Objets de la version 4.0.0 (`c.R`, moteur extrait de l'étiquette) | δ̂ intérieur, réserve n° 2, résultat refusé | empreinte rendue pour les trois ; rapport produit pour les deux résultats valides |
| Références | les 7 `.rds` de `tests/reference/` lus par `engine_empreinte()` | acceptés, 0,05 à 0,12 s |
| Entrées exotiques | 11 formes (complexe, fonction, symbole, environnement…) sur les arguments de `run_engine()` | aucun objet rendu n'est refusé par `engine_empreinte()` |

**Coût** : à B = 9 999, environ 1 s en lognormale (0,025 s avant) et 0,16 s en réserve n° 2. Le rapport PNG entier prend 2,7 s. Un objet de 3 millions de nombres prend 17,5 s. À B = 999, valeur par défaut, le coût est négligeable.

**Réserve sur les entrées exotiques** : dans plusieurs combinaisons, `run_engine()` lève lui-même une erreur, donc il n'y a pas d'objet à éprouver. C'est du même ordre que le mineur m-1 d'`audit-1`. Je n'ai pas comparé au moteur d'avant.

## Les tests neufs verraient-ils la disparition du correctif ?

Oui. J'ai exécuté cinq moteurs mutés :

| Mutation | Résultat |
|---|---|
| `scipen` non posé | `test_outdec.R` échoue |
| `digits` non posé | `test_outdec.R` échoue |
| retour à `saveRDS` version 3 | `test_rapport_html.R` échoue, 12 assertions |
| préfixe de longueur des textes retiré | échoue, 1 assertion (« NA texte et "NA" ») |
| attributs autres que les noms ignorés | échoue, 3 assertions |

Sans mutation, les deux fichiers passent (code 0). Les cas négatifs sont réels et les noms lus existent.

## Textes et commentaires

Ils disent vrai, au mineur 1 près. Le texte du rapport et le champ `statut` décrivent la recette employée.

## Mineurs (une ligne chacun)

1. `R/engine.R`, en-tête du § 7quater et `.empreinte_texte_canonique()` : « ne dépend pas de la locale » est faux pour un texte non ASCII sans marque d'encodage. « é » natif donne `0b70c7a0…` sous C.UTF-8 et `ae8d371a…` sous C, où il se confond avec le texte littéral `<c3><a9>` ; je n'ai pas trouvé de tel texte dans un résultat du moteur.
2. `tests/unitaires/test_rapport_html.R`, « deux textes et un texte sur deux lignes » : ce cas ne prouve pas le rôle du préfixe de longueur, car il passe encore sans lui (mutation 4) ; seul « NA texte et "NA" » le garde.
3. `tests/unitaires/test_rapport_html.R` : seul `plot_qqnorm()` est tracé avant comparaison ; la stabilité après les autres tracés et après `rapport_html()` à δ̂ intérieur n'est vérifiée que par mon essai.
4. Coût de l'empreinte multiplié par 40 environ à B = 9 999 en lognormale ; ni mesuré ni dit dans le diff.

## Constat hors périmètre

- `R/display_helpers.R`, `rapport_html()` : sous `scipen = -10`, 36 lignes du rapport changent, horodatage compris (« 50 » devient « 5e+01 »). Les nombres et l'empreinte restent justes. Sous `scipen = 999`, `digits = 3` et `OutDec = ","`, seules les 2 lignes d'horodatage changent. La mise en forme de l'affichage n'est pas protégée par la garde du moteur. Gravité mineure ; critère ADR 0018 : aucun.

## Questions pour `actuary`

Aucune : le diff ne touche ni `detail` ni `reference` du registre des tests.

## Non couvert

- Batterie complète, `test_reproductibilite.R` et `concordance_doc_moteur.R` : non lancés, selon la consigne. L'accord des calculs aux références reste donc à confirmer par la session.
- Windows, une locale française et une version de R autre que 4.3.3.
