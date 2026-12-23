*Rédigé par l'agent `actuary-approfondi` (IA), revue de version 4.0.0, étape 4, consultation « test de Bartels », le 23/12/2026.*

# Relecture de fond — test de Bartels (S10, #48) et cadre statistique général (Partie II)

Modèle annoncé par l'environnement : Fable 5.2 (`claude-fable-5-2`). Dépôt `/home/user/outil_usp`, tête lue `4943054` (branche `claude/revue-version-4.0.0` ; `.tex` et code identiques à `main` `3772147` d'après le brief). Rien n'a été écrit dans le dépôt ni sur GitHub. Les scripts de mesure sont hors dépôt, sous `/tmp/claude-0/s/684373063455/scratchpad/ab/`.

Préfixe des constats : **AB**. Chaque conclusion est marquée *vérifié* (commande exécutée ou source citée), *hypothèse* ou *non vérifié*.

## 1. Couverture

### 1.1 Ce qui a été lu

**En entier**

- `docs/latex/doc_tests_usp.tex`, l. 6491 à 10780 (Partie II : `sec:mc`, `sec:boot-mw`, `sec:modele-auxiliaire`, `sec:nature`, `sec:deuxerreurs`, `sec:t8`, `tab:nature`, `tab:conv`, `tab:pmin`, `tab:tracabilite-puissance`, `sec:base-residus`, `sec:variantes`, `sec:tests-fragiles`), en douze tranches consécutives, jusqu'à la dernière ligne de la plage.
- Passages ciblés du `.tex` : `fiche:bartels` (l. 13405 à 13524), l. 1321-1325, 1398-1402, 3703-3707, 19880-19940, 20080-20122, 20176-20182, 20670-20680, 21129-21133, 21915-21919, 22944-22948, 23465-23469 ; en plus, pour instruire AB-1, la rubrique 6 de la fiche de Durbin-Watson sur ratios bruts (l. 13990-14003).
- `docs/revues/20261128-s10-bartels-enveloppes/` : `actuary-specification-etape-2.md`, `actuary-etape-5-validation-protocole.md`, `actuary-lecture-mesure-q-s10-5.md`, `actuary-fable-q79-3.md`.
- `docs/revues/20261129-s11-cloture/actuary-revue-cloture-s11.md`, l. 1 à 172 (synthèse, § 1, § 2.1, § 2.2). Ce document n'était pas dans la liste du lot ; il répond aux deux questions que D-64 dit ouvertes.
- `R/engine.R`, l. 3405-3531 (statistique, rangs, loi, p exacte, p minimale, extrémités) et 7780-7849 (lignes des suites et de Bartels) ; `R/charger_moteur.R`.
- Le brief commun, l'étape 4 et « Ce que rend un relecteur » de `docs/agents/revue-de-version.md`, la rubrique 1 et les 29 lignes de décision de `docs/revue-de-version.md`, `.claude/rules/moteur.md`.

**En partie**

- `docs/tableaux/20261128-issue48-familles-ln.md` : T0, F1 (point N de J1), F6 (J1 et J2), contrôles C1 à C3 ; le brut `-brut.tsv` (2 400 lignes) relu par script.
- `R/engine.R` : extraits l. 425-447, 3975-3995, 4548-4560, 4800-4820, 5225-5245, 6625-6645.
- `tests/puissance_t8.R` l. 820-870, 1675-1760, 1795-1832, 2226-2254, 2885-2900 ; `tests/calibration_mc_t8.R` l. 880-890, 1004-1012, 2139-2147 ; `tests/p_conditionnelle_regime_t8.R` l. 1934-1946 ; `tests/grille_regime_t8.R` l. 12-20 et 135-145 ; `tests/unitaires/outils_p_mc_regime.R` l. 8-27 ; `tests/unitaires/test_bartels.R` (intitulés des contrôles, par recherche) ; `tests/outils_tests.R` l. 100-135.
- `synthese.md` de S10 (l. 58-109), `tableau-avant-apres-etape-4.md` (l. 1-22), `actuary-visa-tex-etape-9.md` (lignes sur la borne 0,043), `docs/references/inventaire-non-relu.md` (lignes 9, 71 et 155), `docs/suivi-documentation/III-H.md` (l. 468-472) et `III-M.md` (lignes citant Bartels, tronquées), `docs/revues/20261129-s11-cloture/synthese.md` (lignes sur la sélection).
- Export : `pr-632.md` et `issue-48.md`, par recherches ciblées seulement. Feuille de route : repérage des lignes E-28/11 et Q-80-8, sans lecture du § 4.
- `tests/reference/premium.rds` et `premium_interieur.rds` : ligne de Bartels et p globale.

**Non lu**

