# Tableau avant / après — σ_USP d'une activité entièrement soumise à un système de péréquation, segment 1 de l'annexe XIV (issue #670, décision CV-10, ADR 0024)

**Le mainteneur a accordé le 25/12/2026, sur le tableau du commit `2d41b4a`, son visa aux σ_USP ci-dessous.**

## En bref

**Ce qui change.** Pour le segment 1 de l'annexe XIV (frais médicaux et réassurance proportionnelle), l'outil refusait tout calcul dès que l'activité était déclarée soumise à un système de péréquation. Il rend maintenant un σ_USP si l'activité est déclarée **entièrement** soumise. Le paramètre standard du mélange est alors celui du règlement d'exécution (UE) 2015/2013 : 2,7 % pour les primes et 5 % pour la réserve, au lieu de 5 % et 5,7 % à l'annexe XIV.

**Lecture retenue par l'outil** (décision CV-10). L'article 149, paragraphe 5, du règlement délégué permet de remplacer l'écart-type des activités soumises par un paramètre propre, et l'autorité de contrôle peut l'exiger. Les articles 218 et 220 et l'annexe XVII ne citent pas l'article 149 : appliquer la méthode de l'annexe XVII avec l'écart-type du règlement d'exécution est une lecture, non une prescription.

**Ce qui ne change pas.** Dans tous les cas comparés en partie 3, une activité non soumise garde exactement ses valeurs, ses p-values et ses verdicts ; seuls quelques textes, qui y sont énumérés, ont changé depuis. Sans déclaration, avec l'ancienne réponse TRUE, ou pour une activité soumise en partie seulement, l'outil refuse toujours. Aucun autre segment n'est touché. Les verdicts et les p-values sont ceux du calcul fait avec l'annexe XIV. Trois diagnostics sans verdict et les intervalles bootstrap changent un peu (partie 2).

**Comment lire les écarts.** À T = 8, −0,00437 en primes et −0,00133 en réserve comparent le nouveau σ_USP au calcul fait avec l'annexe XIV. Ils **ne se comparent pas à la version 4.0.0, qui refusait** : le changement soumis au visa est « refus → σ_USP ». Ces écarts ne dépendent pas des données : ils ne tiennent qu'au risque et à T, sans barème ni σ standard saisis. En relatif, le même écart absolu pèse −4,7 % en réserve n° 2 contre −1,2 % en réserve n° 1, dont le σ_USP est plus grand sur ces jeux.

**Point d'attention.** L'outil ne peut pas vérifier la déclaration. Faite à tort pour une activité non soumise, elle abaisse σ_USP de ces montants : jusqu'à −0,01518 en primes à T = 5, rien dès T = 10. Le résultat porte un avertissement : dans l'application, le résumé du bandeau replié signale la déclaration, et le texte entier se lit une fois le bandeau déplié. L'outil ne vérifie pas non plus les données : années relevant toutes de ce régime, montants après effets du système, flux traités comme dans la mesure de volume.

**Condition de la version 4.1.0** (tout appel et tout objet valables sous 4.0.0 le restent, avec le même σ_USP) : **tenue, sur 136 cas comparés** (partie 3).

## 1. Résultats changés : refus → σ_USP

Jeux de test du dépôt, non des données d'entreprise. « σ estimé » est le terme propre à l'entreprise dans le mélange (correction de taille comprise) : σ_USP = c × σ estimé + (1 − c) × σ standard.

