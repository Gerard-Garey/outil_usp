*Rapport de l'agent actuary (IA), 25/12/2026, versé tel quel par la session principale.*

# Rédaction pour la sortie officielle de #661

**Verdict : le document peut être rédigé, moteur inchangé. Mais mon motif de Q-2 (« le niveau n'est pas dépassé ») ne tient pas et doit être corrigé avant d'aller au mainteneur.** L'effet sur Mann-Kendall change de sens avec l'ordre chronologique des volumes, et l'ordre de J2 est l'un des plus conservateurs possibles.

## Ce que j'ai établi en plus

J'ai repris les jeux officiels (mêmes graines, 148, 174 et 81 rejets retrouvés sur P2, P3 et P4) et permuté l'ordre des années.

- **Résultat exact, sans simulation.** δ̂ ne dépend pas de l'ordre des années. En moyenne sur les 8! ordres, le taux de rejet sachant π̂ constant égale donc exactement la taille, pour toute statistique de rangs dans le temps. Un ordre conservateur est forcément compensé par d'autres, libéraux. [vérifié : argument, moyennes numériques 0,0610 et 0,0312]
- **Mesure exploratoire, hors dépôt** [vérifié, non versionné] :

| | P2 | P3 | P4 |
|---|---|---|---|
| Rang de l'ordre de J2, du plus conservateur au moins, sur 40 320 | 17 | 13 | 49 |
| Ordre défavorable (petits volumes au milieu), seuil 0,10 | 0,098 [0,089 ; 0,108] | 0,101 [0,093 ; 0,110] | 0,103 [0,090 ; 0,117] |
| Même ordre, seuil 0,05 | 0,053 | 0,055 [0,049 ; 0,062] | 0,058 |

L'ordre est choisi sur une moitié des jeux et le taux est lu sur l'autre. La taille exacte est 0,061 à 0,10 et 0,031 à 0,05. Sous P3, cet ordre serait classé **distorsion matérielle libérale** par notre critère, donc arrêt et question au mainteneur. Le taux reste voisin du seuil nominal α.

**Mécanisme.**
- *Établi* : sous P3, les r_t sont i.i.d. et le taux sur tous les jeux est compatible (0,0578). L'écart vient donc de la seule sélection par le régime, et il dépend de l'ordre des volumes.
- *Exploratoire, à ne pas écrire comme un fait* : δ̂ = 1 retient les jeux où les petits volumes s'écartent peu (variance des ln r_t au volume 50 multipliée par 0,46 sous P3).

## 1. Tableau

Il remplace tout le bloc, de « \emph{Calibration mesurée par régime} » à la fin du tableau. Sont retirés Suites à 0,05 et Cox-Stuart à 0,10 et 0,05 (nuls par construction), le doublon de Smirnov, les intervalles et les taux hors régime (au fichier). Les plans s'appellent I à IV, P1 et P2 désignant déjà des plans Merz-Wüthrich.

```latex
\emph{Calibration mesurée par régime} (constat de simulation, non une borne). Quatre plans à
$T = 8$, tous conformes au modèle réglementaire, 20\,000 jeux chacun~: I, volumes de J1,
$\delta = 1$~; II, volumes de J2, $\delta = 0{,}664$~; III, volumes de J2, $\delta = 1$~; IV,
volumes de J2, $\delta = 0$~; $\beta$ et $\gamma$ sont ceux du modèle ajusté au jeu (section~\ref{sec:calibration-mc}).
Chaque jeu est réajusté par \code{usp\_ajuster()}, le régime est celui
d'\code{usp\_regime()}, et les p-values sont celles des fonctions du moteur. Le tableau donne la
fréquence de $p <$ seuil \emph{sachant $\hat\pi_t$ constant}, seul régime où ces p-values sont
attribuées, à comparer à la taille exacte (énumération des $8!$ ordres~; le seuil pour
Durbin--Watson, de loi continue).

\begin{center}
\small
\rowcolors{2}{tablerow}{white}
\begin{tabular}{@{}p{5.2cm}ccccc@{}}
\rowcolor{tableheader}
\textcolor{financeblue}{\textbf{Ligne, seuil}} &
\textcolor{financeblue}{\textbf{Taille exacte}} &
\textcolor{financeblue}{\textbf{I}} &
\textcolor{financeblue}{\textbf{II}} &
\textcolor{financeblue}{\textbf{III}} &
\textcolor{financeblue}{\textbf{IV}} \\
Jeux à $\hat\pi_t$ constant & --- & 10\,011 & 7\,583 & 10\,031 & 4\,108 \\
Durbin--Watson, $0{,}10$ & 0{,}1000 & 0{,}0991 & 0{,}1000 & 0{,}1009 & 0{,}0940 \\
Durbin--Watson, $0{,}05$ & 0{,}0500 & 0{,}0476 & 0{,}0491 & 0{,}0508 & 0{,}0414$^{-}$ \\
Suites, $0{,}10$ & 0{,}0571 & 0{,}0566 & 0{,}0571 & 0{,}0586 & 0{,}0523 \\
Spearman ratio / volume, $0{,}10$ & 0{,}0962 & 0{,}0964 & 0{,}0915 & 0{,}0881$^{-}$ & 0{,}1086$^{+}$ \\
Spearman ratio / volume, $0{,}05$ & 0{,}0458 & 0{,}0444 & 0{,}0425 & 0{,}0408$^{-}$ & 0{,}0523 \\
Mann--Kendall, $0{,}10$ & 0{,}0610 & 0{,}0621 & \textbf{0{,}0195}$^{-}$ & \textbf{0{,}0173}$^{-}$ & \textbf{0{,}0197}$^{-}$ \\
Mann--Kendall, $0{,}05$ & 0{,}0312 & 0{,}0302 & \textbf{0{,}0051}$^{-}$ & \textbf{0{,}0048}$^{-}$ & \textbf{0{,}0046}$^{-}$ \\
Bartels (d), $0{,}10$ & 0{,}0961 & 0{,}0965 & 0{,}1089$^{+}$ & 0{,}1076$^{+}$ & 0{,}1000 \\
Bartels (d), $0{,}05$ & 0{,}0470 & 0{,}0451 & 0{,}0543$^{+}$ & 0{,}0555$^{+}$ & 0{,}0504 \\
Smirnov (d), $0{,}10$ et $0{,}05$ & 0{,}0286 & 0{,}0282 & 0{,}0252 & 0{,}0215$^{-}$ & 0{,}0363$^{+}$ \\
Spearman ratio / temps (d), $0{,}10$ & 0{,}0962 & 0{,}1007 & 0{,}0584$^{-}$ & 0{,}0528$^{-}$ & 0{,}0596$^{-}$ \\
Spearman ratio / temps (d), $0{,}05$ & 0{,}0458 & 0{,}0456 & \textbf{0{,}0182}$^{-}$ & \textbf{0{,}0152}$^{-}$ & 0{,}0192$^{-\,\mathrm{nt}}$ \\
Cox--Stuart (d), $p \le 0{,}125$ & 0{,}1250 & 0{,}1247 & 0{,}1143$^{-}$ & 0{,}1277 & 0{,}1115$^{-}$ \\
\end{tabular}
\end{center}

\noindent
(d)~: diagnostic, sans verdict. Sans signe~: taille exacte dans l'intervalle de Clopper--Pearson à
95~\%. $^{-}$, $^{+}$~: taille exacte hors de l'intervalle, taux au-dessous ou au-dessus, écart
mineur~; nt~: écart non tranché~; en gras~: distorsion matérielle (classes de la
section~\ref{sec:calibration-mc}). Demi-largeur des intervalles~: au plus $0{,}010$. Suites à
$0{,}05$ et Cox--Stuart à $0{,}10$ ne peuvent pas rejeter à $T = 8$. Script
\code{tests/calibration\_regime\_p\_exactes\_t8.R}, sortie
\code{docs/tableaux/}\allowbreak\code{20261225-}\allowbreak\code{issue661-regime-p-exactes.md}, où ces
plans sont notés P1 à P4.
```

## 2. Paragraphe de lecture

Il remplace « Trois constats… au-delà de ces constats. ». La phrase « Les mesures des fiches qui ne précisent pas le régime… » reste.

```latex
\noindent
\emph{Lecture.} Sur les volumes resserrés de J1 (plan~I), les treize taux sont compatibles avec la
taille exacte. Sur les volumes dispersés de J2, 24 des 39 taux s'en écartent, plus que le hasard ne
l'explique (sur les 52 taux du tableau, au plus $2{,}6$ exclusions attendues). \emph{Écarts matériels, tous conservateurs}~: Mann--Kendall rejette
environ trois fois moins souvent que sa taille à $0{,}10$ ($0{,}0173$ à $0{,}0197$ contre
$0{,}0610$) et six fois moins à $0{,}05$~; Spearman ratio contre temps, de même alternative, va
dans le même sens. \emph{Écarts libéraux, tous mineurs}~: Bartels sous II et III, Smirnov sous IV,
Spearman ratio contre volume sous IV à $0{,}10$ ($0{,}1086$ $[0{,}0992~;~0{,}1185]$ contre
$0{,}0962$), seule ligne à verdict concernée. Durbin--Watson et les suites restent compatibles, à une
case près, conservatrice.

\emph{Origine.} Le régime est estimé sur les données mêmes que lit le test. Sous III, les $r_t$ sont
i.i.d. et Mann--Kendall est compatible avec sa taille sur l'ensemble des jeux ($0{,}0578$
$[0{,}0546~;~0{,}0611]$)~: l'écart vient de la seule sélection par le régime. Sous II et IV, il
réunit cette sélection et l'inégale dispersion des $r_t$. \emph{Résultat exact}~: $\hat\delta$ ne
dépendant pas de l'ordre des années, le taux de rejet sachant $\hat\pi_t$ constant d'une
statistique des rangs dans le temps (Mann--Kendall, Spearman ratio contre temps, Cox--Stuart, suites, Bartels),
moyenné sur les $T!$ ordres chronologiques des mêmes volumes, égale sa taille exacte. L'écart dépend
donc de l'ordre des volumes, et le sens observé sur J2, dont les petits volumes sont en début et en
fin de période, ne se transpose pas~: s'il est conservateur pour un ordre, il est libéral pour
d'autres, d'une ampleur non chiffrée ici.

\emph{Conséquence.} À $\hat\pi_t$ constant et sur des volumes disposés comme ceux de J2, un \code{OK}
de Mann--Kendall est une preuve plus faible encore d'absence de tendance que sa puissance
inconditionnelle ne le laisse penser. Hors de ce régime, la même loi exacte rejetterait à $0{,}10$ dans
$0{,}0985$ à $0{,}1271$ des jeux des plans II à IV~: c'est l'un des motifs de la règle~R7, qui ne l'y
attribue pas. \emph{Statut}~: constats de simulation sous quatre plans, muets sur d'autres volumes ou
un autre $T$~; les intervalles ne mesurent que l'incertitude due au nombre de jeux, aucune p-value
de Monte-Carlo n'intervenant. Les classes de lecture ont été fixées avant l'exécution, mais après un
aperçu portant sur les 4\,000 premiers jeux de chaque plan (20~\%).
```

Le tableau compte 52 taux, dont 24 excluent la taille. Le fichier compte 26 sur 56, parce qu'il compte Smirnov aux deux seuils.

## 3. Phrases des autres sections

**`sec:t8`** : remplacer « quand le modèle générateur a $\pi_t$ constant, … non quantifiés au-delà). » par :

