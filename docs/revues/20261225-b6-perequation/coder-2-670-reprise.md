# #670, reprise : les douze points sont faits, aucun σ_USP ne change, rien commité

La branche `claude/regeneration-670` est toujours à `3b3d445`. Les batteries ont tourné sur l'état final, et le contrôle des md5 des six fichiers de code et de tests (`md5sum -c`) à la fin des passages est conforme : aucune retouche depuis.

**Aucun résultat ne change** : les 92 lignes des parties 1, 2 et des totaux de la partie 3 du tableau sont identiques à celles de `3b3d445` (`diff` vide). Les quatre lignes suivantes (refus, déclarations, références, feuilles) aussi.

## 1. Ce qui a changé

**`R/engine.R`**

| Point | Fait |
|---|---|
| 1 | Ligne de l'annexe : « remplace par l'ecart type de l'acte d'execution », σ saisi ou non |
| 2 | Message `TRUE` : « ; lecture retenue par l'outil » ajouté dans la parenthèse |
| 3 | Message `"en_partie"` : nouveau début, et fin avec l'art. 110 de la directive |
| 4 | `.nature_erreurs()` : phrase ajoutée. Le texte n'apparaît que dans un refus. Il ne casse rien : 136 objets sur 136 identiques, 7 références conformes |
| 5 | Commentaires de la table (seconde phrase, art. 110 ; veille du 25/12/2026) |
| 6 | Valeurs de l'avertissement écrites par `sprintf("%.10g")`. Testé sous `digits` = 1 et 15, `scipen` = −10 et `OutDec` = « , » |

**Application**
- **Point 7** : aide de la nature des données complétée.
- **Point 8** : « de l'annexe » retiré des deux bandeaux du σ saisi, avec une assertion sur les deux.
- **Point 9** : aide en trois paragraphes, une définition par ligne, textes lus du moteur.
- **Hors demande directe** : les deux commentaires qui disaient cette phrase « inchangée » sont mis à jour.
- Le bandeau replié (S-6) n'est pas touché.

**Tests** : `test_perequation.R` passe de 50 à 52 assertions, le processus Shiny de 152 à 154.

**Point 11** : le motif est **élargi**, l'intitulé n'a pas eu à être borné.
- Le contrôle lit l'arbre syntaxique et suit les alias dans la même fonction.
- Il détecte dix formes fautives, dont vos quatre, et laisse passer cinq formes admises.
- Limite écrite dans le test : un alias passé par une autre fonction ou par `assign()` n'est pas suivi.

**Point 12** : « En bref » porte vos cinq textes. Le −4,7 %, le −1,2 %, le −0,01518 et le « 136 » sont lus dans les résultats, non écrits en dur.

## 2. C1 : contrôles neutralisés un par un

Chaque contrôle est maintenant un motif nommé d'une fonction de jugement, la même que pour les contrôles réels. Un cas négatif n'est détecté que si les motifs rendus sont **exactement** ceux attendus. Le script vérifie aussi, sur le code des jugements, que chaque motif a son cas négatif.

| | Résultat |
|---|---|
| Cas négatifs détectés | 60 / 60 |
| Motifs couverts | 46 / 46 |
| Témoins non altérés, un par jugement | 8 / 8 |