| Méthode | Date (texte) | T | Résultat 4.0.0 | σ_USP nouveau | c | σ estimé | σ standard | Calcul avec l'annexe XIV | Écart | Écart relatif |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Primes, brutes | 2026-12-31 (2019/981) | 8 | refus | **0,1018528021** | 0,81 | 0,1194108668 | 0,027 (annexe : 0,050) | 0,1062228021 | −0,00437 | −4,1 % |
| Primes, brutes | 2027-01-30 (2026/269) | 8 | refus | **0,1018528021** | 0,81 | 0,1194108668 | 0,027 (annexe : 0,050) | 0,1062228021 | −0,00437 | −4,1 % |
| Primes, nettes | 2026-12-31 (2019/981) | 8 | refus | **0,1018528021** | 0,81 | 0,1194108668 | 0,027 (annexe : 0,050) | 0,1062228021 | −0,00437 | −4,1 % |
| Primes, nettes | 2027-01-30 (2026/269) | 8 | refus | **0,1018528021** | 0,81 | 0,1194108668 | 0,027 (annexe : 0,050) | 0,1062228021 | −0,00437 | −4,1 % |
| Réserve 1 | 2026-12-31 (2019/981) | 8 | refus | **0,1062228021** | 0,81 | 0,1194108668 | 0,050 (annexe : 0,057) | 0,1075528021 | −0,00133 | −1,2 % |
| Réserve 1 | 2027-01-30 (2026/269) | 8 | refus | **0,1062228021** | 0,81 | 0,1194108668 | 0,050 (annexe : 0,057) | 0,1075528021 | −0,00133 | −1,2 % |
| Réserve 2 | 2026-12-31 (2019/981) | 8 | refus | **0,0271778536** | 0,81 | 0,0218245107 | 0,050 (annexe : 0,057) | 0,0285078536 | −0,00133 | −4,7 % |
| Réserve 2 | 2027-01-30 (2026/269) | 8 | refus | **0,0271778536** | 0,81 | 0,0218245107 | 0,050 (annexe : 0,057) | 0,0285078536 | −0,00133 | −4,7 % |
| Primes, brutes | 2026-12-31 (2019/981) | 5 | refus | **0,0714720418** | 0,34 | 0,1578001230 | 0,027 (annexe : 0,050) | 0,0866520418 | −0,01518 | −17,5 % |
| Primes, brutes | 2026-12-31 (2019/981) | 6 | refus | **0,0853457669** | 0,51 | 0,1414034645 | 0,027 (annexe : 0,050) | 0,0966157669 | −0,01127 | −11,7 % |
| Primes, brutes | 2026-12-31 (2019/981) | 7 | refus | **0,0949240681** | 0,67 | 0,1283792062 | 0,027 (annexe : 0,050) | 0,1025140681 | −0,00759 | −7,4 % |
| Réserve 1 | 2026-12-31 (2019/981) | 5 | refus | **0,0866520418** | 0,34 | 0,1578001230 | 0,050 (annexe : 0,057) | 0,0912720418 | −0,00462 | −5,1 % |
| Réserve 1 | 2026-12-31 (2019/981) | 6 | refus | **0,0966157669** | 0,51 | 0,1414034645 | 0,050 (annexe : 0,057) | 0,1000457669 | −0,00343 | −3,4 % |
| Réserve 1 | 2026-12-31 (2019/981) | 7 | refus | **0,1025140681** | 0,67 | 0,1283792062 | 0,050 (annexe : 0,057) | 0,1048240681 | −0,00231 | −2,2 % |

- « Résultat 4.0.0 » : réponse TRUE, la seule que la version 4.0.0 admettait pour une activité soumise ; `"entierement"` y est aussi refusé.
- « Calcul avec l'annexe XIV » : moteur 4.0.0, activité déclarée non soumise (FALSE).
- Primes brutes et nettes ont les mêmes valeurs : mêmes séries de test, et facteur de réassurance non proportionnelle de 100 % en annexe XIV.
- La réserve 1 « entièrement » et les primes avec l'annexe XIV donnent le même nombre : le paramètre standard y vaut 5 % dans les deux cas.
- Contrôles tenus : 14 lignes sur 14 (refus des deux moteurs antérieurs, σ standard, facteur c, formule et écart refaits à 1e-12).

## 2. Grandeurs liées, à T = 8

Comparaison du calcul « entièrement soumise » au calcul avec l'annexe XIV, moteur nouveau, B = 99.

| Méthode | Lignes de tests | Verdicts identiques | p-values identiques | Colonnes changées | Variation affichée par rapport au standard |
| --- | --- | --- | --- | --- | --- |
| Primes, brutes | 54 | oui | oui | `estimation` | +112,4 % → +277,2 % |
| Primes, nettes | 54 | oui | oui | `estimation` | +112,4 % → +277,2 % |
| Réserve 1 | 54 | oui | oui | `estimation` | +88,7 % → +112,4 % |
| Réserve 2 | 25 | oui | oui | aucune | −50,0 % → −45,6 % |

La variation affichée change surtout par son dénominateur : elle se mesure au paramètre standard, qui passe de 5 % à 2,7 % (primes) ou de 5,7 % à 5 % (réserve).

Seuls diagnostics dont une valeur change (colonne `estimation`, sans verdict de test) :

