# Passage unique de `docwriter` : les neuf points sont écrits, 11 commits dans le clone, rien poussé

Clone : `/tmp/claude-0/s/692004940939/scratchpad/clone-doc`, départ `49598091`, tête `0a2a83c1`, arbre propre, `R/engine.R` inchangé (`3a07c604…`). Seuls le `.tex` et `docs/suivi-documentation/` sont touchés ; aucun PDF, aucun mot-clé de fermeture.

## À faire par la session
1. **#753 : je n'ai pas repris le 0,150 du brief, mais 0,136 [0,128 ; 0,145].** La mesure d'`actuary-2` s'arrêtait au bout de 48 s (715 jeux). J'ai relancé le même script, à la même graine, sur les 12 000 jeux prévus (6 216 à π̂ constant). Arrêté à 1 402 jeux, il redonne exactement 0,1497 [0,1243 ; 0,1779]. À faire valider par `actuary`.
2. **Verser mes scripts**, tels qu'exécutés, sous `docs/revues/20261231-revue-version-4.0.0-3/mesures/docwriter-1/`. Le suivi (`II.md`, `sec:base-residus`) cite déjà ce dossier, au moins pour `mk13_12000.R` (md5 `a46af7013e9bb7cc873402e75643304f`). Tout est dans `/tmp/claude-0/s/692004940939/scratchpad/mes/`.
3. **Faire relire les deux textes dictés** (plus bas).
4. Si le PDF est commité un autre jour que le 1er janvier, reprendre `\datedoc`.

## Commits

| SHA | Objet | Passages (lignes à la tête) |
|---|---|---|
| `cf2636d5` | #749, lignes et colonnes masquées | `sec:controles` : règle l. 6361, limites l. 6394, renvoi dans « Lecture des fichiers » ; `sec:inventaire` (une rangée nouvelle, quatre complétées) ; `sec:tracabilite-code` |
| `d22307ea` | #764 (et #749) | `sec:controles`, « Contenu conforme au type » l. 6235 ; liste des formes qu'un écrivain produit ; `sec:inventaire` |
| `ae10b89e` | #771 | `sec:controles` : « Formes admises des séries » l. 5248, lignes « Profondeur minimale » et « Marge » ; `fiche:tost-constante`, rubrique 5 ; `sec:inventaire` |
| `db2dde51` | #770 | `sec:controles` l. 5895 et tableau du triangle ; `sec:inventaire` |
| `e9cd6d70` | #763 | `sec:controles` l. 5866 |
| `f08b890d` | #772 | `sec:controles` : trapèze V1 à V6 l. 5196, total sans `t` l. 5921, fusion l. 6401, grille à 15 chiffres l. 6469 |
| `9c7c918d` | #751 | `mw:m3cor`, rubrique 7, l. 19861 ; `sec:calib-mc-mw` l. 22197 |
| `da26318d` | #754 | `fiche:student-pente` 2 (l. 11985) ; `fiche:position-delta` 6 (13194) ; `fiche:anscombe-glynn-aplatissement` 3 (13881) ; `fiche:suites-wald-wolfowitz` 6 (14276) ; `fiche:foc` 6 (14530) ; `fiche:suites-ratios-bruts` 6 (15002) ; `fiche:multi-demarrages` 5 (16090, 16113) ; `mw:m1c` 6 (18472) ; `sec:biblio`, Clopper-Pearson (22884) |
| `4e5a7e23` | #753 | `sec:base-residus` l. 11210 ; `fiche:mann-kendall`, rubrique 7, l. 12557 |
| `f2e91a69` | #756 | `sec:segments` l. 2996 |
| `0a2a83c1` | `\versiondoc` 5.10 → 5.11, `\datedoc` « 1~janvier 2027 » (Refs #678) | préambule ; `\dateconsultation` inchangée |

- Chaque commit a son entrée datée au suivi, sous le label d'origine.
- `\datedoc` est écrit sans « er » : l'exception E10 du contrôle ne couvre pas `\textsuperscript`.
- Le premier commit laissait de côté la colonne masquée dans la liste des formes produites par un écrivain ; `d22307ea` l'ajoute.

## Textes dictés
- **`actuary-5`, § A.8**, l. 6394, de « Un fichier CSV » à « couvre ces cas ».
  - Une adaptation : « La règle » devient « La règle des lignes et colonnes masquées ».
  - Un ajout de ma main au milieu du passage : la ligne recouverte par une fusion (#772).
  - La suite, sur la perte de l'attribut `colonnes_masquees`, est de moi.
- **`regulatory-2`, G-2**, l. 2996, mot pour mot.
  - Posé après la réduction du triangle, et non juste après « rester mêlé. » : la phrase suivante y poursuit la comparaison entre méthodes.
  - J'ai relu D(1), D(2)(h) et l'article 219, § 1, e) ii) dans les deux consolidations : même texte.

