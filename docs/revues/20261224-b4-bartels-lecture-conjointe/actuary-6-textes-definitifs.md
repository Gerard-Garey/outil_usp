*Rapport de l'agent actuary (IA), 25/12/2026, versé tel quel par la session principale.*

# B4 : textes définitifs sur l'ordre des volumes (#661)

**En bref**
- **Question 1 (plan I)** : oui, il faut le citer. Il donne la valeur la plus haute (0,1061). Il est aussi le seul des quatre plans de Mann-Kendall qui n'avait pas été lu avant le protocole. L'omettre serait une lecture sélective et laisserait croire que des volumes resserrés protègent.
- **Question 2 (ordre non unique)** : le texte dit « un ordre défavorable par plan », non unique, et que rien n'établit qu'il soit le pire.
- **« Petits volumes en milieu de période »** : exact pour les quatre plans de Mann-Kendall, et pour cette ligne seulement.
- **« Au voisinage du seuil nominal »** : juste à 0,10, car les quatre intervalles contiennent 0,10. À 0,05, le plan I dépasse le seuil nominal, et le texte le dit.
- **V-1 et V-2** : texte final ci-dessous. **V-3** est contenue dans le bloc 2. **V-4** est précisée en (d). J'ajoute **V-5**, deux mots.
- **Cas d'information du mainteneur** : aucun des deux n'est rencontré. Je recommande quand même une ligne dans la PR (voir (e)).

Essai fait sur une copie hors dépôt portant tous ces textes :
- elle compile, sans renvoi indéfini ;
- `controle_doc_nd.R --bloquant` rend le code 0 ;
- `concordance_doc_moteur.R --strict` donne 0 écart.

---

# (a) Blocs LaTeX définitifs

## Bloc 1, `sec:base-residus`
Remplace « s'il est conservateur pour un ordre, il est libéral pour d'autres, d'une ampleur non chiffrée ici. »

La coupure du nom de fichier de sortie est à garder telle quelle : sans elle, une ligne déborde de 65 pt et le contrôle bloquant échoue.

```latex
s'il est conservateur pour un ordre, il est libéral pour
d'autres.

\emph{Ampleur, pour les lignes à verdict qui lisent l'ordre des années} (constat de simulation, mesure
exploratoire~: jeux à $\hat\pi_t$ constant des quatre plans, $8! = 40\,320$ ordres des volumes~; script
\code{tests/}\allowbreak\code{calibration\_regime\_ordre\_volumes\_t8.R}, sortie
\code{docs/tableaux/}\allowbreak\code{20261225-}\allowbreak\code{issue661-regime-}\allowbreak\code{ordre-volumes.md}).
Mann--Kendall à $0{,}10$, pour une taille de $0{,}0610$~: sur l'ensemble des ordres, les taux mesurés
ont, selon le plan, un quantile à 5~\% de $0{,}0309$ à $0{,}0332$ et un quantile à 95~\% de $0{,}0876$ à
$0{,}0913$, étendue que le bruit de simulation élargit. Du plus conservateur au plus libéral, l'ordre de
J2 est au rang 17 sous II, 13 sous III et 49 sous IV, celui de J1 au rang 21\,049. Des volumes
croissants, ordre fixé d'avance, donnent de $0{,}0549$ à $0{,}0640$, soit au plus un écart mineur,
conservateur.

Un ordre défavorable par plan, de taux maximal sur une moitié des jeux, est lu sur l'autre moitié~:
$0{,}1061$ $[0{,}0977~;~0{,}1149]$ sous I, $0{,}0978$ $[0{,}0886~;~0{,}1077]$ sous II, $0{,}1011$
$[0{,}0929~;~0{,}1098]$ sous III et $0{,}1027$ $[0{,}0899~;~0{,}1167]$ sous IV. L'écart à la taille est
libéral, matériel sous I et III, non tranché sous II et IV~; le taux est au voisinage du seuil nominal
$0{,}10$, que contiennent les quatre intervalles. Au seuil $0{,}05$, les mêmes ordres donnent de
$0{,}0525$ à $0{,}0599$ pour une taille de $0{,}0312$, et le seuil nominal est dépassé sous I
($[0{,}0535~;~0{,}0669]$). Dans un tel ordre, un rejet de Mann--Kendall est une preuve plus faible de
tendance que sa taille exacte ne le laisse penser. Les quatre ordres retenus placent les petits volumes
en milieu de période (les trois plus petits aux années 3 à 5 ou 4 à 6)~: c'est une description, non une
explication établie. Ils ne sont pas uniques, un ordre et son inverse ayant toujours le même taux, et
rien n'établit qu'ils soient les plus défavorables.

Durbin--Watson et les suites, lus de même à $0{,}10$, chacun dans ses propres ordres défavorables,
donnent de $0{,}1037$ à $0{,}1349$ (taille $0{,}1000$) et de $0{,}0617$ à $0{,}0655$ (taille
$0{,}0571$), soit au plus des écarts mineurs~; Durbin--Watson y dépasse toutefois son seuil nominal sous
I, II et IV, le plus nettement sous IV ($[0{,}1204~;~0{,}1504]$, et $0{,}0682$
$[0{,}0576~;~0{,}0799]$ à $0{,}05$). L'égalité en moyenne n'est pas établie pour lui, qui lit les valeurs
et non les rangs. Un essai sur Mann--Kendall, plans II à IV, avait été lu avant l'écriture du
protocole~: pour ces taux, la mesure n'est pas une confirmation indépendante~; le plan~I, Durbin--Watson
et les suites n'avaient pas été lus. Les intervalles tiennent compte du nombre de jeux, non de la
multiplicité des cas. Aucune règle du moteur n'en dépend.
```

