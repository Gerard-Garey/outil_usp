# Tableau avant / après — rapport de vraisemblance nul à volumes constants (issue #715 ; mineur 3 m-4 de #736)

## Ce qui change

Volumes égaux à la tolérance relative `TOL_DELTA_BORD` = 1e-6 près : δ n'est pas identifié, et le rapport de vraisemblance (LR), qui n'y mesurait que l'effet d'un écart de volumes inférieur à la tolérance, est rendu nul, à l'observé et dans les réplications. La ligne est alors celle des volumes exactement constants. « LR = 0 » n'est plus écrit que si le LR vaut 0 ; sa lecture, « borne atteinte par l'estimation », devient « borne aussi vraisemblable que delta estime », et un LR > 0 sans p Monte-Carlo reçoit « ecart a la borne non juge ». À volumes exactement constants, aucun nombre ne change : seuls changent cette lecture et l'indicateur de la surface. À volumes constants, le graphique de la surface ne dit plus δ au bord (`surface$au_bord` = NA).

Les lignes du LR sont des diagnostics sans verdict ni p-value retenue ; σ_USP, types, verdicts et p-values retenues sont inchangés sur tous les cas.

## 1. Lignes du rapport de vraisemblance (B = 99)

« Bande », « hors bande » : étendue relative des volumes, à comparer à 1e-6. « LR* > 0 » : nombre de réplications à LR non nul.

| Cas | δ₀ | LR | p du mélange (non retenue) | p Monte-Carlo (non retenue) | Motif d'absence de p Monte-Carlo | LR* > 0 | Type, verdict |
| --- | --- | --- | --- | --- | --- | --- | --- |
| bande, 3,4e-7, dernière année faible | 0 | 1,18e-06 → 0 | 0,4996 → 1 | — (inchangé) | loi simulee ponctuelle, statistique observee hors de l'atome → loi simulee de dispersion nulle | 0 (inchangé) | diagnostic, INFO (inchangé) |
| bande, 3,4e-7, dernière année faible | 1 | 0 (inchangé) | 1 (inchangé) | — (inchangé) | loi simulee de dispersion nulle (inchangé) | 0 (inchangé) | diagnostic, INFO (inchangé) |
| bande, 3,4e-7, première année faible | 0 | 0 (inchangé) | 1 (inchangé) | — (inchangé) | loi simulee de dispersion nulle (inchangé) | 0 (inchangé) | diagnostic, INFO (inchangé) |
| bande, 3,4e-7, première année faible | 1 | 1,189e-06 → 0 | 0,4996 → 1 | — (inchangé) | loi simulee ponctuelle, statistique observee hors de l'atome → loi simulee de dispersion nulle | 0 (inchangé) | diagnostic, INFO (inchangé) |
| bande, 9e-7, dernière année faible | 0 | 3,123e-06 → 0 | 0,4993 → 1 | 0,01 → — | — → loi simulee de dispersion nulle | 12 → 0 | diagnostic, INFO (inchangé) |
| bande, 9e-7, dernière année faible | 1 | 0 (inchangé) | 1 (inchangé) | 1 → — | — → loi simulee de dispersion nulle | 15 → 0 | diagnostic, INFO (inchangé) |
| bande, 3,4e-7, pertes du jeu de contrôle | 0 | 0 (inchangé) | 1 (inchangé) | — (inchangé) | loi simulee de dispersion nulle (inchangé) | 0 (inchangé) | diagnostic, INFO (inchangé) |
| bande, 3,4e-7, pertes du jeu de contrôle | 1 | 0 (inchangé) | 1 (inchangé) | 1 → — | — → loi simulee de dispersion nulle | 1 → 0 | diagnostic, INFO (inchangé) |
| constants, dernière année faible | 0 | 0 (inchangé) | 1 (inchangé) | — (inchangé) | loi simulee de dispersion nulle (inchangé) | 0 (inchangé) | diagnostic, INFO (inchangé) |
| constants, dernière année faible | 1 | 0 (inchangé) | 1 (inchangé) | — (inchangé) | loi simulee de dispersion nulle (inchangé) | 0 (inchangé) | diagnostic, INFO (inchangé) |
| constants, pertes du jeu de contrôle | 0 | 0 (inchangé) | 1 (inchangé) | — (inchangé) | loi simulee de dispersion nulle (inchangé) | 0 (inchangé) | diagnostic, INFO (inchangé) |
| constants, pertes du jeu de contrôle | 1 | 0 (inchangé) | 1 (inchangé) | — (inchangé) | loi simulee de dispersion nulle (inchangé) | 0 (inchangé) | diagnostic, INFO (inchangé) |
| hors bande, 1,05e-6, dernière année faible | 0 | 3,644e-06 (inchangé) | 0,4992 (inchangé) | 0,01 (inchangé) | — (inchangé) | 17 (inchangé) | diagnostic, INFO (inchangé) |
| hors bande, 1,05e-6, dernière année faible | 1 | 0 (inchangé) | 1 (inchangé) | 1 (inchangé) | — (inchangé) | 20 (inchangé) | diagnostic, INFO (inchangé) |
| hors bande, 3e-6, dernière année faible | 0 | 1,041e-05 (inchangé) | 0,4987 (inchangé) | 0,01 (inchangé) | — (inchangé) | 36 (inchangé) | diagnostic, INFO (inchangé) |
| hors bande, 3e-6, dernière année faible | 1 | 0 (inchangé) | 1 (inchangé) | 1 (inchangé) | — (inchangé) | 38 (inchangé) | diagnostic, INFO (inchangé) |
| jeu de contrôle (δ̂ = 1) | 0 | 0,5512 (inchangé) | 0,2289 (inchangé) | 0,04 (inchangé) | — (inchangé) | 43 (inchangé) | diagnostic, INFO (inchangé) |
| jeu de contrôle (δ̂ = 1) | 1 | 0 (inchangé) | 1 (inchangé) | 1 (inchangé) | — (inchangé) | 55 (inchangé) | diagnostic, INFO (inchangé) |
| jeu à δ̂ intérieur | 0 | 0,1649 (inchangé) | 0,3423 (inchangé) | 0,34 (inchangé) | — (inchangé) | 39 (inchangé) | diagnostic, INFO (inchangé) |
| jeu à δ̂ intérieur | 1 | 0,1411 (inchangé) | 0,3536 (inchangé) | 0,41 (inchangé) | — (inchangé) | 49 (inchangé) | diagnostic, INFO (inchangé) |

