# Tableau avant / après — Mann-Kendall, loi exacte jusqu'à 49 années (issue #714)

## Ce qui change

La loi exacte du S de Mann-Kendall était calculée jusqu'à 12 années ; elle l'est jusqu'à 49. À π̂ constant et sans ex æquo, la p exacte est donc retenue de 13 à 49 années, à la place de la p Monte-Carlo, qui l'estimait avec l'erreur de B simulations. Un verdict peut changer dans les deux sens.

Le champ `loi` ne dit plus « loi exacte » quand la p exacte manque : ex æquo, ou plus de 49 années.

σ_USP, p de famille et p globale sont inchangés sur tous les cas ; les trois témoins et les sept références sont identiques au bit.

## 1. P exacte attribuée : ligne « Tendance monotone du ratio S/P », volumes constants (B = 999)

| Cas | S | p exacte | p de `cor.test()`, exacte | p Monte-Carlo | p retenue | Nature de la p retenue | Verdict |
| --- | --- | --- | --- | --- | --- | --- | --- |
| T = 13 | −34 | — → 0,04218 | 0,04218 | 0,052 (inchangé) | 0,052 → 0,04218 | Monte-Carlo (bootstrap parametrique) → exacte | ALERTE → ECHEC |
| T = 15 | −37 | — → 0,07433 | 0,07433 | 0,104 (inchangé) | 0,104 → 0,07433 | Monte-Carlo (bootstrap parametrique) → exacte | OK → ALERTE |
| T = 17 | 40 | — → 0,1089 | 0,1089 | 0,098 (inchangé) | 0,098 → 0,1089 | Monte-Carlo (bootstrap parametrique) → exacte | ALERTE → OK |
| T = 20 | 54 | — → 0,0855 | 0,0855 | 0,116 (inchangé) | 0,116 → 0,0855 | Monte-Carlo (bootstrap parametrique) → exacte | OK → ALERTE |
| T = 49 | 230 | — → 0,04801 | 0,04801 | 0,048 (inchangé) | 0,048 → 0,04801 | Monte-Carlo (bootstrap parametrique) → exacte | ECHEC (inchangé) |

- **T = 13, 15 et 20** : la p exacte est sous le seuil (0,05 ou 0,10), la p Monte-Carlo juste au-dessus ; le verdict devient plus sévère.
- **T = 17** : la p exacte est au-dessus de 0,10, la p Monte-Carlo juste au-dessous ; ALERTE devient OK.
- **T = 49** : les deux p donnent le même verdict.

Ces séries sont choisies près d'un seuil.

## 2. Textes seuls (B = 99)

| Cas | `loi` avant | `loi` après | p Monte-Carlo retenue | Verdict |
| --- | --- | --- | --- | --- |
| T = 8, volumes constants, ex æquo | loi exacte de S (distribution mahonienne) | loi de S (distribution mahonienne), exacte sans ex aequo seulement | 1,000 (inchangé) | OK (inchangé) |
| T = 13, volumes constants, ex æquo | loi exacte de S (distribution mahonienne) | loi de S (distribution mahonienne), exacte sans ex aequo seulement | 0,180 (inchangé) | OK (inchangé) |
| T = 13, volumes variables, ex æquo | loi de S (distribution mahonienne), exacte a pi_t constant seulement (regle R7) | loi de S (distribution mahonienne), exacte a pi_t constant et sans ex aequo seulement (regle R7) | 0,240 (inchangé) | OK (inchangé) |
| T = 50, volumes constants | loi exacte de S (distribution mahonienne) | loi de S (distribution mahonienne), calculee jusqu'a T = 49 seulement | 0,140 (inchangé) | OK (inchangé) |

Avec ex æquo, le commentaire, inchangé, donne déjà la raison (« ex aequo dans r : loi conditionnelle non tabulee, p_min et p exacte non attribuees »). Au-delà de 49 années, il la donne maintenant en tête (paragraphe 5).

## 3. σ_USP et étendue du changement

