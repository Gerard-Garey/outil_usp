# Audit léger : #720, feuille à lire masquée (et mineur m-5 de #736)

- **Objet** : `git diff a5e97ce2 HEAD`, tête `5efafe67`, `R/engine.R` md5 `7c53152199843fb806d7e795c5d732e9`.
- **Profondeur** : diff, fonctions touchées, appelants et appelés. R 4.3.3, `LC_ALL=C.UTF-8`.

## Verdict : conforme

Aucun constat bloquant ou majeur. Six mineurs, sans correction demandée. Aucune question pour `actuary` : le diff ne touche aucun `detail` ni `reference` du registre des tests.

## Vérifications exécutées

| Point | Mesure | Résultat |
|---|---|---|
| Tests touchés | `tests/test_unitaires.R --parallele=3 --fichiers=test_controles_entree,test_application_partie_2` | 694 assertions, 694 ok (526 + 168) |
| Tableau | section 720 relancée hors dépôt, puis `diff` avec `tableau-720.md` | seules diffèrent les lignes Commande, HEAD et durée ; CONTROLES OK ; md5 cités (moteur, script, chargeur, outils) égaux à ceux de la tête |
| Vrais classeurs | 18 : openpyxl, XlsxWriter, et les mêmes passés en ods puis xlsx par `soffice` | 12 sains lus (`xt[1]` = 104,2), aucun refusé à tort ; 6 à première feuille masquée refusés et nommés |
| Noms difficiles | `>`, `&`, guillemets, apostrophes, emoji, nom contenant `state="hidden">`, `%s%d`, caractère bidirectionnel | cités justement ; aucun faux refus |
| Lecture de `state` | en tête ou en fin, apostrophes, saut de ligne autour de `=`, blanc final, préfixe déclaré, balise non vide | refus attendu dans chaque cas |
| Autres formes de `workbook.xml` | commentaire XML ; `<sheet/>` nu ou `<sheet>` au `r:id` inconnu avant la feuille | commentaire refusé ; les deux autres sans effet, feuille « D » lue |
| `>` brut dans un nom, avant `r:id` | classeur forgé | refusé par la règle antérieure (`r:id` absent), avant #720 |
| Alignement `entieres` / `rang` | graphique visible puis données masquées ; graphique masqué puis données visibles | refusé, « E » nommée ; lu, « E » nommée |
| Attribut `feuille_lue` | avec et sans l'attribut : `engine_lire_donnees_csv()`, `run_engine()` séries et triangle, export relu | identiques, hors `horodatage` et `duree_sec` |
| Locale C | nom non ASCII lu sous `LC_ALL=C` | identique à C.UTF-8 |
| Échappement HTML | assertion `A<b>&B` de `test_application_partie_2.R` | tenue |
| `app.R` | lecture du diff | mise en forme seule : l'attribut du moteur est joint au nom du fichier, sans calcul ni règle |
| Commentaires et motifs de #736 | contrôle R10 neutralisé | la cellule est lue `NA` : « serait lue comme vide » est exact |
| Idem, relations | contrôle des balises de relation neutralisé, balise `<Relation⏎ship⇥` | la seconde feuille est choisie : « lire une autre feuille » est exact |

**Contrôles pouvant échouer.** Sept mutations du moteur, jouées sur `test_controles_entree.R` :

- **Cinq détectées** : balise tronquée au premier `>`, attribut répété ou préfixé admis, `veryHidden` admis, valeur non prévue admise, nom rendu pour une feuille seule.
- **Deux survivantes** : voir mineurs 1 et 2.

Section 720 du tableau : les 12 cas négatifs sont détectés, les 11 motifs de jugement couverts, les 3 témoins sans motif.

## Constats mineurs

1. `R/engine.R`, `.xlsx_fichier_feuille()` : la garde `length(entieres) != length(feuilles)` n'a pas de cas négatif. La retirer laisse 526/526 ok, et la forme essayée (`foo="a<b"`) est refusée plus tôt par le contrôle de désignation.
2. `test_controles_entree.R` : aucun test « graphique visible, puis données masquées ». Lire `state` sur la première balise au lieu de `rang` passe la batterie ; le code actuel est juste (mesuré).
3. Une balise `<sheet>` sans `name` (hors schéma) est lue avec la feuille nommée `NA`, sans guillemets.
4. `state=hidden` sans guillemets (XML mal formé) ou `State="hidden"` (hors schéma) n'est pas vu : la feuille est lue sans refus. Aucun des trois écrivains essayés ne produit ces formes.
5. `app.R`, vers la ligne 1732 : le commentaire dit le nom joint « dans tout statut ». C'est inexact pour un refus de la lecture elle-même (`lu$df` est `NULL`) ; le tableau versé, lui, le dit.
6. Le nom est coupé à 100 caractères sans marque de coupure.

## Critères de l'issue #720

- **Tenus** : `hidden` et `veryHidden` refusés sur la feuille qui serait lue ; autre feuille masquée sans effet ; feuille lue nommée à l'import dès que le classeur en a plusieurs.
- **Restent, hors de ce diff** : vue du message à l'écran (`app-review`), visa du mainteneur, annotation de l'ADR 0020, passage de `docwriter` sur la règle d'ordre des feuilles.
- **Pour le visa** : le tableau signale, à son paragraphe 2, qu'un classeur dont les bonnes données sont dans la première feuille, masquée, est maintenant refusé.

## Non refait

Batterie unitaire complète, reproductibilité et concordance stricte : résultats du codeur, non relancés sur consigne. Les témoins openxlsx et la voie du paquet `zip` ont été sautés, ces paquets n'étant pas installés ici.

Dépôt audité inchangé (`git status` vide) ; essais dans `/tmp/claude-0/s/384839443229/scratchpad/audit720-essais`.