## 2. σ_USP, verdicts et étendue du changement

| Cas | σ_USP avant | σ_USP après | Paramètre final identique | Types, verdicts et p retenues identiques | Feuilles changées | `surface$au_bord` |
| --- | --- | --- | --- | --- | --- | --- |
| bande, 3,4e-7, dernière année faible | 0,4545099646 | 0,4545099646 | oui | oui | 9 | TRUE → NA (δ non identifié) |
| bande, 3,4e-7, première année faible | 0,4685227869 | 0,4685227869 | oui | oui | 9 | TRUE → NA (δ non identifié) |
| bande, 9e-7, dernière année faible | 0,4545099531 | 0,4545099531 | oui | oui | 49 | TRUE → NA (δ non identifié) |
| bande, 3,4e-7, pertes du jeu de contrôle | 0,1346675503 | 0,1346675503 | oui | oui | 10 | TRUE → NA (δ non identifié) |
| constants, dernière année faible | 0,4545099716 | 0,4545099716 | oui | oui | 3 | TRUE → NA (δ non identifié) |
| constants, pertes du jeu de contrôle | 0,1346676023 | 0,1346676023 | oui | oui | 3 | TRUE → NA (δ non identifié) |
| hors bande, 1,05e-6, dernière année faible | 0,4545099501 | 0,4545099501 | oui | oui | aucune | TRUE (inchangé) |
| hors bande, 3e-6, dernière année faible | 0,45450991 | 0,45450991 | oui | oui | aucune | TRUE (inchangé) |
| jeu de contrôle (δ̂ = 1) | 0,1114524114 | 0,1114524114 | oui | oui | aucune | TRUE (inchangé) |
| jeu à δ̂ intérieur | 0,08713086786 | 0,08713086786 | oui | oui | aucune | FALSE (inchangé) |
| référence `premium`, B = 999 | 0,1114524114 | 0,1114524114 | oui | oui | aucune | TRUE (inchangé) |
| référence `reserve1`, B = 999 | 0,1073524114 | 0,1073524114 | oui | oui | aucune | TRUE (inchangé) |
| référence `premium_ii6`, B = 999 | 0,1483524114 | 0,1483524114 | oui | oui | aucune | TRUE (inchangé) |
| référence `premium_net`, B = 999 | 0,1032524114 | 0,1032524114 | oui | oui | aucune | TRUE (inchangé) |
| référence `premium_interieur`, B = 999 | 0,08713086786 | 0,08713086786 | oui | oui | aucune | FALSE (inchangé) |