| Cas | σ_USP avant | σ_USP après | Paramètre final identique | Lignes de test changées | Verdicts changés | P de famille et p globale |
| --- | --- | --- | --- | --- | --- | --- |
| T = 13 | 0,1246408825 | 0,1246408825 | oui | 1 sur 54 | 1 | inchangées |
| T = 15 | 0,1255970148 | 0,1255970148 | oui | 1 sur 54 | 1 | inchangées |
| T = 17 | 0,1246887156 | 0,1246887156 | oui | 1 sur 54 | 1 | inchangées |
| T = 20 | 0,1236659187 | 0,1236659187 | oui | 1 sur 54 | 1 | inchangées |
| T = 49 | 0,1202283794 | 0,1202283794 | oui | 1 sur 54 | 0 | inchangées |
| T = 8, volumes constants, ex æquo | 0,1136147726 | 0,1136147726 | oui | 1 sur 53 | 0 | inchangées |
| T = 13, volumes constants, ex æquo | 0,127682236 | 0,127682236 | oui | 1 sur 54 | 0 | inchangées |
| T = 13, volumes variables, ex æquo | 0,1104205554 | 0,1104205554 | oui | 1 sur 54 | 0 | inchangées |
| T = 50, volumes constants | 0,1201808868 | 0,1201808868 | oui | 1 sur 54 | 0 | inchangées |
| T = 8, volumes constants | 0,1190728382 | 0,1190728382 | oui | 0 sur 53 | 0 | inchangées |
| T = 12, volumes constants | 0,1239462782 | 0,1239462782 | oui | 0 sur 54 | 0 | inchangées |
| T = 13, volumes variables | 0,1081299647 | 0,1081299647 | oui | 0 sur 54 | 0 | inchangées |
| référence `premium` | 0,1114524114 | 0,1114524114 | oui | 0 sur 54 | 0 | inchangées |
| référence `reserve1` | 0,1073524114 | 0,1073524114 | oui | 0 sur 54 | 0 | inchangées |
| référence `reserve2` | 0,04977646129 | 0,04977646129 | oui | 0 sur 25 | 0 | inchangées |
| référence `premium_ii6` | 0,1483524114 | 0,1483524114 | oui | 0 sur 54 | 0 | inchangées |
| référence `premium_net` | 0,1032524114 | 0,1032524114 | oui | 0 sur 54 | 0 | inchangées |
| référence `premium_interieur` | 0,08713086786 | 0,08713086786 | oui | 0 sur 54 | 0 | inchangées |
| référence `reserve2_trapeze` | 0,04757970671 | 0,04757970671 | oui | 0 sur 25 | 0 | inchangées |

## 4. P de famille et p globale

Elles n'utilisent que des p Monte-Carlo, inchangées.

