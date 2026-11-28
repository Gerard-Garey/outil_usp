*Rédigé par l'agent actuary (IA).* S10, lecture de la mesure de Q-S10-5 (a) (mode `--familles` de `tests/puissance_t8.R`, #48). Fiche `actuary`, 28/11/2026. Avis versé intégralement par la session.

# Avis actuary : lecture de la mesure de Q-S10-5 (a), puissance de Bartels, des suites, de DW, de E. et de LC à T = 8

Date : 28/11/2026. Je n'ai rien écrit dans le dépôt ni sur GitHub.

## Synthèse

- **Campagne valide.** C1 (467/467), C2 (37/300 et 13/300) et pf0ok (2400/2400) sont confirmés par mon recalcul sur le brut. Un contrôle de plus, fait par moi et non par le script, la renforce : réplication par réplication, la p de E. et de LC sans Bartels (`pf0`) est identique à la p de E. et de LC de la mesure de #379. Les p de B., D., F. et les 31 anciennes colonnes `pmc:` sont identiques elles aussi.
- **Bartels.** La ligne est distinguée du niveau dans les six cellules (2 jeux × 3 alternatives). Sa puissance est **faible** : 0,19 à 0,33 à α = 0,10.
  - Face à DW : elle n'en est pas distinguée dans 4 cellules sur 6 et elle est moins puissante dans 2 cellules (J1, AR(1) et rupture).
  - Face aux suites : elle est moins puissante sous rupture. Sous AR(1) et tendance, elle rejette plus souvent, mais la mesure ne sépare pas cet avantage de l'écart de taille (0,0961 contre 0,0571).
- **E. et LC.** L'ajout de Bartels ne change pas de façon détectable la puissance de E. Il y a une seule exception nominale, non robuste à la multiplicité. Pour LC, l'écart de puissance est **majoré par 0,043 dans chaque cellule** (borne à 95 % par cellule).
- **Libellé de #386 entre 20 et 49 tirages retenus** : mineur, critère ADR 0018 « aucun », à écarter.
- **Verdict de pertinence de Bartels : pertinent comme complément, puissance faible à T = 8, aucun gain mesuré pour la lecture conjointe.** Ses apports propres sont un niveau exact sans hypothèse de forme et l'opérance à α = 0,05, là où les suites sont inopérantes à π̂ constant.

## 0. Sources lues et commandes exécutées