Toutes les feuilles changées appartiennent à la liste fermée du script : `lr_delta`, les deux lignes du LR (`stat`, `p_asymptotique`, `p_mc`, `err_mc`, `detail`), `plots_data$lr_delta` et `plots_data$surface$au_bord`.

## 3. Commentaires changés

**Texte 1**, 2 lignes : bande, 3,4e-7, dernière année faible (δ₀ = 0) ; bande, 3,4e-7, première année faible (δ₀ = 1)

- avant : loi simulee ponctuelle, statistique observee hors de l'atome : aucune p-value Monte-Carlo. Aucune simulation sous le modele ajuste ne reproduit la valeur observee : incompatibilite du modele avec les donnees ou asymetrie de calcul entre observe et simule, a examiner avant toute conclusion. Aucun verdict : le LR dit si les donnees distinguent la borne de l'optimum (LR = 0 : borne atteinte par l'estimation, ici VOLUMES CONSTANTS : LR nul par construction, delta non identifie), non si le modele est adequat. A lire avec "Position de delta dans [0,1]" et "Heteroscedasticite vs volume - Breusch-Pagan studentise (Koenker)".
- après : loi simulee de dispersion nulle : aucune p-value Monte-Carlo. Aucun verdict : le LR dit si les donnees distinguent la borne de l'optimum (LR = 0 : borne aussi vraisemblable que delta estime, ici VOLUMES CONSTANTS : LR nul par construction, delta non identifie), non si le modele est adequat. A lire avec "Position de delta dans [0,1]" et "Heteroscedasticite vs volume - Breusch-Pagan studentise (Koenker)".

**Texte 2**, 7 lignes : bande, 3,4e-7, dernière année faible (δ₀ = 1) ; bande, 3,4e-7, première année faible (δ₀ = 0) ; bande, 3,4e-7, pertes du jeu de contrôle (δ₀ = 0) ; constants, dernière année faible (δ₀ = 0 et 1) ; constants, pertes du jeu de contrôle (δ₀ = 0 et 1)

- avant : loi simulee de dispersion nulle : aucune p-value Monte-Carlo. Aucun verdict : le LR dit si les donnees distinguent la borne de l'optimum (LR = 0 : borne atteinte par l'estimation, ici VOLUMES CONSTANTS : LR nul par construction, delta non identifie), non si le modele est adequat. A lire avec "Position de delta dans [0,1]" et "Heteroscedasticite vs volume - Breusch-Pagan studentise (Koenker)".
- après : loi simulee de dispersion nulle : aucune p-value Monte-Carlo. Aucun verdict : le LR dit si les donnees distinguent la borne de l'optimum (LR = 0 : borne aussi vraisemblable que delta estime, ici VOLUMES CONSTANTS : LR nul par construction, delta non identifie), non si le modele est adequat. A lire avec "Position de delta dans [0,1]" et "Heteroscedasticite vs volume - Breusch-Pagan studentise (Koenker)".

**Texte 3**, 3 lignes : bande, 9e-7, dernière année faible (δ₀ = 0 et 1) ; bande, 3,4e-7, pertes du jeu de contrôle (δ₀ = 1)