| Cas | Famille | p avant | p après | Tests avant | Tests après |
| --- | --- | --- | --- | --- | --- |
| T = 13 | B. H1 - linearite / proportionnalite (annexe XVII B(2)(g)(i)) | 0,063 | 0,063 | 2 | 2 |
| T = 13 | D. H3 - lognormalite (annexe XVII B(2)(g)(iii)) | 0,697 | 0,697 | 6 | 6 |
| T = 13 | E. H4 - independance et validite du MV (annexe XVII B(2)(g)(iv)) | 0,084 | 0,084 | 3 | 3 |
| T = 13 | F. Stabilite, ruptures et points aberrants | 0,012 | 0,012 | 3 | 3 |
| T = 13 | LC. Lecture conjointe de la batterie (toutes familles) | 0,030 | 0,030 | 14 | 14 |
| T = 15 | B. H1 - linearite / proportionnalite (annexe XVII B(2)(g)(i)) | 0,102 | 0,102 | 2 | 2 |
| T = 15 | D. H3 - lognormalite (annexe XVII B(2)(g)(iii)) | 0,676 | 0,676 | 6 | 6 |
| T = 15 | E. H4 - independance et validite du MV (annexe XVII B(2)(g)(iv)) | 0,004 | 0,004 | 3 | 3 |
| T = 15 | F. Stabilite, ruptures et points aberrants | 0,005 | 0,005 | 3 | 3 |
| T = 15 | LC. Lecture conjointe de la batterie (toutes familles) | 0,014 | 0,014 | 14 | 14 |
| T = 17 | B. H1 - linearite / proportionnalite (annexe XVII B(2)(g)(i)) | 0,131 | 0,131 | 2 | 2 |
| T = 17 | D. H3 - lognormalite (annexe XVII B(2)(g)(iii)) | 0,612 | 0,612 | 6 | 6 |
| T = 17 | E. H4 - independance et validite du MV (annexe XVII B(2)(g)(iv)) | 0,004 | 0,004 | 3 | 3 |
| T = 17 | F. Stabilite, ruptures et points aberrants | 0,141 | 0,141 | 3 | 3 |
| T = 17 | LC. Lecture conjointe de la batterie (toutes familles) | 0,014 | 0,014 | 14 | 14 |
| T = 20 | B. H1 - linearite / proportionnalite (annexe XVII B(2)(g)(i)) | 0,120 | 0,120 | 2 | 2 |
| T = 20 | D. H3 - lognormalite (annexe XVII B(2)(g)(iii)) | 0,506 | 0,506 | 6 | 6 |
| T = 20 | E. H4 - independance et validite du MV (annexe XVII B(2)(g)(iv)) | 0,019 | 0,019 | 3 | 3 |
| T = 20 | F. Stabilite, ruptures et points aberrants | 0,146 | 0,146 | 3 | 3 |
| T = 20 | LC. Lecture conjointe de la batterie (toutes familles) | 0,061 | 0,061 | 14 | 14 |
| T = 49 | B. H1 - linearite / proportionnalite (annexe XVII B(2)(g)(i)) | 0,058 | 0,058 | 2 | 2 |
| T = 49 | D. H3 - lognormalite (annexe XVII B(2)(g)(iii)) | 0,144 | 0,144 | 6 | 6 |
| T = 49 | E. H4 - independance et validite du MV (annexe XVII B(2)(g)(iv)) | 0,001 | 0,001 | 3 | 3 |
| T = 49 | F. Stabilite, ruptures et points aberrants | 0,002 | 0,002 | 3 | 3 |
| T = 49 | LC. Lecture conjointe de la batterie (toutes familles) | 0,004 | 0,004 | 14 | 14 |

## 5. Commentaires changés

Le premier vaut pour les cinq cas du paragraphe 1 : la p retenue n'est plus simulée, la phrase sur l'aléa de simulation disparaît.

**T = 13**

- avant : Un ECHEC ou une ALERTE signale une derive monotone du ratio S/P dans le temps, contraire a la constance de beta. A lire avec "Tendance par signes du ratio S/P" et "Correlation ratio S/P vs temps", qui visent la meme alternative. Verdict sensible a l'alea de simulation (p a moins de 2 erreurs de Monte-Carlo du seuil).
- après : volumes constants : pi_t est constant quel que soit delta, ce qui rend les residus echangeables et la loi exacte applicable. Un ECHEC ou une ALERTE signale une derive monotone du ratio S/P dans le temps, contraire a la constance de beta. A lire avec "Tendance par signes du ratio S/P" et "Correlation ratio S/P vs temps", qui visent la meme alternative.

**T = 50, volumes constants**

- avant : Un ECHEC ou une ALERTE signale une derive monotone du ratio S/P dans le temps, contraire a la constance de beta. A lire avec "Tendance par signes du ratio S/P" et "Correlation ratio S/P vs temps", qui visent la meme alternative. Verdict sensible a l'alea de simulation (p a moins de 2 erreurs de Monte-Carlo du seuil).
- après : T > 49 : la loi exacte de S n'est calculee par l'outil que jusqu'a T = 49, aucune p exacte n'est donc attribuee. Un ECHEC ou une ALERTE signale une derive monotone du ratio S/P dans le temps, contraire a la constance de beta. A lire avec "Tendance par signes du ratio S/P" et "Correlation ratio S/P vs temps", qui visent la meme alternative. Verdict sensible a l'alea de simulation (p a moins de 2 erreurs de Monte-Carlo du seuil).

