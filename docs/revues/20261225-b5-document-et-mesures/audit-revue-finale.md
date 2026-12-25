*Rédigé par l'agent `audit` (IA), le 25/12/2026. Branche `claude/document-et-mesures` (B5, PR #683), tête `ac924cd`, base `21d482d`. Lecture seule ; essais dans `/tmp/claude-0/s/703221029068/scratchpad/audit-final`.*

# Revue finale complète de B5 (règle 10)

## 1. Conclusion

**Conforme avec réserves** : 0 bloquant, 0 majeur, 5 mineurs. Aucun résultat changé. Les critères des cinq issues sont tenus, avec une réserve pour #668 (m1). Les seize cases B5 de #672 sont justes. L'exécution officielle de #667 est reproduite à l'identique.

m1 et m2 touchent le `.tex` : à corriger **avant** le PDF. Les trois autres peuvent être écartés dans la PR (ADR 0018).

## 2. Constats

### m1, mineur (périmètre de #668) : un encadré prête encore aux références ce que la tête de section leur retire
- **Lieu** : `docs/latex/doc_tests_usp.tex:23042-23046`, « Articulation des deux corpus ».
- **Texte** : « Les références des fiches établissent ce que calcule chaque test ; celles de la présente section établissent ce que vaut le résultat », en portant sur « les vitesses de convergence […] et les fondements théoriques du bootstrap ».
- **Contradiction** : l. 21815-21833, les articles des fiches sont cités « pour le nom et l'origine de la statistique » et les autres références « n'ont pas été relues ». Bickel et Freedman, Singh : « ces articles ne fondent donc pas l'emploi du bootstrap ici ».
- **Mesure** : `grep -n "établissent" docs/latex/doc_tests_usp.tex` : l. 23042 et 23043 ; `git diff -U0 origin/main...HEAD` ne touche pas ces lignes.
- **Scénario** : un lecteur de l'encadré conclut que les vitesses et la validité du bootstrap sont établies par des textes que le projet n'a pas lus.
- **Correction** : « Les références des fiches sont citées pour l'origine de ce que calcule chaque test ; celles de la présente section, pour ce que vaut le résultat […], dans la portée que dit chaque entrée. »
- **Qui** : `docwriter`, rappel borné. ADR 0018 : E5, portée faible.

### m2, mineur (#665 et m-2 de #672) : « de l'ordre de 10⁻⁹ au plus » est une mesure, écrite comme une borne générale
- **Lieu** : `docs/latex/doc_tests_usp.tex`, `sec:boot-mw`, alinéa « réduction exacte » (l. 6845-6846) ; `mw:m1d`, rubrique 6 (l. 17954-17955).
- **Scénario** : l'écart relatif sur Alpha est la contribution de la colonne J−1 rapportée à celle des autres colonnes. Il grandit donc quand celles-ci varient peu ; l'en-tête du test le dit, pas le document.
- **Mesure** : `adv.R`, qui emploie `tz_reduction()` du test ; 8 × 6, colonne J−1 dégénérée à la tolérance, B = 99.

| Dispersion relative des autres facteurs | Écart à l'observé | Écart maximal dans les réplications |
|---|---|---|
| 1e-1 | 1,7e-12 | 9,3e-12 |
| 1e-2 | 6,4e-12 | 1,1e-10 |
| 1e-3 | 5,2e-11 | 1,1e-9 |
| 1e-4 | 5,1e-10 | 1,1e-8 |
| 1e-6 | 5,1e-8 | 1,1e-6 |

- **Portée** : nulle en pratique. Les treize p de Monte-Carlo et les douze autres statistiques restent identiques dans les cinq cas ; de tels triangles ne sont pas réalistes.
- **Correction** : « de l'ordre de 10⁻⁹ au plus **sur les trapèzes mesurés** ». Budget de `mw:m1d` : 12 687 caractères sur 12 800.
- **Qui** : `docwriter`, forme à confirmer par `actuary`. ADR 0018 : aucun critère.