| Méthode | Diagnostic | Avec l'annexe XIV | Entièrement soumise |
| --- | --- | --- | --- |
| Primes, brutes | Sensibilite au retrait d'une annee (jackknife) | 0,135064 | 0,140859 |
| Primes, brutes | Largeur relative de l'IC bootstrap 90% | 0,740242 | 0,772002 |
| Primes, brutes | Largeur relative de l'IC bootstrap 90% (delta fixe a delta estime) | 0,733819 | 0,765304 |
| Primes, nettes | Sensibilite au retrait d'une annee (jackknife) | 0,135064 | 0,140859 |
| Primes, nettes | Largeur relative de l'IC bootstrap 90% | 0,740242 | 0,772002 |
| Primes, nettes | Largeur relative de l'IC bootstrap 90% (delta fixe a delta estime) | 0,733819 | 0,765304 |
| Réserve 1 | Sensibilite au retrait d'une annee (jackknife) | 0,133394 | 0,135064 |
| Réserve 1 | Largeur relative de l'IC bootstrap 90% | 0,731088 | 0,740242 |
| Réserve 1 | Largeur relative de l'IC bootstrap 90% (delta fixe a delta estime) | 0,724745 | 0,733819 |

Intervalles bootstrap de σ_USP (percentile), translatés de l'écart :

| Méthode | Calcul | 2,5 % | 5 % | 50 % | 95 % | 97,5 % |
| --- | --- | --- | --- | --- | --- | --- |
| Primes, brutes | annexe XIV | 0,054332 | 0,058011 | 0,096726 | 0,136641 | 0,146765 |
| Primes, brutes | entièrement soumise | 0,049962 | 0,053641 | 0,092356 | 0,132271 | 0,142395 |
| Primes, nettes | annexe XIV | 0,054332 | 0,058011 | 0,096726 | 0,136641 | 0,146765 |
| Primes, nettes | entièrement soumise | 0,049962 | 0,053641 | 0,092356 | 0,132271 | 0,142395 |
| Réserve 1 | annexe XIV | 0,055662 | 0,059341 | 0,098056 | 0,137971 | 0,148095 |
| Réserve 1 | entièrement soumise | 0,054332 | 0,058011 | 0,096726 | 0,136641 | 0,146765 |
| Réserve 2 | annexe XIV | 0,021703 | 0,022393 | 0,026293 | 0,034034 | 0,034379 |
| Réserve 2 | entièrement soumise | 0,020373 | 0,021063 | 0,024963 | 0,032704 | 0,033049 |

Contrôles tenus aux deux dates : oui.

## 3. Non-changements et condition de la version 4.1.0

Colonne « identiques » : objet complet `identical()` au moteur d'avant #670, hors horodatage, durée et version de R, une fois posées les substitutions de texte ci-dessous, **et** `parametre_final` (donc σ_USP) `identical()` à la version 4.0.0. Colonne « relus » : objet **produit par la version 4.0.0**, enregistré, relu par le moteur nouveau ; `engine_parametre_standard()`, `engine_derogations()` et `rapport_html()` l'acceptent, et les deux tables sont `identical()` à celles de la version 4.0.0.

| Segment | Date (texte) | Déclaration | Cas | Identiques | Relus |
| --- | --- | --- | --- | --- | --- |
| XIV-1 | 2026-12-31 (2019/981) | FALSE, σ standard saisi ou non | 8 | 8 | 8 |
| XIV-1 | 2027-01-30 (2026/269) | FALSE, σ standard saisi ou non | 8 | 8 | 8 |
| II-1 | 2026-12-31 (2019/981) | absente, FALSE, TRUE | 12 | 12 | 12 |
| II-1 | 2027-01-30 (2026/269) | absente, FALSE, TRUE | 12 | 12 | 12 |
| II-4 | 2026-12-31 (2019/981) | absente, FALSE, TRUE | 12 | 12 | 12 |
| II-4 | 2027-01-30 (2026/269) | absente, FALSE, TRUE | 12 | 12 | 12 |
| XIV-2 | 2026-12-31 (2019/981) | absente, FALSE, TRUE | 12 | 12 | 12 |
| XIV-2 | 2027-01-30 (2026/269) | absente, FALSE, TRUE | 12 | 12 | 12 |
| XIV-4 | 2026-12-31 (2019/981) | absente, FALSE, TRUE | 12 | 12 | 12 |
| XIV-4 | 2027-01-30 (2026/269) | absente, FALSE, TRUE | 12 | 12 | 12 |
| aucun segment | 2026-12-31 (2019/981) | absente, FALSE, TRUE | 12 | 12 | 12 |
| aucun segment | 2027-01-30 (2026/269) | absente, FALSE, TRUE | 12 | 12 | 12 |
| **Total** |  |  | 136 | 136 | 136 |

