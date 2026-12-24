# Audit léger des corrections postérieures à la revue finale de B2 (PR #680) : `a63a2db..7c9951b`

Rédigé par l'agent `audit` (IA), le 24/12/2026, en lecture seule.

**Tête relue** : `7c9951b67897055e408e7c3d6df9bffa9e832156`, locale et distante. Quatre commits : `275c5a8`, `7918217`, `dcef253`, `7c9951b`.

## Verdict : conforme

**Aucun constat bloquant, majeur ni mineur ; trois remarques.** Aucun résultat ne change, et la CI de la tête est verte. Le PDF peut suivre en dernier commit ; sa CI reste à lire.

## Suite de la revue finale

| Constat | État | Preuve |
|---|---|---|
| F-1, #672 | **résolu** | les six cases (m-7, m-31, m-50 à m-53) sont cochées, chacune avec le SHA attendu et la PR #680 |
| F-2, feuille de route | **résolu** | compléments datés aux l. 189 et 9359 ; report de m-23 en B4 consigné l. 5373, « en attente du mainteneur » |
| F-3, fiches sans jumelle | **résolu** (`7918217`) | champ retiré en copie : `--verifier` rend 1 pour chacune des sept fiches de base et pour `actuary-approfondi`, avec le nom de la fiche en cause |
| Question sur les articles 31, 210 et 211 | **traitée** | `.tex:2557-2558` ; fond revu par `regulatory` |
| R-4 d'`actuary`, source de m-2 | **résolu** (`275c5a8`) | `sortie_mesure_620.txt`, l. 181, 370, 558 et 737 : prédicat vrai dans 999 réplications sur 999 pour T0, T1, T2 et T3. Estimateur direct 1,21e-28 pour T0, nul pour les trois autres, comme le dit le commentaire |

## Remarques, sans suite exigée

1. **Le contrôle de F-3 porte sur la présence du champ, pas sur sa valeur.** `audit.md` à 200000 en copie : `--verifier` rend 0. C'est conforme à ce que disent le commit et le README ; `routage.md:28`, lui, fixe la valeur à 1000000.
2. **#672, l. 17**, dit encore que le commentaire de m-23 part avec B2. À corriger quand le mainteneur aura tranché ; y noter aussi que les commentaires de m-2 et de m-11 sont faits.
3. **Corps de la PR à compléter avant la sortie du brouillon** : cases de « Contrôles » non cochées, bilan du journal des agents à coller, et « Aucun attendu : le commit `moteur:` prévu », alors qu'il y a trois commits `moteur:`, tous de commentaires.

## Contrôles exécutés (extraction de la tête, hors du dépôt)

| Contrôle | Résultat |
|---|---|
| `parse(keep.source = FALSE)` contre `9fb02c8` | 354 fichiers R sur 354 identiques, dont `R/engine.R` (484 expressions) ; cas négatif : `FALSE` |
| `tests/reference/` | identique octet pour octet ; aucun fichier de `tests/` touché par ces commits |
| `concordance_doc_moteur.R --strict` | code 0, 0 écart |
| Compilation du `.tex`, puis `controle_doc_nd.R --bloquant` | code 0, 0 référence indéfinie ; 0 occurrence de la liste A, 0 fiche au-delà du plafond, 0 débordement en violation |
| `fiches_jumelles.sh` | `--verifier` à 0 sur la tête et sur les trois commits précédents ; régénération sans écart |
| Messages de commit | aucun mot-clé de fermeture ; préfixes, renvois « Refs #672 » et auteur conformes |
| Suivi documentaire | `I.md` : ajout seul, avec le texte retiré cité et les rapports sources ; `III-M.md` et `IV.md` restent exacts |
| Rapports versés | les trois rapports et leur entrée au README sont présents, verdicts fidèlement résumés |
| CI de `7c9951b` (run 51539950380) | verte : trois lots unitaires, reproductibilité et concordance, compilation LaTeX, témoin openxlsx, fiches d'agents |

**Limites.** Le fond du `.tex` n'est pas rejugé (`regulatory`, `actuary`). `test_reproductibilite.R` et les tests unitaires n'ont pas été rejoués ici : ils sont lus dans la CI de la tête. Les trois commits intermédiaires n'ont pas de run propre ; seul `7c9951b` a été contrôlé en entier.
