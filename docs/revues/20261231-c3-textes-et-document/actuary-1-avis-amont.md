> *Rédigé par l'agent actuary (IA), fiche `actuary-approfondi`, 31/12/2026. Lecture seule : rien n'a été écrit dans le dépôt ni sur GitHub.*

# Avis amont de C3 : textes du document et annotation de l'ADR 0005

**En bref**
- **81 remplacements prêts à poser** (§ 7), essayés ensemble sur une copie hors dépôt : compilation sans erreur, `concordance_doc_moteur.R --strict` à 0 écart, `controle_doc_nd.R --bloquant` en code 0 (aucune fiche en violation).
- **Aucun ne demande de toucher `R/`, `app.R` ou une référence.** Aucun résultat ne change.
- **#691** : la condition sur les triangles retirés est réelle, et elle est tenue sur les 4 000 carrés de #612 (zéro retirage). K2b était donc bien acquis par construction.
- **Le plan se trompe sur un point (#677)** : ni « 26/12/2026 » ni un md5 ne peuvent figurer dans le `.tex` (motifs interdits A10 et A11). Le `.tex` renvoie au fichier de résultats ; dates et empreintes vont au dossier de suivi.
- **Tous ces textes sont dictés par `actuary`** : une autre consultation les relit en place. `regulatory` relit 7a à 7e, 3 et 2b.

Marques : **[V]** vérifié, **[S]** repris d'une source versionnée, **[H]** hypothèse. Moteur mesuré : `R/engine.R`, md5 `628769146d46e15757a2a46365c1a0d4`. Lignes du `.tex` à `847ddff7`.

## 1. #689, avec AB m-2 et AB m-4 (blocs 1a à 1e)

Chiffres relus **[V]** dans `docs/tableaux/20261018-issue229-p-conditionnelle-regime.md`, T1 bis, seuil 0,10. Les lignes citées pour J2 sont identiques dans le fichier du 10/10.

| Au bord δ̂* = 1 | p marginale | p conditionnelle au régime (V3b) |
|---|---|---|
| Mann-Kendall, J2 (722) | 0,0305 [0,0192 ; 0,0458] | 0,0803 [0,0616 ; 0,1026] |
| Breusch-Pagan studentisé, J2 | 0,1205 [0,0976 ; 0,1465] | 0,0554 [0,0399 ; 0,0747] |
| Breusch-Pagan studentisé, J1 (995) | 0,1276 | 0,1095 |

- Le motif du rejet cite aussi J1, où V3b améliore Breusch-Pagan : l'omettre serait partial.
- Durbin-Watson dans un ordre défavorable **[V]** (`20261225-issue661-regime-ordre-volumes.md`) : 0,1349 [0,1204 ; 0,1504] sous IV ; intervalle au-dessus de 0,10 sous I, II et IV, non sous III.
- **C., G. et M4** n'ont pas de ligne de famille ; seules D. et M2 en ont une dont la puissance n'est pas mesurée contre leur écart.

**Ligne à ajouter au corps de #676** :

> - [ ] au bord δ̂ = 1 (CV-1 de la revue du 26/12, #689) : niveau, et puissance contre une tendance de 2 écarts-types, de la p exacte, de la p de Monte-Carlo marginale et de la p conditionnelle au régime (V3b), pour Mann-Kendall, Durbin-Watson, les suites, Spearman / volume et Breusch-Pagan studentisé, dans l'ordre réel et dans l'ordre défavorable des volumes des plans I à IV ; critère fixé avant l'exécution, par rapport au seuil nominal et à la taille ; la p retenue au bord est reposée ensuite

## 2. #691 et 5b m-12 (blocs 2a à 2f), ADR 0005

### 2.1 La condition : confirmée, et tenue sur #612

**La formulation d'AR-2 est corrigée.** Texte retenu : « à tirages égaux, et tant qu'aucun triangle simulé du carré n'est retiré pour sa seule dernière cellule ». `bootstrap$cumuls_retires = FALSE` sur le carré suffit.

**« Sans alignement, l'égalité est en loi » est inexact sans condition.**
- La loi du carré est celle du trapèze *sachant* la dernière cellule positive.
- L'égalité en loi demande donc que ce retrait soit impossible. S'il est possible mais rare, les deux lois diffèrent d'autant moins.

| Mesure | Résultat |
|---|---|
| 8 × 8 contre 8 × 7, et Taylor-Ashe 10 × 10 contre 10 × 9, B = 99, tirages alignés **[V]** | 13 statistiques, 99 réplications et 25 lignes (type, statistique, p, `p_min`, verdict) identiques ; Alpha au bit |
| Champs qui diffèrent encore entre 8 × 8 et 8 × 7 **[V]** | `estim` et `detail` des deux lignes M6 ; MSEP 39 798 contre 19 915 ; σ_USP 0,04978 contre 0,04671 ; `sigma_boot` |
| Contre-exemple de `coder` (`retirage3.R`), rejoué **[V]** | 99 réplications sur 99 et 11 p sur 13 diffèrent |
| **Plan de #612**, colonne `cumuls_retires` des valeurs brutes **[V]** | **0 sur 4 000 carrés**, soit 0 retrait sur 3 996 000 triangles simulés ; de même sur les trapèzes |
| Statistiques observées, 8 × 7 contre carré, #612 (4 relues : PenteIntra, DW, Alpha, MinP4) **[V]** | identiques sur 4 000 triangles sur 4 000 |

**Réponse à la session** : sur les triangles de K2b, la réserve n'est pas seulement négligeable, elle ne s'est jamais appliquée.

### 2.2 Portée du premier quartile : une fausse alerte statistique

- La lecture du 25/11 jugeait +0,013 (14 contre 1, p = 0,001) significatif même après correction sur huit comparaisons.
- Or la propriété tient aussi dans ce quartile **[V]** : 74 triangles à r ≤ 0,0287, réplications identiques au moteur actuel ; 66 sur 66 **au moteur même de #612** (md5 `5bffa722…`, variante V2 substituée, B = 99).
- L'écart ne vient donc que de tirages non alignés. Il disparaît d'ailleurs à 0,10 (6 contre 7) **[V]**.

### 2.3 Annotation de l'ADR 0005 : corrigée

Le renvoi proposé l. 292 par `architect` est bon. Remplacer trois paragraphes de son texte ; le reste est **validé**.

```markdown
**La propriété.** Avec la convention V2, un carré et le même triangle privé de sa dernière colonne ont les mêmes statistiques observées. À tirages alignés, et tant qu'aucun triangle simulé du carré n'est retiré pour sa seule dernière cellule (cumul non strictement positif, #257), ils ont aussi les mêmes réplications, donc les mêmes p-values et les mêmes verdicts. Il suffit que `bootstrap$cumuls_retires` soit `FALSE` sur le carré ; un contre-exemple construit, où ce retrait a lieu, change 99 réplications sur 99 et 11 p-values de Monte-Carlo sur 13. Sans alignement, l'égalité est en loi si ce retrait est impossible ; sinon les deux lois diffèrent, d'autant moins qu'il est rare. La dernière colonne du carré n'a qu'un facteur, donc aucun résidu ; elle est tirée la dernière et n'alimente aucune cellule. La propriété ne vaut ni pour la MSEP, ni pour σ_USP, ni pour `sigma_boot` et l'intervalle bootstrap, ni pour les champs `estim` et `detail` des deux lignes M6.

**Preuve.** `tests/unitaires/test_merz_wuthrich_trapeze.R`, à B = 99 (commit `<SHA du test de #691>`) : 8 × 8 contre 8 × 7, sans triangle retiré ; témoin négatif 8 × 7 contre 8 × 6, où échouent les douze statistiques hors Alpha (à l'observé et dans les réplications), Alpha dans les réplications et les p-values de Monte-Carlo, Alpha à l'observé restant le même. Sur le plan de #612, la condition est tenue partout : `cumuls_retires` vaut 0 pour les 4 000 carrés (999 réplications chacun ; `docs/tableaux/20261123-issue612-simulation-jm1-trapeze-brut.tsv`).

**Ce qui se lit autrement** (annotation du 25 novembre 2026, « Ce qui est établi », point 2, et Décision, point 3). La condition étant tenue sur ce plan, K2b compare deux taux qui estiment la même quantité : il était acquis par construction, à l'aléa près de tirages non alignés, auquel tiennent les écarts mesurés (+0,0005 à +0,005). L'écart du premier quartile (+0,013 à 0,05, 14 décisions contre 1), jugé significatif le 25/11, et le « reste à faible r » de la Décision relèvent du même aléa : l'identité a été vérifiée à tirages alignés sur 66 triangles de ce quartile, au moteur de la mesure (B = 99, sans script versionné). K2 n'étant tenu que par K2b, il n'est pas un appui indépendant de V2.
```

### 2.4 Excès sur 8 × 6

- A6 § 10 est exact **[V]**, relu au tableau de #612.
- Je l'ai fondu avec la propriété en un seul texte par passage, et ajouté l'excès du 8 × 7 à 0,10, seuil par défaut.

## 3. Encadré l. 11198-11219 (bloc 3) : à corriger

Trois affirmations ne tiennent pas face au moteur **[V]** :
- **« la seule sur laquelle les p-values exactes et asymptotiques sont valides »** : l'exactitude ne vaut qu'à π̂ constant (R7), et aucune p asymptotique n'est retenue ni établie à T = 8 ;
- **« la seule »** oublie les tests de H1, exacts sur r_t ;
- **la « bascule de l'application » n'existe plus** : une case par ligne, u_t décochée par défaut.

Inchangés : la phrase sur B(5)(d) et C(5)(d), et les titres « Où la bascule est légitime », qui parlent du choix de base et non de l'application.

## 4. #677 (blocs 4a à 4h)

| Consigne de V § 3.2 | Suite |
|---|---|
| « au moteur livré » | faux depuis C2-2 : « à un état ultérieur du moteur, consigné en tête du fichier » |
| « n'a pas été contrôlée » devient faux | **redevenu vrai** pour le moteur courant et pour Merz-Wüthrich : la phrase dit les deux |
| Chiffres de Bartels, J1 et J2 | exacts **[V]** ; corrélation 0,83 et 150 rejets communs recalculés |
| 768 000 cellules, 0 différence | recompté **[V]** |
| 0,1178 et 0,0617 (p sur les innovations) | versionnés **[V]** : tableau T5 de #661 |

**Mesure complémentaire [V]** : j'ai rejoué 40 réplications (J1 et J2, 1 à 10 et 1991 à 2000) au moteur **actuel**. Les 1 280 p de Monte-Carlo et 1 920 p retenues sont identiques aux valeurs du 26/12. C'est un sondage : il ne remplace pas la relance au gel et ne se cite pas dans le `.tex`.

**À verser au dossier de suivi** (`IV.md`, `sec:calibration-mc`) :

> **Historique (C3, #677).** Seconde exécution de la calibration lognormale, 26/12/2026 (`docs/tableaux/20261226-issue297-calibration-famille-ln.md`) ; visa `docs/revues/20261226-revue-version-4.0.0-2/actuary-677-visa.md`. Relance complète prévue au gel, C2-2 ayant changé le bootstrap et les p de famille.
> **Correspondance SHA.** `66502cac` = moteur mesuré (md5 `028bd6e01248871ea0463f594504b4e1`, sans commentaires `bf572412fb07c7f6bfca3f2102b44b83`), brut md5 `c2c2157551aa4199b929287ceaa08e18`.
> **Mesures.** Rejeu de 40 réplications au moteur `628769146d46e15757a2a46365c1a0d4` : 1 280 p de Monte-Carlo et 1 920 p retenues identiques (sans script versionné).

## 5. #734 (blocs 5a à 5z, 5A à 5H)

| Texte | Verdict |
|---|---|
| A6 § 7 a (Grubbs), c (Spearman) | valables tels quels **[V]** |
| A6 § 7 b (centrage) | valable **[V]** ; la fin de phrase, sur la constance à la tolérance près, est juste et reste |
| A6 § 7 d (variance) | valable : −5,146·10⁻⁸ mesuré **[V]** |
| A6 § 6.2 (`mw:m3cor`) | valable, 0,359 et 0,269 remesurés **[V]** ; « au lieu de » réécrit, le sens était inversé. Mack relu par A6 **[S]**, non par moi |
| A6 § 7, profil en γ (#735) | valable, avec sa cause. Écart jusqu'à 0,093 ; 19 jeux sur 200 au-dessus de 0,01 (volumes de J2) **[V]** |
| A6 § 6.1 complété par A1 | valable, resserré. Cellules (0, 2) et (1, 4) confirmées **[V]** |
| S5, trois phrases | valables ; la deuxième intègre l'aide `note_bandes()` |
| S5, l. 17842-17844 | **ne pas ajouter** : `mw:m1a` est à 14 962 caractères sur 15 000, et le bloc 5l le dit déjà |
| C2-4, nom des CSV | non retenu, facultatif |

- **#732** : formes admises et refus exécutés un à un **[V]**. Restent **[S]** la conversion d'`integer64` avec `bit64` chargé, le refus `xts` et les attributs du triangle.
- **l. 6359** (`usp_charger()`) : reste vraie, rien à changer.
- **D'Agostino** : le motif à T ≥ 8 n'est atteint qu'en appel direct **[S]**.

## 6. Mineurs de #705 et #736, et points de la session

| Constat | État | Bloc |
|---|---|---|
| AR m-1 | exact | 6b, 6c |
| AR m-2 | **en partie périmé** : le compte « dix-huit » n'est pas dans le `.tex` ; reste « pas de p-value, donc pas de niveau » | 6a |
| AR m-3 | exact, plus une occurrence l. 21758 ; l. 20710 et 11781 peuvent rester (principe, non condition) | 6d à 6f |
| AR m-7, m-8 | exacts | 6g à 6j ; 6l |
| 3 m-3 | exact **[V]** : à T = 6 et 7, la ligne E. est absente à α = 0,10 et 0,20, présente à 0,25 | 6m |
| 3 m-5 | exact **[V]** : 1 jeu au bord sur 140 (J1) et 12 sur 122 (J2) non monotones, sans script versionné | 6n |
| 3b m-11 | exact **[V]** | 6o |
| 3b m-12 | exact **[V]** : 4,0·10⁻¹⁶ et −8,2·10⁻¹⁶, zéros machine | 6p, 6q |
| 3b m-13 | exact **[V]** : `ks.test()` bascule à n₁n₂ = 10 000 | 6k |
| 5b m-10 | exact **[V]** : 6 × 6, N = 5, non applicable ; N = 6 et 7, diagnostic | 6r, 6s |
| 5b m-11 | exact **[V]** | 6t, 6u |
| 5b m-13 | exact **[V]** : cinq cellules, de 0,043 à 0,095 | 6v |

**#692 (bloc 7a).** La réserve d'`architect` est fondée : le texte cité par `regulatory-2` porte sur la **révocation**, non sur l'octroi. Ma phrase cite les deux passages, donne la conclusion comme un raisonnement et dit l'objection possible. Je n'ai relu ni l'acte 2015/498 ni R. 352-5.

**G m-5 (blocs 7b à 7e).** Confirmé aux quatre lieux (l. 4225, 6910, 7607, 11482). Le document lui-même (l. 4268-4270) dit « en général » et que le terme commun est nul si tous les sinistres sont éteints dans l'exercice. Nuance complète l. 4225, « en général » aux trois autres.

**Condensation déjà faite dans les blocs**

| Fiche | Caractères avant → après | Retiré ou resserré |
|---|---|---|
| Durbin-Watson | 10 486 → 10 481 | phrase d'annonce, redite de la rubrique 5 |
| Spearman | 10 497 → 10 442 | redites de l'exemple |
| QQ-plot | 10 479 → 10 478 | — |
| `p-famille` | 10 449 → 10 467 | — |
| `mw:m1` | 13 809 → 13 835 (sur 14 000) | — |
| `mw:m3acc` | 10 229 → 10 350 | — |
| `mw:m4gr` | 13 993 → 13 958 | redites de la rubrique 4 (5E à 5H) |

Sans 5E à 5H, `mw:m4gr` s'étendait sur **quatre pages**, donc en violation : ne pas les séparer de 5v.

## 7. Textes à poser

**Format.** `R a-b` : remplacer les lignes a à b. `I n` : insérer après la ligne n. `S n` : vers la ligne n, remplacer ce qui précède `===` par ce qui suit. Numéros d'origine : poser du bas vers le haut, ou se repérer au texte.

**Fichier de référence**, sans risque de recopie : `/tmp/claude-0/s/234318470667/scratchpad/t2/textes.txt` (md5 `5ae51b15237734d611c02550452f1405`), posé par `/tmp/claude-0/s/234318470667/scratchpad/t2/app.py`. **À verser à côté de ce rapport.** En cas d'écart, il fait foi.

```latex
@@1a R 8822-8822
  $\hat\delta$ au bord (variante V3h) et simulée sous le même modèle ajusté, ne corrige pas cet effet (alinéa suivant). Une
  p-value de Monte-Carlo conditionnelle au régime du bord (variante V3b, section~\ref{sec:calibration-mc})
  le corrige sur J2~: sachant $\hat\delta^{*} = 1$ (722 réplications sous le modèle ajusté), au seuil $0{,}10$,
  Mann--Kendall rejette dans $0{,}0305$ $[0{,}0192~;~0{,}0458]$ des cas avec la p-value marginale et dans
  $0{,}0803$ $[0{,}0616~;~0{,}1026]$ avec la p-value conditionnelle, pour une taille lissée de $0{,}0711$.
  L'outil ne la retient pas au bord, pour deux motifs. Elle y agit en sens contraire sur Breusch--Pagan
  studentisé, seul test de~H2, dont le taux passe de $0{,}1205$ $[0{,}0976~;~0{,}1465]$ à $0{,}0554$
  $[0{,}0399~;~0{,}0747]$ (sur J1, de $0{,}128$ à $0{,}110$, plus près du seuil)~; et son niveau n'est mesuré
  dans aucun ordre des volumes défavorable à Mann--Kendall, où l'écart est libéral (constats de simulation,
  tableau~T1~bis de \code{docs/tableaux/}\allowbreak\code{20261018-}\allowbreak\code{issue229-p-conditionnelle-regime.md}).
  La loi de permutation de
@@1b R 8965-8968
  plans, il est compatible avec la référence ou en écart mineur du côté conservateur~; leur
  puissance, mesurée sous plans pour une partie des familles et des alternatives, est le plus
  souvent faible, les familles ne sont pas spécifiques, et celle de D. et de M2 n'est pas mesurée contre
  les écarts qu'elles visent~; C., G. et M4 n'ont pas de ligne de famille
  (tête de la section~\ref{sec:lecture-conjointe}).
@@1c S 12312
sur J2, au bord~1, la p-value de Monte-Carlo rejette à $0{,}10$ dans $0{,}0305$ des réplications (taux conditionnel, sans référence exacte), d'où son conservatisme.
===
sur J2, au bord~1, la p-value de Monte-Carlo rejette à $0{,}10$ dans $0{,}0305$ $[0{,}0192~;~0{,}0458]$ des réplications (taux conditionnel, sans référence exacte), d'où son conservatisme~; une p-value conditionnelle au régime du bord (V3b) y rejetterait dans $0{,}0803$ $[0{,}0616~;~0{,}1026]$, mais l'outil ne la retient pas (motifs~: section~\ref{sec:t8}).
@@1d R 13846-13846
\emph{Le centrage}~: la statistique est
@@1e R 13852-13857
\emph{Le niveau}~: sous $\pi_t$ constant, il est $\alpha$ par construction, la loi de $\mathrm{DW}$ étant
continue, mais non conditionnellement à $\hat\pi_t$ constant. Dans ce régime
(section~\ref{sec:base-residus}, quatre plans), le taux est compatible avec $\alpha$ dans l'ordre
des volumes de chaque plan, sauf un écart mineur
conservateur ($0{,}0414$ $[0{,}0355~;~0{,}0479]$ à $0{,}05$, $\delta = 0$)~; dans un ordre défavorable, il
dépasse $0{,}10$ sous trois plans, jusqu'à $0{,}1349$ $[0{,}1204~;~0{,}1504]$~: un rejet y prouve
moins. Les bornes $d_L/d_U$, établies pour des résidus de moindres carrés, ne sont pas
utilisées. Le test ne détecte par ailleurs qu'une dépendance d'ordre~1.
@@2a R 7158-7164
déterministe, les données observées étant alors de probabilité nulle sous la loi de référence. Le
choix repose sur une mesure sous un plan, à $T = 8$, et non sur un théorème
(§\ref{sec:trapeze-niveau})~: sur les mêmes triangles, il réduit, sur $8\times7$, l'excès de rejet de la
pente relative que donnerait la valeur de la règle, ne dégrade le niveau d'aucune ligne
sur $8\times5$ et $8\times6$ au-delà d'une marge fixée avant la mesure, ne laisse aucune
distorsion matérielle libérale dans un cas à règle nulle, et laisse la couverture de l'intervalle
bootstrap pratiquement inchangée. Que le $8\times7$ ait alors le niveau du carré n'est pas un résultat de
cette mesure, mais une conséquence du calcul (carré privé de sa dernière colonne, ci-dessous, dont la condition y est tenue). Pour chaque triangle
@@2b I 7209
\emph{Carré privé de sa dernière colonne~: même batterie, par construction.} Avec la convention ci-dessus, un triangle carré
$n\times n$ et le trapèze $n\times(n-1)$ obtenu en lui retirant sa dernière colonne ont les mêmes statistiques
observées. À tirages égaux, et tant qu'aucun triangle simulé du carré n'est retiré pour sa seule dernière
cellule (cumul non strictement positif), leurs treize statistiques sont aussi identiques dans chaque réplication, donc
leurs p-values, p de famille et p globale comprises, et leurs verdicts. Il suffit que \code{bootstrap\$cumuls\_retires}
soit \code{FALSE} sur le carré. À tirages différents, l'égalité est en loi si un tel retrait est impossible~; s'il
est possible, les lois de référence diffèrent, d'autant moins qu'il est rare. C'est une propriété du calcul, non une approximation statistique
ni un constat de simulation. La dernière
colonne du carré ne porte qu'un facteur individuel, donc aucun résidu~; tirée la dernière, elle n'alimente
aucune autre cellule. La colonne précédente a, dans les deux triangles, les mêmes résidus et est tirée
avec la même variance, première ligne de D(5)(d)(ii), qui est l'estimateur direct du trapèze. La propriété ne vaut ni pour la MSEP, ni pour
$\sigma_{\mathrm{USP}}$, ni pour \code{sigma\_boot} et l'intervalle bootstrap, ni pour l'estimation et le commentaire
des lignes de~M6. Elle ne vaut que pour la colonne à un seul facteur~: un $8\times7$ et un $8\times6$ n'ont pas la même
batterie. L'égalité à tirages égaux et le contre-exemple du $8\times6$ sont contrôlés par le test unitaire cité ci-dessus.

@@2c R 17239-17241
convention, n'y est pas celle du moteur. Le constat ne se transpose ni à d'autres paramètres ni à
d'autres géométries, à deux exceptions près, exactes par construction (section~\ref{sec:boot-mw})~: un
trapèze à colonne $J-1$ dégénérée se ramène à la géométrie plus courte d'une colonne, et le $8\times7$ a la
batterie du carré $8\times8$ dont il est la troncature (aucun triangle simulé n'a été retiré dans cette mesure), de sorte que leurs taux ci-dessous estiment la même
quantité et ne diffèrent que par les tirages~; aucun théorème ni aucune littérature retrouvée ne couvre ces tests bootstrap
@@2d R 17253-17262
\item \emph{pente relative} (fiche~\ref{mw:m1}), \textbf{libérale sur $8\times7$, plus faiblement sur
  $8\times6$}~: sur $8\times7$, à $0{,}05$, $0{,}0605$ sous N comme sous E pour $\rho = 0{,}048$ (écart
  mineur), soit un excès sur le témoin de $+0{,}008$ $[0{,}003~;~0{,}012]$ (N) et $+0{,}0175$
  $[0{,}012~;~0{,}021]$ (E)~; à $0{,}10$, seuil par défaut, $+0{,}014$ $[0{,}009~;~0{,}017]$ et $+0{,}017$
  $[0{,}012~;~0{,}020]$. Le carré, de même niveau par construction, donne à $0{,}05$ $+0{,}0075$ et
  $+0{,}0125$ sous d'autres tirages. Sur $8\times6$, l'excès est plus faible~: à $0{,}10$, $+0{,}008$
  $[0{,}002~;~0{,}013]$ (N, taux $0{,}1075$, classe compatible) et $+0{,}0065$ $[0{,}001~;~0{,}011]$ (E, taux
  $0{,}1125$, écart mineur)~; à $0{,}05$, $+0{,}0055$ $[0{,}001~;~0{,}009]$ sous E, non établi sous N.
  Aucun excès n'est décelé sur $8\times5$. Mécanisme, \emph{appuyé par une mesure appariée sous le plan}~: la
  pente relative, de poids $C(i,j)\,\hat f_j^2/\hat\sigma_j^2$, n'est pas invariante par un
  changement d'échelle d'une seule colonne~; simulée avec la valeur de la règle, qui sous-estime
  ici fortement $\sigma^2_{J-1}$ (ci-dessus), la colonne $J-1$ du $8\times7$ porterait l'excès à $+0{,}0195$ (N)
  et $+0{,}0275$ (E) à $0{,}05$~; la convention lui rend la loi de référence du carré. Par quart du rapport de la règle à l'estimateur direct (lecture descriptive faite après la
@@2e S 17272
\end{itemize}
===
\end{itemize}
D'autres cellules sont classées en écart mineur (homogénéité de $f_j$, ordonnée à l'origine, exposant
de variance, suites, entre autres)~: voir le tableau du fichier cité.
@@2f S 17698
variance M2. Sur un trapèze, son niveau est libéral sur le $8\times7$ du plan mesuré, d'un excès de
l'ordre de celui du carré~: une \code{ALERTE}
===
variance M2. Son niveau est libéral sur le $8\times7$ du plan mesuré, qui a par construction la batterie
du carré, et plus faiblement sur le $8\times6$~: une \code{ALERTE}
@@3 R 11198-11218
\textbf{Usage recommandé.} Pour les tests calculés sur les deux bases, la base $z_t$ est celle du
dossier~: c'est elle
qui teste les hypothèses dans le modèle réglementaire, dont elle reprend la pondération
$\hat\pi_t$ (B(5)(d), C(5)(d)). Les p-values exactes n'y sont attribuées qu'à $\hat\pi_t$ constant
(règle~R7)~; ailleurs, la p-value retenue est de Monte-Carlo, et aucune p-value asymptotique n'est retenue
sur l'une ou l'autre base, la qualité de ces approximations à $T = 8$ n'étant pas établie. La base $u_t$ est
un \emph{contrôle de cohérence de la pondération}, \textbf{sous la condition
que cette pondération existe}~: elle vérifie que les conclusions
d'indépendance et de stabilité ne sont pas un artefact des poids $\hat\pi_t$.
Une divergence marquée entre les deux bases sur un même test
signale que le résultat dépend du modèle plutôt que des données, et doit être
documentée. \textbf{Lorsque $\hat\pi_t$ est constant, ce contrôle est sans
objet} et les cinq lignes correspondantes sont des quasi-doublons de leurs
homologues sur $z_t$~: elles ne doivent pas être lues comme cinq vérifications
supplémentaires (voir « Ce contrôle est sans objet lorsque $\hat\pi_t$ est
constant », plus haut dans cette sous-section, et le champ \code{detail} de ces
lignes, qui porte la réserve)~; le moteur les restitue alors en diagnostic,
sans verdict (règle~R15, section~\ref{sec:nature}), et la ligne sur $z_t$ fait foi, qu'elle porte ou non un
verdict. Les deux bases sont calculées systématiquement par le moteur et
figurent toutes deux dans l'export~; dans l'application, une case par ligne choisit les lignes affichées,
celles de la base $u_t$ étant décochées par défaut, sans effet sur le calcul.
@@4a R 8429-8432
par défaut, est inchangé. Les p-values ne sont pas écartées pour leur qualité --- le niveau de la p-value de
Monte-Carlo de ces lignes est mesuré à la section~\ref{sec:calibration-mc} ---~: c'est la
domination, la désignation d'une seule ligne ou le rattachement qui retire le verdict, et aucune
@@4b R 20580-20582
restant des diagnostics. Sur les cas de référence, le moteur courant donne à chaque ligne un nombre
de membres de cette composition. En méthode lognormale, une seconde exécution, aux mêmes graines et à un
état ultérieur du moteur, a rendu les mêmes p-values au bit près sur les 4\,000 jeux
(section~\ref{sec:calibration-mc})~; l'égalité n'est établie ni pour la méthode Merz--Wüthrich, ni avec le moteur
courant. \emph{Statut}~: constats de simulation sous ces quatre plans~;
@@4c S 20981
Cox--Stuart), la \emph{taille lissée} $P(p_{\mathrm{mc}} < \alpha)$ sous la loi échangeable à
$T = 8$ sans ex \ae quo et $B = 999$, qui tient compte
===
Cox--Stuart), la \emph{taille lissée} $P(p_{\mathrm{mc}} < \alpha)$ sous la loi échangeable à
$T = 8$ sans ex \ae quo et $B = 999$~; établie sous échangeabilité, elle est approchée ici, le modèle étant réajusté
dans chaque réplication, et tient compte
@@4d R 21031-21034
Cox--Stuart 0 sur $2\,000$ contre $0{,}0006$~; la statistique de Bartels, absente du moteur de cette
mesure, est mesurée par la seconde exécution décrite ci-après (taille lissée à $B = 999$~: $0{,}0932$ et $0{,}0447$, contre des
tailles atteignables de $0{,}0961$ et $0{,}0470$~; référence que lui associe
\code{tests/calibration\_mc\_t8.R})~; de même la ligne de Shapiro--Wilk à loi nulle
@@4e I 21102
\emph{Seconde exécution, statistique de Bartels comprise.} Le même script, sur les mêmes jeux et aux
mêmes graines, a été exécuté à un état ultérieur du moteur, consigné en tête du fichier
\code{docs/tableaux/}\allowbreak\code{20261226-}\allowbreak\code{issue297-}\allowbreak\code{calibration-}\allowbreak\code{famille-ln.md}
(valeurs brutes de même préfixe). Les 192 colonnes communes aux deux fichiers de valeurs brutes y sont
identiques au bit près sur les 4\,000 jeux~: preuve que le calcul est le même à ces deux états, non
réplication indépendante. Cette preuve ne porte ni sur le moteur courant, postérieur, ni sur les méthodes de réserve.
L'exécution ajoute la statistique de Bartels, dont la p-value est restituée sans être retenue. Sa p-value de
Monte-Carlo est inférieure à $0{,}10$ dans $0{,}1025$ $[0{,}0895~;~0{,}1166]$ des jeux de J1 et $0{,}1035$
$[0{,}0905~;~0{,}1177]$ de ceux de J2, et à $0{,}05$ dans $0{,}0455$ $[0{,}0368~;~0{,}0556]$ et $0{,}0515$
$[0{,}0422~;~0{,}0621]$~: compatible avec la taille lissée ($0{,}0932$ et $0{,}0447$) sur les deux jeux et aux
deux seuils. Les jeux de même rang de J1 et de J2 partagent leurs innovations (corrélation de $0{,}83$ entre les p-values
de Bartels, 150 rejets communs à $0{,}10$, recalculés sur les valeurs brutes)~: ce ne sont pas deux
confirmations indépendantes, et aucun taux réuni n'est donné.