## Affirmations fausses ou non étayées, retirées
Les textes longs (suites sur z_t, condition du premier ordre) sont cités au suivi `III-H.md`.
- **Lecture** : « ce champ est vide pour un fichier déjà rangé, sans colonne~$t$ ou refusé (mesuré) ». Remplacé par les trois cas réels.
- **Pitman** : « Un volume aberrant construit donne `ALERTE` et non `ECHEC` (constat sans script versionné) ». Remplacé : tripler un volume rend `ECHEC`, `ALERTE` ou `OK` selon l'année.
- **Suites sur ratios bruts** : « l'écart mesuré va dans l'autre sens que sur $z_t$ : P(R* = 2) jusqu'à 0,26 contre 2/70 (constat sans script versionné), soit un plancher bootstrap au-dessus de 0,0571 ». Remplacé : aucun sens général (0,026 sur le jeu à δ̂ = 0,683), la queue la plus rare fixe le plancher.
- **Suites sur z_t** : grille de 36 modèles, « c'est ce qui fonde la lecture de la règle R1 sur la loi bootstrap ». La règle R1 est rattachée à l'argument de `sec:nature`, point (i).
- **Condition du premier ordre** : taux d'un prototype (0,5 à 1 %, 0 sur 200, 1,5 %, 46 et 47 sur 60). Remplacés par « taux de faux `ECHEC` non mesuré », le mécanisme et les tests unitaires.
- **Multi-démarrages** : « environ une fois sur cent » ; « κ̂ = 0,37 une fois sur 300 » ; « les 54 démarrages s'arrêtent à 1,9·10⁻¹² près, le premier rendant le code 52 ».
  - Ce dernier point, non relevé par `actuary-11`, ne décrit plus le moteur.
  - Mesuré ici : étendue de l'objectif au plus 2,1·10⁻¹⁴, démarrage retenu au code 0 dans les deux jeux.
- **`mw:m1c`** : durées de 10 et 45 min. **Anscombe-Glynn** : « aucun de ces refus n'y a été observé ».
- **Clopper-Pearson** : l'entrée citait la borne de 1,5 %, sortie de la fiche ; elle renvoie maintenant à `sec:calib-mc-mw`.

## Mesures refaites (R 4.3.3, LibreOffice 24.2.7.2, openpyxl 3.1.5, XlsxWriter 3.3.5)

