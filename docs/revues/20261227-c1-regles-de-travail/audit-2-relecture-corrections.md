*Rédigé par l'agent audit (IA), le 27/12/2026.*

# Relecture des corrections de C1

**Conclusion : conforme avec réserves.** m-1 à m-4 et les deux constats de `/code-review` sont traités. Il reste trois mineurs : une commande fausse, **que mon premier rapport avait proposée**, un cas de refus non couvert et une borne trop étroite. m-5 et m-6 sont à corriger avant C2-2 ; chacun tient en une phrase.

**Périmètre** : `git diff 43a3342..5fc63cb`, cinq commits, neuf fichiers.

## Constats précédents

| Constat | État | Preuve |
|---|---|---|
| m-1, `<tête W>` et « autre commit » | soldé sur ces deux points ; la sortie d'un conflit est à corriger (m-5) | rejoué : 901 entrée, branche recréée depuis la tête courante, 902 puis 903 entrent, contrôles à 0 |
| m-2 et `/code-review` (1), `docwriter` au gel | soldé (reste m-7) | l'exception est dans la fiche, `CLAUDE.md` (règle 9), `revue-de-version.md` et l'ADR 0010, avec la relecture par `regulatory` |
| m-3, rang du numéro | soldé | les deux renvois citent le 24/12 et le 27/12 |
| m-4, commentaire du workflow | soldé | « un lot (#512) ou une liste de fichiers (#561) » ; `batteriesManquantes` rejouée, résultats inchangés |
| `/code-review` (2), ligne changée par une issue suivante | soldé dans le cas courant ; le refus d'un tableau reste à couvrir (m-6) | rejoué : la ligne de 901 changée par 902 apparaît au point 4, avant toute entrée visée |

## Points 1 à 7

- **Numérotation** : juste. Le renvoi du point 6 au point 3, celui du point 7 au point 4 et celui de l'ADR 0011 aux points 4 et 7 sont exacts. « Points 1 à 6 plus haut » désigne toujours la régénération.
- **Enchaînement** : il se tient, sous réserve de m-5 et m-6. Le point 7 ne fait plus que confirmer.

## Constats mineurs

**m-5. Après un conflit, `git reset --merge` ne suffit pas : on ne peut plus changer de branche.**
- **Emplacement** : `SKILL.md`, « Visas groupés », point 6.
- **Cause** : la commande vient de ma proposition sur m-1, que je n'avais pas exécutée. `cherry-pick` sur un intervalle laisse un état en cours, que `reset --merge` n'efface pas.
- **Mesure** (clone jetable, intervalles d'un et de deux commits, mêmes résultats) :

| Commande | Arbre | `git switch -c` ensuite |
|---|---|---|
| `git reset --merge` | propre | **code 128**, « cannot switch branch while cherry-picking » |
| `git cherry-pick --abort` | propre, `HEAD` intact | code 0 |

- **Correction** : remplacer `git reset --merge` par `git cherry-pick --abort`.

**m-6. Après un tableau refusé, le rejeu du point 4 n'est pas redemandé.**
- **Emplacement** : même liste, point 5.
- **Scénario mesuré** :
  1. 901 est visée ; la séance montre sa ligne à 3 au moteur final, à cause de 902.
  2. 902 est refusée, puis corrigée. Le tableau propre de 901 est identique : son visa est gardé.
  3. Au moteur final, la ligne de 901 vaut désormais 4, valeur jamais montrée.
- **Effet** : l'écart n'apparaît qu'au point 7, une fois le code entré. C'est le défaut relevé par `/code-review`, dans ce seul cas.
- **Correction** : point 5, « Un tableau refusé fait refaire ceux qui le suivent, **puis reprendre le point 4 pour tout le groupe** ; un visa déjà donné n'est redemandé que si une de ses lignes change, **dans son propre tableau ou au moteur final** ; ».

**m-7. ADR 0010, exception (d) : « sans rien d'autre » interdit de mettre `\datedoc` à jour.**
- **Emplacement** : ADR 0010, annotation du 27/12/2026, point 3 ; même silence dans la fiche `docwriter`, l. 20.
- **Contradiction** : `\datedoc` prend la date du jour du PDF de fin de branche (`docwriter.md:67`). Or le gel précède ce PDF et peut tomber un autre jour que le passage de `docwriter`. L'exception exclut aussi, à la lettre, le relevé d'`IV.md`.
- **Mesure** : lecture croisée des trois textes.
- **Correction**
  - ADR : « […] retouche les entrées de `sec:biblio` qui s'y ancrent, **et `\datedoc` si le jour du PDF a changé, avec leur trace dans `docs/suivi-documentation/IV.md`**, sans rien d'autre ; ».
  - Fiche, l. 20 : après « (E11) », ajouter « et `\datedoc` si le jour du PDF a changé ».

## Autres contradictions

Aucune trouvée. Une remarque, sans correction demandée : l'exception (d) figure sous « Décisions (mainteneur…) », alors que le mainteneur a décidé le moment de la date, non l'exception ni la relecture par `regulatory`. Le texte dit bien qu'elle « découle » d'E11 ; il suffit de la signaler dans la PR.

## Contrôles exécutés

| Contrôle | Résultat |
|---|---|
| Fiches jumelles | conformes |
| Concordance `--strict` | 0 écart |
| `test_controle_doc_nd.R` | 338 sur 338 |
| `R/`, `app.R`, `tests/`, `DESCRIPTION`, `.tex`, `.github/` | aucun fichier changé depuis `4c5423d` |
| Mots-clés de fermeture dans les cinq messages | aucun |
| `CLAUDE.md` | 200 lignes, 29 061 caractères ou octets selon `wc -c` |
| CI de `5fc63cb` | « Mots-clés de fermeture » verte ; **job « CI » encore en cours** à la relecture |

**À mettre à jour** : l'index `README.md` du dossier dit les quatre mineurs « tous corrigés » ; y ajouter ce rapport et m-5 à m-7.

**Questions pour `actuary`** : aucune. **Hors périmètre** : aucun constat (ADR 0018 : aucun critère).

**Écritures** : aucune dans le dépôt ; `git status` est vide.