**Textes changés depuis le moteur d'avant #670, dans les résultats comparés** (#702). Liste fermée : chaque ancien texte est remplacé par le nouveau dans le résultat ancien, sur les seules lignes visées, puis les deux objets sont comparés en entier. Aucun nombre n'y change ; la cellule que nomme le nouveau texte de la ligne « Cellule aberrante » est recalculée par le script, sans le moteur. Tout autre écart ferait échouer le contrôle. `parametre_final` est comparé à la version 4.0.0 sans substitution.

| Substitution | Issue | Méthodes | Champ | Lignes par résultat | Remplacements faits | Ancien texte | Nouveau texte |
| --- | --- | --- | --- | --- | --- | --- | --- |
| famille H4 | #694 | `premium`, `reserve1` | `tests$famille` | 9 | 918 | E. H4 - independance et validite du MV (annexe XVII  | E. H4 - independance (lecture de l'outil) et validite du MV (annexe XVII  |
| amplitude du volume | #694 | `premium`, `reserve1` | `controles$detail` | 1 | 102 | une amplitude elevee signale une rupture de perimetre | une amplitude elevee peut signaler une rupture de perimetre |
| loi sur ratios bruts | #694, #736 | `premium`, `reserve1` | `tests$loi` | 2 | 204 | loi classique INDICATIVE (ratios heteroscedastiques) -> Monte-Carlo | loi classique INDICATIVE (pi_t constant : r_t i.i.d., mais lognormaux et non normaux) -> Monte-Carlo |
| cellule aberrante | #733, #736 | `reserve2` | `tests$detail` | 1 | 34 | aberrante du triangle (plus petit residu studentise externe) parmi les N_t = 22 cellules des colonnes n_j >= 4, 3 cellule(s) des colonnes n_j = 3 non couverte(s). A lire | aberrante du triangle parmi les N_t = 22 cellules des colonnes n_j >= 4 (les 3 cellules de la colonne n_j = 3 ne sont pas couvertes), la plus petite p-value de Student des residus studentises externes etant celle de la cellule (i = 0, j = 2), facteur C(i,j+1)/C(i,j). A lire |

La cellule nommée (i = 0, j = 2) n'est pas écrite dans la liste : elle est refaite sur le triangle par `lm()` et `rstudent()`, sans le moteur.

L'objet complet n'est pas comparé à la version 4.0.0 : il en diffère déjà avant #670 (verdict de Bartels et plusieurs `detail` depuis B4), ce que le mainteneur a accepté (ADR 0024, « Condition de la version 4.1.0 »).

| Autre contrôle | Résultat |
| --- | --- |
| Valeurs visées : les 14 σ_USP de la partie 1 du tableau de `2d41b4a` (versé tel quel : `docs/revues/20261225-b6-perequation/tableau-670-vise-commit-2d41b4a.md`), retrouvés par leur clé (méthode, date, T), à 1e-06 près ; écart relatif maximal 1,264e-09 | oui |
| Refus en XIV-1 : sans déclaration, TRUE, `"en_partie"` ; σ standard saisi ou non ; deux dates (la version 4.0.0 refuse aussi) | 48 / 48 cas |
| `engine_valider_declarations()` et `usp_parametre_standard()` : éléments d'avant #670 `identical()`, en tête, pour les trois déclarations déjà admises (4 variantes × 16 segments × 2 textes ; texte des motifs de refus excepté) | 384 / 384 cas |
| Références de `tests/reference/` conformes sans patch (seuil 1e-06 ; écart maximal 0) | 7 / 7 |
| Feuilles par objet comparé (aucun vide) | de 4345 à 13056 |
| Témoins des cas négatifs (résultats non altérés, aucun motif rendu), un par jugement | 11 / 11 |
| Cas négatifs détectés | 82 / 82 |
| Motifs de jugement couverts par au moins un cas négatif | 55 / 55 |

Cas négatifs exécutés par les mêmes fonctions que les contrôles ; un cas est détecté si les motifs rendus sont exactement ceux attendus :

