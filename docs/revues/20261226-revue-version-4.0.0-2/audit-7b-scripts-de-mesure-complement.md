# Audit de version 4.0.0, seconde revue, étape 7 — lot 7, rapport complémentaire (7b)

Relance ciblée : en-têtes, commentaires de corps et longues phrases imprimées que le rapport `audit-7.md` (§ 1.1) déclarait non lus. État audité : `bc2c0a61` pour `tests/`, `R/` et `docs/tableaux/` ; ces dossiers n'ont pas changé depuis. R 4.3.3, `LC_ALL=C.UTF-8`, essais dans une copie hors du dépôt. Aucune écriture dans le dépôt.

## 1. Couverture

### 1.1 Lecture

Méthode : extraction, pour chaque fichier, de tous les commentaires et de toutes les chaînes de plus de 28 caractères, avec leur numéro de ligne ; lecture de cette extraction en entier. Ce qui avait déjà été lu dans un fichier précédent (blocs recopiés à l'identique) n'est pas relu une seconde fois. Avec le code lu en première mission, les 22 fichiers sont désormais couverts sur toutes leurs lignes.

| Fichier (`tests/`) | Lignes |
|---|---|
| `calibration_mc_mw_t8.R` | 1-3775 |
| `puissance_mw_t8.R` | 1-3668 |
| `p_conditionnelle_regime_t8.R` | 1-3564 |
| `constats_puissance_t8.R` | 1-2576 |
| `simulation_jm1_trapeze_t8.R` | 1-2443 |
| `niveau_mw_trapeze_t8.R` | 1-1804 |
| `couverture_ic_sigma_mw_t8.R` | 1-1791 |
| `grille_regime_t8.R` | 1-1726 |
| `couverture_ic_sigma_mw_imbrique_t8.R` | 1-1637 |
| `conservatisme_interieur_t8.R` | 1-1423 |
| `taux_franchissement_reperes.R` | 1-1159 |
| `mesure_calendaire_t8.R` | 1-1039 |
| `couverture_ic_sigma_t8.R` | 1-1010 |
| `mesure_b_dossier_t8.R` | 1-1004 |
| `double_bootstrap_mw.R` | 1-920 |
| `mesure_dw_rho_negatif_t8.R` | 1-885 |
| `comparer_ajusteurs_bootstrap.R` | 1-598 |
| `mesure_correlation_cvm_ad_t8.R` | 1-568 |
| `mesure_lb1_dw_t8.R` | 1-542 |
| `enumeration_spearman_ex_aequo.R` | 1-276 |
| `unitaires/test_calibration.R` | 1-1137 |
| `unitaires/test_outillage_mesure.R` | 1-846 |

**Reste non couvert dans le lot** : rien en lecture. En exécution, restent hors d'atteinte les campagnes complètes, ainsi que `calibration_regime_ordre_volumes_t8.R` (brut hors dépôt) et `conservatisme_interieur_t8.R` (D-35, connu), comme dit au rapport 7.

**Limite** : les textes des critères et protocoles recopiés « sans modification » ont été lus, mais leur identité avec la spécification est établie par les contrôles (t) des scripts et par la comparaison des 12 blocs faite en première mission, non refaite ici.

### 1.2 Contrôles et essais

| Contrôle | Résultat |
|---|---|
| Chemins `docs/`, `tests/`, `R/` et noms de fonctions cités dans les 22 fichiers, contre le dépôt et le moteur | un seul nom inexistant (m14) |
| `grille_regime_t8.R --essai` | refus : « option inconnue : --essai ». Le script n'a pas ce mode ; son essai réduit passe par `--M`, `--R`, `--R-P` |
| `grille_regime_t8.R --M 60 --R 60 --R-P 40` | code 0, 37 s, « Bilan : OK », tous les contrôles d'intégrité OK. **Le script tourne au moteur courant** (réparation de #662 confirmée) |
| Idem à `--R 150` | code 0, 66 s, « Bilan : OK » |
| `simulation_jm1_trapeze_t8.R --essai --processus 1` | code 1, 179 s, « INTEGRITE ECHEC avant tout tirage : (r567) initial, (m) ». **Confirmé : il ne tourne plus** |
| `mesure_b_dossier_t8.R --essai` | code 0, 66 s |
| `constats_puissance_t8.R --partie esd --R 100 --R-modele 5` | code 0, 16 s (partie non exécutée en première mission) |
| Neuf valeurs de l'acte 2019/981 dans `test_calibration.R` (l. 70-78) contre les lignes citées du xhtml du 14.11.2024 | 9 / 9 : valeur et numéro de ligne exacts |

### 1.3 Statut de `simulation_jm1_trapeze_t8.R`

L'affirmation de la première revue est exacte, et le cas est **déjà connu, décidé et écrit** ; ce n'est donc pas un constat nouveau.

- (r567) échoue parce que le script obtient sa variante V0 du moteur, qui simule aujourd'hui selon V2 (`414e723c`). Le bras V0 ne reproduit plus le brut de #567.
- (m) échoue parce que `R/engine.R:14430` cite le script en commentaire.
- L'arrêt précède tout tirage : aucun chiffre faux ne peut sortir.
- Décisions : forme (b) de #618 (Q-74-3 (a)), citation gardée (Q-74-10 (a)), en-tête non retouché parce que le script est figé par son md5 `1e320e8e…` (Q-76-7 (a), (iii)). Le md5 est inchangé. Le guide le dit (`sec:trapeze-niveau`) et `docs/suivi-documentation/III-M.md` (l. 177-181) nomme les deux mêmes contrôles en échec, avec leur cause.

## 2. Constats de version nouveaux

**Aucun** (pas de N7-2). Les écarts trouvés sont des phrases restées à un état antérieur du moteur, dans des scripts hors CI. Aucun ne fausse un chiffre, une p-value, un verdict ni un relevé versé : les relevés cités sont antérieurs aux changements et exacts à leur date.

## 3. Défauts mineurs

Critère ADR 0018 : « aucun » pour tous. Effet commun de m8 à m11 : une nouvelle exécution écrirait une phrase fausse dans un relevé daté.

- **m8** — `tests/mesure_b_dossier_t8.R:902, 917` (imprimés), `3, 15` (en-tête) : « six cas de `CAS` ». Le plan est `names(OT$CAS)` (l. 288), soit sept cas depuis l'ajout de `reserve2_trapeze`. Exécuté : la sortie annonce « sur les six cas » et tabule sept cas.
- **m9** — `tests/constats_puissance_t8.R:2461` et en-tête l. 408-409, phrase imprimée de C7 (« Verdict de la ligne du moteur : ALERTE si k̂ = 1, ECHEC si k̂ = 2 ») : la ligne ESD est un diagnostic de verdict INFO depuis #304. Exécuté : la même sortie imprime cette phrase et, au contrôle de transcription, « ligne diagnostic de verdict INFO (#304) … OK ». Le relevé `20261018-issue174-esd.md` précède #304 (20/10/2026) et reste exact à sa date.
- **m10** — même fichier, l. 1300 et en-tête l. 132-134, phrase imprimée de C4 (« p exacte de la ligne secondaire Shapiro-Wilk ») : cette ligne est retirée du moteur (#302), ce que le même tableau dit quelques lignes plus bas. Exécuté : phrase présente dans la sortie. Le relevé `20261018-issue118-normalite.md` précède #302.
- **m11** — `tests/grille_regime_t8.R:1254` (imprimé), `151, 168` (en-tête) : « après Holm (22) ». L'ajustement porte sur `F_R`, soit 20 statistiques depuis #302 et #303, ce que disent le contrôle (b) de la même sortie et le commentaire des l. 362-372. Exécuté à `--R 150` : 18 cellules de détail impriment « (22) ». La p ajustée est juste, son libellé non.
- **m12** — `tests/taux_franchissement_reperes.R:71-73`, en-tête : la règle R4 est présentée comme appliquée par « le moteur ACTUEL ». Elle en est retirée (#218, #230 ; `R/engine.R:7121`) et reproduite par le script, ce que ses sorties et ses commentaires de corps disent correctement.
- **m13** — renvois à une ligne qui a bougé : `tests/calibration_mc_mw_t8.R:2752` cite `mesure_calendaire_t8.R`, l. 304 (aujourd'hui l. 312) ; `tests/mesure_b_dossier_t8.R:134` cite `test_merz_wuthrich.R`, l. 1163 (aujourd'hui l. 1166). Le renvoi périmé au `.tex` de m4 figure aussi en commentaire dans `constats_puissance_t8.R:2063`.
- **m14** — `tests/simulation_jm1_trapeze_t8.R:1457` : le commentaire nomme `.mw_simulation_triangle_etat()`, qui n'existe pas (la fonction est `.mw_simuler_triangle_etat()`). Pour mémoire seulement : le fichier est figé par son md5, ne pas le corriger.

## 4. Questions pour `actuary`

Aucune.

## 5. Précisions au rapport 7

- `puissance_mw_t8.R --essai` a atteint ma limite de 300 s (code 124) ; ce n'est pas un constat.
- L'essai `constats_puissance_t8.R --partie tout` n'exécutait pas C7, qui se lance seule ; elle l'est ici.
- `grille_regime_t8.R`, déclaré non exécuté, l'est désormais (§ 1.2).

**Conclusion du lot 7, rapports 7 et 7b réunis : conforme avec réserves** — un constat majeur (N7-1, importance normale) et quatorze mineurs (m1 à m14).
