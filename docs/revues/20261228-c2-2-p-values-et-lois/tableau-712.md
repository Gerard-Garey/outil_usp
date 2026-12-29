# Tableau avant / après — égalités comptées à 1e-12 près dans la p Monte-Carlo (issue #712)

## Ce qui change

La p-value Monte-Carlo compte les simulations au moins aussi extrêmes que l'observée, égalité comprise. Pour une statistique discrète, deux valeurs théoriquement égales peuvent différer au dernier bit : le comptage exact perdait une partie de ces égalités. L'observée et les simulations sont maintenant aplaties ensemble à 1e-12 près avant le comptage, dans la p de chaque ligne comme dans les p de famille.

- **p d'une ligne** : elle était trop petite quand une égalité était perdue ; elle ne peut que monter ou rester la même.
- **p de famille et p globale** : elles peuvent varier dans les deux sens, parce que les simulations changent de rang elles aussi. Un cas de baisse est au § 2 ; elles sont inchangées sur les autres cas du § 5.
- **σ_USP** : identique avant et après sur chacun des cas du § 4. Les sept références sont identiques au bit.

## 1. Lignes changées (B = 999)

« Égales » : simulations à moins de 1e-9 de l'observée ; « vues avant » : celles que l'ancien comptage reconnaissait, égales au bit.

| Cas | Ligne (type) | Statistique | Égales | Vues avant | p Monte-Carlo avant | p Monte-Carlo après | p exacte | p retenue | Verdict |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| coin 7 × 7, graine 12 | Correlation entre annees de developpement adjacentes (test) | 0,711111 | 5 | 1 | 0,042 | 0,050 | — (inchangé) | 0,042 → 0,050 | ECHEC → ALERTE |
| coin 7 × 7, graine par défaut | Correlation entre annees de developpement adjacentes (test) | 0,711111 | 2 | 1 | 0,046 | 0,048 | — (inchangé) | 0,046 → 0,048 | ECHEC (inchangé) |
| Smirnov, T = 11 | Egalite des lois petits vs gros volumes (2 ech.) (diagnostic) | 0,433333 | 134 | 72 | 0,530 | 0,592 | 0,591 (inchangé) | — (inchangé) | INFO (inchangé) |

- **coin 7 × 7, graine 12** : égalités retrouvées, 4 ; hausse de p, 2 × 4/1000 ; la p n'est plus sous alpha/2 = 0,05, d'où ALERTE au lieu d'ECHEC.
- **coin 7 × 7, graine par défaut** : égalités retrouvées, 1 ; hausse de p, 2 × 1/1000.
- **Smirnov, T = 11** : égalités retrouvées, 62 ; hausse de p, 1 × 62/1000.

Dans ces trois cas, aucune autre ligne ne change (liste fermée du script : `p_mc`, `err_mc`, `p_retenue` et `verdict` de la ligne nommée, et ses deux valeurs dans `bootstrap`).

## 2. P globale changée, en baisse (B = 199)

| Cas | B | Ligne | Plus petite p observée | p globale avant | p globale après | Verdict |
| --- | --- | --- | --- | --- | --- | --- |
| coin 6 × 6, graine 8 | 199 | LC. Lecture conjointe de la batterie (toutes familles) | 0,010 (inchangé) | 0,100 | 0,095 | INFO (inchangé) |

La plus petite p observée ne change pas, mais celle d'une simulation monte : une simulation de moins l'égale ou passe dessous. Diagnostic sans p retenue ni verdict. Aucune autre ligne ne change (liste fermée : `p_mc` et `err_mc` de cette ligne).

## 3. Coin 7 × 7 : la graine 12 n'est pas isolée (B = 999)

Corrélation entre années de développement, 21 graines (1 à 20 et 20260831) : 17 p changent, toutes en hausse ; 3 passent de moins de alpha/2 = 0,05 à 0,050 ou plus, donc d'ECHEC à ALERTE (graines 12, 18, 20). « Avant » est ici le comptage exact au bit refait sur les simulations du moteur d'après ; son égalité avec le moteur d'avant est contrôlée au § 1 pour les graines 12 et 20260831.

