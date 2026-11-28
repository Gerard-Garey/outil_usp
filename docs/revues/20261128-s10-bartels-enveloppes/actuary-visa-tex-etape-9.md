# Visa d'actuary sur le diff LaTeX de fin de branche (étape 9 de S10, règle 9)

*Rédigé par l'agent actuary (IA).* Date : 28/11/2026. Branche `claude/bartels-et-enveloppes`, HEAD `a99d9ba`. Ce dernier commit ne touche que `tests/reference/` : le `.tex` relu est celui de `90c9626`. Je n'ai écrit aucun fichier du dépôt et rien publié sur GitHub. Avis versé intégralement par la session.

## Verdict global : **validé avec corrections mineures**

- **Aucun constat bloquant ni majeur.**
- J'ai recalculé sur le moteur de HEAD tous les chiffres que le diff attribue au moteur. Ceux qui viennent de la mesure de Q-S10-5 (a), je les ai recoupés avec ses tableaux. Tous concordent.
- Les phrases sur la puissance reprennent à la lettre les formulations admissibles 1 à 11. Aucune formulation à éviter n'apparaît.
- Quatre corrections de rédaction sont à faire (constats 1 à 4) ; les autres constats sont recommandés ou facultatifs.

## 0. Ce que j'ai lu et exécuté

- **Pièces lues**
  - Le diff du `.tex` contre `origin/main`, 995 lignes.
  - `actuary-lecture-mesure-q-s10-5.md` (§ 3), `actuary-specification-etape-2.md` (§ 2) et `architect-fable-forme-386.md` (§ 2.4).
  - L'entrée « Enveloppe conditionnelle au régime de δ̂ » de `CONTEXT.md` et les plafonds de `CONVENTIONS.md`.
  - Dans `docs/tableaux/20261128-issue48-familles-ln.md` : l'en-tête T0, les tableaux F3 et F6 de J1 et de J2.
  - Dans `R/engine.R` : `.bartels_loi()`, `stat_bartels()`, la ligne de Bartels d'`usp_tests()` (l. 7685-7705), `MENTION_BARTELS_HORS_ENUMERATION`, `engine_enveloppe_spread()` et `engine_enveloppes_regime()`.
- **Exécuté** (R, `LC_ALL=C.UTF-8`, scripts dans le scratchpad, non versés)
  - `run_engine()` sur `premium` et `premium_interieur`, avec les appels de `tests/outils_tests.R`.
  - `plots_data$enveloppes_regime` est identique (écart 0) à `tests/reference/premium_interieur.rds` de `a99d9ba`.
  - `.bartels_loi(8)` : 147 atomes, N de 7 à 161, deux ordres à chaque extrémité.
  - Tailles exactes : 0,09613 et 0,04702. p_min = 4/T! de T = 5 à 9.
  - Jeu de contrôle : RVN = 1,5, p exacte 0,4703, p_mc 0,490. p globale 0,136 sur `premium`, 0,653 sur `premium_interieur`.
  - Table auditable : 54 lignes, dont 6 p exactes (5 exactes et 1 par permutation) et 13 p de Monte-Carlo.
  - `qbeta(0,975 ; 7 ; 294)` = 0,04302.
  - `tests/unitaires/test_bartels.R` : 27/27.

## 1. Constats

### Corrections demandées

**1. Mineur, à corriger. Rubrique 6 de la fiche Bartels (l. 13363-13366) ; point 2 du brief.**

- *Texte actuel* : « sous les plans mesurés, aucune puissance propre n'est établie face à Durbin--Watson, et les suites rejettent plus souvent sous une rupture~; son apport tient au niveau, exact sans hypothèse de forme, et à l'opérance au seuil $0{,}05$, où les suites sont inopérantes à $\hat\pi_t$ constant. »
- *Premier problème* : « aucune puissance propre n'est établie » peut se lire « aucune puissance établie ». Or la rubrique 7 établit une puissance distinguée du niveau dans les six cellules. Ma lecture (§ 2.3) visait un gain sur Durbin--Watson.
- *Second problème* : « exact » n'est pas borné au régime. À π̂_t variable, la p retenue est de Monte-Carlo.
- La suite de la phrase est conforme (constat robuste sous rupture, § 2.4 ; apports du § 6).
- *Correction proposée* : « sous les plans mesurés, aucun gain de puissance sur Durbin--Watson n'est établi (Durbin--Watson rejette plus souvent dans deux cellules sur six, sans distinction dans les quatre autres), et les suites rejettent plus souvent sous une rupture~; son apport tient au niveau, exact à $\hat\pi_t$ constant sans hypothèse sur la loi des $\varepsilon_t$, et à l'opérance au seuil $0{,}05$, où les suites sont inopérantes à $\hat\pi_t$ constant. »
- La fiche mesure environ 8 200 caractères de source, sous le plafond de 10 500.

