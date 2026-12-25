La correction minimale est faite : `tests/concordance_doc_moteur.R --strict` passe de 7 écarts à 0. Seul `/home/user/outil_usp/docs/latex/doc_tests_usp.tex` est modifié (+21 / −66 lignes). Ni commit ni push ; PDF, `\datedoc` et `\versiondoc` intacts.

## Modifications

Numéros de ligne : fichier modifié.

**`tab:tracabilite-puissance`** : rangée « Bartels (`fiche:bartels`) » retirée (l. 10210 de `HEAD`).

**`sec:base-residus`** (l. 10327-10333)
- « cinq d'entre elles retiennent leur p-value exacte » → « quatre ».
- « Spearman ratio contre temps et Smirnov, diagnostics par décision » → « Spearman ratio contre temps, Smirnov et Bartels, diagnostics par décision ».
- Phrase suivante, au régime intérieur, non relevée par la concordance mais portant le même décompte : « … et Smirnov n'ont aucune p-value retenue, et les cinq autres » → « …, Smirnov et Bartels n'ont aucune p-value retenue, et les quatre autres ».

**`sec:calibration-mc`** (l. 20206-20208) : 6 → 5 p-values exactes, 35 → 36 lignes sans p-value retenue, 34 → 35 diagnostics.

**`sec:synthese`** (l. 22922-22924) : 6 → 5, 5 → 4, « écarter cinq p-values exactes » → « quatre ».

**`fiche:bartels`**
- **`\Pertinence`** : rubrique retirée en entier.
- **Rubrique 5**
  - Ajout en tête : « Aucune p-value n'est retenue, verdict `INFO` : diagnostic par décision (rubrique 6). »
  - « p-value exacte retenue » → « restituée ».
  - « Ailleurs, p-value de Monte-Carlo retenue » → « Ailleurs, seule la p-value de Monte-Carlo est restituée ».
  - « 0,470 retenue, `OK` (`p_mc` = 0,49) » → « 0,470 et `p_mc` = 0,49, restituées, non retenues ».
- **Rubrique 6, passages faux retirés**
  - « la ligne est un test, non inopérant, aux seuils 0,10 et 0,05, et l'`ECHEC` est atteignable. Un `OK` n'établit pas l'indépendance : il dit seulement que… »
  - « et à l'opérance au seuil 0,05, où les suites sont inopérantes à π̂_t constant »
  - « Membre de la p de famille de H4 et de la p globale »
- **Rubrique 6, remplacement**
  - Diagnostic par décision dans les deux régimes ; Durbin-Watson, seul test d'autocorrélation d'ordre 1 désigné par base, fait foi ; les p-values ne sont pas écartées pour leur qualité.
  - « Une p-value élevée n'établit pas l'indépendance… »
  - « La ligne n'est membre ni de la p de famille de H4 ni de la p globale ».
  - Les deux renvois à la rubrique 7 disparue sont remplacés par `bartels_p_min()` et par le fichier `docs/tableaux/20261128-issue48-familles-ln.md`.

## Chiffres remesurés
- **Références de `tests/reference/` par `engine_table_tests()`** : `premium` et `reserve1` ont chacun 54 lignes, dont 13 p-values Monte-Carlo, 5 exactes et 36 sans p-value retenue (35 diagnostics, 1 non applicable). Les exactes sont Pitman, Spearman contre volume, Mann-Kendall, Durbin-Watson et suites ; toutes ont une `p_mc` sauf Pitman.
- **Bartels sur `premium`** : RVN = 1,5 ; p exacte 0,4703 ; `p_mc` 0,49 ; `p_min` 9,92e-05 ; `INFO`.
- **Jeu à δ̂ = 0,664** (`run_engine()`, B = 999, graine 20260831) : aucune p exacte sur les huit lignes. Cox-Stuart est inopérant. Spearman contre temps, Smirnov et Bartels n'ont pas de p-value retenue ; les quatre autres retiennent leur Monte-Carlo.

## Vérifications
- **Concordance stricte** (`LC_ALL=C.UTF-8`) : code 0. « BILAN : 0 ecart(s) (mode strict) ; formulations de decompte : 34 verifiee(s), 16 exemptee(s), 0 non classee(s) ». 38 fiches portent la rubrique 7 et le tableau de traçabilité a 38 rangées.
- **Compilation de contrôle** : pdfTeX 1.40.25, TeX Live 2023/Debian, installé par le script. Comparée à `HEAD` compilé dans les mêmes conditions :

| | `HEAD` | modifié |
|---|---|---|
| Passes (code de sortie) | 3 (0, 0, 0) | 3 (0, 0, 0) |
| Lignes `!` / `undefined` / `Rerun to get` | 0 / 0 / 0 | 0 / 0 / 0 |
| `Overfull` | 1 (`\vbox`, 1,28 pt, toléré) | 1 (le même) |
| `Underfull` | 1548 | 1548 |
| Pages | 490 | 487 |