| Graine | p avant | p après | Verdict après | Franchit 0,05 |
| --- | --- | --- | --- | --- |
| 1 | 0,030 | 0,032 | ECHEC | non |
| 2 | 0,038 | 0,040 | ECHEC | non |
| 3 | 0,022 | 0,026 | ECHEC | non |
| 4 | 0,010 | 0,014 | ECHEC | non |
| 5 | 0,026 | 0,028 | ECHEC | non |
| 6 | 0,026 | 0,032 | ECHEC | non |
| 7 | 0,018 | 0,024 | ECHEC | non |
| 8 | 0,026 | 0,028 | ECHEC | non |
| 9 | 0,024 | 0,024 | ECHEC | non |
| 10 | 0,022 | 0,026 | ECHEC | non |
| 11 | 0,022 | 0,022 | ECHEC | non |
| 12 | 0,042 | 0,050 | ALERTE | **oui** |
| 13 | 0,044 | 0,044 | ECHEC | non |
| 14 | 0,036 | 0,038 | ECHEC | non |
| 15 | 0,024 | 0,026 | ECHEC | non |
| 16 | 0,032 | 0,040 | ECHEC | non |
| 17 | 0,036 | 0,036 | ECHEC | non |
| 18 | 0,044 | 0,052 | ALERTE | **oui** |
| 19 | 0,026 | 0,032 | ECHEC | non |
| 20 | 0,046 | 0,052 | ALERTE | **oui** |
| 20260831 | 0,046 | 0,048 | ECHEC | non |

## 4. σ_USP et étendue du changement

| Cas (B = 999 sauf mention) | σ_USP avant | σ_USP après | Paramètre final identique | Lignes de test changées | Verdicts changés |
| --- | --- | --- | --- | --- | --- |
| coin 7 × 7, graine 12 | 0,05414073125 | 0,05414073125 | oui | 1 sur 25 | 1 |
| coin 7 × 7, graine par défaut | 0,05414073125 | 0,05414073125 | oui | 1 sur 25 | 0 |
| Smirnov, T = 11 | 0,08456458556 | 0,08456458556 | oui | 1 sur 54 | 0 |
| coin 6 × 6, graine 8, B = 199 | 0,06386669988 | 0,06386669988 | oui | 1 sur 25 | 0 |
| coin 6 × 6, graine par défaut | 0,06386669988 | 0,06386669988 | oui | 0 sur 25 | 0 |
| référence `premium` | 0,1114524114 | 0,1114524114 | oui | 0 sur 54 | 0 |
| référence `reserve1` | 0,1073524114 | 0,1073524114 | oui | 0 sur 54 | 0 |
| référence `reserve2` (triangle 8 × 8) | 0,04977646129 | 0,04977646129 | oui | 0 sur 25 | 0 |
| référence `premium_ii6` | 0,1483524114 | 0,1483524114 | oui | 0 sur 54 | 0 |
| référence `premium_net` | 0,1032524114 | 0,1032524114 | oui | 0 sur 54 | 0 |
| référence `premium_interieur` | 0,08713086786 | 0,08713086786 | oui | 0 sur 54 | 0 |
| référence `reserve2_trapeze` | 0,04757970671 | 0,04757970671 | oui | 0 sur 25 | 0 |

## 5. P de famille et p globale

