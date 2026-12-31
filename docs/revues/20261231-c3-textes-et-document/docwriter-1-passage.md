# C3, tâche 4 : passage unique de `docwriter`

**Statut : complet.** 11 commits locaux sur `claude/textes-et-document`, sans push.
- Les 81 blocs d'`actuary` sont posés mot pour mot (recherche de chaîne sur l'état final : 81 sur 81).
- `R/`, `app.R`, `tests/reference/` et `DESCRIPTION` sont inchangés depuis `847ddff7`. Le PDF versionné n'a pas été touché (md5 `d2fa0dd0…`).
- Aucun arrêt : aucune fiche en violation du plafond.

## 1. Commits (dans l'ordre)

| SHA | Objet | Blocs |
|---|---|---|
| `0a5bb5ae` | #691 (et 5b m-12) | 2a à 2f |
| `bdd3fff7` | #689 (et AB m-2, AB m-4) | 1a à 1e |
| `7b9c8aa8` | #692 (et AP m-1, AP m-2, G m-3) | 7a + W1 |
| `595fd321` | #693 (et G m-2, G m-4) | W2 |
| `9e55d30e` | #734 a (et 5 m-4, #735) | 5a à 5f |
| `6a4f80b7` | #734 b | 3, 5g à 5i |
| `8e1297c8` | #734 c | 5j à 5o |
| `f09ee59c` | #734 d | 5p à 5z, 5A à 5H, W3 à W5 |
| `02ef8a33` | #677 (Refs) | 4a à 4h |
| `a6e8bf48` | #705, reste | 6a à 6j, 6l, 7b à 7e |
| `b03a7e90` | #736, reste, et version | 6k, 6m à 6v, W9 |

- **6k est dans #736** et non #705 : c'est 3b m-13, selon le § 6 de l'avis.
- 5E à 5H sont avec 5v.
- `docs/suivi-documentation/` (I, II, III-H, III-M, IV) est mis à jour dans chaque commit, sous le label d'origine, textes retirés cités. Le texte du § 4 de l'avis est dans `IV.md`, `sec:calibration-mc`.

## 2. Textes écrits par `docwriter`

**W1, `sec:segments`, « Exigences de données ».** Relecture : `regulatory`. Le texte de `regulatory-2b` (Q-1) est repris de « Ces trois exigences » à « Elles s'écrivent ainsi ». Remplacé : « Ces trois exigences sont celles de l'outil, non du règlement~; elles sont à la charge de l'entreprise… ». Ajout pour AP m-2 et G m-3 :
> Écarter des années n'a pas le même effet selon la méthode. En primes et en réserve n° 1, la profondeur T est réduite ; en réserve n° 1, une année est un exercice, dont la provision d'ouverture porte encore des sinistres d'années d'accident antérieures : un exercice postérieur au changement de régime peut donc rester mêlé. En réserve n° 2, le triangle est réduit avant d'être fourni, l'outil ne tronquant pas : les conditions de dimension de D(2)(b), (c) et (e) valent pour le triangle réduit, un carré privé de ses premières années d'accident perdant autant d'années de développement, et D(2)(d) s'applique à sa nouvelle première année d'accident (section 14, p. …). Le motif des deux dernières exigences est la cohérence des deux termes du mélange

- Sources relues dans les deux consolidations, textes identiques : art. 19 § 2 b), art. 219 § 1 a), D(2)(b) à (e).
- Un label est ajouté, `sec:troncature-triangle`, comme cible du `\pageref`.

**W2, deux passages.** Relecture : `regulatory`.
- **Couverture non proportionnelle (G m-2)** : « sans que le texte l'exige » devient « sans que l'article 117, paragraphe 3, l'exige ». Ajout (art. 219 § 1 e) ii) relu dans les deux consolidations) :
  > L'article 219, paragraphe 1, point e) ii), demande de son côté de documenter le choix des hypothèses utilisées pour élaborer et ajuster les données, « y compris les ajustements en ce qui concerne les créances de réassurance » : il porte sur les données nettes, seules sur lesquelles la déclaration agit, et ne fixe pas le contenu de cette description.
