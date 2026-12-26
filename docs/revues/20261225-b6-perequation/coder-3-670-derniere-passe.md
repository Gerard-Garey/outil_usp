# #670, dernière passe : les quatre points et C1 bis sont faits, `R/engine.R` et les résultats ne changent pas

La branche `claude/regeneration-670` est toujours à `e5a917c`, sans commit de ma part. `R/engine.R` garde le md5 `347040206e6223601922434a0de99f38`.

**Aucune ligne de résultat ne change** : le `diff` avec le tableau visé (`2d41b4a`) est vide sur les 97 lignes des parties 1, 2 et 3, contrôles et références compris.

## 1. Ce qui a changé

| Fichier | Diff | Contenu |
|---|---|---|
| `/home/user/outil_usp/app.R` | 18 lignes | résumé du bandeau replié (S-6, option b) |
| `/home/user/outil_usp/tests/unitaires/test_application_partie_2.R` | 33 lignes | deux assertions de plus, une complétée (processus Shiny : 154 → 156) |
| `/home/user/outil_usp/tests/tableau_perequation_entiere.R` | 142 lignes | phrase du visa, « Point d'attention », C1 bis |
| `/home/user/outil_usp/docs/tableaux/20261225-issue670-perequation-entiere.md` | 29 lignes | régénéré, `CONTROLES OK` |

**Bandeau (S-6)**
- À plusieurs avertissements : « 3 avertissements de validation du calcul, dont la déclaration de péréquation ».
- **Écart à votre texte** : avec un seul avertissement, « dont » serait faux. J'écris « 1 avertissement de validation du calcul : la déclaration de péréquation ».
- La présence de l'avertissement est jugée en le redemandant à `engine_valider_declarations()` et en comparant tel quel : l'application ne lit pas son texte et ne connaît pas le segment.
- Cas testés :
  - avec mention : `"entierement"` en XIV-1, et un avertissement seul ;
  - sans mention : non soumise, `"entierement"` en XIV-2, avertissement retiré de la liste.

**Tableau**
- La phrase du visa cite le 25/12/2026 et le commit `2d41b4a`.
- « Point d'attention » dit que le résumé replié signale la déclaration et que le texte entier se lit une fois le bandeau déplié.

## 2. C1 bis

- `juger_liees()` reçoit maintenant les deux vraies tables de tests et les deux vrais intervalles, et fait elle-même toutes les comparaisons.
- **Autre jugement concerné** : `juger_change()` recevait les quatre refus antérieurs déjà lus. Il reçoit désormais les quatre résultats et les juge. Je n'en ai pas trouvé d'autre.
- Les cas négatifs altèrent une seule vraie valeur : p-value retenue et p-value Monte-Carlo (+1e-9), verdict, nom de ligne, statistique (+1e-9), colonne ajoutée.
- Bilan : 63 cas négatifs sur 63, 46 motifs sur 46.

**Les quatre comparaisons neutralisées une à une**

| Comparaison neutralisée | Résultat | Premier cas qui le révèle |
|---|---|---|
| Noms de lignes | `CONTROLES ECHEC` | nom d'une ligne changé |
| Verdicts | `CONTROLES ECHEC` | verdict d'une ligne changé |
| p-values | `CONTROLES ECHEC` | p-value retenue décalée de 1e-9 |
| Colonnes changées | `CONTROLES ECHEC` | nom d'une ligne changé |

- **Méthode** : ces essais rejouent le vrai code du script (jugements, cas négatifs, verdict final) à partir d'un passage complet. Sur 56 neutralisations, 54 donnent `CONTROLES ECHEC` et 2 un arrêt par erreur R ; sans neutralisation, `CONTROLES OK`.
- **Script complet** : je ne l'ai relancé que pour les p-values ; il sort en `CONTROLES ECHEC`, code 1.
- Sorties : `/tmp/claude-0/s/598891991756/scratchpad/w670/neut.txt` et `/tmp/claude-0/s/598891991756/scratchpad/w670/k_neut.md`.

## 3. Tests (`LC_ALL=C.UTF-8`, tous en code 0)

| Fichier ou commande | État final | Lot `moteur:` seul |
|---|---|---|
| `test_application.R` | 188 / 188 | 188 / 188 |
| `test_application_partie_2.R` | 157 / 157 | **147 / 147** |
| `test_perequation.R` | 52 / 52 | 52 / 52 |
| `test_rapport_html.R` | 330 / 330 | 330 / 330 |
| `test_concordance_doc_moteur.R` | 155 / 155 | 155 / 155 |
| `test_controle_doc_nd.R` | 338 / 338 | non lancé |
| `test_controles_entree.R` | 535 / 535 | non lancé |
| `test_merz_wuthrich_trapeze.R` | 166 / 166 | non lancé |
| `test_outdec.R` | 102 / 102 | non lancé |
| `test_copies_fk.R` | 27 / 27 | non lancé |
| Concordance `--strict` | 0 écart | 0 écart |
| `test_reproductibilite.R` | 7 cas conformes, 0 feuille différente | non lancé |

- **C1 bis est arrivé pendant ces passages.** Il ne touche que le script du tableau. J'ai donc relancé après lui le tableau, la concordance, `test_copies_fk.R`, `test_concordance_doc_moteur.R`, `test_perequation.R` et `test_application_partie_2.R`. Les autres résultats datent d'avant cette retouche du script, avec le même `app.R` et le même moteur.
- Le tableau avait déjà été régénéré une fois avant votre message ; la version présente est celle d'après C1 bis.
- La batterie complète n'a pas été rejouée : la CI s'en charge.

## 4. Les deux lots pour `claude/perequation`

Cette branche a toujours l'`app.R`, le `R/` et les tests d'avant #670.

- **`moteur:`** : `R/engine.R`, `test_perequation.R`, le script, son tableau, et la version intermédiaire du test d'application. Celle-ci n'avait pas à changer. Elle est à `/tmp/claude-0/s/598891991756/scratchpad/w670/test_application_partie_2.moteur.R` et **passe avec l'ancien `app.R`** (147 / 147).
- **`app:`** : `app.R`, `R/display_helpers.R`, version finale de `test_application_partie_2.R`.

## 5. md5

| Fichier | md5 |
|---|---|
| `R/engine.R` | `347040206e6223601922434a0de99f38` |
| `app.R` | `39b8e1aa12c8d63b8f186eb0595f491c` |
| `R/display_helpers.R` | `91a952c21e13a38b2e7ea94a6041ca8d` |
| `tests/tableau_perequation_entiere.R` | `b573f4da71fffa2daa7dfd433d1ee342` |
| `tests/unitaires/test_perequation.R` | `ea275861c5e0882c8af54a77aab2cfb6` |
| `tests/unitaires/test_application_partie_2.R` (final) | `45b07c4fb5a5a6c398b9f00feb3c268a` |
| `test_application_partie_2.moteur.R` (intermédiaire) | `a142e6e10638eff84d5ab49156aed899` |
| `docs/tableaux/20261225-issue670-perequation-entiere.md` | `fffff905ee09de40aa1acec004211aa8` |

## 6. À suivre

- **ADR 0024** : S-6 et le point 6 décrivent encore un bandeau dont le résumé ne donne que le nombre. À aligner par `architect`.
- **`.tex`** : si la description du bandeau de l'application y figure, ajouter la mention du résumé (`docwriter`, fin de branche).
- **Rendu au navigateur** du nouveau résumé : non vérifié, il revient à `app-review`.