| Cas (B = 999 sauf mention) | Famille | p avant | p après | Ligne identique |
| --- | --- | --- | --- | --- |
| coin 7 × 7, graine 12 | M1. proportionnalite des cumules (annexe XVII D(2)(h)(iii)) | 0,009 | 0,009 | oui |
| coin 7 × 7, graine 12 | M2. variance proportionnelle au cumul (annexe XVII D(2)(h)(iv)) | 0,870 | 0,870 | oui |
| coin 7 × 7, graine 12 | M3. independance (annexe XVII D(2)(h)(i) et (ii)) | 0,002 | 0,002 | oui |
| coin 7 × 7, graine 12 | LC. Lecture conjointe de la batterie (toutes familles) | 0,009 | 0,009 | oui |
| coin 7 × 7, graine par défaut | M1. proportionnalite des cumules (annexe XVII D(2)(h)(iii)) | 0,009 | 0,009 | oui |
| coin 7 × 7, graine par défaut | M2. variance proportionnelle au cumul (annexe XVII D(2)(h)(iv)) | 0,870 | 0,870 | oui |
| coin 7 × 7, graine par défaut | M3. independance (annexe XVII D(2)(h)(i) et (ii)) | 0,022 | 0,022 | oui |
| coin 7 × 7, graine par défaut | LC. Lecture conjointe de la batterie (toutes familles) | 0,022 | 0,022 | oui |
| Smirnov, T = 11 | B. H1 - linearite / proportionnalite (annexe XVII B(2)(g)(i)) | 0,862 | 0,862 | oui |
| Smirnov, T = 11 | D. H3 - lognormalite (annexe XVII B(2)(g)(iii)) | 0,981 | 0,981 | oui |
| Smirnov, T = 11 | E. H4 - independance et validite du MV (annexe XVII B(2)(g)(iv)) | 0,575 | 0,575 | oui |
| Smirnov, T = 11 | F. Stabilite, ruptures et points aberrants | 0,850 | 0,850 | oui |
| Smirnov, T = 11 | LC. Lecture conjointe de la batterie (toutes familles) | 0,836 | 0,836 | oui |
| coin 6 × 6, graine 8, B = 199 | M1. proportionnalite des cumules (annexe XVII D(2)(h)(iii)) | 0,045 | 0,045 | oui |
| coin 6 × 6, graine 8, B = 199 | M2. variance proportionnelle au cumul (annexe XVII D(2)(h)(iv)) | 0,155 | 0,155 | oui |
| coin 6 × 6, graine 8, B = 199 | M3. independance (annexe XVII D(2)(h)(i) et (ii)) | 0,295 | 0,295 | oui |
| coin 6 × 6, graine 8, B = 199 | LC. Lecture conjointe de la batterie (toutes familles) | 0,100 | 0,095 | NON |
| coin 6 × 6, graine par défaut | M1. proportionnalite des cumules (annexe XVII D(2)(h)(iii)) | 0,093 | 0,093 | oui |
| coin 6 × 6, graine par défaut | M2. variance proportionnelle au cumul (annexe XVII D(2)(h)(iv)) | 0,177 | 0,177 | oui |
| coin 6 × 6, graine par défaut | M3. independance (annexe XVII D(2)(h)(i) et (ii)) | 0,315 | 0,315 | oui |
| coin 6 × 6, graine par défaut | LC. Lecture conjointe de la batterie (toutes familles) | 0,208 | 0,208 | oui |
| référence `premium` | B. H1 - linearite / proportionnalite (annexe XVII B(2)(g)(i)) | 0,950 | 0,950 | oui |
| référence `premium` | D. H3 - lognormalite (annexe XVII B(2)(g)(iii)) | 0,438 | 0,438 | oui |
| référence `premium` | E. H4 - independance et validite du MV (annexe XVII B(2)(g)(iv)) | 0,316 | 0,316 | oui |
| référence `premium` | F. Stabilite, ruptures et points aberrants | 0,961 | 0,961 | oui |
| référence `premium` | LC. Lecture conjointe de la batterie (toutes familles) | 0,131 | 0,131 | oui |
| référence `reserve1` | B. H1 - linearite / proportionnalite (annexe XVII C(2)(e)(i)) | 0,950 | 0,950 | oui |
| référence `reserve1` | D. H3 - lognormalite (annexe XVII C(2)(e)(iii)) | 0,438 | 0,438 | oui |
| référence `reserve1` | E. H4 - independance et validite du MV (annexe XVII C(2)(e)(iv)) | 0,316 | 0,316 | oui |
| référence `reserve1` | F. Stabilite, ruptures et points aberrants | 0,961 | 0,961 | oui |
| référence `reserve1` | LC. Lecture conjointe de la batterie (toutes familles) | 0,131 | 0,131 | oui |
| référence `reserve2` (triangle 8 × 8) | M1. proportionnalite des cumules (annexe XVII D(2)(h)(iii)) | 0,023 | 0,023 | oui |
| référence `reserve2` (triangle 8 × 8) | M2. variance proportionnelle au cumul (annexe XVII D(2)(h)(iv)) | 0,471 | 0,471 | oui |
| référence `reserve2` (triangle 8 × 8) | M3. independance (annexe XVII D(2)(h)(i) et (ii)) | 0,008 | 0,008 | oui |
| référence `reserve2` (triangle 8 × 8) | LC. Lecture conjointe de la batterie (toutes familles) | 0,024 | 0,024 | oui |
| référence `premium_ii6` | B. H1 - linearite / proportionnalite (annexe XVII B(2)(g)(i)) | 0,950 | 0,950 | oui |
| référence `premium_ii6` | D. H3 - lognormalite (annexe XVII B(2)(g)(iii)) | 0,438 | 0,438 | oui |
| référence `premium_ii6` | E. H4 - independance et validite du MV (annexe XVII B(2)(g)(iv)) | 0,316 | 0,316 | oui |
| référence `premium_ii6` | F. Stabilite, ruptures et points aberrants | 0,961 | 0,961 | oui |
| référence `premium_ii6` | LC. Lecture conjointe de la batterie (toutes familles) | 0,131 | 0,131 | oui |
| référence `premium_net` | B. H1 - linearite / proportionnalite (annexe XVII B(2)(g)(i)) | 0,950 | 0,950 | oui |
| référence `premium_net` | D. H3 - lognormalite (annexe XVII B(2)(g)(iii)) | 0,438 | 0,438 | oui |
| référence `premium_net` | E. H4 - independance et validite du MV (annexe XVII B(2)(g)(iv)) | 0,316 | 0,316 | oui |
| référence `premium_net` | F. Stabilite, ruptures et points aberrants | 0,961 | 0,961 | oui |
| référence `premium_net` | LC. Lecture conjointe de la batterie (toutes familles) | 0,131 | 0,131 | oui |
| référence `premium_interieur` | B. H1 - linearite / proportionnalite (annexe XVII B(2)(g)(i)) | 0,955 | 0,955 | oui |
| référence `premium_interieur` | D. H3 - lognormalite (annexe XVII B(2)(g)(iii)) | 0,579 | 0,579 | oui |
| référence `premium_interieur` | E. H4 - independance et validite du MV (annexe XVII B(2)(g)(iv)) | 0,423 | 0,423 | oui |
| référence `premium_interieur` | F. Stabilite, ruptures et points aberrants | 0,290 | 0,290 | oui |
| référence `premium_interieur` | LC. Lecture conjointe de la batterie (toutes familles) | 0,650 | 0,650 | oui |
| référence `reserve2_trapeze` | M1. proportionnalite des cumules (annexe XVII D(2)(h)(iii)) | 0,026 | 0,026 | oui |
| référence `reserve2_trapeze` | M2. variance proportionnelle au cumul (annexe XVII D(2)(h)(iv)) | 0,486 | 0,486 | oui |
| référence `reserve2_trapeze` | M3. independance (annexe XVII D(2)(h)(i) et (ii)) | 0,002 | 0,002 | oui |
| référence `reserve2_trapeze` | LC. Lecture conjointe de la batterie (toutes familles) | 0,008 | 0,008 | oui |