- avant : Aucun verdict : le LR dit si les donnees distinguent la borne de l'optimum (p_mc elevee : borne aussi defendable que delta estime, p_mc faible : moins compatible, ici VOLUMES CONSTANTS : LR nul par construction, delta non identifie), non si le modele est adequat. A lire avec "Position de delta dans [0,1]" et "Heteroscedasticite vs volume - Breusch-Pagan studentise (Koenker)".
- après : loi simulee de dispersion nulle : aucune p-value Monte-Carlo. Aucun verdict : le LR dit si les donnees distinguent la borne de l'optimum (LR = 0 : borne aussi vraisemblable que delta estime, ici VOLUMES CONSTANTS : LR nul par construction, delta non identifie), non si le modele est adequat. A lire avec "Position de delta dans [0,1]" et "Heteroscedasticite vs volume - Breusch-Pagan studentise (Koenker)".

**Texte 4**, 1 ligne : jeu de contrôle, appel direct, B = 40 (δ₀ = 0)

- avant : replications finies insuffisantes (B_effectif < B_MIN_DEGENERESCENCE = 50) : aucune p-value Monte-Carlo. Aucun verdict : le LR dit si les donnees distinguent la borne de l'optimum (LR = 0 : borne atteinte par l'estimation), non si le modele est adequat. A lire avec "Position de delta dans [0,1]" et "Heteroscedasticite vs volume - Breusch-Pagan studentise (Koenker)".
- après : replications finies insuffisantes (B_effectif < B_MIN_DEGENERESCENCE = 50) : aucune p-value Monte-Carlo. Aucun verdict : le LR dit si les donnees distinguent la borne de l'optimum (LR > 0 sans p Monte-Carlo : ecart a la borne non juge), non si le modele est adequat. A lire avec "Position de delta dans [0,1]" et "Heteroscedasticite vs volume - Breusch-Pagan studentise (Koenker)".

**Texte 5**, 1 ligne : jeu de contrôle, appel direct, B = 40 (δ₀ = 1)

- avant : replications finies insuffisantes (B_effectif < B_MIN_DEGENERESCENCE = 50) : aucune p-value Monte-Carlo. Aucun verdict : le LR dit si les donnees distinguent la borne de l'optimum (LR = 0 : borne atteinte par l'estimation, ici SOLUTION AU BORD delta = 1 : LR = 0 par construction), non si le modele est adequat. A lire avec "Position de delta dans [0,1]" et "Heteroscedasticite vs volume - Breusch-Pagan studentise (Koenker)".
- après : replications finies insuffisantes (B_effectif < B_MIN_DEGENERESCENCE = 50) : aucune p-value Monte-Carlo. Aucun verdict : le LR dit si les donnees distinguent la borne de l'optimum (LR = 0 : borne aussi vraisemblable que delta estime, ici SOLUTION AU BORD delta = 1 : LR = 0 par construction), non si le modele est adequat. A lire avec "Position de delta dans [0,1]" et "Heteroscedasticite vs volume - Breusch-Pagan studentise (Koenker)".

## Contrôles

| Contrôle | Cas | Résultat |
| --- | --- | --- |
| volumes dans la bande | 4 / 4 attendus | tenu |
| volumes exactement constants | 2 / 2 attendus | tenu |
| témoins, objets identiques au bit | 4 / 4 attendus | tenu |
| références lognormales, objets identiques au bit | 5 / 5 attendus | tenu |
| appel direct, B = 40 | 1 / 1 attendus | tenu |
| Témoins des cas négatifs (entrées non altérées, aucun motif) | 4 | oui |
| Cas négatifs détectés (motifs rendus exactement égaux aux attendus) | 24 | oui |
| Motifs de jugement couverts par un cas négatif | 22 | oui |