- Les 3 pages de moins sont cohérentes avec la rubrique et la rangée retirées. La table des matières est identique hors pagination.
- **`tests/controle_doc_nd.R --bloquant`** : 0 violation ; `fiche:bartels` est conforme (1 page, 5 011 caractères).
- PDF restauré ; `git status` ne montre que le `.tex`.

## Ce qui reste faux ou périmé sur Bartels jusqu'au passage de fin de branche

**Faux**
- **`sec:base-residus`, l. 10313 et 10319** : « les diagnostics, Smirnov et Spearman ratio contre temps » et « les deux diagnostics ». Il y en a trois ; le texte contredit la phrase corrigée plus bas dans le même paragraphe.
- **`sec:base-residus`, l. 10352-10355** : Bartels est cité parmi les lignes qui portent la mention « delta = 1 » ou « volumes constants ». Ces mentions vont aux seules lignes de type test (`mention_r7()`). Celle de la bande de tolérance (l. 10355-10357) reste juste.
- **`sec:nature`, l. 7848-7852** : Bartels figure dans les planchers « sans texte de la règle », et seuls Smirnov et Spearman contre temps sont dits diagnostics non lus par R1. Le `p_min_mc` de sa ligne vaut `NA`.
- **`sec:nature`, l. 7857-7861** (cas à δ̂ = 1) : Bartels manque à la liste des diagnostics sans p retenue.
- **`sec:nature`, l. 8021-8036** : Bartels manque à la liste des diagnostics par décision, à laquelle la fiche renvoie désormais.
- **`tab:nature`, l. 8752-8757** : « Exacte … Monte-Carlo sinon » et « test opérant aux seuils 0,10 et 0,05 ».
- **`tab:conv`, l. 9148-9151** : dernière colonne (« Monte-Carlo sinon »), sans dire qu'aucune p n'est retenue.
- **`tab:pmin`, note (v), l. 9605-9615** : la règle R1 y est dite lire le plancher de Bartels. La valeur 0,002 vient de `bootstrap$p_min_mc`.
- **`sec:lecture-conjointe`, l. 19779** : Bartels parmi les membres à p exacte retenue.
- **`sec:lecture-conjointe`, l. 19851** : « qui ajoute au moteur courant un membre à E. et à la ligne globale ».
- **`sec:lecture-conjointe`, l. 19860-19862** : le niveau de E. et de la ligne globale « dans leur composition courante n'est pas mesuré ».
- **`sec:lecture-conjointe`, l. 19876-19905** : composition courante « avec la ligne de Bartels » ; résultats de E. et de la ligne globale donnés pour la procédure avec Bartels.
- **`fiche:p-famille`, l. 19940** : « E. quatre ou six ». Mesuré : trois ou cinq.
- **`fiche:p-globale`, l. 20062-20063** : 18 et 23 membres. Mesuré : 17 et 22. Les 14 à volumes constants deviennent 13 selon A.8, non remesuré par moi.
- **`fiche:p-globale`, l. 20089-20102** : p globale 0,136 et 0,653 (mesuré : 0,131 et 0,650), « environ 14 % » (13 %), « dix-huit membres » (dix-sept).
- **`sec:calibration-mc`, l. 20567** : « ajouté la ligne de Bartels, de type test ».

**Incomplet ou à accorder**
- **Mesures de puissance de la rubrique 7** : elles ne sont plus dans le document et sont à replacer en rubrique 6, comme le demande E.1 de la spécification. Texte retiré : `git show HEAD:docs/latex/doc_tests_usp.tex`, l. 13493-13540 ; rangée du tableau : l. 10210. Sans elles, les phrases « deux cellules sur six » et « puissance faible » de la rubrique 6 n'ont que le fichier de mesure pour appui.
- **`tab:tracabilite-puissance`, l. 10162** : « Non étudié par ce protocole … le test de Bartels », sans renvoi à la fiche (m-22).
- **« Énumération » au lieu de programmation dynamique** : `fiche:bartels` (référence, rubrique 4), l'index des fonctions (l. 3723), `tab:nature` et `tab:conv` (m-23).
- **`sec:base-residus`, l. 10368** : « sept vérifications » portant un champ `loi`, Bartels omis (m-20).
- **`tab:nature` et `fiche:bartels`** : « Distribution exacte à privilégier » et niveau « exact à π̂_t constant » (m-24, après #661).
- **Mention « diagnostic » absente** : `sec:h4` (l. 13120), l'index (l. 3721) et le schéma H3-H4 (l. 23476), alors que ce dernier la porte pour Cramér-von Mises et KS.
- **`sec:calibration-mc`, l. 20654-20657** : scripts dits à l'arrêt sur le moteur courant ; à revoir après #662.

Je n'ai relevé aucun écart imputable au code, et aucune issue n'est à proposer.