**2. Mineur, à corriger. Fiche `fiche:spread-location` (l. 15718-15720) ; point 4 du brief.**

- *Valeurs vérifiées*, identiques à la référence de la CI : courbe lissée observée en x = 300 : 0,4319 ; bande ponctuelle conditionnelle : borne basse 0,5905 ; bande simultanée conditionnelle : borne basse 0,2908 ; bande ponctuelle inconditionnelle : borne basse 0,3074 ; bande simultanée inconditionnelle : borne basse 0,1314.
- *Lecture vérifiée* : seul le point x = 300 sort de la bande ponctuelle conditionnelle. Aucun point ne sort des trois autres bandes.
- *Problème* : « contre $0{,}307$ pour la bande inconditionnelle » ne dit pas qu'il s'agit de la borne basse de la bande **ponctuelle** inconditionnelle. Cette borne est **sous** la courbe : la bande la contient.
- *Texte actuel* : « ($x = 300$~: $0{,}432$, sous la borne basse $0{,}591$, contre $0{,}307$ pour la bande inconditionnelle) »
- *Correction proposée* : « ($x = 300$~: $0{,}432$, sous la borne basse $0{,}591$ de la bande ponctuelle conditionnelle, au-dessus de celle de la bande ponctuelle inconditionnelle, $0{,}307$) »
- La fiche est proche de son plafond (environ 9 500 caractères mesurés par `wc`) : le contrôle de plafond fait foi.

**3. Mineur, à corriger. Paragraphe de tête « Enveloppes conditionnelles » (l. 15332-15333) ; point 3 du brief.**