### m3, mineur : un commentaire du moteur garde la phrase que m-36 a fait retirer du document
- **Lieu** : `R/engine.R:16681-16682`, « aucun bootstrap PARAMETRIQUE n'est possible ». Le `.tex` dit depuis `151aad4` qu'il « demanderait d'en ajouter une [loi] ».
- **Mesure** : `sed -n 16670,16690p R/engine.R`.
- **Trace** : signalé par `docwriter` (§ 4.5), mais absent de la feuille de route et de la PR.
- **Suite** : ligne sous « Constats mineurs écartés », ou correction en B6 si le moteur y est touché. Aucun critère (commentaire).

### m4, mineur : `docs/latex/CONVENTIONS.md:64`, exception de `mw:m1d`, périmée
- « mesure : 12 479 caractères » : la fiche en fait 12 687 (budget tenu, contrôle automatique sans écart). La même ligne garde « à des égalités près de l'ordre de la tolérance », que m-2 a corrigé dans la fiche.
- Déjà jugé à écarter au visa (§ 4.4), mais **la PR écrit encore « Aucun à ce jour »** sous « Constats mineurs écartés ». Aucun critère.

### m5, mineur : `tests/durees_unitaires.tsv` n'a pas de ligne pour `test_niveau_bandes_regime.R`
- **Mesure** : 72 fichiers sur le disque, 69 lignes. Manquent ce fichier et deux de B4, `test_calibration_regime_ordre_volumes.R` et `test_calibration_regime_p_exactes.R`. Même défaut que m-64.
- **Effet** : 60 s par défaut au lieu de 19 s mesurées ; répartition des lots seulement.
- **Suite** : recalcul par `tests/calculer_durees_unitaires.R` sur des exécutions de la CI, jamais à la main ; à écarter ou à joindre à B6. Aucun critère.

## 3. Critères d'acceptation

| Issue | Critère | Verdict | Emplacement |
|---|---|---|---|
| #664 | hypothèse déclarée, niveau dit non établi | tenu | `sec:notations` (ancre `sec:volumes-predetermines`) ; `sec:t8` (a), (b), (c) ; rappels aux tableaux 1 et 2 et aux fiches |
| | `CONTEXT.md` ne la présente plus comme une lecture de C(2)(e) | tenu | l. 8 et entrée « Volumes prédéterminés » |
| | aucun chiffre hors moteur donné comme niveau | tenu | « ni le sens ni l'ampleur […] ne sont mesurés » |
| #665 | test à B = 99, égalité au bit et cas négatif | tenu | `test_merz_wuthrich_trapeze.R`, `221e31d` : dix assertions, cinq cas négatifs |
| | règle des contrôles | tenu | garde sur les noms et les longueurs, `seam`, cas négatifs exécutés |
| | 8 × 5 dégénéré excepté | tenu | `sec:boot-mw` (iii), ADR 0005 |
| #666 | 0,0975, 0,0926, motif d'exclusion, intervalle des cinq graines | tenu | `sec:nature`, l. 8297-8306 |
| #667 | script hors CI et sortie datée | tenu | `b2bd26d`, `ea55c8d` |
| | règle de lecture écrite | tenu | l. 15667-15678, ADR 0014, `CONTEXT.md` |
| | plus de « n'est mesuré par rien » | tenu | seule occurrence restante : ADR 0014, l. 127, texte historique annoté « Remplacé » |
| #668 | trois mentions ajoutées | tenu | notices de Mann, de Cox et Stuart, de Breusch et Pagan |
| | portées ramenées à ce qui a été vu | tenu, sauf l'encadré (m1) | `sec:biblio` et fiches |
| | inventaire concordant | tenu | 17 + 75 + 25 = 117 ; 5 + 54 + 58 = 117 ; mouvements depuis 110 exacts |

**#672, tranche B5** : seize cases cochées. Pour chaque numéro, le texte corrigé est retrouvé dans le diff du commit cité (`0398b54` ; m-29 aussi en `151aad4`).

## 4. Mesure officielle de #667