## Bloc 2, `fiche:mann-kendall`
Remplace « Le sens de l'écart dépend de l'ordre chronologique des volumes. Sur des volumes disposés comme ceux de J2, un \code{OK} dans ce régime n'établit donc pas l'absence de tendance. » La fiche passe de 8 054 à 8 261 caractères (plafond 10 500).

```latex
Le sens de l'écart dépend de l'ordre chronologique des volumes~: dans un ordre défavorable, petits volumes en milieu de période, le taux à $0{,}10$ est de $0{,}0978$ à $0{,}1061$ selon le plan, volumes de J1 compris (même section). Un \code{OK} n'établit pas l'absence de tendance~; sur des volumes disposés comme ceux de J2, il en est, dans ce régime, une preuve plus faible encore.
```

---

# (b) Emplacement → valeur → ligne de `docs/tableaux/20261225-issue661-regime-ordre-volumes.md`

| Emplacement | Valeur | Ligne(s) |
|---|---|---|
| `@DATE@` | 20261225 | nom du fichier |
| `@Q05@`, étendu aux quatre plans | 0,0309 / 0,0332 / 0,0315 / 0,0321, donc 0,0309 à 0,0332 | 48, 53, 58, 63 |
| `@Q95@`, étendu aux quatre plans | 0,0913 / 0,0876 / 0,0906 / 0,0901, donc 0,0876 à 0,0913 | 48, 53, 58, 63 |
| `@CROIS@`, étendu aux quatre plans | 0,0590 / 0,0553 / 0,0549 / 0,0640, donc 0,0549 à 0,0640 ; II et III écart mineur, I et IV compatibles | 100, 105, 110, 115 |
| `@RANG@` | I 21 049 ; II 17 ; III 13 ; IV 49 | 75, 80, 85, 90 |
| (nouveau) plan I | 0,1061 [0,0977 ; 0,1149], distorsion matérielle | 127 |
| `@II@` | 0,0978 [0,0886 ; 0,1077], non tranché | 132 |
| `@III@` | 0,1011 [0,0929 ; 0,1098], distorsion matérielle | 137 |
| `@IV@` | 0,1027 [0,0899 ; 0,1167], non tranché | 142 |
| `@MIN05@`, `@MAX05@` | 0,0525 (II), 0,0599 (I) ; intervalle de I [0,0535 ; 0,0669] | 133, 128 (et 138, 143) |
| `@DWMIN@`, `@DWMAX@` | 0,1037 (III), 0,1349 (IV) [0,1204 ; 0,1504] | 140, 145 (et 130, 135) |
| (nouveau) Durbin-Watson, IV, 0,05 | 0,0682 [0,0576 ; 0,0799] | 146 |
| (nouveau) Durbin-Watson au-dessus de 0,10 | borne basse 0,1002 (I), 0,1022 (II), 0,1204 (IV) ; III contient 0,10 | 130, 135, 145, 140 |
| `@RMIN@`, `@RMAX@` | 0,0617 (II), 0,0655 (I) | 134, 129 (et 139, 144) |
| `@petits volumes…@` | trois plus petits aux années 4 à 6 (I), 3 à 5 (II, III, IV) | 127, 132, 137, 142 |
| `@MIN10@`, `@MAX10@` (fiche) | 0,0978 (II), 0,1061 (I) | 132, 127 |