| Altération | Motifs attendus | Détectée |
| --- | --- | --- |
| ok = FALSE | sigma_USP nouveau absent | oui |
| σ_USP non numérique | sigma_USP nouveau absent | oui |
| deux σ_USP | sigma_USP nouveau absent | oui |
| σ_USP infini | sigma_USP nouveau absent | oui |
| calcul avec l'annexe refusé | sigma_USP de l'annexe absent | oui |
| trois refus antérieurs au lieu de quatre | quatre refus anterieurs attendus | oui |
| un moteur antérieur qui ne refuse pas | un moteur anterieur ne refuse pas | oui |
| facteur c à 0,80 | facteur c inattendu | oui |
| σ standard du résultat à 0,05 | sigma standard inattendu | oui |
| σ de l'annexe à 0,06 | sigma de l'annexe inattendu | oui |
| terme estimé décalé de deux écarts machine | terme estime different | oui |
| σ_USP nouveau décalé de 1e-9 | formule non retrouvee ; ecart inattendu | oui |
| σ_USP de l'annexe décalé de 1e-9 | ecart inattendu | oui |
| résultat FALSE pris pour « entièrement » | sigma standard inattendu ; formule non retrouvee ; ecart inattendu | oui |
| table de l'acte aux valeurs permutées, Primes, brutes | sigma standard inattendu ; formule non retrouvee ; ecart inattendu | oui |
| table de l'acte aux valeurs permutées, Primes, nettes | sigma standard inattendu ; formule non retrouvee ; ecart inattendu | oui |
| table de l'acte aux valeurs permutées, Réserve 1 | sigma standard inattendu ; formule non retrouvee ; ecart inattendu | oui |
| table de l'acte aux valeurs permutées, Réserve 2 | sigma standard inattendu ; formule non retrouvee ; ecart inattendu | oui |
| tables de tests et intervalles absents | table de tests vide ; colonnes de p-values absentes ; intervalle absent | oui |
| table de tests de l'annexe sans ligne | table de tests vide | oui |
| table de tests nouvelle sans ligne | table de tests vide | oui |
| tables sans colonne de p-value | colonnes de p-values absentes | oui |
| quatre bornes d'intervalle | intervalle absent | oui |
| nom d'une ligne de test changé | lignes differentes ; colonnes changees inattendues | oui |
| verdict d'une ligne changé | verdicts differents ; colonnes changees inattendues | oui |
| p-value retenue d'une ligne décalée de 1e-9 | p-values differentes ; colonnes changees inattendues | oui |
| p-value Monte-Carlo d'une ligne décalée de 1e-9 | p-values differentes ; colonnes changees inattendues | oui |
| statistique d'une ligne décalée de 1e-9 | colonnes changees inattendues | oui |
| colonne ajoutée à la table nouvelle | colonnes changees inattendues | oui |
| borne d'intervalle décalée de 1e-9 | intervalle non translate | oui |
| résultat de la 4.0.0 absent | v4.0.0 sans sigma_USP | oui |
| résultat d'avant #670 refusé | avant sans sigma_USP | oui |
| résultat nouveau refusé | apres sans sigma_USP | oui |
| trois résultats NULL | v4.0.0 sans sigma_USP ; avant sans sigma_USP ; apres sans sigma_USP | oui |
| objets réduits à leur paramètre final | resultat presque vide | oui |
| une réplication bootstrap décalée de deux écarts machine | objet complet different de la tete | oui |
| paramètre final de la 4.0.0 décalé de deux écarts machine | parametre_final different de v4.0.0 | oui |
| texte changé hors de la liste (`detail` de Shapiro-Francia) | objet complet different de la tete | oui |
| texte changé dans un champ visé par la liste (`famille`) | objet complet different de la tete | oui |
| nombre changé dans un texte visé par la liste (amplitude 1,29 → 1,30) | objet complet different de la tete | oui |
| verdict d'une ligne changé dans le résultat nouveau | objet complet different de la tete | oui |
| substitution retirée de la liste | objet complet different de la tete | oui |
| substitution inutile (ancien texte absent des résultats) | substitution sans effet | oui |
| substitution visant une ligne de plus | substitution sans effet | oui |
| liste de substitutions vide | liste de substitutions vide | oui |
| nombre donné comme ancienne valeur | substitution d'une valeur qui n'est pas un texte | oui |
| substitution d'un champ numérique (`p_mc`) | champ non textuel | oui |
| nombre ajouté au nouveau texte | nombre change par une substitution | oui |
| nombre du texte remplacé par un autre (N_t = 22 → 21) | nombre change par une substitution | oui |
| substitution jamais posée sur l'ensemble des cas | substitution jamais utilisee | oui |
| objet 4.0.0 absent | objet absent ou sans sigma_USP | oui |
| objet 4.0.0 privé de son champ `activite_perequation` | trace refusee ; derogations refusees ; rapport fige refuse | oui |
| moteur nouveau qui ne reconnaîtrait plus un champ logique | trace refusee ; derogations refusees ; rapport fige refuse | oui |
| une cellule de la table du paramètre standard changée | table du parametre standard differente | oui |
| table du paramètre standard réduite à cinq lignes | table du parametre standard presque vide ; table du parametre standard differente | oui |
| colonne ajoutée aux dérogations | derogations differentes | oui |
| rapport figé vide | rapport fige vide | oui |
| calcul abouti pris pour un refus | pas de refus | oui |
| refus portant un paramètre final | pas de refus | oui |
| refus dont `ok` vaut TRUE | pas de refus | oui |
| refus sans motif | pas de refus | oui |
| 4.0.0 qui calculerait | v4.0.0 ne refuse pas | oui |
| deux motifs de refus | plusieurs motifs | oui |
| refus pour un autre motif | motif inattendu | oui |
| déclaration rendue avec dix éléments | declarations : onze elements attendus | oui |
| éléments rendus dans un autre ordre | declarations : noms ou ordre differents | oui |
| facteur NP rendu changé | declarations : valeurs differentes | oui |
| paramètre standard absent | parametre standard : presence inattendue | oui |
| paramètre standard réduit à cinq éléments | parametre standard : presque vide | oui |
| σ standard décalé de deux écarts machine | parametre standard : elements differents | oui |
| référence dont σ_USP est décalé de 2e-6 en relatif | reference non conforme | oui |
| référence réduite à son paramètre final | reference presque vide | oui |
| échec d'un cas, relevé sous le nom du cas | cas -- motif | oui |
| bloc de contrôles auquel manque un cas | temoin -- nombre de cas inattendu | oui |
| bloc de contrôles vide | temoin -- nombre de cas inattendu | oui |
| bloc de contrôles portant un échec | temoin -- echec releve | oui |
| table des valeurs visées vide | table visee vide ou de longueur inattendue | oui |
| table des valeurs visées amputée d'une ligne | table visee vide ou de longueur inattendue | oui |
| clé d'une valeur calculée changée (T) | cles calculees differentes des cles visees | oui |
| clé répétée dans les valeurs calculées | cles calculees differentes des cles visees | oui |
| valeur visée décalée de 2e-6 en relatif | valeur visee non retrouvee | oui |
| σ_USP calculé décalé de 2e-6 en relatif | valeur visee non retrouvee | oui |