- *Raison* : conforme au § 2 de ma spécification. La contrainte de Kuhn et Tucker est active à l'intérieur ; même procédure, même événement, même loi de référence que les p de la page ; aucun théorème à T = 8.
- *Régime rare* : conforme. Avec `B_MIN_USAGE` = 99, la plage de 20 à 49 tirages retenus n'existe que plafond atteint, donc avec `MOTIF_MC_REGIME_RARE`. La phrase « elle n'atteste pas l'existence d'une p-value » couvre le constat mineur écarté.
- *Mesures* (k*, 95/999 contre 90/999, 1,24 contre 1,34, 91/999 contre 96/999) : vérifiées.
- *Problème* : la forme logique de « Ce qui n'est pas établi ». Que le régime ne soit pas ancillaire est un fait ; c'est la raison pour laquelle le conditionnement n'est pas fondé.
- *Texte actuel* : « \emph{Ce qui n'est pas établi}~: le régime n'est pas ancillaire, aucun résultat ne fonde ce conditionnement à $T = 8$, et le niveau… »
- *Correction proposée* : « \emph{Ce qui n'est pas établi}~: le régime n'étant pas ancillaire, aucun principe ne fonde à lui seul ce conditionnement, aucun résultat ne le fonde à $T = 8$, et le niveau… »

**4. Mineur, à corriger. Renvoi « en tête de la section~\ref{sec:graphiques} » (l. 15498 et 15716-15717).**

- *Problème* : le paragraphe de règle commune est en tête de la sous-section « Fiches détaillées » (l. 15313-15315). Celle-ci suit le texte d'ouverture de `sec:graphiques` (l. 15163) et la sous-section « Couverture exhaustive ». Le renvoi pointe donc au mauvais endroit.
- *Correction proposée* (deux occurrences) : remplacer « en tête de la section~\ref{sec:graphiques} » par « en tête des fiches détaillées de la section~\ref{sec:graphiques} ».

### Recommandés, non exigés pour le visa

**5. Mineur, recommandé. `sec:verif`, « Recalcul indépendant des statistiques » (l. 20057) ; point 7 du brief.**

- *Problème* : la phrase d'ouverture affirme « Chaque statistique a été confrontée à un recalcul direct ou à une identité connue ». Bartels n'y figure pas, alors que le recalcul existe : `test_bartels.R`, assertions C1 et C2, 27/27 exécutées par moi. C'est une lacune de traçabilité, non une affirmation fausse.
- *Ajout proposé*, après « … calculant $r$ par \code{stats::cor()} (…) » : « ~; loi exacte du numérateur $N$ du test de Bartels (\code{.bartels\_loi()}, programmation dynamique) confrontée à l'énumération brute des $T!$ ordres de $T = 5$ à $8$, et p-value exacte au comptage brut des $8!$ ordres (\code{tests/unitaires/}\allowbreak\code{test\_bartels.R}) ».

**6. Mineur, recommandé. Formulation 12 non reprise ; point 7 du brief.**

- *Problème* : la rubrique 7 garde la formulation 3, « sur J1… égale à la p exacte… 467 sur 467 », sans son contrepoint J2. Le lecteur peut en tirer « le moteur égale la référence idéalisée ».
- *Ajout proposé*, en fin de rubrique 7 : « Sur J2, la p retenue de Bartels rejette moins souvent que la p exacte calculée sur les innovations dans quatre cellules sur six (celle de Durbin--Watson dans les six), prix du réajustement, du régime et de $B$ fini, non séparés. »
- Omettre C3 est acceptable : ce n'est ni une puissance ni une borne.

### Facultatifs

**7. « Énumération » contre programmation dynamique (l. 13315, 13332, tableaux 1 et 2, « Statut des valeurs »).** L'index (l. 1310-1314) dit « par programmation dynamique ». Le code dit « ni engine_permutations(T) ni matrice T! x T formees ». Ce n'est pas faux : c'est un dénombrement exhaustif et exact, et la chaîne `loi` du moteur dit elle-même « enumeration des T! ordres ». *Harmonisation possible* : « calculée par dénombrement exact des $T!$ ordres (programmation dynamique, sans les former) ».

**8. Note (ii) du tableau `tab:pmin` (l. 9462).** « deux ordres seulement (les deux ordres monotones) donnant le minimum de $N$ » est vrai. À T = 8, les deux ordres de N maximal (N = 161, effectif 2) atteignent aussi 4/8! : la rubrique 7 dit « notamment », à juste titre. *Ajout possible* : « ; à $T = 8$, les deux ordres de $N$ maximal l'atteignent aussi ».

**9. l. 19811, « (tableau F1 de ce fichier) ».** Les deux fichiers ont un tableau F1 : la phrase est ambiguë. *Correction possible* : « leur sont égaux (tableau F6 de la mesure courante contre tableau F1 du fichier précédent) ».

**10. l. 19769, « n'est pas mesuré à cette précision ».** La phrase est exacte, mais le niveau avec Bartels existe sur 300 réplications. *Ajout possible* : « ; il l'est sur 300 réplications par jeu (tableau F6, à $0{,}10$~: E. $0{,}103$~/ $0{,}093$, ligne globale $0{,}113$~/ $0{,}080$) ».

**11. l. 15348, « (constat sur un jeu, non un résultat) ».** *Correction possible* : « (constat sur un jeu, sans portée générale) ».

## 2. Réponses aux sept points soumis

1. **Phrases de puissance.** Fiche Bartels : formulations 1 à 6 à la lettre, 7 en rubrique 4. Tête de la lecture conjointe (l. 19797-19811) : formulations 8 à 11. Fiche de la p globale : 0,127 à 0,397. Tous les chiffres concordent avec F3 et F6. Les deux maxima de discordance (E. : 24, J2 R 0,10 ; ligne globale : 6, J2 A 0,10) donnent 0,043, que j'ai recalculé. Aucune formulation à éviter : ni « plus puissant », ni « équivalent », ni « redondant », ni niveau « exact » pour E. ou la ligne globale, ni « sur-dimensionnée », ni attribution à Bartels (1982).
2. **Rubrique 6** : conforme sur le fond ; correction de rédaction au constat 1.
3. **Paragraphe de tête** : conforme ; constats 3, 4 et 11.
4. **Constat de `fiche:spread-location`** : valeurs justes et lecture juste ; ambiguïté corrigée au constat 2.
5. **Phrase 10.** Acceptable telle quelle dans le `.tex`. La borne est une fonction déterministe et élémentaire (borne haute de Clopper-Pearson) de comptes publiés. Le texte nomme ses entrées (n01 et n10 de F6) et sa portée (par cellule, non simultanée). Je l'ai recalculée : 0,04302. L'ajouter au tableau par `tests/` avant la remise renforcerait la traçabilité, sans être nécessaire à mon avis. Je n'ai pas retrouvé le texte de la « règle de #164 » dans `CONVENTIONS.md` ni dans `CONTEXT.md`. Si elle exige que tout nombre sorte d'un script versionné, la session tranche.
6. **Vocabulaire.** Aucune correction exigée. `CONTEXT.md` proscrit « bande conditionnelle » *seule*, c'est-à-dire sans dire au régime de quoi. Ici, chaque emploi suit, dans le même paragraphe ou la même phrase, la définition « enveloppes conditionnelles au régime intérieur de $\hat\delta$ » ou « contours conditionnels au régime intérieur ». Facultatif : « les bandes conditionnelles au régime sont superposées » (l. 15336).
7. **Écarts jugés facultatifs par docwriter.** Formulation 12 : recommandée (constat 6). C3 : son omission est acceptable. `sec:verif` : recommandé (constat 5).

## Retour

- **Statut** : `complet`.
- **Résultat** : **validé avec corrections mineures**. Constats 1 à 4 à corriger : rédaction seule, sans effet sur un chiffre, un verdict ou σ_USP. Constats 5 et 6 recommandés ; 7 à 11 facultatifs.
- **Preuves**
  - *Vérifiées par exécution* : bornes des enveloppes et courbe observée en x = 300, identiques à la référence de la CI ; k*, taux et largeurs des quatre enveloppes ; loi de N à T = 8, tailles exactes, p_min de T = 5 à 9 ; ligne de Bartels et p globale sur les deux cas ; nombre de p exactes ; borne 0,04302 ; `test_bartels.R` : 27/27.
  - *Vérifiées par lecture* : chiffres de F3 et F6 ; graines du tableau de traçabilité ; place de `MENTION_BARTELS_HORS_ENUMERATION`, après la mention de régime ; libellé `.LIB_COND_TITRE` ; coordonnées de Bartels (1982), JASA 77(377), p. 40-46, DOI 10.1080/01621459.1982.10477764, et définition de RVN, recoupées sur des sources secondaires (documentation R de `randtests::bartels.rank.test` et de `lawstat::bartels.test`, MathWorld « Bartels Rank Test » ; article non lu). Le `.tex` n'attribue à Bartels que la définition, ce que le titre et ces sources soutiennent. Aucun résultat ne lui est attribué.
  - *Non vérifiés* : plafond en pages des fiches modifiées (pas de compilation) ; « taille lissée » 0,0932 et 0,0447, reprise du script `tests/calibration_mc_t8.R`, non recalculée ; taux de Bartels à 0,05 sur J2 (borne 0,107), lus dans ma lecture précédente, non relus ligne à ligne.
- **Informations manquantes** : le texte de la « règle de #164 » (point 5).
- **Décisions non résolues** : la session décide si la borne 0,043 entre au tableau par `tests/` avant la remise.
- **Critères déclenchés** (§ 4) : aucun. Pas de changement de résultat, pas de désaccord avec `audit`, avec un autre expert ou avec un ADR.
- **Constats hors périmètre** (ADR 0018)
  - (a) La branche locale `main` est en retard sur `origin/main` (`1abac22` contre `5de8379`). La commande du brief, `git diff main...HEAD`, montre donc aussi les diffs de S9 déjà fusionnés, dont `CONVENTIONS.md`. J'ai fait la validation sur `origin/main...HEAD`. Critère : **aucun**. Recommandation : `git fetch` avant les revues finales.
  - (b) `CONTEXT.md`, entrée « Enveloppe conditionnelle au régime de δ̂ » : « loi de référence … des p-values Monte-Carlo de la page (V3h) », alors que la variante du moteur est `"V3b"`. Je n'ai pas vérifié si V3h désigne ici la même loi. Critère : **aucun**, faute de preuve d'une affirmation fausse sur le code.
- **Prochaine action recommandée** : `docwriter` applique les constats 1 à 4, et 5 et 6 s'il le juge bon, par un commit `docs:`. La session vérifie ce diff (compilation, plafond, `concordance_doc_moteur.R --strict`). Je viserai alors le diff de correction seul.