@@4f S 21142
$0{,}125$ des 722 au bord~1, et White, à $0{,}05$, dans $0{,}020$ des réplications au bord~0.
===
$0{,}125$ des 722 au bord~1, et White, à $0{,}05$, dans $0{,}020$ des réplications au bord~0.
Pour Bartels (seconde exécution ci-dessus), seul J2 au bord~1 exclut la taille lissée, en écart mineur
libéral~: $0{,}1191$ $[0{,}0964~;~0{,}1450]$ à $0{,}10$ et $0{,}0623$ $[0{,}0458~;~0{,}0825]$ à $0{,}05$ (722
réplications). La p-value exacte y va dans le même sens ($0{,}1089$ et $0{,}0543$, section~\ref{sec:base-residus},
plan~II), et une p-value exacte calculée sur les innovations, sans aucun ajustement, plus encore ($0{,}1178$ et
$0{,}0617$, tableau~T5 du fichier de cette section)~: l'écart est attribué au tri des jeux par le régime, non à la p-value.
@@4g R 14111-14112
\emph{Niveau de la p-value de Monte-Carlo sous le modèle ajusté} ($R = 2\,000$, $B = 999$,
section~\ref{sec:calibration-mc})~: J1, $0{,}1025$ à $0{,}10$ et $0{,}0455$ à $0{,}05$~; J2, $0{,}1035$ et
$0{,}0515$~; compatible avec la taille lissée ($0{,}0932$ et $0{,}0447$), sur des jeux qui partagent leurs innovations.

