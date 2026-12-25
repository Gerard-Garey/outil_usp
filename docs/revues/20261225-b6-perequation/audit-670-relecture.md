# Relecture bornée de #670 : `3b3d445..e5a917c` (`2d41b4a` moteur, `e5a917c` app)

## Conclusion : conforme avec réserves

- **C2, C3 et C4 sont levés.**
- **C1 est levé pour les neuf contrôles signalés.** Il en reste une partie : trois comparaisons calculées avant le jugement n'ont toujours pas de cas négatif (C1 bis, majeur selon la lettre de ma fiche).
- **Les résultats du tableau n'ont pas changé.** Aucun défaut dans les textes relus.

J'ai travaillé sur des clones temporaires à `e5a917c`, sans rien écrire dans l'arbre.

## Levé / non levé

| Constat | État | Mesure |
|---|---|---|
| C1, neuf contrôles | **levé** | Les neuf neutralisés ensemble dans le script réel : `CONTROLES ECHEC`, code 1, 50 cas négatifs sur 60. |
| C1, tous les motifs | **levé** | Plutôt que quelques motifs au hasard, j'ai muté les 46 un par un, forcés à « jamais » puis à « toujours ». Sur 92 mutations, 91 sont détectées et une arrête le script par une erreur. |
| C1, comparaisons amont | **non levé** | Voir C1 bis. |
| C2, lecteur unique | **levé** | Analyse de l'arbre syntaxique au lieu du motif de texte. Mes quatre formes fautives figurent parmi les dix cas négatifs. Les limites (alias passé par une fonction ou par `assign()`) sont écrites. |
| C3, « En bref » | **levé** | « sans barème ni σ standard saisis » ajouté. |
| C4, `options()` | **levé** | Exécuté : 0.05 et 0.057 sous `digits = 1`, `scipen = -10` et `OutDec = ","`. |

## C1 bis : majeur selon la lettre de Q-79-5. Comparaisons sans cas négatif, en amont du jugement
- **Emplacement :** `/home/user/outil_usp/tests/tableau_perequation_entiere.R`, bloc `R1`, liste `liees` : `memes_lignes`, `verdicts`, `p`, et le calcul de `cols`.
- **Cause :** les cas négatifs « verdicts changés », « p-values changées » et « lignes de tests changées » modifient le drapeau déjà calculé (`FALSE`), pas les tables. La comparaison elle-même n'est donc jamais mise à l'épreuve.
- **Mesure :** les trois comparaisons remplacées par `TRUE`, et `cols` par sa valeur attendue, le script rend `CONTROLES OK`, code 0, 60 / 60.
- **Portée :** cette comparaison fonde la phrase « Les verdicts et les p-values sont ceux du calcul fait avec l'annexe XIV ».
- **La phrase reste juste :**
  - Une p-value décalée de 1e-9, un verdict changé et un nom de test changé dans la vraie table sont chacun détectés, deux fois (par leur motif et par « colonnes changees inattendues »).
  - Mon audit précédent avait retrouvé ces identités sur 16 cas adverses, sans ce script.
- **Je l'avais manqué au premier passage :** je n'avais neutralisé que les tests placés dans `juger_liees()`.
- **Correction (`coder`, tests seuls) :** faire comparer les deux tables par `juger_liees()`, ou par une fonction qu'elle appelle, avec un cas négatif qui altère une vraie p-value, un vrai verdict et un vrai nom de ligne. Aucun chiffre ne change. À défaut, l'accepter relève du mainteneur (rang (a)).

## Résultats du tableau
- **Parties 1 et 2, puis partie 3 jusqu'à la ligne « Feuilles par objet comparé » :** identiques à l'octet près entre `3b3d445` et `e5a917c`.
- **Script relancé à `e5a917c` :** code 0. Seules la commande, la ligne HEAD et la durée diffèrent du fichier versé. Les md5 de `R/engine.R`, de `R/display_helpers.R` et du script concordent.

## Textes relus contre l'ADR 0024 et R-1 à R-5

| Point | État |
|---|---|
| R-1 (aide d'`app.R`, motif sur la nature des données) | repris mot pour mot, testé |
| R-2 (bandeau du σ saisi, application et rapport figé) | « de l'annexe » retiré aux deux endroits, testé |
| R-3 (message `TRUE`) | « lecture retenue par l'outil » ajouté ; message exécuté et relu |
| R-4 (« Lecture retenue par l'outil » au tableau) | texte de `regulatory` repris |
| R-5 (art. 110, date du 25/12/2026) | repris dans les commentaires de la table |
| Message `"en_partie"` | début et fin conformes à l'ADR, point 8 ; message exécuté et relu |
| Ligne « sigma de l'annexe » de la trace | « remplace par l'ecart type de l'acte d'execution », conforme à l'ADR, point 7 ; vrai que σ soit saisi ou non |
| Avertissement | texte de l'ADR inchangé |
| Aide de péréquation | trois paragraphes, textes toujours lus dans le moteur |

Les assertions modifiées suivent ces textes, sans affaiblissement.

## À savoir : l'arbre porte des modifications non commitées
À la fin de ma relecture, `git status` montrait quatre fichiers modifiés sur `claude/regeneration-670` : `app.R`, le tableau, son script et `test_application_partie_2.R`. Ils changent le résumé du bandeau replié et la mention du visa. Ils sont **hors de cette relecture** et demandent une revue sur leur diff, `app-review` compris pour le bandeau. L'extrait que j'en ai vu ne touche pas aux comparaisons de C1 bis.

## Limites
Batterie complète non relancée, comme demandé. Pas de contrôle au navigateur. Aucune question pour `actuary`, aucun constat hors périmètre.