- `actuary-protocole-mesure-q-s10-5.md`, `actuary-visa-tex-correction-etape-9.md`, le dossier `mesures/` de S10 ; les cinq tableaux `docs/tableaux/20261128-issue48-<cas>.md` (les valeurs ont été relues dans les références) ; le texte intégral de `pr-632.md`, de `issue-48.md` et du § 4 de la feuille de route (les décisions ont été lues dans l'inventaire) ; `CONTEXT.md` ; `docs/exigences.md` (non relu pour cette consultation) ; les ADR 0001, 0002 et 0014 (cités par les sources, non relus).
- R. Bartels (1982), *JASA* 77(377) : **non lu**, article inaccessible (voir D-55 et le Retour).

### 1.2 Mesures exécutées (R 4.3.3, `LC_ALL=C.UTF-8`, moteur chargé par `charger_moteur()`)

| Script (scratchpad `ab/`) | Objet | Résultat |
|---|---|---|
| `loi.R` | Loi de `.bartels_loi(T)` contre l'énumération brute des T! ordres, T = 2 à 9 ; `bartels_p_exacte()` et `stat_bartels()` contre le comptage brut (tous les ordres pour T ≤ 7, 3 000 ordres tirés pour T = 8 et 9) ; `bartels_p_min()` | Identité partout (supports et effectifs `identical()`, p à 1e-14). T = 8 : 147 atomes, N de 7 (2 ordres) à 161 (2 ordres), E[RVN] = 2, Var = 0,401361, 142 valeurs de p ; p minimale 4/T! pour T = 2 à 9 (1 ; 0,667 ; 0,167 ; 0,0333 ; 5,56e-3 ; 7,94e-4 ; 9,92e-5 ; 1,10e-5) ; tailles P(p < 0,10) = 3876/40320 = 0,09613 et P(p < 0,05) = 1896/40320 = 0,04702, identiques avec « ≤ ». Ex æquo, T = 10 : p exacte `NA` ; série constante : statistique `NA` |
| `selection.R` | Niveau de la p exacte de Bartels **sachant qu'elle est attribuée** (π̂ constant), sous quatre modèles générateurs conformes à H0, 12 000 jeux chacun, réajustés par `usp_ajuster()` complet (≈ 8 minutes) | Voir AB-2 |
| `temoin.R` | Contrôle du harnais : p exacte sur 400 000 séries i.i.d. | 0,09635 [0,0954 ; 0,0973] et 0,04743 [0,0468 ; 0,0481] : contiennent les tailles exactes |
| `liss.R` | Taille lissée de Bartels à B = 999 (référence du script de calibration, D-58) | 0,09320 et 0,04474, valeurs du script |
| `recouvrement.R` | Recouvrement des rejets de Bartels, de Durbin-Watson et des suites sur le brut versionné de la mesure de #48 | Voir AB-1 |
| ligne de commande | Borne de D-54 : `binom.test(6, 300)` | Borne haute 0,04302 (0,1167 pour 24 sur 300) |

Aucun de ces chiffres ne peut entrer au `.tex` sans passer par `tests/` (règle de #164).

### 1.3 Réponses aux quatre points que la session demandait de ne pas laisser ouverts

1. **La loi exacte est exacte** (*vérifié*, `loi.R`). La programmation dynamique de `.bartels_loi()` rend, pour T = 2 à 9, exactement les effectifs de l'énumération brute des T! ordres. La p bilatérale « double de la plus petite queue, bornée à 1 » est calculée comme annoncé ; le test qui rejette quand p < α est de niveau au plus α (0,0961 et 0,0470 à T = 8). La p minimale vaut 4/T! : N ≥ T − 1 avec égalité pour les deux ordres monotones seulement, et le retournement de l'ordre garantit au moins deux ordres au maximum, donc la plus petite des deux queues vaut 2/T! (démonstration relue, valable à tout T ≥ 2, et valeurs vérifiées de T = 2 à 9).
2. **« Exacte » sur des résidus d'un modèle ajusté.** À π̂ exactement constant, z_t = √π̂ (ln r_t − moyenne), donc rangs(z) = rangs(r) : l'estimation de β et de γ ne joue aucun rôle. *Vérifié* : sur les 18 969 réplications à π̂ constant de `selection.R`, la p calculée sur z est identique à celle calculée sur les ratios bruts. Sous une loi de la famille à π_t constant, les r_t sont i.i.d. et la loi de permutation est exacte, sans condition. Ce qui n'est pas acquis est autre : la p exacte n'est attribuée que si δ̂ tombe au bord 1, événement estimé sur les mêmes données. Le document le dit correctement (l. 7580-7582, 8364-8372, 10408-10414, 13466-13467). La mesure d'AB-2 chiffre l'effet pour Bartels : nul sur des volumes de type J1, de l'ordre de +0,01 sur des volumes de type J2. C'est fondé à T = 8, avec cette réserve, qui est mineure.
3. **Entrée dans la p de famille et la p globale alors que le niveau n'est pas remesuré.** Sur le niveau, la décision tient : la p de famille range le minimum observé dans la loi simulée du minimum, quelle que soit la composition, et la mesure de #48 au point nul (300 réplications) donne E. 0,103 et 0,093, ligne globale 0,113 et 0,080 à α = 0,10, compatibles (*vérifié*, tableau F1 et F6). La précision d'avant (R = 2 000) n'est pas retrouvée : voir AB-3. Sur l'opportunité, voir AB-1.
4. **Formule attribuée à un article non relu.** Rien de neuf sur pièce : l'article reste inaccessible. La définition du moteur coïncide avec celle que donnent des sources secondaires (documentation des paquets R randtests, lawstat, trend, DescTools, vues par le moteur de recherche, non ouvertes) ; la variance que ces sources attribuent à la statistique, 4(n − 2)(5n² − 2n − 9) / (5n(n + 1)(n − 1)²) = 0,401361 à n = 8, est celle que l'énumération donne pour la statistique du moteur (*vérifié*) : c'est donc la même statistique que la leur. Que ce soit celle de Bartels (1982) reste *non vérifié sur pièce*. Le document n'attribue rien d'autre à l'article, ce qui est la bonne prudence.

### 1.4 Verdict par décision

| D-n | Verdict | Justification |
|---|---|---|
| D-47 | → AB-1 | L'ajout en complément des suites n'a pas été confronté au principe du document « un seul test d'autocorrélation d'ordre 1 par base » |
| D-48 | confirmée | Loi de permutation totale deux fois trop libérale sur les résidus de Mack (0,205 pour 0,10), rejets égaux à ceux de Durbin-Watson dans 13 cellules sur 14 (`actuary-fable-q79-3.md`, § 2 et § 4, oracle) ; le motif n'a pas à figurer au `.tex` (vie du dépôt) |
| D-49 | confirmée | z seule : à π̂ constant une ligne sur ratios bruts serait un doublon exact (rangs identiques, vérifié) ; doublement vérifié contre le comptage brut, niveau au plus α |
| D-50 | confirmée | Loi exacte vérifiée de T = 2 à 9 ; attribution à π̂ constant conforme à la règle R7 ; réserve de sélection traitée en AB-2 |
| D-51 | confirmée | Cohérent avec les autres lignes de rangs ; la loi conditionnelle aux rangs moyens serait exacte mais ne vaut pas une exception ; l'approximation normale est mauvaise en queue (spécification § 1.6). La p Monte-Carlo avec ex æquo observés reste non mesurée, cas hors du modèle continu |
| D-52 | confirmée | 4/T! démontré et vérifié de T = 2 à 9 ; 0,0333 à T = 5 ; inopérant à T = 4 (0,167) |
| D-53 | → AB-1 | « Pertinent en complément » repose sur deux apports qui ne sont pas de la puissance ; le statut de test à verdict est à reconfirmer |
| D-54 | confirmée | Borne recalculée : 6 discordances sur 300 au plus pour la ligne globale (J2, A, 0,10), borne haute de Clopper-Pearson 0,04302 ; calcul élémentaire sur des comptes versionnés (F6), nommé comme tel au `.tex` |
| D-55 | confirmée, avec réserve | Attribution limitée à la définition, déclarée « non relu sur pièce » ; concordance avec les sources secondaires et avec la variance énumérée ; lecture sur pièce toujours manquante (Retour) |
| D-56 | → AB-3 | Niveau de E. et de la ligne globale mesuré à 300 réplications seulement dans la composition courante |
| D-57 | → AB-3 | Deux scripts de preuve du régime arrêtés depuis #48 |
| D-58 | confirmée | Tailles lissées 0,09320 et 0,04474 recalculées ; étendre les copies annulerait leurs références (étape 5, § 2.2) |
| D-59 | confirmée | Libellé relu dans les références : « loi de permutation EXACTE de RVN (T <= 9, sans ex aequo ; …) » à π̂ constant, « …, exacte a pi_t constant seulement (regle R7) » à π̂ variable |
| D-60 | confirmée | Report d'une piste (oracle, cas favorable, ordre conventionnel dans la diagonale) ; rien n'est établi sur la procédure du moteur |
| D-61 | confirmée | Références relues : RVN 1,5, p exacte 0,4703373 (18964/40320, recalculée), OK ; `premium_interieur` : RVN 2,357, p Monte-Carlo 0,526, OK |
| D-62 | confirmée | p globale 0,136 et 0,653 relues ; la hausse est déterministe (un membre de plus ne peut que baisser le minimum simulé, étape 5 § 1.2) ; p de famille E. non relue ici dans les références |
| D-63 | confirmée | Mesure sur le moteur modifié, 2 400 réplications, contrôles C1 et C2 tenus |
| D-64 | → AB-2 | Les deux questions ont reçu une réponse dans la revue de clôture de S11, hors `tests/` ; pour la sélection, la mesure d'aujourd'hui précise l'effet |
| D-65 | → AB-1 | Niveau : confirmé (point 3 ci-dessus). Appartenance à la famille : suit le statut de test, à reconfirmer |
| D-66 | confirmée | Rangs moyens sans aléa ; `NA` si dénominateur nul (vérifié) ; quasi-égalité à 1e-13 traitée comme ex æquo (vérifié) |
| D-67 | confirmée | Mention fixe à T > 9, p exacte `NA` à T = 10 (vérifié) |
| D-68 | confirmée | `p_famille_sans()` recalcule la même p sans la colonne ; C1 est une identité démontrée, C2 un niveau exact |
| D-69 | confirmée | La référence idéalisée (rangs des innovations) est l'objet exact à π connu ; l'identité avec la ligne du moteur tient sur 6 043 et 6 063 réplications de `selection.R` (π vrai constant) |
| D-70 | confirmée | Convention déclarée au tableau ; pour Bartels la lecture à 0,05 est fidèle (plancher 0,002) ; pour les suites elle est dite dégénérée |
| D-170 | confirmée (fond) | L'entrée ne tire aucun aléa et ne lève aucune erreur sur z fini : placée en fin, elle laisse identiques tirages et colonnes (invariance mesurée, étape 5 § 1.3). L'auteur reste à établir par `architect` |
| D-262 | confirmée | Tous les z égaux imposerait z = 0 partout (Σ √π̂ z = 0), cas dégénéré de l'ajustement ; mineur |
| D-263 | confirmée | Programmation dynamique exacte, sans tirage (point 1) |
| D-264 | confirmée (fond) | Par invariance, les 31 statistiques antérieures gardent leurs p ; la p conditionnelle de Bartels n'est couverte par aucun oracle (voir AB-3) |
| D-267 | confirmée | Les deux lignes exclues sont celles qui changent par construction (D-62) |

Vingt-trois décisions confirmées, six renvoyées (D-47, D-53, D-65 → AB-1 ; D-64 → AB-2 ; D-56, D-57 → AB-3).

## 2. Constats de version

### AB-1 — Le test de Bartels recoupe largement Durbin-Watson : faut-il lui garder un verdict ?

- **Nature** : décision à reconfirmer. Elle s'accompagne d'une phrase du document devenue fausse, à corriger dans tous les cas.
- **Importance** : normale (aucun σ_USP ni verdict existant n'est en cause ; la décision porte sur le type d'une ligne ajoutée et sur deux p de lecture conjointe).
- **Objet** : D-47, D-53, D-65 ; `docs/latex/doc_tests_usp.tex` l. 13993-13997 et l. 7974-8003 ; `R/engine.R:7817-7841`.

**Constat et preuve.**

1. Le document pose un principe (*vérifié*, citation) : « *Un seul test d'autocorrélation d'ordre 1 par base.* […] Durbin--Watson bilatéral est seul désigné […] ; une seconde ligne testerait deux fois la même hypothèse nulle » (l. 13993-13997). C'est le motif du retrait de Ljung-Box au retard 1 (l. 7978-7979). Le même document classe en « diagnostic par décision » une ligne « dominée par une ligne conservée, ou écartée au profit d'une seule ligne désignée » (l. 7982-7986) : Spearman contre le temps, Smirnov, les suites sur résidus de Mack.
2. Le test de Bartels est le rapport de von Neumann sur les rangs, calculé sur les mêmes résidus z_t, dans le même ordre ; le moteur lui donne pour alternative « tendance ou autocorrelation positive (RVN petit) ou alternance (RVN grand) » (`R/engine.R:7821`). C'est un second test de dépendance d'ordre 1 sur la base z_t : la phrase du point 1 n'est plus vraie depuis #48.
3. La mesure de #48 ne lui trouve aucun gain sur Durbin-Watson (*vérifié*, `actuary-lecture-mesure-q-s10-5.md` § 2.3 et tableau F3) : Durbin-Watson rejette plus souvent dans deux cellules sur six, sans distinction dans les quatre autres ; aucun gain établi pour la famille E. ; écart sur la ligne globale borné à 0,043.
4. Recouvrement sur le brut versionné (*vérifié*, `recouvrement.R`, 300 réplications par cellule, α = 0,10). Corrélation de rang des p retenues de Bartels et de Durbin-Watson au point nul : 0,77 (J1) et 0,80 (J2). Nombre de réplications où au moins une des lignes alerte :

| Cellule | Durbin-Watson ou suites | avec Bartels | écart |
|---|---|---|---|
| J1, point nul | 41 | 52 | +11 |
| J1, AR(1) / tendance / rupture | 97 / 89 / 163 | 110 / 99 / 170 | +13 / +10 / +7 |
| J2, point nul | 47 | 56 | +9 |
| J2, AR(1) / tendance / rupture | 83 / 73 / 154 | 95 / 83 / 167 | +12 / +10 / +13 |

   La ligne ajoute à peu près autant d'alertes quand le modèle est vrai (+9 à +11 sur 300) que sous les alternatives (+7 à +13). À 300 réplications ces écarts ne se distinguent pas entre eux : rien ne montre un apport net de détection au niveau des verdicts.
5. Cette option n'a pas été soumise au mainteneur : Q-S10-1 proposait « complément » ou « remplacement des suites », pas « diagnostic » (spécification, § 3). Le visa des verdicts (PM-2) et l'entrée dans la famille précèdent la mesure. La revue de clôture de S11 a maintenu le statut « au titre de l'ADR 0001, qui classe test et diagnostic sur l'atteignabilité » (§ 1.3), sans le confronter au principe du point 1. La même consultation avait recommandé de **ne pas** ajouter Bartels en Merz-Wüthrich pour redondance avec Durbin-Watson (D-48).
6. Ce qui reste propre à Bartels (*vérifié*) : un niveau exact sans hypothèse de normalité, là où la loi d'Imhof de Durbin-Watson suppose des erreurs normales ; une p fine (142 valeurs), opérante à α = 0,05, où les suites ne le sont pas à π̂ constant. Aucun de ces apports n'est une puissance mesurée. Rien n'est mesuré en lognormale sous des innovations non normales (*non vérifié*) ; en Merz-Wüthrich, sous t(3), Bartels ne dépassait Durbin-Watson dans aucune cellule (oracle).

**Ce que cela change.** Pour qui lit un dossier : une ligne de verdict de plus dans la famille d'indépendance, qui alerte à tort dans environ un jeu sur dix (0,096) et dont un tiers environ des alertes au point nul ne sont pas celles de Durbin-Watson (13 sur 37 sur J1, 11 sur 35 sur J2). La p de famille E. en a été relevée (0,316 → 0,350 et 0,423 → 0,460). Aucun effet sur σ_USP.

**Solutions.**

- **(a) Maintenir** le test avec verdict, membre de E. et de la ligne globale. Corriger la phrase des l. 13993-13997 (un second test d'ordre 1, de rangs, complète Durbin-Watson, et pourquoi) et consigner le motif. Effet : aucun résultat ne change. Coût : une phrase au passage de `docwriter`, une décision M-n.
- **(b) Diagnostic par décision** : la ligne reste calculée et affichée, avec sa p exacte ou Monte-Carlo, sans verdict, hors de E. et de la ligne globale, « Durbin-Watson fait foi ». Effet : verdict OK → INFO sur les cinq cas lognormaux ; p de famille E. et p globale reviennent à leurs valeurs d'avant #48 (0,316 et 0,131 ; 0,423 et 0,650 — *attendu par l'invariance mesurée, à confirmer par le tableau avant / après*) ; les mesures de niveau (#297) et de puissance (#379) de E. et de la ligne globale redeviennent celles de la composition courante, ce qui solde D-56. Le document redevient cohérent sans retouche du principe. Coût : circuit 1 (`coder-approfondi`, `audit`, régénération des références par la CI, `docwriter`), visa du mainteneur.
- **(c) Mesurer avant de trancher** : un volet court de `tests/puissance_t8.R` en référence idéalisée (π connu, 20 000 séries, quelques minutes) qui donne, sous H0 et sous les trois alternatives, la fréquence de « au moins une alerte » avec et sans Bartels. Effet : remplace le tableau du point 4 par une mesure précise. Coût : un commit `tests:`, puis la question revient.
- **(d) Retirer** la ligne et son entrée de catalogue. Effet : tout revient à l'état d'avant #48, scripts de régime compris ; la trace de l'examen disparaît, ce que l'ADR 0001 refuse. Non recommandé.

**Avis du relecteur.** (b). C'est le traitement que le document applique déjà aux lignes de même alternative qu'une ligne désignée, et la mesure ne donne aucune raison d'en excepter Bartels. (a) reste défendable si le mainteneur tient à un test de rangs opérant à 0,05 ; il faut alors réécrire le principe, sans quoi le document se contredit. Cet avis s'écarte des avis d'`actuary` de S10 et de S11, qui concluaient « pertinent, en complément » sans examiner l'option (b).

### AB-2 — L'effet de sélection sur les p-values « exactes » : une mesure courte existe, le document s'appuie sur un tableau sans script

- **Nature** : décision à reconfirmer (report de D-64).
- **Importance** : normale.
- **Objet** : D-64 ; `docs/latex/doc_tests_usp.tex` l. 8364-8372, 10366-10416, 13466-13467, 13472-13473.

**Constat et preuve.**

1. Le document dit, à juste titre, que la p exacte n'est attribuée qu'à π̂ constant et que « l'exactitude ne vaut pas conditionnellement » à ce régime, estimé sur les mêmes données (l. 8364-8369). Il renvoie pour la preuve aux « constats de simulation de la section sec:base-residus, non quantifiés au-delà ».
2. Ces constats sont le tableau « Calibration mesurée par régime » (l. 10366-10400 : deux scénarios, graines 2501 et 2502, 10 000 jeux). **Aucun script de `tests/` ne le produit** (*vérifié par recherche* : ni « 2501 », ni « 2502 », ni « sigma = 0.15 », ni « beta = 0.7 », ni « seq(50, 200 » dans `tests/` ; aucune sortie sous `docs/tableaux/`). Les autres simulations à graine de la plage lue citent un script et une sortie ; je n'en ai pas relevé d'autre dans ce cas. Un script rangé ailleurs ou sous une autre forme n'est pas exclu (*non vérifié*).
3. Ce tableau porte sur Durbin-Watson, Shapiro-Wilk, les suites et Smirnov. Bartels, ajouté par #48 aux huit lignes à p exacte (l. 10280-10283), n'y est pas.
4. D-64 dit deux questions ouvertes. Elles ne le sont plus tout à fait : la revue de clôture de S11 y a répondu par deux mesures hors `tests/` (`actuary-revue-cloture-s11.md` § 2.1 et § 2.2 ; scripts versés dans `docs/revues/20261129-s11-cloture/mesures/actuary/`). Pour la sélection : « aucune distorsion libérale détectée, au plus +0,011 environ », sur deux modèles ajustés, réajustement par `usp_ajuster_rapide()`.
5. Mesure de ce jour (*vérifié*, `selection.R` ; 12 000 jeux par scénario, réajustement par `usp_ajuster()` complet, celui de l'observé ; p de `bartels_p_exacte()` ; tailles exactes 0,09613 et 0,04702) :

| Modèle générateur (conforme à H0) | Part π̂ constant | Rejets à 0,10 sachant π̂ constant | à 0,05 | p idéale à 0,10, dans / hors du régime |
|---|---|---|---|---|
| S1 : modèle ajusté à J1 (δ = 1, volumes de 102 à 132) | 6 043 | 0,0963 [0,0890 ; 0,1040], p = 0,97 | 0,0460 [0,0409 ; 0,0516] | 0,0963 / 0,0952 (Fisher 0,85) |
| S2 : modèle ajusté à J2 (δ = 0,664, volumes de 50 à 300) | 4 477 | 0,1072 [0,0983 ; 0,1166], p = 0,013 | 0,0529 [0,0466 ; 0,0599] | 0,1161 / 0,0812 (4e-10) |
| S3 : volumes et γ de J2, δ = 1 (π vrai constant) | 6 063 | 0,1049 [0,0973 ; 0,1129], p = 0,022 | 0,0541 [0,0485 ; 0,0601], p = 0,011 | 0,1049 / 0,0803 (4e-6) |
| S4 : volumes et γ de J2, δ = 0 | 2 386 | 0,1094 [0,0971 ; 0,1226], p = 0,031 | 0,0549 [0,0461 ; 0,0648] | 0,1362 / 0,0799 (3e-16) |

   Intervalles de Clopper-Pearson à 95 % ; p : test binomial contre la taille exacte. « p idéale » : p exacte calculée sur les innovations vraies. Sur S1 et S3 (π vrai constant), la p du moteur est identique à la p idéale sur chaque réplication du régime.
6. Lecture. Sur des volumes resserrés (J1), aucun effet. Sur les volumes de J2, le régime δ̂ = 1 sélectionne des séries dont l'ordre des rangs est plus souvent atypique : le taux de rejet de la p exacte, sachant qu'elle est attribuée, est de 0,105 à 0,109 au lieu de 0,096 (0,053 à 0,055 au lieu de 0,047). Chaque intervalle contient le seuil nominal ; les trois scénarios regroupés donnent 0,1065 [0,1013 ; 0,1120] et 0,0538 [0,0500 ; 0,0579], soit un dépassement mineur du nominal lui-même. C'est cohérent avec la borne de S11 (+0,011), et cela déplace la lecture de « rien de détecté » à « petit effet libéral détecté, du même ordre que ceux du tableau pour les autres lignes ». Constat de simulation sous quatre plans, à T = 8, sans portée au-delà.
7. Deux formules du document sont des raccourcis à la lumière de ce constat : « son apport tient au niveau, exact à π̂_t constant sans hypothèse sur la loi des ε_t » (l. 13472-13473) et « Distribution exacte à privilégier » (l. 8737). Elles sont vraies sous π_t constant, non conditionnellement à π̂_t constant ; la rubrique 6 de la fiche le dit une ligne plus haut (l. 13466-13467).

**Ce que cela change.** L'utilisateur dont le jeu donne δ̂ = 1 lit une p « exacte » dont la fréquence de fausse alerte, sur des volumes dispersés, est voisine de 0,105 à 0,11 au seuil 0,10. L'écart est petit et déjà annoncé en principe. Ce qui manque est la preuve reproductible : le tableau du document n'a pas de script, et trois mesures concordantes (S10, S11, celle-ci) restent hors `tests/`.

**Solutions.**

- **(a) Maintenir** : le texte « non quantifiés au-delà » et le tableau restent. Coût nul ; la preuve reste non reproductible et Bartels absent.
- **(b) Verser un script dans `tests/`** (hors CI, une dizaine de minutes de calcul) qui refait la calibration par régime pour les huit lignes à p exacte, Bartels compris, sur J1, J2 et deux plans synthétiques, avec sortie datée sous `docs/tableaux/` ; `docwriter` remplace le tableau et ajuste trois phrases (l. 8364-8372, 10402-10416, 13466-13473). Effet : aucun résultat du moteur ne change ; D-64 est soldée. Coût : un commit `tests:`, un audit léger, un passage de `docwriter`.
- **(c) Restreindre l'attribution de la p exacte aux volumes constants**, où l'exactitude conditionnelle est stricte, et retenir ailleurs la p Monte-Carlo. Effet : change la p retenue de cinq lignes sur les quatre cas à δ̂ = 1, et peut-être des verdicts. Disproportionné pour un écart mineur ; cité pour mémoire.

**Avis du relecteur.** (b).

### AB-3 — Les preuves de calibration du régime ne se rejouent plus sur le moteur livré

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-56, D-57 (et D-264 pour le parallèle) ; `tests/p_conditionnelle_regime_t8.R:1940`, `tests/grille_regime_t8.R:137-143`, `docs/latex/doc_tests_usp.tex` l. 19880-19884 et 20674-20677.

**Constat et preuve.**

1. Depuis #48, `tests/grille_regime_t8.R` et les jeux J1 et J2 de `tests/p_conditionnelle_regime_t8.R` s'arrêtent par un message nommé : les valeurs brutes de #221 qu'ils relisent n'ont pas de colonne pour la statistique de Bartels (*vérifié*, lecture du code ; le `.tex` le déclare, l. 20674-20677). Ce sont les scripts qui fondent le constat « la p conditionnelle au régime ramène le niveau au voisinage du nominal » (l. 6687-6691), donc la variante retenue par le moteur à δ̂ intérieur.
2. L'option « tolérer l'absence de Bartels par une liste fermée » a été écartée pour ces scripts (étape 5, § 2.1, « sans utilité dans S10 »), alors qu'elle a été retenue pour l'oracle unitaire de #229 (`tests/unitaires/outils_p_mc_regime.R:24-25`, `STATS_APRES_229 <- "Bartels"`, D-264). Par l'invariance mesurée (les 31 colonnes antérieures sont identiques avec et sans Bartels), elle est valide pour les deux.
3. Le niveau de la famille E. et de la ligne globale dans leur composition courante n'est mesuré qu'au point nul de la campagne de #48 : 300 réplications, demi-largeur jusqu'à 0,04 (tableau F1 : 0,103 et 0,093 ; 0,113 et 0,080 à α = 0,10). La mesure à 2 000 réplications décrit la composition sans Bartels (l. 19880-19882). La ligne de Bartels elle-même n'a pas de mesure de niveau dans `tests/calibration_mc_t8.R` : la référence est prête (0,0932 et 0,0447, recalculées), la campagne n'a pas été relancée.
4. La p Monte-Carlo conditionnelle de Bartels à δ̂ intérieur n'est mesurée par rien, sinon mêlée au point nul de J2 (*vérifié*, déclaré par la revue de S11, § 2.2).

**Ce que cela change.** Rien dans les résultats. Pour un relecteur externe : deux preuves citées par le document ne peuvent pas être rejouées sur la version livrée, et la précision annoncée pour le niveau des lignes de lecture conjointe est celle d'une composition qui n'est plus la courante. Chaque statistique ajoutée au catalogue reproduira la situation.

**Solutions.**

- **(a) Maintenir** : l'état est déclaré. Coût nul.
- **(b) Rendre les deux scripts exécutables par une liste fermée** des statistiques postérieures à #221, contrôlée à l'égalité exacte, Bartels y étant déclarée non couverte. Effet : les preuves du régime se rejouent sur le moteur courant pour les 31 statistiques communes ; aucun calcul à relancer. Coût : un commit `tests:` et un audit léger.
- **(c) Relancer la calibration complète** (protocole de #166 et #221 : 2 000 jeux par jeu, `run_engine()` complet). Effet : niveau de la ligne de Bartels, de E. et de la ligne globale dans la composition courante, valeurs brutes à jour qui rendent (b) inutile. Coût : de l'ordre de 13 h de calcul cumulé, 3,5 h d'horloge sur quatre processus (*estimation de l'étape 5, non mesurée*) ; accord exprès du mainteneur (M42).
- **(d)** Si AB-1 (b) est retenue, le point 3 tombe pour E. et la ligne globale ; les points 1, 2 et 4 demeurent, l'entrée de catalogue restant.

**Avis du relecteur.** (b) dans cette revue ; (c) à programmer avant la remise, une fois AB-1 tranché, pour ne mesurer qu'une fois.

## 3. Défauts mineurs

1. `docs/latex/doc_tests_usp.tex:13993-13997` — « Un seul test d'autocorrélation d'ordre 1 par base » : faux sur z_t depuis #48. À traiter avec AB-1.
2. `docs/latex/doc_tests_usp.tex:8357-8360` — la liste des « résultats exacts disponibles à T = 8 » ne cite pas la loi de permutation de Bartels.
3. `docs/latex/doc_tests_usp.tex:7746-7747` — la liste des fonctions de p minimale ne cite pas `bartels_p_min()`.
4. `docs/latex/doc_tests_usp.tex:10351-10361` — « le champ `loi` des sept vérifications de la règle » : huit depuis #48 ; le libellé de Bartels à π̂ variable (« loi de permutation de RVN (T <= 9, sans ex aequo), exacte a pi_t constant seulement (regle R7) », relu dans `premium_interieur.rds`) manque à l'énumération.
5. `docs/latex/doc_tests_usp.tex:10192` — ligne de Bartels du tableau de traçabilité : « niveau 0,123 / 0,117 » sans intervalle ni la réserve de la fiche (écart dû à l'échantillon des 300 séries ; taille exacte 0,0961). Lu seul, le chiffre suggère un niveau au-dessus du nominal.
6. `docs/latex/doc_tests_usp.tex:10138-10144` — « Non étudié par ce protocole : […] le test de Bartels » : vrai des volets A et B, mais la ligne de Bartels du même tableau cite le même script (mode `--familles`) ; « ce protocole » est ambigu.
7. `docs/latex/doc_tests_usp.tex:13439-13441` et `R/engine.R:7826` — « énumération des T! ordres » : le calcul est une programmation dynamique, qui rend les mêmes effectifs (vérifié). Le mot est exact pour le résultat, non pour le procédé.
8. `docs/latex/doc_tests_usp.tex:13472-13473` et `:8737` — « niveau exact à π̂_t constant », « Distribution exacte à privilégier » : raccourcis, à traiter avec AB-2.
9. `tests/unitaires/test_bartels.R:67-68` — la loi n'est confrontée à l'énumération brute que de T = 5 à 8, alors que le moteur l'attribue de T = 2 à 9. Vérifié ici de T = 2 à 9.
10. `docs/revue-de-version.md`, ligne D-64 — « deux questions restent ouvertes » : la revue de clôture de S11 y a répondu hors `tests/` ; l'inventaire ne cite pas ses § 2.1 et § 2.2.

## 4. Questions pour un autre relecteur

- **`audit`** — `tests/unitaires/test_bartels.R:67-68` : étendre le contrôle par énumération brute à T = 9 (362 880 ordres, quelques secondes) et à T = 2 à 4. `R/engine.R:7817-7841` : quand `stat_bartels()` rend `NA` (D-262), quel motif porte la ligne « non applicable » ? Non exécuté ici. `tests/unitaires/outils_p_mc_regime.R:12-25` (D-264) et `tests/unitaires/test_bartels.R` (D-267) : forme des contrôles.
- **`architect`** — D-170 : auteur à établir. Écart de traitement entre l'oracle unitaire (liste fermée acceptée, D-264) et les deux scripts de mesure (liste fermée refusée, D-57) : voir AB-3. Statut de la règle de #164 pour un tableau du `.tex` sans script (`docs/latex/doc_tests_usp.tex:10366-10400`).
- **`actuary`, consultations voisines** — le tableau « Calibration mesurée par régime » (l. 10366-10400) porte sur Durbin-Watson, Shapiro-Wilk, les suites et Smirnov : ses chiffres n'ont pas été recalculés ici. La revue de S11 a mesuré pour les suites un effet de sélection conservateur (0,0504 pour 0,0571), que le tableau donne aussi (0,050). D-60 (piste calendaire en Merz-Wüthrich) relève de la consultation Merz-Wüthrich.
- **`regulatory`** — rien.

## 5. Retour

- **Statut** : `partiel`. Les 29 décisions ont un verdict, la plage du `.tex` est lue jusqu'à sa dernière ligne, les mesures prévues sont exécutées. Manquent : la lecture sur pièce de Bartels (1982) ; la lecture intégrale de `pr-632.md`, d'`issue-48.md`, du § 4 de la feuille de route, des deux visas du `.tex` de S10 et du protocole de la mesure, lus par extraits ou non lus (§ 1.1) ; `docs/exigences.md` non relu.
- **Résultat** : 23 décisions confirmées, 6 renvoyées à trois constats, tous « décision à reconfirmer », importance normale. Aucun défaut bloquant ni majeur. Le test est correct tel qu'il est calculé : loi exacte, p minimale et doublement vérifiés. Verdict de pertinence à T = 8 : **fondé, opérant, puissance faible, sans apport de détection mesuré au-delà de Durbin-Watson** ; son statut de test à verdict est à reconfirmer (AB-1).
- **Preuves**
  - *Vérifié* : loi exacte de T = 2 à 9 contre l'énumération brute ; p bilatérale et p minimale ; tailles 0,09613 et 0,04702 ; identité rangs(z) = rangs(r) à π̂ constant (18 969 réplications) ; niveau conditionnel de la p exacte sous quatre plans (AB-2) ; harnais contrôlé sur 400 000 séries ; tailles lissées 0,09320 et 0,04474 ; borne 0,04302 ; recouvrement Bartels / Durbin-Watson sur le brut versionné ; valeurs de la ligne de Bartels et de la p globale dans deux références ; citations du `.tex` et du code données avec leurs lignes ; absence de script pour le tableau des l. 10366-10400 (par recherche).
  - *Hypothèses* : retour des p de famille à leurs valeurs d'avant #48 sous AB-1 (b) ; coût de la calibration complète (13 h) ; l'écart au point nul de la mesure de #48 tient à l'échantillon des séries.
  - *Non vérifié* : contenu de Bartels (1982) ; chiffres du tableau des l. 10366-10400 ; comportement de la ligne quand tous les z sont ex æquo ; puissance de Bartels en lognormale sous innovations non normales ; calibration de sa p Monte-Carlo conditionnelle.
- **Informations manquantes** : le texte de Bartels (1982), DOI 10.1080/01621459.1982.10477764. Le dossier le dit non obtenu, à titre définitif pour les sessions ; seul un accès par bibliothèque ou un achat par le mainteneur le lèverait. Le risque est faible : seule la définition est en cause, et elle concorde avec quatre sources secondaires et avec la variance énumérée.
- **Décisions non résolues** (mainteneur) : statut de la ligne de Bartels, test ou diagnostic (AB-1) ; versement d'une mesure de l'effet de sélection dans `tests/` (AB-2) ; remise en état des scripts du régime et relance de la calibration (AB-3).
- **Critères déclenchés** (`docs/agents/routage.md`, § 4) : changement de résultat si AB-1 (b) est retenue (verdict de la ligne, p de famille E., p globale) ; validité à T = 8 qu'aucun résultat exact ne tranche (niveau conditionnel au régime, tranché ici par simulation sous quatre plans seulement) ; source non lue sur pièce (problème d'accès, non de lecture) ; écart avec les avis d'`actuary` de S10 et de S11 sur le statut de la ligne.
- **Constats hors périmètre** (ADR 0018, sans filtre) : (1) le tableau sans script des l. 10366-10400 touche d'autres lignes que Bartels — critère « aucun » au sens strict (E6 vise la reproductibilité du moteur et des références, non celle d'une mesure citée) ; c'est un écart à la règle de #164 ; preuve en AB-2, point 2. (2) La phrase des l. 13993-13997, « un seul test d'autocorrélation d'ordre 1 par base », est une affirmation du document sur la liste des tests du moteur, fausse depuis #48 — critère E5 ; preuve en AB-1, points 1 et 2.
- **Prochaine action recommandée** : présenter AB-1 en premier (il conditionne AB-3) ; pour AB-2, faire verser par `coder` un script de calibration par régime dans `tests/` ; joindre les défauts mineurs 2 à 9 au lot unique de corrections.

Sources secondaires vues par le moteur de recherche, sans valeur de vérification sur pièce : documentation des paquets R [randtests](https://search.r-project.org/CRAN/refmans/randtests/html/bartels.rank.test.html), [lawstat](https://search.r-project.org/CRAN/refmans/lawstat/html/bartels.test.html), [trend](https://search.r-project.org/CRAN/refmans/trend/html/bartels.test.html), [DescTools](https://search.r-project.org/CRAN/refmans/DescTools/html/BartelsRankTest.html) ; [MathWorld, « Bartels Rank Test »](https://mathworld.wolfram.com/BartelsRankTest.html).
