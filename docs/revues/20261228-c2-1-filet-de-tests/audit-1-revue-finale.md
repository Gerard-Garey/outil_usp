# Revue finale complète de C2-1, `claude/filet-de-tests` (PR #739)

> *Rédigé par `audit` (IA).* Tête relue : `bd6136f2b38347acb8dc975a3e2f68631aaeeef1`. Base : `main` `7eb309621b0993a14079b7deb8b732abb637617b`. Diff : 12 commits, 43 fichiers, +2 067 / −437. Relecture du 28/12/2026 dans un clone complet, hors du dépôt.

## Verdict : conforme avec réserves

- **Un constat majeur, C-1, dans les tests seulement.** `annexe` peut cesser d'être transmise à trois fonctions du moteur sans qu'aucune des 5 692 assertions échoue. Dans le mutant, un verdict de contrôle passe de OK à ECHEC. Correction : quelques lignes, déjà essayées.
- **Quatre mineurs**, C-2 à C-5, sans critère de l'ADR 0018.
- **Aucun résultat ne change.** Le moteur est identique à celui de `main`. Les sept références sont conformes, à écart nul.
- **Les trois batteries sont vertes** en session, comme la CI de cette tête.

## 1. Critères d'acceptation

| Issue | Critère | Rempli | Preuve |
|---|---|---|---|
| #707 | liste établie par recherche, quatre dossiers au moins | oui | tout fichier hors du filtre `moteur` retiré d'un clone (98 fichiers) : batterie complète et concordance `--strict` vertes |
| #707 | les deux cas du rapport déclenchent les tests | oui | filtre exécuté : `CONVENTIONS.md` seul et `.tex` seul donnent `moteur=true` |
| #708 | une valeur non par défaut par argument, comparée à l'appel direct | à la lettre | les 20 arguments sont couverts ; `annexe` n'est comparée que pour une des quatre fonctions qui la reçoivent (C-1) |
| #708 | les quatre mutants du rapport échouent | oui | 4 sur 4 |
| #708 | ECHEC d'« Amplitude » et des doublons testés | oui | mutants `amp < 1e9` et `dup >= 0` détectés |
| #709 | chaque garde du rapport, neutralisée seule, fait échouer un test | oui | § 3 |
| #709 | gardes non éprouvées directement | oui | `regenerer_et_rendre_compte.R`, l. 273, 284, 295 et 535 : 4 sur 4 |
| #710 | moteurs extraits par SHA, contrôlés par md5 | oui | md5 attendu faux, puis SHA remplacé : refus, code 1 |
| #710 | fichier écrit seulement si tout passe | oui | cas négatif interne ; aucun fichier écrit dans les six refus provoqués |
| #710 | tableau versé retrouvé, écarts expliqués | oui | « CONTROLES OK », 23 cas négatifs sur 23 ; explications de l'en-tête remesurées (§ 5) |
| #711 | balayage comparé à la liste, deux exemptions nommées | oui | 27 scripts, 26 dans `GARDES_ANTICIPEES`, 25 dans `CAS_A` (28 cas), exemptions nommées |
| #711 | garde neutralisée, ou script non inscrit : échec | oui | 7 scripts sur 7, et script non inscrit détecté |
| #735 (part C2-1) | échec attendu, pour la bonne raison | oui | écart maximal 0,091, 10 points sur 41 au-dessus de 1e-3 ; profil corrigé par simulation : la batterie échoue |

## 2. Mineurs de #736 attribués à C2-1 : 37 sur 37

| Commit | Mineurs | Nombre |
|---|---|---|
| `0ef5c0e9` | 1 m-3 | 1 |
| `073e15d3` | 9 m-2, 9 m-3 | 2 |
| `c670d36e` | 8 m-2, 8 m-3, 8 m-4 | 3 |
| `29e0b571` | 1 m-4, 3 m-7, 4b m-10, m-11, m-12, m-13, m-14, m-16, 5 m-2, 5 m-3, 6 m-3, 6 m-5, 6 m-6 (partie `$parametre`), 7 m1, 9 m-1, 9 m-4 | 16 |
| `7f3d1cc8` | 7 m4 (fin dans `bd6136f2`), 7b m8 à m13, 8 m-10 ; début de 9 m-5 | 8 |
| `e370610d` | 1 m-8, 3 m-8, 4b m-17, 5 m-7, 6 m-4, 8 m-9, fin de 9 m-5 | 7 |

