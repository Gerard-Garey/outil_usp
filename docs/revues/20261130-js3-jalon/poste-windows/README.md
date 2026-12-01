# Jalon JS3 : batterie sous Windows (étape 3a, 30/11/2026)

> Étape 3a de la fiche « Jalon JS3 » (§ 3 de `docs/feuille-de-route.md`), décisions E-30/11 (Q-82), Q-82-4 (a). Exécution par la session principale (IA), en session locale de Claude Code sur le poste du mainteneur, à sa demande du 30/11, selon le handoff du 30/11 déposé sur la PR #639. Versement sur la branche de travail `claude/jalon-js3`. Modèle : `../../20261126-jalon-3.1.1/poste-windows/README.md`.

## Arbre mesuré

- `git rev-parse HEAD` : `fc023a370359d93015730515c0d94b5045fb62ce`, **SHA de la batterie** (`repo:`, `Version: 4.0.0`), en tête détachée, dans un arbre de travail Git séparé (`git worktree`) créé pour la batterie.
- `git status --porcelain`, avant et après : vide. Les sorties ont été écrites hors de l'arbre, puis copiées ici.
- md5 calculés par `tools::md5sum()`, égaux aux valeurs attendues (celles du relevé en session cloud, `../session-cloud/`) :
  - `R/engine.R` : `393cfe9d2ff8b4c1f355baf681a83740` ;
  - `R/charger_moteur.R` : `5ed6226c768d5ad781ea03a7306ccc11`.

## Plateforme

| Élément | Valeur |
|---|---|
| Système | Windows 11 Famille x64, 10.0.26300 |
| R | `R version 4.3.3 (2024-02-29 ucrt)` |
| Locale | `French_France.utf8` (`LC_NUMERIC=C`), laissée telle quelle |
| Paquets R | `openxlsx` 4.2.9, `zip` 2.3.0 (ceux de JS1, JS2 et 3.1.1) |

## Exécution

Sous PowerShell, avec `C:\Program Files\R\R-4.3.3\bin\Rscript.exe`, en séquence. Heures UTC et codes : `codes_de_sortie.txt`. Sorties brutes : `sortie_*.txt`. Les sorties d'erreur des quatre commandes sont vides (non versées).

| Commande | Début | Fin | Code |
|---|---|---|---|
| `Rscript tests/comparer_references.R --deux-parts` (sept cas) | 19:26:22 | 19:28:47 | 1 |
| `Rscript tests/test_reproductibilite.R` | 19:28:47 | 19:32:52 | 1 |
| `Rscript tests/unitaires/test_perequation.R` (information, Q-82-4 (a)) | 19:32:52 | 19:34:00 | 0 |
| `Rscript tests/unitaires/test_bartels.R` (information, Q-82-4 (a)) | 19:34:00 | 19:36:41 | 0 |

## Résultats

| Cas | Feuilles | Part numérique (≠ au bit) | Écart maximal | Au-delà de 1e-6 | Part non numérique / structure | σ_USP |
|---|---|---|---|---|---|---|
| premium | 58 061 | 1 584 | 3,454e-08 | 0 | 0 / 0 | 0,1114524114 |
| reserve1 | 58 060 | 1 586 | 3,454e-08 | 0 | 0 / 0 | 0,1073524114 |
| reserve2 | 18 747 | 8 | 4,545e-16 | 0 | 0 / 0 | 0,0497764613 |
| premium_ii6 | 58 061 | 1 584 | 3,454e-08 | 0 | 0 / 0 | 0,1483524114 |
| premium_net | 58 061 | 1 586 | 3,454e-08 | 0 | 0 / 0 | 0,1032524114 |
| premium_interieur | 66 150 | 3 378 | 1,814e-06 | **2** | 0 / 0 | 0,0871308679 |
| reserve2_trapeze | 18 574 | 8 | 5,831e-16 | 0 | 0 / 0 | 0,0475797067 |

- Les nombres de feuilles sont ceux du relevé Linux au même SHA (`../session-cloud/`) ; les sept σ_USP sont ceux des références.
- Par rapport à 3.1.1 : mêmes décomptes de la part numérique et mêmes écarts maximaux dans six cas. Pour `premium_interieur`, la part numérique passe de 2 658 à 3 378 feuilles, à cause des feuilles ajoutées depuis (S10, A5). L'écart maximal et les deux feuilles au-delà du seuil sont inchangés.
- **Feuilles de S10 et d'A5, mesurées au poste pour la première fois** :
  - aucune feuille de la ligne de Bartels ni des p de famille ne figure dans la part numérique ;
  - `metadata$activite_perequation` ne figure pas dans la part non numérique, qui est vide dans les sept cas ;
  - enveloppes de #386 : une seule feuille figure, sous le seuil, `plots_data$enveloppes_regime$qq$bandes$sim_haut[7]` à 2,554e-09 (relatif) ; les quatre autres feuilles d'enveloppe de la sortie, `plots_data$spread_enveloppe$bandes$bas[1]` (une par cas de prime, 8,2e-16), viennent de #306 (`22c5cee`), non de #386 *(décompte corrigé le 01/12/2026 après la revue finale ; le relevé écrivait « seules 5 feuilles », en comptant ces quatre feuilles avec celle de #386)*.
  
  L'hypothèse du 82e point est donc vérifiée sur ces sept cas.

