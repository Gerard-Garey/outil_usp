*Rédigé par l'agent `audit` (IA), seconde revue de version 4.0.0, étape 7, consultation 1, le 26/12/2026. Préfixe des constats : N1-.*

# Audit de version, lot 1 : données réglementaires, validation, déclarations, trace, orchestrateur

Tête auditée : `bc2c0a61` (`R/`, `app.R`, `tests/` et `DESCRIPTION` identiques à la tête de la branche, `822d92d8`, vérifié). `R/engine.R` au md5 `028bd6e01248871ea0463f594504b4e1`. R 4.3.3, Linux, `LC_ALL=C.UTF-8`, moteur chargé par `R/charger_moteur.R`. Lecture seule : aucun fichier du dépôt écrit. Scripts et sorties : `/tmp/claude-0/s/343136038069/scratchpad/etape7/1/`.

**Résultat en une phrase.** Les neuf décisions du lot sont confirmées et le chemin que suit l'application est juste ; je rends deux constats de version (un lecteur CSV du moteur qui laisse passer une série fausse ; un résultat qui dépend de l'option de session `scipen`), dix défauts mineurs et une question pour `actuary`. **Conforme avec réserves.**

## 1. Couverture

### 1.1 Lu en entier, ligne à ligne

| Fichier | Lignes |
|---|---|
| `R/engine.R`, en-tête et § 0 | 1-1390 |
| `R/engine.R`, § 1 | 1391-2064 |
| `R/engine.R`, § 8 (et § 7quater, contigu) | 12517-12874 |
| `R/engine.R`, § 11 | 18103-20177 |
| `R/charger_moteur.R` | 1-64 |
| `tests/unitaires/test_chargement_moteur.R` | 1-142 |
| `tests/unitaires/test_date_reference.R` | 1-365 |
| `tests/unitaires/test_texte_2026_269.R` | 1-342 |
| `tests/unitaires/test_perequation.R` | 1-967 |
| `tests/unitaires/test_trace_metadata.R` | 1-141 |
| `tests/unitaires/test_sans_sigma_mw.R` | 1-215 |
| `tests/unitaires/test_anti_bruit.R` | 1-180 |
| `tests/unitaires/test_defauts_connus.R` | 1-1679 |

Le § 11 contient, entre les deux branches de l'orchestrateur, des fonctions de Merz-Wüthrich (`mw_influence()`, `mw_test_cellule_aberrante()`, `mw_contributions()`, `.mw_residus_par_groupe()`, `.mw_origine_intervalles()`, `mw_plots_data()`, l. 18690-19156) que le tableau des lots range implicitement au lot 5 : elles sont lues et mesurées ici.

### 1.2 Lu en partie

`R/engine.R` 13663-13720 (en-tête du § 10, pour D-180), 14360-14425 (détail de la règle du minimum, pour N1-2) ; `app.R` 312-345 et 2000-2030 ; `tests/unitaires/test_calibration.R` 1-130 et 340-480 ; `test_controles_entree.R` 4415-4470 ; `test_controles_entree_partie_2.R` 140-185 ; `outils_unitaires.R` 1-200 ; `.tex` 860-880, 4820-4860, 5300-5345, 6110-6175 ; ADR 0016 (début), 0024 (critères et état) ; `README.md`, « Usage sans Shiny » ; `docs/exigences.md` § 4.

### 1.3 Non lu, à dire

- Les annexes et le JOUE ne sont relus que sur les valeurs (ci-dessous) ; le fond de la lecture réglementaire est celui de `regulatory` (étape 4). Le règlement d'exécution (UE) 2015/2013 n'est pas au dépôt : ses deux valeurs (2,7 % et 5 %) ne sont pas revérifiées ici.
- Les batteries complètes ne sont pas lancées (consultation 9). Seuls les huit fichiers de test du lot l'ont été (§ 5).
- Locale : le conteneur n'a que `C`, `C.utf8` et `POSIX` ; rien n'est mesuré sous une locale française ni sous Windows.
- `tests/unitaires/test_calibration.R` et `test_controles_entree*.R` portent des contrôles du § 0, du § 1 et du § 8 ; ils sont rattachés aux lots 4 et 7 et ne sont lus ici qu'en partie.