## Contrôles

| Contrôle | Cas | Résultat |
| --- | --- | --- |
| cas à p changée | 3 / 3 attendus | tenu |
| cas à p globale changée | 1 / 1 attendus | tenu |
| coin 7 × 7, graines | 21 / 21 attendus | tenu |
| coin 6 × 6, graine par défaut, objets identiques au bit | 1 / 1 attendus | tenu |
| références, objets identiques au bit | 7 / 7 attendus | tenu |
| Témoins des cas négatifs (entrées non altérées, aucun motif) | 4 | oui |
| Cas négatifs détectés (motifs rendus exactement égaux aux attendus) | 21 | oui |
| Motifs de jugement couverts par un cas négatif | 28 | oui |

| Altération | Motifs attendus | Détectée |
| --- | --- | --- |
| p globale : résultat d'avant pris pour celui d'après | conjointe : p d'apres inattendue ; conjointe : p d'apres differente du recalcul independant | oui |
| p globale : résultat d'après pris pour celui d'avant | conjointe : p d'avant inattendue ; conjointe : p d'avant differente du recalcul exact au bit | oui |
| p globale : σ_USP décalé de deux écarts machine | conjointe : parametre final different ; conjointe : changement hors de la liste fermee | oui |
| p globale : une simulation d'une autre statistique décalée | conjointe : simulations differentes ; conjointe : changement hors de la liste fermee | oui |
| p globale : famille absente du calcul | ligne conjointe attendue absente | oui |
| graines : une graine retirée | graines manquantes | oui |
| graines : relevé vide | graines manquantes | oui |
| graines : p d'avant prise pour celle d'après à la graine 12 | graines : p d'apres differente du comptage independant ; graines : franchissements inattendus ; graines : verdict incoherent avec alpha/2 | oui |
| graines : p d'avant au-dessus de celle d'après | graines : p en baisse | oui |
| résultat d'avant pris pour celui d'après | p d'apres inattendue ; p d'apres differente du comptage independant ; verdict inattendu | oui |
| résultat d'après pris pour celui d'avant | p d'avant inattendue ; p d'avant differente du comptage exact au bit ; verdict inattendu | oui |
| verdict attendu inchangé | verdict inattendu | oui |
| σ_USP décalé de deux écarts machine | parametre final different ; changement hors de la liste fermee | oui |
| p globale décalée d'un pas | p de famille ou p globale differente ; changement hors de la liste fermee | oui |
| verdict d'une autre ligne changé | changement hors de la liste fermee | oui |
| une simulation de la statistique décalée de 1e-6 | simulations differentes ; changement hors de la liste fermee | oui |
| ligne attendue absente du calcul | ligne attendue absente | oui |
| lignes de lecture conjointe retirées | p de famille ou p globale absente | oui |
| deux résultats NULL | avant sans sigma_USP ; apres sans sigma_USP | oui |
| objets réduits à leur paramètre final | resultat presque vide | oui |
| cas inchangé remplacé par un cas à p changée | objets differents | oui |