Feuilles au-delà du seuil (`premium_interieur`, `stats_boot` : 999 réplications × 32 statistiques, contre 31 à 3.1.1) :

| Chemin | Réplication, statistique | Référence | Poste | Écart (relatif) |
|---|---|---|---|---|
| `bootstrap$stats_boot[13470]` | 483, `BP` | 0,0158362387 | 0,01583626742 | 1,814e-06 |
| `bootstrap$stats_boot[14469]` | 483, `BP79` | 0,002375132188 | 0,002375136413 | 1,779e-06 |

La statistique ajoutée par S10 vient après la colonne 15. Les indices linéaires sont donc inchangés : la réplication (483) et les colonnes (14 `BP`, 15 `BP79`) ont été relues par `arrayInd()` dans `tests/reference/premium_interieur.rds`.

## Critère de l'ADR 0006 (annotation du 14/11, note du 25/11), par cas

| Point | premium | reserve1 | reserve2 | premium_ii6 | premium_net | premium_interieur | reserve2_trapeze |
|---|---|---|---|---|---|---|---|
| 1. Structure et non numérique vides | tenu | tenu | tenu | tenu | tenu | tenu | tenu |
| 2. `parametre_final`, σ_USP | tenu | tenu | tenu | tenu | tenu | tenu | tenu |
| 3. p-values, `B_effectif`, `p_mc_regime` | tenu | tenu | tenu | tenu | tenu | tenu | tenu |
| 4. Volet `identical()` | tenu | tenu | tenu | tenu | tenu | tenu | tenu |
| 5. Feuilles au-delà du seuil expliquées | sans objet | sans objet | sans objet | sans objet | sans objet | tenu | sans objet |

1. **Part non numérique et structure** : 0 feuille et 0 nœud dans les sept cas.
2. **`parametre_final`** : aucune feuille listée, même au seuil 0 (0 occurrence dans la sortie). Les sept σ_USP sont ceux des références.
3. **P-values** : aucune feuille `p_exacte`, `p_asymptotique`, `p_mc`, `p_retenue`, `p_min`, `p_min_mc`, `B_effectif` ni `p_mc_regime` au-delà du seuil. Au seuil 0, seules trois p non simulées figurent, toutes au plus à 4,016e-15 : `tests[[2]]$p_asymptotique` et `tests[[2]]$p_retenue` (4,016e-15), `tests[[1]]$p_asymptotique` (2,464e-15). Aucune p Monte-Carlo n'est listée.
4. **`identical()`** : le message « deux appels a graine identique different » n'apparaît dans aucune sortie (0 occurrence).
5. **Feuilles au-delà du seuil** : ce sont les deux feuilles de la réplication bootstrap 483 de `premium_interieur` déjà relevées à KR, JS1, JS2 et 3.1.1, aux mêmes valeurs au dernier chiffre. Les marges de KR s'appliquent. Pour la réplication 483, la référence et le poste restent tous deux nettement sous la statistique observée : `stats_obs` vaut 0,07499552 pour `BP` et 0,05506918 pour `BP79`, alors que la dérive absolue est de 2,9e-08 et de 4,2e-09. Aucun décompte Monte-Carlo n'est touché.

Les deux premiers scripts rendent le code 1 à cause des seules feuilles du point 5 : « BASCULE REFUSEE » pour `premium_interieur`, « NON CONFORME » dans `test_reproductibilite.R`. Ce n'est pas un échec du critère.

**Verdict : accepté sur les sept cas.** Pas de point d'arrêt PF-1 :
- aucune autre feuille au-delà du seuil, feuilles de S10 et d'A5 comprises ;
- aucune différence de structure ni de part non numérique ;
- aucun écart sur σ_USP, sur une p-value ou sur un verdict ;
- volet `identical()` tenu.

## Information (Q-82-4 (a))

- **`test_perequation.R`** (chemin d'A5, qu'aucun des sept cas n'exerce) : 22 assertions, 22 ok, 0 échec, 0 échec attendu, 0 succès inattendu. C'est le même total que sous Linux (`../session-cloud/`).
- **`test_bartels.R`** : 29 assertions, 29 ok, 0 échec, 0 échec attendu, 0 succès inattendu. C'est le même total que sous Linux.

Ce ne sont pas des conditions d'acceptation.

## Points facultatifs (Q-82-8 (a))

- **Droit `workflow` des identifiants git locaux** (utile à PF-4) : `gh auth status` indique un jeton OAuth (`gho_…`, gestionnaire `keyring`) de portées `gist`, `read:org` et `repo`, **sans `workflow`**. Git passe par le gestionnaire `manager` (Git Credential Manager), dont le jeton n'a pas été inspecté. Une session locale ne peut donc pas pousser sous `.github/workflows/` avec le jeton de `gh`. Pour celui de Git Credential Manager : non déterminé. Rien n'a été poussé sous `.github/`.
- **Rappels du 78e point** (R1, R46 v3, barre de progression, légende « degenere », contrôles manuels de KR) : non faits, faute de demande du mainteneur pendant la séance.
- **Étape 3b au poste** : non faite, faute de demande du mainteneur ; `\dateconsultation` reste au 25/11 (décision du mainteneur, `../README.md`).

## Tri ADR 0018

- **Problèmes gardés** : aucun. Pas de PF-1.
- **Écartés** : aucun.

Refs #463.