### 1.4 Un verdict par décision

| D-n | Verdict | Justification |
|---|---|---|
| D-147 | confirmée | Exécuté : 21 formes refusées sans conversion ; en plus des tests, symbole, fonction, environnement, complexe, `raw`, `NaN`, `Inf` : refus de forme, jamais d'erreur R. Seul lecteur : `.engine_etat_perequation()` (`R/engine.R:871`) ; `app.R:2005` lit par `identical()`. |
| D-148 | confirmée | Treize éléments. Exécuté : sans date, « entierement » donne `ok = FALSE`, un avertissement et `sigma_acte` 0,027 ; l'avertissement n'entre dans aucun résultat `ok = FALSE` (`.engine_joindre_avertissements()`, appelée à l'assemblage seulement, l. 18631 et 19529). Table réellement lue : une seconde ligne ajoutée en mémoire (XIV-2, 0,07) est suivie sans autre changement. |
| D-149 | confirmée | La trace recalcule `sigma_acte` et compare le sigma retenu ; aucun champ ajouté. |
| D-167 | confirmée | Exécuté : chacun des champs de `metadata` retiré un à un sur trois objets (sans saisie, avec saisie, sans segment) ; les huit champs de la règle donnent « absent », avec la conduite. Les champs que la règle ne couvre pas : voir m-6. |
| D-168 | confirmée | Deux causes, deux messages, un seul lieu (l. 19664-19674). Réserve sans effet sur un objet rendu par le moteur : m-6. |
| D-169 | confirmée | Exécuté : `n_fournies` remplacé par `n_fournies_brut` : « absent », là où `$` aurait lu 8. |
| D-180 | confirmée | Les 14 numéros de ligne cités aux l. 102-104 et 149-151 portent bien la valeur ou le marqueur annoncé dans la consolidation du 14.11.2024 ; les 32 écarts types et les 17 facteurs de crédibilité sont égaux dans les **deux** consolidations (extraits par programme). |
| D-186 | confirmée | Les onze motifs détectent leur cas négatif et aucun n'est présent dans `R/` ni `app.R`. Portée plus étroite que le titre du test : m-4. |
| D-187 | confirmée | Contrôle utile, cas négatifs exécutés. D'autres formes que l'alias lui échappent : m-5. |

## 2. Constats de version

### N1-1 — `usp_lire_vecteur()` coupe une valeur en deux années sans le dire

- **Nature** : défaut, **majeur**. **Importance** : normale (la fonction n'est appelée ni par l'application, ni par le README, ni par un script de mesure).
- **Objet** : `R/engine.R:1457-1459` (`usp_lire_vecteur()`), donc `usp_charger()` (l. 1933).
- **Constat** : la fonction promet de refuser tout tableau de plusieurs lignes et colonnes « sans l'aplatir » (commentaire l. 1419-1426 ; `.tex` 6157 ; index 871-879). Or `read.csv()` fixe le nombre de colonnes sur les **cinq premières lignes** ; à partir de la sixième, une ligne qui a plus de champs est repliée sur des lignes nouvelles. Une virgule décimale (`105,5` avec `sep = ","`) ou un séparateur de milliers donne deux valeurs, donc une année de plus. La même faute en troisième ligne est, elle, refusée.
- **Preuve** (`n_charger.R`, `m_lire.R`) : deux fichiers en colonne, en-tête compris, `104, 102, 109, 115, 118, 121,28, 132,40, 131,22` et `69, 77, 83, 95, 89, 70,22, 78,89, 117,37` :

```
usp_charger(fx, fy) : $x 104 102 109 115 118 121 28 132 40 131 22 ; T = 11
run_engine() : ok = TRUE  T = 11  c = 0.81  sigma_USP = 0.2288612
               seul avertissement : credibilite partielle (aucune alerte de ratio ni d'amplitude)
valeurs voulues : T = 8  sigma_USP = 0.1110552
```

- **Effet** : pour un relecteur indépendant qui charge deux séries par cette fonction, documentée au `.tex`, un σ_USP double du vrai, `ok = TRUE`, sans signal. L'application n'est pas touchée : elle refuse ces lignes avant lecture par `count.fields()` (`app.R:346`, #518), comme l'exemple du README.
- **Solutions** :
  1. Donner à `read.csv()` le nombre de colonnes de tout le fichier (`col.names` de longueur `max(count.fields(...))`), avec un test aux lignes 6 et suivantes. Essayé en mémoire (`m2.R`) : les six cas fautifs passent au refus « Format non reconnu », la série correcte est lue comme avant. Aucune référence touchée.
  2. Retirer `usp_lire_vecteur()`, `usp_charger()` et `.ligne_annees()`, qu'aucun code livré n'appelle, avec leurs tests et leurs passages du `.tex`.
  3. Écrire la limite au `.tex` et dans le commentaire, sans corriger.
- **Avis** : solution 1, un argument et un test ; la solution 2 est défendable, mais demande plus de retouches du document.

### N1-2 — Le résultat dépend de l'option de session `scipen`

- **Nature** : défaut, **majeur** au titre de la reproductibilité (aucun nombre ni verdict en cause ; un classement en mineur se défend). **Importance** : normale.
- **Objet** : `.engine_point_decimal()` (`R/engine.R:670-677`) et les appels de `format()` sans largeur fixe : l. 14419-14421, 17750-17802, 18066 (détails de `mw_tests()`), 14814-15020 (motifs de refus et avertissements), 19987 (`engine_derogations()`).
- **Constat** : le moteur neutralise à la racine l'option `OutDec` (#439), pas `scipen` ni `digits`. `options(scipen = 999)`, fréquente dans un `.Rprofile`, change des textes de `res$tests`, donc l'objet et l'empreinte « resultat » du rapport figé. `README.md:207` et ADR 0006 disent l'objet identique au bit près à données, paramètres et graine égaux sur une même machine. Le même défaut a été corrigé point par point deux fois (#537, puis C4 de `audit-670-leger.md`).
- **Preuve** (`p_scipen.R`) : triangle 8 × 8 en M€ dont le développement se stabilise, `reserve2`, B = 99 :

```
identical(res) : FALSE ; valeurs numeriques identiques : TRUE
scipen 0   : ... min(sigma2_(J-2) = 2.02628e-05, sigma2_(J-3) = 3.96955e-06, ...
scipen 999 : ... min(sigma2_(J-2) = 0.0000202628, sigma2_(J-3) = 0.00000396955, ...
empreintes resultat : 5387303b... et 37208a34...
```

  Sous `scipen = -10`, `engine_derogations()` écrit `6.4e-02` pour 0,064 (`o_options.R`). Sous `scipen = 100, digits = 3`, sous `warn = 2` et sous `OutDec = ","`, les trois objets d'essai (δ̂ intérieur tronqué à T = 5, péréquation au 30.1.2027, trapèze) restent identiques.
- **Effet** : deux exécutions égales par les nombres portent des empreintes différentes selon le profil R de l'utilisateur ; un tiers qui recalcule croit à un écart.
- **Solutions** :
  1. Poser aussi `scipen = 0` et `digits = 7` dans `.engine_point_decimal()` ; ses dix-huit points d'entrée et sa restauration servent déjà. Essayé en mémoire (`p2.R`) : objet identique et même empreinte sous `scipen = 999`. Références inchangées, ces valeurs étant celles par défaut. Étendre `test_outdec.R` à ces options.
  2. Remplacer les `format()` concernés par `sprintf()`, appel par appel.
  3. Maintenir, et dire au README et au `.tex` que l'égalité suppose les options d'affichage par défaut.
- **Avis** : solution 1.

## 3. Défauts mineurs

- **m-1.** `R/engine.R:12644-12658` : `xt` et `yt` ne sont contrôlés que par `is.numeric()`. Une matrice à une colonne ou un tableau à une dimension finit en « Defaut de calcul intercepte dans la fonction .usp_mco_qr() » au lieu d'être lu ou refusé ; deux séries `ts` décalées d'un an de même, après 105 s ; un vecteur complexe ou une liste imbriquée lève une erreur R, alors que le contrat est `ok = FALSE` sans erreur. Aucun nombre faux rendu (`c_entrees.R`, `e_ts.R`, `j_valid.R`).
- **m-2.** `R/engine.R:2048-2049` : la ligne « Amplitude du volume » imprime `max(x)/min(x) = 10.00` avec le verdict OK pour 9,9996, sans dire le seuil. C'est le défaut corrigé par #186 pour le ratio. Le seuil 10 est écrit en dur à deux endroits (l. 2048 et 12733), sans constante, à la différence de `RATIO_PLAUSIBLE_*`.
- **m-3.** Aucun test ne vérifie qu'« Amplitude du volume » et « Absence de doublons parfaits » sortent ECHEC. Deux mutants (`amp < 1e9`, `dup >= 0`) passent `test_controles_entree.R` (535 sur 535), `test_controles_entree_partie_2.R` (117 sur 117) et `test_calibration.R` (120 sur 120) ; aucun autre fichier de test n'appelle cette fonction pour un verdict.
- **m-4.** `tests/unitaires/test_perequation.R:841-846` : `texte670()` ne décode pas les échappements `\uXXXX`. « l'\u00e9cart-type de l'article 149 » ou « frais m\u00e9dicaux du segment » passe inaperçu. Or 364 accents s'écrivent ainsi (334 dans `R/display_helpers.R`, 20 dans `R/engine.R`, 10 dans `app.R`), dont la seule mention accentuée de la péréquation à l'écran (`app.R:2016`). Après décodage, aucune formulation proscrite n'est présente aujourd'hui (`d_proscrites.R`, `d2.R`).
- **m-5.** `tests/unitaires/test_perequation.R:888-889` : les « limites » annoncées ne citent que l'alias. Échappent aussi `%in%`, une comparaison affectée puis testée, `stopifnot()`, `nzchar()`, `getElement()` et l'indexation. Aucune de ces formes dans le code.
- **m-6.** `R/engine.R:19717-19720` : `m$sigma_standard` est lu par `$`. Sur un objet à sigma saisi dont ce champ a été retiré, `$` rend `sigma_standard_saisi` : l'objet est accepté et la table affiche un sigma standard retenu de 1,00. Un objet sans `metadata$methode` est lu comme un calcul de primes (`match.arg(NULL)`). Objets altérés seulement ; `[[` et `.engine_champ_trace()` suffisent.
- **m-7.** Code non lu : `alpha` de `usp_controle_donnees()` (l. 1995), transmis par `run_engine()` ; `Sj1` de `mw_influence()` (l. 18758). Hors lot : `verbose` d'`usp_ajuster()`, `T` d'`engine_contours_cook()`, `I` de `mw_extrapolation_sigma2()`, `n` de `test_breusch_pagan_original()` et de `.xlsx_cellules()`.
- **m-8.** Textes d'en-tête périmés : `test_defauts_connus.R:2-7` (« DEFAUTS OUVERTS », chaque défaut documenté par un échec attendu : la batterie n'en compte plus aucun) ; `test_sans_sigma_mw.R:26-27` (contrôle qui « echoue tant que » la référence n'est pas régénérée : elle l'est).
- **m-9.** `test_anti_bruit.R` ne couvre ni δ̂ intérieur ni le trapèze, et ne le dit pas. Mesuré (`h_bruit.R`) : aucune chaîne ne change dans ces deux cas (8 et 4 motifs) ; à δ̂ intérieur, des nombres dépassent le seuil de 1e-6 (2,1e-6 au plus, `bootstrap$stats_boot` et `plots_data$influence$ecart_sigma`), ce qu'annonce l'ADR 0006 pour Windows.
- **m-10.** Un nombre rond est cité en notation scientifique dans un motif : « Profondeur T = 1e+05 superieure » (l. 12815). Réglé avec N1-2 si `sprintf("%.0f")` est retenu à cet endroit.

## 4. Questions pour un autre relecteur

- **`actuary`** : `R/engine.R:2049` écrit « une amplitude elevee signale une rupture de perimetre » ; l'avertissement de la validation (l. 12734) et le `.tex` (l. 5325) disent « possible ». Le premier est-il trop affirmatif ?
- Réponse à la question 4 d'`architect-2` : `calibration_regime_p_exactes_t8.R` n'appelle, parmi les fonctions touchées par #670 et #671, que `run_engine()` sur II-1 sans déclaration (l. 516) ; `niveau_bandes_regime_t8.R` n'en appelle aucune. Leurs relevés ne sont pas concernés.
- Question de `regulatory-4` de la première revue (renvois à #463 aux l. 80 et 191) : réglée, plus aucune occurrence.

## 5. Vérifications exécutées

| Objet | Résultat |
|---|---|
| Annexes II et XIV, section G : tables du moteur contre les deux consolidations ; facteur NP contre le JO du 18.2.2026, p. 25 (extraction de texte, prose) | 24 + 8 écarts types et 17 facteurs c identiques ; 80 % pour II-1, II-4, II-5, 100 % ailleurs |
| Textes applicables : toutes les dates du 1.1.2019 au 31.12.2028 | refus jusqu'au 31.12.2019, `2019/981` du 1.1.2020 au 29.1.2027, `2026/269` ensuite ; inchangé sous trois fuseaux |
| Formes de date et de déclaration : 22 dates, 7 objets exotiques × 3 déclarations | aucune erreur R, aucun faux accord (saut de ligne final, chiffres arabes, octet non UTF-8 refusés) |
| σ_USP recalculé par une transcription indépendante de l'annexe XVII (grille, sans gradient) : 12 jeux, T = 5 à 16, δ̂ aux deux bords et intérieur, primes et réserve n° 1, brutes et nettes, 8 segments | écart relatif de 2,6e-8 au plus (résolution de la grille) ; p-values toutes dans [0, 1] |
| `engine_b_minimal()` : 45 201 valeurs d'α ; `engine_motif_b_alpha()` : 3 000 couples | minimal et suffisant partout ; motif si et seulement si la règle du verdict n'est pas atteignable |
| Arguments d'usage : 40 cas | erreurs qui nomment l'argument ; bornes de B, α, graine justes |
| Série retenue et validation : 44 cas | refus motivés ; erreurs R sur deux types seulement (m-1) |
| Volumes constants, pertes constantes, les deux | 14 lignes non applicables, exactement celles que cite l'avertissement ; 6 lignes ; refus |
| Fonctions de Merz-Wüthrich du § 11, trois triangles, contre `hatvalues()`, `dfbetas()`, `rstudent()`, `confint()` | écart maximal 5,4e-14 ; parts de réserve et de variance de somme 1 |
| Noms non résolus dans les 489 liaisons du moteur (`codetools`) | aucun |
| Chargement sous `LC_ALL=C`, `C.UTF-8` et `options(encoding = "latin1")` | 489 liaisons, sans erreur |
| Les huit fichiers de test du lot, sur une copie de `bc2c0a61` | 271 assertions sur 271 : 9, 18, 31, 17, 52, 12, 127 et 5 ; aucun échec attendu ni succès inattendu |

## 6. Retour

- Constats de version : 2 défauts majeurs, aucun bloquant, importance normale. Critère de tri de l'ADR 0018 : N1-1, effet sur σ_USP et affirmation fausse du document sur le code ; N1-2, reproductibilité.
- Défauts mineurs : 10. Aucun ne change un résultat rendu par l'application.
- Aucune relance nécessaire sur ce lot. Restent hors de portée du conteneur : Windows, locale française, texte du règlement d'exécution (UE) 2015/2013.
