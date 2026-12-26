*Rédigé par l'agent `audit` (IA, Opus, effort `xhigh`), seconde revue de version 4.0.0, étape 7, consultation 9 « interfaces entre modules, batteries complètes, scénarios de bout en bout, reproductibilité au bit », le 26/12/2026. Tête auditée : `bc2c0a61`.*

# Audit de version, lot 9 : interfaces, batteries, scénarios, reproductibilité

| N° | Nature, gravité | Importance | Titre | Critère (ADR 0018) |
|---|---|---|---|---|
| N9-1 | défaut, majeur | normale | L'empreinte md5 du résultat, dite stable sur une même machine, change entre deux rapports du même calcul | E5, E6 |
| N9-2 | défaut, majeur | normale | Une série de classe `ts` est refusée, ou calculée sans deux lignes de H1, selon ce que la session a calculé avant | E2, E6 |
| N9-3 | défaut, majeur (tests seulement) | normale | Quatre arguments de `run_engine()` peuvent cesser d'être transmis sans qu'aucune batterie échoue | aucun (gravité seule) |

**Conclusion : conforme avec réserves.** Toutes les batteries sont vertes, et les sept références sont reproduites au bit près.

## 1. Couverture

### 1.1 Lu en entier

`R/charger_moteur.R` ; `tests/unitaires/outils_unitaires.R` ; `tests/outils_tests.R` (980 lignes) ; `tests/test_unitaires.R` ; `tests/test_reproductibilite.R` ; `tests/balayage_echelles.R` ; `tests/doc_remplissage.tex` ; `tests/marques_remplissage.tex` ; `DESCRIPTION` ; `README.md` (lignes tronquées à 900 caractères) ; `.gitattributes` ; `.gitignore`.

### 1.2 Lu en partie, aux interfaces

- `R/engine.R` : 2100-2420, 3905-4012, 4340-4445, 5385-5960, 6028-6412, 12517-12598, 12635-12700, 15720-15805, 18104-18740, 19160-20177.
- `R/display_helpers.R` : 20-60, 150-300, 3440-3540, 3560-4028.
- `app.R` : 1150-2571.
- `.github/workflows/ci.yml` : filtre des chemins et enchaînement des jobs.

### 1.3 Tests qu'aucun lot ne nomme

Aucun : les 73 fichiers `test_*.R` sont rattachés au brief ou à son complément. Aucune décision n'est attribuée à ce lot.

### 1.4 Batteries, sur des clones de `bc2c0a61` hors du dépôt

R 4.3.3, Ubuntu 24.04, BLAS et LAPACK de référence 3.12.

| Commande | Code | Bilan |
|---|---|---|
| `tests/concordance_doc_moteur.R --strict` | 0 | 0 écart ; 34 formulations vérifiées, 16 exemptées, 0 non classée |
| `tests/test_reproductibilite.R` | 0 | 7 cas conformes, 0 feuille non strictement identique sur 335 714, écart maximal 0 |
| `tests/test_unitaires.R --parallele=3`, `C.UTF-8` | 0 | 73 fichiers, 5 258 assertions, 0 échec, 0 échec attendu, 0 succès inattendu |
| `tests/test_unitaires.R`, séquentiel, outils instrumentés (§ 1.6) | 0 | 5 258 assertions, même compte par fichier |
| `tests/test_unitaires.R --parallele=3`, `fr_FR.UTF-8`, `LANGUAGE=fr` | 0 | 5 258 assertions, même compte par fichier |

Contrôles non exécutés :

- `test_controle_doc_nd.R` : garde `kpsewhich` et passe de mesure réelle du remplissage. Raison : ni `kpsewhich` ni `pdflatex` dans le conteneur.
- `test_juger_batterie_windows.R` : accord de l'extrait de JS3 avec les références, « sans objet » pour les sept cas. Raison : références régénérées depuis JS3.
- `shiny`, `plotly`, `zip`, `openxlsx`, `boot`, `Rmpfr` et `git` étaient présents : aucun bloc sauté faute de paquet.

La table des durées n'est pas jugée : machine partagée.

### 1.5 Contrats entre modules