- Les messages « attendu en CI » des deux fichiers de l'application (6 m-4, 8 m-9) étaient déjà retirés par `3fa2360c`, en C2.
- 3 m-7 et 6 m-4 sont traités aux emplacements cités par les rapports. Le même défaut subsiste ailleurs (C-4, C-5).

## 3. Mutations exécutées

| Cible | Mutants | Détectés |
|---|---|---|
| Transmission des arguments | 39 | 29 par le nouveau fichier, 6 par d'autres tests ; 1 porte sur `alpha`, déjà écarté ; **3 survivent, tous sur `annexe`** |
| `patcher_reference.R`, chaque `stop()` | 19 | 19 |
| `regenerer_et_rendre_compte.R`, chaque `stop()` et `quit()` | 33 | 31 ; les deux autres (l. 695, 774) sont des sorties en code 0, pas des refus |
| `juger_batterie_windows.R` | 7 | 7 |
| `comparer_references.R` | 1 | 1 |
| `concordance_doc_moteur.R`, chaque ligne de décompte | 16 | 10, dont les six du rapport ; **6 survivent** (C-2) |
| Même script, option inconnue | 1 | 1 |
| Gardes d'écriture et complétude | 14 | 14 |
| Mineurs et CV-33 | 22 | 22 |

## 4. Filtre de `ci.yml`

- **Exactitude** : script extrait et exécuté sur 21 cas.
  - Vrai pour les quatre dossiers, les noms accentués ou avec espace, une suppression, et un renommage vers un dossier non lu.
  - Faux pour `docs/adr/`, `docs/suivi-documentation/`, `docs/handoff.md`, `README.md`, `docs/revues.md` et `docs/latexique.md`.
  - Liste impossible à établir : tous les jobs s'exécutent.
- **Cohérence** : tout chemin du filtre `latex` est aussi dans `moteur`, comme le dit le commentaire.
- **Sécurité** : rien de nouveau.
  - Permissions en lecture seule, `persist-credentials: false`, aucune valeur de la PR interpolée dans le script.
  - Un nom de fichier formant une commande de workflow s'affiche dans le journal. C'était déjà le cas avant la branche.
- **Limite** : la liste vaut pour cette tête. Aucun test ne la confronte aux chemins lus, et le commentaire le dit.

## 5. Textes et commentaires

