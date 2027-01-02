# Revue finale complète, `48e7114e..d422abbb` : **conforme**

Aucun constat bloquant ni majeur. Six mineurs, dont aucun ne touche σ_USP, un verdict ou la conformité. Je laisse de côté le fond du `.tex`, relu par `actuary` et `regulatory`.

## Base contrôlée
- **Clone** : `/tmp/claude-0/s/250433500012/scratchpad/clone-audit`, à `d422abbb`.
- **md5** :
  - `R/engine.R` `3a07c6041b1b2d42bb4a5df9c7d5c098`
  - `R/display_helpers.R` `adba1724b409b68037fb8b51d631774a`
  - `R/charger_moteur.R` `5ed6226c768d5ad781ea03a7306ccc11`
  - `app.R` `1ac975a33364d9043f58f3a8b2d4d50d`
- La branche a avancé à `a0659b04` pendant la revue. `R/`, `app.R`, `tests/`, `.claude/` et `CLAUDE.md` n'y ont pas changé. Je n'ai pas relu ces huit commits `docs:`.

## Constats (tous mineurs, critère ADR 0018 : aucun)

**m-1. Décompte périmé dans un commentaire.**
- *Emplacement* : `tests/unitaires/test_garde_ecrasement.R:18-19`, « chacun des six scripts `tests/tableau_*.R` ».
- *Mesure* : `SCRIPTS_SORTIE` (l. 665-666) en compte sept depuis `2a4fceb9`. C'est une interaction entre #772, qui écrit « six », et #771, qui ajoute le septième. Le contrôle est juste, seul le commentaire est faux.
- *Correction* : « chacun des scripts de `SCRIPTS_SORTIE` ».

**m-2. Attendu modifié que rien n'exécute.**
- *Emplacement* : `tests/unitaires/test_controles_entree_partie_2.R:361-363`, branche `"marge"` de `ligne_tost_coherente153()`.
- *Mesure* : avec l'ancien moteur, dont le texte est différent, le fichier rend encore 117 sur 117. La branche n'est donc jamais atteinte.
- *Portée* : sans conséquence. Le texte exact est tenu par `test_series_ts.R`, qui échoue bien sur l'ancien moteur.
- *Correction* : facultative. Un renvoi en commentaire, ou retirer la branche.

**m-3. Rapports versés qui citent des SHA absents de la branche.**
- *Emplacement* : `architect-4-consignation-etape-9.md` (7 SHA, dont `ff10a488` et `8d7de055`) et `docwriter-1-passage-etape-9.md` (11 SHA, dont `0a2a83c1`).
- *Mesure* : `git merge-base --is-ancestor` échoue pour chacun. Ce sont des commits de clones, repris ensuite sous d'autres SHA.
- *Portée* : ADR, feuille de route, README et `CONTEXT.md` n'en citent aucun.
- *Correction* : une ligne dans `mesures/README.md` (« SHA des rapports : commits de travail, repris sous d'autres SHA »), sans toucher aux rapports.

**m-4. Fiche `.claude/agents/regulatory.md:29-30`.**
- R-4 et R-5 de `regulatory-5` (art. 117 et 148, § 2, b) ; paragraphe 1 des sections B, C et D) ne sont ni corrigés ni notés écartés.
- *Mesure* : aucun commit sur `.claude/` depuis `d422abbb`.
- *Correction* : trancher avant la sortie du brouillon, par un commit `claude:` ou une ligne dans la PR.

**m-5. PR #748, rubrique « Escalades », en retard sur la branche.**
- Elle dit encore la puce de la fiche `regulatory` « à relire par une autre consultation », alors que `regulatory-5` l'a relue.
- Elle ne mentionne ni le passage de `docwriter`, ni la consignation d'`architect`, ni les validations, ni la reprise, ni la revue finale.
- *Correction* : compléter avant la sortie du brouillon, avec le bilan du journal et les cases à cocher.

**m-6. Issue #771, hors dépôt.**
- Le titre et les critères omettent `theta_equiv` (mesure : `gh api`). #678 l'a bien.
- *Correction* : un commentaire sur l'issue.

**C-1 d'`app-review-4`** : lu dans `app.R:1646-1667`, le mécanisme est exact. Un import refusé remplace le statut, donc efface l'information de #770. Le moteur n'est pas en cause. Je soutiens de présenter le point au mainteneur, parce que #764 rend ce refus plus fréquent.

## 1. Code et tests

**Interactions entre issues**, sur 19 classeurs forgés et 10 tableaux en appel direct :

| Cas | Résultat |
|---|---|
| Colonne « annee » en formules non calculées, masquée ou non | refus de #764, avant toute information de #770 |
| La même, formules calculées | lue, information de #770 |
| La même, résultats `""` | colonne vide, aucune information |
| Colonne `t` vide, à côté d'« annee » remplie | refus (colonne t incomplète), pas de repli silencieux |
| Formule non calculée en en-tête, en ligne masquée, ou seule sur la première feuille | refus |
| Première feuille masquée à formule | motif de la feuille masquée, antérieur |
| Formule non calculée sur une feuille non lue | sans effet |
| Ligne de total sans `t` | 9 lignes, information émise |
| Formule matricielle verticale | 7 années lues sans message : la limite écrite au README, à `CONTEXT.md` et à l'ADR 0020 est exacte |

