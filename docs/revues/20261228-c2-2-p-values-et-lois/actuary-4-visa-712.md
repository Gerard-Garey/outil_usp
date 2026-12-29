# Avis d'`actuary` sur #712 (égalités de la p Monte-Carlo comptées à 1e-12 près)

## Visa sur les p-values : ACCORDÉ sur le moteur, tableau à compléter avant la séance

- **Moteur** : `02e2ce09e28691a7ab8b0787c1ce5695` (avant : `ab20fe85d9982fb5796e28f347091631`).
- **Tableau lu** : `b6ac62002bd157283999ee449114f3cc`.
- **Lignes couvertes**, toutes recalculées par moi avec les deux moteurs :

| Cas (B = 999) | p avant → après | Verdict |
|---|---|---|
| coin 7 × 7, graine 12, corrélation entre années de développement | 0,042 → 0,050 | `ECHEC` → `ALERTE` |
| coin 7 × 7, graine par défaut, même ligne | 0,046 → 0,048 | `ECHEC`, inchangé |
| Smirnov, T = 11 | 0,530 → 0,592 (loi de permutation : 0,591) | `INFO`, inchangé |

- **Ligne à ajouter, visée d'avance** : coin 6 × 6, graine 8, B = 199, p globale 0,100 → 0,095 (question 2).
- **Validité** : ce visa vaut pour le tableau complété si le moteur garde ce md5, si les lignes ci-dessus sont inchangées et si la ligne ajoutée vaut 0,100 → 0,095. Sinon, il faut me reconsulter.
- **Le changement de verdict relève du visa exprès du mainteneur.** Mon avis y est favorable :
  - 0,050 est la p de la statistique telle que le document la définit ; 0,042 dépendait du dernier bit d'arrondi.
  - La ligne corrigée porte déjà la phrase « Verdict sensible a l'alea de simulation » (`err_mc` ≈ 0,0099).

**À dire au mainteneur :**
- **Le cas n'est pas isolé à 7 × 7.** Sur 21 graines à B = 999, trois passent d'une p sous 0,05 à une p de 0,050 ou plus : 12, 18 (0,044 → 0,052) et 20 (0,046 → 0,052).
- **À 8 × 8, une p peut aussi bouger.** 3 graines sur 12 donnent +0,002 (exemple : 0,184 → 0,186), sans changement de verdict. La hausse maximale pour une simulation prise comme observée est de 0,018. Un verdict proche d'un seuil peut donc changer aussi à T = 8.

## 1. `fk_recalcul()` et l'oracle

**`fk_recalcul()` : oui, aligner les quatre copies dans ce commit.** C'est ce commit qui rompt leur contrat d'identité avec le moteur.

**Ne pas y appeler `engine_aplatir_ex_aequo()`.** Le contrôle perdrait son indépendance sur le point même qui change : une erreur de cette fonction passerait des deux côtés. Garder une écriture propre :

```r
tol <- 1e-12 * pmax(1, abs(v))
bas  <- findInterval(v + tol, tri)
haut <- N - findInterval(v - tol, tri, left.open = TRUE)
```