- **`e370610d`, relu ligne à ligne : exact.** Vérifiés notamment :
  - les codes 0, 1 et 2 de `controler_md5.sh`, exécutés ;
  - l'ordre `enveloppes_regime` en fin de liste, et le séparateur « , » de la règle de repli ;
  - la présence de `shiny` et `plotly` en CI (#391, `75f9be55`) ;
  - l'unique échec attendu de `test_defauts_connus.R` ;
  - l'aller-retour du trapèze : une colonne altérée fait échouer le test.
- **`bd6136f2` : exact.** « 63 %, 25 %, 12 % » figurait bien au `.tex` avant #220, sous `fiche:student-pente` (texte lu à `fce81c18`), et n'y est plus.
- **En-tête de `tableau_levee_mw04.R` : exact, remesuré.**
  - `414e723c` change les trois intervalles et trois p-values : 0,008 → 0,010 et 0,009 → 0,006 en 8 × 5, 0,086 → 0,094 en 8 × 7. σ_USP et verdicts sont inchangés.
  - `fa83766e` ajoute `metadata$activite_perequation`.
  - `c5f3d1d2` change le `detail` des lignes 22 à 25.
- **Scripts de mesure** : arbres d'analyse identiques à ceux de `main`, hors chaînes de caractères pour trois d'entre eux.
- **Feuille de route** : #738, ses horodatages, son décompte et les 44 issues ouvertes sont conformes à `gh api`.

## 6. Constats

### C-1 — `annexe` peut ne plus parvenir à trois fonctions sans qu'aucun test échoue
**Majeur, tests seulement** ; gravité reprise de N9-3, même nature. Un classement en mineur se défend, comme N9-3 le disait. ADR 0018 : aucun critère, le moteur livré est juste. Dans le périmètre de #708.

- **Emplacement** : `tests/unitaires/test_transmission_arguments.R`, appels 3 et 5. Fonctions du moteur : `run_engine()` vers `usp_controle_donnees()` et `engine_valider_serie_retenue()`, `.run_engine_mw()` vers `mw_valider_triangle()`.
- **Cause** : le test compare `annexe` à `usp_parametre_standard()` seulement. `controles` n'est comparé que sur l'appel 1, en annexe II, valeur par défaut.
- **Preuve** : `annexe = annexe` retiré des trois appels, batterie complète : « TOTAL : 5692 assertions, 5691 ok, 0 echec(s), 1 echec(s) attendu(s) », code 0. Les références ne le verraient pas : aucun de leurs cas n'est en annexe XIV.
- **Effet du mutant**, primes, segment XIV-1, T = 12 :

| | « Crédibilité pleine atteinte » | Avertissement |
|---|---|---|
| moteur livré | OK ; c = 100 %, barème court, XIV-1 | aucun |
| mutant | **ECHEC** ; c = 87 %, barème long, « II-1 » | crédibilité partielle, faux |

σ_USP est le même dans les deux cas.

- **Correction proposée**, exécutée : vraie sur le moteur livré, fausse sur le mutant pour les trois fonctions.
  - Appel 3 : `r3$controles` identique à `c(usp_controle_donnees(xr, yr, 0.10, segment = 1, annexe = "XIV"), usp_controles_numeriques(fit3))`.
  - Appel 3 : avertissements d'`engine_valider_serie_retenue(xr, yr, methode = "reserve1", segment = 1, annexe = "XIV")` présents dans `r3$validation$avertissements`.
  - Appel 5 : avertissements de `mw_valider_triangle(tri708, segment = 1, annexe = "XIV")` présents dans `m2$validation$avertissements`.
  - Vérifier que les deux listes d'avertissements ne sont pas vides (deux chacune, mesuré), et poser l'assertion « la valeur change le résultat ».

### C-2 — Concordance : six lignes de décompte sur seize sans cas négatif, et un commentaire qui dit le contraire
**Mineur.** ADR 0018 : aucun.

- **Emplacement** : `tests/concordance_doc_moteur.R:2237, 2278, 2285, 2290, 2350, 2359`. Texte en cause : `tests/unitaires/test_concordance_doc_moteur.R:35-36` (« une faute par categorie d'ecart comptee au BILAN ») et le commentaire du bloc N8-4 (« retirer l'addition d'une seule categorie au decompte change la difference »).
- **Preuve** : chacune des six neutralisée seule, 159 assertions sur 159, code 0. Aucune n'est citée par le rapport N8-4.
- **Aujourd'hui, deux d'entre elles exécutées comptent bien** : formulation non classée, et colonne « Clé MC » introuvable, code 1 et un écart chacune.
- **Correction** : écrire « les six catégories citées par N8-4 », ou ajouter les six fautes.

### C-3 — Les deux gardes nouvelles d'`outils_unitaires.R` n'ont pas de cas négatif suivi
**Mineur.** ADR 0018 : aucun. Écart à la règle commune du plan (§ 2.2, cas négatif exécuté pour tout contrôle ajouté).

- **Emplacement** : `tests/unitaires/outils_unitaires.R:110-113` (`echec_attendu()`) et `:123-124` (`proche()`).
- **Preuve** : les deux gardes neutralisées ensemble, `test_defauts_connus.R` reste vert (128 ok, 1 échec attendu). Une recherche dans `tests/` ne trouve aucune assertion qui les vise.
- **Exécutées directement, elles fonctionnent** : `proche(NULL, NULL)` lève une erreur ; `echec_attendu()` compte en échec `stop()`, `NA`, `NULL`, `character(0)` et `""`.
- **Correction** : deux ou trois assertions sur `proche()` et `.evaluer()`.

### C-4 — « attendu en CI » subsiste à six endroits
**Mineur.** ADR 0018 : aucun. Même défaut que 6 m-4, hors des fichiers qu'il citait.

- **Emplacement** : `tests/unitaires/test_incertitude_bootstrap.R:332, 398` ; `test_enveloppe_qq.R:858, 907` ; `test_enveloppe_spread.R:515, 736`.
- **Preuve** : recherche de « attendu en CI », « pas en CI » et « issue #53 » dans `tests/`. La CI installe `plotly` ; quatre de ces textes sont imprimés quand il manque.
- **Correction** : le texte retenu par `e370610d`. Aucun n'est dans `SAUTS_ADMIS`.

### C-5 — `test_rapport_html.R` : deux listes et quatre textes à « six références »
**Mineur.** ADR 0018 : aucun. Même défaut que 3 m-7, hors des emplacements cités.

- **Emplacement** : listes sans `reserve2_trapeze`, l. 1959 et 3618 ; textes l. 23, 2010, 2291 et 3625. La l. 2291 dit « les six references de tests/reference/ » alors que le code qui suit lit tout le dossier, soit sept fichiers.
- **Correction** : ajouter le cas aux deux listes, ou écrire « six des sept ».

### À mettre à jour en fin de branche (pas un défaut)
- Le corps de la PR et `docs/handoff.md` décrivent encore l'état de `7f3d1cc`.
- `tests/durees_unitaires.tsv` ne porte pas `test_transmission_arguments.R` (21 s mesurées, 60 s par défaut). Point déjà ouvert au handoff ; quatre autres fichiers y manquaient avant la branche.

## 7. Vérifications exécutées

| Vérification | Résultat |
|---|---|
| `tests/test_unitaires.R --parallele`, `LC_ALL=C.UTF-8` | 74 fichiers, 5 692 assertions, 5 691 ok, 0 échec, 1 échec attendu, code 0 ; 744 s |
| `tests/test_reproductibilite.R` | 7 cas conformes, 0 feuille non strictement identique, « FIN : 0 echec(s) », code 0 |
| `tests/concordance_doc_moteur.R --strict` | « BILAN : 0 ecart(s) », code 0 |
| Arbre du clone après les batteries | propre |
| CI de `bd6136f2` | `success`, témoin openxlsx compris |
| `R/`, `app.R`, `docs/latex/`, `tests/reference/`, `tests/donnees/`, `DESCRIPTION` | aucun changement ; `R/engine.R` au md5 `1cf8d7af89edaeca9d6810890488e8f4` |
| `tests/tableau_levee_mw04.R --sortie` | « CONTROLES OK », code 0, 80 s sous charge |
| Même script : écrasement du tableau versé (chemin direct, puis détourné), option inconnue, md5 faux, SHA remplacé, clone superficiel | six refus, code 1, rien d'écrit |
| Mots-clés de fermeture dans les messages de commit | aucun |
| Auteur des 12 commits | `Claude <noreply@anthropic.com>` |

Architecture, aléa, `nature_p` et `.tex` : sans objet, aucun de ces fichiers ne change.

## 8. Questions pour `actuary`

Aucune. Aucun `detail` ni `reference` du registre des tests n'est modifié.

## 9. Ce qui n'est pas vérifié

- **Windows** : rien n'y a été exécuté.
- **`openxlsx`, `zip` et `boot`** : absents de la session, 12 lignes « [saute] ». Les deux premiers sont couverts par le témoin de la CI, `boot` ne l'est pas ici.
- **Scripts de mesure à textes modifiés** : comparés par analyse syntaxique, non relancés. Le libellé de C6.f n'a pas été vu imprimé.
- **Juge Windows** : la garde « code de sortie inattendu », réécrite en C2, n'a pas été mutée ; les six gardes citées par N8-4 qui restaient l'ont été, ou figurent au § 3.
- **Quatre des six lignes de C-2** (l. 2285, 2290, 2350, 2359) : leur refus actuel n'a pas été provoqué.
- **Durée ajoutée à la CI par #711** (15 à 17 s) : non remesurée.
- **`/code-review`** : hors de cette consultation.
- **Constats déjà écartés dans la PR** : non réexaminés.

**Suite proposée** : corriger C-1 avant la sortie du brouillon, puis une revue sur ce seul diff. C-2 à C-5 au même passage, ou écartés selon l'ADR 0018.
