*Rédigé par l'agent audit (IA), le 31/12/2026. Lecture seule : rien n'a été écrit dans le dépôt ni sur GitHub.*

# C3 : revue finale complète de `git diff main...HEAD` (PR #747)

## Verdict : conforme avec réserves

- **Aucun constat bloquant ni majeur.** `R/`, `app.R` et `tests/reference/` sont inchangés, donc aucun résultat ne change.
- **Un mineur est à corriger avant le commit du PDF (M-1)** : deux affirmations inexactes à `sec:t8`.
- **Deux mineurs facultatifs** (M-2, M-3).
- Les autres affirmations nouvelles sur le code que j'ai contrôlées sont exactes.

**Objet audité.** La base est `847ddff7`. La tête est passée de `d67e7bdb` à `00ce8c38` pendant l'audit. Ce dernier commit ne touche que `CONTEXT.md`, l'ADR 0001 et les pièces versées, et je l'ai inclus. `R/engine.R` : md5 `628769146d46e15757a2a46365c1a0d4`.

## 1. Constats

### M-1 (mineur, à corriger avant le PDF) : `docs/latex/doc_tests_usp.tex:8895-8902`, `sec:t8`

Je confirme par mesure la réserve R1 d'`actuary-3-relecture-de-la-reprise.md`, encore ouverte.

**a) « celle que cette ligne retient au bord ».**
- C'est vrai au bord 1 seulement.
- Au bord 0, à volumes variables, le code n'attribue aucune p-value exacte à Mann-Kendall.
- *Mesure* : `run_engine()` sur les volumes du jeu intérieur, pertes simulées, δ̂ = 0, B = 99. La ligne « Tendance monotone du ratio S/P » rend `p_exacte = NA`, `p_retenue = 0,22`, `nature_p = Monte-Carlo (bootstrap parametrique)`.

**b) « elle y rend conservateurs les tests d'hétéroscédasticité […] ».**
- C'est faux en général : la parenthèse suivante le contredit (J1, « plus près du seuil »).
- *Mesure* : taux de rejet à 0,10, tableau T1 bis de `docs/tableaux/20261018-issue229-p-conditionnelle-regime.md`.

| Statistique | Régime | p marginale (V1) | p conditionnelle (V3b) |
|---|---|---|---|
| Goldfeld-Quandt | J2, bord 0 | 0,0688 | 0,0946 |
| Goldfeld-Quandt | J2, bord 1 | 0,0720 | 0,1011 |
| Goldfeld-Quandt | J3, bord 0 | 0,0414 | 0,0986 |
| Goldfeld-Quandt | J3, bord 1 | 0,0571 | 0,1005 |
| Breusch-Pagan | J1, bord 1 | 0,1276 | 0,1095 |

- **Correction** : les deux remplacements dictés au § 2.1 d'`actuary-3`.
- **Voie** : le constat étant repris par la revue finale, le rappel borné de `docwriter` est de droit (règle 9, ADR 0010, annotation du 23/12/2026), revu sur son diff. Aucune décision du mainteneur n'est nécessaire à mon sens. La session tranche entre cette lecture et celle d'`actuary-3`, qui demande une autorisation.
- **Relecture** : ces textes sont dictés par `actuary`, donc une autre consultation doit les relire en place.
- **ADR 0018** : E5 pour (a), portée faible, le passage parlant d'abord de δ̂ = 1.

### M-2 (mineur, facultatif) : `docs/adr/0024-…md:33`, `:430` et `:434`

- L'ADR dit encore « deux textes de procédure ». La réserve R-1 de `regulatory` a fait retirer cette formule du `.tex`, l'article R. 352-5 n'en étant pas un.
- *Mesure* : `grep "textes de procédure"` trouve 3 occurrences dans l'ADR et aucune dans le `.tex`.
- **Correction** : « deux autres textes », possible tant que l'annotation n'est pas fusionnée. À voir par `regulatory`.
- **ADR 0018** : aucun critère.

### M-3 (mineur, facultatif) : `docs/latex/doc_tests_usp.tex:9720`, tableau 2, ligne Smirnov

- « Loi limite de Kolmogorov […] non calculée » contredit la fiche, qui dit désormais que la loi limite est rendue à partir de T = 200.
- *Mesure* : `ks.test()` à 99 × 100 est exact ; à 100 × 100, il rend « Asymptotic », 0,99963 contre 0,99969 en exact.
- La ligne est un diagnostic sans p-value retenue et la profondeur est irréaliste. Déjà signalé par `docwriter`.
- **Correction** : « non calculée à T < 200 », à joindre au rappel de M-1.
- **ADR 0018** : E5, portée nulle.

## 2. Périmètre et fichiers

- `git diff --quiet` : `R/`, `app.R`, `tests/reference/`, `DESCRIPTION`, `.github/`, `.claude/` et le PDF sont inchangés (contrôlé sur `00ce8c38`). `CLAUDE.md`, `AGENTS.md`, `README.md` et `docs/tableaux/` le sont aussi (contrôlé sur `d67e7bdb`).
- PDF non recompilé, comme attendu. **`\datedoc` vaut « 31 décembre 2026 »** : à reprendre si le PDF est composé un autre jour.