## Provenance

| Grandeur | Valeur |
| --- | --- |
| Date | 2026-12-28 |
| Commande | `LC_ALL=C.UTF-8 Rscript tests/tableau_p_values_et_lois.R --issue 712 --sortie docs/revues/20261228-c2-2-p-values-et-lois/tableau-712.md --remplacer` (racine du dépôt) |
| Moteur avant | `R/engine.R` de `a7acd52541a750dd1db9a51f0ab23c0601d7f9c8` (`git show`), md5 `ab20fe85d9982fb5796e28f347091631` |
| Moteur après | `R/engine.R` de l'arbre de travail, md5 `02e2ce09e28691a7ab8b0787c1ce5695` (le relevé ne vaut que pour ce fichier) |
| Autres fichiers (arbre de travail) | `R/charger_moteur.R` md5 `5ed6226c768d5ad781ea03a7306ccc11` ; `tests/outils_tests.R` md5 `4b530d6e711bd308978d2f010c8061b0` ; `tests/tableau_p_values_et_lois.R` md5 `e393b289cf2a72e7de161dc42bd125bd` |
| HEAD à l'exécution | `a7acd52541a750dd1db9a51f0ab23c0601d7f9c8 (arbre de travail modifié)` |
| R, plateforme | R version 4.3.3 (2024-02-29) ; Ubuntu 24.04.5 LTS ; BLAS : /usr/lib/x86_64-linux-gnu/blas/libblas.so.3.12.0 |
| Paramètres | coins du triangle de contrôle : réserve n° 2, segment II-1 ; Smirnov : primes, segment II-1, données brutes ; références : appels de `CAS` ; B = 999 sauf mention ; graine 20260831 sauf mention ; alpha = 0,10 ; date de référence 2026-12-31 |
| Processus, durée | 4 ; 278 s |

CONTROLES OK