## Contrôles

| Contrôle | Cas | Résultat |
| --- | --- | --- |
| p exacte attribuée | 5 / 5 attendus | tenu |
| textes seuls | 4 / 4 attendus | tenu |
| témoins, objets identiques au bit | 3 / 3 attendus | tenu |
| références, objets identiques au bit | 7 / 7 attendus | tenu |
| Témoins des cas négatifs (entrées non altérées, aucun motif) | 3 | oui |
| Cas négatifs détectés (motifs rendus exactement égaux aux attendus) | 15 | oui |
| Motifs de jugement couverts par un cas négatif | 13 | oui |

| Altération | Motifs attendus | Détectée |
| --- | --- | --- |
| résultat d'avant pris pour celui d'après | valeur d'apres inattendue ; p exacte differente de cor.test() | oui |
| résultat d'après pris pour celui d'avant | valeur d'avant inattendue | oui |
| p exacte décalée de 1e-6 | valeur d'apres inattendue ; p exacte differente de cor.test() | oui |
| série d'un autre S | changement hors de la liste fermee ; p exacte differente de cor.test() | oui |
| verdict d'avant gardé | valeur d'apres inattendue | oui |
| loi dite exacte avec ex æquo | valeur d'apres inattendue | oui |
| σ_USP décalé de deux écarts machine | parametre final different ; changement hors de la liste fermee | oui |
| p globale décalée d'un pas | p de famille ou p globale inattendue ; changement hors de la liste fermee | oui |
| verdict d'une autre ligne changé | changement hors de la liste fermee | oui |
| une simulation changée | simulations differentes ; changement hors de la liste fermee | oui |
| ligne attendue absente du calcul | ligne attendue absente | oui |
| lignes de lecture conjointe retirées | p de famille ou p globale absente | oui |
| deux résultats NULL | avant sans sigma_USP ; apres sans sigma_USP | oui |
| objets réduits à leur paramètre final | resultat presque vide | oui |
| témoin remplacé par un cas à p exacte | objets differents | oui |

## Provenance

| Grandeur | Valeur |
| --- | --- |
| Date | 2026-12-28 |
| Commande | `LC_ALL=C.UTF-8 Rscript tests/tableau_p_values_et_lois.R --issue 714 --sortie docs/revues/20261228-c2-2-p-values-et-lois/tableau-714.md` (racine du dépôt) |
| Moteur avant | `R/engine.R` de `516bdd8f22e6b3f3e10dde08e6f204348c1ac103` (`git show`), md5 `15794301c584db13f8d3a7d2b81ef8df` |
| Moteur après | `R/engine.R` de l'arbre de travail, md5 `72cb92b59a10ca68718f6bebde8f2174` (le relevé ne vaut que pour ce fichier) |
| Autres fichiers (arbre de travail) | `R/charger_moteur.R` md5 `5ed6226c768d5ad781ea03a7306ccc11` ; `tests/outils_tests.R` md5 `4b530d6e711bd308978d2f010c8061b0` ; `tests/tableau_p_values_et_lois.R` md5 `87f152f56609b5db78580ae9637d03a0` |
| HEAD à l'exécution | `516bdd8f22e6b3f3e10dde08e6f204348c1ac103 (arbre de travail modifié)` |
| R, plateforme | R version 4.3.3 (2024-02-29) ; Ubuntu 24.04.5 LTS ; BLAS : /usr/lib/x86_64-linux-gnu/blas/libblas.so.3.12.0 |
| Paramètres | primes, segment II-1, données brutes ; B = 999 (paragraphe 1) ou 99 (paragraphe 2 et témoins) ; références : appels de `CAS`, B = 999 ; graine 20260831 ; alpha = 0,10 ; date de référence 2026-12-31 |
| Processus, durée | 4 ; 138 s |

CONTROLES OK