| Contrat | Mesure | Résultat |
|---|---|---|
| Appels des fonctions du moteur contre leur signature | 6 181 appels dans 129 fichiers (moteur, application, affichage, tests) | aucun argument inconnu |
| Noms du moteur | 489 liaisons (`codetools`) | aucun nom non résolu, aucune définition en double |
| Champs lus par l'affichage et l'application | tous les accès `$`, contre 7 objets | aucun champ absent du moteur ; `influence_motif` et `erreur_r` sont conditionnels |
| Objet, table, affichage | champs, hiérarchie des p, verdict recalculé, p dans [0, 1], p Monte-Carlo égales à celles du bootstrap, familles déclarées dans `GROUPES`, clés uniques, σ_USP recomposé, traces, rapport figé | tenu dans tous les scénarios aboutis |
| Application contre appel direct (`testServer`) | primes, réserve 1 en XIV-1, réserve 2 en trapèze à une date de 2027 | mêmes valeurs et mêmes verdicts ; seuls des types entier ou double diffèrent (N9-1) |
| Fichiers d'échange | CSV et xlsx, `OutDec` « . » et « , », locales C.UTF-8 et française | relus au bit près, résultat identique |
| Rejeu d'un calcul depuis son propre objet | 11 configurations | identique, sauf deux traces attendues (années écartées, cellules sous la diagonale) |
| Cas négatifs de la comparaison aux références | 11 perturbations d'un objet, un moteur muté, une référence modifiée de 3e-6 | toutes détectées, code 1 ; 5e-7 admis, comme prévu |

### 1.6 Scénarios de bout en bout

- **Lognormale**, 47 jeux : T = 4 à 40, δ̂ aux deux bords, intérieur et au ras d'un bord, volumes et pertes constants, ex aequo, proportionnalité exacte ou presque, échelles 1e-40 et 1e40, `NA`, 0, négatif, infini.
- **Merz-Wüthrich**, 30 triangles : carrés, trapèzes, colonnes dégénérées, année dominante, cellule aberrante, cumul décroissant.
- **Arguments**, 48 appels : dates, déclarations, saisies libres, α, B, graines extrêmes, marges.
- Résultat : aucune p hors de [0, 1], aucun `NaN` restitué, aucun graphique en échec sur ces entrées, refus toujours motivés.
- **Isolement** : objet identique au bit près sous 34 masques globaux, caches chauds, autre processus, processus fils, double chargement, `source()` direct, JIT, `OutDec`, `digits`, `warn = 2`, locales C, C.UTF-8, POSIX, française et turque. Seul `scipen` négatif change des textes : c'est N1-2.
- **Assertions vides** : les outils de test ont été instrumentés, dans un clone, pour relever tout `identical()`, `all()`, `any()` ou `proche()` vrai par vacuité. Un seul cas fautif (m-1).

### 1.7 Non couvert

- Windows, R 4.3.1, une autre bibliothèque BLAS, le navigateur, la compilation LaTeX.
- À l'heure du rapport, aucun rapport du lot 8 n'est au dossier. Les rapports présents ne citent pas `calculer_durees_unitaires.R`, `comparer_references.R`, `controle_doc_nd.R`, `generer_references.R`, `juger_batterie_windows.R` ni les trois `tableau_*.R` : à vérifier par la session.

## 2. Constats de version

### N9-1 — L'empreinte md5 du résultat change entre deux rapports du même calcul

- **Nature** : défaut, **majeur**. **Importance** : normale. Critères : E5, E6.
- **Emplacement** : `engine_empreinte()`, `R/engine.R:12585` (`saveRDS(r, f, version = 3)`) ; origine de l'objet concerné : `R/engine.R:13657` (`sort(qq$x)`).
- **Constat** : le rapport figé porte une « Empreinte md5 » du résultat, dite « stable sur une même machine » dans le rapport (`R/display_helpers.R:3743`), le moteur (l. 12538 et 12594), le `.tex` (l. 557 et 22925), `CONTEXT.md` (l. 380) et l'ADR 0009 (l. 28). C'est faux dans deux cas courants :
  1. **δ̂ intérieur** : tracer le QQ-plot suffit à changer l'empreinte, sans changer l'objet. R garde un vecteur trié sous une forme interne que le tracé défait, et la sérialisation version 3 écrit cette forme.
  2. **Application contre script** : l'application transmet le segment, B et la graine en entiers ; l'exemple du `README.md` les écrit en doubles. Les valeurs sont égales, l'empreinte diffère toujours.
- **Preuve** (`n9_1.R`, jeu `donnees_ln_interieur.csv`, B = 999, graine par défaut) :