- **Lu**
  - `docs/tableaux/20261128-issue48-familles-ln.md` en entier (T0, F1 à F6 sur J1 et J2, contrôles d'intégrité) et le brut `-brut.tsv` (2400 lignes, md5 `1f7769ab…`, égal à celui du T0).
  - Mes avis `actuary-protocole-mesure-q-s10-5.md`, `actuary-specification-etape-2.md` (§ 1.5, 1.10, 1.12, 1.13, 2) et `actuary-etape-5-validation-protocole.md` (§ 2.3), ainsi que `synthese.md`.
  - Lignes E. et LC de `docs/tableaux/20261127-issue379-familles-ln.md`.
  - Dans `R/engine.R` : `dw_p_exacte()` (l. 2919), `test_runs()`, `runs_p_exacte()`, `runs_p_min()` (l. 3051-3193), `MOTIF_MC_REGIME_RARE` (l. 4805), la substitution du motif (l. 6020-6045), `B_MIN_DEGENERESCENCE` = 50 (l. 4788), `ENVELOPPE_QQ_B_MIN` = 20 et `_SIM` = 500 (l. 12872-12873), `engine_enveloppes_regime()` (l. 13108), `B_MIN_USAGE` = 99 (l. 297).
  - Dans `R/display_helpers.R` : l. 1071-1157 (`.LIB_LOI_COND`, `.cond_sous_titre()`).
  - Logique de reprise des tranches de `tests/puissance_t8.R` (l. 1936-2050, contexte `CTX_FAM`).
  - `git diff 89177c7 HEAD -- R/engine.R`, lignes hors commentaires.
  - ADR 0018, tableau des critères.
  - `docs/latex/doc_tests_usp.tex`, l. 19636-19663 (puissance des lignes de lecture conjointe, #379).
- **Exécuté** (R 4.3.3, `LC_ALL=C.UTF-8`). Scripts dans le scratchpad de la session (non versés) :
  - `lire.R` : C1, C2, identité de pid entre jeux, IC, tests binomiaux ;
  - `x379.R` : brut de #48 contre brut de #379, réplication par réplication ;
  - `f3.R` : recomptage de F3 et F6 ;
  - `borne.R` : bornes des écarts appariés, recouvrement Bartels / DW ;
  - `sel.R` : association entre le régime et le rejet de la p idéalisée, p Monte-Carlo des suites sous 0,05.

## 1. La mesure confirme-t-elle tailles et cohérence ? Rien n'invalide-t-il la campagne ?

**Oui pour les deux questions, et rien n'invalide la campagne.**

- **C1 (vérifié, recalculé).** Sur J1 à δ̂* = 1 exactement, il y a 467 réplications, soit 142 + 143 + 102 + 80 aux points N, A, T et R (tableau F2).
  - Bartels et suites : `pr` = `pid` sur 467/467, écart nul. DW : écart maximal 1,35e-14.
  - La nature est exacte sur ces 467 réplications et nulle part ailleurs sur J1 (table des natures : 467 exactes).
  - C'est l'identité démontrée au § 2.3 de l'avis de l'étape 5 (à π_t constant, rangs(z) = rangs(ε'_b)) : la ligne du moteur calcule bien la p exacte attendue.
- **C2 (vérifié).** La référence idéalisée de Bartels au point N rejette 37/300 à 0,10 et 13/300 à 0,05, sur J1 comme sur J2.
  - IC de Clopper-Pearson à 95 % : [0,088 ; 0,166] et [0,023 ; 0,073]. Ils contiennent les tailles exactes 0,09613 et 0,04702, comme les IC à 99,9 % du tableau.
  - Tests binomiaux contre la taille exacte : p = 0,116 et 0,891.
  - `pid:Bartels`, `pid:Runs` et `pid:DW` sont identiques entre J1 et J2, b par b, **aux quatre points** et pas seulement au point N, comme attendu puisque ε'_b ne dépend pas du jeu. L'amendement (b) de mon avis sur le protocole est donc tenu.
- **pf0ok (vérifié).** `pf0ok` = OK et `pf0n` = 2 sur les 2400 réplications.
- **Contrôle supplémentaire (vérifié par moi, hors du script).** J'ai fusionné le brut de #48 et celui de #379 sur (jeu, point, b), 2400 lignes. Sont identiques sur 2400/2400 :
  - `pf0:E.` et `pf:E.` de #379 ;
  - `pf0:LC` et `pf:LC` de #379 ;
  - `pf:B.`, `pf:D.` et `pf:F.` ;
  - les 31 colonnes `pmc:` antérieures à #48 ;
  - le régime.

  Ce contrôle confirme par la mesure l'invariance du § 1.11 de la spécification : Bartels ne consomme aucun aléa et n'écarte aucune réplication. Le McNemar « avec contre sans Bartels » de F6 compare donc bien la procédure actuelle à celle de #379.
- **Intégrité de la reprise par segments (vérifié par lecture).** Une tranche n'est relue que si son contexte est identique : B, graines, générateur, commit, empreintes md5, plateforme. Sinon `refus_tranche()` s'applique. Les 240 tranches viennent donc du même code (`89177c7`, `R/engine.R` md5 `af45a876…`).
- **Moteur de la mesure et moteur de HEAD (vérifié par lecture du diff).** Le moteur de HEAD diffère de celui de la mesure (md5 `a8832589…`) par l'étape 6a (#386). Le diff hors commentaires se limite au stockage de `zb`, déjà calculé, dans `z_boot_regime`, et à `engine_enveloppes_regime()`. Aucun tirage, aucune p, aucun verdict n'est touché. Les taux mesurés valent donc pour les tests de HEAD par construction. Je n'ai pas réexécuté la mesure sur HEAD.
- **Réserve de lecture, et non d'invalidité.** La matrice e est commune à tous les points et aux deux jeux. L'échantillon des 300 séries d'innovations a, pour Bartels, un taux de rejet idéalisé de 0,123 au lieu de 0,096. Tous les taux du point N héritent de cet aléa d'échantillonnage (fonction de R). C'est pourquoi les comparaisons au niveau doivent passer par le McNemar apparié contre N, comme le font les tableaux, et non par l'écart au nominal.

## 2. Ce que disent F3 à F6 et C3

### 2.1 Précision

- **Deux erreurs distinctes.**
  - Erreur d'échantillonnage des taux (fonction de R = 300) : demi-largeur de l'IC à 95 % au plus 0,057.
  - Erreur Monte-Carlo de chaque p (fonction de B = 999) : elle **fait partie de la procédure mesurée**. Le taux est celui de la procédure à B fini, non une puissance à B infini.
- **Multiplicité.** Les McNemar de F3 à F6 sont plusieurs dizaines et ne sont pas corrigés. Une p isolée près de 0,05 n'est pas confirmatoire.
- **Non-significativité.** Un McNemar non significatif ne vaut jamais équivalence.

### 2.2 Ligne de Bartels (F3)

| α = 0,10 | N | A (ρ = 0,5) | T (D = 2) | R (t₀ = 4, Δ = 2) |
|---|---|---|---|---|
| J1 | 0,123 | 0,223 [0,177 ; 0,275] | 0,230 [0,184 ; 0,282] | 0,330 [0,277 ; 0,386] |
| J2 | 0,117 | 0,243 [0,196 ; 0,296] | 0,190 [0,147 ; 0,239] | 0,333 [0,280 ; 0,390] |

- **Effet réel.** La ligne est distinguée du niveau dans les 6 cellules :
  - à 0,10, McNemar ≤ 0,0082 ;
  - à 0,05, McNemar ≤ 0,0385 (J2, T, limite).
- **Puissance faible partout.** La borne haute de l'IC est inférieure à 0,5 (au plus 0,390). L'excès sur N va de +0,07 à +0,22 à 0,10.
- **Inopérance.** Aucune ligne inopérante, ni pour Bartels ni pour les suites ou DW (`inop` = 0 sur 2400).
- **Niveau au point N.** 0,123 et 0,117 à 0,10 ; 0,040 et 0,060 à 0,05. Ces taux sont compatibles avec les tailles exactes. L'écart à 0,10 est de même ampleur que celui de la p idéalisée sur les mêmes séries (37/300) : il vient de l'échantillon e_b, non du moteur.

### 2.3 Bartels face à DW (F3, F4)

- **J1.** DW rejette plus souvent sous AR(1) (0,290 contre 0,223, n01/n10 = 15/35, p = 0,0066) et sous rupture (0,380 contre 0,330, 14/29, p = 0,0315). Sous tendance, ils ne sont pas distingués (p = 0,36).
- **J2.** Aucune distinction (A : 16/17 ; T : 19/18 ; R : 26/22).
- **Fort recouvrement (vérifié).** À 0,10 sous A sur J1, 52 des 67 rejets de Bartels sont aussi des rejets de DW. Sous R sur J1, c'est 85 sur 99.
- **Lecture.** Rien n'établit que Bartels apporte une puissance propre face à DW sur ces alternatives. Rien n'établit non plus qu'ils soient équivalents : les paires discordantes (33 à 50) laissent un écart possible de plusieurs points.
- **Rappel de nature.** La p exacte de DW (`dw_p_exacte()`, Imhof) est exacte sous la normalité. Celle de Bartels est exacte sous toute loi i.i.d. continue (premier fondement de l'ADR 0002). C'est un apport de Bartels qui ne relève pas de la puissance.

### 2.4 Bartels face aux suites (F3, F4)

- **Rupture.** Les suites rejettent plus souvent : 0,427 contre 0,330 (J1, p = 0,0019) et 0,417 contre 0,333 (J2, p = 0,0115). Ce constat est robuste à l'écart de taille, qui joue en sens inverse.
- **AR(1) et tendance, à 0,10.** Bartels rejette plus souvent (p de 5,6e-6 à 9,4e-4). **Mais il rejette aussi plus souvent au point N** (J1 : 37 contre 17, p = 0,0012 ; J2 : 35 contre 21, p = 0,024).
  - Les tailles atteintes diffèrent par construction : 0,0961 pour Bartels contre 4/70 = 0,0571 pour les suites. À T = 8 et n1 = n2 = 4, les p exactes atteignables des suites sont 1, 52/70, 16/70 et 4/70 (`runs_p_exacte()`).
  - En excès sur N, Bartels garde un avantage (J1 A : +0,100 contre +0,060 ; J2 A : +0,127 contre +0,047). Cette mesure ne permet pas de séparer cet avantage de l'écart de taille : aucune comparaison à taille égale n'est possible avec la loi discrète des suites.
- **À 0,05, la comparaison est dégénérée** (déclaré en F4).
  - Les suites ne rejettent qu'en p Monte-Carlo, et leurs p sous 0,05 vont de 0,014 à 0,048 (médiane 0,044 ; `sel.R`).
  - Ces rejets (au plus 21/300) ne mesurent pas une puissance de la loi exacte. Ils viennent de l'erreur Monte-Carlo autour de l'atome 4/70 et d'une loi de référence à π̂ variable distincte de la loi de permutation. La mesure ne sépare pas les deux causes.

### 2.5 Moteur contre référence idéalisée (F5)

- **J1.** Aucune différence n'est détectée (McNemar ≥ 0,0625, hors suites à 0,05, dégénéré). Sur la part exacte, l'égalité est démontrée par C1.
- **J2 (π_t variable dans le modèle générateur)** :
  - DW du moteur rejette moins que la p exacte sur les innovations dans les 6 cellules sous alternative, par exemple tendance à 0,10 : 0,187 contre 0,253 (p = 0,0003) ;
  - Bartels rejette moins dans 4 cellules sur 6 (A 0,05 ; T 0,10 et 0,05 ; R 0,05), les écarts étant plus petits.

  Ces écarts mesurent ensemble le prix du réajustement, du régime et de B fini. La mesure ne les sépare pas, et le mécanisme du moindre coût pour Bartels n'est pas établi.
- **Corroboration (vérifiée par comparaison).** Les taux idéalisés de Bartels (A 0,237 ; T 0,227 ; R 0,347) recoupent la reproduction de la revue du 15/10 du § 1.12 de la spécification (0,233 ; 0,226 ; 0,364), à l'intérieur des IC. L'identité des définitions d'alternatives est une *hypothèse* que ce recoupement rend plausible.

### 2.6 Ventilations par nature et par régime, et C3

- **Ventilations.** Les taux par nature (exacte, V1, V3b) et par régime δ̂* sont **conditionnels à un événement corrélé à l'alternative**. Sous T sur J1, par exemple, le régime au bord 0 passe de 146 à 183 réplications. Ils ne se lisent pas comme la puissance de la p exacte contre celle de la p Monte-Carlo.
- **C3 (point N, nature exacte)** :
  - J1 : 18/142 = 0,127, IC 95 % [0,077 ; 0,193] ;
  - J2 : 7/105 = 0,067, [0,027 ; 0,133] ;
  - les deux sont compatibles avec 0,0961.
- **Complément (vérifié, `sel.R`).** Dans le même échantillon e_b, le taux de rejet de la p idéalisée ne diffère pas entre réplications au régime exact et les autres :
  - J1 : 18/142 contre 19/158, Fisher p = 0,86 ;
  - J2 : 11/105 contre 26/195, Fisher p = 0,58.

  Aucun effet de sélection par le régime δ̂* = 1 n'est détecté. Ces effectifs ne détectent qu'un effet de l'ordre de 0,07 : **l'absence d'effet n'est pas établie**.
- **Sur J2, la part exacte du moteur rejette moins que pid** sur les mêmes réplications (7 contre 11 sur 105) : à π_t vrai variable, rangs(z) ≠ rangs(ε).

### 2.7 Famille E. (F1, F6)

- **Puissance avec Bartels, à 0,10** :
  - J1 : A 0,233 [0,187 ; 0,285], T 0,217, R 0,317 ;
  - J2 : A 0,227 [0,181 ; 0,278], T 0,190, R 0,333.

  Distinguée du niveau partout, faible partout.
- **Niveau** : 0,103 et 0,093 à 0,10 ; 0,057 et 0,060 à 0,05. Ce sont des p plug-in, non exactes.
- **Avec contre sans Bartels.** 15 comparaisons sur 16 ne sont pas significatives. Une seule l'est au seuil nominal : J2, A, 0,10, +0,047 (18/4, p = 0,0043). Elle n'est pas significative après une correction de Bonferroni sur les 16 comparaisons de E. (seuil 0,0031).
  - Les écarts observés vont de −0,010 à +0,047.
  - Comme |π01 − π10| ≤ π01 + π10, la borne haute de Clopper-Pearson de la part discordante majore l'écart de puissance. Pour E., elle vaut au plus 0,117 (J2, R, 0,10, 24 discordances), argument élémentaire (`borne.R`).
- **Lecture.** L'ajout ne produit aucun gain de puissance établi pour E. sur ces plans. C'est cohérent avec le recouvrement Bartels / DW et le prix du minP (avis de l'étape 5, § 1.2).

### 2.8 Ligne globale LC (F1, F6)

- **Puissance, à 0,10** : de 0,127 (T sur J2, non distinguée du niveau, McNemar 0,0595) à 0,397 (R sur J1), faible partout ailleurs.
- **Niveau** : 0,113 et 0,080 à 0,10 ; 0,060 et 0,047 à 0,05.
- **Avec contre sans Bartels.** Les discordances sont au plus de 6 sur 300 par cellule et les écarts observés vont de −0,010 à +0,007. **Dans chaque cellule, l'écart de puissance est majoré par 0,043** (borne haute de Clopper-Pearson à 95 % de la part discordante, par cellule et non simultanée). C'est une borne de confiance, et non un test d'équivalence à marge fixée d'avance.

### 2.9 Statut des chiffres de #379

- **E. et LC.** Les taux de #379 décrivent exactement la procédure sans Bartels : les comptes de F6 « sans Bartels » sont égaux à ceux de F1 de #379, et mon contrôle § 1 l'établit réplication par réplication. Ils restent vrais et datés, mais ne décrivent plus la procédure actuelle.
- **B., D. et F.** Les taux de #379 restent à jour : ils sont identiques.

## 3. Ce que la documentation (étape 8) peut écrire

**Cadre obligatoire de chaque phrase.** « Constat de simulation sous plan » : modèles ajustés à J1 et J2, alternatives du volet B, 300 réplications par point, B = 999, procédure complète du moteur à B fini, état du moteur consigné en tête de `docs/tableaux/20261128-issue48-familles-ln.md`, `tests/puissance_t8.R` mode `--familles`. Mesures hors du modèle réglementaire.

### 3.1 Formulations admissibles

1. *(fiche Bartels, `\Pertinence`)* « Taux de p retenue < α de la ligne à α = 0,10 (J1 / J2) : niveau 0,123 / 0,117 ; AR(1) à ρ = 0,5, 0,223 [0,177 ; 0,275] / 0,243 [0,196 ; 0,296] ; tendance de 2 écarts-types, 0,230 [0,184 ; 0,282] / 0,190 [0,147 ; 0,239] ; rupture de 2 écarts-types après l'année 4, 0,330 [0,277 ; 0,386] / 0,333 [0,280 ; 0,390]. La ligne est distinguée du niveau dans les six cellules (McNemar apparié), avec une puissance faible (borne haute de Clopper-Pearson sous 0,5). »
2. « Au point nul, le taux de la ligne est compatible avec la taille exacte (0,0961 et 0,0470) ; la p exacte calculée sur les mêmes séries d'innovations rejette 37 fois sur 300 à 0,10, et l'écart au nominal vient de l'échantillon des séries. »
3. « Sur J1, quand δ̂* = 1 exactement, la p retenue de la ligne est égale à la p exacte calculée sur les innovations (467 réplications sur 467). »
4. « Face à Durbin-Watson, la ligne rejette moins souvent sous AR(1) et sous rupture sur J1 (0,223 contre 0,290 ; 0,330 contre 0,380 ; McNemar apparié 0,0066 et 0,0315) et n'en est pas distinguée dans les quatre autres cellules ; cette absence de distinction ne vaut pas équivalence. »
5. « Sous rupture, la ligne des suites rejette plus souvent (0,427 contre 0,330 sur J1, 0,417 contre 0,333 sur J2). Sous AR(1) et tendance, Bartels rejette plus souvent que les suites, mais aussi au point nul : les tailles atteintes diffèrent (0,0961 contre 4/70 = 0,0571 à α = 0,10), et la mesure ne sépare pas l'écart de puissance de l'écart de taille. »
6. « À α = 0,05, la ligne de Bartels est opérante à π̂ constant (p_min = 4/8! ≈ 9,9·10⁻⁵), contrairement aux suites (p_min = 4/70) ; ses taux sous les alternatives vont de 0,107 à 0,233. »
7. *(niveau)* « Le niveau de la ligne est exact sous toute loi i.i.d. continue à π̂ constant ; celui de la p exacte de Durbin-Watson l'est sous la normalité. »
8. *(fiches E. et LC, remplace la phrase de #379, l. 19656-19663)* « Famille E., procédure avec Bartels, à 0,10 (J1 / J2), sous A : 0,233 [0,187 ; 0,285] / 0,227 [0,181 ; 0,278], faible ; ligne globale de 0,127 (T sur J2, non distinguée du niveau) à 0,397 (R sur J1). » Les chiffres de B. sous T et de F. sous R sont inchangés et restent tels quels.
9. « L'ajout de la ligne de Bartels ne modifie la décision de la famille E. que dans au plus 24 réplications sur 300 par cellule ; une seule différence est significative au seuil nominal (J2, AR(1), α = 0,10 : +0,047, McNemar 0,0043), sans correction pour les seize comparaisons. »
10. « Avec et sans la ligne de Bartels, la décision de la ligne globale diffère dans au plus 6 réplications sur 300 par cellule ; dans chaque cellule, la borne haute de Clopper-Pearson à 95 % de cette part, qui majore l'écart de puissance, vaut au plus 0,043. » La borne est un calcul élémentaire sur les comptes de F6. Si `docwriter` veut un chiffre issu de `tests/` (règle de #164), il cite les comptes n01/n10 de F6 et la session fait ajouter la borne au tableau.
11. « Les taux de E. et LC de la mesure du 27/11 (#379) décrivent la procédure sans Bartels ; les comptes « sans Bartels » de la présente mesure leur sont égaux (F6 contre F1). »
12. *(facultatif)* « Sur J2, la p retenue de Durbin-Watson rejette moins que la p exacte sur les innovations dans les six cellules sous alternative, celle de Bartels dans quatre ; prix du réajustement, du régime et de B fini, non séparés, mécanisme non établi. »

### 3.2 Formulations à éviter

- « Bartels est plus puissant que les suites », en général ou « contre la tendance ou l'autocorrélation » : l'écart est confondu avec l'écart de taille.
- « Bartels est aussi puissant que DW », « équivalent à DW » ou « redondant avec DW » : non établi, et DW est plus puissant dans deux cellules sur J1.
- « L'ajout de Bartels augmente (ou n'altère pas) la puissance de E. », sans la borne ni la réserve de multiplicité. Pour LC, « sans effet » n'est admissible qu'avec la phrase 10.
- Toute mention d'un niveau « exact » pour E. ou LC : leurs p sont plug-in.
- Lire les ventilations par nature ou par régime comme une puissance de la p exacte contre la p Monte-Carlo.
- Attribuer aux suites un pouvoir de rejet à 0,05 « en p exacte », ou lire leurs rejets à 0,05 comme une puissance.
- « La ligne de Bartels est sur-dimensionnée (0,123) ».
- Toute extrapolation à d'autres jeux, alternatives, valeurs de T, de B ou de géométrie, ou à une « puissance à B infini ». La référence idéalisée est un autre objet : π connu, sans réajustement.
- « L'absence d'effet de sélection par le régime est établie » (C3 et le test de Fisher ne le permettent pas).
- Attribuer un chiffre ou une propriété à Bartels (1982), non relu sur pièce.
- Conserver sans la dater la phrase actuelle « E. sous A, 0,227 / 0,180 ; ligne globale de 0,130 à 0,397 » comme description de la procédure en vigueur : elle deviendrait fausse (E5).

## 4. Libellé « (loi de référence des p Monte-Carlo) » entre 20 et 49 tirages retenus

- **Faits (vérifiés par lecture).**
  - Les p Monte-Carlo manquent avec le motif `MOTIF_MC_REGIME_RARE` quand B_max = 25 (B + 1) tirages sont atteints avec moins de `B_MIN_DEGENERESCENCE` = 50 tirages retenus, et seulement si B ≥ 50 (l. 6037).
  - Avec `B_MIN_USAGE` = 99, la plage de 20 à 49 n'existe que dans ce cas.
  - `engine_enveloppes_regime()` trace alors la seule bande ponctuelle (seuils 20 et 500). L'affichage écrit « n tirages retenus (loi de référence des p Monte-Carlo) » et ajoute, au besoin, le motif de bande du moteur.
  - Dans la table, chaque ligne concernée porte « Monte-Carlo indisponible : régime intérieur de delta estimé rare… » et devient un diagnostic ou un test sans p-value (#181).
  - Ce choix est déclaré dans le commentaire de `display_helpers.R` (l. 1100-1103) et était annoncé au § 2 de ma spécification (« acceptable pour une aide graphique »).
- **Jugement : mineur, critère ADR 0018 « aucun ».**
  - E5 ne s'applique pas. Le libellé nomme la loi de référence, qui reste celle des p Monte-Carlo sous V3b (ADR 0014). Il n'affirme pas qu'une p a été calculée. Aucune p affichée ne peut lui être attribuée à tort, puisque la table porte le motif.
  - E1 à E3 ne s'appliquent pas : aide graphique sans p, sans verdict et sans σ_USP (ADR 0001).
  - E6 ne s'applique pas.
  - Le risque se limite à une lecture rapide. Le cas est rare : moins de 50 retenus sur 25 000 tirages à B = 999.
- **Recommandation.** L'écarter d'une ligne sous « Constats mineurs écartés (ADR 0018) », sans issue. Si le mainteneur voulait un jour lever l'ambiguïté, il faudrait que le moteur expose dans `plots_data$enveloppes_regime` un champ lu tel quel (par exemple le motif Monte-Carlo du régime), et non que l'affichage compare B_eff à 50, ce qui serait un calcul. Ce n'est pas une évolution de S10.

## 5. Constats hors périmètre (ADR 0018, sans filtre)

1. **Phrase de #379 du `.tex`** (l. 19656-19663 : « E. sous A, 0,227 / 0,180 ; ligne globale de 0,130 à 0,397 »). Elle décrit la procédure sans Bartels et devient fausse pour la procédure en vigueur si elle n'est pas mise à jour.
   - Critère : **E5** si elle n'est pas traitée.
   - Elle relève du périmètre de l'étape 8 (surface documentaire de #48) : aucune issue, mais un point à imposer au brief de `docwriter` (§ 3.1, phrase 8).
2. **T0, ligne « Durée »** : 1188 s portent sur le dernier segment seulement. La somme (27 947 s) figure à côté, et c'est le même mineur que pour #379. Critère : **aucun**.
3. **md5 du moteur de la mesure (`af45a876…`) différent de HEAD (`a8832589…`)**, à cause de l'étape 6a. Le diff est additif et sans tirage, et les taux valent pour les tests de HEAD par construction. Critère : **aucun**. `docwriter` cite « à l'état du moteur consigné en tête du fichier », comme le fait déjà le `.tex`.
4. **Identité réplication par réplication entre `pf0` et #379**, établie par mon script et non par `tests/puissance_t8.R`, qui déclare « aucun appariement ». Critère : **aucun**. Elle n'est pas nécessaire au `.tex` si celui-ci s'en tient aux comptes (§ 3.1, phrase 11).

## 6. Conclusion

- La campagne est valide.
- **Bartels** est un test fondé : niveau exact sans hypothèse de forme, opérant à 0,05 là où les suites ne le sont pas. Sa puissance est faible à T = 8 sur ces plans. Il n'est pas plus puissant que DW, et il est moins puissant que les suites sous rupture.
- **Verdict de pertinence : pertinent, en complément** (verdict « à compléter » de l'étape 2 levé). Le retrait n'est pas à envisager : l'ADR 0001 classe sur l'atteignabilité, non sur une puissance estimée.
- **E. et LC.** L'ajout ne produit aucun gain établi. Pour LC, l'écart est borné à 0,043 par cellule.
- **Ce qui reste ouvert.** Deux questions de validité à T = 8 restent sans réponse, et seule une autre simulation pourrait les trancher :
  - l'avantage de Bartels sur les suites sous AR(1) et tendance, à taille égale ;
  - l'absence d'effet de sélection par le régime.

## Retour

- **Statut** : `complet`. Chaque chiffre cité a été recompté sur le brut ou lu dans le tableau, et les contrôles ont été réexécutés.
- **Résultat** : mesure valide ; Bartels pertinent en complément, à puissance faible ; aucun gain établi pour E. ; écart sur LC au plus 0,043 par cellule ; 12 formulations admissibles et 11 à éviter pour l'étape 8 ; libellé de #386 mineur, critère « aucun ».
- **Preuves**
  - *Vérifiées* : C1, C2, pf0ok et l'identité de pid entre jeux aux quatre points (`lire.R`) ; recomptage intégral de F3 et F6 (`f3.R`) ; identité réplication par réplication avec le brut de #379 (`x379.R`) ; bornes des écarts appariés et recouvrement Bartels / DW (`borne.R`) ; test de Fisher sur le régime et p Monte-Carlo des suites sous 0,05 (`sel.R`) ; lecture de la reprise par segments, du diff `89177c7..HEAD`, de `runs_p_exacte()`, `dw_p_exacte()`, `MOTIF_MC_REGIME_RARE`, `engine_enveloppes_regime()` et `.cond_sous_titre()`.
  - *Hypothèses* : les définitions d'alternatives sont identiques à celles de la revue du 15/10 (recoupement seulement) ; la cause des rejets des suites à 0,05 (erreur Monte-Carlo ou loi à π̂ variable) n'est pas séparée.
  - *Non vérifiés* : la mesure n'a pas été réexécutée sur HEAD (l'invariance est établie par lecture du diff) ; Bartels (1982) n'a pas été relu sur pièce, ce qui est sans effet ici.
- **Informations manquantes** : aucune pour cette lecture.
- **Décisions non résolues** : la session décide si la borne de LC (phrase 10) doit être ajoutée au tableau par `tests/` avant d'entrer au `.tex` (règle de #164) ; le mainteneur décide de l'écart du constat du § 4.
- **Critères déclenchés** (§ 4) : validité à T = 8 qu'aucune simulation faite ne tranche, pour deux points (avantage de Bartels sur les suites à taille égale ; effet de sélection par le régime). Aucun changement de résultat du moteur, aucun désaccord avec `audit`, un autre expert ou un ADR.
- **Constats hors périmètre** : quatre (§ 5) ; critère E5 pour le n° 1 s'il n'est pas traité à l'étape 8 ; « aucun » pour les autres.
- **Prochaine action recommandée** : verser cet avis ; écarter le § 4 comme mineur ; passer à `docwriter` (étape 8, `high`) la liste du § 3, avec l'obligation de mettre à jour la phrase de #379 (l. 19656-19663) ; soumettre en fin de branche le diff `git diff main...HEAD -- docs/latex/` pour la validation unique.
