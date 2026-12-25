*Rapport de l'agent audit (IA), 25/12/2026, versé tel quel par la session principale.*

# Relecture bornée de la reprise de #661 (w661, sur 16da61d)

**Conclusion : conforme. Rien ne s'oppose à l'exécution officielle, une fois les trois fichiers commités.** Aucun constat nouveau. Je n'ai rien écrit dans w661 ; mes essais sont dans `/tmp/claude-0/s/504854293778/scratchpad/a661/`. `reprise.diff` part bien de la version du script que j'avais auditée.

## Conformité à l'avis d'`actuary`
- **E1 à E4** : les quatre blocs de l'avis sont dans le script au caractère près (recherche exacte, une occurrence chacun). Les anciennes phrases sont retirées, dont « valide comme borne » et « plus une ligne du moteur ».
- **`rp_classer()` et `rp_suites()`** : même texte que l'avis, recherche exacte.
- **T3** : le côté est affiché pour les deux classes, en gras pour la seule distorsion matérielle.
- **T7** : trois puces, « au plus %s attendue(s) », et ligne « Suite » conformes à l'avis.
- **Codes retour**, exécutés sur un clone avec `--ecrire` et R = 300 :

| Cas | Code | Fichiers |
|---|---|---|
| Écarts non tranchés conservateurs, et un libéral sur un diagnostic | 0 | écrits |
| Écart non tranché libéral injecté sur Durbin-Watson (ligne à verdict) | 2 | écrits, « Suite : ARRÊT » |

L'arrêt sur « écart à examiner » et sur n = 0 est couvert par le test unitaire, pour un test comme pour un diagnostic.

## Mineurs du premier tour : levés
- **m1** : le test unitaire contrôle les plans et la simulation. La mutation `9/(2π)`, qui passait avant, échoue maintenant (37 ok sur 38).
- **m2** : une p `NA` des deux côtés est refusée, avec son cas négatif.
- **m3** : les listes conservatrice et libérale sur diagnostic apparaissent ensemble, et la phrase « Suite » renvoie aux deux.
- **m4** : le tableau est imprimé avant les gardes finales. Je l'ai vérifié sur `c661/tardif.log` et `tardif.code`, produits par `coder` : tableau complet, puis refus, code 1. Je n'ai pas rejoué ce cas.

## Valeurs calculées : inchangées
- À R = 300, le `--brut` est identique à l'octet avant et après la reprise (`cmp`).
- Le `-comptes.tsv` a le même md5 (663330cb46312d61f3ba7343a0358542), et c'est celui que cite T0.
- Le `.md` écrit est identique à la sortie console, aux lignes « Ecrit » près.

## Batteries
- `test_calibration_regime_p_exactes.R` : 38 ok sur 38, exécuté par moi.
- `test_garde_ecrasement.R` : 216 ok sur 216 d'après le journal de `coder` (`garde2.log`), non relancé ; sa liste de scripts n'a pas changé.

## Pour l'exécution
- Commiter d'abord : `--ecrire` refuse un script non suivi.
- Placer `--brut` hors du dépôt, dans un dossier existant et sous un nom neuf.
- Ne pas toucher l'arbre pendant le calcul.
- Lire T2 avant toute citation : une seule p non finie ou un seul réajustement en échec se porte à `actuary` (règle E1), et le script ne l'arrête pas de lui-même.
- Un code 1 ou 2 se porte à `actuary`, sans changer la graine ni R.

Aucune question nouvelle pour `actuary`.
