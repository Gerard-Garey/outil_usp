> *Rédigé par l'agent actuary (IA).* S10, étape 2 : spécification de #48 (test de Bartels, famille E., méthode lognormale) et avis sur #386 (enveloppes conditionnelles au régime de δ̂). Fiche `actuary-approfondi`, 28/11/2026. Avis versé intégralement par la session.

# Synthèse

- **#48 : test retenu, en complément.** Une ligne « Test de Bartels (rangs de von Neumann) », calculée sur les résidus standardisés z_t seuls, test bilatéral avec la convention du doublement.
  - p exacte par énumération des T! ordres, à π̂ constant, T ≤ 9 et sans ex æquo ; p Monte-Carlo sinon ; aucune p non simulée.
  - p_min = 4/T! (9,92e-5 à T = 8) : la ligne est opérante à α = 0,10 et 0,05 pour tout T ≥ 5.
  - Prévu sur les cinq cas lognormaux : verdict OK partout. p de famille E. : 0,316 → 0,350 (cas à δ̂ = 1) et 0,423 → 0,460 (`premium_interieur`) ; p globale LC : 0,131 → 0,136 et 0,650 → 0,653.
  - Le risque 1 (rétention V3b changée) est écarté par construction, et je l'ai mesuré sur deux références.
- **Pertinence à T = 8.** La mesure du 15/10 ne suffit pas pour la rubrique `\Pertinence` : elle n'a pas été faite sur la fonction du moteur, sa sortie n'est pas versionnée, et la règle de #164 interdit de la citer en l'état. Je recommande de reprendre le protocole de #379 (volet B) sur le moteur modifié. Dans #379, les puissances des familles E. et LC deviennent historiques ; celles de B., D. et F. restent à jour.
- **#386 : à retenir.** La loi conditionnelle est la bonne référence (cohérence avec V3h, ADR 0014). Le fait que la courbe observée soit calculée avec δ̂ réestimé n'est pas une objection : c'est la raison de la refaire dans chaque tirage. Sur `premium_interieur`, la bande conditionnelle est plus étroite de 7,7 % en moyenne, mais la lecture ne change pas.
- **Source primaire de Bartels (1982) non vérifiée sur pièce** : `www.tandfonline.com` est hors du réseau autorisé de cette session.

---

# 0. Cadre, état de l'arbre, sources lues