- **Provenance** : commit `5ad9ba4` et les cinq md5 cités en T0 exacts, à ce commit et à la tête ; md5 du `-brut.tsv` exact (`32056c40…`).
- **Reproduction**, mêmes graines, copie à `5ad9ba4` : `-brut.tsv` **identique à l'octet** ; tableau identique hors mention d'arbre modifié, md5 du script (deux lignes d'export ajoutées dans la copie), durée et ligne des comptes.
- **Estimateur réécrit à part**, sur les matrices courbes × graines : 66 lignes sur 66 (taux, erreur composée, intervalle de Student).
- **Comptes** : 120 lignes, 60 graines distinctes conformes à la formule ; décompositions Q1, Q2 et Q4 exactes.
- **Textes** : taux du `.tex`, de l'ADR 0014, de `CONTEXT.md` et de la feuille de route conformes ; « 0,45 point au plus » exact (0,4527).

## 5. Concordance

- **Section C**, relevée dans `tests/reference/reserve1.rds` : 54 lignes ; 18 qui croisent pertes et volumes, 28 non touchées à δ = 1, 8 sans niveau. Les trois listes sont disjointes et complètes ; les fonctions citées sont celles du champ `fonction`. Six lignes peuvent porter un verdict, cinq en portent un ici.
- **Catalogue** : sur 200 séries de volumes à π constant, 9 statistiques varient, 23 non (écart au plus 5,2e-15).
- **#666** : 4 993 / 49 995, 0,0999, [0,0964 ; 0,1034] refaits ; tableaux #325 et #367 conformes.
- **m-14** : 60 + 40 décisions ; p de 0,0201, 0,0259 et 0,0444 ; borne 0,5018 ; puissance de McNemar 0,7785.
- **m-1** : tableaux #448 et #470 identiques hors en-tête et durée.
- **m-29** : `ppoints()` change bien de formule au-delà de T = 10.
- **Vie du dépôt dans le `.tex`** : aucune (liste A : 0).
- **Textes prescrits** : ceux des fichiers JSON d'`actuary` sont dans l'état final, sauf neuf, remplacés par les corrections K, par les écarts acceptés au visa ou par un accord de forme.

## 6. Vérifications exécutées (`LC_ALL=C.UTF-8`)

| Vérification | Résultat |
|---|---|
| `R/`, `app.R`, `tests/reference/`, `DESCRIPTION` contre `main` | identiques |
| `test_reproductibilite.R` | code 0 ; 7 cas, 0 feuille non strictement identique |
| `test_unitaires.R --parallele=4` | code 0 ; 4 914 sur 4 914, 72 fichiers |
| `concordance_doc_moteur.R --strict` | code 0, 0 écart |
| `controle_doc_nd.R --bloquant`, après trois passes de `pdflatex` en copie | code 0 ; 0 violation ; 494 pages, 0 renvoi indéfini |
| CI de `ac924cd` | tout vert ; contrôle du PDF sauté (brouillon) |
| Scénarios adverses de #665 : 8 × 7 dégénéré ; double dégénérescence, 8 × 6 puis 8 × 5 ; colonnes peu volatiles | propriété tenue ; voir m2 |
| Historique | 27 commits, auteur Claude, pieds présents ; aucun mot-clé de fermeture suivi d'un numéro ; un commit de document par issue, plus une retouche du visa pour #664, #667 et #668 |
| Feuille de route | SHA, issues et résultats de B5 exacts |
| Registre des tests (`detail`, `reference`) | non touché |

**Non couvert** : comparaison ligne à ligne de l'inventaire avec toutes les notices du `.tex` (seuls les totaux et les mouvements sont vérifiés) ; citations du JOUE, contrôlées par `regulatory`.

## 7. Questions pour `actuary`

1. Forme de m2 : « sur les trapèzes mesurés » suffit-il, ou faut-il dire de quoi dépend l'écart ?

## 8. Reste à faire avant la sortie du brouillon

m1 et m2 (`docwriter`, puis revue du seul diff) ; corps de la PR (constats écartés, cases) ; versement de ce rapport et du bilan ; veille réglementaire du jour ; PDF en dernier commit. Toujours en attente du mainteneur : le sous-titre H4 de `R/display_helpers.R:157` (E4), consigné dans la feuille de route.