## Provenance

| Grandeur | Valeur |
| --- | --- |
| Date | 2027-01-01 |
| Commande | `LC_ALL=C.UTF-8 Rscript tests/tableau_perequation_entiere.R --sortie docs/tableaux/20270101-issue749-perequation-entiere.md --remplacer` (racine du dépôt) |
| Moteur 4.0.0 | `R/engine.R` de `e25dc06e789aee384cdbacf3ee3383aa8bf3d5df` (`git show`), md5 `393cfe9d2ff8b4c1f355baf681a83740` |
| Moteur d'avant #670 | `R/engine.R` de `e6381bce0630e6d27ab53ef2e3f83b23f6649b55` (`git show`), md5 `4288b3a7f715fc987db962dce2af1cdb` |
| Moteur nouveau | `R/engine.R` de l'arbre de travail, md5 `7de1b82b34770ee2c8bc5d91e3c87927` (le relevé ne vaut que pour ce fichier) |
| Autres fichiers (arbre de travail) | `R/charger_moteur.R` md5 `5ed6226c768d5ad781ea03a7306ccc11` ; `R/display_helpers.R` md5 `adba1724b409b68037fb8b51d631774a` ; `tests/outils_tests.R` md5 `4b530d6e711bd308978d2f010c8061b0` ; `tests/tableau_perequation_entiere.R` md5 `108b776dd1b7e23a57c7d1a31b265a82` |
| HEAD à l'exécution | `e7b97d587adf3480bec5fe490cf55ba66cff6281 (arbre de travail modifié)` |
| R, plateforme | R version 4.3.3 (2024-02-29) ; Ubuntu 24.04.5 LTS ; BLAS : /usr/lib/x86_64-linux-gnu/blas/libblas.so.3.12.0 |
| Paramètres | B = 99 (réduit : 999 par défaut, σ_USP n'en dépend pas ; références à 999) ; graine 20260831 ; alpha = 0,10 ; jeux `tests/donnees/donnees_ln.csv` et `triangle_mw.csv` ; à la date du texte 2026/269, `reassurance_np = TRUE` (primes nettes) et `cdd_qualifiante = FALSE` (réserve) |
| Processus, durée | 4 ; 563 s |

CONTROLES OK
