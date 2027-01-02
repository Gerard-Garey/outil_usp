# Relecture réglementaire de fin de branche : #756, #749, fiche `regulatory`

**Verdicts : les trois objets sont conformes avec réserves. Aucun constat bloquant ou majeur, aucun effet sur un résultat.**

| Objet | Verdict | Réserves |
|---|---|---|
| 1. #756, `sec:segments` | conforme avec réserves | R-1 (mineure, à corriger), R-2 (mineure, facultative) |
| 2. #749, `sec:controles` | conforme avec réserves | R-3 (mineure, à corriger) |
| 3. Fiche `regulatory.md` | conforme avec réserves | R-4, R-5 (mineures) |

R-1 et R-3 touchent la formulation réglementaire du document remis. D'après la consigne de sélectivité (#758), la session ne peut donc pas les écarter seule. Les textes proposés sont **dictés par moi** : une autre consultation doit les relire en place.

## Sources lues

- **JOUE L 12 du 17.1.2015** : p. 94-96 (art. 149), 142-143 (art. 218 et 219), 272-274 (annexe XVII, A à C, paragraphes 1 et 2), en texte. P. 276 et 277 (section D) en rendu graphique.
- **Consolidations du 14.11.2024 et du 30.1.2027** : art. 19, 149 et 219, et annexe XVII B, C et D, paragraphes 1 et 2. Ils y ont le même texte, marqueurs de modification mis à part (comparaison exécutée). Art. 117 et 148 lus dans les deux.
- **Règlement délégué (UE) 2026/269** : points 29) et 39), et date d'application (texte extrait).
- **Règlement d'exécution (UE) 2015/2013** : lu en entier à l'Office des publications, ce jour.
- **Directive 2009/138/CE, art. 109 bis** : consolidation du 17.1.2025, lue ce jour.
- **Non lus** : la loi néerlandaise et les orientations EIOPA-BoS-25/249.

Dépôt non modifié.

---

## Objet 1 : #756, l. 2996-3000

| Élément | Verdict | Source |
|---|---|---|
| D(1), paiements relatifs aux sinistres, par année d'accident et de développement | conforme | p. 276 : « montants de paiements cumulés relatifs aux sinistres […], indiqués séparément pour chaque année d'accident et chaque année de développement des paiements ». Le mot « cumulés » est omis, sans erreur. |
| « aucun texte ne dit comment y répartir les effets du système » | **trop large** | R-1 |
| « peut être incompatible avec les hypothèses de D(2)(h) » | conforme | p. 276-277, points i à iv. La phrase reste une possibilité : elle ne prête rien au texte. |
| « L'outil n'a pas examiné ce point » | **équivoque** | R-1 |
| Justification au titre de l'art. 219, § 1, e), ii) | conforme | p. 143 : « le choix des hypothèses utilisées pour élaborer et ajuster les données […], la documentation requise comprenant […] une justification du choix des hypothèses ». L'application aux effets de la péréquation est une déduction correcte. |
| Cohérence avec l'art. 149 | conforme | L'art. 149, § 2, c), inclut « toute modification résultant du système de péréquation » dans des montants **annuels**, sans ventilation par année de développement. L'annexe XVII ne mentionne pas la péréquation (0 occurrence dans les deux consolidations). |
| Place dans le paragraphe | admissible | Le texte suit logiquement la réduction du triangle. Il éloigne toutefois la phrase suivante de ce qu'elle désigne : R-2. |

### R-1. Négation trop large, et « pas examiné » équivoque
- **Gravité** : mineure. **Critère ADR 0018** : E5, au titre des textes non lus (annotation du 23/12/2026).
- **Emplacement** : `docs/latex/doc_tests_usp.tex`, l. 2996-3000.
- **Texte en place** : « D(1) demande des paiements relatifs aux sinistres, par année d'accident et par année de développement~; aucun texte ne dit comment y répartir les effets du système, et cette répartition peut être incompatible avec les hypothèses de D(2)(h). L'outil n'a pas examiné ce point~: il revient à l'entreprise de justifier la répartition retenue (article~219, paragraphe~1, point~e)~ii)). »
- **Motifs**
  1. « Aucun texte » couvre des textes que le projet n'a pas lus, dont la loi néerlandaise qui organise le système. Le silence n'est établi que pour trois textes : le règlement délégué, l'art. 109 bis et le règlement 2015/2013. L'art. 109 bis, § 5, a), ne parle que de la « période annuelle à laquelle il se rapporte ».
  2. Les tests de la partie III éprouvent D(2)(h) sur le triangle fourni, donc effets compris (même document, l. 6986-6988). « L'outil n'a pas examiné ce point » peut se lire comme le contraire. Ce qui n'a pas été étudié, c'est la question de méthode.