```latex
sous quatre plans, les taux de rejet sachant $\hat\pi_t$ constant sont compatibles avec la taille
exacte sur les volumes de J1, et s'en écartent sur ceux de J2~: Mann--Kendall rejette environ trois
fois moins souvent à $0{,}10$, et les écarts libéraux restent mineurs (constats de simulation,
section~\ref{sec:base-residus}, où il est établi que le sens de l'écart dépend de l'ordre
chronologique des volumes). Quand le modèle générateur a $\pi_t$ variable, un $\hat\delta$ estimé au
bord~1 fait en outre attribuer une loi qui n'est alors qu'approchée.
```
La phrase suivante (« L'utilisateur dont le jeu… ») reste.

**`fiche:durbin-watson`** : remplacer « son niveau y est $\alpha$ par construction… constat propre à ce scénario. » par :

```latex
sous $\pi_t$ constant, son niveau est $\alpha$ par construction, la loi de $\mathrm{DW}$ étant
continue, mais non conditionnellement à $\hat\pi_t$ constant. Le taux mesuré dans ce régime
(section~\ref{sec:base-residus}) est compatible avec $\alpha$ sous quatre plans, sauf un écart mineur
conservateur ($0{,}0414$ $[0{,}0355~;~0{,}0479]$ à $0{,}05$, $\delta = 0$).
```

**`fiche:mann-kendall`**, rubrique Pertinence, après « niveau du mélange exacte~/ Monte-Carlo non tabulé. » :

```latex
Niveau de la p-value exacte \emph{sachant $\hat\pi_t$ constant} (section~\ref{sec:base-residus},
quatre plans)~: compatible sur les volumes de J1~; sur ceux de J2, $0{,}0173$ à $0{,}0197$ pour une
taille de $0{,}0610$, et $0{,}0046$ à $0{,}0051$ pour $0{,}0312$, distorsion matérielle conservatrice.
Le sens de l'écart dépend de l'ordre chronologique des volumes. Sur des volumes disposés comme ceux de
J2, un \code{OK} dans ce régime n'établit donc pas l'absence de tendance.
```

**`fiche:spearman`**, rubrique Pertinence, même place :

```latex
Niveau de la p-value exacte sachant $\hat\pi_t$ constant (section~\ref{sec:base-residus}, quatre
plans)~: compatible sur les volumes de J1~; sur ceux de J2, ratio contre volume, de $0{,}0881$ à
$0{,}1086$ pour une taille de $0{,}0962$, écarts au plus mineurs, des deux côtés~; ratio contre temps,
de $0{,}0528$ à $0{,}0596$, côté conservateur, comme Mann--Kendall.
```

## 4. m-24, formulations définitives

- **`tab:nature`**, quatre rangées (Spearman ratio / volume, Mann-Kendall, Durbin-Watson, suites) : « Distribution exacte à privilégier » devient
  `Loi exacte sous $\pi_t$ constant~; niveau sachant $\hat\pi_t$ constant mesuré en section~\ref{sec:base-residus}`
  La suite propre à chaque rangée est gardée. La rangée de Bartels dit déjà « Loi exacte sous $\pi_t$ constant » : la garder.
- **`fiche:bartels`** : remplacer « son apport tient au niveau, exact à $\hat\pi_t$ constant sans hypothèse sur la loi des $\varepsilon_t$ » par :

```latex
son apport tient au niveau, exact sous $\pi_t$ constant sans hypothèse sur la loi des
$\varepsilon_t$, mais non conditionnellement à $\hat\pi_t$ constant (de $0{,}1000$ à $0{,}1089$ sur les
volumes de J2 pour une taille de $0{,}0961$, écarts au plus mineurs, section~\ref{sec:base-residus})
```

## 5. Q-2 : (a) confirmée, motif corrigé

**Phrase pour le mainteneur :** « Je recommande de documenter sans changer le moteur. L'écart de Mann-Kendall est conservateur sur les volumes de J2 mais serait libéral pour d'autres ordres chronologiques. Il se compense exactement en moyenne sur ces ordres, reste voisin du seuil nominal dans le cas défavorable que j'ai essayé (0,10 à 0,10), et la p Monte-Carlo actuelle montre la même baisse sur J2, donc ne le corrige pas. »

**À lui dire aussi :** aucun arrêt n'est déclenché par la mesure officielle, mais l'ordre défavorable de l'essai serait classé « distorsion matérielle libérale » sur une ligne à verdict. C'est le cas pour lequel D.2 prévoit de lui poser la question, option (c) de CV-18 comprise. Je ne recommande pas (c) : elle change des p retenues et peut-être des verdicts, pour un écart d'ampleur limitée.

**Question jointe :** faut-il versionner la mesure sur l'ordre des volumes ? Je recommande oui : quelques minutes de calcul sur les jeux déjà tirés, un complément au script, un audit léger. « D'une ampleur non chiffrée ici » serait alors remplacé par les chiffres. Sinon, le texte ci-dessus reste exact tel quel.

## Retour

- **Statut** : `revue requise` pour Q-2 et la question jointe ; `complet` pour les textes.
- **Résultat** : textes 1 à 4 applicables tout de suite, vrais dans les deux cas. Q-2 (a) confirmée avec un nouveau motif.
- **Preuves**
  - *Vérifié* : sortie officielle lue en entier ; tableau et décomptes recomptés (24 sur 52, 26 sur 56) ; résultat exact sur l'ordre, démontré et retrouvé numériquement ; δ̂ inchangé par permutation des années (30 jeux, écart nul) ; ordre défavorable contrôlé sur une moitié de jeux non utilisée pour le choisir.
  - *Hypothèse* : le rôle des petits volumes comme explication.
  - *Non vérifié* : compilation des textes LaTeX. Les emplacements ont été lus pendant que `docwriter` modifiait le fichier : se repérer aux phrases citées, non aux numéros de ligne.
- **Informations manquantes** : l'ampleur pour d'autres ordres n'a pas de mesure versionnée. Elle ne doit pas entrer au `.tex` en l'état.
- **Décisions non résolues** (mainteneur) : Q-2, puis versionner ou non la mesure d'ordre.
- **Critères déclenchés** : validité à T = 8 sachant π̂ constant, qu'aucun résultat exact ne tranche pour un ordre donné ; je corrige aussi le motif de ma spécification (Q-2), à consigner.
- **Constats hors périmètre** : aucun.
- **Prochaine action recommandée** : porter Q-2 et la question jointe au mainteneur ; `docwriter` applique les textes sans attendre.