**Portée des quantiles.** Le texte prévu (« les taux vont de… pour neuf ordres sur dix ») confondait taux mesurés et taux vrais. Le texte final donne les quantiles des taux mesurés et dit que le bruit les élargit.

**Description des ordres, plan par plan.** I à III ont une forme en V. IV a les petits volumes aux années 3 à 5, mais son plus gros volume (300) est à l'année 6. « Petits volumes en milieu de période » est donc vrai partout ; « gros volumes aux extrémités » serait faux pour IV. L'expression ne s'applique ni à Durbin-Watson ni aux suites, et le texte ne le fait pas.

---

# (c) Textes V-1 à V-5 définitifs

**V-1, `sec:t8`, modifiée.** La version précédente restait vraie. Celle-ci donne l'ampleur et ne vise que les lignes qui lisent l'ordre. Elle remplace, de « Mann--Kendall rejette environ trois » jusqu'à « l'ordre chronologique des volumes). » :

```latex
Mann--Kendall rejette environ trois
  fois moins souvent à $0{,}10$, et les écarts libéraux y sont mineurs. Pour les lignes qui lisent l'ordre
  des années, ces constats ne se transposent pas à un autre ordre des mêmes volumes~: dans un ordre
  défavorable, Mann--Kendall rejette à $0{,}10$ dans environ $0{,}10$ des jeux, pour une taille de
  $0{,}0610$, volumes de J1 compris (constats de simulation, section~\ref{sec:base-residus}).
```

**V-2, inchangée.** `3 rejets sur 95 réplications dans ce régime, soit $0{,}032$ $[0{,}007~;~0{,}090]$, contre $0{,}292$ tous régimes réunis`. Intervalle recalculé : [0,0066 ; 0,0895].

**V-3.** Absorbée par le bloc 2, rien d'autre à faire.

**V-4.** Voir (d).

**V-5, nouvelle, mineure, `sec:base-residus`, paragraphe « Lecture ».** Sans elle, « tous conservateurs » et « tous mineurs » contredisent en apparence le bloc 1, qui vient plus bas. Écrire :
- `\emph{Écarts matériels du tableau, tous conservateurs}`
- `\emph{Écarts libéraux du tableau, tous mineurs}`

---

# (d) `tab:tracabilite-puissance`

Trois rangées changent. La rangée Spearman et les autres restent telles quelles (Spearman n'est pas couvert par la mesure d'ordre).

Fragments communs :

```latex
% NIVEAU
niveau de la p-value exacte sachant $\hat\pi_t$ constant, quatre plans, et effet de l'ordre des volumes~: section~\ref{sec:base-residus}
% S1, S2 (colonne Recalcul)
\code{tests/}\newline \code{calibration\_regime\allowbreak\_p\_exactes\_t8.R}
\code{tests/}\newline \code{calibration\_regime\allowbreak\_ordre\_volumes\_t8.R}
% F1, F2 (colonne Résultats)
\code{docs/tableaux/}\newline \code{20261225-issue661-regime-p-exactes.md}
\code{docs/tableaux/}\newline \code{20261225-issue661-regime-ordre\allowbreak-volumes.md}
```