- **Texte proposé** :

> En réserve n\textsuperscript{o}~2, D(1) demande des montants de paiements cumulés relatifs aux sinistres, par année d'accident et par année de développement~; ni le règlement délégué, ni l'article~109~bis de la directive 2009/138/CE, ni le règlement d'exécution (UE)~2015/2013 ne disent comment y répartir les effets du système, et cette répartition peut être incompatible avec les hypothèses de D(2)(h). Cette question n'a pas été étudiée~: les tests de la partie~III éprouvent ces hypothèses sur le triangle fourni, sans les établir. Il revient à l'entreprise de documenter et de justifier la répartition retenue (article~219, paragraphe~1, point~e)~ii)).

### R-2. « Les deux dernières exigences » éloignées de leur énoncé (facultative)
- **Gravité** : mineure, de lecture seulement. **Critère** : aucun.
- **Emplacement** : l. 3000-3001.
- **Texte en place** : « Le motif des deux dernières exigences est la cohérence des deux termes du mélange~: ».
- **Motif** : depuis l'insertion, cette phrase suit D(1), D(2)(h) et l'art. 219, qui sont aussi des exigences. Or elle vise les deuxième et troisième exigences propres à l'outil, énoncées l. 2986-2988.
- **Texte proposé** : « Le motif des deux exigences propres à l'outil (montants après effets du système, flux traités comme dans la mesure de volume) est la cohérence des deux termes du mélange~: ».

---

## Objet 2 : #749, `sec:controles`

| Élément | Verdict | Source |
|---|---|---|
| « que l'entreprise documente (article 219, paragraphe 1, point e)) », l. 6386-6387 | renvoi exact | p. 143 : « les données et le processus de leur élaboration sont pleinement documentés ». Citer le point e) entier, sans sous-point, est juste. |
| « écarter une année est un choix de données » | **incomplet** | R-3 |
| « Le motif invite à supprimer les lignes ou les colonnes… » | conforme au code | `TEXTE_REFUS_LIGNES_MASQUEES` et `MOTIF_COLONNES_MASQUEES` (`R/engine.R`, l. 12501 et 9417) : « supprimer celles qui ne doivent pas etre lues ». |
| « Valeurs invisibles : limites », l. 6394 et suivantes, et passages de `5f251739` | sans objet réglementaire | Aucune disposition citée ni prêtée au règlement. |

### R-3. Écarter une année se justifie aussi, et pas seulement se documente
- **Gravité** : mineure. **Critère ADR 0018** : aucun au sens strict, car la phrase n'est pas fausse. Elle touche cependant la présentation d'une exigence de données (voisin d'E4).
- **Emplacement** : l. 6385-6387.
- **Texte en place** : « Le motif invite à supprimer les lignes ou les colonnes qui ne doivent pas être lues~: écarter une année est un choix de données, que l'entreprise documente (article~219, paragraphe~1, point~e)). »
- **Source omise** : art. 19, § 1, b), rendu applicable par l'art. 219, § 1, a) : « aucune donnée pertinente n'est exclue de ce calcul sans justification ».
- **Motifs**
  - Le document donne les deux exigences ensemble partout ailleurs : l. 2985, 3104-3106, 3125-3128 et 17394-17396. C'est ici, où l'outil **invite** à supprimer, que la justification manque.
  - Une année supprimée dans le fichier n'apparaît ni dans `n_fournies` ni dans la ligne « profondeur » (l. 3115-3128), car l'outil ne la reçoit pas. C'est une déduction du code, non une mesure. Cela renforce le besoin de le dire.
- **Texte proposé** :

> Le motif invite à supprimer les lignes ou les colonnes qui ne doivent pas être lues~: écarter une année est un choix de données, que l'entreprise doit justifier (article~19, paragraphe~1, point~b), rendu applicable par l'article~219, paragraphe~1, point~a)) et documenter (article~219, paragraphe~1, point~e))~; l'outil ne garde pas trace d'une année supprimée dans le fichier.

### Autres renvois réglementaires du diff `ad6dc0b8..9b8472e9`
J'ai cherché les lignes ajoutées contenant « article », « annexe », « règlement », « directive », « provision », « ACPR » ou un point de B, C, D ou G, puis lu le diff en entier.

- **Aucun autre renvoi nouveau** : il n'y a que les deux passages ci-dessus.
- Les sections, formules, barèmes et paramètres réglementaires ne sont pas touchés.
- La phrase « Un montant nul est refusé, n'étant pas strictement positif » décrit une règle de l'outil et ne cite pas le règlement.

