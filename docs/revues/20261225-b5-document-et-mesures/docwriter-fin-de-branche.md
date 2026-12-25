*Rédigé par l'agent `docwriter` (IA), le 25/12/2026, branche `claude/document-et-mesures` (B5). Refs #664, #665, #666, #667, #668, #672. Rien n'est commité.*

# Passage de fin de branche de `docwriter`, B5

## 1. Résultat

- Les 117 remplacements, K1 à K8c et les sept textes d'`actuary-4` sont appliqués par script, chaque ancien texte étant unique. L'ordre prescrit et l'ordre par issue donnent le même `.tex`.
- `\versiondoc` 5.5 → 5.6 ; `\datedoc` portait déjà « 25~décembre 2026 » (inchangé) ; `\dateconsultation` inchangé.
- Suivi : une entrée par `\label` touché et par issue (`I`, `II`, `III-H`, `III-M`, `IV`, `annexe`). Index de `README.md` : aucun ajout, tous les labels y étaient. Inventaire : 116 notices.
- État final : 494 pages, 0 erreur, 0 renvoi indéfini, les deux contrôles à 0.
- PDF versionné non touché : compilations faites dans des copies.

## 2. Correctifs

Répertoire `/tmp/claude-0/s/703221029068/scratchpad/docwriter/`. Appliqués à la suite par `git apply` sur `5aa8ccd` dans une copie, ils donnent l'arbre de travail à l'octet près (`cmp` des huit fichiers et des deux diffs).

| Fichier | Contenu | Pages | `controle_doc_nd.R --bloquant` | `concordance --strict` |
|---|---|---|---|---|
| (base) | | 490 | 0 | 0 |
| `01-664.patch` | 19 V, 12 K, T664-K8b, version | 492 | 0 | 0 |
| `02-666.patch` | G1 | 492 | 0 | 0 |
| `03-668.patch` | 70 textes, m-29c, inventaire | 492 | 0 | 0 |
| `04-672.patch` | 26 textes | 493 | 0 | 0 |
| `05-665.patch` | T665-1 à 3 | 493 | 0 | 0 |
| `06-667.patch` | T667-1 à 3 | 494 | 0 | 0 |

**Un dépassement transitoire, supprimé** : après #668 seul, `fiche:qqnorm` faisait 10 505 caractères sur 3 pages (C25), pour 10 500. m-29c, retouche de forme de la même fiche, est passé de #672 à #668. À dire dans le message du commit #668.

## 3. Écarts aux textes fournis (six)