```
rapport 1 (PNG)    : c7a97d34b1736604d29a8ab6c66ae984
rapport 2 (PNG)    : 77fc696b7750115c90c56125956eef1b
nouveau calcul     : c7a97d34b1736604d29a8ab6c66ae984
identical(objet des rapports, nouveau calcul) : TRUE
```

  Types (`types.R`, δ̂ au bord, B = 99) : segment, B et graine en doubles, `51063c0e` ; en entiers, `c24a33e6` ; données et σ_USP identiques. La locale change aussi l'empreinte (`51063c0e` sous C.UTF-8, `f3d9c30b` sous C) : le commentaire du moteur le dit, le rapport non.
- **Ce que cela change** : un tiers qui refait le calcul sur la même machine trouve une autre empreinte et conclut à tort à un écart. Aucun nombre ni verdict n'est en cause ; l'empreinte des **données** est stable partout.
- **Fait nouveau** pour l'audit du lot 4, qui rapporte l'empreinte « identique » après impression : c'est vrai à δ̂ au bord et en réserve n° 2, faux à δ̂ intérieur.
- **Pourquoi les tests ne le voient pas** : `test_rapport_html.R:107-122` ne compare des empreintes que sur un jeu à δ̂ au bord, sans tracé entre les deux.
- **Solutions** :
  1. Rendre l'empreinte canonique dans `engine_empreinte()` : sérialisation version 2, qui n'écrit ni la forme interne ni l'encodage, et entiers convertis en doubles. Les références ne bougent pas. Ajouter deux cas de test : après `plot_qqnorm()` à δ̂ intérieur, et arguments entiers contre doubles.
  2. Convertir plutôt les arguments à l'entrée de `run_engine()`, avec la version 2. Essayé hors du dépôt (`essai.R`) : une seule empreinte dans tous les cas, sous les deux locales, et N9-2 est réglé aussi. Contrepartie : `premium_interieur` change de type (entier vers double) sur ses volumes, à valeurs égales ; il faut un patch de la référence.
  3. Garder le calcul et retirer « stable sur une même machine » des textes cités.
- **Avis** : solution 1. Les empreintes de résultat des rapports déjà produits ne seront plus comparables : à dire dans l'ADR 0009. La conversion des entiers de la solution 1 n'a pas été essayée ; la version 2 l'a été, sur trois jeux.

### N9-2 — Une série `ts` donne trois issues différentes selon l'historique de la session

- **Nature** : défaut, **majeur** par l'effet sur un verdict ; l'entrée est rare. **Importance** : normale. Critères : E2, E6.
- **Emplacement** : `engine_valider_donnees()`, `R/engine.R:12644` (contrôle par `is.numeric()` seul) ; `.usp_lm_pondere()`, `R/engine.R:4378` ; cache de `usp_puissance_enveloppe_h2()`, `R/engine.R:3980`.
- **Constat** : `ts` est la classe naturelle de R pour une série annuelle, et `run_engine()` l'accepte. Le premier calcul est refusé par un « défaut de calcul intercepté ». Si les mêmes valeurs ont déjà été calculées en vecteurs ordinaires, une valeur en cache évite l'erreur, et le même appel aboutit avec deux lignes de H1 perdues et un motif faux.
- **Preuve** (`n9_2.R`, `donnees_ln.csv`, même session) :

```
1. série ts, session neuve      : REFUS, défaut de calcul dans .usp_puissance_enveloppe_h2_calcul()
2. mêmes valeurs, vecteurs      : ok ; « Nullite de la constante » : test, OK, p = 0,9
3. même appel que 1             : ok ; « Nullite de la constante » : non applicable,
                                  « x ecarte par lm() pour colinearite » ; absente de la p de famille H1
```

  σ_USP est le même dans les cas 2 et 3 (0,1114524).
- **Ce que cela change** : l'appel direct seul est concerné ; l'application transmet des nombres simples. Le cas 3 contredit la règle « mêmes données, mêmes paramètres, même graine, même objet ».
- **Fait nouveau** pour le m-1 du lot 1, qui conclut « aucun nombre faux rendu » : c'est vrai en session neuve seulement. Une matrice à une colonne est refusée comme défaut de calcul quand T n'est pas fourni, et acceptée, avec le bon résultat, à T = 5.
- **Solutions** :
  1. Retirer classe et attributs de `xt` et `yt` à l'entrée (`as.vector()` ou `as.double()`). Essayé : `ts` et matrice 8 × 1 rendent le résultat des vecteurs.
  2. Refuser avec un motif toute série portant une classe ou une dimension, comme pour B, α et la graine.
- **Avis** : solution 1, avec un cas de test par forme.

### N9-3 — Quatre arguments peuvent cesser d'être transmis sans qu'aucune batterie échoue