| Altération | Motifs attendus | Détectée |
| --- | --- | --- |
| résultat d'avant pris pour celui d'après | LR ou LR* non nul ; p du melange differente de 1 ou p Monte-Carlo presente ; phrase d'incompatibilite ; commentaire change ailleurs qu'a la lecture du LR ; lignes differentes des volumes exactement constants ; surface dite au bord | oui |
| borne où l'ancien LR est positif mal déclarée | LR d'avant inattendu | oui |
| un LR simulé non nul | LR ou LR* non nul | oui |
| estimation d'une ligne décalée de 1 % | estimation eloignee des volumes exactement constants ; changement hors de la liste fermee | oui |
| σ_USP décalé de deux écarts machine | parametre final different ; changement hors de la liste fermee | oui |
| verdict d'une autre ligne changé | types, verdicts ou p retenues differents ; changement hors de la liste fermee | oui |
| lignes du LR retirées | lignes du LR absentes | oui |
| bande : une lettre du commentaire changée | commentaire change ailleurs qu'a la lecture du LR ; lignes differentes des volumes exactement constants | oui |
| bande : la même lettre changée aussi à volumes exactement constants | commentaire change ailleurs qu'a la lecture du LR | oui |
| volumes constants sans résultat | volumes constants sans sigma_USP | oui |
| volumes constants : résultat d'avant des deux côtés (aucun changement) | changement autre que surface$au_bord et les deux commentaires ; surface dite au bord ; commentaire change ailleurs qu'a la lecture du LR | oui |
| volumes constants : une lettre du commentaire changée | commentaire change ailleurs qu'a la lecture du LR | oui |
| volumes constants : lecture du LR absente du commentaire d'avant | commentaire change ailleurs qu'a la lecture du LR | oui |
| volumes constants : commentaire d'une autre ligne changé | changement autre que surface$au_bord et les deux commentaires | oui |
| volumes constants : surface dite intérieure | surface dite au bord | oui |
| deux résultats NULL | avant sans sigma_USP ; apres sans sigma_USP | oui |
| objets réduits à leur paramètre final | resultat presque vide | oui |
| une réplication bootstrap décalée de deux écarts machine | objets differents | oui |
| appel direct vide | appel direct vide | oui |
| appel direct : textes d'avant | commentaire change ailleurs qu'a la lecture du LR | oui |
| appel direct : lecture nulle écrite sur un LR positif | commentaire change ailleurs qu'a la lecture du LR | oui |
| appel direct : LR décalé | LR ou p Monte-Carlo differents | oui |
| appel direct : aucun LR positif | aucune borne a LR > 0 | oui |
| appel direct : p Monte-Carlo présente | p Monte-Carlo presente | oui |

## Provenance

| Grandeur | Valeur |
| --- | --- |
| Date | 2026-12-28 |
| Commande | `LC_ALL=C.UTF-8 Rscript tests/tableau_p_values_et_lois.R --issue 715 --sortie docs/revues/20261228-c2-2-p-values-et-lois/tableau-715.md` (racine du dépôt) |
| Moteur avant | `R/engine.R` de `2218ceeeae0fa5eb993011023396d4781ccfeaa2` (`git show`), md5 `e276d6edad3021fb1e2069d0255aadbb` |
| Moteur après | `R/engine.R` de l'arbre de travail, md5 `ab20fe85d9982fb5796e28f347091631` (le relevé ne vaut que pour ce fichier) |
| Autres fichiers (arbre de travail) | `R/charger_moteur.R` md5 `5ed6226c768d5ad781ea03a7306ccc11` ; `tests/outils_tests.R` md5 `4b530d6e711bd308978d2f010c8061b0` ; `tests/tableau_p_values_et_lois.R` md5 `a23473a5d74214042a7ca5ec549204e2` |
| HEAD à l'exécution | `2218ceeeae0fa5eb993011023396d4781ccfeaa2 (arbre de travail modifié)` |
| R, plateforme | R version 4.3.3 (2024-02-29) ; Ubuntu 24.04.5 LTS ; BLAS : /usr/lib/x86_64-linux-gnu/blas/libblas.so.3.12.0 |
| Paramètres | primes, segment II-1, données brutes, B = 99 (références : appels de `CAS`, B = 999) ; graine 20260831 ; alpha = 0,10 ; date de référence 2026-12-31 |
| Processus, durée | 4 ; 58 s |

CONTROLES OK
