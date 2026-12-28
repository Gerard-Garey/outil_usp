# Avis d'`actuary` : #713 et #714, validation avec tableau avant / après

*Rédigé par l'agent actuary (IA). Lecture seule, aucun arbre modifié. Mes scripts sont dans `/tmp/claude-0/s/784234532199/scratchpad/actuary713/`. Les md5 des trois moteurs exécutés ont été contrôlés : `02e2ce09…` (avant), `15794301…` (#713), `72cb92b5…` (#714).*

## 1. Verdicts

| Issue | Visa sur les p-values | Changements de verdict | Avant le visa du mainteneur |
|---|---|---|---|
| **#713**, moteur `15794301c584db13f8d3a7d2b81ef8df` | **accordé** | justifiés | **réserve R1** : ajouter au tableau un cas ECHEC → INFO, aujourd'hui absent |
| **#714**, moteur `72cb92b59a10ca68718f6bebde8f2174` | **accordé, sans réserve** | justifiés dans les deux sens | rien |

σ_USP est inchangé dans tous les cas lus ou exécutés.

### R1 (#713) : le tableau ne montre pas le changement le plus fort

Le tableau montre ALERTE → INFO à T = 8, et un ECHEC inchangé à π̂ constant. À π̂ variable, un **ECHEC peut aussi disparaître**. J'ai exécuté les deux moteurs (`b.R`, B = 999, graine 20260831).

**Cas à ajouter**
- Volumes : `x = c(50,80,120,200,300,150,90,60,240,110,70,180)`.
- Ratios : le `r12` du script.
- σ_USP = 0,1290072473, avant comme après.

| Ligne ou grandeur | Avant | Après |
|---|---|---|
| Suites sur ratios bruts (Z = 2,683282 ; p_min = 4/252) | p 0,006, **ECHEC** | aucune p, **INFO** ; type test, `inoperant` FALSE |
| p de famille H4 | 0,016 (5 tests) | 0,201 (4 tests) |
| p globale | 0,072 (23 tests) | 0,511 (22 tests) |

**Cette perte est réelle, pas seulement la correction d'une fausse alerte.** J'ai reproduit l'égalité dans 40 000 simulations sous le modèle ajusté (`e.R`), sans la condition de régime sur δ̂ :

| | p comme avant | p à égalité reproduite | Lecture |
|---|---|---|---|
| Jeu du rapport, T = 8 | 0,056 | 0,194 | l'ALERTE était infondée |
| T = 12 | 0,004 | 0,016 | l'ECHEC serait resté un ECHEC |

**Je complète mon § 3 du 26/12.**
- J'y écrivais que R1 rend la ligne inopérante au seuil 0,10. Ce n'est vrai qu'à T = 8 (p_min = 0,20 pour deux années à la médiane).
- Dès T = 9, p_min vaut 0,057 ou moins : la ligne reste un test sans p retenue.
- J'y annonçais une « information de moins », sans dire qu'il pouvait s'agir d'un ECHEC fondé.

**La règle reste la bonne :**
- le cas est rare ;
- Durbin-Watson vise la même alternative et garde sa p sur les deux bases ;
- c'est la règle de Cox-Stuart ;
- reproduire l'égalité dans les simulations serait une méthode nouvelle, à calibrer.

**Portée de R1**
- L'ajout touche le script et le tableau, pas `R/engine.R` : le md5 et mon visa tiennent.
- Une assertion unitaire sur ce cas est souhaitable, aucune ne le couvre aujourd'hui.
- Cas voisin, à citer sans l'ajouter : deux années de mêmes volume et ratio (`x[10] = x[6]`). La ligne sur z perd aussi son ECHEC, devient un diagnostic, et H4 passe de 0,017 à 0,203.

### Lignes couvertes et conditions de maintien