---

## Objet 3 : `.claude/agents/regulatory.md`, commit `ee021091`

| Élément | Verdict | Source |
|---|---|---|
| Art. 117, § 3, et 148, § 3, avant le 30.1.2027 | exact | Consolidation du 14.11.2024 : 80 % pour les segments 1, 4 et 5 de l'annexe II, 100 % pour ses autres segments et pour l'annexe XIV. |
| À partir du 30.1.2027 | exact | 2026/269 : « Il est applicable à partir du 30 janvier 2027 ». |
| « paragraphes 3 à 5 », issus de 2026/269 | exact, **incomplet** | Points 29) b) et c), 39) b) et c). Voir R-4. |
| « facteur conditionnel, primes et réserves » | exact | § 3 pour les primes, § 4 et 5 pour la réserve : « s'il existe une telle réassurance non proportionnelle pour ce segment précis ». |
| « déclarations de l'outil qui en dépendent » | exact | Ne les attribue plus au règlement. |
| Art. 149 | exact | p. 94-96, non modifié. |
| 2015/2013, JO L 295 du 12.11.2015, p. 9 | exact | En-tête « L 295/9 » et date relus ce jour ; art. 1er : 2,7 % et 5 %. |
| « non versé à la racine » | exact | Vérifié. |
| « que l'outil applique au segment XIV-1 » | exact | L'acte vise « l'assurance frais médicaux et la réassurance proportionnelle y afférente ». |
| « articles 218-220 et paragraphe 2 des sections B, C et D » | exact, **incomplet** | R-5 |

### R-4. Article 117, § 2, b), et article 148, § 2, b), omis
- **Gravité** : mineure. **Critère** : aucun (fiche d'agent).
- **Emplacement** : l. 29, puce « Textes liés ».
- **Texte en place** : « (paragraphe 3 ; à partir du 30.1.2027, paragraphes 3 à 5 dans leur version issue du règlement délégué (UE) 2026/269, facteur conditionnel, primes et réserves) ».
- **Source** : 2026/269, points 29) a) et 39) a). Le § 2, b), devient « σ(res,s) représente l'écart type du risque de réserve […] tel que visé aux paragraphes 4 et 5 ».
- **Motif** : c'est ce point que vise l'art. 218, § 1, a) iv), pour le paramètre de réserve à remplacer. C'est donc la charnière entre les paragraphes 4 et 5 et le paramètre standard des sections C et D. Le `.tex` en traite aux l. 2849 et 2865-2868.
- **Texte proposé** : « (paragraphe 3 ; à partir du 30.1.2027, paragraphe 2, point b), et paragraphes 3 à 5, dans leur version issue du règlement délégué (UE) 2026/269, facteur conditionnel, primes et réserves) ».

### R-5. Nature des données (paragraphe 1) omise
- **Gravité** : mineure. **Critère** : aucun.
- **Emplacement** : l. 30, puce « Conditions ».
- **Texte en place** : « exigences sur les données (articles 218-220 et paragraphe 2 des sections B, C et D) ».
- **Source** : p. 272, 274 et 276. L'intertitre « Données d'entrée et exigences relatives aux données propres à la méthode » couvre les paragraphes **1 et 2**.
- **Motif** : B(1), C(1) et D(1) définissent x_t, y_t et le triangle. Le rapport `regulatory-2` de cette branche (§ 5.1) signale sur C(1)(a) un écart G-1 du 26/12, soldé depuis. L'art. 19, appliqué par renvoi, n'est pas nommé non plus.
- **Texte proposé** : « exigences sur les données (articles 218-220, article 19 par renvoi de l'article 219, paragraphe 1, point a), et paragraphes 1 et 2 des sections B, C et D) ».

---

## Suites proposées

- **R-1, R-2 et R-3** : une seule reprise de `docwriter`, bornée à ces trois passages et relue sur son diff par une autre consultation. Pour R-1, `actuary` doit confirmer la phrase sur les tests de la partie III.
- **R-4 et R-5** : correction par la session (`claude:`), relue de même. Elles peuvent aussi être écartées comme mineurs sans critère.
- **Aucune issue proposée** : pas d'écart entre le moteur et le règlement, ni de question d'interprétation à trancher.

Fichiers : `/home/user/outil_usp/docs/latex/doc_tests_usp.tex` (l. 2996-3001, 6385-6387), `/home/user/outil_usp/.claude/agents/regulatory.md` (l. 29-30).