\emph{Puissance des p-values exacte et de Monte-Carlo restituées}, à l'état du moteur du fichier, où la
ligne était de type test et retenait la première à $\hat\pi_t$ constant, la seconde sinon. Constat de
@@4h S 14119
$\alpha = 0{,}10$ (J1~/ J2)~: niveau $0{,}123$
===
$\alpha = 0{,}10$ (J1~/ J2)~: au point nul, $0{,}123$
@@5a S 15341
(borne algébrique, citée dans le commentaire de la ligne)
===
(borne algébrique)
@@5b R 14356-14358
ou volumes constants)~; à $\hat\delta = 0$ avec des volumes variables, elle ne tient pas. Le
commentaire distingue deux cas, $\hat\pi_t$ tenu pour constant et $\hat\pi_t$ variable ($\hat\delta = 0$ à
volumes variables, ou $\hat\delta$ intérieur), et, dans le premier, la constance exacte
de la constance à la tolérance près.
@@5c R 12210-12215
le prenne pas pour un effet de la saisie dégénérée, le commentaire porte, après la mention de régime
s'il y en a une, le texte fixe «~\code{Pertes y\_t constantes (voir l'avertissement sur les donnees) : le ratio varie en
sens inverse du volume, et un ECHEC ou une ALERTE traduit des pertes non proportionnelles au
volume.}~», sans nombre (mesuré sur les volumes du jeu de contrôle et $y_t = 80$, $B = 99$~:
p exacte $2/8!$, \code{ECHEC}~; RESET y est \code{ECHEC} à son plancher).
@@5d S 14512
$\sum_t z_t^2 - T = -5{,}4\cdot 10^{-6}$
===
$\sum_t z_t^2 - T = -5{,}1\cdot 10^{-8}$
@@5e R 19534-19537
Pour chaque paire de colonnes adjacentes $(k-1 \to k)$ et $(k \to k+1)$ d'au moins trois facteurs
communs, on calcule la corrélation de rang de Spearman entre les facteurs individuels
observés sur les mêmes années de survenance. L'agrégation est pondérée par
$n_k - 1$. \emph{Écart à la source.} La formule (G5) de Mack (1994, annexe~G) somme jusqu'à la paire de deux
facteurs, de poids~1~; l'outil l'écarte, une corrélation de rang sur deux points ne pouvant valoir que
$\pm 1$. La même règle s'applique à l'observé et aux réplications~: l'écart change la statistique, non la nature
de la p-value. Sur le triangle de contrôle, $\hat\rho = 0{,}359$~; il vaudrait $0{,}269$ avec cette paire. Hypothèses non testées~: continuité, absence d'ex \ae quo~; les facteurs de chacune
@@5f S 1831
grille dont l'optimisation lève une erreur R, mêmes champs et mêmes grilles \\
===
grille dont l'optimisation lève une erreur R, mêmes champs et mêmes grilles~; le profil en $\gamma$ est
obtenu, à chaque point, par une seule recherche en $\delta$, qui peut s'arrêter sur un minimum local~: il peut dépasser le
minimum, et n'est ni affiché ni lu par un autre calcul \\
@@5g R 5349-5355
texte, écrit par le moteur, nomme l'argument rejeté). Deux autres titres, propres à l'interface,
refusent le clic sans appel de \code{run\_engine()}. L'un, avant toute lecture des données, quand la grille de saisie
affichée n'a pas encore été relue par l'application après un import, une réinitialisation, l'ajout ou le
retrait d'une ligne ou un changement de méthode (champ caché de version de la grille, comparé à la
version courante)~: «~\code{La grille de saisie est en cours de mise a jour ; relancer les calculs.}~».
L'autre, quand le segment reçu n'est pas une clé de l'annexe affichée, la liste des segments n'ayant pas encore suivi
un changement d'annexe (\code{segment\_recevable()})~: «~\code{La liste des segments est en cours de mise a jour ;
verifier le segment affiche, puis relancer les calculs.}~». Ces deux motifs sont écrits par l'interface~; la saisie
en cours et les données importées sont conservées. Hors ces deux cas, le motif affiché
vient toujours du moteur~; le diagnostic d'un défaut de calcul (message R, appel, origine, pile) n'est écrit que
@@5h S 5372
La notification «~Calculs terminés~» n'est émise qu'après un calcul
abouti.
===
La notification «~Calculs terminés~» n'est émise qu'après un calcul
abouti. Dès qu'une entrée du panneau diffère de celles du calcul affiché, un signal, en tête des onglets et au bloc
d'état, dit le résultat périmé et nomme ces entrées, sans le retirer. Le bloc d'état donne la méthode, l'annexe et le
segment du résultat, lus dans \code{\$metadata}~; après un refus ou un défaut de calcul, il le dit.
@@5i S 5386
les données courantes n'étant pas modifiées~;
===
les données courantes n'étant pas modifiées~; le statut d'un import abouti ne dit que la lecture du fichier, non la
recevabilité des données, et reste attaché à leur nature, séries ou triangle~;
@@5j R 16573-16575
Limite~: les petits multiples ont au plus neuf panneaux (\code{MAX\_PANNEAUX\_REGRESSIONS}), dans
l'ordre des années de développement, la lisibilité s'effondrant au-delà. La dernière ligne de
\code{note\_m1()}, dans l'application et au rapport figé, nomme alors les colonnes non tracées et, parmi
elles, celles dont l'ordonnée à l'origine est testée~; à $T = 8$, toutes les colonnes d'au moins deux
facteurs sont tracées.
@@5k R 16112-16115
conditionnelle~:~». Sous la variante marginale (au bord, à volumes constants, sous
\code{refit = FALSE}), l'enveloppe inconditionnelle est déjà celle de la loi de référence des
p-values~: aucun contour n'est ajouté, le motif restant dans l'objet
(\code{plots\_data\$enveloppes\_regime\$motif}). \emph{Aide de lecture} (\code{note\_bandes()}), sous chacun des deux
graphiques, dans l'application et au rapport figé~: elle désigne la seule bande qui se lit, simultanée, conditionnelle sous la variante conditionnelle et
inconditionnelle sous la variante marginale~; si cette bande manque, elle dit qu'aucune sortie ne se lit. Le texte
est choisi sur la variante et sur les bandes tracées, sans calcul~; aucun n'est affiché sans bande. \emph{Régime rare}~: moins de 20 tirages retenus,
@@5l S 16507
à partir de trois points, la droite ajustée avec
constante.
===
à partir de trois points, la droite ajustée avec
constante, si $C(i,j)$ n'est pas constant sur la colonne (pente non identifiable sinon~: seuls le nuage et la droite
$y = \hat f_j x$ sont tracés).
@@5m S 15935
$C(i,j+1)$ contre $C(i,j)$, une vignette par année de développement. \\
===
$C(i,j+1)$ contre $C(i,j)$, une vignette par année de développement, neuf au plus. \\
@@5n S 555
calcul et refuse un résultat que le moteur a rejeté.
===
calcul et refuse un résultat que le moteur a rejeté. À graphiques interactifs, il porte les règles et le script
d'impression de l'application (\code{CSS\_IMPRESSION\_GRAPHES}, \code{JS\_IMPRESSION\_GRAPHES})~: à l'impression, la surface
en trois dimensions est remplacée par son image, ou par une mention si l'image n'est pas prête~; à graphiques en images, il ne
porte aucun script.
@@5o S 500
partir de \code{res\$plots\_data}, rapport HTML figé d'un résultat
===
partir de \code{res\$plots\_data}, règles et script d'impression des graphiques, rapport HTML figé d'un résultat
@@5p R 23219-23222
Empreintes md5 d'un résultat pour le rapport figé~: données du calcul
(texte canonique, fonction des seules valeurs) et objet résultat (texte canonique de ses valeurs, textes, noms et
attributs, hors horodatage et durée~; stable sur
une même machine, dépendant de la plateforme) & \code{engine\_empreinte()}~;
non appelée par \code{run\_engine()}, sans tirage aléatoire \\
@@5q S 557
(la seconde est stable sur une même machine et dépend de la plateforme,
===
(la seconde, md5 d'un texte canonique de l'objet hors horodatage et durée, est stable sur une même machine et dépend de la plateforme,
@@5r R 1911-1913
appelle directement, pose \code{options(OutDec = ".", scipen = 0, digits = 7)} et enregistre dans le cadre de l'appelant
la restauration des options antérieures, exécutée à sa sortie, normale ou sur erreur~; erreur si
elle est appelée au niveau global, où la restauration serait sans effet~; aucun calcul
@@5s R 4902-4905
écrits en ASCII, sans accents, et leurs nombres avec le point décimal de R et sous une écriture qui ne dépend pas des
options de session~: séparateur décimal (\code{getOption("OutDec")}, le point par défaut~; l'interface et le rapport figé la posent
à la virgule le temps d'un tracé de graphique en base~R), seuil de la notation scientifique (\code{scipen}) et
nombre de chiffres (\code{digits}). La garantie est posée à la racine~:
@@5t R 4915-4917
\code{mw\_cellules\_}\allowbreak\code{observees()}) fixe ces trois options en première instruction, à leurs valeurs par défaut dans R, par
\code{.engine\_point\_}\allowbreak\code{decimal()}, et restaure en sortie celles de l'appelant, y compris sur
erreur~; le moteur ne modifie donc pas les options de l'appelant. \code{format()},
@@5u S 4924
fixent en outre le point décimal (argument \code{decimal.mark}), ce qui protège aussi l'appel
direct d'une fonction qui n'est pas un point d'entrée,
===
fixent en outre le point décimal (argument \code{decimal.mark}), ce qui protège aussi, pour ce seul point, l'appel
direct d'une fonction qui n'est pas un point d'entrée,
@@5v R 19901-19906
Le commentaire nomme la cellule du minimum, à contrôler en premier ($i = 0$, $j = 2$ sur le triangle de contrôle)~: son
résidu portant sur $C(i,j+1)/C(i,j)$, l'une ou l'autre valeur peut être en cause, typiquement par un sinistre
exceptionnel ou une erreur de saisie. Elle est nommée même sous un \code{OK}, sans être pour autant aberrante. Le
graphique d'influence, qui classe les cellules par leur effet sur $\hat f_j$ et couvre des colonnes écartées ici, peut
en désigner une autre ($i = 1$, $j = 4$ sur ce triangle). \textbf{Aucune exclusion de cellule ne doit être
opérée sur ce seul fondement}~: la justification doit être métier. Un rejet n'est pas spécifique d'une cellule isolée~: une année de
survenance atypique ou un effet calendaire fait aussi rejeter la ligne (rubrique~7)~; à lire avec
M3. Membre, quand elle est de type test, de la p globale
@@5E R 19886-19888
retenue. Aucune p-value exacte n'existe (rubrique~4). Sous le plan du triangle de contrôle (tableau~T6 du
fichier de la rubrique~7), la borne rejette sous $H_0$, aux
@@5F R 19893-19897
comme p-value. Si la p-value de Monte-Carlo manque alors
que la statistique observée est définie (réplications finies en nombre insuffisant), la borne
n'est jamais retenue à sa place~: la ligne devient un diagnostic~; si la statistique observée n'est pas
définie parce qu'une cellule a une influence non bornée, la ligne reste un test sans p-value retenue (rubrique~1). Sur le
@@5G S 19847
nommée~: un \code{ECHEC} de cette origine ne désigne pas une cellule aberrante au sens métier, et
se lit avec le graphique d'influence.
===
nommée~: un \code{ECHEC} de cette origine ne désigne pas une cellule aberrante au sens métier.
@@5H S 19861
\code{aberrante()}~;
aucun nombre issu du bootstrap n'y figure.
===
\code{aberrante()}.
@@5w R 13544-13545
Échantillon i.i.d. ; nécessite $T \ge 8$ pour que la transformation normalisante soit définie, le
script marquant le test non applicable en-deçà~; il l'est aussi, avec un motif propre, quand tous les résidus sont égaux,
$\sqrt{b_1}$ n'étant alors pas défini.
@@5x S 11533
rapporté à $\bar y$ et arrondi à l'unité, plus petite valeur
===
rapporté à $\bar y$ et écrit à l'unité à partir de 10~\%, à deux chiffres significatifs en deçà, plus petite valeur
@@5y S 23072
rapporté à $\bar y$ et arrondi à l'unité~;
===
rapporté à $\bar y$, écrit à l'unité à partir de 10~\%, à deux chiffres significatifs en deçà~;
@@5z I 5177
\emph{Formes admises des séries.} $x_t$ et $y_t$ sont chacun un vecteur numérique, une matrice à une seule colonne ou
à une seule ligne, ou une série \code{ts} annuelle~: le moteur n'en lit que les valeurs, dans l'ordre, et le résultat
est celui du vecteur de ces valeurs (\code{.engine\_valeurs\_simples()}). Sont refusés, avec un motif, avant toute
inversion et toute troncature (\code{.engine\_defauts\_forme()})~: une matrice à plusieurs lignes et plusieurs
colonnes~; une série \code{ts} de fréquence différente de~1~; deux séries \code{ts} de même longueur dont les bornes
diffèrent de plus de \code{TOL\_PERIODE\_TS} $= 10^{-5}$, l'appariement par rang mariant alors des exercices
différents~; une série \code{ts} avec \code{plus\_recent\_en\_dernier = FALSE}, contraire à ses dates (contrôle de
\code{run\_engine()} seule)~; une série de classe \code{zoo} ou \code{xts}, dont l'outil ne lit pas les dates~; un
vecteur d'entiers sur 64 bits (\code{integer64}) quand le paquet \code{bit64} n'est pas chargé, ses valeurs étant alors
illisibles (paquet chargé, il est converti par valeur). Un triangle garde ses dimensions et ses noms, sans autre
attribut. Limite~: une seule série \code{ts} est appariée par rang à l'autre série, sans contrôle de ses dates, et les noms d'un vecteur ne sont
pas lus.

@@5A S 754
(\code{usp\_volumes\_constants()}) et de pertes $y_t$ constantes (\code{usp\_pertes\_constantes()}) \\
===
(\code{usp\_volumes\_constants()}) et de pertes $y_t$ constantes (\code{usp\_pertes\_constantes()})~; formes admises de
\code{xt} et \code{yt}~: §\ref{sec:controles} \\
@@5B S 2583
§\ref{sec:segments}), $T$ (contrôlé
===
§\ref{sec:segments}), séries sous une forme admise (§\ref{sec:controles}), $T$ (contrôlé
@@5C S 768
troncature, validation), qui l'appelle,
===
forme des séries, troncature, validation), qui l'appelle,
@@5D S 5202
sans attribut (\code{1} ou \code{0} refusés)~;
===
sans attribut (\code{1} ou \code{0} refusés~; \code{FALSE} avec une série \code{ts} est un refus de données, ci-dessus)~;
@@6a R 8861-8863
  nullité de la constante (\code{test\_intercept()}), TOST (\code{test\_tost\_intercept()}), test de
  Pitman sur la pente (\code{usp\_permutation\_pente()}), test de Student sur la pente et Fisher
  (\code{test\_lm\_complet()}~; le $R^2$ de la même régression, sans p-value, n'a pas de niveau), RESET (\code{test\_reset()}),
@@6b S 8876
\emph{(b)~Lignes que ce mécanisme ne touche pas à $\delta = 1$.}
===
\emph{(b)~Lignes dont la statistique garde sa loi à $\delta = 1$.}
@@6c R 8883-8884
  ratios bruts. Leur loi y est celle qu'elles ont à volumes fixés. Le niveau de la ligne, lui, dépend aussi du
  classement par le régime de $\hat\delta$ et, pour une p-value de Monte-Carlo, d'une loi de référence qui mêle les
  réajustements de tous les régimes, donc lit les volumes~: il peut ne pas y être le même, et n'est pas mesuré.
@@6d R 7054-7055
\textbf{exactement} de niveau $\alpha$, pour une p-value unilatérale dès que $\alpha(B+1)$ est
entier (argument de rang ci-dessus~; références usuelles, Dwass, 1957, et Hope, 1968, avec leur portée à la
section~\ref{sec:biblio}), pour la p-value bilatérale, double de la plus petite des deux
@@6e R 21432-21434
l'exactitude à $B$ fini des tests de Monte-Carlo (argument de rang de la fiche~\ref{fiche:procedure-mc}~; références
usuelles, Dwass, 1957, et Hope, 1968, section~\ref{sec:biblio}) suppose une loi nulle exactement simulable, ce qui
n'est pas le cas à paramètres estimés.
@@6f R 21758-21759
(section~\ref{sec:boot-mw})~; l'exactitude à $B$ fini des tests de Monte-Carlo (fiche~\ref{fiche:procedure-mc}~;
références usuelles, Dwass, 1957, et Hope, 1968, section~\ref{sec:biblio}) suppose des répliques tirées dans la loi nulle vraie, ce
@@6g S 16245
résidus sont à paramètres fixes et l'enveloppe n'est plus celle d'Atkinson.
===
résidus sont à paramètres fixes et la construction ci-dessus ne vaut plus.
@@6h S 16381
enveloppe de simulation~: A.\,C. Atkinson (1981) et
A.\,C. Davison
===
enveloppe de simulation, attribuée à A.\,C. Atkinson (1981, texte non relu)~; bande globale~:
A.\,C. Davison
@@6i S 16422
(résidus réajustés, construction d'Atkinson~;
===
(résidus réajustés, construction attribuée à Atkinson~;
@@6j S 16458
paramètres fixes et l'enveloppe n'est plus celle d'Atkinson.
===
paramètres fixes et la construction ci-dessus ne vaut plus.
@@6k R 12853-12854
Exacte par la loi combinatoire tant que $n_1 n_2 < 10\,000$~: \code{ks.test()} est appelé sans l'argument
\code{exact}. À partir de 100 années par groupe ($T \ge 200$), il rend $p \approx 2\sum_{j\ge1}
(-1)^{j-1}\exp(-2 j^2 \lambda^2 D^2)$, que le moteur range encore dans \code{p\_exacte} sous le libellé de la loi
combinatoire~: limite connue de l'outil, sans effet sur un verdict. P-value de Monte-Carlo (clé \code{Smirnov}, queue haute)
@@6l S 12887
p-values ne sont pas écartées pour leur qualité~: à $\hat\pi_t$ constant, la p-value exacte reste
exacte au sens de l'outil.
===
p-values ne sont pas écartées pour leur qualité~: à $\hat\pi_t$ constant, la p-value exacte reste
exacte au sens de l'outil, sous la réserve des volumes fixés, non fondée en réserve n\textsuperscript{o}~1.
@@6m S 20664
la table comptant alors une ligne de moins (mesuré par \code{run\_engine()} sur les pertes du jeu
de contrôle avec $x_t = 110$, $B = 99$~; section~\ref{sec:volumes-constants})~; de même E.
(Durbin--Watson seul) à $T = 5$, 6 et~7, $\hat\delta = 1$ (mesuré).
===
la table comptant alors une ligne de moins (pertes du jeu de contrôle, $x_t = 110$, $B = 99$~;
section~\ref{sec:volumes-constants})~; de même E. (Durbin--Watson seul) à $\hat\delta = 1$, à $T = 5$, et à $T = 6$
et~7 si $\alpha \le 0{,}20$, plus petite p des suites (mesuré).
@@6n R 12946-12947
interne des deux composantes de variance~: le minimum de l'objectif sur $[0,1]$ est atteint sur une borne, le plus souvent,
mais non toujours, avec un profil monotone en $\delta$ (constat sur des jeux simulés, sans script versionné). Ce n'est pas une erreur mais un signal fort à documenter,
@@6o R 13089-13090
$12 \le T \le 5000$, $\ln(1-W)$ est approximativement $\mathcal{N}(\mu_W, \sigma_W^2)$, où $\mu_W$
et $\ln\sigma_W$ sont des polynômes en $\ln T$~; pour $4 \le T \le 11$, la transformation utilisée
@@6p S 14413
$-5{,}3\cdot 10^{-16}$ & $1{,}0000000000$
===
$4{,}0\cdot 10^{-16}$ & $1{,}0000000000$
@@6q S 14415
$-8{,}7\cdot 10^{-17}$ & $1{,}0000000000$
===
$-8{,}2\cdot 10^{-16}$ & $1{,}0000000000$
@@6r R 19456-19458
$H$ de Kruskal--Wallis, sur $k-1$ degrés de liberté où $k$ est le nombre
d'années de survenance comportant au moins un résidu, calculée à partir de trois années et de six résidus~; en deçà, la
ligne est non applicable, sous son $H_0$ ordinaire. Fonction nommée~: \code{mw\_test\_homogeneite\_accident()}.
@@6s S 19462
\emph{Un résidu par année de survenance} (une seule
colonne garde des résidus, par exemple après exclusion des colonnes dégénérées)~:
===
\emph{Un résidu par année de survenance} (une seule
colonne garde des résidus, au moins six)~:
@@6t R 19511-19512
sont très déséquilibrés, la première ligne comptant un résidu par colonne qui en porte (six sur le triangle de
contrôle, cinq sur le trapèze $8\times6$) et la dernière un seul.
@@6u R 16528-16530
constater le rétrécissement du nuage à mesure que $n_j$ décroît, rappel visuel
que les dernières colonnes d'un carré ne reposent que sur trois puis deux points (la dernière colonne de
facteurs, qui n'en compte qu'un, n'a pas de panneau)~; celles d'un trapèze en gardent davantage, trois au moins sur un
$8\times6$, et ont toutes le leur.
@@6v R 19735-19735
$0{,}20$)~; ailleurs, là où l'une ou l'autre dépasse sa référence de niveau, les deux excès diffèrent d'au plus
$0{,}04$~; dans cinq autres cellules, où aucune ne la dépasse, celui des suites est plus élevé de $0{,}043$ à $0{,}095$~; (iv)~sous $H_0$, leurs
@@7a S 2886
l'annexe~XVII, et l'activité soumise coïncident. Cette lecture
===
l'annexe~XVII, et l'activité soumise coïncident. Deux textes de procédure vont dans le même sens sans énoncer cette
lecture. L'approbation peut être révoquée quand l'entreprise «~a cessé de respecter les conditions énoncées à
l'article~101 de la directive 2009/138/CE et aux articles~218, 219 et~220~» (règlement d'exécution
(UE)~2015/498, article~6, point~a)), texte qui ne met pas à part l'article~149. L'article~R.~352-5 (V) du code des
assurances définit le sous-ensemble remplaçable comme «~un sous-ensemble des paramètres précisés à l'article~218~». L'outil
en déduit, par raisonnement, qu'un paramètre propre à une activité soumise doit être l'un des paramètres de
l'article~218~; on peut objecter que l'écart-type de l'acte d'exécution n'est pas précisé à cet article. Cette lecture
@@7b S 4225
méthode de réserve n\textsuperscript{o}~1, la définition des données contredit cette indépendance,
et l'outil
===
méthode de réserve n\textsuperscript{o}~1, la définition des données contredit en général cette indépendance (non si les
sinistres à payer à l'ouverture sont tous éteints dans l'exercice, le terme commun étant alors nul), et l'outil
@@7c S 6910
en outre tenus pour fixés, ce que la définition des données contredit en réserve
===
en outre tenus pour fixés, ce que la définition des données contredit en général en réserve
@@7d S 7607
la définition des données la contredit
(section
===
la définition des données la contredit en général
(section
@@7e S 11482
$x_t$ exogènes (contredit en réserve
===
$x_t$ exogènes (contredit en général en réserve
```

**Consignes à `docwriter`**
- Ne pas écrire « deux lignes » ni « cinq tests » en réécrivant 2b, 3 ou 6v : la concordance compte ces formules et échouerait.
- Refaire les contrôles après y avoir ajouté #692 (exigences de données) et #693, qui décaleront les pages.

## Retour

- **Statut** : `complet` sur les six points demandés et les compléments de la session.
- **Preuves**
  - *Vérifié* : tout ce qui est marqué [V] ; essai des 81 blocs sur une copie, dans `/tmp/claude-0/s/234318470667/scratchpad/rep/`. Scripts dans `/tmp/claude-0/s/234318470667/scratchpad/` : `q691.R`, `q1.R`, `q612.R`, `rejeu.R`, `ln.R`, `ln2.R`, `mw.R`, `f732.R`, `ks.R`, `g.R`.
  - *Hypothèse* : l'identité carré / trapèze vaut pour tout carré, par lecture du code ; elle est constatée sur les triangles ci-dessus.
  - *Non vérifié* : rendu page à page du PDF ; interface non lancée ; conversion `integer64` avec `bit64` ; textes réglementaires et Mack non relus aujourd'hui.
- **Informations manquantes** : SHA du test de #691.
- **Décisions non résolues** : aucune pour le mainteneur.
- **Critères déclenchés** : aucun changement de résultat. Je corrige la lecture du 25/11 d'`actuary` (premier quartile) et la formulation d'AR-2 : aucune décision n'est rouverte, V2 gardant K1, K2′, K3 et K4.
- **Constats hors périmètre**
  - Champ `loi` de Grubbs sur z, « majorant au-delà » : ambigu, déjà signalé par A1, § 6 b. Demanderait de toucher `R/`. Critère : E5 faible. Le `.tex` n'en dépend pas.
  - Tableaux 1 et 2, Smirnov, « loi limite non calculée » : faux seulement à T ≥ 200. Critère : aucun ; la fiche le dit désormais.
- **Prochaine action** :
  1. verser ce rapport et `textes.txt` ;
  2. poser l'annotation de l'ADR 0005 ;
  3. lancer `docwriter` ;
  4. faire relire les textes posés par une consultation neuve d'`actuary-approfondi`, et 7a à 7e, 3 et 2b par `regulatory`.
