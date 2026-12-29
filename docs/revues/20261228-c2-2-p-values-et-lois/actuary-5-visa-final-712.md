# Visa final d'`actuary` sur #712 : ACCORDÉ

- **Moteur après** : `02e2ce09e28691a7ab8b0787c1ce5695` (avant : `ab20fe85d9982fb5796e28f347091631`).
- **Tableau** : `35dbec7585b0712786907e9335b607a2`, à commiter tel quel. Son script est bien `e393b289…`.
- **Lignes couvertes** :
  - § 1 : les trois lignes, inchangées depuis mon premier avis.
  - § 2 : coin 6 × 6, graine 8, B = 199, p globale 0,100 → 0,095. C'est la valeur visée d'avance.
  - § 3 : les 21 graines du coin 7 × 7. Les 17 p changées et les 3 franchissements (12, 18, 20) sont ceux de mon propre calcul.
  - § 4 et § 5 : aucun autre changement.
- **Hors de ce visa** : les verdicts, `ECHEC` → `ALERTE`, relèvent du visa exprès du mainteneur. Mon avis reste favorable.
- **Textes du tableau** : justes. Le sens de variation des p de famille y est bien dit.
- **`fk_recalcul()`** : les trois lignes que j'avais dictées sont posées sans changement. L'oracle est aligné comme demandé.

## 1. `taille_lissee()` : laisser les six copies

Écart mesuré pour `CorrDev` à 8 × 8 (9 990 simulations) : -0,0004 au seuil 0,10 et -0,0001 au seuil 0,05 ; au plus 2,5e-6 pour les trois autres statistiques testées. Les taux et les références publiés viennent tous de l'ancien comptage : ils restent comparables entre eux.
Mineur à consigner (ADR 0018) : aligner les copies modifiables avant une éventuelle nouvelle mesure Merz-Wüthrich. La relance de #677 n'est pas concernée, car `calibration_mc_t8.R` n'a pas cette fonction.

## 2. Alpha au bruit relatif de 1e-9 : accepté tel quel

Il faut un triangle presque sans aléa ; à 1e-6, rien ne change. L'effet va vers moins de sévérité, sans changement de verdict.
La limite est dite dans le passage B ci-dessous. Le commentaire « grandeurs d'ordre 1 » du moteur est inexact pour Alpha, mais il ne justifie pas de changer le md5 visé.

## 3. P de famille : oui, le document doit le dire

J'ai refait la mesure sur 10 graines à 8 × 8, B = 999, chaque simulation étant prise à son tour comme observée :

| Ligne | Part des p changées | Plus forte hausse | Plus forte baisse | Taux de rejet à 0,10 et 0,05 |
|---|---|---|---|---|
| M1 | 0 | – | – | inchangés |
| M2 | 0,07 % | 0,002 | 0,001 | inchangés |
| M3 | 21,5 % (16,5 à 28,3 % selon la graine) | 0,039 | 0,004 | inchangés |
| globale | 6,2 % | 0,032 | 0,002 | inchangés |

- Cela confirme `audit`. Pour M3, la variation moyenne est de l'ordre de 1e-5 et aucune décision ne bascule au seuil 0,10.
- **Correction de mon avis précédent** : je n'avais « pas observé » de hausse d'une p de famille. Il y en a.

## Passages prêts à poser, pour `docwriter`

**A. `fiche:procedure-mc`, `\Pval`** (§ 2.3), après « borné à~1. » :

```latex
Deux valeurs égales à $10^{-12}$ près (écart relatif au-dessus de~1, absolu en dessous~; règle
de la section~\ref{sec:ex-aequo}, plancher~1) comptent comme égales~: sans cette tolérance,
l'arrondi ferait perdre une partie des égalités d'une statistique discrète.
```

**B. `sec:ex-aequo`, fin du paragraphe « Périmètre »** :

