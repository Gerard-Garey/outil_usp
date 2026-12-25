*Rédigé par l'agent `actuary-approfondi` (IA), le 25/12/2026, branche `claude/document-et-mesures` (B5), tête `197140f`. Refs #664, #665, #666, #667, #668, #672. Lecture seule : rien n'est modifié dans le dépôt.*

# Visa de fin de branche de B5 (règle 9)

## 1. Verdict

**Validé avec réserves.** Les réserves sont toutes écrites : 28 remplacements dans `actuary-5-editions.json` (13 au `.tex`, 6 à l'inventaire, 9 au suivi). **Une fois appliqués tels quels, le visa est plein**, sans nouvelle consultation.

Trois retouches corrigent une erreur ; les autres complètent ou accordent.

| Erreur | Lieu | Retouche |
|---|---|---|
| « erreur de Monte-Carlo de chaque taux : 0,41 point au plus » : faux pour les taux de l'une ou l'autre bande, cités dans le même alinéa (0,45 et 0,43 au tableau T5) | T667-1, `sec:graphiques` | R13 |
| « l'ensemble équivaut à ε_t i.i.d. » : après K6, la phrase couvre la section C, où il n'y a qu'une implication | `sec:h3` | R9 |
| Fisher (1922, *JRSS*) rattaché à `fiche:fisher-global` ; il est cité par `fiche:student-pente-modele-auxiliaire` | inventaire | I1 |

R9 vient de la rencontre de deux rapports : `regulatory` a ajouté la factorisation séquentielle (K6), et `actuary-4` (§ 5, limite 4) a établi que la réciproque est fausse. Aucun des deux n'avait relu la suite de la phrase.

## 2. Ce qui a été relu

- **Le diff réel** : les 117 textes sont appliqués à la lettre, vérifié par comparaison mécanique. Tout ce qui s'y ajoute a été lu : K1 à K8c, les sept textes d'`actuary-4`, les retouches de `docwriter`.
- **`CONTEXT.md`, ADR 0005 et 0014, inventaire, suivi** : lus dans le diff.
- **#667** : 24 taux recalculés depuis le `-brut.tsv` (Q1 à Q4), tous conformes au tableau, à l'ADR 0014 et à `CONTEXT.md`. Les classes sont bien celles du critère fixé d'avance ; la cellule « non tranché » est dite telle partout. La règle de lecture ne dépend pas des taux. Les intervalles et les erreurs de Monte-Carlo du tableau sont repris, non reproduits exactement : mon calcul, plus grossier, donne des erreurs supérieures de 0,02 à 0,03 point.
- **#665** : la propriété est présentée comme une propriété du calcul, non comme une approximation. L'exception du 8 × 5 et les exclusions (MSEP, σ_USP, `sigma_boot`) sont écrites.

## 3. Les six écarts de `docwriter`

| N° | Écart | Avis |
|---|---|---|
| 1 | phrase de tête de `sec:biblio` | **fond juste, forme à changer** (R1). Tel qu'écrit, « n'ont pas été relues […] hors […] les sources secondaires » laisse entendre que celles-ci ont été relues en entier, ce que rien n'établit (documentation IMSL, Stewart 1998, Reid 2022). Et l'entrée EIOPA-BoS-14/178 ne dit pas sa version relue. R1 dit seulement que la liste ne les vise pas |
| 2 | variance de la colonne J−1 | **accepté**. `actuary-4` écrivait que la colonne « garde la valeur de la règle » dans `sigma_boot` ; or elle y est *simulée* avec l'estimateur direct, et seule la MSEP de la réplication lit la règle. Le texte de `docwriter` est le bon |
| 3 | « trois méthodes » | accepté |
| 4 | « traduction numérique du QQ-plot, exacte à T ≤ 10 » | accepté |
| 5 | « à T = 8 » dans `sec:verif` | accepté |
| 6 | m-29c porté par le commit de #668 | accepté, sans effet de fond |

## 4. Les signalements

### 4.1 Exactitude dite sans la réserve de la section C : à corriger (#664)

L'asymétrie serait relevée : la réserve figure pour Spearman et manque pour Smirnov et Pitman dans les mêmes tableaux. Textes R2 et R3 (premier alinéa de `sec:t8`), R4 et R5 (tableau 1), R6 (tableau 2).

**Deux lieux de plus**, trouvés en relisant : `fiche:smirnov` affirme que la loi « suppose seulement les z_t échangeables » (R7), et `fiche:spearman` ne nomme pas l'hypothèse de volumes fixés (R8 ; la parenthèse sur les ex æquo, traités en rubrique 5, laisse la place).

### 4.2 Royston (1995) : compté, donc 117 (#668)

La règle de l'inventaire compte les textes nommés sans notice (Stevens, Royston 1983). Royston (1995) l'est, et davantage : c'est l'algorithme que `shapiro.test()` déclare employer, donc la source réelle de la p non simulée. Statut [P] : j'ai lu sa notice dans l'aide de R 4.3.3. Classe B, comme Royston (1992). R12 donne la notice au `.tex` ; I2 à I6 mettent l'inventaire à **117** ([P+] 5, [P] 54, [NV] 58).

### 4.3 « Convergence lente » et « corrige le biais » : relèvent de #668

Ce ne sont pas des mineurs écartés : CV-22 vise les affirmations de vitesse, et les deux phrases affirment une propriété sans source.

- **Breusch-Pagan 1979, tableau 1** : R10 reprend la formule de la ligne de Koenker, « vitesse de convergence non établie dans la littérature consultée ».
- **Ljung-Box** : R11 remplace l'affirmation par ce qui se démontre. Pour un bruit blanc gaussien de moyenne connue, la variance de ρ̂_k vaut exactement (T − k)/(T(T + 2)) ; Q_LB a donc pour espérance h, celle de sa loi limite. Avec une moyenne estimée, ce n'est qu'une approximation. Contrôlé par simulation à T = 8, k = 2 : 0,07496 pour 0,075.

### 4.4 `docs/latex/CONVENTIONS.md`

La mesure périmée de `mw:m1d` (12 479 caractères au lieu de 12 687) est un mineur à écarter : le budget est tenu et le contrôle lit la valeur réelle.

## 5. `CONTEXT.md` : les quatre retouches de la session sont bonnes

- δ < 1 dans « Volumes prédéterminés » : exact, et nécessaire. Sans lui, l'entrée laissait croire que seules les lignes sur le volume sont en cause.
- « bande simultanée conditionnelle au régime de δ̂ » : conforme à l'_Avoid_ de l'entrée voisine.
- la virgule, « hypothèse contredite » : bonnes.

Aucun changement demandé. Les annotations des ADR 0005 et 0014 sont validées telles quelles.

## 6. Contrôles, sur une copie où les 28 retouches sont appliquées

| Contrôle | Résultat |
|---|---|
| Unicité de chaque `ancien` dans le fichier du dépôt | 28 sur 28 |
| Compilation | aucune erreur, aucun renvoi indéfini, 494 pages, aucun débordement nouveau |
| `controle_doc_nd.R --bloquant` | code 0, 0 violation |
| `concordance_doc_moteur.R --strict` | code 0, 0 écart |

| Fiche | Caractères | Plafond |
|---|---|---|
| `fiche:spearman` | 10 497 | 10 500 (3 pages) |
| `fiche:suites-ratios-bruts` | 10 496 | 10 500 |
| `fiche:qqnorm` | 10 479 | 10 500 |
| `fiche:student-pente` | 12 994 | 13 000 |
| `mw:m1id` | 3 pages | 3 pages |

`fiche:spearman` n'a plus que 3 caractères de marge : ne rien y ajouter.

## 7. Application

Les retouches ne dépendent pas l'une de l'autre. Réparties par issue (champ `issue`) : #664, R2 à R9 et J2, J3, J4, J6 ; #667, R13 et J9 ; #668, le reste. Aucune ne porte sur #665, #666 ni #672.