- **Arbre.** Branche `claude/bartels-et-enveloppes`, HEAD `4d6dcda`. `R/engine.R` y est modifié par l'étape 1, menée en parallèle (32 insertions, 15 suppressions, commentaires annoncés ; md5 de l'arbre `74854d4624c1cacd123eae09c6613486`). Mes mesures ont tourné sur cet arbre. Contrôle : sans Bartels, mon harnais redonne exactement les p de famille des références (0,316, 0,131, 0,423, 0,650). Les numéros de ligne cités plus bas sont ceux de l'arbre.
- **Lu.**
  - Fiche « Branche S10 » (`docs/feuille-de-route.md`, l. 5017-5092) et E-28/11 (ouverture de S10).
  - Issues #48, #386 et #385 avec leurs commentaires.
  - `CONTEXT.md` : « Enveloppe du QQ-plot », « Test inopérant », « P-value exacte », « P-value Monte-Carlo conditionnelle au régime de δ̂ », « P-value de famille ».
  - ADR 0014 en entier ; ADR 0001 (option « retirer » écartée, doctrine du 15/10) ; ADR 0018 (critères de tri) ; `.claude/rules/moteur.md`.
  - Code de `R/engine.R` : `USP_CATALOGUE_MC` (l. 4425), `.mc_entree()`, `engine_p_mc()`, `engine_p_famille()` (l. 5660), `usp_bootstrap()` (l. 5752-5943 : V1, puis V3b l. 5835-5896), famille E. de `usp_tests()` (l. 7433-7505), lignes sur ratios bruts (l. 7727-7901), `test_runs()`, `runs_p_exacte()`, `runs_p_min()`, `engine_aplatir_ex_aequo()`, `engine_permutations()`, `engine_enveloppe_qq()` (l. 12707), `engine_rang_simultane_dh()`, `engine_enveloppe_spread()` (l. 12825).
  - `docs/revues/20261015-pertinence-tests-graphiques/` (`bloc-3.md`, `mesures/README.md`, `mesures/bloc-3/sim_bloc3.R`) et `docs/tableaux/20261127-issue379-familles-ln.md`.
  - `docs/latex/doc_tests_usp.tex`, l. 7422-7440 (définition de l'exactitude) et l. 9965-9980.
- **Mesures exécutées.** Scripts `loi.R`, `approx.R`, `refs.R`, `verd2.R`, `inval.R`, `fam.R`, `env386.R`, `puis.R` (versés dans `mesures/` de ce répertoire). Implémentation indépendante, R 4.3.3, sous `LC_ALL=C.UTF-8`. Aucun chiffre qui en sort ne doit entrer dans le `.tex` sans passer par `tests/` (règle de #164).

# 1. Spécification de #48

## 1.1 Hypothèse visée et statistique
- **Hypothèse.** H4 de la famille E. (`fam_h4`, « indépendance et validité du MV »). H0 : l'ordre chronologique des rangs des résidus est aléatoire. H1 : tendance ou autocorrélation positive (RVN petit), ou alternance (RVN grand).
- **Statistique.**
  - Formule : RVN = Σ_{t=1}^{T−1} (R_t − R_{t+1})² / Σ_t (R_t − (T+1)/2)², avec R_t les rangs de z aplati à `TOL_EX_AEQUO`, plancher 1 comme pour `test_runs(z)`, et `rank(ties.method = "average")`. Jamais `"random"`, qui consommerait de l'aléa.
  - Sans ex æquo, le dénominateur vaut T(T²−1)/12 (42 à T = 8). Le numérateur N est un entier.
  - La valeur rendue est RVN, de moyenne 2 sous H0.
  - Fonction nommée nouvelle : `stat_bartels(v)`. Elle rend `NA_real_` si le dénominateur est nul et n'appelle **jamais** `stop()` sur une entrée finie.
- *Vérifié* par énumération (programmation dynamique, recoupée avec une énumération brute des 8! ordres) : à T = 8, **147 valeurs distinctes**, N_min = 7 (2 ordres), N_max = 161 (2 ordres), E[RVN] = 2. Var(RVN) = 4(T−2)(5T²−2T−9) / (5T(T+1)(T−1)²), formule vérifiée à l'égalité exacte pour T = 4 à 10. L'attribution de cette formule à Bartels n'est pas vérifiée (§ 1.14).

## 1.2 Base : z_t seule (recommandation, Q-S10-2)
- **À π̂ exactement constant, z_t est une fonction croissante de r_t** : z_t = √π̂ (ln r_t − moyenne(ln r)). Le commentaire du moteur l. 7739-7746 le dit, et la mesure cor(z, ln r) = 1 le confirme. Les rangs de z, de r et de u = r − r̄ coïncident donc. *Vérifié* par lecture du code ; la conséquence découle de la monotonie.
  - Une ligne sur ratios bruts serait un **doublon exact** à π̂ constant : un diagnostic de la règle R15, comme Runsr.
  - « Ratios bruts » ou u_t : même statistique, car centrer ne change pas les rangs.
- **À π̂ variable, une ligne sur u_t mêlerait deux choses.** Les r_t indépendants mais hétéroscédastiques n'ont pas des rangs échangeables : les années de forte variance prennent plus souvent les rangs extrêmes. Quand x_t croît avec t, cas courant, cela crée sous H0 un motif de rangs lié au temps. La p Monte-Carlo le corrige (la ligne reste valide), mais la cible de puissance devient confuse. DWr couvre déjà l'ordre 1 sur cette base. *Raisonnement, non mesuré.*
- **Multiplicité.** Chaque ligne de plus augmente la probabilité d'au moins une alerte sous H0 (ADR 0014, point 6).
- Option (b) : ajouter une ligne `Bartelsr` sur u, diagnostic R15 à π̂ constant et test à π̂ variable. Je ne la recommande pas.

## 1.3 Sens : bilatéral, convention du doublement (Q-S10-3)
- Formule : p = min(1, 2 min(P(N ≤ n_obs), P(N ≥ n_obs))), calculée sur les **entiers** N. C'est la convention de M8 (`runs_p_exacte()`), de `dw_p_exacte()` et de la queue `"deux"` d'`engine_p_mc()` : la p exacte et la p Monte-Carlo estiment la même quantité.
- C'est aussi le choix fait pour DW (bilatéral, Q-D1-Fh-4 et Q-D1-Fh-9).
- La loi n'est pas symétrique : P(RVN ≤ 1) = 0,06235 contre P(RVN ≥ 3) = 0,06186 à T = 8. Le doublement est une convention, pas une identité. *Vérifié*.
- Option (b) : test unilatéral à gauche (tendance, ρ > 0). Plus puissant contre l'alternative actuarielle, mais aveugle à l'alternance, et ce serait une décision de même nature que `SENS_PITMAN_PENTE`. Non recommandé.

## 1.4 Ex æquo
- Je suspecte l'ex æquo au sens de `TOL_EX_AEQUO` sur z (plancher 1), et je suis la convention de #112, option (i), comme les autres lignes de rangs : **ni p exacte ni p_min** avec ex æquo, la p Monte-Carlo est retenue.
- Champ `effectifs` (gabarit l. 6461) : « T = %d, ex aequo dans z : loi conditionnelle non tabulee, p_min et p exacte non attribuees », ou « T = %d, sans ex aequo ».
- La statistique reste définie avec ex æquo (rangs moyens). La p Monte-Carlo est celle de cette même fonction, et les tirages ont des ex æquo de probabilité nulle.
- Option écartée : énumérer la loi conditionnelle sur le vecteur des rangs moyens observés (calculable). Elle serait exacte, mais créerait une exception à la doctrine de #112 pour un cas que des données réelles atteignent seulement s'il est construit.

## 1.5 Loi exacte et condition d'exactitude (ADR 0002)
- **Fondement.** Sous un vecteur échangeable de loi continue, les rangs sont uniformes sur les T! permutations. Sous le modèle réglementaire à π_t constant, les r_t sont i.i.d. (ln r_t = constante + ε_t/√π) ; à π̂ constant, rangs(z) = rangs(r). La loi est donc **exacte au premier fondement** de l'ADR 0002 : exacte pour toute loi de la famille contenue dans H0, sans hypothèse de forme, normalité comprise. La p est attribuée **à π̂ constant seulement**, par `p_ex_si_pi_constant()` (règle R7), avec la mention de bande de tolérance de `detail_r7()` comme pour les suites. *Vérifié* (lecture du code et argument élémentaire).
- **Réserve héritée de la doctrine existante** (*hypothèse*). L'attribution est conditionnée à π̂ constant, donc à un événement sur les données. À volumes constants, cet événement est invariant par permutation et l'exactitude conditionnelle est stricte. À volumes variables, il dépend de l'appariement entre r_t et x_t : rien ne garantit que la loi des rangs reste uniforme conditionnellement à {δ̂ au bord 1}. C'est la même réserve que pour DW et les suites (bloc-3 : « tenu pour faible d'après #166 », pour DW seulement). Le `.tex` l'écrit correctement : « exactes sous les seules lois de la famille à π_t constant et attribuées à π̂_t constant seulement » (l. 7429-7430). Le point N de la mesure recommandée (§ 1.12) la quantifie pour Bartels.
- **Domaine.** T ≤ `T_MAX_ENUM_PERMUTATION` = 9, la constante existante, comme Spearman et la pente (recommandation, Q-S10-4). Au-delà, p exacte NA et p Monte-Carlo retenue, comme la pente à T ≥ 10.
- **Calcul.** Cache déterministe `.cache_bartels` par clé `"T<n>"`, sans aucun tirage. La loi de N peut se calculer par programmation dynamique sur (ensemble des valeurs placées, dernière valeur), moins d'une seconde à T = 9, ou à partir d'`engine_permutations()`. Éviter de matérialiser 9! × 9 entiers (13 Mo), que le commentaire l. 3749-3754 évite déjà pour la pente.
- **Taille exacte à T = 8** (*vérifié*) : P(p < 0,10) = 3876/40320 = 0,09613 et P(p < 0,05) = 1896/40320 = 0,04702. Une p exacte fine : 142 valeurs de p distinctes, la plus grande sous 0,05 vaut 0,04980, la plus grande sous 0,10 vaut 0,09613.
- **À π̂ variable.** p Monte-Carlo de bootstrap paramétrique, conditionnelle au régime intérieur sous V3b (ADR 0014). Elle est non exacte ; son erreur dépend de B, distincte de l'erreur d'approximation en T.

## 1.6 Hiérarchie et p non simulée
- Hiérarchie exacte > Monte-Carlo, inchangée (ADR 0001, ADR 0003).
- **Aucune p non simulée restituée** (`p_as` absent). Motifs :
  - elle ne serait jamais retenue, la ligne ayant toujours une p Monte-Carlo prévue (#181) ;
  - l'approximation normale avec la variance exacte est mauvaise dans les queues à T = 8 : p = 0,0038 contre 9,9e-5 en p_min, et une taille de 0,106 à α = 0,10 contre 0,042 à α = 0,05 (*vérifié*, `approx.R`) ;
  - sa justification à T = 8 n'est établie par aucune source vérifiée.
- Conséquence : si la p Monte-Carlo manque sans motif de dégénérescence à π̂ variable, la ligne devient « test sans p-value » (règle de #181).
- L'asymétrie avec la ligne des suites, qui restitue sa p normale, est assumée et à documenter.

## 1.7 p_min, opérance, p_min_mc
- **p_min = min(1, 4/T!)**, résultat démontré :
  - N ≥ Σ|d_t| ≥ T − 1, avec égalité si et seulement si l'ordre est monotone, d'où exactement 2 ordres au minimum ;
  - le retournement et le complément conservent N, donc le maximum compte au moins 2 ordres ;
  - d'où min(F, G) ≥ 2/T! partout, atteint au minimum de N.
- Valeurs vérifiées par programmation dynamique pour T = 4 à 10 : 1/6, 1/30, 5,56e-3, 7,94e-4, **9,92e-5** (T = 8), 1,10e-5, 1,10e-6.
- Fonction `bartels_p_min(T)` ; NA avec ex æquo.
- **Opérance** : la ligne est un test (non inopérant) pour tout T ≥ 5 à α = 0,10 et 0,05. À α = 0,01 elle est inopérante à T = 5. ECHEC atteignable à T = 8.
- **`extremes` au catalogue** (statistique discrète, #125) : c((T−1)/D, N_max(T)/D), lu sur la loi en cache, pour T ≤ 9 et sans ex æquo ; c(NA, NA) sinon. À T = 8 : c(7/42, 161/42). Le décompte « 13 statistiques discrètes » (`.claude/rules/moteur.md`, `CONTEXT.md`, `.tex`) passe à 14 : surface documentaire.

## 1.8 Entrée de catalogue
- `Bartels = .mc_entree(function(e) stat_bartels(e$z), "deux", extremes = …)`, **ajoutée en fin** d'`USP_CATALOGUE_MC`, après `Grubbsr`, avec son commentaire.
- Les éléments existants de `stats_obs`, `p_mc`, `stats_boot`, etc. gardent leur position. Le catalogue passe de 31 à 32 statistiques (*vérifié* : 31 aujourd'hui).
- Aucune entrée `degenere` ni `non_definie`.

## 1.9 Ligne `add()`
- **Place** : famille `fam_h4`, juste après « Test des suites (aleatoire des signes) » (l. 7480), avant les diagnostics de centrage. Les indices des lignes suivantes se décalent, ce que la fiche prévoit.
- **Champs** : `fonction = "stat_bartels"`, `base = "z"`, `stat_nom = "RVN"`, `p_ex = p_ex_si_pi_constant(bartels_p_exacte(z))`, `mc_nom = "Bartels"`, `p_min = bartels_p_min(T)` (NA avec ex æquo).
- **Loi** : `loi_r7("loi de permutation EXACTE de RVN (enumeration des T! ordres)", "loi de permutation de RVN")`.
- **Detail** : `detail_r7()`, deux phrases (#514), proposées ainsi : « Un ECHEC ou une ALERTE signale une tendance ou une autocorrelation positive (RVN petit) ou une alternance (RVN grand) des rangs des residus standardises, contraire a l'independance. A lire avec "Autocorrelation d'ordre 1 (Durbin-Watson)" et "Test des suites (aleatoire des signes)". »
- **Champ `reference`** : « Bartels (1982), JASA 77 », sous réserve du § 1.14.
- **Lignes existantes** : leurs `detail` restent inchangés (pas de renvoi croisé ajouté), pour que le contrôle « aucune ligne existante changée » reste net.
- `GROUPES` : `"E."` déjà déclaré, aucun préfixe nouveau.

## 1.10 Famille E. et lecture conjointe
- La ligne entre dans la famille E. et dans la p globale LC dès qu'elle est un test de variante principale, de sens « ne pas rejeter », avec une p Monte-Carlo finie (`engine_p_famille()`, l. 5672-5673), **p exacte retenue ou non**.
- Prévision (*vérifiée* avec mon implémentation et `engine_p_famille()` du moteur, `fam.R`) :

| Cas | Membres E. avant → après | p de famille E. | p globale LC | B_eff |
|---|---|---|---|---|
| premium (δ̂ = 1) | DW, LB2, Runs → + Bartels | 0,316 → **0,350** | 0,131 → **0,136** | 999 |
| premium_interieur (V3b) | DW, LB2, Runs, DWr, Runsr → + Bartels | 0,423 → **0,460** | 0,650 → **0,653** | 999 |

- B., D. et F. sont inchangées (colonnes et lignes de `stats_boot` identiques, § 1.11). `reserve2` est inchangé.
- Ces p sont validées par `actuary` à l'étape 5.

## 1.11 Risque 1 : statistique NA, rétention V3b, aléa
- **Mécanisme** (*vérifié* par lecture, l. 5780-5783 et 5866-5871). Une réplication n'est écartée, en V1 comme dans le flux, que si `.stats_bootstrapables()` **lève une erreur**. Un NA n'écarte rien ; il réduit seulement le B effectif de la statistique et le B effectif de la famille.
- **Garantie par construction.** `stat_bartels()` ne lève aucune erreur sur un z fini. Sa seule source d'erreur, `engine_aplatir_ex_aequo()` sur un z non fini, fait déjà échouer `Runs` sur le même `e$z`. L'ensemble des réplications rejetées est donc inchangé.
- Elle ne consomme aucun aléa. C'est la condition la plus critique : un tirage consommé décalerait toute la suite V1 et le flux.
- **Mesuré** (`inval.R`, B = 999, graine par défaut) :
  - sur `premium` (V1) et `premium_interieur` (V3b, 203 tirages V1 retenus + 796 du flux = 999) : `stats_boot[, anciennes colonnes]`, `z_boot`, `p_mc_regime`, `p_mc`, `B_effectif` et `sigma_boot` sont **identical()** avec et sans l'entrée ;
  - colonne Bartels : 0 NA sur 999 lignes dans les deux cas.
- Valeurs observées :
  - premium : RVN = 1,5 (rangs 3,4,6,7,5,1,2,8 ; N = 63), p exacte = 18964/40320 = **0,4703373**, p Monte-Carlo = 0,49 (err 0,027) ;
  - premium_interieur : RVN = 2,357 (N = 99), p Monte-Carlo V3b = **0,526** (err 0,028) ; p exacte non attribuée (elle vaudrait 0,6121).

## 1.12 Pertinence à T = 8 (`\Pertinence`)
- **Ce qui est établi sans simulation** (*vérifié*) : la granularité, la p_min, la taille exacte à π̂ constant, et l'absence d'hypothèse de forme. Le niveau est exact sous **toute** loi i.i.d. continue. Le « 0,093 sous t(3) » de la revue n'est donc qu'un bruit Monte-Carlo autour de 0,0961 (R = 3 000, écart-type 0,005) ; je trouve 0,098 à R = 20 000.
- **La mesure du 15/10 ne suffit pas.**
  - Elle porte sur des séries brutes i.i.d. ou AR(1), avec la p exacte seule : pas de résidus réajustés, pas de régime π̂ variable, pas de p Monte-Carlo.
  - Sa sortie `sim_bloc3.out` **n'est pas versionnée** (`git ls-files` : seul `sim_bloc3.R`), alors que le README des mesures la dit conservée.
  - Le README impose de reprendre toute mesure dans `tests/` avant citation dans le `.tex` (règle de #164).
  - Ses chiffres sont reproductibles (*vérifié*, `puis.R`, R = 20 000) : ρ = 0,5 : 0,233 (revue 0,224) ; ρ = 0,9 : 0,457 (0,456) ; tendance 2σ : 0,226 (0,233) ; rupture : 0,364 (0,367).
  - Résultat exact utile : sur l'événement {π̂ constant} avec un vrai π_t constant, rangs(z) = rangs(ε), donc la puissance de la ligne y **est** celle de Bartels sur la série d'innovations. La mesure du 15/10 vaut ainsi pour la part π̂ constant d'un jeu de type J1 si les alternatives sont additives en ε (*hypothèse* sur la définition du volet B), et pour rien d'autre.
- **Recommandation (Q-S10-5 (a)).** Après l'étape 5, reprendre sur le moteur modifié le protocole de #379, volet B :
  - même script (`tests/puissance_t8.R`, *hypothèse* à confirmer par la session), J1 et J2, points N, A (ρ = 0,5), T (D = 2) et R (t₀ = 4, Δ = 2), R = 300, B = 999, mêmes graines ;
  - restituer : taux de rejet des lignes Bartels, suites et DW (p retenue < α, α ∈ {0,10 ; 0,05}), IC de Clopper-Pearson, test de McNemar apparié Bartels contre suites et Bartels contre DW, répartition par nature de p (exacte ou Monte-Carlo) et par régime δ̂*, et nouvelles p des familles E. et LC ;
  - y joindre une référence idéalisée bon marché (fonctions du moteur sur séries i.i.d. et AR(1), part π̂ constant).
  - Coût : environ 27 000 s de calcul cumulé pour #379 en lognormale, soit de l'ordre de 2 h d'horloge sur 4 processus. Pré-vol, et M42 (b) au-delà de 2 h : accord exprès.
- **Verdict de pertinence** : **à compléter**. Le test est fondé et opérant, avec une p fine et sans hypothèse de forme. Sa puissance face à DW et aux suites dans le moteur n'est pas encore mesurée.

## 1.13 Puissances de #379
- **E. et LC deviennent historiques.** Elles décrivent la procédure au md5 `c7b767f5…`, composition des familles sans Bartels. Elles restent vraies, datées, comme constats de cette procédure.
- **B., D. et F. restent à jour** : composition inchangée, `stats_boot` identique, d'après le § 1.11 et sous réserve de l'acceptation à l'étape 4.
- Les puissances Merz-Wüthrich (#379 et #494) ne sont pas touchées.
- Si Q-S10-5 (a) est retenue, les lignes E. et LC sont remesurées ; sinon `docwriter` date les phrases (étape 8).

## 1.14 Bibliographie
- R. Bartels (1982), « The rank version of von Neumann's ratio test for randomness », *JASA* 77(377), p. 40-46, DOI 10.1080/01621459.1982.10477764.
  - **Non vérifié sur pièce.** Coordonnées concordantes dans des sources secondaires : recherche du 15/10 (`bloc-3.md`, l. 108), `docs/references/inventaire-non-relu.md` l. 127 (« aucune tentative consignée »), recherche de ce jour (documentation des paquets R randtests, lawstat, trend, DescTools et MathWorld).
  - Tentative de ce jour : `www.tandfonline.com` et `search.r-project.org` sont hors du réseau autorisé de la session.
  - Je n'attribue au papier ni la formule de variance, ni des tables exactes pour n ≤ 10, ni une approximation bêta, ni les alternatives unilatérales.
  - Le moteur n'a besoin que de la définition de RVN : la p exacte est autoportée, et la variance, vérifiée par énumération, n'est pas utilisée.
- von Neumann (1941) : non vérifié, à ne pas citer sans pièce.

## 1.15 Complément ou remplacement
- **Complément** (Q-S10-1 (a)).
  - Les suites restent opérantes à α = 0,10 (p_min = 4/70 = 0,0571). Leur alternative est distincte : sensibilité à la rupture, 0,509 contre 0,367 pour Bartels d'après la revue, mesure hors moteur.
  - L'ADR 0001 écarte le retrait (« la trace de l'examen disparaîtrait ») et classe test et diagnostic sur l'atteignabilité, jamais sur une puissance estimée (annotation du 15/10).
  - Un remplacement demanderait un amendement de l'ADR 0001 (PM-4).
  - La multiplicité ajoutée est prise en charge par la lecture conjointe (minP).

## 1.16 Ce qui, dans cette spécification, conditionnerait l'extension à Merz-Wüthrich (non tranché, consultation Fable de Q-79-3)
- `stat_bartels(v)` et `bartels_p_min(T)` sont génériques (vecteur et ordre fournis par l'appelant). La loi exacte est bornée à T ≤ 9 : au-delà, sur des résidus de Mack bien plus nombreux, p Monte-Carlo seule.
- L'ordre des résidus de Mack (calendaire, accident, développement) n'est pas défini ici.
- La loi exacte ne s'appliquerait pas, même en petite taille : les résidus de Mack ne sont pas échangeables (contraintes de colonne, comme pour SW, #245).
- L'entrée irait dans `MW_CATALOGUE_MC`, avec son propre plancher d'ex æquo. La p_min serait celle de la « loi de référence échangeable », comme pour les suites sur résidus de Mack (#312).
- Toute extension change les références `reserve2` (PM-1).

# 2. Avis sur #386

- **Question 3 : oui, la loi conditionnelle au régime intérieur est la bonne référence** (*raisonnement* ; aucun théorème à T = 8).
  - La courbe observée est z(Y ; θ̂(Y)), calculée sur des données dont l'estimation tombe à l'intérieur. À l'intérieur, la condition de Kuhn-Tucker en δ est active et impose aux z une contrainte de plus, qui manque au bord (ADR 0014, Contexte).
  - Chaque z* conditionnel est z(Y* ; θ̂(Y*)) avec δ̂** **lui aussi réestimé et intérieur** : même procédure, même événement.
  - Le réajustement n'est donc pas une objection : c'est ce qui rend la comparaison homogène (Atkinson, `refit = TRUE`). L'incohérente serait la variante « δ fixé », abandonnée par #175.
  - Le conditionnement porte sur le régime, partition où la structure des contraintes change, et non sur δ̂** = δ̂.
  - Réserves : le régime n'est pas ancillaire ; Cox (1958) et Buehler (1959) ne fondent que le principe ; la calibration conditionnelle de l'enveloppe n'est mesurée par rien.
  - Argument décisif : **cohérence avec V3h**. À δ̂ intérieur, les p Monte-Carlo de la même page sont conditionnelles ; une bande marginale seule ne représente pas la même référence.
- **Mesure** (*vérifiée*, `env386.R`, réplique du flux V3b gardant les z*, `stats_boot` et `z_boot` reproduits à 1e-6 près). Sur `premium_interieur`, conditionnelle (999 lignes = 203 V1 + 796 flux) contre inconditionnelle :
  - **QQ-plot** : k* = 7 dans les deux cas ; taux 0,0951 contre 0,0901 ; largeur moyenne de la bande simultanée **1,239 contre 1,343 (−7,7 %)** ; extrêmes −2,058 / 2,226 contre −2,314 / 2,450 ; courbe observée dans les deux bandes, ponctuelle et simultanée ; rangs ponctuels min / max 0,076 / 0,914 contre 0,099 / 0,836.
  - **Dispersion-niveau** : k* = 7 dans les deux cas ; courbe observée dans les deux bandes simultanées. Elle sort de la bande ponctuelle conditionnelle en un point, x = 300 (borne basse 0,291 contre 0,131), ce qui n'est pas un signal.
  - **Lecture inchangée sur le seul cas intérieur de référence.** La bande est systématiquement plus étroite, dans le sens du conservatisme de V1 à l'intérieur (#175, #229).
  - Le constat d'octobre (exclusion en x = 300) reposait sur les seules 203 lignes V1 avec k* = 2 ; il ne se reproduit pas avec 999 lignes et la règle (4.17).
- **Retenir (Q-S10-6 (a)), sous ces conditions.**
  - Champ nouveau : z* des tirages **acceptés** de V3b, alignés ligne à ligne sur `stats_boot` (V1 intérieurs par b croissant, puis flux). Ce sont les `f$z` déjà calculés, sans tirage ni calcul nouveau. NULL avec motif sous V1 (motif de `motif_v1`). La forme exacte est arrêtée en 3a (Fable).
  - Annotation de l'ADR 0014 avant tout code : le levier P1 dit « ni z* ».
  - Mêmes fonctions `engine_enveloppe_qq()` et `engine_enveloppe_spread()`, mêmes seuils (`ENVELOPPE_QQ_B_MIN` = 20, `ENVELOPPE_QQ_B_MIN_SIM` = 500), aucune constante nouvelle.
  - **Régime rare** : moins de 20 retenus, aucune bande ; de 20 à 499, bande ponctuelle seule. Entre 20 et 49, la p Monte-Carlo manque (`MOTIF_MC_REGIME_RARE`) alors qu'une bande ponctuelle grossière existe : acceptable pour une aide graphique, à signaler en 3a.
  - Tracé **en regard**, la bande inconditionnelle étant gardée (Q-D1-Fn-3). La bande conditionnelle est libellée « conditionnelle au régime intérieur de δ̂ (référence des p Monte-Carlo) ». Aucune p-value, aucun verdict, aucun σ_USP (ADR 0001).
- **Option (b), fermer avec motif** : loi de référence juste en principe, mais apport nul sur la lecture du seul cas mesuré, pour le coût d'un contrat partagé, d'une annotation d'ADR, d'une consultation Fable et d'un passage d'`app-review`. Défendable, non recommandée.

# 3. Questions pour le mainteneur (PM-1)

- **Q-S10-1 — Complément ou remplacement.** (a) complément : la ligne des suites reste, ADR 0001 inchangé. (b) remplacement de la ligne des suites sur z : amendement de l'ADR 0001, PM-4. **Recommandation : (a).**
- **Q-S10-2 — Bases.** (a) z seule. (b) z et u (`Bartelsr`, diagnostic R15 à π̂ constant). **Recommandation : (a)** (doublon exact à π̂ constant, cible confuse à π̂ variable, multiplicité).
- **Q-S10-3 — Sens.** (a) bilatéral, doublement (M8, comme DW et les suites). (b) unilatéral, tendance ou ρ > 0. **Recommandation : (a).**
- **Q-S10-4 — Domaine de la loi exacte.** (a) T ≤ `T_MAX_ENUM_PERMUTATION` = 9, Monte-Carlo au-delà. (b) programmation dynamique jusqu'à T = 12, avec une constante nouvelle. **Recommandation : (a).**
- **Q-S10-5 — Mesure de pertinence.** (a) reprise du protocole de #379 (volet B) sur le moteur modifié, avec référence idéalisée, ajoutée au plan entre les étapes 5 et 8 (M42). (b) référence idéalisée seule (part π̂ constant, quelques minutes). (c) aucune mesure : `\Pertinence` sans puissance. **Recommandation : (a)** ; à défaut (b). (c) laisserait la question qu'un relecteur posera.
- **Q-S10-6 — #386.** (a) retenir aux conditions du § 2. (b) fermer `not planned` avec le motif du § 2. **Recommandation : (a).** La consultation Fable de 3a n'a lieu que si (a).

Je considère l'ex æquo (§ 1.4) et l'absence de p non simulée (§ 1.6) comme des choix de spécification, que le mainteneur peut renverser à PM-1.

# 4. Critères d'acceptation chiffrables

## Étape 4 (#48)
1. **Loi.**
   - À T = 8 : 147 numérateurs distincts, effectif total 40320, N = 7 compté 2 fois, N = 161 compté 2 fois, E[RVN] = 2, Var = 0,401361.
   - Égalité des effectifs avec une énumération brute par `engine_permutations(T)` pour T = 5 à 8.
   - *Cas négatif exécuté* : une loi altérée (un ordre retiré) fait échouer la comparaison. Garde contre la comparaison vide : longueurs supérieures à 0 et noms présents.
2. **p exacte.**
   - 1:8 et 8:1 → RVN = 7/42, p = 4/40320 = 9,920635e-5 ; (4,6,2,8,1,7,3,5) → N = 161, p = 9,920635e-5 ; (1,8,2,7,3,6,4,5) → N = 140, p = 0,03055556 ; (2,1,4,3,6,5,8,7) → N = 31, p = 0,04126984 ; p = 1 seulement en N = 84.
   - Ex æquo dans z → p exacte et p_min NA ; T = 10 → p exacte NA.
3. **p_min.** `bartels_p_min(T)` = 4/T! pour T = 5 à 10 (1/30 … 1,102e-6) ; ligne non inopérante à α = 0,10 et 0,05 sur les cinq cas.
4. **Invariance (risque 1)**, sur les **sept** références, avec le catalogue sans l'entrée substitué dans `environment(run_engine)` (ADR 0016) :
   - `stats_boot[, anciennes]`, `z_boot`, `p_mc_regime`, `p_mc[anciennes]`, `B_effectif[anciennes]` et `sigma_boot` identical() ;
   - colonne Bartels sans NA.
   - *Cas négatif exécuté* : une entrée qui lève une erreur sur une réplication désignée fait échouer ce contrôle.
5. **Aléa.** `.Random.seed` identique avant et après l'évaluation de l'entrée sur un contexte. *Cas négatif* : une entrée qui appelle `runif(1)` est détectée.
6. **Valeurs.**
   - premium, premium_net, premium_ii6 et reserve1 : RVN = 1,5, p exacte = 0,4703373 retenue, verdict OK.
   - premium_interieur : p exacte NA, p Monte-Carlo = 0,526 (± 1 granularité bilatérale), nature conditionnelle au régime, verdict OK.
   - Atomes de la colonne Bartels : chaque valeur × 42 est entière à 1e-9 près à T = 8.
7. **Familles.** E. contient « Bartels » parmi ses membres ; p de E. et de LC conformes au § 1.10 (± 1/(B_eff + 1)) ; lignes de famille B., D. et F. identical().
8. **Lignes existantes.** Comparées par clé (famille, test), tous champs identical() hors index et hors lignes de lecture conjointe E. et LC ; `reserve2` et `reserve2_trapeze` entièrement identiques ; σ_USP identiques.
9. **Concordance.** `fonction = "stat_bartels"` existe ; `concordance_doc_moteur.R --strict` à 0 (M32 sinon) ; batteries vertes sous `LC_ALL=C.UTF-8`.

## Étape 6 (#386)
1. **Champs existants** identical() sur les sept références : tout `bootstrap`, `qq_enveloppe`, `spread_enveloppe` et les colonnes de `qqnorm`.
2. **Alignement.**
   - Sous V3b, le nombre de lignes du champ nouveau vaut `p_mc_regime$retenus` (999 sur premium_interieur).
   - Pour chaque ligne i, `stat_dw(Zc[i, ])`, `test_runs(Zc[i, ])$stat` et `stat_bartels(Zc[i, ])` sont identical() à `stats_boot[i, c("DW", "Runs", "Bartels")]`.
   - *Cas négatif exécuté* : deux lignes permutées font échouer le contrôle.
3. **Sous V1** (quatre cas à δ̂ = 1) : champ nouveau NULL ou motif selon la forme de 3a ; enveloppes conditionnelles absentes, avec motif.
4. **premium_interieur, valeurs attendues** (réplique indépendante) :
   - QQ conditionnel : B_eff 999, k 7, taux 0,0951, largeur simultanée moyenne 1,239 ;
   - dispersion-niveau conditionnel : B_eff 999, k 7 ;
   - bandes **non** identiques aux inconditionnelles (cas négatif contre un repli silencieux).
5. **Régime rare.**
   - Matrice de 499 lignes → bande ponctuelle seule, motif `b_min_sim` ; 19 lignes → aucune bande, motif `b_min`.
   - Bout en bout : premium_interieur à B = 99 → 99 retenus → bande ponctuelle conditionnelle seule.
6. **Aucun tirage nouveau** : `p_mc_regime$tirages` et `rejets_flux` identiques ; références existantes inchangées (PM-3 sinon).

# 5. Constats hors périmètre (ADR 0018, rapportés sans filtre)

- **`docs/revues/20261015-pertinence-tests-graphiques/mesures/README.md`, l. 21.** La ligne dit la sortie `sim_bloc3.out` « conservée » ; elle n'est pas versionnée (`git ls-files`). Le commentaire d'`actuary` sur #48 la cite. Critère : **aucun** (ce fichier n'entre pas dans le périmètre d'E5 ; aucun effet sur le moteur). Mineur.
- **`CONTEXT.md` l. 40-41, « Enveloppe du QQ-plot ».** L'entrée décrit encore la règle antérieure à #385 : sortie stricte, « k* = 8 sur premium », niveau voisin de 88 à 89 %. Après #385 : règle (4.17), k* = 7, 90,5 % hors échantillon (commentaire du moteur l. 12616-12645). Elle ignore aussi la bande de #306. Critère : **aucun** (`CONTEXT.md` hors de la liste d'E5). Mineur ; à corriger par `architect` à l'étape 3b, puisque #386 touche cette entrée.
- **`CONTEXT.md` l. 116, « P-value exacte ».** La phrase « ce qui n'est vrai qu'à π̂_t constant » peut se lire comme « π̂ constant entraîne l'échangeabilité ». L'effet de sélection par le régime à volumes variables (§ 1.5) n'y figure pas ; le `.tex` (l. 7429-7430) est exact. Critère : **aucun**. Mineur ; quantifié pour Bartels par Q-S10-5 (a).

# 6. Retour

- **Statut : `partiel`.** Il manque la vérification sur pièce de Bartels (1982), hôte bloqué, et la mesure de puissance sur la fonction du moteur, recommandée et non faite.
- **Résultat.**
  - #48 : spécifié ; test **pertinent, à compléter** (puissance moteur), en complément, sur z seule, bilatéral, p exacte à π̂ constant et T ≤ 9 sans ex æquo, p Monte-Carlo sinon, sans p non simulée, p_min = 4/T!, membre de E. et de LC.
  - #386 : à retenir ; la loi conditionnelle est la bonne référence.
- **Preuves.**
  - *Vérifiées* : loi exacte de RVN pour T = 4 à 10 (programmation dynamique recoupée par énumération brute) ; p_min = 4/T! (démonstration et calcul) ; tailles exactes 0,09613 et 0,04702 ; qualité de l'approximation normale (`approx.R`) ; invariance V1 et V3b sur premium et premium_interieur (`inval.R`) ; prévisions des verdicts et des p de E. et LC (`verd2.R`, `fam.R`, harnais contrôlé sur les références) ; enveloppes conditionnelles sur premium_interieur (`env386.R`) ; reproduction des puissances de la revue du 15/10 (`puis.R`) ; lecture de l'ADR 0014, de `usp_bootstrap()`, d'`engine_p_famille()` et des fonctions d'enveloppe.
  - *Hypothèses* : effet de sélection du régime sur l'exactitude, jugé faible mais non mesuré pour Bartels ; alternatives du volet B additives en ε ; script de #379 = `tests/puissance_t8.R` ; coût de l'ordre de 2 h ; la ligne sur u_t mêlerait hétéroscédasticité et ordre (non mesuré).
  - *Non vérifiés* : contenu et coordonnées de Bartels (1982) sur pièce ; von Neumann (1941) ; calibration conditionnelle des enveloppes à T = 8.
- **Informations manquantes.** Le PDF de Bartels (1982) : Taylor & Francis ou JSTOR, ou fourni par le mainteneur. `www.tandfonline.com` doit être autorisé dans le réseau de la session pour un nouvel essai.
- **Décisions non résolues** (mainteneur, PM-1) : Q-S10-1 à Q-S10-6 ; périmètre Merz-Wüthrich (consultation Fable de Q-79-3) ; forme du champ de #386 (étape 3a).
- **Critères déclenchés** (routage, § 4) : changement de résultat (verdicts ajoutés, visa du mainteneur ; p de E. et LC, `actuary`) ; contrats partagés (`USP_CATALOGUE_MC`, `add()`, objet `bootstrap` et `plots_data`) ; annotation de l'ADR 0014 (#386) ; validité à T = 8 qu'aucun résultat exact ne tranche (effet de sélection du régime et puissance dans le moteur, que seule une simulation tranche) ; source primaire inaccessible. Aucun désaccord avec `audit` ni avec un ADR.
- **Constats hors périmètre** : trois, critère « aucun » (§ 5).
- **Prochaine action recommandée.** La session verse cet avis et la consultation Fable de Q-79-3 dans `docs/revues/20261128-s10-bartels-enveloppes/`, puis soumet Q-S10-1 à Q-S10-6 au mainteneur (PM-1). Si Q-S10-5 (a) est retenue, `architect` insère la mesure dans le plan avec son pré-vol (M42).

Sources (recherche web, secondaires, sans valeur de vérification sur pièce) : documentation des paquets R randtests (`bartels.rank.test`), trend (`bartels.test`), lawstat (`bartels.test`), DescTools (`BartelsRankTest`) ; MathWorld, « Bartels Rank Test ».
