# Relecture des corrections de la revue finale de C2 (PR #738) — audit

**SHA relu** : `475fe52b33a714511e418c3bfcfb4ff2b2da718e`, sur le diff `09e2e6ba..475fe52b` (cinq commits, dix fichiers).
**Relecteur** : `audit` (IA), 28/12/2026, en lecture seule ; essais faits dans une copie hors du dépôt. Le dossier `docs/revues/20261228-c2-preuves-et-etiquette/`, non commité, est hors de cette relecture.

## Conclusion

**Conforme avec réserves.** Sept des huit constats sont soldés. m-5 l'est dans le code, mais son report à #678 reste à faire. Un seul constat nouveau, mineur : une date fausse dans l'ADR 0021. Aucun résultat ne change : le diff ne touche ni `R/` ni les scripts des tableaux, et leurs md5 sont inchangés (`R/engine.R` : `1cf8d7af89edaeca9d6810890488e8f4`).

## Verdict par constat

| N° | Verdict | Mesure |
|---|---|---|
| m-1, contrôle des fichiers sensibles | **soldé** | L'étape extraite de `ci.yml` et exécutée rend 0 sur le dépôt. Elle rend 1 pour `clé.pem`, `.Renviron`, `sous/.httr-oauth` et cinq autres noms sensibles, et 0 pour `mon.Renviron.md` et `environnement.env`. README et `.gitignore` concordent. |
| m-2, commande « tel quel » | **soldé** | `git rev-parse --verify` rend deux SHA différents pour les deux versions du tableau de #670. Il échoue (code 128) sur un nom mal écrit et sur un fichier absent du commit. Le cas de l'artefact de la CI est couvert par `cmp`. |
| m-3, visas groupés | **soldé** | Voir ci-dessous. |
| m-4, ADR 0025 | **soldé** | « Créé en cours de C2 (`130adebf`) » : conforme à l'historique. |
| m-5, saut du test de repli | **soldé dans le code, report à faire** | Le message nomme les trois scripts et le juge l'admet toujours. Rien n'est encore écrit dans #678 : ni son corps ni son dernier commentaire (27/12) ne demandent l'essai sous Git Bash. |
| m-6, `git replace` | **soldé** | Protection retirée : 74 échecs sur 174, le premier étant le nouveau cas « git replace ». Les autres suivent, l'étiquette ayant alors été posée. Le test vérifie d'abord que le piège fonctionne. |
| m-7, commentaire du hook | **soldé** | Deux appels de `Rscript` comptés, comme écrit. |
| m-8, message de saut `plotly` | **soldé** | Les quatre éléments nommés (#500 deux fois, #582, #526) sont bien ceux que teste le bloc. |

**m-3 et les visas groupés.** La phrase ajoutée est compatible avec les points 4 à 7 :
- point 4 : les valeurs montrées en séance au moteur final sont celles que le script fixe ;
- point 5 : chaque visa reste propre à son tableau, qui entre tel quel ;
- point 6 : fixer ces valeurs après le visa est une retouche du script, déjà admise par « Portée » ;
- point 7 : la relance finale concorde donc, et le script imprime la phrase du visa.

Entre l'entrée de la première issue et celle de la dernière, un script relancé peut encore annoncer « aucun visa », le moteur n'étant pas le moteur final. C'est normal : à ce stade, le contrôle prévu est le `diff` des lignes de résultat. Aucune correction n'est demandée.

## Tests relancés à `475fe52b`

Sous `LC_ALL=C.UTF-8`, R 4.3.3, Linux.

| Fichier | Résultat |
|---|---|
| `test_garde_etiquettes.R` | code 0 ; 174 sur 174 |
| `test_juger_batterie_windows.R` | code 0 ; 210 sur 210 |
| `test_rapport_html.R` | code 0 ; 333 sur 333, aucun saut |

**CI de `475fe52b`** : en cours au moment du rapport. « Fiches d'agents », qui porte le contrôle de m-1, et « mots-cles-fermeture » sont verts. Les lots unitaires, la reproductibilité, le témoin `openxlsx` et la compilation LaTeX n'étaient pas finis. Leur succès est à vérifier avant de pousser le handoff.

## Constat nouveau

**n-1 (mineur ; ADR 0018 : aucun critère) — `docs/adr/0021-etiquettes-de-jalon-posees-par-workflow.md:306`.**
- Le texte dit « 174 assertions sur 174 […] *vérifié* sous Linux le 27/12/2026 ». Le fichier de test en comptait 171 ce jour-là ; les trois autres viennent de `f5a7a4c4`, du 28/12.
- *Correction* : « le 28/12/2026 ».

**Limites du contrôle de CI, sans correction demandée** : une extension en majuscules (`CLÉ.PEM`), un nom contenant un guillemet (`gu"il.pem`) et `.Renviron.site` passent. Les motifs de `.gitignore` ne couvrent pas non plus `CLÉ.PEM` ni `.Renviron.site`.

## Reste à faire avant la sortie du brouillon

1. Corriger la date de n-1. Je n'ai pas besoin de revoir un changement limité à cette date.
2. Porter à #678 : au gel, lancer `Rscript tests/unitaires/test_garde_etiquettes.R` depuis Git Bash sur le poste Windows.
3. Vérifier que la CI de la tête est verte, puis écrire le handoff.

**Questions pour `actuary` ou `regulatory`** : aucune.
