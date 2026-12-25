*Rapport de l'agent docwriter (IA), 25/12/2026, versé tel quel par la session principale.*

**Étapes 1 et 2 terminées.** Le `.tex` et `docs/suivi-documentation/` sont modifiés. Rien n'est commité ni poussé, et le PDF est intact. Tous les contrôles demandés passent.

Six points attendent une décision ou une validation (section 7) : quatre retouches aux textes d'`actuary`, un script encore à l'arrêt, `\versiondoc`.

## 1. Contrôles finaux

J'ai compilé dans une copie hors dépôt (pdfTeX 1.40.25, TeX Live).

| | `HEAD` (bc0e4dd) | final |
|---|---|---|
| Passes (code) | 3 (0, 0, 0) | 3 (0, 0, 0) |
| Lignes `!` / `undefined` / `Rerun` | 0 / 0 / 0 | 0 / 0 / 0 |
| `Overfull` | 1 `\vbox` de 1,28 pt, toléré | le même |
| `Underfull` | 1548 | 1558 |
| Pages | 487 | 491 |

- **`Underfull`** : les 10 de plus sont des avertissements de composition. À l'étape 1, ceux que j'ai localisés étaient dans des cellules étroites et des paragraphes que je modifie ; je n'ai pas refait ce repérage à l'étape 2.
- **Table des matières** : identique hors pagination.
- **`concordance_doc_moteur.R --strict`** : code 0, 0 écart.
- **`controle_doc_nd.R --bloquant`** : code 0, 0 violation.
- **Fiches proches du plafond de 10 500 caractères** : `fiche:p-famille` 10 497, `fiche:spearman` 10 496, `fiche:durbin-watson` 10 384. Toute addition y demandera une condensation.

## 2. Découpage par issue

Des états successifs complets du `.tex` sont prêts à être copiés un par un. Le dernier est identique à l'arbre. Dossier : `/tmp/claude-0/s/504854293778/scratchpad/dw/patchs/`. La concordance stricte donne 0 écart à chaque état.

| Fichier | Labels touchés |
|---|---|
| `etat-1-659.tex` | `sec:index-fonctions`, `sec:nature`, `tab:nature`, `tab:conv`, `tab:pmin`, `sec:base-residus`, `sec:h4`, `fiche:bartels`, `fiche:durbin-watson-ratios-bruts`, `sec:lecture-conjointe`, `fiche:p-famille`, `fiche:p-globale`, `sec:calibration-mc`, `sec:synthese`, schéma H3-H4 ; aussi m-17, m-21, m-23 et `\datedoc` |
| `etat-2-660.tex` | `sec:lecture-conjointe`, `fiche:p-famille`, `fiche:p-globale` |
| `etat-3-662.tex` | `sec:calibration-mc` |
| `etat-4-663.tex` | `sec:synthese` |
| `etat-5-672.tex` | m-18 `sec:t8` ; m-19 `sec:nature` ; m-20 `sec:base-residus` ; m-22 `tab:tracabilite-puissance` ; m-27 (champ `mc_nom`) |
| `etat-6-661.tex` | `sec:base-residus`, `sec:t8`, `tab:nature` (m-24), `tab:tracabilite-puissance`, `fiche:durbin-watson`, `fiche:mann-kendall`, `fiche:spearman`, `fiche:suites-wald-wolfowitz`, `fiche:bartels` (m-24) |

Dans `docs/suivi-documentation/`, les entrées de #661 sont des paragraphes séparés. Celles de #659 à #672 sont mêlées label par label : le plus simple est de les joindre à un seul commit.

## 3. Modifications de fond

**#659**
- La liste de `docwriter-659-minimal.md` est soldée en entier.
- Deux passages faux n'étaient dans aucune liste :
  - `tab:nature` annonçait 23 p-values Monte-Carlo conditionnelles sur `premium_interieur` ; la référence en donne **22** ;
  - `sec:nature` prêtait à tous les diagnostics par décision le niveau mesuré en `sec:calibration-mc`, alors que Bartels n'y est pas mesurée.
- `fiche:bartels`, rubrique 6 : raison de l'absence de verdict et mesures de #48, introduites comme le demande E.1. La fiche dit que `puissance_t8.R` ne mesure plus cette ligne.
- `fiche:p-famille` : j'ai ajouté que la ligne de E. disparaît à T = 6 et 7 avec δ̂ = 1.

**#660**
- T-1 et T-2 sont identiques aux constantes du moteur (comparaison par `identical()`).
- Les réserves sur Bartels sont retirées, et les taux de #379 redeviennent la source.
- Texte faux retiré : « le niveau de E. et de la ligne globale dans leur composition courante n'est pas mesuré à cette précision ». Il est remplacé par la composition vérifiée et par une réserve : l'égalité des p-values avec celles de l'état mesuré n'a pas été contrôlée.

**#662**
- Le document dit que les deux scripts s'exécutent, que Bartels n'est pas couverte, et que cela ne signifie pas que les mesures publiées se reproduisent.

**#663**
- Les deux phrases d'E.2 sont en place. J'ai ajouté une phrase sur la nature des quatre puissances citées.

