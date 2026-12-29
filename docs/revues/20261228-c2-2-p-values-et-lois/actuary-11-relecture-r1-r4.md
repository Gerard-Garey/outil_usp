> *Rédigé par actuary (IA).* Relecture en place des six textes dictés par `actuary-10-revue-finale.md` (R1 à R4) et posés par `docwriter`, branche `claude/p-values-et-lois` (PR #740). Tête `3346e271`, `docs/latex/doc_tests_usp.tex` non commité, md5 `e8730e77fb93140405a05f9689d310a4` ; `R/engine.R` md5 `72cb92b59a10ca68718f6bebde8f2174`. Consultation neuve, qui n'est pas l'auteur des textes relus. 28/12/2026.

# Relecture des textes dictés R1 à R4

## Verdict : validé avec réserves

- Tous les chiffres remesurés sont justes. Aucun résultat, σ_USP ou verdict n'est en cause.
- **R1 (deux textes)** : validé sans changement.
- **R2 (deux textes), R3 et R4** : quatre corrections de rédaction, données au § 3. Les quatre remarques de `docwriter` sont fondées.
- J'ajoute deux défauts que `docwriter` n'a pas relevés : la condition sur Cox-Stuart (R2) et un pronom sans antécédent (R3).

## 1. Les quatre remarques de `docwriter`

| Remarque | Décision | Motif |
|---|---|---|
| (1) R2, « et 0,20 pour les suites » | fondée, à corriger | La phrase se lit « sans ex æquo ». Or 0,20 est le taux avec une paire à la médiane ; sans ex æquo il vaut 0,057. |
| (2) R2, « son effet est limité à T = 8 » | fondée, à corriger | « Son » n'a pas d'antécédent clair. De plus, « limité à T = 8 » peut se lire « ne se produit qu'à T = 8 », ce que la suite du paragraphe dément. Le fait mesuré remplace l'adjectif. |
| (3) « (paragraphe précédent) » | fondée, à retirer | Le renvoi porte aussi sur Smirnov, dont le paragraphe ne parle pas. Le paragraphe est juste au-dessus : le renvoi n'apporte rien. |
| (4) R4, T = 10 et 14 | fondée, à corriger | Ne citer que les valeurs de T où un effet apparaît donne une image partielle de l'épreuve. |

## 2. Les six textes, un par un

### R1, `fiche:suites-ratios-bruts` : les deux textes sont validés

- `test_regimes_p_exactes.R`, vérification de la ligne 202 : la ligne à π̂ variable sans p de Monte-Carlo y est de type `test`, verdict `INFO`, sans p retenue, avec le motif en tête et la variante `MENTION_PI_VARIABLE_TEST_SANS_MC`.
- La même vérification couvre le second renvoi : à π̂ constant, le motif est en tête et la phrase de la règle R15 en fin.
- `test_ex_aequo.R`, « #713 jeu du rapport » : test inopérant, p minimale 0,2.

### R2, `sec:ex-aequo` : deux corrections

- **Chiffres** : justes (§ 4).
- **Cox-Stuart, défaut non signalé** : le texte dit que la p de Monte-Carlo n'est pas calculée « avec des ex æquo dans r ». Dans le moteur, elle ne manque que si une différence est nulle, donc si les deux années égales forment une même paire (`USP_CATALOGUE_MC`, clé `CoxStuart`, condition `m < n_p`). Deux années égales prises dans deux paires différentes ne l'empêchent pas.
- **Portée** : des ordres équiprobables supposent π̂ constant. Le texte corrigé le dit.
- **Motif de la différence de traitement** : le texte corrigé renvoie à la règle commune de `sec:h4`, qui donne déjà 0,20 avec sa condition.

### R3, `fiche:suites-wald-wolfowitz` : une correction

« Seule la p-value de Monte-Carlo peut l'être » : « l'être » ne renvoie à aucun participe dans ce qui précède. « Peut être calculée » est juste et coûte 7 caractères. La fiche passe de 10 482 à 10 489 caractères, sous 10 500.

### R4, `sec:lecture-conjointe` : une correction

Les deux références sont bien à T = 8. L'épreuve donne aussi « aucun changement » à T = 10 et 14 : le texte corrigé cite les cinq valeurs de T.

## 3. Corrections, à poser en une fois

### C1 (R2, nouveau paragraphe)

Texte actuel :
```latex
réplications étant tirées d'une loi continue~: c'est une approximation. À la différence des suites avec
ex \ae quo à la médiane et de Cox--Stuart, où elle n'est pas calculée, son effet est limité à $T = 8$.
Sous des ordres équiprobables, avec une paire, deux paires ou un triplet d'ex \ae quo, le taux de rejet
au seuil $0{,}10$ va de $0{,}073$ à $0{,}103$ pour Mann--Kendall et de $0{,}101$ à $0{,}108$ pour Spearman,
contre $0{,}061$ et $0{,}096$ sans ex \ae quo, et $0{,}20$ pour les suites (énumération exacte des $8!$
ordres, hors moteur, sans l'erreur de Monte-Carlo). Ce constat ne se transpose pas à un autre $T$~: à
$T = 13$, deux paires donnent $0{,}127$ pour Mann--Kendall, contre $0{,}100$ sans ex \ae quo (calcul exact
sur la loi de $S$).
```
Texte de remplacement :
```latex
réplications étant tirées d'une loi continue~: c'est une approximation. À $T = 8$, elle laisse le taux
de rejet au seuil $0{,}10$ proche de ce seuil ou en dessous~: sous des ordres équiprobables
($\hat\pi_t$ constant), avec une paire, deux paires ou un triplet d'ex \ae quo, il va de $0{,}073$ à
$0{,}103$ pour Mann--Kendall et de $0{,}101$ à $0{,}108$ pour Spearman, contre $0{,}061$ et $0{,}096$ sans
ex \ae quo (énumération exacte des $8!$ ordres, hors moteur, sans l'erreur de Monte-Carlo). Ce constat ne
se transpose pas à un autre $T$~: à $T = 13$, deux paires donnent $0{,}127$ pour Mann--Kendall, contre
$0{,}100$ sans ex \ae quo (calcul exact sur la loi de $S$). Pour les suites, avec une paire d'ex \ae quo à la
médiane, la même comparaison donnerait à $T = 8$ un taux de $0{,}20$, contre $0{,}057$ sans ex \ae quo
(même énumération)~: la p-value de Monte-Carlo n'y est pas calculée (section~\ref{sec:h4}, règle
commune), non plus que pour Cox--Stuart quand une différence est nulle.
```

### C2 (R2, paragraphe « Valeur de la tolérance »)

Texte actuel :
```latex
la p-value de Monte-Carlo restant calculée (paragraphe précédent)~; pour Cox--Stuart, statistique de Monte-Carlo non
```
Texte de remplacement :
```latex
la p-value de Monte-Carlo restant calculée~; pour Cox--Stuart, statistique de Monte-Carlo non
```

### C3 (R3)

Texte actuel :
```latex
la p-value de Monte-Carlo peut l'être~; la ligne est
```
Texte de remplacement :
```latex
la p-value de Monte-Carlo peut être calculée~; la ligne est
```

### C4 (R4)

Texte actuel :
```latex
\code{premium\_interieur} ($T = 8$) ne change la p-value d'aucune statistique~; sur un jeu simulé à
chacun des $T = 9$, $11$ et $15$, elle change celle de Smirnov seule, diagnostic qui n'est membre d'aucune
famille.
```
Texte de remplacement :
```latex
\code{premium\_interieur} ($T = 8$) ne change la p-value d'aucune statistique~; sur un jeu simulé à
chacun des $T = 9$, $10$, $11$, $14$ et $15$, elle ne change que celle de Smirnov, à $T = 9$, $11$ et $15$
seulement~; cette ligne est un diagnostic, qui n'est membre d'aucune famille.
```

## 4. Mesures

| Affirmation | Mesure | Script |
|---|---|---|
| Mann-Kendall, T = 8, seuil 0,10 | 0,0729 (triplet), 0,0798 (une paire), 0,1030 (deux paires) ; 0,0610 sans ex æquo | `doc10-e.R`, `doc10-d.R` |
| Spearman, T = 8, seuil 0,10 | 0,1009 à 0,1081 ; 0,0962 sans ex æquo | `doc10-e.R`, `s0.R` (nouveau) |
| Mann-Kendall, T = 13, deux paires | 0,1274 contre 0,1000 | `doc10-d.R` |
| Suites, T = 8, seuil 0,10, sur les 8! ordres | 0,0571 sans ex æquo ou avec une paire hors de la médiane ; 0,20 avec une paire à la médiane ; 0,10 avec un triplet à la médiane | `suites.R` (nouveau) |
| Smirnov, part des p changées | 34 % à T = 9, 53 % à T = 11, 51 % à T = 15 ; aucune p changée à T = 8, 10 et 14 | `doc10-f2.R` |
| Références `premium` et `premium_interieur` | T = 8 ; aucun rang changé sur les 32 statistiques de chacune, à une tolérance dix fois plus large que celle du moteur | `s0.R` |

`suites.R` retrouve par énumération complète le 4/20 de `sec:h4` ; sa statistique est contrôlée contre `test_runs()` du moteur sur 41 ordres par cas.

**Contrôle des corrections**, posées sur une copie hors dépôt : chaque texte actuel n'y figure qu'une fois ; `pdflatex`, deux passes, sans erreur ni renvoi indéfini ; `tests/controle_doc_nd.R --bloquant` rend 0 occurrence interdite, 0 fiche en violation et 0 débordement en violation (code 0).

## Retour

- **Statut** : `complet`.
- **Résultat** : validé avec réserves ; R1 validé, C1 à C4 à poser.
- **Vérifié** : § 4, plus lecture des deux fichiers de tests de R1, de l'entrée `CoxStuart` du catalogue et de la règle commune de `sec:h4`.
- **Non vérifié** : batteries et concordance (volet `audit`).
- **Hypothèses** : ordres équiprobables, donc π̂ constant ; volumes distincts pour Spearman. L'épreuve de R4 porte sur un seul jeu simulé par valeur de T.
- **Informations manquantes** : aucune.
- **Décisions non résolues** : C1 à C4 sont dictés par moi. La règle 9 demande qu'une autre consultation les relise une fois posés ; ce n'est pas à moi de les valider.
- **Critères déclenchés** : aucun. Pas de changement de résultat ni de désaccord de fond avec `actuary-10`.
- **Constats hors périmètre** : aucun.
- **Prochaine action** : poser C1 à C4, faire relire leur diff par une autre consultation, puis commit et PDF. Verser `suites.R` et `s0.R` (dossier `/tmp/claude-0/s/124456526546/scratchpad/actuary-11/`) à côté des scripts `doc10-*`.