- **Notice de la directive (#693, G m-4)** :
  > article 109 bis, paragraphes 4 et 5 (acte d'exécution sur les systèmes de péréquation des risques en matière de santé, critères de ces systèmes), et article 110 (remplacement de paramètres exigé par l'autorité de contrôle), cités à la section 1.4. Relue sur EUR-Lex (CELEX 02009L0138-20250117) ; les articles 101, 104, dont le paragraphe 7, 109 bis et 110 ont été comparés à la version consolidée du 30.1.2027, où ils sont identiques.

  Fondé sur `regulatory-2` (§ 1.1 et G-3) et `regulatory-2b` (Q-3). **Je n'ai pas relu la directive**, et le suivi le dit.

**Retouches de concordance** (relecture : `actuary`)
- **W3, `sec:notations`** : « suivent cette option » devient « suivent l'option de séparateur décimal ». Le bloc 5s nomme désormais trois options avant cette phrase.
- **W4, index, `mw_valider_triangle()`** : refus d'une matrice `integer64` illisible. Exécuté, `bit64` non chargé : `ok = FALSE`, motif `integer64`.
- **W5, table de traçabilité** : `.engine_defauts_forme()` et `.engine_valeurs_simples()`.
- **W9, préambule** : `\versiondoc` 5.9 → 5.10 ; `\datedoc` « 31 décembre 2026 » ; `\dateconsultation` inchangée. **Si le PDF n'est pas composé le 31/12, `\datedoc` est à reprendre.**

## 3. § 4 du plan

| Ligne | Sort |
|---|---|
| #691, #689, #692, #693 | tout traité |
| #734 a, b | traité |
| #734 c | traité, sauf **17842-17844** : non ajouté (avis § 5 : `mw:m1a` au plafond, 5l le dit déjà) |
| #734 d | traité ; **6359** (`usp_charger()`) : rien à changer (avis § 5) ; ligne d'index 848 : W4 |
| #677 | traité (`Refs`) |
| #705, #736, part du `.tex` | traité |
| ADR, `CONTEXT.md`, exigences | hors de ma mission (déjà posés, `a29c0ca4`) |

Non retenus, selon le plan et l'avis : citation de l'art. 149 § 1, l. 2970, noms des CSV.

## 4. Écarts aux textes dictés et signalements

- **2b, placement seul** : inséré après la l. 7210 au lieu de 7209. Sinon l'alinéa se collait au paragraphe précédent, sans saut.
- **5e** : 0,359 apparaît maintenant deux fois dans `mw:m3cor` (rubriques 1 et 5). La règle de CONVENTIONS ne vise que les rubriques 6 et 7 : laissé tel quel.
- **6n** : « constat sur des jeux simulés, sans script versionné » n'est pas reproductible depuis le dépôt. Le texte le dit : laissé tel quel.
- Aucun texte dicté ne m'a paru faux.

## 5. Surface d'impact

| Entrée | Suite |
|---|---|
| 1. Fiches et fiches qui les citent | occurrences cherchées dans tout le `.tex` (Dwass, Atkinson, « contredit », bascule, md5, `OutDec`, 8 × 7, C./G./M4, Bartels, profil en γ) ; aucune autre affirmation fausse, hors W3 |
| 2. Tableaux 1 et 2 | aucun changement ; Smirnov : voir § 7 |
| 3. Inventaire, index, traçabilité | 5f, 5p, 5r, 5y, 5A à 5C, W4, W5 ; annexe : aucune mention touchée |
| 4. Décomptes | aucun déplacé (concordance : 34 vérifiés) |
| 5. Synthèse, vérification empirique, bibliographie | 4c à 4f, 6e, 6f, W2 ; synthèse : rien |
| 6. Encadrés | bloc 3 ; encadré du trapèze : label seul |
| 7. Graines, contrôles de données | graines : rien ; `sec:controles` : 5g à 5i, 5z, 5D |

**Chiffres** : ceux des blocs dictés n'ont pas été remesurés par moi ; ils sont ceux de l'avis [V] ou [S].
- Exécutés par moi au moteur `62876914…` : refus d'un décalage de dates `ts`, d'une fréquence 4, d'une matrice 2 × 4 et d'une série `zoo` ; matrice à une ligne et `ts` seule admises ; `TOL_PERIODE_TS` = 1e-05.
- Non exécutés : refus `xts`, `integer64` avec `bit64` chargé.

**Références bibliographiques** : aucune ajoutée ni retirée ; portée de la directive complétée, Atkinson (1981) dit « texte non relu ».

## 6. Contrôles

Faits sur une copie du dépôt pour chacun des 11 états, avant commit, sous `LC_ALL=C.UTF-8` ; chaque `.tex` commité est identique, octet pour octet, à celui contrôlé.

| | Avant | Après (`b03a7e90`) |
|---|---|---|
| `pdflatex` | 3 passes, code 0 | 3 passes, code 0 (11 états) |
| Lignes `!` / `undefined` / `Rerun` | 0 / 0 / 0 | 0 / 0 / 0 |
| `Overfull` | 1 (`\vbox`) | 1 (`\vbox`, 1,28 pt, toléré) |
| `Underfull` | 1 620 | 1 623 |
| Pages | 505 | 509 |
| Table des matières | — | identique, pagination neutralisée |
| `concordance --strict` | 0 écart | 0 écart (relancée aussi sur le dépôt) |
| `controle_doc_nd.R --bloquant` | code 0 | code 0 : 0 motif interdit, 0 violation |
| Remplissage (non bloquant) | un avertissement de plus | 21 avertissements |

- Les `Underfull` en plus apparaissent surtout avec #734 d, dans des cellules étroites d'index.
- #734 d avait d'abord 1 écart de concordance (`OutDec` dans ma retouche W3), corrigé avant tout commit.
- Chaîne : pdfTeX 1.40.25.

**Fiches les plus proches du plafond** (aucune en violation ; « à vérifier » = 3 pages, source sous 10 500 caractères)

| Fiche | Caractères | Verdict |
|---|---|---|
| Durbin-Watson | 10 481 | à vérifier |
| QQ-plot | 10 478 | à vérifier |
| `p-famille` | 10 467 | à vérifier |
| Spearman | 10 442 | à vérifier |
| `mw:m3acc` | 10 350 | à vérifier |
| `mw:m1` | 13 835 sur 14 000 | conforme (exception) |
| `mw:m4gr` | 13 958 sur 15 500 | conforme (exception) |

**Pages regardées au rendu** (60 pages, en planches à basse résolution : mise en page contrôlée, texte non relu mot à mot sur l'image) : 1, 12, 14, 49, 52, 79-81, 105, 115, 116, 120, 121, 123, 124, 155, 157, 158, 162, 180, 186-189, 260, 266, 281, 291-293, 295, 305, 306, 311, 312, 317, 322, 359, 364, 366, 367, 378, 386, 415-417, 420, 421, 424, 425, 438, 439, 446-449, 454, 479, 483, 486. Aucun défaut de composition vu. Quelques pages à retouche courte n'ont pas été ouvertes (par exemple 82, 379, 418, 442).

## 7. Constats hors périmètre (non corrigés)

- Tableau 2, Smirnov : « loi limite […] non calculée » est faux à T ≥ 200 seulement ; la fiche le dit désormais. Critère ADR 0018 : aucun. Déjà relevé par `actuary`.
- Aucune issue proposée.

## 8. À faire relire (règle 9)

- **`actuary-approfondi`, consultation neuve** : les 81 blocs en place, et W3 à W5.
- **`regulatory`** : 7a à 7e, 3, 2b, W1 et W2.

Outils de pose et sorties : `/tmp/claude-0/s/234318470667/scratchpad/dw/` (`mine.txt` pour mes textes, `*.conc`, `*.nd`, `*.res`).
