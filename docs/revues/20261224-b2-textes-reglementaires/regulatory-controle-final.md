# Contrôle de conformité de fin de branche, B2 (PR #680)

Rédigé par l'agent `regulatory` (IA), le 24/12/2026, en lecture seule. État contrôlé : `a63a2db`, diff `9fb02c8..HEAD`.

## 1. Verdict

**Conforme : aucun constat bloquant ni majeur, deux mineurs de rédaction (§ 4).**

- Les écarts de `docwriter` aux textes proposés sont exacts : limite (i) du trapèze, écriture « 30.1.2027 ».
- Dans le `.tex`, le moteur et les ADR, aucune phrase non annotée ne contredit l'acte 2016/467 ni la règle selon la date.
- Critères de #650 à #653 : tous remplis, sauf trois points à finir ou à constater par la session (§ 3).

## 2. Points contrôlés

Lignes du `.tex` à `a63a2db`. « Image » : page ou formule lue au rendu graphique.

| Point | Verdict | Preuve |
|---|---|---|
| **« Version du règlement »** (l. 2548-2570) : règle par date | conforme | Coupure 29.1.2027 / 30.1.2027, égale à `TEXTES_APPLICABLES` (table affichée par R) |
| Avertissement cité entre guillemets | conforme | Même phrase en tête des deux fichiers |
| Articles 149 et 218 à 220, annexe XVII identiques à un caractère près | conforme | Texte recomparé par mes soins : quatre articles égaux ; annexe XVII, un seul écart, le « v » de D(5)(d)(ii) |
| Annexes II et XIV identiques | conforme, non refait ici | Attestation versée, § 4 |
| Articles 117 et 148 différents ; 2026/269, seul acte ajouté | conforme | Listes d'actes : M13 seul en plus ; C1 à C5 inchangés |
| Acte 2016/467, annexe I, point 2), L 85, p. 18, en vigueur le 2.4.2016 | conforme | Image p. 18 ; article 3, p. 17 ; publication le 1.4.2016 |
| **« Version du texte et pagination » de `sec:mw`** (l. 16117-16135) | conforme | Images L 12, p. 277 et 278, et L 85, p. 18 |
| Formule de la MSEP imprimée (l. 16293-16302) | conforme | Terme à terme avec la p. 18 et l'image des consolidations (mêmes octets, `344db4d247a6…`). Recalcul indépendant sur `triangle_mw.csv` : 39 798,03, égal à `mw_msep()` |
| Seule la formule change au paragraphe 5 ; points (a) à (d) identiques | conforme | Images p. 277-278. La phrase d'introduction remplacée est la même qu'en 2015 |
| Aucun marqueur en section D | conforme | Marqueurs de l'annexe XVII (version de 2027) : M1 en B et F, C4 en C, M6 et C2 en F |
| **Borne de σ̂²_j** (l. 16157-16163) : I−i−1 imprimé, I−j−1 lu | conforme | Images : p. 278 et consolidations (`24000777a4e5…`, mêmes octets). Diviseur, f̂_j (D(4)(c)) et S_j (D(5)(b)) : I−j−1 |
| « Transcription littérale, à une borne près » (l. 16108) | conforme | Seule différence de lettre relevée |
| **Liste des anomalies** (l. 3054-3083), pages 75, 96, 142, 143, 275, 278 | conforme | Les six anomalies retrouvées dans le JO L 12 : 117(2)(a) p. 75 ; 149(4) p. 96 ; 218(1)(c)(iv) p. 142 ; 219(1)(c) p. 143 ; C(4)(e) p. 275 ; D(5)(d)(ii) p. 278. Lève une limite de l'attestation |
| « v » parasite, version de 2027 seule | conforme | Présent en 2027 ; absent en 2024 et p. 278 |
| Anomalie de l'article 148(4), 2026/269, p. 29 | conforme | Le deuxième alinéa renvoie au « quatrième alinéa » ; les conditions sont au troisième |
| **Couverture déclarée, CV-8** (l. 2713-2719) | conforme | Lecture « traité commun admis » inchangée ; seule la phrase de description est ajoutée. Le texte (« pour ce segment précis ») ne tranche pas : interprétation déjà décidée |
| Marqueur ▼B des articles 117(3) et 148(3), limité à la version de 2024 (l. 2640-2645) | conforme | En 2027 : M13 sur 117(3) et sur la première phrase de 148(3) |
| B(2)(c), citation et page (l. 2957-2963, m-50) | conforme | Image p. 18, point 1) a) ; mot pour mot. Inversion des renvois de 2015 confirmée p. 272 |
| **Limite (i) du trapèze** (l. 16500-16503) | conforme | Les trois termes sont ceux de l'encadré (l. 16458-16462) et de l'ADR 0005 (r1). Même fond que le point 4 de son annotation du 24/12/2026 |
| **Date « 30.1.2027 »** | conforme | Même date que « 30 janvier 2027 » (article 2 de 2026/269, p. 94) ; aucune ambiguïté |
| **Écarts à la formule de 2015** (l. 20912-20921, #651) | conforme | Recalculé : +49,0, +15,1 et +55,3 % ; −27,0, −43,8 et −22,3 % |
| σ_USP 0,0498 et 0,0507 | conforme | Recalculé : 0,049776 et 0,050715 (c = 0,59 ; σ standard 9 %) |
| « Constat numérique, non résultat général » | conforme | L'écart entre les deux formules vaut Σ_{i<k} Ĉ(i,J)Ĉ(k,J)(Δ_k − Δ_i), de signe non fixé en général |
| **Bibliographie, 2016/467** (m-51) | conforme | Titre, p. 6, annexe I p. 18, article 3 p. 17 : vérifiés sur le PDF |
| **Bibliographie, 2019/981** (m-51) | conforme, portée incomplète (mineur 2) | PDF de l'Office des publications (sha256 `2fa89574…`) : p. 1 ; points 66) et 74) p. 39 ; article 2 p. 40 ; annexes p. 41 et 64 |
| **`R/engine.R`** | conforme | `parse()` identique entre `9fb02c8` et HEAD ; en-tête, section 0, l. 13511-13523 et 14407-14414 exacts |
| **ADR 0005** | conforme | Chaque mention « acte non identifié » ou « pas de pagination » porte un renvoi daté ; annotation finale exacte |
| **ADR 0019, ADR 0022** | conforme | Coupure et réserves exactes ; « consolidé du 14.11.2024, ▼B » reste vrai pour l'article 149 |
| **`CLAUDE.md`, fiche `regulatory`** | conforme | Règle par date, actes et pages exacts |

Autres mentions « version consolidée » du `.tex`, sans date ou datées de 2024 (dont l. 2871, 2917, 11854, 12424, 13098, 16394, 20892, 22587, 22694) : elles visent des passages identiques dans les deux versions et restent vraies.

## 3. Critères d'acceptation

| Issue | Critère | État |
|---|---|---|
| #650 | sha256 du PDF | rempli (`05c52046…7736`) |
| #650 | plus de mention « non identifié » | rempli. Restent des ADR annotés et des pièces historiques (feuille de route, revues, suivi) qui citent le texte retiré |
| #650 | diff de `R/` limité aux commentaires | rempli |
| #650 | références identiques | aucun fichier de `tests/reference/` modifié ; **batterie non lancée par moi** |
| #650 | `Version` 4.1.0, commit propre | rempli (`01246fa`, message conforme) |
| #651 | sens et chiffres ; 0,0507 et 0,0498 ; anomalie listée | rempli. Le visa d'`actuary` (circuit) reste à constater |
| #652 | phrase présente ; lecture inchangée | rempli |
| #653 | consolidation versée, avec adresse, date et sha256 | rempli (message de `6ce8d92` ; `09ed8907…5241` recalculé) |
| #653 | règle par date dans `CLAUDE.md`, les fiches et `engine.R` | rempli. Les mentions restantes de 2024 localisent des lignes ou une transcription |
| #653 | attestation, formules à l'image | rempli, avec les réserves consignées dans l'ADR 0019 |
| #653 | sonde de la fiche `regulatory` | **sans trace dans la PR** (corps et commentaires lus) |

## 4. Constats

**Bloquant : aucun. Majeur : aucun.**

**Mineur 1, l. 2972-2973.** « seule la version consolidée est citée » ne vaut plus : la phrase précédente cite maintenant l'acte publié, L 85, p. 18. La citation reste exacte. Critère ADR 0018 : aucun. Remplacement proposé :

```latex
B(2)(c) et B(2)(d) sont inversés~: seul est cité le texte issu du règlement délégué (UE)~2016/467,
que reprennent les versions consolidées.
```

**Mineur 2, entrée 2019/981.** La portée omet deux effets de l'acte :
- l'article 218, points a) iii) et c) iii), que le document cite sous M6 (l. 2920-2922) ;
- les parties F1 et F2 de l'annexe XVII (point 76) et annexe XI de l'acte).

Rien de faux, aucun calcul concerné. Critère ADR 0018 : aucun. Ajout facultatif après « écarts-types standard)~; » :

```latex
le même acte modifie l'article~218, paragraphe~1, points~a)~iii) et c)~iii), et la partie~F de
l'annexe~XVII, hors du périmètre de l'outil~;
```

Aucune issue proposée. Si ces deux textes sont repris, ils passent avant le commit du PDF.

**Pour la session, hors réglementation** : tracer dans la PR la sonde de la fiche et l'appel de `regulatory` en `high`. Le corps dit encore « Aucune à ce stade » pour les escalades.

## 5. Limites

- **Non vérifié** :
  - les cinq rectificatifs n'ont pas été relus ; je m'appuie sur l'ADR 0005 (relus à l'image) et sur l'absence de marqueur C en section D ;
  - les images des sections B et C n'ont pas été relues ; leur identité vient de l'attestation ;
  - la compilation du `.tex`, le PDF et les batteries de tests n'ont pas été contrôlés.
- **2019/981** : points et pages lus par extraction du texte du PDF, non à l'image. L'ADR 0005 consigne une relecture à l'image du 8/11/2026.
- Je n'ai rien écrit dans le dépôt.