**#661**
- Tableau, légende, lecture et phrases sont repris d'`actuary-4`, sauf les écarts de la section 7.
- Un passage de plus était devenu faux, dans `fiche:suites-wald-wolfowitz` : « dont l'effet n'est pas évalué » devient « n'est mesuré que sous quatre plans ».
- L'ancien tableau, sans script versionné, est gardé intégralement dans `docs/suivi-documentation/II.md`. L'entrée dit que Shapiro-Wilk à loi nulle simulée a quitté `usp_tests()` mais reste employée par `mw_tests()`.
- Les mesures exploratoires sur l'ordre des volumes n'entrent pas au `.tex`.

**Préambule** : `\datedoc` au 25 décembre 2026, `\dateconsultation` inchangée.

## 4. Mineurs

- **m-17, m-18, m-19, m-20, m-22, m-23, m-24** : faits.
- **m-21** : sans objet au tableau ; intervalles et taille exacte sont dans la fiche.
- **m-27** : 31/53 devient 32/54 (cinq références).
- **m-28** : non modifié ; « cinq » est exact (quatre tests et Cox-Stuart).

## 5. Chiffres vérifiés

| Objet | Source ou commande |
|---|---|
| Membres, p de famille et globale, `p_min_mc`, natures, libellés `loi` | sept `.rds` de `tests/reference/` |
| Mentions de régime ; 13 membres à volumes constants ; E. absente à T = 6 et 7 | `run_engine()`, B = 99 |
| Bartels : 147 valeurs, tailles 0,0961 et 0,0470, p_min | `.bartels_loi(8)`, `bartels_p_min()` |
| Taux et tests de #48 et de #379 | tableaux F1, F3 à F6 |
| Comptes « sans Bartels » de #48 égaux à ceux de #379 | 32 cellules sur 32 |
| Tableau de #661 : taux, signes, gras, tailles | recalculé depuis `-comptes.tsv` : 52 cellules, 0 écart, 24 hors intervalle, demi-largeur maximale 0,0097 |
| #663 : 0,2624 ; 0,1267 et 0,3433 ; 0,4546 ; 0,130 à 0,397 | les quatre fichiers cités par la spécification |
| `p_conditionnelle_regime_t8.R --jeu J1 --essai --R 2` | exécuté : « Bilan : OK » |

**Résultat exact sur la moyenne des ordres** : argument relu, je n'ai pas de doute.
- Le classement par le régime ne dépend que de l'ensemble des couples (x, y). La part des ordres où une statistique de rangs dans le temps rejette vaut donc sa taille.
- Contrôlé numériquement : moyenne constante sur les 6! ordres, δ̂ et γ̂ inchangés par permutation des années (5 séries).

## 6. Surface d'impact

1. **Fiches** : traitées, y compris celles qui citent Bartels.
2. **Tableaux 1 et 2** : traités.
3. **Index et schéma d'annexe** : corrigés. Traçabilité doc-code et annexe « revue de code » : rien à changer.
4. **Décomptes** : traités. Vérifiés justes et laissés : « dix-huit » diagnostics à B = 40, « neuf p-values », « quatorze statistiques ».
5. **Synthèse et vérification empirique** : traitées. Compléments bibliographiques : non concernés, aucune référence ajoutée ni retirée.
6. **Encadrés** : seul le rappel final change.
7. **Graines et contrôles de données** : non concernés.

## 7. À valider ou à décider

**Pour `actuary`, quatre écarts à ses textes**
- **T-2, phrase de remplacement** : « le plus souvent faible » est faux à la lettre pour M1 (2 cellules faibles, 1 non distinguée, 2 substantielles). J'écris « faible, ou non distinguée du niveau, dans la plupart des cellules mesurées ».
- **#661, règle R7** : j'ai retiré « c'est l'un des motifs de la règle R7 », car le motif écrit de cette règle est la non-échangeabilité.
- **#661, portée d'un `OK` de Mann-Kendall** : je l'ai adossée à une mesure versionnée, 3 rejets sur 95 à δ̂ = 1 contre 0,292 tous régimes (tableau B2 de `20261018-issue116-chaine-J2.md`).
- **`fiche:spearman`** : sa phrase est condensée sans chiffres, à cause du plafond ; les chiffres sont au tableau de `sec:base-residus`. Cinq redites et mentions de forme ont été retirées de la fiche, avec la liste au suivi.

**Pour le mainteneur**
- **`tests/conservatisme_interieur_t8.R`** s'arrête sur le moteur courant à cause de Bartels (exécuté). Le document le dit désormais. C'est hors périmètre ; critère E6 si l'on y range les scripts de mesure, sinon aucun.
- **`\versiondoc`** reste à 5.4 : `CONVENTIONS.md` ne fixe aucune règle. L'usage récent est de le relever quand le `.tex` change (5.3 à 5.4 en B2).

**Relevé, hors de mon périmètre** : `docs/specifications/fk-lecture-conjointe.md` porte encore les anciens textes T-1 et T-2, d'après l'audit de #660 ; je ne l'ai pas relu. Critère : aucun.

**Non vérifié** : Bartels (1982) n'est toujours pas lu sur pièce, et le document le dit. Je n'ai pas exécuté `grille_regime_t8.R` moi-même ; je m'appuie sur l'audit de #662.