- **#713** : toutes les lignes des § 1 à 3 de l'essai, plus le cas R1 aux valeurs ci-dessus.
- **#714** : toutes les lignes des § 1 à 4 de l'essai.
- **Mon visa tient pour le relevé définitif si** :
  - le md5 du moteur est le même ;
  - les lignes de résultat sont identiques (seules la provenance et la durée peuvent changer) ;
  - le relevé finit par `CONTROLES OK` ;
  - les sept références sont identiques au bit.
- Le relevé `tableau-713.md` déjà présent dans `wtvisa` ne diffère de l'essai que par la provenance et la durée. Il est à refaire avec R1.
- Je n'ai pas lu le rapport d'`audit`. S'il fait changer le moteur, ce visa tombe.

## 2. Question 1 : un ECHEC hors des p de famille et globale

**C'est acceptable, et c'est déjà le régime de Cox-Stuart.** Je l'ai vérifié sur le moteur d'avant #713 (T = 14, volumes constants, une paire à égalité) : p exacte 0,03125, **ECHEC**, p Monte-Carlo absente, ligne hors de la famille.

**Pourquoi**
- La p de famille compare une ligne à elle-même dans chaque simulation. Sans statistique simulée comparable, la ligne ne peut pas y entrer.
- Le verdict de la ligne ne change pas. La p globale est un diagnostic, sans verdict.

**Ce que le mainteneur doit savoir : la p globale de 0,025 était elle-même fausse.** Elle reposait sur une p Monte-Carlo de 0,004, quatre fois plus petite que la p exacte (4/252 = 0,016). Si la ligne entrait par sa p exacte (`c.R`) :

| T = 12, volumes constants | Avant | Avec la p exacte | Après |
|---|---|---|---|
| p de famille H4 | 0,009 | 0,028 | 0,147 |
| p globale | 0,025 | **0,083** | 0,320 |

