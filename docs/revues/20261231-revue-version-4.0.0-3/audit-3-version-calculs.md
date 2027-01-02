*Rédigé par l'agent `audit` (IA), troisième revue de version 4.0.0, étape 7, lot MA- (moteur hors fichiers), 31/12/2026.*

# Audit de version, lot MA- : moteur hors lecture et écriture de fichiers

**Conclusion : conforme avec réserves.** Aucun constat de version (ni bloquant, ni majeur, ni décision à reconfirmer). Les 23 décisions attribuées sont confirmées. Trois mineurs, dont **un touche σ_USP** et **un touche une p-value** : appel direct seulement, déjà présents avant l'intervalle.

Tête auditée : `927a4400`, `R/engine.R` au md5 `24daec703d0d5fb699e14cceff8c266b` (celui du visa de #749). R 4.3.3, un processus à la fois.

## 1. Couverture

### Lu
- **En entier** : le brief, `docs/revue-de-version.md`, `docs/agents/revue-de-version.md`, `.claude/rules/moteur.md`.
- **En partie** : les rubriques 3 et 4 de l'état final de la revue précédente (cellules longues tronquées) ; `actuary-2-relecture-p-values-et-lois.md`, tronqué lui aussi.
- **Diff de `R/engine.R`**, `4c5423d2..HEAD`, hors lecture et écriture de fichiers, avec les fonctions touchées, leurs appelants et leurs appelés :
  - aplatissement, `engine_p_mc()`, `.engine_minp_rangs()`, `engine_p_famille()` ;
  - suites, Mann-Kendall, `usp_lr_delta()`, `usp_tests()` ;
  - `.engine_defauts_forme()`, `.engine_valeurs_simples()` et les validateurs ;
  - `run_engine()`, `.run_engine_mw()`, `MW_CATALOGUE_MC`, `mw_plots_data()`, `engine_empreinte()`.
- **Diff des tests** : `ex_aequo`, `plancher_mc`, `p_famille`, `lois_exactes`, `regimes_p_exactes`, `lr_delta`, `volumes_constants`, `verdict_sensible_mc`, `merz_wuthrich*`, `defauts_connus`, `origine_non_identifiable`, `outdec`, `inoperance`, `statistiques`, `perequation`, `constante_ponderee`, `textes_inconditionnels`, `outillage_mesure`. En entier : `series_ts`, `transmission_arguments`, `outils_classes_simulees.R`.
- **Scripts de tableau, en partie** : `tableau_p_values_et_lois.R` (l. 1-330, 505-640, 1225-1350), `tableau_series_ts.R` (l. 1-60, 430-660), diff de `tableau_perequation_entiere.R`. Le mécanisme « chaque motif a un cas négatif exécuté » y est présent.

### Non lu, non exécuté
- Non lu : le reste de ces trois scripts, le diff de plusieurs scripts de mesure Merz-Wüthrich au-delà de `fk_recalcul()`, et le `.tex` hors de deux passages.
- Non exécuté : batteries complètes, reproductibilité, concordance (passées par la session), scripts de tableau.
- Non vérifié : tout contrôle sous Windows.

### Exécuté
Scripts et sorties : `/tmp/claude-0/s/250433500012/scratchpad/aud7a/mesures-ma/`.

| Vérification | Résultat |
|---|---|
| Tests ciblés, lot 1 (13 fichiers) | 1 072 assertions, 0 échec, 1 échec attendu (#735) |
| Tests ciblés, lot 2 (14 fichiers) | 793 assertions, 0 échec |
| **26 mutants du moteur**, un par règle touchée (`mutants.py`) | **26 tués sur 26** |
| **Comparaison différentielle** au moteur de `4c5423d2`, B = 99 (`ma10`) : 180 jeux lognormaux, 90 triangles (72 calculés, 18 refusés par les deux) | `parametre_final`, ajustement, jackknife, IC et statistiques simulées `identical()` partout. Seules changent les lignes prévues par #712 à #715 ; aucun changement inexpliqué |
| Références avant / après, feuille par feuille (`ma1`) | 60 feuilles différentes, toutes des textes |
| Vrais paquets `bit64` 4.8.6, `zoo` 1.9.1, `xts` 0.14.3, `data.table::fread()` (`ma2`, `ma15`) | conforme aux décisions, voir D-83, D-84 et D-159 |
| 11 jeux d'options, locales C et POSIX, autre `RNGkind` (`ma6`) | objet et empreinte inchangés |
| Session neuve contre 14 calculs enchaînés, à l'endroit et à rebours (`ma14`) | `identical()` : les caches n'ont aucun effet |
| Égalités à 1e-12, 1e-9 et 1e-7 de l'observé, toutes statistiques, 24 calculs (`ma4`) | mêmes décomptes à 1e-12 et 1e-9 |
| 25 autres formes d'entrée et triangles (`ma12`) | aucune erreur R |

### Verdict par décision

| D-n | Verdict | Justification |
|---|---|---|
| D-2 | confirmée | L'hypothèse d'`actuary` (aucune égalité créée sur une statistique continue) est maintenant **mesurée**. `Alpha`, seule statistique d'échelle 1e-3, garde la p du comptage exact jusqu'à une dispersion divisée par 1e6 (`ma5`) |
| D-4 | confirmée | Garde retirée : le test échoue (mutant 2) |
| D-5 | confirmée | Écriture indépendante. Moteur remis au bit près : `fk_recalcul()` le signale (mutant 1) |
| D-9 | confirmée | Condition exacte pour n pair et impair (mutants 4 et 6). Sur 180 jeux, les 91 lignes de suites changées ont toutes cette cause |
| D-12 | confirmée | `boot$stats_obs$Runsr` n'est plus lu par aucune ligne ; mutant 3 tué |
| D-15 | confirmée | Champ `loi` relevé de T = 8 à 60 ; p exacte égale à `cor.test()` à T = 8, 9 et 13 (`ma7`) |
| D-18 | confirmée | Mutants 9, 10 et 11 tués. L'affichage lit `au_bord` par `isTRUE()` ou `is.na()` : `NA` n'y lève pas d'erreur |
| D-20 | confirmée | Lignes de diagnostic, sans p retenue ni verdict |
| D-22 | confirmée | `%g` (`R/engine.R:7178`). L'ancien format est signalé par un cas négatif à 12,5 et 9,5 % |
| D-68 | confirmée | 21 paires d'objets distincts : une seule au même texte, celle qui est déclarée (entier et double vides). Mutants 19 à 23 tués |
| D-72 | confirmée | 0,088 s à B = 999, cohérent avec 1 s à 9 999. Limite du texte sans marque reproduite. L'affichage sous `scipen` relève du lot interface |
| D-77 | confirmée | 12 + 12 + 10 + 12 + 12 + 1 + 1 = 60 champs, tous de type texte |
| D-79 | confirmée | Forme lue avant `rev()` et la troncature ; mutants 12 et 24 tués |
| D-83 | confirmée | Séries `zoo`, `zooreg` et `xts` réelles refusées. Triangle réel : mêmes valeurs, seuls les noms de lignes et de colonnes diffèrent |
| D-84 | confirmée | Objets `identical()` à ceux des doubles avec le vrai `bit64`, refus sans lui. La règle ne couvre pas `T` ni `delta_equiv` : MA-m1 et MA-m2 |
| D-94 | confirmée | Test #691 passé, avec son témoin négatif et la condition `cumuls_retires` à `FALSE` |
| D-103 | confirmée | « Ni affiché ni lu » vérifié : `profil_gamma` n'a aucun lecteur dans `R/`, `app.R` ni `tests/*.R` |
| D-159 | confirmée | Accord du moteur courant avec les vrais paquets refait ici ; celui de l'ancien moteur n'a pas été refait |
| D-175 | confirmée | `a` et `b` à `NA` ensemble ; l'ancien critère fait échouer 6 assertions |
| D-187 | confirmée | Voir ci-dessous |
| D-188 | confirmée | Décomptes à 1e-12 et 1e-9 égaux à l'observé sur les 24 calculs |
| D-191 | confirmée | Même définition qu'`engine_p_mc()` ; cas à 1e-9 en négatif |
| D-192 | confirmée | Recalcul indépendant `inv297()`, liste des références contrôlée complète |

**Réponse à la question d'`actuary-2` (D-187, égalités strictes sous Windows).** Les trois p figées résistent à la dérive simulée (`ma11`) :
- Smirnov, 0,58 : inchangée dans 300 tirages sur 300, avec une dérive relative de 2e-6. Le plus petit écart entre deux résidus voisins de groupes différents est de 1,0e-3.
- Corrélation, 0,05, et p globale, 0,155 : inchangées dans tous les tirages à 1e-14 et 1e-13. Cette branche n'a pas d'optimiseur.
- C'est une simulation de la dérive, pas une exécution sous Windows.

## 2. Constats de version

Aucun.

## 3. Défauts mineurs

**MA-m1 — touche σ_USP (E1). Profondeur `T` en `integer64`, `bit64` chargé : `T` est ignoré sans message.**
- **Emplacement** : `R/engine.R:13724` (`engine_valider_profondeur()`) et `13772` ; même indexation dans `usp_charger()`, l. 1964 (lue, non exécutée).
- **Preuve** (`ma3`, `ma9`) :

  | Jeu | `T = 6` | `T = bit64::as.integer64(6)` |
  |---|---|---|
  | `donnees_ln.csv` | 0,1178034897 (6 années) | 0,1114524114 (8 années) |
  | `donnees_ln_interieur.csv` | 0,0933944736, TOST INFO | 0,0871308679, TOST ALERTE |

- **Cause** : `(n - T + 1):n` lit les bits de l'entier et retient toute la série. Sans `bit64`, `T` est refusé.
- **Portée** : appel direct seulement ; l'application n'emploie pas `bit64`. Seul indice : `metadata$T` vaut 8. Présent à l'identique à `4c5423d2`. `B`, `seed`, `segment`, `alpha` et `sigma_standard` refusent déjà tout attribut.
- **Correction suggérée** : refuser une valeur `integer64`, ou la convertir par `.engine_valeurs_simples()`, avec un test. Un σ_USP deviendrait un refus ou changerait : visa.
- **Classement** : mineur parce que le cas est rare (par exemple un `COUNT(*)` rendu par une base de données). Au titre du plancher de CV-12, il revient au mainteneur.

**MA-m2 — touche une p-value (E3), un verdict possible près d'un seuil. Marge `delta_equiv` en `integer64`.**
- **Emplacement** : `R/engine.R:13607`.
- **Preuve** (`ma9`) : avec Delta = 9, p du TOST = 0,1323 au lieu de 0,1363. Aucun verdict changé sur les quatre marges essayées.
- **Portée et correction** : comme MA-m1. Un nom ou une classe `ts` sur la marge ne change aucune valeur (`ma13`).

**MA-m3 — aucun effet, aucun critère. Commentaire d'en-tête d'`engine_empreinte()`**, `R/engine.R:13246-13249` : il dit l'empreinte indépendante « de la locale ou de la marque d'encodage d'un texte ». C'est inexact pour un texte non ASCII sans marque (`ma7`) ; l'ADR 0009 le dit correctement.

## 4. À verser

- **Le dossier `mesures-ma/`** : `ma1` à `ma7`, `ma9` à `ma15` (pas de `ma8`, ce numéro est `mutants.py`), et les sorties. `ma1` n'a pas de fichier de sortie. Pièces principales : `mutants.py`, `ma3`, `ma9`, `ma10`, `ma11`.
- **Chemins à adapter pour les relancer** : les scripts citent `aud7a-mes/`, `aud7a-lib/` et `aud7a-mut/`, supprimés depuis. Il faut réinstaller `bit64`, `zoo` et `xts`, et extraire le moteur et les références de `4c5423d2`.
- **Écart au brief** : pendant les essais, ces trois dossiers et quelques fichiers étaient à côté de mon dossier de travail, dans le scratchpad. Tout est maintenant dans `aud7a/` ou supprimé. Aucune écriture dans `aud7` ni dans `/home/user/outil_usp`.

**Questions pour `actuary`** : aucune.
