# S10 — Test de Bartels et enveloppes conditionnelles : synthèse des décisions et des avis

Branche `claude/bartels-et-enveloppes` (PR brouillon #632), ouverte le 28/11/2026 sur `main` `2d146e6`, avancée sans commit de fusion sur `5de8379` (PR #631). Plan : fiche « Branche S10 », § 3 de `docs/feuille-de-route.md` ; décisions du 79e point (Q-79-1 à Q-79-9) : § 5.

## Étape 0 — Ouverture (28/11)

- 79e point d'étape par `architect-approfondi` (hors branche), consigné par `architect` : `5cb5f35`, `4d6dcda`.
- Préalable de Q-79-5 : correctif rapide `claude:` (fiche `audit`, rubrique « contrôles qui ne peuvent pas échouer » ; critère du plan d'`architect`), PR #631 fusionnée en `5de8379`.

## Étape 1 — Commentaires du moteur (28/11)

- `coder-approfondi` (`high`) : commentaires seuls de `dw_puissance_ar1()` (mesure versionnée de #421, limite exacte ρ → −1, valeurs de #170 historiques) et renvoi de `usp_permutation_pente()` vers `test_controles_entree_partie_2.R` (#561). Commit `3eeea8e`.
- Contrôles : parse sans source identique à HEAD ; reproductibilité 7 cas, écart 0 ; concordance `--strict` 0 écart ; 4 425 assertions unitaires vertes.
- `audit` léger : **conforme**. Un mineur facultatif (renvoi à l'argument de convergence presque sûre) ; deux questions à `actuary` (statut « exact » de la limite ; lecture en (5 ; 0,05)) : **conformes**, avec deux reformulations facultatives non appliquées (« argument élémentaire de convergence dominée, sans référence » ; non-monotonie en (5 ; 0,05)).
- Surface documentaire pour `docwriter` (étape 8) : `doc_tests_usp.tex` l. 5112 et 5170 renvoient encore à `test_controles_entree.R` (vérifications passées dans la partie 2, #561).

## Étape 2 — Spécification (28/11)

- `actuary-approfondi` (modèle de la fiche) : `actuary-specification-etape-2.md`. #48 spécifié (complément, z seule, bilatéral, p exacte à π̂ constant et T ≤ 9 sans ex æquo, p Monte-Carlo sinon, p_min = 4/T!) ; #386 à retenir ; questions Q-S10-1 à Q-S10-6 pour PM-1. Statut `partiel` : Bartels (1982) non lu sur pièce (hôte bloqué), puissance dans le moteur non mesurée.
- `actuary-approfondi` en **Fable** (Q-79-3, accord exprès du mainteneur ; 1re consultation Fable de S10) : `actuary-fable-q79-3.md`. Recommandation (a) : pas de Bartels sur les résidus de Mack (loi exacte non transposable, redondance avec Durbin-Watson mesurée par oracle). Statut `partiel` (même source non lue).
- Scripts et sorties des mesures (hors dépôt pendant les consultations, versés pour traçabilité ; aucun chiffre n'entre au `.tex` sans passer par `tests/`, règle de #164) : `mesures/etape-2/`, `mesures/q79-3/` (graines 79300001 à 79854000 ; `mesure_q79_3.rds` de l'essai réduit non versé).
- Compteur Fable de S10 : 1 consultation faite sur 3 (2 accordées).

## Point d'arrêt PM-1

À trancher par le mainteneur : Q-S10-1 à Q-S10-6 et le périmètre Merz-Wüthrich (Q-79-3).