| Lieu | Texte fourni | Texte appliqué | Raison |
|---|---|---|---|
| `sec:biblio`, P1 (#668) | « Les autres références […] n'ont pas été relues sur le texte intégral~: » | ajout : « , hors les textes réglementaires et de supervision, dont l'entrée dit la version relue, et les sources secondaires désignées comme telles~: » | la phrase contredisait les entrées « Relue sur EUR-Lex », « Relus sur Légifrance » de la même section. **Touche à la portée : à valider par `actuary`** |
| `sec:boot-mw`, T665-1 (#665) | « où la colonne $J-1$ garde la valeur de la règle de minimum » | « où la variance de la colonne $J-1$ qui entre dans la MSEP reste celle de la règle de minimum » | l'alinéa précédent dit que `sigma_boot` est simulé avec l'estimateur direct ; seule la MSEP* lit la règle |
| `sec:annexe-flux`, m-57d (#672) | « pour les deux méthodes » | « pour les trois méthodes » | accord avec m-57c |
| `fiche:shapiro-francia`, rubrique 6 (#672) | non traité | « traduction numérique exacte du QQ-plot » → « traduction numérique du QQ-plot, exacte à $T \le 10$ » | contredisait m-29d |
| `sec:verif` (#672) | non traité | égalité de W′ et du carré du coefficient : « à $T = 8$ » ajouté | fausse au-delà de T = 10 |
| découpage | m-29c dans #672 | m-29c dans #668 | § 2 |

## 4. Signalements de fond, non corrigés

1. **Réserve n° 1, exactitude dite ailleurs sans réserve.** `sec:t8` énumère Spearman et Smirnov parmi les lois « exactes à $T$ fini pour toute loi de la famille réglementaire à $\pi_t$ constant » ; la réserve ne vient que deux alinéas plus bas. Même silence au tableau 1 (Smirnov, Pitman) et au tableau 2 (Smirnov, « partition fixée par les $x_t$ »), alors que Spearman ratio / volume et Pitman (tableau 2) l'ont reçue. Rien n'est faux si V4 est lu ; l'asymétrie se voit. Proposition : « (volumes fixés~; réserve n° 1~: section~\ref{sec:t8}) » dans ces quatre endroits. Pour `actuary`.
2. **Royston (1995)** est désormais nommé par le `.tex` (C19, P34), sans notice. Selon la règle appliquée à Stevens (1939) et à Royston (1983), il compterait : 117 au lieu de 116. Je l'ai mis hors compte, avec la raison, et gardé 116. Pour `actuary`.
3. **Tableau 1, Breusch–Pagan 1979** : « convergence lente » reste affirmé sans source, alors que la ligne de Koenker dit « vitesse de convergence non établie ». Même famille que CV-21, hors des 117 textes. Aussi `fiche:ljung-box`, rubrique 3 : « corrige le biais de $Q_{\mathrm{BP}}$ à $T$ fini », sans source. Critère ADR 0018 : au plus « affirmation fausse ou contenu prêté », portée faible ; à trier.
4. **`docs/latex/CONVENTIONS.md`**, exception de `mw:m1d` : le motif cite « mesure : 12 479 caractères » ; la fiche en fait 12 687 (budget 12 800, tenu). D'autres mesures de ce tableau avaient déjà dérivé. Non modifié.
5. Déjà signalés par les rapports, hors de mon périmètre : sous-titre H4 de `R/display_helpers.R` (l. 157, E4) ; commentaire de `R/engine.R` (l. 16681-16682).

Cherché et non trouvé : « n'est mesuré par rien », « niveau non mesuré » du trapèze dégénéré, indépendance posée pour les deux méthodes, vie du dépôt (liste A : 0). Les « volumes fixés » restants décrivent des protocoles de mesure, le modèle auxiliaire ou des passages déjà qualifiés.

## 5. Mesures refaites

| Affirmation | Moyen | Résultat |
|---|---|---|
| 23 statistiques sur 32 ne lisent pas les volumes à π constant (V4) | `.stats_bootstrapables()`, 200 séries de volumes | 9 varient, 23 non (écart ≤ 10⁻¹⁴) |
| W′ = carré du coefficient à T ≤ 10 (m-29) | `test_shapiro_francia()` contre `cor(qqnorm())²` | 0 à T = 8 et 10 ; 0,003 à 0,004 à 11, 12, 20 |
| Grubbs, cinq graines (G1) | `binom.test()` sur les comptes du tableau | 0,09987 ; [0,09644 ; 0,10337] |
| McNemar (m-14) | calcul binomial exact | 0,779 (indépendance), 0,864 (corrélation 0,2) |
| Borne basse de M1 (m-14) | `binom.test(168, 300)` | 0,5018 |
| p de 0,0201, 0,0259, 0,0444 (m-14) | tableaux `issue379` | conformes |
| Tableau `issue470` = `issue448` (m-1) | `diff` | en-tête et durée seuls |
| Taux et intervalles de T667-1 | tableaux T2 à T5 de la sortie | conformes |
| Seuil de 500 tirages, appel d'`engine_valider_declarations()` avant l'aiguillage | lecture de `R/engine.R` | conformes |
| Réduction exacte du trapèze (T665-1) | `tests/unitaires/test_merz_wuthrich_trapeze.R` | 166 ok, 0 échec |

Repris des rapports, non refaits : 918 / 582 / 254 sur 999 et 2,46·10⁻¹⁰ (m-2), citations du JOUE (contrôle de `regulatory`), recompte du bilan de l'inventaire ligne par ligne (seule l'arithmétique des mouvements est vérifiée).

## 6. Cases de #672

Fermées ici : m-1, m-2 (a, b), m-3, m-4 (a, b), m-5, m-10 (et `mw:m3dw`), m-11, m-12, m-13, m-14, m-16, m-29 (a à d, plus deux passages, § 3), m-30 (a, b), m-34, m-37 (a, b), m-57 (a à d). Portés par d'autres commits : m-33, m-35, m-36 (#668) ; m-6 (#665) ; m-29c (#668).

## 7. Surface d'impact

1. Fiches et renvois : traités ; tous les passages citant les notions modifiées recherchés par motif.
2. Tableaux 1 et 2 : modifiés (V17, V18, C1, C2, C7, C8, C13, C14, C21) ; reste le signalement 1.
3. Inventaire et index : m-11, m-12, m-57 ; aucune fonction ajoutée.
4. Décomptes : 116 (inventaire), 23 et 32, 26 couples, 100 décisions.
5. Synthèse : V19, C6, P1 à P34.
6. Encadrés de portée : H3, H4 et rappel final.
7. Sections transverses : graines et contrôles des données non concernés.

## 8. Compilation finale

pdfTeX 1.40.25 (TeX Live 2023/Debian) ; 3 passes, code 0 à chacune ; `!` : 0 ; `undefined` : 0 ; `Rerun to get` : 0 ; `Overfull` : 1 (vertical, 1,28 pt, présent à la base, toléré) ; `Underfull` : 1 564 (1 559 à la base, texte ajouté) ; 494 pages (490) ; table des matières identique, pagination neutralisée. Figure `fig:archi` (p. 10) et règle de lecture (p. 348) regardées.

Marges : `fiche:qqnorm` 10 479 / 10 500 ; `fiche:suites-ratios-bruts` 10 496 / 10 500 ; `fiche:spearman` 10 496 / 10 500 ; `fiche:student-pente` 12 994 / 13 000 ; `mw:m1d` 12 687 / 12 800 ; `mw:m1id` 3 pages, sans marge de pagination.