Le passage de 0,025 à 0,320 mêle donc une correction (jusqu'à 0,083) et une perte d'information (de 0,083 à 0,320).

- **Recommandé** : accepter, et l'écrire au document, dans `sec:lecture-conjointe` avec un rappel à la fiche `p-globale`.
- **Écarté dans cette branche** : faire entrer la ligne par sa p exacte. Ce serait une méthode nouvelle, à étendre à Cox-Stuart et à calibrer.
- **Texte de la ligne** : aucun ajout exigé. La colonne Monte-Carlo est vide, la ligne de famille liste ses membres, et le texte de la p globale dit déjà « sur les p Monte-Carlo, non les p retenues ».

## 3. Questions 2 à 6

- **Q2, p_min à π̂ variable : ne rien ajouter au code.** C'est le texte de Cox-Stuart. À T = 8, p_min (0,20) est proche de la valeur simulée (0,194). En revanche, le document dit que la mention « sous la loi de référence échangeable » apparaît dès que la p exacte manque. C'est faux quand aucune p n'existe : passage D5.
- **Q3, `loi` finissant par « -> Monte-Carlo » : laisser.** Ce champ nomme la loi de référence, et le commentaire dit l'indisponibilité en tête. Mineur.
- **Q4, motif absent du commentaire : cela suffit.** Il y a pourtant une différence avec Cox-Stuart, dont la ligne dit « p_mc non calculee ». Mineur, à classer sans issue.
- **Q5, condition sur l'observé seul en Merz-Wüthrich : validé.** La ligne est un diagnostic sans verdict, hors des familles. Écarter les réplications à égalité changerait une p pour un cas construit (69 sur 999, mesure du codeur, non refaite).
- **Q6, libellés de #714 : validés tous les deux.** Chacun nomme les conditions qui manquent.

## 4. #714 : la méthode

**La p exacte est le bon choix de 13 à 49 années.**
- À π̂ constant, la p Monte-Carlo estime cette même p exacte, avec le bruit de B simulations en plus. Avec trois autres graines (`d.R`) :

| | p exacte | p Monte-Carlo du tableau | Trois autres graines |
|---|---|---|---|
| T = 15 | 0,0743 | 0,104 | 0,088 ; 0,084 ; 0,068 |
| T = 20 | 0,0855 | 0,116 | 0,098 ; 0,076 ; 0,098 |

- Les écarts du tableau viennent du choix de séries proches d'un seuil.
- Sous H0, le verdict change dans environ 2 % des séries (1,6 à 2,3 % selon T, 20 000 tirages, `a.R`), plus souvent vers plus de sévérité.
- La réserve connue demeure : à volumes variables, l'exactitude vaut au régime de δ̂ estimé. La p Monte-Carlo remplacée avait la même limite. Le niveau sachant π̂ constant et la puissance n'ont été mesurés qu'à T = 8.

**Exactitude vérifiée sur tout le domaine** : contre une arithmétique entière exacte, pour toutes les valeurs de S et tous les T de 2 à 49, l'écart relatif maximal est de 8,9e-16.
- L'explication du codeur sur `cor.test()` est juste : la fonction calcule `1 - pkendall(q - 1)` dans une queue (code lu).

**La borne 49 est un domaine de calcul, pas une limite statistique.** L'aide de R le confirme : p exacte par défaut à moins de 50 paires, sans ex æquo. Rien ne change dans la validité du test à 50.

**Un cas hors tableau, exécuté** (T = 13, volumes variables, δ̂ = 1, `g.R`) : Monte-Carlo 0,110 → exacte 0,09998, OK → ALERTE. Même classe de changement que le tableau, aucun ajout exigé.

## 5. Textes pour la séance

**#713**
1. Le test des suites regarde si les bonnes et les mauvaises années alternent ou se regroupent. Il écarte les années situées pile au milieu.
2. Quand deux années y sont à égalité, l'outil comparait un jeu de 6 années à des simulations de 8. La probabilité affichée était trop petite.
3. Elle n'est plus calculée dans ce cas, et l'outil dit pourquoi, comme il le fait déjà pour Cox-Stuart.
4. Effet : à 8 ans, une fausse alerte disparaît. À partir de 9 ans, un verdict, même ECHEC, peut disparaître alors qu'il était peut-être fondé ; Durbin-Watson continue de surveiller le même défaut.
5. Quand un ECHEC exact subsiste, il ne compte plus dans la p globale : 0,025 devient 0,320 dans l'exemple, alors qu'un calcul juste aurait donné environ 0,08. σ_USP ne change pas.

**#714**
1. Le test de Mann-Kendall cherche une dérive du ratio S/P au fil des années.
2. Sa probabilité exacte n'était calculée que jusqu'à 12 années, sans raison statistique ; au-delà, l'outil l'estimait par simulation.
3. Elle est maintenant calculée jusqu'à 49 années, quand les conditions d'exactitude sont réunies.
4. Près d'un seuil, le verdict peut changer dans les deux sens : c'est le bruit de simulation qui disparaît. Cela concerne environ 2 séries sur 100.
5. Rien ne change à 8 années, ni pour σ_USP, ni pour les p de famille et globale.

## 6. Passages pour `docwriter`

**Textes dictés par moi : je ne les valide pas.** Une autre consultation doit les relire dans leur contexte. Les lignes sont celles du `.tex` de `wt713`.

### #713

**D1, l. 1551-1552**, liste des entrées qui renseignent `non_definie` :
```latex
\code{CoxStuart}, ex \ae quo, \code{Runs} (deux méthodes) et \code{Runsr}, ex \ae quo à la médiane, et \code{MinP4}, cellule à influence non bornée)
```

**D2, index, après `.runs_effectifs()` (l. 1425)**. Ajouter aussi le champ `ex_aequo_mediane` à l'entrée de `test_runs()`.
```latex
\code{.runs\_stat\_mc()},\newline \code{.runs\_motif\_mc()} & $z_t$, $u_t$ ou résidus de Mack, \code{plancher} (1) &
statistique Monte-Carlo des suites~: $Z$ de \code{test\_runs()}, \code{NA} avec des ex \ae quo à la médiane~; motif
correspondant, \code{MOTIF\_MC\_RUNS\_EX\_AEQUO} (fiche~\ref{fiche:suites-wald-wolfowitz}, rubrique~5) \\
```

**D3, l. 1629-1636**, après « ligne des suites, qui passe la statistique qu'elle a calculée » : ajouter que `usp_tests()` passe la statistique de la ligne. C'est celle du bootstrap, sauf pour les suites sur ratios bruts avec ex æquo à la médiane, où c'est le $Z$ de la ligne.

**D4, `sec:ex-aequo`, l. 4496-4497**, après « $m$ différences non nulles » :
```latex
~; pour les suites, statistique de Monte-Carlo non définie si l'égalité est à la médiane, la p-value exacte
conditionnelle à $(n_1, n_2)$ restant attribuée à $\hat\pi_t$ constant, et aucun effet si elle est ailleurs.
```

**D5, `sec:nature`, point (i), l. 8071-8074**. « sans p-value exacte, la bascule en test inopérant parle alors de … » devient :
```latex
sans p-value exacte, si une p-value de Monte-Carlo ou non simulée existe, la bascule en test inopérant parle alors de
\code{p-value minimale atteignable sous la loi de reference echangeable}~; si aucune des trois n'existe (Cox--Stuart avec
ex \ae quo, suites sur ratios bruts avec ex \ae quo à la médiane, à $\hat\pi_t$ variable), elle dit seulement
\code{p-value minimale atteignable}, celle de la même loi échangeable
```
L'incise « objet bootstrap antérieur… » qui précède est à compléter par « ou p-value de Monte-Carlo absente ».

**D6, `sec:nature`, point (ii), l. 8350-8353**, après « cas de Cox--Stuart de la fiche… » :
```latex
, ou suites sur ratios bruts avec ex \ae quo à la médiane (fiche~\ref{fiche:suites-ratios-bruts})
```

**D7, `tab:pmin`, note (iii), l. 9856**, à la place de « pour les suites, $p_{\min}$ se lit aux effectifs observés » :
```latex
pour les suites, $p_{\min}$ se lit aux effectifs observés~: deux années à égalité à la médiane donnent $0{,}2$ à $T = 8$
($n_1 = n_2 = 3$), $0{,}0571$ à $T = 9$ ($4/3$) et $T = 10$ ($4/4$), $0{,}0159$ à $T = 11$ ($5/4$) et $T = 12$ ($5/5$)
```

**D8, `fiche:suites-wald-wolfowitz`, rubrique 5**, nouveau paragraphe avant « Ligne des suites sur ratios bruts » :
```latex
\emph{Ex \ae quo à la médiane.} Quand $n_1 + n_2 < 2\lfloor T/2 \rfloor$, des années à égalité à la médiane ont été écartées~:
l'observé compte moins de signes que les réplications, tirées d'une loi continue, et une p-value de Monte-Carlo ne serait celle
d'aucun test. À $T = 8$, avec deux années à égalité à la médiane et des arrangements équiprobables, comparer $Z$ à
$n_1 = n_2 = 3$ à des $Z$ simulés à $n_1 = n_2 = 4$ rejetterait au seuil $0{,}10$ avec la probabilité $4/20 = 0{,}20$
(énumération exacte). La statistique Monte-Carlo n'est donc pas définie (motif \code{MOTIF\_MC\_RUNS\_EX\_AEQUO}), sur $z_t$ comme
sur $u_t$. À $\hat\pi_t$ constant, la p-value exacte, conditionnelle à $(n_1, n_2)$, reste retenue sur $z_t$, sans que le
commentaire porte le motif. À $\hat\pi_t$ variable, aucune p-value n'est retenue et la ligne n'a pas de verdict
(section~\ref{sec:nature}, point~(ii)), même quand $Z$ est extrême~: c'est une perte d'information, non un signe d'adéquation. Une
égalité hors de la médiane ne change rien.
```
En fin de rubrique 6, après « par sa p-value de Monte-Carlo, même si la p-value exacte est retenue » : « (sans objet avec des ex \ae quo à la médiane, section~\ref{sec:lecture-conjointe}) ».

**D9, `fiche:suites-ratios-bruts`, rubrique 5**. Remplacer « à $\hat\pi_t$ variable, la ligne est un test et retient sa p-value de Monte-Carlo » par :
```latex
à $\hat\pi_t$ variable, la ligne est un test et retient sa p-value de Monte-Carlo, sauf avec des ex \ae quo à la médiane, où cette
p-value n'est pas calculée (fiche~\ref{fiche:suites-wald-wolfowitz}, rubrique~5) et où la ligne n'a aucun verdict~: test inopérant si
$p_{\min} \ge \alpha$ (à $T = 8$ et $\alpha = 0{,}10$, où deux années à égalité à la médiane donnent $p_{\min} = 0{,}2$), test sans
p-value retenue sinon
```

**D10, `mw:m3runs`, rubrique 5**, après la parenthèse de la p-value de Monte-Carlo :
```latex
Cette p-value n'est pas calculée quand des résidus observés sont à égalité à la médiane (même règle que pour la méthode lognormale,
fiche~\ref{fiche:suites-wald-wolfowitz}, $T$ étant remplacé par le nombre de résidus retenus)~; la ligne reste un diagnostic et son
commentaire commence par le motif. La condition porte sur l'observé seul~: une réplication à ex \ae quo à la médiane garde son $Z$.
```

**D11, `sec:lecture-conjointe`**, après « ne sont pas toutes conservées. » (vers l. 20219) :
```latex
Deux lignes peuvent retenir une p-value exacte sans avoir de p-value de Monte-Carlo~: Cox--Stuart avec ex \ae quo et les suites sur
$z_t$ avec ex \ae quo à la médiane, dont la statistique simulée n'est pas définie. Elles ne sont alors membres d'aucune famille, même
en \code{ALERTE} ou en \code{ECHEC}~: leur verdict, qui fait foi, n'est pas compté dans les p de famille et globale.
```

**D12, `fiche:p-globale`, rubrique 6**, après « pas plus qu'une valeur faible ne désigne l'hypothèse en défaut. » :
```latex
Une p globale élevée peut aussi coexister avec un \code{ECHEC} qu'elle ne compte pas, quand la p-value exacte de la ligne est retenue
sans p-value de Monte-Carlo (section~\ref{sec:lecture-conjointe}).
```

### #714

**D13, index, l. 1335**, colonne de résultat : « p-value exacte (loi mahonienne), \code{NA} avec ex \ae quo ou à $T > 49$ (\code{T\_MAX\_LOI\_MK}) ». Ajouter une entrée pour `MENTION_MK_HORS_LOI_EXACTE`.

**D14, tableau 1, l. 8907-8908** : « Oui (loi mahonienne, $T \le 49$, sans ex \ae quo) » et « \textbf{Exacte} si $\hat\pi_t$ constant, $T \le 49$ et sans ex \ae quo, Monte-Carlo sinon ».

**D15, `sec:base-residus`, l. 10593-10594** : « et $T \le 9$ (Spearman, fiche…, et Bartels) ou $T \le 49$ (Mann--Kendall, fiche~\ref{fiche:mann-kendall}) ».

**D16, l. 10627** : « exacte (ex \ae quo, $T > 9$, ou $T > 49$ pour Mann--Kendall) ».

**D17, l. 10636-10645**, après la liste des libellés à $\hat\pi_t$ variable. La phrase « À $\hat\pi_t$ constant, le champ \code{loi} des huit vérifications… dit la loi exacte » doit réserver ce cas de Mann--Kendall.
```latex
Pour Mann--Kendall, le champ \code{loi} ne dit la loi exacte que si la p-value exacte est attribuée, et nomme sinon chaque condition
qui manque~: «~\code{exacte sans ex aequo seulement}~», «~\code{exacte a pi\_t constant et sans ex aequo seulement (regle R7)}~»,
«~\code{calculee jusqu'a T = 49 seulement}~».
```

**D18, `fiche:mann-kendall`, rubrique 5**. Remplacer « pour $T \le 12$ sans ex \ae quo. » par :
```latex
pour $T \le 49$ sans ex \ae quo (\code{T\_MAX\_LOI\_MK}). Cette borne est un domaine de calcul de l'outil, non une limite statistique~:
c'est celui où \code{stats::cor.test(method = "kendall")}, témoin du calcul, rend par défaut une p-value exacte. Au-delà, la p-value de
Monte-Carlo est retenue, et le commentaire le dit en tête (\code{MENTION\_MK\_HORS\_LOI\_EXACTE}). À $\hat\pi_t$ constant, la
p-value de Monte-Carlo estime la même quantité que la p-value exacte, à l'erreur de Monte-Carlo près, fonction de $B$.
```
Dans la même rubrique : « qu'à $\hat\pi_t$ constant, sans ex \ae quo et à $T \le 49$ (règle~R7) ».

**D19, même fiche, rubrique 7, l. 12092** : « au-delà de $T = 12$ » devient « au-delà de $T = 49$ ». Puis en fin de « Pertinence à $T = 8$ » : « Puissance et niveau n'ont été mesurés qu'à $T = 8$~; à $T > 8$, seule la loi sous $H_0$ est établie, à $\hat\pi_t$ constant. »

**Surface d'impact à compléter dans le commit de #713** : `sec:lecture-conjointe`, `fiche:p-globale` et `sec:nature` (points i et ii). Son message doit aussi dire qu'à π̂ variable un ECHEC peut devenir INFO.

## 7. Retour

- **Statut** : `complet`, sous la réserve R1 de #713.
- **Vérifié par exécution** :
  - moteurs avant et après sur les deux premiers cas du § 1 de #713, et sur T = 12 à π̂ variable ;
  - régime de Cox-Stuart sur l'ancien moteur ;
  - p à égalité reproduite et p globale corrigée ;
  - loi de Mann-Kendall contre l'arithmétique entière ;
  - bruit de Monte-Carlo sur quatre graines.
- **Vérifié par lecture** : les deux diffs de `R/`, les tests ajoutés, `cor.test()` et son aide R, les passages du `.tex` cités.
- **Repris du codeur, non refaits** : les sept références, les batteries de tests, le cas du triangle, les lignes B = 99 de #714, les 69 réplications sur 999.
- **Informations manquantes** : rapport d'`audit` non lu. Wald et Wolfowitz (1940), Mann (1945), Kendall et Gibbons (1990) non relus ; aucun résultat ci-dessus ne s'appuie sur eux.
- **À trancher par le mainteneur** :
  - #713 : verdicts ALERTE → INFO et ECHEC → INFO, et sortie des p de famille et globale d'un ECHEC exact ;
  - #714 : changements de verdict dans les deux sens.
- **Critères déclenchés** : changement de résultat (les deux issues). Aucun désaccord connu avec `audit`, un autre expert ou un ADR.
- **Constats annexes** :
  - `sec:nature`, libellé de R1 sans aucune p : affirmation fausse du document sur le code, déjà vraie pour Cox-Stuart avant #713 (corrigée par D5) ;
  - Q3 et Q4 : aucun critère, à classer comme mineurs ;
  - `CONTEXT.md` (« Test sans p-value retenue ») et ADR 0003 (#85, `non_definie`) ne connaissent que Cox-Stuart pour ce régime : annotation datée par `architect`.
- **Prochaine action** : ajouter le cas R1 au script de #713, relancer les deux relevés définitifs aux mêmes md5, lire le rapport d'`audit`, puis soumettre les deux visas au mainteneur avec le § 5.