**#771**
- `T` et `delta_equiv` fautifs ensemble donnent les deux motifs.
- `theta_equiv` est ignoré si `delta_equiv` est fourni.
- `B`, `seed`, `alpha`, `sigma_standard` et `segment` en `integer64` sont refusés : le commentaire du moteur est exact.
- En réserve n° 2, `T` reste refusé comme argument sans effet.

**Résultats inchangés** : ancien et nouveau moteur `identical()` hors durée et date, en primes (T = 8 ; 5 ; 6) et en réserve n° 2, avec B = 99.

| T | σ_USP |
|---|---|
| 8 | 0,1114524114 |
| 5 | 0,1196520418 |
| 6 | 0,1178034897 |
| réserve n° 2 | 0,04977646129 |

**Tests touchés** (un processus R à la fois), tous verts :

| Fichier | Assertions |
|---|---|
| `test_controles_entree` | 584 |
| `test_controles_entree_partie_2` | 117 |
| `test_series_ts` | 95 |
| `test_garde_ecrasement` | 341 |
| `test_fraicheur_preuves` | 8 |
| `test_rapport_html` | 408 |
| `test_application` | 199 |
| `test_application_partie_2` | 272 |

Dans `test_controles_entree`, le journal porte 10 mentions de saut, dont je n'ai pas isolé la cause.

**Les nouveaux tests échouent sans la correction** (moteur et affichage de `48e7114e`) :
- `test_controles_entree` : 9 échecs (#764, #770)
- `test_series_ts` : 6 échecs (#771)
- `test_rapport_html` : 2 échecs (#769)

**Autres contrôles**
- **Concordance stricte** : 0 écart.
- **Architecture** : `app.R` ne gagne que des textes et `display_helpers.R` que du style. Aucune source d'aléa nouvelle.
- **CI** : verte aux têtes de code poussées (`a63f0529`, `7c8b3159`, `f17988ad`, `2a4fceb9`, `4e7f43aa`) et à `4db1a9a6`. `0c9fe846` et `c87b1431` n'ont pas eu leur propre passage ; ils sont couverts par `c2f58225` et `588a9a28`. Celle de `d422abbb` a été annulée par le push suivant ; celle de `a0659b04` est verte.
- **Relevé de #702** : il cite les bons md5 à chacun des quatre commits qui touchent le moteur ou l'affichage.

## 2. README, CONTEXT.md, ADR, feuille de route
- **Chiffres** : ceux de l'ADR 0020 concordent avec le tableau de #764, et ceux des ADR 0023 et 0024 avec les pièces.
- **Décomptes** : 24 constats, 9 défauts, 14 + 8 = 22 corrections. Exacts.
- **ADR 0023, point 4**, rejoué sur `v4.0.0` avec la classe simulée :
  - une marge en `integer64` rend 0,1114524114 ;
  - `T` = 6 est ignoré avec `bit64`, refusé sans lui.
- **SHA** : tous ceux que citent ces fichiers sont dans la branche.
- **Encore ouvert** : le rang du numéro pour #771, inscrit à #678, au mainteneur au gel.

## 3. Règles, fiches, skills
- Aucune contradiction trouvée. Plus aucune fiche ne dit « une reprise plafonnée », et l'exception des visas groupés est cohérente avec ce qui a été fait.
- `fiches_jumelles.sh --verifier` rend 0.
- Filtre de la CI : je n'ai trouvé aucun test qui lise un fichier réel hors du motif.

## 4. Traces des trois visas : exactes

| Issue | Commit d'entrée | md5 du moteur | md5 du tableau |
|---|---|---|---|
| #749 | `1a0344ba` | `24daec703d0d5fb699e14cceff8c266b` | `df63f0d1205f518998a4d2942f3a1b87` |
| #764 | `f17988ad` | `cbd59529e7d67799b9bcbafb09c8a317` | `113d89e763a2b4d4cdf3f03cf49c92a5` |
| #771 | `2a4fceb9` | `3a07c6041b1b2d42bb4a5df9c7d5c098` | `ae6fc35b500c6ebeb122439bec72246d` |

- Chaque tableau n'a qu'un commit. PR et feuille de route concordent.
- Pour #764 et #771, `git diff` entre commit visé et commit d'entrée est vide sur `R`, `app.R`, `tests` et `docs/tableaux`.
- Aucun mot-clé de fermeture dans les messages. Auteur `Claude <noreply@anthropic.com>` partout.

## 5. Pièces versées
- Aucun secret ni donnée personnelle : la seule adresse trouvée est `noreply@anthropic.com`. Des chemins de session y figurent, annoncés dans `mesures/README.md`.
- Aucune copie de fonction `fk_*` et rien qui casse une batterie (CI verte).

## Questions pour `actuary`
Aucune nouvelle. Le seul `detail` modifié (TOST, motif « marge ») n'ajoute que « ou de classe integer64 » et ne porte pas d'affirmation de fond. Aucun champ `reference` modifié.

## Limites
- Batteries complètes et `test_reproductibilite.R` non lancés, selon ta consigne. Je m'appuie sur la CI et sur la comparaison `identical()` ci-dessus.
- `bit64` est simulé par la classe du dépôt.
- **Écart à signaler** : j'ai lancé un `git fetch` dans `/home/user/outil_usp`. Il ne met à jour que les références distantes ; aucun fichier ni commit touché.
- Scripts et journaux : `/tmp/claude-0/s/250433500012/scratchpad/audit-fin/` (`s1.R`, `s2.R`, `s3.R`, `f.py`, `lot.sh`, `lot.out`, `*.log`), à verser si tu cites ce rapport.