- **Nature** : défaut des tests, **majeur** par ce qu'il laisserait passer. Le moteur livré est juste : aucun résultat n'est faux aujourd'hui. **Importance** : normale. Critère : aucun, gravité seule ; un classement en mineur se défend.
- **Emplacement** : `run_engine()`, `R/engine.R:19334`, 19403, 19407 et 19487 ; `tests/unitaires/`.
- **Constat** : sept mutants de transmission ont été essayés. Trois sont détectés. Les quatre autres passent les 5 258 assertions et les sept références, qui emploient toutes la graine par défaut, la marge de 10 % et le barème long.

| Mutant survivant | Effet mesuré |
|---|---|
| `plus_recent_en_dernier = FALSE` ne renverse que `xt` | σ_USP : 0,1506 au lieu de 0,1115 |
| `theta_equiv` ignoré, 0,10 toujours employé | à 0,02, TOST « OK, p = 0,004 » au lieu d'un diagnostic sans verdict |
| Jackknife toujours au barème long | II-2 : écart maximal 0,171 au lieu de 0,128 |
| Graine du rapport de vraisemblance ignorée | graine 7 : p = 0,289 au lieu de 0,305 |

- **Preuve** : `mut_cinq.log`, batterie complète sur cinq mutants réunis : un seul échec, dans `test_p_famille.R`, dû au cinquième mutant (graine de Merz-Wüthrich ignorée), vérifié mutant par mutant. `mut_cinq_repro.log` : 7 cas conformes. Effets : `mutants.R`, `mutants2.R`.
- **Ce que cela change** : une régression sur l'un de ces points, dont un change σ_USP, serait livrée avec une CI verte. La marge est un champ de l'application.
- **Solutions** :
  1. Un fichier de test de transmission : pour chaque argument de `run_engine()`, une valeur non par défaut, comparée à l'appel direct de la fonction qui le reçoit. Coût : une dizaine d'appels à B = 99.
  2. Ajouter un cas de référence à arguments tous non par défaut (barème court, T tronqué, séries renversées, graine et marge propres). Demande une création en CI et un visa.
- **Avis** : solution 1.

## 3. Défauts mineurs

- **m-1.** `tests/unitaires/test_defauts_connus.R:699` : assertion qui ne peut pas échouer. `tb` vient de `lignes_df()` (l. 393), qui n'a pas de colonne `estimation` ; `all(NULL == c(0.123, 0.456))` vaut `TRUE`. Avec `c(9, 9)`, le fichier passe encore (127 sur 127). L'estimation du jackknife est contrôlée ailleurs (l. 568).
- **m-2.** `tests/unitaires/outils_unitaires.R:100` : `proche(NULL, NULL)` rend `TRUE`. Un nom de champ mal écrit des deux côtés passerait. L'instrumentation n'en relève aucun cas aujourd'hui. Correction : refuser la longueur nulle.
- **m-3.** `outils_unitaires.R:89-95` : `echec_attendu()` compte comme « attendu » une expression qui plante, et jette le message. Sans effet aujourd'hui, la batterie n'ayant aucun échec attendu.
- **m-4.** `outils_unitaires.R:153-156` : « copie de `.ABREV_FIN_PHRASE` » périmée ; l'affichage a ajouté « ex » (`R/display_helpers.R:542`), et aucun test ne compare les deux listes.
- **m-5.** En-têtes périmés : `tests/test_reproductibilite.R:4-7` cite cinq cas sur sept ; `outils_unitaires.R:4` dit la CI sans dépendance, alors qu'elle installe `shiny` et `plotly`.
- **m-6.** `usp_hessienne()`, `R/engine.R:2183` : sur des volumes d'amplitude 1e6 à δ̂ = 1, `run_engine()` émet 720 avertissements R « NaNs produced ». Le cas est prévu et le résultat juste (`NA` dans la hessienne) ; seuls les avertissements ne sont pas neutralisés.
- **m-7.** Triangle de classe `mts` : calcul identique, mais le graphique des réserves devient « Graphique indisponible : 'height' must be a vector or a matrix ».

## 4. Questions pour un autre relecteur

- Pour `actuary` : aucune.
- Pour la session : N9-3 et le m-3 du lot 1 (mutants d'« Amplitude du volume ») ont la même cause, des tests qui n'emploient que les valeurs par défaut. Les traiter ensemble.

## 5. Mesures

Scripts et journaux : `/tmp/claude-0/s/343136038069/scratchpad/etape7/9/mes/` et `/tmp/claude-0/s/343136038069/scratchpad/etape7/9/journaux/`. Aucune écriture dans le dépôt.
