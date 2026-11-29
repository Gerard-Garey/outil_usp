# Synthèse des revues du créneau A5 (29/11/2026)

*Rédigée par la session principale (IA). Branche `claude/creneau-a5`, PR #638, ouverte le 29/11/2026 depuis `main` `46d4972` (81e point d'étape). Périmètre : #637, #634, #377, #388, #501.*

## Pièces versées

| Pièce | Agent | Objet | Verdict |
|---|---|---|---|
| `../20261129-a5-pl-634/regulatory-lecture-634.md` | `regulatory` (`high`) | PL : lecture de l'art. 149 et du règlement d'exécution (UE) 2015/2013 ; lectures (a′) et (b) ; correction C-1 bis de la revue de S11 | sans verdict (lecture) |
| `../20261129-a5-pl-634/actuary-avis-634.md` | `actuary-approfondi` | PL : avis sur la lecture | (a″) recommandée |
| `../20261129-a5-pl-634/regulatory-controle-634.md` | `regulatory` | contrôle de conformité de l'implémentation (ADR 0022), puis de la correction R-1 | conforme (réserve R-1 levée) |
| `revue-finale-a5.md` | `audit` (`high`), `app-review` (`opus`), `/code-review` (`high`) | revue finale complète (règle 10) et relevés de PA-3 | conforme avec réserves (mineurs corrigés ou écartés) |
| `mesures/pa3/` | `app-review` | scripts et relevés de la mesure au navigateur de #637 | refus motivé, import conservé |

Les visas de l'étape 5 (`actuary-approfondi` sur le diff du `.tex` : accordé avec réserves ; `regulatory` : conforme, puis conforme sans réserve après la reprise `7282879`) ont été traités par un renvoi unique à `docwriter` (`7282879`, `0663650`) ; leurs constats sont repris dans les messages de ces commits.

## Décisions du mainteneur (29/11/2026)

- Q-81-1 à Q-81-11 (81e point) : toutes conformes à la recommandation (Q-81-3 en (b)).
- #634 : lecture (a″) ; déclaration exigée en XIV-1 ; gravité inchangée ; commentaire de correction posté sur #634 ; forme de l'ADR 0022 confirmée (P-1 à P-6).
- PA-2 : Mack (1997) en [V], levée des mentions datées et de Q-40-5 ; autres sources en cas (3), mention datée gardée ; figure 14 de Mack laissée à `docwriter`.
- Session sœur « Accès complet » (P3) archivée sur accord.

## Résultats

Aucun σ_USP, aucune p-value ni aucun verdict changé pour une entrée admise : sept cas de référence à écart 0 ; 40 cas comparés à l'ancien moteur identiques hors champ ajouté ; références patchées sans valeur numérique (champ `metadata$activite_perequation`). Changent : le refus d'une entrée XIV-1 non déclarée ou déclarée soumise (#634), le refus motivé d'un clic dans la fenêtre de liaison de la grille (#637).

## Constats mineurs écartés (ADR 0018)

Liste au § 4 de `revue-finale-a5.md`.