| Sujet | Valeurs | Script |
|---|---|---|
| Masquage | 0,1198444416 / 0,1114524114 ; 0,0475797067 / 0,0588354547 ; export CSV de LibreOffice : 10 années ; `collapsed`, `zeroHeight` et dimensions nulles vus dans LibreOffice | `t749.R`, `t771.R` |
| Formules | 0,1018180583 ; 0,0467061159 ; 0,0561423452 ; T = 6 : 0,1060316118 au lieu de 0,1178034897 ; 0,0992871731, et juste après recalcul forcé | `t764.R`, `t3.R`, `t2.R` |
| `integer64` (classe simulée) | huit paramètres refusés dans les deux états de `bit64` ; `as.double()` sans `bit64` : 4,446591e-323, accepté pour une marge (p = 0,6395) | `t771.R` |
| CSV, colonne `t`, trapèze, fusion | 0,1111274840 ; coupure à « 11 » : 0,4162803600 (cas ajouté par moi) ; 0,4835391791 / 0,0888170304 ; 0,0905670084 ; 0,0417066410 ; 0,1380257745 | `t764.R`, `t3.R`, `t749.R` |
| Grille à 15 chiffres | 9,99e-16 sur les montants ; 2,3e-10 sur σ_USP ; empreintes différentes | `quinze.R` (versé) |
| Tolérance, 24 graines | −0,00046 en moyenne, −0,002 au plus ; `CorrDev` 42,5 % des p-values changées, les autres 0,6 % au plus | `m751.R`, `m751b.R` |
| Planchers, Pitman, profil en δ, exemple de Mack | valeurs d'`actuary-11` retrouvées | `m754d.R`, `m754f.R`, `m754_annexes.R` |
| Tailles exactes de Mann-Kendall | T = 9 : 0,0752 ; 10 : 0,0726 ; 13 : 0,09998 ; 15 : 0,0926 | `tailles.R` |

## Contrôles à la tête
Chaîne de composition : pdfTeX 1.40.25, TeX Live 2023/Debian. PDF restauré après chaque compilation.

| Contrôle | Avant | Après |
|---|---|---|
| Passes et codes de sortie | 3 passes, code 0 | 2 passes, code 0 |
| Erreurs `!` / `undefined` / `Rerun to get` | 0 / 0 / 0 | 0 / 0 / 0 |
| `Overfull` | 1 (`\vbox` de 1,28 pt) | 1, le même |
| `Underfull` | 1 624 | 1 634, dus au texte ajouté |
| Pages | 509 | 512 |
| Tables des matières, pagination neutralisée | | identiques |

- `tests/concordance_doc_moteur.R --strict` : 0 écart.
- `tests/controle_doc_nd.R --bloquant` : code 0, 0 motif de la liste A, 0 violation de plafond.
- Tests unitaires qui lisent le `.tex` : 159, 355 et 408 assertions, 0 échec. `test_series_ts.R` 95 sur 95, `test_controles_numeriques.R` 84 sur 84.

## Surface d'impact
- **Fiches qui citent les passages touchés** : relues. Le renvoi de `sec:nature` à la rubrique 6 des suites trouve toujours son objet.
- **Tableaux 1 et 2, `tab:tracabilite-puissance`, décomptes** : rien à changer.
- **Inventaire, traçabilité, `sec:biblio`, `sec:calib-mc-mw`** : mis à jour.
- **Synthèse, annexe** : non concernées.
- **Conforme sans retouche** : `sec:lecture-conjointe` et `mw:m3cal` ; scripts ajoutés au suivi.

## Écarts repérés et non corrigés
Critère de l'ADR 0018 entre parenthèses ; je ne propose aucune issue.
- `docs/latex/CONVENTIONS.md`, exception de `fiche:foc` : « et sa réserve chiffrée » ne correspond plus à la fiche (aucun).
- `fiche:multi-demarrages`, rubrique 5 : « un même jeu simulé est retenu au code 52 sur une plateforme » reste écrit. Ici il est au code 0 sous Linux ; l'autre plateforme n'est pas vérifiable d'ici (E5 possible).
- Commentaires de `tests/unitaires/test_controles_numeriques.R` (l. 441-449 et 611-616) : mesures du 24/09/2026 que le moteur actuel ne reproduit pas (aucun).
- `mw:m3cal` : l'exemple de Mack est retrouvé, mais `actuary` a saisi le triangle de mémoire. À comparer à la source, p. 125-126 (aucun).
- `tab:nature` et `tab:conv`, ligne de Mann-Kendall : ne disent pas que le niveau est mesuré à T = 8 seulement. C'est m-7 d'`actuary-2b`, déjà laissé ; je n'y ai pas touché.

**Non vérifié** : tout comportement d'Excel ; le vrai paquet `bit64`.