```latex
\emph{Comptage des p-values de Monte-Carlo.} La même fonction, au plancher~1, est appliquée
ensemble à la statistique observée et à ses valeurs simulées avant le comptage, pour toutes les
statistiques des deux catalogues (\code{engine\_p\_mc()}, \code{.engine\_minp\_rangs()})~; le
calcul des statistiques n'en est pas modifié. Limite~: la tolérance étant absolue sous~1, les
valeurs d'une statistique dont la loi simulée serait resserrée à l'échelle de $10^{-12}$ (famille
$\alpha$ sur un triangle presque sans aléa) seraient confondues, et sa p-value augmentée.
```

Dans la même section, « ne sont aplatis » doit devenir « ne sont aplatis dans leur calcul ».

**C. `fiche:p-famille`, `\Loi`**, après « comptes qui incluent l'item lui-même » :

```latex
, les égalités étant jugées à la même tolérance que dans \code{engine\_p\_mc()}
(section~\ref{sec:ex-aequo})
```

**D. `mw:m3cor`, rubrique 7** (§ 2.4), après les niveaux. À reprendre sous les deux tableaux de `sec:calib-mc-mw`, en remplaçant « Ces niveaux et ces puissances » par « Les taux de \code{CorrDev} » :

```latex
Ces niveaux et ces puissances ont été mesurés avec un comptage des égalités exact au bit, et non
à la tolérance de la section~\ref{sec:ex-aequo}. La tolérance ne pouvant qu'augmenter la p-value
d'une ligne, elle ne peut qu'abaisser ces taux~; sous $H_0$, sur un triangle $8 \times 8$, la
baisse attendue est inférieure à $0{,}002$, sous l'erreur type de simulation ($0{,}0067$ pour un
taux de $0{,}10$ et 2\,000 triangles). Taux non remesurés~; baisse non évaluée pour les puissances.
```

**E. `sec:lecture-conjointe`, « Niveau mesuré »**, après « aucune distorsion libérale n'est observée, à la précision de la mesure. » :

```latex
En méthode Merz--Wüthrich, ces taux ont été mesurés avec un comptage des égalités exact au bit.
La tolérance de la section~\ref{sec:ex-aequo} peut faire varier une p de famille ou la p globale
dans les deux sens, les simulations changeant de rang elles aussi. Constat de simulation, sur le
triangle de contrôle $8 \times 8$ ($B = 999$, dix graines, chaque réplication prise à son tour
comme observée)~: la p de famille de M3 change dans environ un cas sur cinq, d'au plus $0{,}04$, sans
que le taux de rejet change aux seuils $0{,}10$ et $0{,}05$. Taux non remesurés.
```

**Traçabilité du passage E** : ses chiffres viennent de mes scripts, qui ne sont pas versionnés. Il faut verser cet avis et `m3b.R` (qui lit `ana.R`, et les sorties de `scan2.R`) dans `docs/revues/20261228-c2-2-p-values-et-lois/` avant de les citer.

## Retour

- **Statut** : `complet`.
- **Vérifié** :
  - les deux md5 et le diff de la reprise ;
  - `test_p_famille.R` 30 sur 30, `test_copies_fk.R` 27 sur 27, `test_outillage_mesure.R` 119 sur 119 ;
  - les mesures ci-dessus, dans `/tmp/claude-0/s/784234532199/scratchpad/actuary712/` (`tlb.R`, `m3b.R`).
- **Non vérifié** : tableau non relancé par son script ; batterie complète ; effet sur les puissances ; compilation des passages LaTeX. Le cas Alpha est repris d'`audit`.
- **Hypothèse** : la baisse sous 0,002, mesurée sur les réplications du bootstrap, vaut aussi pour les triangles du plan de calibration.
- **Décision à prendre** : le changement de verdict (mainteneur).
- **Critères déclenchés** : changement de verdict. Aucun désaccord avec `audit`.
- **Textes dictés par moi** : les passages A à E et les trois lignes de `fk_recalcul()`. Une autre consultation doit les relire dans leur contexte ; je ne les valide pas.
- **À noter pour #677** : sa spécification cite les anciens md5 du moteur et de `calibration_mc_t8.R`, avec un ordre d'arrêt en cas d'écart (relevé par `coder`). À mettre à jour avant la relance au gel.
- **Constats hors périmètre** : aucun.
- **Prochaine action** : séance du mainteneur sur ce tableau, puis commit de l'ensemble.