**Neutralisation** (`neut.R` : vrai code du script, à partir d'un passage complet) : 54 essais, 54 échecs du script, et `CONTROLES OK` sans neutralisation.
- **Les 46 motifs** :
  - `juger_change()` 10, `juger_liees()` 8, `juger_inchange()` 6, `juger_relu()` 8 ;
  - `juger_refus()` 4 (`RR`), `juger_decl()` 6 (`e_decl`), `juger_reference()` 2 (`RF`), `juger_ensemble()` 2.
- **Les 8 autres** : les quatre sous-conditions de `rendu()`, les trois de `motif_refus()`, et des cas négatifs vidés de leur attendu.
- Deux essais (« sigma_USP nouveau absent » et `rendu()` numérique) échouent par une erreur R, non par `CONTROLES ECHEC`.
- Sortie complète : `/tmp/claude-0/s/598891991756/scratchpad/w670/neut.txt`.

**Trois trous trouvés et fermés pendant ce travail**
- Une première version de ma refonte taisait les échecs des déclarations absentes : `paste(..., format(NULL), recycle0 = TRUE)` rend un vecteur vide. `relever()` refuse désormais un nom vide.
- `juger_ensemble()` se jugeait lui-même : `OK` relit maintenant directement cas négatifs, témoins et couverture.
- La condition `ok` de `motif_refus()` n'avait pas de cas négatif : ajouté.

**Essai de bout en bout** : sur une copie du moteur portant quatre altérations, le script complet sort en code 1. Il signale six des sept blocs réels. La partie 2 n'est pas touchée par ces altérations ; elle n'est couverte que par ses cas négatifs.

## 3. Batteries (`LC_ALL=C.UTF-8`)

| Commande | Sortie |
|---|---|
| `tests/test_unitaires.R --parallele` | `TOTAL : 5234 assertions, 5234 ok, 0 echec(s)`, rc 0 |
| `tests/test_reproductibilite.R` | 7 cas CONFORMES, 0 feuille non strictement identique, `FIN : 0 echec(s)`, rc 0 |
| `tests/concordance_doc_moteur.R --strict` | `BILAN : 0 ecart(s) (mode strict)`, rc 0 |
| `tests/tableau_perequation_entiere.R --sortie … --remplacer` | `CONTROLES OK`, rc 0 |
| Arbre du seul commit `moteur:` (copie) | 5226 / 5226, rc 0 ; concordance 0 écart |
| Nouveau moteur avec l'interface de `3b3d445` (copie), `test_application_partie_2.R` seul | 153 / 153 |

## 4. md5 de l'état final

| Fichier | md5 |
|---|---|
| `/home/user/outil_usp/R/engine.R` | `347040206e6223601922434a0de99f38` |
| `/home/user/outil_usp/app.R` | `a8cb9c27690b0ea64e4928b04b7fd0fa` |
| `/home/user/outil_usp/R/display_helpers.R` | `91a952c21e13a38b2e7ea94a6041ca8d` |
| `/home/user/outil_usp/tests/tableau_perequation_entiere.R` | `9718e0c999904ba92b7c922dae87b6f1` |
| `/home/user/outil_usp/tests/unitaires/test_perequation.R` | `ea275861c5e0882c8af54a77aab2cfb6` |
| `/home/user/outil_usp/tests/unitaires/test_application_partie_2.R` | `1dc6e849238d76eb8f5593deac1f873b` |
| `/home/user/outil_usp/docs/tableaux/20261225-issue670-perequation-entiere.md` | `519e087a657605b67c0d38e0702b4398` |

## 5. Découpe des commits

- **`moteur:`** : `R/engine.R`, `test_perequation.R`, le script, son tableau, et la version intermédiaire de `test_application_partie_2.R`. Elle **reste nécessaire** et n'a pas changé : `/tmp/claude-0/s/598891991756/scratchpad/w670/test_application_partie_2.moteur.R` (md5 `a142e6e1…`).
- **`app:`** : `app.R`, `R/display_helpers.R` et la version finale de `test_application_partie_2.R`.
- **Si vous ajoutez plutôt des commits par-dessus `3b3d445`** : la version intermédiaire est inutile, `test_application_partie_2.R` y passe tel quel avec le nouveau moteur. Je n'ai pas lancé la batterie complète sur cette variante.

## 6. Impact documentaire ajouté

- `.tex`, l. 778 et 2960-2980 : la nature des données et le σ brut de l'annexe, remplacé pour une activité entièrement soumise.
- `.tex`, paragraphe des activités soumises : nouveaux textes des messages et art. 110.
- Le reste de ma première liste est inchangé.

## 7. Points à signaler

- **Aide de la nature des données** : elle s'affiche en primes pour tous les segments, comme le motif de refus. La phrase sur la péréquation est donc lue aussi hors de XIV-1.
- **Mesure au navigateur** de l'aide en trois paragraphes : non faite, elle revient à `app-review`. Vérifiée ici sur le HTML et sous `testServer()`.
- **Tableau de visa** : il vaut pour le moteur `34704020…`. Toute retouche d'`engine.R` demande de le relancer (environ 5 min).
