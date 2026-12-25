*Rapport de l'agent audit (IA), 25/12/2026, versé tel quel par la session principale.*

# Audit léger, #661 (effet de l'ordre des volumes) : **CONFORME**

Aucun constat bloquant ni majeur, trois mineurs. **L'exécution officielle peut être lancée**, après le commit `tests:`. Aucune écriture dans le dépôt ; mes essais sont dans `/tmp/claude-0/s/504854293778/scratchpad/a661o/`.

## Vérifications exécutées

| Point | Mesure | Résultat |
|---|---|---|
| Calcul contre une réécriture indépendante | `ind.c` et `ind.R` : statistiques recalculées série par série, Clopper-Pearson par `qbeta`, quantiles de type 7 à la main, bornes DW par une intégrale d'Imhof réécrite. Porte sur **tous** les jeux à π̂ constant et les 40 320 ordres, pas un échantillon | T3, T4, T5 et T6 : 20 lignes sur 20 identiques chacun (hors colonne D.2). TSV : 20 cellules sur 20 identiques |
| Bornes DW | 0,98166448 ; 3,01833552 ; 0,82467654 ; 3,17532346 | celles de T1. Aucune valeur de DW à moins de 1,3e-10 d'une borne, et les comptes coïncident |
| Partage pair / impair | relu et recalculé : choix sur les rangs pairs, k et n de T6 sur les impairs | aucune fuite |
| Conformité à la partie A | entrées, lignes couvertes, inégalité stricte, quantités 1 à 5, texte de tête, gardes, contrôles (0) à (5) | conforme |
| `--ecrire`, clone temporaire commité | arbre sale : refus, code 1. Arbre propre : code 0 en 83 s, deux fichiers écrits, md5 du TSV cité en T0 exact. Relance avec cible présente non suivie, puis suivie : refus, code 1 | conforme |
| Répétabilité | sortie écrite contre `complet.log` | seules diffèrent les lignes Commit, Durée et Comptes de T0 |
| `test_calibration_regime_ordre_volumes.R` | sept mutations | six vues, une non vue (m-2) |
| `test_garde_ecrasement.R` | rejoué dans le clone | 225 sur 225 |
| `test_unitaires.R` complet | arrêté par ma limite de 590 s pendant `test_copies_fk.R` | aucun échec jusque-là, **suite non vue par moi**. Les journaux de `coder` donnent `test_copies_fk`, `test_outillage_mesure` et `test_calibration_regime_p_exactes` sans échec, et la concordance à 0 écart |

`test_reproductibilite.R` n'a pas été lancé : `R/` n'est pas touché.

**Contrôles bloquants : chacun a échoué sur un cas négatif au niveau du script**
- **(0)** md5 faux du script ou du brut (journaux de `coder`) ; ligne du relevé supprimée (mon essai : « cité NA », code 1).
- **(1), (2), (4)** : journaux de `coder` dans `c661o/neg/`. La somme (2) porte sur des entiers, sans tolérance.
- **(3)** `coder` n'avait que le cas unitaire. J'ai falsifié le brut et accordé le relevé : δ̂ décalé de 2e-6 sur un jeu, régime inversé sur un autre. Résultat : 6 écarts, code 1.
- **(5)** Aucun jeu à π̂ constant parmi les 200 premiers de P4 : message (5) émis, code 1, en même temps que (3).

**`tests/conservatisme_interieur_t8.R`**
- Le diff est limité aux commentaires : les 169 expressions lues par `parse()` sont identiques à celles de HEAD.
- L'en-tête ajouté est exact :
  - l'arrêt par défaut est rejoué (« colonnes … p_mc:<stat> absentes ») ;
  - le tableau cite bien 139031d, et `a139031d.log` y rend le code 0 (J1, R = 5) ;
  - sur le moteur courant avec un brut courant, `c.log` montre (i1) et (i2) en échec sur la seule réplication 5, intérieure, code 1 ;
  - la cause (#240) est confirmée : pour AD, p de 0,0856 sur 969 réplications effectives dans le moteur, contre 0,083 sur 999 dans le rejeu.

## Votre question : un ordre au hasard par plan au contrôle (3)

**Acceptable.** Le protocole écrit « un ordre tiré au hasard (graine 43000000 + rang) », et le rang est celui du plan : un ordre par plan en est la lecture littérale. L'en-tête et T7 le disent, et T7 cite l'ordre. Mon recalcul sur tous les ordres couvre par ailleurs les décisions matricielles bien au-delà de (4). Il ne réajuste pas δ̂ : pour l'invariance de δ̂, on s'appuie sur (3) et sur les 1 600 réajustements d'`actuary`.

## Constats mineurs (aucune reprise nécessaire)

- **m-1, `tests/calibration_regime_ordre_volumes_t8.R`, `gardes_ecrire()`.** Si la cible est déjà suivie par git, le refus conseille `--remplacer`, option que ce script n'a pas. Le message vient de `garde_ecrasement()`. Le refus lui-même est correct (code 1).
- **m-2, même fichier, bloc `t6`.** Remplacer `k_lecture` / `n_lecture` par `k` / `n` laisse le test unitaire à 31 sur 31, et aucun contrôle bloquant ne porte sur l'assemblage de T6. Le code actuel est juste (recalcul : 20 sur 20). Correction possible : extraire l'assemblage dans une fonction testée.
- **m-3, même fichier, phrase d'introduction de T6.** Elle n'évoque que l'ex æquo entre un ordre et son inverse. Pour les suites, **128 ordres** partagent le maximum sur la moitié de choix, dans chacun des quatre plans ; pour Mann-Kendall et Durbin-Watson, 2. Le taux n'est pas en cause : d'après la région R dans {2 ; 8}, ces 128 ordres se déduisent par symétrie et ont le même taux. Mais la suite de volumes affichée pour les suites n'est qu'un représentant.

Les trois sont dans le périmètre de la branche. Hors périmètre : aucun constat.

## Questions pour `actuary`

1. **Suites (m-3)** : ne pas décrire dans le `.tex` « l'ordre le plus défavorable » des suites comme unique.
2. **Information du mainteneur**, selon la règle « Après l'exécution » de la partie A :
   - Durbin-Watson et les suites ne sortent dans aucune cellule de T6 « distorsion matérielle » ni « écart non tranché » : ce premier cas n'est pas déclenché. Le maximum est P4, Durbin-Watson à 0,10 : 0,1349 [0,1204 ; 0,1504], classé « écart mineur ».
   - Mann-Kendall à 0,10 va de 0,0978 à 0,1061 dans l'ordre défavorable, proche des 0,10 annoncés. P1, non lu auparavant, est le plus haut. `actuary` dira si cela reste « l'ampleur annoncée ».

Aucun `detail` ni `reference` du registre des tests n'est touché.

**Conclusion : conforme.** L'exécution officielle devrait redonner les chiffres de `complet.log`, avec un TSV de md5 `ab18ae491544cc9722d86f6bc0093740` sur cette plateforme.