Réussites de K-F3 (contrôle d'identité avec le moteur) :

| Échantillon | Comptage actuel | Cette écriture |
|---|---|---|
| 40 calculs, B = 199, 6 × 6 et 7 × 7 | 36 | 40 |
| 56 calculs, B = 999, de 6 × 6 à 8 × 8 | 56 | 56 |

Points à respecter :
- **Écrire 1e-12 en dur**, sans lire `TOL_EX_AEQUO`. Ne pas prendre 1e-9 : ici chaque simulation est comparée à toutes les autres, et une tolérance large créerait de fausses égalités sur les statistiques continues.
- **Mettre à jour le commentaire de tête** (« c- = #{<= v} »). `test_copies_fk.R` exige quatre textes identiques.
- **Ajouter une assertion** sur des égalités perturbées, par exemple le cas 34/61 de `test_p_famille.R`.
- **#677** : sa spécification dit « Aucun script n'est à modifier » et cite le md5 `e627eba5…` de `calibration_mc_t8.R`. Ce md5 changera ; à noter avant la relance au gel. Le résultat à T = 8 n'est pas touché.

**Oracle : même alignement, dans un commit `tests:` qui suit.** Rien ne bloque aujourd'hui.
- **Le contrat est rompu ici aussi.** `m_rejet_oracle()` se dit identique à `engine_p_mc()` valeur par valeur. Sur 9 990 simulations 8 × 8, `CorrDev` à 0,10, il compte 988 rejets et le moteur 984. Le test passe parce que ses égalités sont exactes au bit.
- **Il y a trois copies** : `calibration_mc_mw_t8.R`, `niveau_mw_trapeze_t8.R` et `couverture_ic_sigma_mw_t8.R`.
- **La fonction du moteur est légitime ici.** L'oracle applique la règle de décision du moteur, il ne la contrôle pas, et `atome_cheval()` appelle déjà `engine_p_mc()`. Aplatir `S0` en tête des deux fonctions donne bien 984.
- **À revoir dans le même geste** : l'assertion de `test_outillage_mesure.R` (l. 635), « deux doubles distincts […] restent deux valeurs isolées », contredira la nouvelle règle.
- **Aucune mesure publiée n'est à refaire.** L'écart est de 4 sur 9 990.

`sw_p_loi_nulle()` et `mesure_correlation_cvm_ad_t8.R` peuvent rester tels quels : leurs statistiques sont continues.

## 2. Ajouter un cas où une p de famille change : oui

**Cas : coin 6 × 6, graine 8, B = 199.**
- p globale (« LC. Lecture conjointe ») : **0,100 → 0,095**.
- C'est la seule ligne dont une p change ; σ_USP est identique, le verdict reste `INFO`.
- J'ai vérifié ce cas avec les deux moteurs complets.

**Pourquoi c'est nécessaire : la p baisse.** Dans les quatre calculs touchés, l'effet va en sens inverse de celui des lignes :

| Calcul (B = 199) | p avant → après |
|---|---|
| 6 × 6, graine 3, globale | 0,165 → 0,155 |
| 6 × 6, graine 8, globale | 0,100 → 0,095 |
| 6 × 6, graine 9, globale | 0,205 → 0,195 |
| 7 × 7, graine 6, M3 | 0,035 → 0,030 |

La plus petite p observée n'y change pas, mais celle de certaines simulations monte, donc moins de simulations l'égalent. Une hausse est possible par raisonnement ; je n'en ai pas observé.

**Pourquoi B = 199** : à B = 999, aucune p de famille ne change sur 54 calculs distincts (6 × 6 et 7 × 7 : graines 1 à 20 et défaut ; 8 × 8 : graines 1 à 10, 12 et défaut). Il faut indiquer ce B sur la ligne.

**Ce que le texte du tableau doit dire de vrai :**
- « Trop petite » ne vaut que pour la p d'une ligne. Une p de famille peut varier dans les deux sens.
- « p de famille et p globale sont inchangés sur tous les cas » devient faux avec l'ajout.
- `juger_change()` exige des p de famille identiques : ce cas demande son propre jugement et son cas négatif.

## 3. « Cellule aberrante » au plancher 1 : acceptable tel quel

- **Condition d'un effet** : il faut une simulation à la fois supérieure à l'observée et à moins de 1e-12 d'elle. Une observée de 1e-14 seule ne change rien : p = 0,001 avant et après.
- **Mesure** : sur 63 904 simulations (6 × 6 à 8 × 8), la plus petite vaut 2,0e-8 ; aucune n'est sous 1e-12.
- **Argument** : à 8 × 8 (22 cellules), la probabilité qu'une simulation passe sous 1e-12 est d'au plus 2,2e-11 sous la loi de Student de référence. Cette loi n'est pas celle du bootstrap : c'est un ordre de grandeur.
- **Cas construit** : une simulation placée à 5e-13 fait passer p de 0,001 à 0,002, soit un pas, vers moins de sévérité.
- **Simulations à influence non bornée (p = 0)** : elles étaient déjà comptées, aucun changement.

La famille α a aussi une petite échelle (médiane 5e-4). Son plus petit écart entre valeurs est de 1,4e-10, plus de 100 fois la tolérance : aucun effet mesuré.

## 4. Textes de la spécification

**§ 2.3 : la phrase est juste.** Ce qui doit être vrai en plus :
- La fiche `fiche:p-famille` définit ses comptes par « ≥ » et « ≤ » : elle doit dire qu'ils suivent la même tolérance.
- `sec:ex-aequo` doit citer ce second usage du plancher 1. « Ni les autres statistiques […] » reste vrai du calcul des statistiques, plus du comptage.
- **Ne pas écrire que l'ancien comptage rendait le test invalide ou trop sévère en niveau.** Le § 2.2 de la spécification va trop loin sur ce point. Départager des égalités par l'arrondi laisse un test de rang valide dans le cas idéal échangeable. Le défaut est ailleurs : la p dépendait du dernier bit et n'était pas celle de la statistique décrite.

**§ 2.4 : à corriger.** « De l'ordre de 0,002 » est surestimé.
- **Mesure à 8 × 8** (10 graines, simulations prises comme observées, donc tirées du bootstrap et non du plan de calibration) : baisse du taux de 0,0004 au seuil 0,10 et de 0,0001 au seuil 0,05. La hausse moyenne de p, 0,0016, concorde avec la spécification, mais elle ne se transmet pas entière au taux.
- **Ce qui doit être vrai** : baisse attendue inférieure à 0,002, très en dessous de l'erreur de simulation, niveaux non remesurés.
- **Portée** : la réserve couvre les niveaux et les puissances de `mw:m3cor` et de `sec:calib-mc-mw`. Pour les p de famille de M1 à M3 et la p globale, ne pas annoncer de baisse : sur ces 10 calculs, leur taux au seuil 0,10 est inchangé.

« Lognormal, T = 8 : aucun effet » reste juste. Les 32 statistiques des cinq références lognormales n'ont aucune valeur à deux écritures.

## 5. Pour un relecteur de l'ACPR

> Pour juger un test, l'outil compte les simulations au moins aussi extrêmes que la valeur observée, égalités comprises. Certaines égalités étaient manquées, parce que l'ordinateur écrivait deux nombres égaux avec une différence infime.
> Elles sont désormais toutes comptées. La p-value d'un test peut monter un peu ; celle qui résume plusieurs tests peut varier dans les deux sens.
> Le paramètre USP ne change dans aucun des cas du tableau, et les sept cas de référence sont identiques.
> Sur un triangle de contrôle réduit à 7 années, un test passe d'« échec » à « alerte » : sa p-value, 0,050, est exactement au seuil.

## Retour

- **Statut** : `complet` sur les quatre questions. Le visa attend l'ajout au tableau.
- **Vérifié** : les mesures ci-dessus ; les trois lignes du tableau ; p de ligne identiques sur les sept références ; `test_p_famille.R` (29 sur 29) et `test_copies_fk.R` (27 sur 27) sur l'arbre indexé, que je n'ai pas modifié. Scripts : `/tmp/claude-0/s/784234532199/scratchpad/actuary712/`.
- **Hypothèse** : les niveaux publiés baissent comme dans ma mesure faite sur le bootstrap.
- **Non vérifié** : batterie complète ; tableau non relancé par son script ; autre plate-forme ; rapport d'`audit`, non lu.
- **Décisions à prendre** : verdict du coin 7 × 7, graine 12 (mainteneur).
- **Critères déclenchés** : changement de verdict ; écart avec la spécification antérieure d'`actuary` sur deux points (§ 2.2, sens et niveau ; § 2.4, ordre de grandeur).
- **Textes que je fournis** : les trois lignes de code et le texte pour l'ACPR. Une autre consultation doit les relire s'ils entrent dans un fichier.
- **Constats hors périmètre** : aucun.
- **Prochaine action** : `coder` aligne les quatre `fk_recalcul()` et ajoute le cas 6 × 6, graine 8, B = 199 ; relancer le tableau, le faire relire par `audit` sur le diff, puis tenir la séance. L'oracle suit dans un commit `tests:`.
