*Rédigé par l'agent `architect-approfondi` (IA), revue de version 4.0.0, étape 4, consultation « architecture du moteur et contrats », le 23/12/2026.*

# Relecture de fond — architecture du moteur et contrats partagés

Tête relue : `749cb1e` (branche `claude/revue-version-4.0.0`, code et `.tex` identiques à `main` `3772147`). Modèle annoncé par l'environnement : Fable 5.2 ; effort *non vérifié*. Rien n'a été écrit dans le dépôt (`git status` propre en fin de consultation) ; les scripts de mesure sont sous `/tmp/claude-0/s/684373063455/scratchpad/ga/`.

**Résumé.** Les invariants d'architecture tiennent à la tête. La Partie I du document et l'annexe des flux décrivent le code tel qu'il est (concordance stricte à 0 écart, contrats mesurés). Les six contrats partagés changés pendant la version l'ont été de façon cohérente entre le moteur, les tests, les références et le document. Aucun défaut bloquant ni majeur n'est relevé. Trois décisions sont à reconfirmer, toutes d'importance normale ; neuf défauts mineurs sont listés.

## 1. Couverture

### 1.1 Ce qui a été lu

**En entier**

- le brief commun de l'étape 4 ; `docs/agents/revue-de-version.md` ; `docs/revue-de-version.md`, rubrique 1 et les lignes des 24 décisions du lot (plus D-247, liée à D-164) ;
- `docs/latex/doc_tests_usp.tex`, **l. 467 à 3954** (Partie I : principe de séparation, chaîne de calcul, inventaire des fonctions, périmètres couverts, reproductibilité et graines, index des fonctions) et **l. 23088 à 23722** (annexe des flux, jusqu'à `\end{document}`), par tranches consécutives, sans échantillonnage ;
- `CLAUDE.md`, « Architecture (contrainte impérative) » ; `.claude/rules/moteur.md` ; `docs/exigences.md`, § 4 (l. 82-113) et § 5.1-5.2 (l. 115-129) ;
- ADR 0022 ; ADR 0014, annotations du 11/10 et du 28/11/2026 (l. 78-135) ;
- `docs/revues/20261128-s10-bartels-enveloppes/architect-fable-forme-386.md`.

**En partie**

- ADR 0016 : l. 1-110 (contexte, points 1 à 9, début du point 10) ; ADR 0011 : corps de la décision (l. 28-50, points 1 à 10), amendement du 24/09 (l. 76-150 : M30, M31, reprise après refus, M33), annotations des 25, 26 et 29/09 (l. 206-233) ; ADR 0003, 0004 et 0020 : plan et passages trouvés par recherche (décomptes du catalogue, sources d'aléa, témoin `openxlsx`) ;
- `docs/revues/20261129-a5-cloture/` : `synthese.md` (l. 1-30), `revue-finale-a5.md` (plan, § 1 et § 2 par recherche) ; `docs/revues/20261128-s10-bartels-enveloppes/synthese.md` et `actuary-specification-etape-2.md` (par recherche) ;
- `R/engine.R` aux emplacements cités par les décisions : l. 200-250, 786-800, 876-905, 1050-1175, 4796-4830, 6096-6112, 6140-6240, 13015-13045, 13215-13275, 13486-13500, 19060-19100, 19405-19505 ; `R/charger_moteur.R` (par recherche) ;
- `app.R` : l. 100-186, 960-975, 1296-1316, 1830-1868 ;
- tests : `tests/test_unitaires.R` (l. 40-90, 190-215) ; `tests/unitaires/test_merz_wuthrich_trapeze.R` (l. 455-482, 980-1000) ; `tests/mesure_independance_tj_t8.R` (l. 70-140) ; `tests/calculer_durees_unitaires.R` (l. 1-66) ; `tests/outils_mesure_dw.R` (l. 1-40) ; `tests/unitaires/outils_p_mc_regime.R` (l. 120-165) ; `tests/puissance_t8.R` (l. 1262-1300, 1424-1432, 1935-1962) ; `tests/puissance_mw_t8.R` (l. 1262-1282, 2758-2770, 3000-3030) ; `tests/controle_doc_nd.R` (l. 168-180, 340-368, 1176-1190) ; `tests/unitaires/test_outillage_mesure.R` (l. 747-753, 799-803) ; `tests/unitaires/test_perequation.R` (par recherche) ;
- `.github/workflows/ci.yml` : plan des jobs, l. 386-408 et 486-560 (job témoin, agrégat) ;
- export : `pr-632.md` (l. 105-108, 186-189 et recherche), `pr-623.md`, `pr-626.md`, `pr-629.md`, `pr-638.md` (recherche de la règle M30 seulement) ;
- `docs/feuille-de-route.md` : fiche « Branche S10 » (l. 5028-5110, par recherche), l. 177, 465, 4956, 9888 ;
- messages des commits `1c07f68`, `4d7e0b2`, `684759b`, `a99d9ba`, `036b6cc`, `473e08e`.

**Non lu**

- `tests/patcher_reference.R` (D-247 est hors du lot ; les deux patchs sont lus dans les messages de commit et dans `revue-finale-a5.md`, § 1) ;
- ADR 0016, l. 110-193 ; ADR 0011, l. 1-27, 51-75 et 150-205 (amendement M34) ; ADR 0001 ;
- `pr-626.md`, `pr-629.md`, `pr-638.md` en entier ; `R/display_helpers.R` hors recherches ; `tests/controle_doc_nd.R` hors extraits.

### 1.2 Vérifications exécutées

| Vérification | Commande ou procédé | Résultat |
|---|---|---|
| Concordance document ↔ moteur | `LC_ALL=C.UTF-8 Rscript tests/concordance_doc_moteur.R --strict` | `BILAN : 0 ecart(s) (mode strict)`, code 0 |
| Aucune primitive Shiny dans le moteur | recherche de `input$`, `output$`, `reactive(`, `observe`, `render*(`, `shiny::`, `library(`, `require(` dans `R/engine.R`, lignes de code | une seule ligne : `requireNamespace("zip", quietly = TRUE)` (l. 9572), exception écrite dans `CLAUDE.md` |
| Espaces de noms qualifiés du moteur | décompte des `pkg::` hors commentaires | `stats` 141, `utils` 14, `base` 7, `tools` 1 (`tools::md5sum`, l. 12397), `zip` 1 |
| Aucun appel d'`openxlsx` dans `R/` ni `app.R` | recherche de `openxlsx` | 209 occurrences dans `R/engine.R` : 208 en commentaire, une dans le texte d'un message (l. 9576) ; aucun appel ; aucune occurrence dans `app.R`, `R/display_helpers.R`, `R/charger_moteur.R` |
| Aucun calcul dans l'affichage | recherche de `optim`, `lm`, `*.test`, `rnorm`, `quantile`, `sd`, `var`, `mean`, `cor`, lois `p*`/`q*`, `lowess`, `set.seed` dans `app.R` et `R/display_helpers.R` | une seule ligne : `graphics::text(mean(zone), …)` (`R/display_helpers.R:1567`), comme l'écrit le `.tex` (l. 510-511) ; restent `graphics::hist(…, plot = FALSE)` (l. 1858-1864) et `table()` des verdicts, de mise en page (voir § 4) |
| Chargement par le chargeur seul | recherche de `source(` et `charger_moteur(` | `app.R:26-27` et `tests/outils_tests.R:55-56` chargent par `charger_moteur()` ; neuf `sys.source(… engine.R, …)` dans `tests/` (huit dans des scripts de mesure, un dans `tests/unitaires/test_concordance_doc_moteur.R:344`), tous des lectures du code sans calcul (arguments et corps comparés à ceux du moteur chargé, graphe d'appels ; exemple : `tests/puissance_mw_t8.R:1276-1280`), admises par l'ADR 0016, point 7 |
| `run_engine()` appelé au clic seulement | recherche de `run_engine(` dans `app.R` | deux appels, l. 1869 et 1918, dans `observeEvent(input$go, …)` (l. 1837) |
| Six sources d'aléa | recherche de `set.seed`, `RNGkind`, `sample`, `sample.int`, `r*()` et d'`engine_sous_graine(` | `set.seed` et `RNGkind` dans `engine_sous_graine()` seule (l. 2851-2861) ; six appels d'`engine_sous_graine()` (l. 2888, 4092, 6029, 6134, 6373, 16840) |
| Contrats mesurés | `ga/mesure1.R` (moteur chargé par `charger_moteur()`, `premium`, segment 1, B = 99) | voir ci-dessous |
| Copies `fk_*` | `ga/mesure2.R` (`parse()` des quatre scripts, sans les exécuter) | quatre copies identiques (arguments et corps) |

Sortie de `ga/mesure1.R` (extraits) :

```
USP_CATALOGUE_MC: 32 dernier: Bartels
MW_CATALOGUE_MC: 13
extremes non NULL : USP 8 MW 6
formals run_engine: xt, yt, methode, segment, annexe, triangle, sigma_standard, T, B, alpha, theta_equiv, delta_equiv, seed, bareme, plus_recent_en_dernier, nature_donnees, date_reference, reassurance_np, cdd_qualifiante, activite_perequation
valider_declarations noms ( 11 ): ok, erreurs, date_reference, texte_applicable, reassurance_np, cdd_qualifiante, np_requise, cdd_requise, facteur_np, activite_perequation, perequation_requise
premium XIV requise pour segments: 1      (de même reserve1 et reserve2 ; aucun segment de l'annexe II)
ok: TRUE  sigma_usp: 0.1114524114
bootstrap noms ( 18 ): stats_obs, p_mc, …, z_boot, p_mc_regime, p_min_mc, stats_boot, z_boot_regime
z_boot_regime NULL: TRUE  variante: V1
plots_data noms ( 25 ) fin: sigma_usp_boot, regime_boot, boot_reperes, enveloppes_regime
metadata noms: …, seed_flux_regime, date_reference, texte_applicable, reassurance_np, cdd_qualifiante, activite_perequation, horodatage, duree_sec, version_R
table tests: 54 lignes, 28 colonnes
ligne Bartels: rang 31  famille: E. H4 - independance et validite du MV (annexe XVII B(2)(g)(iv))
D-186 engine_parametre_standard sans champ -> engine_parametre_standard() : metadata$activite_perequation absent ou invalide.
D-186 engine_derogations sans champ -> engine_derogations() : metadata$activite_perequation absent ou invalide.
D-173 sans p_mc_regime -> variante NA | motif: tirages du regime interieur non conserves : enveloppe conditionnelle non disponible
premium_interieur : bootstrap fin = stats_boot,z_boot_regime ; plots_data fin = enveloppes_regime ; activite_perequation = NA ; classe z_boot_regime: matrix/array 999x8
reserve2 : bootstrap fin = p_min_mc,stats_boot ; plots_data fin = usage_sigma ; activite_perequation = NA
```

Ces sorties confirment, ligne à ligne, ce que le `.tex` affirme : 32 et 13 entrées de catalogue et quatorze statistiques discrètes (l. 1519-1532), `z_boot_regime` dernier élément du bootstrap (l. 1697-1702), `enveloppes_regime` dernier élément de `plots_data` (l. 2326-2327), onze éléments rendus par `engine_valider_declarations()` (l. 791), 28 colonnes de la table des tests (l. 2478), dix-huit appels de `.engine_point_decimal()` (l. 1823 ; 18 comptés), σ_USP du jeu de contrôle 0,1114524 (l. 2853) et 0,1073524114 en réserve n° 1 (l. 542 ; `ga/mesure2.R`).

### 1.3 Réponses aux trois points demandés par la session

1. **Les invariants d'architecture tiennent à la tête** (*vérifié*, tableau du § 1.2) : moteur sans Shiny ni dépendance obligatoire hors R de base et `stats` (les appels à `utils::` et `tools::` sont qualifiés, hors de la chaîne de résolution, comme le prévoit l'ADR 0016, point 2) ; aucun `openxlsx` hors des tests ; aucun calcul statistique dans l'affichage ; chargement par `charger_moteur()` ; `run_engine()` au clic seulement ; moteur en un seul fichier.
2. **La Partie I et l'annexe des flux décrivent le code tel qu'il est** (*vérifié* par la concordance stricte et par les mesures du § 1.2). Les défauts relevés sont des omissions de figure et d'inventaire, classées mineures (§ 3, m-4 et m-5). Les calculs arithmétiques que j'ai refaits à la main dans ces deux plages sont justes (graines du flux complémentaire, l. 3178-3202 ; écarts-types de Monte-Carlo, l. 3269-3278 ; écarts de σ_USP des l. 2712, 2803-2806, 2856, 2979 et 2991-2992).
3. **Les six contrats partagés changés l'ont été de façon cohérente** entre moteur, tests, références et `.tex` (*vérifié*) :

| Contrat | Changement | Moteur | Références | `.tex` | Consigné |
|---|---|---|---|---|---|
| `bootstrap$z_boot_regime` | champ ajouté en dernier, `NULL` sous V1 | l. 6103, 6157, 6226-6236 | 5 cas régénérés par la CI (`a99d9ba`) | l. 1697-1702, 3175-3177 | ADR 0014, annotation du 28/11 |
| `plots_data$enveloppes_regime` | élément ajouté en dernier, absent en réserve n° 2 | l. 13245, 13493-13496 | idem | l. 2326-2327, 2371-2378 | idem |
| `metadata$activite_perequation` | champ logique après `cdd_qualifiante` | l. 19421-19425 | 7 cas patchés, non numérique (`fa83766`) | l. 3533-3537 | ADR 0022, points 5 et 7 |
| signature de `run_engine()` | argument ajouté en dernier | l. 19077 | sans objet | l. 2492-2503 | ADR 0022, point 1 |
| catalogue Monte-Carlo | entrée `Bartels` ajoutée en dernier (31 → 32 ; 14e statistique discrète) | l. 4806-4816 | 5 cas régénérés (`4d7e0b2`) | l. 1519-1532, 3705-3709, 23187-23191 | spécification d'`actuary`, § 1.8 ; commentaire du moteur ; `.claude/rules/moteur.md` ; **ADR 0003 non annoté** (m-1) |
| table `SYSTEMES_PEREQUATION` | table nouvelle, une ligne, sans colonne numérique | l. 245-250 | sans objet | l. 782-788, 2772-2775 | ADR 0022, point 2 ; **absente de `CLAUDE.md` et de `.claude/rules/moteur.md`** (m-2) |

### 1.4 Un verdict par décision du lot

| D-n | Verdict | Justification |
|---|---|---|
| D-72 | confirmée | Forme mesurée conforme : 18 champs, `z_boot_regime` en dernier, `NULL` sous V1 avec nom présent, matrice 999 × 8 sur `premium_interieur` ; un seul lieu de la règle de sélection (`usp_bootstrap()`) et un seul de la règle « une enveloppe conditionnelle existe » (`engine_enveloppes_regime()`) ; aucune constante nouvelle. Le fond (loi conditionnelle, niveau de la bande) relève d'`actuary`. |
| D-93 | confirmée | La règle se lit sur la table (`R/engine.R:1072-1074`), que seule `engine_valider_declarations()` interroge ; mesuré : déclaration exigée pour XIV-1 seul, trois méthodes. Le libellé et le message de refus nomment XIV-1 et les Pays-Bas en dur : voulu (P-2), et un test fige la ligne unique (`test_perequation.R:77-80`), de sorte qu'une ligne ajoutée oblige à les revoir. |
| D-94 | confirmée | Aucune colonne numérique, contrôlé par test (`identical(names(Filter(is.numeric, …)), "segment")`) ; les valeurs 2,7 % et 5 % ne sont que du texte. Une colonne sans lecteur aurait préparé la lecture écartée. |
| D-148 | confirmée | Échec bruyant : une erreur de l'expression régulière rend le code 2, jamais « aucune occurrence » (`tests/controle_doc_nd.R:359-368`, `1181-1188`). C'est la bonne forme pour un contrôle bloquant. |
| D-149 | confirmée | Les gardes passent avant le calcul puis avant l'écriture ; un tableau versé cite donc le commit et le script du dépôt qui l'ont produit. |
| D-151 | confirmée | L'abandon du cache garde les fichiers de tests indépendants les uns des autres, pour un gain mesuré nul sur la durée de la CI ; consigné à la feuille de route (PS-1-b). |
| D-152 | confirmée | La liste du job témoin couvre tous les fichiers à voie `openxlsx` ou paquet `zip` (*vérifié* par recherche). La règle sur les coupes futures n'est tenue que par un commentaire (m-7). |
| D-153 | confirmée | L'option `--fichiers` refuse un nom inconnu, répété ou vide et son association à `--lot` (`tests/test_unitaires.R:199-213`) ; le job reste bloquant et refuse toute ligne « [saute] » (`ci.yml:525-528`). |
| D-154 | confirmée | Table recalculée par un script rejouable, qui refuse une exécution incomplète et contrôle que chaque fichier du disque a une durée. Sans effet sur un résultat. |
| D-158 | confirmée | Une définition, deux appelants ; `tests/outils_tests.R` inchangé ; l'empreinte du fichier d'outils est citée avec celle du script. La convention inverse de D-261 est traitée en GA-2. |
| D-163 | confirmée | Segments de deux heures et reprise dans le même contexte seulement (`SEGMENT_S`, `tests/puissance_t8.R:1431`, `tests/puissance_mw_t8.R:2768`) : conforme à M42 (b). |
| D-164 | → GA-1 | La règle M30 a été écartée pour #48 et pour #386, après un précédent (#612) juste avant la version. |
| D-170 | confirmée | L'auteur est identifié : spécification d'`actuary-approfondi`, § 1.8 (« Les éléments existants […] gardent leur position. Le catalogue passe de 31 à 32 »), reprise par le commentaire du moteur (l. 4806-4809). Les lecteurs lisent par nom ; mesuré : 32 entrées, `Bartels` en dernier. Consignation à compléter (m-1). |
| D-173 | confirmée | Mesuré : un objet sans `p_mc_regime`, ou sous V3b sans matrice, reçoit le motif fixe et reste lisible. Conduite juste pour une aide graphique ; la règle d'ensemble sur les objets antérieurs est traitée en GA-3. |
| D-174 | confirmée | I8 est dans `invariants_ok()` (`outils_p_mc_regime.R:136-141`), un champ manquant rendant `FALSE` et non `NA`. |
| D-186 | → GA-3 | Refus sans compatibilité ascendante : décision à reconfirmer. |
| D-187 | confirmée | Nom d'argument cohérent avec `reassurance_np` et `cdd_qualifiante` ; libellé identique dans le moteur, l'application et le `.tex` (l. 2776-2779). Le contenu réglementaire relève de `regulatory`. |
| D-190 | confirmée | Mesuré : dernier argument des trois signatures, deux derniers éléments du retour, champ de `metadata` après `cdd_qualifiante` ; aucun appel positionnel n'est déplacé. |
| D-191 | confirmée | Constante `LIBELLE_ACTIVITE_PEREQUATION` (`R/engine.R:794`), lue par le moteur (l. 970, 1091) et par `app.R:975-976`. Absente de l'inventaire du `.tex` (m-5). |
| D-192 | confirmée | Le motif écrit par l'interface garde un état de l'interface (grille non encore liée par le navigateur), que le moteur ne peut pas connaître : ce n'est pas un contrôle de saisie ayant un sens métier, et `docs/exigences.md` § 5.2 l'admet (« Les contrôles purement liés à l'interface peuvent rester dans Shiny »). Le moteur valide toujours ce qu'il reçoit. Document corrigé (l. 5040-5044). |
| D-251 | confirmée | Le test verrouille l'identité entre la fonction du moteur et le prototype mesuré : c'est un lien de traçabilité entre la mesure et le code. Réserve mineure sur l'emplacement du prototype (m-8). |
| D-255 | confirmée | Une seule comparaison aux références, par `tests/test_reproductibilite.R` et `comparer_objets()` ; couverture démontrée aux commits (perturbation de 1e-3 détectée sur les cinq cas). Les deux batteries sont exigées par le même agrégat de la CI. |
| D-260 | confirmée | Règle appliquée dans la version : critères 1 et 2 de l'ADR 0022 ; sept mutants tués à la revue finale d'A5 (`revue-finale-a5.md`, § 1, point 4). |
| D-261 | → GA-2 | Convention inverse de celle de D-158, consignée nulle part. |

**Bilan : 21 décisions confirmées, 3 renvoyées à un constat** (D-164, D-186, D-261).

## 2. Constats de version

### GA-1 — Le code qui change un résultat a été commité avant ses références, deux fois dans la version et une fois juste avant, contre la règle en vigueur

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-164 (références de Bartels, #48) ; le même écart vaut pour #386 (même branche, dans la version) ; il a un précédent, #612, dont les commits du 25/11 précèdent `3dae8bb` (version 3.1.0) et que les deux messages de commit invoquent.

**Constat et preuve.**

- *La règle.* L'ADR 0011, amendement du 24/09/2026 (M30), fixe la régénération par branche éphémère : le commit de code « **n'est pas poussé sur la branche de travail** » (`docs/adr/0011-plateforme-ci-production-des-references.md`, l. 89) et, à la fin, « le code **et** les `.rds` sont commités **ensemble, en un seul commit** » (l. 93). L'option contraire y est écartée en toutes lettres : « **Deux commits sur la branche de travail (code, puis `.rds`)** : contraire à l'ADR 0007 point 2, et met dans l'historique de `main` un commit à CI rouge par construction » (l. 104). `CLAUDE.md` le reprend : « Un commit par issue qui change un résultat, avec son tableau avant / après […] et son visa » (l. 46).
- *Les faits* (*vérifiés*, `git log 3dae8bb..3772147 -- R/engine.R tests/reference`, `git show`, et `git merge-base --is-ancestor <commit> 3dae8bb` pour situer chaque commit) :

| Issue | Commit de code sur la branche de travail | Commit des références | Ce qu'en dit le message |
|---|---|---|---|
| #612 (avant la version) | `414e723`, `acfc950` | `8c808af` (25/11, 11:33) | feuille de route, § 6, l. 9888 : « **écart à M30** : les commits de code de V2 […] ont été poussés sur la branche de travail avant la régénération […] ; la CI de la branche est restée rouge sur `reserve2_trapeze` jusqu'à `8c808af` » |
| #48 (S10) | `1c07f68` (28/11, 15:01) | `4d7e0b2` (28/11, 18:14) | « Le code de #48 étant déjà sur la branche de travail (1c07f68, écart à M30 comme pour #612) » |
| #386 (S10) | `684759b` (28/11, 18:40), `c9cfcc7` | `a99d9ba` (28/11, 21:29) | « Le code de #386 est déjà sur la branche de travail (684759b, c9cfcc7 ; écart à M30 comme pour #48 et #612) » |

- *L'écart était inscrit au plan, pas seulement subi.* La fiche « Branche S10 » sépare le code (étape 4) de la régénération (étape 5) par le point d'arrêt PM-2 (`docs/feuille-de-route.md`, l. 5058 et 5066), et l'avis de forme de #386 l'annonce comme attendu : « la batterie de reproductibilité est rouge par structure entre 6a et l'étape 7 (attendu) » (`architect-fable-forme-386.md`, § 5.4, risque 2). Le corps de la PR #632 le constate deux fois : « `tests/test_reproductibilite.R` est **rouge sur les cinq cas lognormaux**, comme attendu » ; « rouge par structure depuis `684759b` […] La CI de la PR est donc rouge sur la reproductibilité » (`pr-632.md`, l. 107 et 188).
- *Aucun accord du mainteneur sur l'écart lui-même n'est retrouvé* (*vérifié* par recherche dans `synthese.md` de S10, `pr-632.md` et la fiche S10 ; le texte des réponses au questionnaire de la session n'est pas dans le dépôt : *non vérifié*). PM-2 porte sur « les verdicts ajoutés et ordre de régénérer » (`synthese.md`, l. 50), c'est-à-dire l'ordre de lancer la CI, non l'ordre des commits. Pour #386, le message dit « Visa : accordé par le mainteneur pour la session (28/11/2026), à réaccorder a posteriori », reconfirmé « en bloc » le lendemain (`synthese.md`, l. 114).
- *Ce qui est resté intact* (*vérifié* dans les messages de commit, non rejoué) : la vérification (a′) a été faite à chaque fois (différence vide entre le commit calculé et l'index, empreinte de l'arbre `R/` identique), les md5 des `.rds` sont ceux de l'artefact, les batteries sont vertes sur le commit des références. La provenance des références n'est pas en cause.
- *Effet de bord pour #48* : les trois correctifs de tests faits sur la branche éphémère (décomptes figés) sont entrés avec les références, si bien que le changement de l'issue est réparti sur `1c07f68`, `a5f94f9`, `6c780f8` et `4d7e0b2`.

**Ce que cela change.** Aucun σ_USP, aucune p-value, aucun verdict. Pour le dossier : (1) l'historique de `main` contient trois intervalles, dont deux dans la version, où le moteur et ses références ne s'accordent pas ; un extrait du dépôt pris dans l'un d'eux, ou une recherche par dichotomie (`git bisect`), y trouve une batterie de reproductibilité rouge par construction ; (2) « le » commit de l'issue, avec son tableau avant / après et son visa, n'est plus unique pour ces trois issues ; (3) une exception déclarée « comme pour #612 », deux fois de suite, est devenue la pratique, sans texte qui l'autorise. Le cas se représentera à la première évolution du moteur de la version suivante.

**Solutions.**

1. **Rétablir M30 telle qu'elle est écrite.** Le plan de chaque branche place le point d'arrêt du visa avant tout commit de code sur la branche de travail ; le code attend sur `claude/regeneration-<issue>`, ce qui le met aussi à l'abri de la perte d'une session cloud ; l'audit léger se fait sur ce commit ; le commit `docs:` minimal (M32) précède, comme le prévoit l'annotation du 29/09. La revue finale (`audit`) vérifie que chaque issue à résultat changé tient en un commit. Effet : historique sans commit rouge. Coût : nul sur les résultats ; une ligne dans la fiche de plan d'`architect` et dans la skill `verifier-reproductibilite`. Les trois cas passés restent tels quels (aucune réécriture, Q-43-13).
2. **Amender la règle pour décrire la pratique.** Annotation de l'ADR 0011 et de l'ADR 0007, point 2, et ligne de `CLAUDE.md` : variante admise « code d'abord, références dans un second commit » quand un point d'arrêt du mainteneur les sépare, le tableau et le visa étant portés par le second. Effet : texte et pratique alignés. Coût : commits rouges par construction acceptés dans l'historique de `main` ; deux commits par issue.
3. **Maintenir sans rien écrire.** L'écart continue d'être déclaré à chaque fois. Coût : la règle et la pratique divergent durablement, et chaque occurrence est un écart à consigner.

**Avis du relecteur.** Solution 1. Les motifs de M30 n'ont pas changé, et la cause des deux écarts de S10 est la forme du plan (un arrêt placé entre le code et la régénération), que la branche éphémère sait déjà porter. À défaut, solution 2 : une règle qu'on n'applique plus doit être récrite. La solution 3 n'est pas défendable devant une revue externe.

### GA-2 — Deux conventions opposées pour le code commun des scripts de mesure, prises le même jour

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-261, à rapprocher de D-158.

**Constat et preuve.**

- *D-158* (27/11, mainteneur, sur recommandation d'`architect-approfondi`, Q-78-4 (a)) : « les cinq fonctions copiées passent dans un fichier d'outils propre aux deux scripts Durbin-Watson (test de suppression : deux appelants, une seule définition) » (`docs/feuille-de-route.md`, l. 4956). Réalisé : `tests/outils_mesure_dw.R`, l. 13-21 (« Définition unique des cinq fonctions que les deux scripts portaient en copies déclarées jusqu'à #421 »), dont l'empreinte md5 est citée avec celle du script.
- *D-261* (27/11, `c92b1bb`, auteur inconnu, consignée nulle part) : les six fonctions `fk_champ()`, `fk_num()`, `fk_membres()`, `fk_etats()`, `fk_etats_ok()` et `fk_recalcul()` sont recopiées dans `tests/puissance_t8.R` (l. 1296-1381) et `tests/puissance_mw_t8.R` (l. 2607-2691), depuis `tests/calibration_mc_t8.R` (l. 693) et `tests/calibration_mc_mw_t8.R` (l. 769). Il y a donc **quatre copies**. L'identité est contrôlée à l'exécution par le contrôle « (copie fk) » (`tests/puissance_t8.R:1945-1959`, `tests/puissance_mw_t8.R:3000-3014`), dans le mode `--familles` seulement.
- *Mesuré* (`ga/mesure2.R`, `parse()` sans exécution) : les quatre copies sont identiques à la tête (arguments et corps) ; chacune fait 144 lignes après `deparse()`, commentaires exclus.
- *Le contrôle d'identité ne tourne pas en CI* (*vérifié* par recherche : aucune assertion « copie fk » ni `fk_recalcul` dans `tests/unitaires/`). Une divergence n'est vue qu'au lancement d'une mesure longue, hors CI.
- *La copie a une raison* : un script autonome est entièrement identifié par son md5, que cite le tableau qu'il produit. Mais D-158 montre que la mise en commun garde cette propriété, en citant aussi l'empreinte du fichier d'outils.

**Ce que cela change.** Aucun résultat. Pour l'entretien : une évolution du recalcul indépendant des p de famille demande quatre modifications identiques, gardées seulement à l'exécution. Pour un relecteur : deux scripts frères suivent deux règles sans que rien dise laquelle vaut pour le suivant.

**Solutions.**

1. **Maintenir les quatre copies, fixer la règle pour la suite et garder l'identité en CI.** Les tableaux publiés citent les scripts tels qu'ils ont tourné ; on ne les touche pas. La convention de D-158 (fichier `tests/outils_mesure_<objet>.R`, empreinte citée) devient la règle de tout code commun nouveau, écrite dans `CONTEXT.md` ou dans une règle de `.claude/rules/`. Une assertion unitaire compare les quatre copies par `parse()` (une seconde, sans exécution). Coût : un commit `tests:`, un commit `docs:` ; aucun résultat.
2. **Mettre en commun dès maintenant** dans un fichier `tests/outils_mesure_familles.R` chargé par les quatre scripts. Effet : une seule définition. Coût : quatre scripts de mesure hors CI modifiés (leur md5 change ; les tableaux publiés restent rattachés au commit de leur exécution), un essai à blanc par script.
3. **Maintenir tel quel, sans règle.**

**Avis du relecteur.** Solution 1 : la mise en commun immédiate touche des scripts dont les sorties sont déjà au dossier, pour un gain d'entretien seulement.

### GA-3 — Un résultat produit avant la version 4.0.0 est refusé par les fonctions de trace, sans que l'objet dise de quelle version il vient

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-186, à rapprocher de D-173.

**Constat et preuve.**

- *La décision.* ADR 0022, point 5 : « un objet qui ne porte pas le champ (produit avant ce changement) est **refusé plutôt que deviné**, comme depuis #55, #93 et S3 ». Code : `.engine_trace_sigma()`, `R/engine.R:19486-19496`.
- *Mesuré* (`ga/mesure1.R`) : sur un résultat valide dont on retire `metadata$activite_perequation`, `engine_parametre_standard()` et `engine_derogations()` lèvent « `metadata$activite_perequation absent ou invalide.` ». Le rapport figé, qui restitue ces deux tableaux (`.tex`, l. 566-568 et 3011-3013), est atteint de même (*hypothèse*, `rapport_html()` non exécuté).
- *Le message ne dit pas la cause* : rien n'indique que l'objet est antérieur au champ, ni ce qu'il faut faire.
- *L'objet ne porte ni version de l'outil ni version de son format* (*mesuré* : 27 champs de `metadata`, dont `version_R`, aucun des deux). L'identité du code est relevée hors de `run_engine()`, par `identite_code()` au chargement de l'application (`.tex`, l. 559-565) : en usage sans Shiny, un objet archivé ne dit pas quel moteur l'a produit.
- *Dans la même version, D-173 fait l'inverse* pour une aide graphique : un objet sans `z_boot_regime` reçoit un motif fixe et reste lisible (*mesuré*). Les deux conduites se défendent (on ne présume pas une déclaration réglementaire ; on peut ne pas tracer une bande), mais la règle qui les départage n'est écrite nulle part.
- *Une option n'a pas été examinée* par l'ADR 0022 (« Options écartées », l. 94-103) : hors des segments de `SYSTEMES_PEREQUATION`, la déclaration est « consignée sans effet » ; y lire un champ absent comme « non déclarée » ne devine rien. Seul un objet antérieur en XIV-1, calculé sans que la question ait été posée, doit être refusé.

**Ce que cela change.** Aucun σ_USP ni verdict. L'application n'est pas concernée : elle ne recharge aucun résultat (aucun `readRDS` dans `app.R`). Qui exploite la version par l'interface de programmation (README, « Usage sans Shiny ») avec des objets archivés sous 3.1.x ne peut plus en tirer, sous 4.0.0, ni le tableau « Paramètre standard remplacé », ni les dérogations, ni le rapport figé : il doit recalculer. Chaque champ réglementaire ajouté (quatre avec S3, un avec A5) rend ainsi illisibles, pour la trace, tous les objets antérieurs ; le texte 2026/269, applicable au 30.1.2027, peut en amener d'autres.

**Solutions.**

1. **Maintenir le refus et dire pourquoi.** Le message nomme la cause (« résultat produit avant l'ajout de cette déclaration : relancer le calcul ») ; la règle est écrite une fois (trace réglementaire : refus ; aide graphique et colonne d'affichage : tolérance) par une annotation de l'ADR 0022 ou une entrée de `CONTEXT.md`. Coût : une chaîne du moteur, hors des références (aucun résultat changé) ; un test ; une ligne de document.
2. **Lecture tolérante là où la déclaration est sans effet**, refus en XIV-1 seul. Effet : les objets de 3.1.x hors XIV-1 redeviennent lisibles. Coût : exception au précédent (#55, #93, S3), une branche de plus dans `.engine_trace_sigma()`, et les champs de S3 restent refusés.
3. **Porter dans `metadata` une version de format de l'objet** (constante du moteur). Effet : refus explicites, migrations possibles plus tard. Coût : champ nouveau non numérique (patch des sept références), contrat partagé modifié, ADR.
4. **Maintenir tel quel.**

**Avis du relecteur.** Solution 1 : le refus est la bonne conduite pour une déclaration réglementaire, mais il doit s'expliquer. La solution 3 mérite d'être posée au cadrage de la version suivante si de nouveaux champs réglementaires sont prévus.

## 3. Défauts mineurs

- **m-1** — `docs/adr/0003-catalogue-unique-statistiques-monte-carlo.md`, l. 97, 146 et 176 : les derniers décomptes écrits sont « 34 entrées lognormales » ; l'ADR n'est pas annoté pour l'entrée `Bartels` (#48 ; catalogue 31 → 32, quatorzième statistique discrète à `extremes`). La décision D-170 n'est consignée que dans la spécification d'`actuary` (§ 1.8) et dans un commentaire (`R/engine.R:4806-4814`). À annoter à l'étape 9.
- **m-2** — `CLAUDE.md`, « Flux du moteur » (l. 83 et suivante), et `.claude/rules/moteur.md`, « Données réglementaires » (l. 14) : ni la table `SYSTEMES_PEREQUATION`, ni la déclaration `activite_perequation`, ni l'ADR 0022 n'y figurent. La règle « ne pas les modifier sans source » ne nomme donc pas la table nouvelle.
- **m-3** — `CLAUDE.md`, « Documentation LaTeX » (l. 98) : « Document unique (~20 500 lignes) » ; le document en compte 23 722 à la tête.
- **m-4** — `docs/latex/doc_tests_usp.tex`, l. 639-642 (figure d'architecture, bloc « Entrées utilisateur ») : `date_reference`, obligatoire pour les trois méthodes, `nature_donnees` et les trois déclarations n'y sont pas. L. 644-649 : `engine_valider_declarations()`, premier refus de la chaîne, appelée avant le choix de la branche (l. 2531-2532), n'apparaît ni dans cette figure ni dans le graphe chapeau de l'annexe (l. 23203-23264).
- **m-5** — même fichier, inventaire des fonctions (l. 782-805) : la constante `LIBELLE_ACTIVITE_PEREQUATION` (`R/engine.R:794`), que lisent le moteur et `app.R:975-976`, n'est citée nulle part dans le document, alors que la décision D-191 repose sur elle.
- **m-6** — `docs/revue-de-version.md`, l. 351 (D-170) : « auteur inconnu », alors que l'auteur est la spécification d'`actuary-approfondi` (§ 1.8) ; l. 345 (D-164) : l'énoncé ne nomme que Bartels, l'écart valant aussi pour #386 ; #612, cité comme précédent, est antérieur à la version.
- **m-7** — `.github/workflows/ci.yml`, l. 402-405 : la règle « tout fichier issu d'une coupe […] s'ajoute à la liste » du job témoin n'est tenue que par ce commentaire. Un oubli ne fait rien échouer : dans les trois lots, les tests du témoin impriment « [saute] » sans erreur.
- **m-8** — `tests/unitaires/test_merz_wuthrich_trapeze.R`, l. 471 : seul test unitaire dont le code lit un fichier de `docs/revues/` (`20261125-a3-creneau/mesure-620/mesure_620.R`). Le filtre des chemins de la CI (`ci.yml`, l. 67) ne relance pas les tests quand ce seul fichier change.
- **m-9** — `tests/unitaires/test_merz_wuthrich_trapeze.R`, l. 993-996 (antérieur à la version, `9a9876e`) : l'aller-retour xlsx des trapèzes passe en CI par la commande `zip` du système ; il n'est jamais exécuté par le paquet `zip`, le fichier n'étant pas dans la liste du job témoin (`ci.yml`, l. 519).

## 4. Questions pour un autre relecteur

- **`actuary`**
  - `.tex`, l. 3263-3278 : l'ordre de grandeur de l'erreur de Monte-Carlo entre générateurs cite « 33 des 34 » et « 34 et 13 statistiques », mesurés sur un moteur antérieur ; le catalogue lognormal compte aujourd'hui 32 entrées. Le constat est daté dans le texte ; faut-il le garder tel quel ?
  - ADR 0014, annotation du 28/11, « Ce qui n'est pas établi » : le niveau de la bande simultanée conditionnelle n'est mesuré par rien (D-72, part de fond).
  - `.tex`, l. 1337-1395 (`dw_puissance_ar1()`, domaine de validité et limites) : non jugé ici.
- **`regulatory`**
  - `R/engine.R:223-250` et `1093-1103` : sources, date d'application (2.12.2015) et valeurs 2,7 % et 5 % citées dans le message de refus ; `.tex`, l. 2539-3068 : le contenu réglementaire n'est pas jugé ici.
- **`app-review`**
  - `docs/exigences.md`, § 5 (inchangé pendant la version) ne décrit ni le panneau des déclarations ni la question conditionnelle de péréquation (`app.R:969-976`) : le cahier des charges est-il à compléter ?
  - `R/display_helpers.R:1858-1864` : `graphics::hist(…, plot = FALSE)$counts` et `max(rowSums(…))` forment les classes de l'histogramme de la distribution bootstrap dans l'affichage. Je le lis comme un choix visuel (`docs/exigences.md`, § 4.4) ; à confirmer.
  - `.tex`, l. 583 : « un même tableau de vingt colonnes » (`table_detail_groupe()`) : non compté ici.
- **`audit`**
  - `rapport_html()` sur un objet antérieur à A5 : conduite non exécutée ici (GA-3).
  - Contrôle « (copie fk) » absent de la CI (GA-2) ; test d'identité de corps de D-251 (m-8).

## 5. Retour

- **Statut** : `complet`. Les 24 décisions portent un verdict ; les deux plages du `.tex` sont lues jusqu'à leur dernière ligne ; le rapport est écrit.
- **Résultat** : invariants d'architecture tenus ; document et code concordants sur la Partie I et l'annexe des flux ; contrats partagés changés de façon cohérente. Aucun défaut bloquant ni majeur. Trois décisions à reconfirmer, d'importance normale (GA-1 à GA-3) ; neuf défauts mineurs ; aucun défaut ne compte pour le seuil de la revue.
- **Preuves** : § 1.2 (commandes et sorties, *vérifiées*) ; citations des ADR, de la feuille de route, des messages de commit et du code aux lignes données dans chaque constat. *Hypothèses* : conduite de `rapport_html()` sur un objet antérieur (GA-3). *Non vérifié* : texte des réponses du mainteneur au questionnaire de la session du 28/11 (GA-1) ; modèle et effort réellement servis aux agents de la version.
- **Informations manquantes** : journal des agents des branches de la version ; texte intégral des questions Q-79 à Q-82 (limites connues de l'inventaire).
- **Décisions non résolues** (mainteneur) : GA-1 (rétablir M30 ou l'amender) ; GA-2 (convention du code commun des scripts de mesure) ; GA-3 (conduite devant un résultat antérieur).
- **Critères déclenchés** (`docs/agents/routage.md`, § 4) : ADR 0011 et ADR 0007 touchés si GA-1 conduit à amender M30 ; ADR 0022 annoté si GA-3 est retenu ; contrat partagé (`res$metadata`) seulement sous la solution 3 de GA-3 ; aucun changement de résultat ; aucun désaccord avec un autre relecteur connu à ce stade.
- **Prochaine action recommandée** : la session reporte GA-1 à GA-3 dans la rubrique 3, les verdicts dans la rubrique 2 et m-1 à m-9 dans la rubrique 4 ; m-1 et m-2 se traitent à l'étape 9 (`architect`), m-4 et m-5 par `docwriter` au passage unique.