## 3. Affirmations du `.tex` sur le code

Les 19 lignes contrôlées ci-dessous sont exactes. « Exécuté » : `run_engine()` ou appel direct, B = 99. « Lu » : lecture du code.

| Affirmation | Contrôle |
|---|---|
| Options `OutDec`, `scipen`, `digits` fixées puis rendues | exécuté sous `scipen = 999, digits = 3, OutDec = ","` : mêmes tests, même empreinte, options rendues |
| Empreinte : texte canonique, hors horodatage et durée | lu, `engine_empreinte()` |
| Formes admises (#732) : matrice à une ligne ou une colonne, `ts`, une seule `ts`, noms ignorés | exécuté : tests identiques à ceux du vecteur |
| Refus (#732) : dates décalées, fréquence 4, matrice 2 × 4, ordre inverse, `zoo`, `integer64` (série et triangle) | exécuté : motif rendu pour chacun |
| « avant toute inversion et toute troncature » ; `TOL_PERIODE_TS` = 1e-5 | lu |
| Les deux motifs de refus de l'interface | mot pour mot : `MOTIF_GRILLE_PERIMEE`, `MOTIF_SEGMENT_PERIME` |
| Résultat périmé, bloc d'état, statut d'import | lu, `app.R` |
| Rapport figé : aucun script en images ; règles et script d'impression en interactif | exécuté : 0 `<script` ; constantes retrouvées dans le fichier interactif |
| `note_bandes()` : variante, bande manquante, aucun texte sans bande | exécuté au bord, à l'intérieur et à volumes constants |
| Neuf panneaux, dernière ligne de `note_m1()` | exécuté sur un 13 × 13 : « j = 9, 10 ne sont pas tracées ; parmi elles, […] testée en j = 9 » |
| Droite avec constante absente si C(i,j) est constant | exécuté : a et b `NA` sur cette colonne, graphique conservé |
| Cellule nommée (0, 2), même sous un `OK` ; graphique d'influence (1, 4) | exécuté |
| Écart à (G5) : 0,359 et 0,269 | recalculé : 0,3592 et 0,2686 |
| Σz² − T = −5,1e-8 ; t du centrage 4,0e-16 (jeu de contrôle) | exécuté : −5,146e-8 et 4,04e-16. La valeur −8,2e-16 du jeu étranger est reprise d'`actuary-2` |
| Pertes constantes : 2/8!, `ECHEC`, phrase après la mention de régime ; RESET `ECHEC` | exécuté |
| Famille E. absente à T = 5, et à T = 6 et 7 si α ≤ 0,20 | exécuté pour α = 0,10, 0,20 et 0,21 : présente à 0,21 pour T = 6 et 7 |
| Homogénéité : six résidus sur la première ligne du contrôle, cinq sur le 8 × 6 ; seuils trois années et six résidus | exécuté et lu |
| Seuil de la constante : unité à partir de 10 %, deux chiffres significatifs en deçà | lu ; « 123 % » exécuté |
| Profil en γ ni affiché ni lu | aucun lecteur de `gamma_obj` ni de `profil_gamma` dans l'affichage |

**Carré et trapèze (#691).** Le test est vert. Sur les 25 lignes, l'audit léger de #691 relève que seules deux lignes M6 diffèrent, par `estim` et `detail`, et le texte les exclut.

## 4. Chiffres contrôlés contre les fichiers du dépôt

- **#229** : 0,0305, 0,0803, 0,1205, 0,0554, 0,1276 et 0,1095, avec leurs intervalles.
- **#661** : Durbin-Watson à 0,1349 [0,1204 ; 0,1504], borne basse au-dessus de 0,10 sous trois plans sur quatre. Bartels : 0,1089, 0,0543, 0,1178 et 0,0617.
- **#677** (recalculé sur les valeurs brutes) :
  - 192 colonnes communes, `identical()` sur 4 000 jeux ;
  - Bartels : 205 et 91 sur J1, 207 et 103 sur J2, pour 2 000 jeux ;
  - bord 1 de J2 : 0,1191 et 0,0623 ;
  - corrélation 0,83, 150 rejets communs.
- **#612** : les seize cellules de la pente relative sur 8 × 5, 8 × 6, 8 × 7 et le carré.
- **#309** (recalculé) : cinq cellules où l'excès des suites dépasse celui de Durbin-Watson, de 0,043 à 0,095.

## 5. Critères des issues

| Issue | État |
|---|---|
| **#689** | remplie. Taux et motif : `bdd3fff7`, `f78bcf7a` (**sous M-1**). Durbin-Watson : `bdd3fff7`. Moteur inchangé. Visa d'`actuary` : `actuary-2`. Ligne ajoutée au corps de #676, vérifiée |
| **#691** | remplie. Test et témoin négatif : `dc9ad4ab`. `.tex` : `0a5bb5ae`, `f78bcf7a`. ADR 0005 : `418c5500` |
| **#692** | remplie. Phrase : `7b9c8aa8`, `5d21c32c`. Relue par `actuary-3`, § 1.1. ADR 0024 : `a29c0ca4`, `e3bdf5d3` |
| **#693** | remplie. Ligne de `CLAUDE.md` présente (C1). `.tex` : `595fd321` |
| **#734** | remplie. Quatre phrases, (G5) et profil en γ : `9e55d30e`. Phrases de C2-4 à C2-6 : `6a4f80b7`, `8e1297c8`, `f09ee59c` |

**#705, 15 mineurs**

| Mineur | SHA |
|---|---|
| AB m-1 | `a29c0ca4`, `717d11d6`, `00ce8c38` |
| AB m-2, AB m-4 | `bdd3fff7` |
| AP m-1 | `7b9c8aa8`, `a29c0ca4` |
| AP m-2, G m-3 | `7b9c8aa8` |
| AP m-3 | `a29c0ca4` |
| G m-2 | `595fd321`, `5d21c32c` |
| G m-4 | `595fd321` |
| G m-5 | `a6e8bf48`, `a29c0ca4` |
| AR m-1 | `a6e8bf48` (`CONTEXT.md` : `717d11d6`, `00ce8c38`) |
| AR m-2, AR m-3, AR m-7, AR m-8 | `a6e8bf48` |

O m-7 est bien reporté dans le corps de #678 (vérifié).

**#736, 11 mineurs**

| Mineur | SHA |
|---|---|
| 5 m-4 | `9e55d30e` |
| 5b m-12 | `0a5bb5ae` |
| 3 m-3, 3 m-5, 3b m-11, 3b m-12, 3b m-13, 5b m-10, 5b m-11, 5b m-13 | `b03a7e90` |
| I m-10 | `a29c0ca4`, `e3bdf5d3` |

3b m-13 est traité par une limite écrite au document, sans correction du code, comme le tri l'a décidé.

## 6. Dépôt et traçabilité

- **Suivi** : tous les labels cités dans `docs/suivi-documentation/` existent dans le `.tex`.
- **ADR 0001, 0005, 0024** : insertions datées seulement. Le diff par mots ne montre aucun texte antérieur retiré.
- **Feuille de route, 111e point** : exact.
  - Vérifié par `gh api` : dates et SHA de #746, 13 commits, 63 fichiers, +4 395 / −127, cinq fermetures `completed`, quatre exécutions de CI, quatorze issues ouvertes.
- **Mots-clés de fermeture** : aucun dans `git log main..HEAD`.
- **Auteur** : `Claude <noreply@anthropic.com>` sur les 23 commits présents au moment du contrôle.
- **Chemins de fichiers cités** par les lignes ajoutées : tous existent.

## 7. Contrôles exécutés (`LC_ALL=C.UTF-8`)

| Contrôle | Résultat |
|---|---|
| `concordance_doc_moteur.R --strict` | code 0, 0 écart |
| `pdflatex`, quatre passes hors dépôt | code 0, 509 pages, aucune référence indéfinie |
| `controle_doc_nd.R --bloquant`, sur cette compilation | code 0 : 0 motif interdit, 0 fiche en violation, 1 `\vbox` toléré (1,28 pt) |
| `test_reproductibilite.R` | code 0, sept cas conformes, 0 feuille non strictement identique |
| `test_merz_wuthrich_trapeze.R` | 171 sur 171 |
| `test_series_ts.R` ; `test_fraicheur_preuves.R` | 87 sur 87 ; 8 sur 8 |

- **CI** : verte à `19999ea6`. Celle de `d67e7bdb` est **annulée** par le push suivant ; son échec affiché en découle. Celle de `00ce8c38` était en cours à ma dernière lecture.
- **Contrôles qui ne peuvent pas échouer** : le seul code ajouté est le test de #691. Son témoin négatif est exécuté, et l'audit léger a vérifié cinq mutations.
- **Grandeurs dépendantes de la plateforme** : aucune ajoutée dans un `detail` ni comparée aux références.

## 8. Reste à faire avant la sortie du brouillon

- M-1 posé et relu sur son diff, puis PDF.
- CI de la tête finale.
- PR #747, cases et rubrique « Constats mineurs écartés » : encore « À compléter ».
- Cases de #705 et #736 à cocher avec leur SHA.
- `docs/handoff.md` à réécrire.

## 9. Questions pour `actuary` et points non vérifiés

- **Questions nouvelles** : aucune. Aucun `detail` ni `reference` du registre des tests n'est modifié.
- **Non vérifié** :
  - application au navigateur (interface inchangée) ;
  - conversion d'`integer64` avec `bit64` chargé, refus d'une série `xts` (exécutés par `actuary-2`, sauf la conversion) ;
  - lignes des 40 écartés dans #688, reprises du plan ;
  - 66 triangles du premier quartile de #612, dits « sans script versionné » dans l'ADR 0005.

Scripts et sorties : `/tmp/claude-0/s/234318470667/scratchpad/auditfinal/` (`t1.R` à `t6.R`, `bart.R`, `b2.R`, `repro.txt`, `conc.txt`, `nd2.txt`).