| Rangée | Colonne « Puissance, pertinence » | Colonne « Recalcul » | Colonne « Résultats » |
|---|---|---|---|
| Mann-Kendall | remplacer « niveau de la p-value exacte sachant $\hat\pi_t$ constant, quatre plans~: section… » par NIVEAU | après S1 : `,\newline ` S2 | après F1 (en tête) : `,\newline ` F2 |
| Durbin-Watson | après « J2 $0{,}1110$~; $0{,}0535$ » : `~; ` NIVEAU | après `\code{mesure\_dw\_rho\_negatif\_t8.R}` : `,\newline ` S1 `,\newline ` S2 | en tête : F1 `,\newline ` F2 `,\newline `, puis l'existant |
| Suites (Wald-Wolfowitz) | après « J2 $0{,}0635$~; $0{,}0065$ » : `~; ` NIVEAU | après `\code{tests/calibration\_mc\_t8.R}` : `,\newline ` S1 `,\newline ` S2 | en tête : F1 `,\newline ` F2 `,\newline `, puis l'existant |

Le `.tex` d'essai porte tous ces textes appliqués : `/tmp/claude-0/s/797680045784/scratchpad/b1/docs/latex/doc_tests_usp.tex`. `docwriter` peut s'en servir par `diff`.

---

# (e) Cas d'information du mainteneur

- **Cas 1** (Durbin-Watson ou suites en « distorsion matérielle » ou « non tranché » libéral) : **non rencontré**. Les douze cellules sont « compatible » ou « écart mineur ».
- **Cas 2** (Mann-Kendall loin de « environ 0,10 pour 0,061 ») : **non rencontré**. Les taux vont de 0,098 à 0,106.

Je recommande une ligne dans la PR, sans question ni décision à reprendre, car trois faits n'étaient pas dans ce qui lui a été annoncé :
1. l'effet existe aussi sur les volumes resserrés de J1 ;
2. à 0,05, Mann-Kendall atteint 0,060 sous I et dépasse le seuil nominal ;
3. Durbin-Watson atteint 0,135 sous IV à 0,10. Ce taux est classé « mineur » par la bande conventionnelle, mais il dépasse nettement le seuil nominal.

---

# Retour

- **Statut** : `complet` pour cette mission. Il reste la relecture du diff réel de `docwriter`.
- **Résultat** : blocs 1 et 2, V-1, V-2, V-5 et (d) définitifs, sans aucun `@`.
- **Preuves**
  - *Vérifié* :
    - chaque valeur relue à sa ligne ;
    - script versionné réexécuté sans `--ecrire`, avec le fichier brut (md5 `6422de17…`) : T1 à T7 identiques à la sortie officielle ;
    - ex æquo sur la moitié de choix, pour chaque plan : 2 ordres pour Mann-Kendall et Durbin-Watson (l'ordre et son inverse), 128 pour les suites ;
    - pages de la copie : 490, contre 491 pour la base compilée de la même façon. La fiche Mann-Kendall est « à vérifier » (3 pages d'étendue) avant comme après, donc non bloquante ;
    - `git status` propre, rien d'écrit dans le dépôt.
  - *Hypothèse* : aucune dans le texte. Le rôle des petits volumes au milieu y est donné comme description.
  - *Non vérifié* : le nombre 128 ne figure pas dans la sortie versionnée. Je ne l'ai donc pas mis dans le document.
- **Informations manquantes** : aucune.
- **Décisions non résolues** : aucune.
- **Critères déclenchés** : validité à T = 8 sachant π̂ constant pour un ordre donné, qu'aucun résultat exact ne tranche. La mesure y répond pour quatre plans seulement, et le document le dit.
- **Constats hors périmètre** : aucun.
- **Prochaine action recommandée** :
  1. passage unique de `docwriter` : blocs 1 et 2, V-1, V-2, V-5, (d), `\versiondoc` 5.5, et la mention « validé par `actuary` le 25/12/2026 » dans `docs/suivi-documentation/II.md` ;
  2. ligne d'information dans la PR ;
  3. relecture de ce seul diff par `actuary`.
