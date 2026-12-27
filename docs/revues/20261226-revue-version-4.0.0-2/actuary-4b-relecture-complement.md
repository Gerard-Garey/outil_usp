*Rédigé par l'agent `actuary-approfondi` (IA), seconde revue de version 4.0.0, étape 4, consultation « réserve n° 1, trapèze dégénéré, enveloppes, sources non lues (B5) : complément de lecture et second regard sur les remplacements du `.tex` », le 26/12/2026.*

# Complément au rapport `actuary-4-relecture-reserve1-trapeze-bandes-sources.md`

Ce fichier complète le premier rapport, qui n'est pas modifié. Même tête (`de314bd5`), même moteur (md5 `028bd6e01248871ea0463f594504b4e1`), mêmes statuts (*vérifié*, *hypothèse*, *non vérifié*). Il remplace deux phrases du premier rapport : la liste « en partie » du § 1.1 pour les lectures achevées ci-dessous, et la limite du § 1.4 (« environ 120 passages relus avec trois lignes de contexte »), levée ici.

## 1. Couverture

### 1.1 Lectures achevées, en entier

- `docs/latex/doc_tests_usp.tex`, fin de « Notations générales », l. 4760 à 4885 : rien qui touche le lot.
- « Diagnostics graphiques complémentaires », l. 15638 à 15789 (recensement des vingt-sept représentations) et l. 16004 à 16453 (fin de la fiche du QQ-plot, QQ-plot à deux échantillons, influence et leviers, dispersion-niveau, régression de chaîne d'échelle, influence du triangle). La section est maintenant lue de bout en bout.
- Dossier B5 : `actuary-3-amendement-667.md` en entier, correctif compris ; `regulatory-2-conformite-finale.md` en entier ; `actuary-6-avis-revue-finale.md`, § 1 à 3 et § 5, son § 4 (retouches mot pour mot) étant lu dans le diff et à la tête.

Restent non lus : le règlement lui-même ; `tests/niveau_bandes_regime_t8.R` hors des passages que cite `actuary-3` ; les rapports d'`audit` et de `docwriter` de B5 ; les notices de la bibliographie que B5 n'a pas modifiées ; les fiches de Grubbs sur ratios bruts et de Rosner.

Ces lectures confirment deux verdicts : D-59 (`actuary-3` : condition des 3 % écrite avant tout tirage officiel, sur des graines étrangères à la mesure, sans biais sur les taux puisqu'elle ne lit que les δ̂**) et D-50 (`actuary-6`, § 1 : terme absolu de 1,7e-14 à 2,0e-14, écart relatif sans borne, p d'Alpha qui ne diffère que dans un cas extrême ; mêmes ordres de grandeur que ma mesure M3).

### 1.2 Second regard sur les 148 remplacements : la relecture est complète

**Méthode.** Un script hors dépôt (`/tmp/claude-0/s/677853716254/scratchpad/ar/ctx.py`) cherche à la tête du `.tex` le texte « nouveau » de chacun des 148 remplacements des cinq fichiers `actuary-*-editions.json`, puis extrait l'unité qui le contient : le paragraphe entre deux lignes vides, la rubrique de fiche (de `\Cadre` à `\Pertinence`), la notice de bibliographie ou la ligne de tableau.

**Résultat.**

| | Nombre |
|---|---|
| Remplacements du `.tex` | 148 |
| Retrouvés à la tête | 147 |
| Remplacé depuis par un autre des 148 (V12, ligne H4 de `sec:base-residus`, récrit par F2, relu) | 1 |
| Situés dans une section lue en entier (« Notations », bootstrap, diagnostics graphiques, fiche de Grubbs, tête de la bibliographie) | 25 |
| Relus dans leur paragraphe, leur rubrique ou leur notice entière | 122, en 108 blocs, 1 756 lignes |

**Les 148 remplacements ont donc tous été relus dans leur paragraphe, leur rubrique ou leur notice entière, et sur le fond.** La limite qui reste est d'échelle : pour les fiches longues, l'unité relue est la rubrique, non la fiche de la première à la dernière ligne. Aucun remplacement n'est faux. Les contrôles de fond du premier rapport (§ 1.4) valent ; deux chiffres de #672 qui restaient à retrouver le sont (`docs/tableaux/20261127-issue379-familles-ln.md`, l. 66 : 0,520 contre 0,780 ; ligne « A, E., 0,05 » du bloc J2 : p de McNemar 0,0201). Reste non contrôlé : les sources secondaires nommées par #668 et la figure d'architecture (m-57a à m-57d), hors de mon domaine.

**Passages qui posent question** (aucun ne rend un remplacement faux ; ceux qui sont des défauts sont repris au § 3) :

| Remplacement | Emplacement | Question |
|---|---|---|
| contexte de V11 (#664) | `.tex` l. 10614-10618 | Le document cite la mention du moteur « la loi exacte s'applique » et la dit posée, sur `premium`, sur Spearman ratio contre volume. Sur `reserve1`, la même phrase ouvre le commentaire de cette ligne, que le document dit non fondée en section C : voir § 2. |
| R7 (#664) | `.tex` l. 12657-12658 | Même rubrique de la fiche de Smirnov, vingt lignes après la réserve ajoutée : « à π̂_t constant, la p-value exacte reste exacte au sens de l'outil », sans la réserve (m-8). |
| C25, P16 (#668) | `.tex` l. 15990, 16126, 16167, 16203 | La fiche du QQ-plot dit désormais « la construction attribuée à Atkinson (1981) » ; la fiche dispersion-niveau et une phrase de la fiche du QQ-plot gardent « construction d'Atkinson », « celle d'Atkinson » (m-7). |
| P11, C9, C10 (#668) | `.tex` l. 6846 et 21148 | Le niveau exact des tests de Monte-Carlo reste suivi de « (Dwass, 1957 ; Hope, 1968) » en deux endroits, la notice disant que la forme et la condition n'ont pas été relevées dans les pages lues. Complète m-3 du premier rapport (seconde occurrence). |
| C23, P15 (#668) | `.tex` l. 15182-15184 et 22264-22266 | La fiche ne prête plus à Crainiceanu et Ruppert « c'est la loi simulée qu'il faut employer » ; la notice dit encore que la référence « soutient la démarche, employer la loi simulée plutôt que le mélange », d'après le résumé seul. Conforme à ce que je connais de ce résumé (*hypothèse*) ; simple écart de traitement entre fiche et notice. |
| contexte de T667-3 (#667) | `.tex` l. 16217-16221 | La fiche dispersion-niveau dit qu'une courbe sort de la bande simultanée « au taux nominal de 10 % […] sur chacun des deux jeux ». C'est vrai toutes courbes confondues ; pour une courbe du régime intérieur de `premium_interieur`, la bande inconditionnelle laisse sortir 4,80 % [4,28 ; 5,32] (relevé de #667, T4). La règle de lecture ajoutée en fin de fiche y répond, la phrase ne le dit pas (m-6). |
| m-5 (#672) | `.tex` l. 17443 | « D'un excès de l'ordre de celui du carré » : constat AR-2 du premier rapport. |

## 2. Constats de version

**Aucun constat nouveau : pas d'AR-3.** AR-1 et AR-2 sont inchangés.

**Fait à joindre à AR-1** (*vérifié*, `readRDS("tests/reference/reserve1.rds")`, ligne 8). Sur le cas de référence de la réserve n° 1, le commentaire de la ligne « Indépendance ratio S/P vs volume » (test, verdict OK, nature « exacte ») commence par : « delta estime a la borne 1 : pi_t constant rend les residus echangeables et la loi exacte s'applique, sous le modele restreint delta = 1 retenu par l'outil et non sous le modele complet. » Ce n'est donc pas la seule nature de la p-value qui dit l'exactitude en section C, comme l'écrit D-43 : une phrase entière du résultat l'affirme, pour la ligne dont la mesure M2 du premier rapport montre le taux de rejet le plus déplacé. Le document cite cette mention (l. 10614-10618) sans dire qu'elle s'affiche aussi en réserve n° 1. Cela ne rouvre pas CV-1 (aucun changement du moteur avant la mesure) ; c'est un élément de la question du marquage des lignes, que la décision du 23/12/2026 renvoie après #676.

## 3. Défauts mineurs (suite de la numérotation du premier rapport)

- **m-6** — `docs/latex/doc_tests_usp.tex:16218`. « En sort au taux nominal de 10 % » vaut toutes courbes confondues ; à δ̂ intérieur, la bande inconditionnelle de ce graphique est à 4,80 à 5,45 % (#667). Une incise « tous régimes confondus » lèverait l'ambiguïté avec la règle de lecture de la fin de fiche.
- **m-7** — `docs/latex/doc_tests_usp.tex:15990`, `:16126`, `:16167`, `:16203`. Attribution directe à Atkinson (1981), texte non lu, alors que la fiche voisine dit « attribuée à » depuis #668.
- **m-8** — `docs/latex/doc_tests_usp.tex:12657`. La fiche de Smirnov redit l'exactitude « à π̂_t constant » sans la réserve de la section C posée vingt lignes plus haut.
- **m-9** — `docs/latex/doc_tests_usp.tex:10614` et `:8659`. Le document ne dit pas que la mention « la loi exacte s'applique » du moteur s'affiche en réserve n° 1 sur une ligne qu'il déclare non fondée (§ 2).
- **m-3, complément** — seconde occurrence de l'attribution à Dwass et Hope : `docs/latex/doc_tests_usp.tex:21148`.

## 4. Questions pour un autre relecteur

- **`architect`** (constat O-4) — ce second regard couvre les 148 remplacements du `.tex`, relus chacun dans son paragraphe, sa rubrique ou sa notice, par un agent de la même fiche que leur auteur, mais dans une autre consultation et sans son texte sous les yeux pour la comparaison. Il ne couvre ni les 34 remplacements hors `.tex` (ADR, `CONTEXT.md`, suivi, inventaire, commentaire de test), ni la conformité aux conventions de rédaction. Par ailleurs `actuary-3` (§ 6) contient un correctif prêt du script de mesure et de son test unitaire, écrit par `actuary` puis appliqué par `coder` et relu par `audit` : à apprécier au regard de la règle « ceux qui écrivent ne vérifient pas ».
- **`app-review`** (étape 7) — la phrase du § 2 est ce que voit l'utilisateur en réserve n° 1.

## 5. Retour

- **Statut** : `complet` pour la relance. Les trois lectures demandées sont achevées ; le second regard est complet à l'échelle du paragraphe, de la rubrique ou de la notice.
- **Résultat** : aucun constat nouveau ; un fait joint à AR-1 ; quatre défauts mineurs de plus (m-6 à m-9) et un complément à m-3 ; D-50 et D-59 confirmés par les pièces lues.
- **Preuves** — *vérifié* : localisation des 148 remplacements (sortie du script : 148, dont 1 non retrouvé parce que remplacé ; 25 déjà lus ; 122 en 108 blocs, 1 756 lignes), lecture de ces blocs, commentaire de la ligne 8 de `reserve1.rds`, lignes des tableaux de #379. *Hypothèse* : contenu du résumé de Crainiceanu et Ruppert. *Non vérifié* : sources secondaires de #668 ; figure d'architecture.
- **Informations manquantes** : aucune.
- **Décisions non résolues** : celles du premier rapport (AR-1, AR-2).
- **Critères déclenchés** : aucun de plus.
- **Constats hors périmètre** : aucun de plus.
- **Prochaine action recommandée** : joindre le fait du § 2 à la question d'AR-1 en séance.
