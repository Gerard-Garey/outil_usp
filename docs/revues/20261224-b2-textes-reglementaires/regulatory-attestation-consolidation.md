# Attestation : consolidations du règlement délégué (UE) 2015/35 du 14.11.2024 et du 30.1.2027 (#653)

Rédigé par l'agent `regulatory` (IA), le 24/12/2026, en lecture seule. Le `.tex` et le moteur sont cités dans leur état au commit `d6860c6` (numéros de ligne compris). `R/engine.R` a changé depuis (`7036ff9`). Je n'ai pas relu ce diff en entier.

## 1. Conclusion

- **Aucune différence de fond dans les passages employés par l'outil, hors articles 117 et 148.** Les articles 218, 219, 220 et 149, les annexes II et XIV et l'annexe XVII, sections A à G, sont identiques, formules comprises. Une seule coquille : un « v » parasite en D(5)(d)(ii) dans le texte de 2027.
- **32 écarts-types sur 32** égaux à `ANNEXE_II` et `ANNEXE_XIV`, dans les deux versions.
- **Les articles 117 et 148 de 2027 rendent le fond des points 29) et 39)** du règlement délégué (UE) 2026/269. Deux écarts de présentation, sans effet sur le sens (§ 5).
- **Le moteur fait ce que prescrivent les deux textes.** Deux lectures restent des interprétations déjà tranchées : traité commun (CV-8), et couverture pour développements défavorables (CDD) qualifiante refusée.
- **Trois autres articles cités par le `.tex` changent en 2027 : 31, 210 et 211.** Aucun calcul n'en dépend.
- **La phrase « l'acte correcteur n'est pas identifié » est fausse.** L'image de la MSEP du texte consolidé est celle du JO L 85 du 1.4.2016, p. 18.

## 2. Pièces

| Pièce | SHA-256 |
|---|---|
| Consolidation 14.11.2024 (02015R0035, 010.001) | `f9a73f4409a91880494f0ddc19b4708d154dcf6b4cb2c86820da6fcc5abcef8e` |
| Consolidation 30.1.2027 (02015R0035, 011.001) | `09ed8907a2a97cde8070600bfa28d4dfda271135f062d21d84ef70db39565241` |
| `Règlement délégué 2016-467.pdf` | `05c520462026a15edca0a88eeb4e1e7b3e77a5c12d6ddd38da7ce090e0147736` |
| `Règlement délégué 2026-269.pdf` | `ebe0968a62c2340d05829be64487057afbfbdc6f71a15e8564fae1d5ab1f4127` |
| `Règlement délégué.pdf` (JO L 12) | `bdd6c697f1c73da9e44f68152f3efde0d92f44c3b3b8db66e2ae9b8603d77aac` |

Le sha256 de 2016/467 commence et finit comme celui que donne la fiche CV-2 (`05c52046…7736`).

## 3. Méthode

1. **Texte.** Chaque xhtml est découpé en blocs, puis en articles, annexes et sections. Seuls les blancs sont normalisés. Les marqueurs (▼M, ▼B) sont comparés avec le texte.
2. **Structure.** Seconde comparaison sur les balises, avec classes (indices, exposants, italiques) et fusions de cellules. Les identifiants et les liens sont écartés.
3. **Images.** SHA-256 des octets décodés, dans l'ordre du texte.
4. **Lecture au rendu.** Planches des sections B, C et D (MSEP, σ̂²_j, f̂_j, σ_USP) ; les trois images nouvelles des articles 117 et 148 ; JO L 12, p. 277-278 ; JO L 85, p. 18 ; 2026/269, p. 25 et 29.
5. **Garde contre l'extraction vide.** 31 721 et 307 918 blocs, 233 et 308 images, aucune image vide. Chaque passage principal dépasse 600 caractères.
6. **Cas négatifs.** Trois altérations du fichier de 2027, chacune vue, et seulement dans sa section :
   - « 17,2 % » changé en « 17,3 % » (annexe II) ;
   - « cinq années » changé en « six années » (section D) ;
   - un caractère de l'image de la MSEP changé.
7. **Incident corrigé.** Un premier filtre des marqueurs masquait du texte placé après un marqueur. Il a été remplacé et la comparaison refaite. Le tableau ci-dessous vient de la comparaison sans filtre.
8. **Citations.** Les 642 passages entre guillemets du `.tex` ont été cherchés dans les deux textes. Aucun n'est présent en 2024 et absent en 2027. Deux ne sont qu'en 2027 : ceux de l'article 117(3) modifié.

## 4. Passage par passage

« Identique » : même texte, mêmes marqueurs, mêmes octets d'image.

| Passage | Verdict | Images 2024 / 2027 |
|---|---|---|
| Art. 218, 219, 220 | **identique** | 0 / 0 |
| Art. 149 | **identique** | 2 / 2 |
| Art. 116, 147 | **identique** | 3 / 3 chacun |
| Art. 19, 209, 338, 356 | **identique** | 0 / 0 |
| Annexe I (A à E) | **identique** | 0 / 0 |
| Annexes II et XIV | **identique**, sous ▼M6 dans les deux | 0 / 0 |
| Annexe XVII, A | **identique** | 0 / 0 |
| Annexe XVII, B | **identique** (marqueurs M1) | 18 / 18 |
| Annexe XVII, C | **identique** (marqueur C4) | 18 / 18 |
| Annexe XVII, D | **différent d'un caractère** : « v » parasite devant σ̂²_j, D(5)(d)(ii), 2027 | 15 / 15 |
| Annexe XVII, E | **identique** | 11 / 11 |
| Annexe XVII, F1, F2 | **identique** | 12 / 12 ; 11 / 11 |
| Annexe XVII, G | **identique** | 0 / 0 |
| Annexe XVIII, A à E (D(2)(d) citée) | **identique** | 7 / 7 |
| Annexe XVIII, F (non citée) | texte identique, un ▼M13 ajouté en fin | 1 / 1 |
| **Art. 117** | **différent** : § 2 b), § 3, §§ 4 et 5 ajoutés | 2 / 5 |
| **Art. 148** | **différent** : § 2 b), § 3 première phrase, §§ 4 et 5 ajoutés | 2 / 6 |
| **Art. 31** | **différent** : § 4, seconde phrase (projections de dépenses) | 0 / 0 |
| **Art. 210** | **différent** : § 3 bis et § 6 ajoutés | 0 / 0 |
| **Art. 211** | **différent** : § 1 (« 2 à 7 »), § 2 bis et § 7 ajoutés | 0 / 0 |

- **Images** : les 85 images de l'annexe XVII (63 distinctes) ont les mêmes octets dans le même ordre. 41 sont seulement affichées à une autre taille.
- **Liste des articles** : elle vient d'une recherche dans le `.tex` et `R/engine.R`. Les autres articles cités (101, 104(7), 109 bis, art. 16 du règlement 1094/2010, règlements d'exécution) sont ceux d'autres actes.
- **Effet des articles changés** :
  - l'article 31 n'est cité que comme objet de la question 2580 de l'AEAPP ;
  - les articles 209 à 211 fondent la mention « prise en compte comme technique d'atténuation du risque » (l. 2703-2708). Le renvoi reste exact ; les conditions de reconnaissance sont complétées à partir du 30.1.2027.

**Écarts-types**, dans les deux versions (primes / réserve, en %) :

- **Annexe II**, segments 1 à 12 : 10/9, 8/8, 15/11, 8/10, 14/11, 19/17,2, 8,3/5,5, 6,4/22, 13/20, 17/20, 17/20, 17/20. 24 sur 24 égaux au moteur.
- **Annexe XIV**, segments 1 à 4 : 5/5,7, 8,5/14, 9,6/11, 17/17. 8 sur 8.

**Formules lues au rendu (vérifié)**

- **MSEP** : Σᵢ Ĉ²(i,J)·(Q̂/C + Q̂/S + Σⱼ…) + 2·Σᵢ Σ_{k=i+1} Ĉ(i,J)Ĉ(k,J)·(Q̂/S + Σⱼ…). C'est celle de `mw_msep()`.
- **Même formule au JO** : l'image extraite du JO L 85, p. 18, a la même taille (2519 × 216). Six pixels seulement diffèrent de plus de 64 niveaux, écart maximal 75.
- **σ̂²_j** : diviseur I − j − 1, borne imprimée I − i − 1 ; seconde ligne min(σ̂²_{J−2}, σ̂²_{J−3}, σ̂⁴_{J−2}/σ̂²_{J−3}), pour j = J − 1.
- **B(4) à B(6), C(4) à C(6), G** : conformes aux formules imprimées dans le `.tex` et à `CRED_LONG` / `CRED_COURT`.

## 5. Articles 117 et 148 : fidélité au JO et usage par le moteur

**Fidélité (vérifié)**. Six dispositions comparées au PDF, p. 25-26 et 29-30 : § 2 b), § 3 et §§ 4-5 de chaque article. Le texte est le même. Deux écarts de présentation :

1. Dans l'image de la fraction d'Adjust(NP,s), les points de multiplication du JO manquent (« V 3 σ » pour « V · 3 · σ »). La juxtaposition garde le sens.
2. À l'article 148(5), le JO sépare les deux arguments du min par « ; », la consolidation par « , ».

Le JO fait foi : pour la formule d'Adjust(NP,s), citer la p. 25 ou 29.

**Moteur** (`engine_valider_declarations()` exécutée à `d6860c6`, 40 cas)

| Texte | Date de référence | Moteur | Verdict |
|---|---|---|---|
| Art. 117(3) d'origine : 80 % aux segments 1, 4, 5 | 29.1.2027, nettes | 0,8 sans condition | **conforme** |
| Art. 117(3) modifié : 80 % « s'il existe… », 100 % sinon | 30.1.2027, nettes | `TRUE` : 0,8 ; `FALSE` : 1 ; absente : refus motivé | **conforme** |
| Autres segments de l'annexe II : 100 % | les deux | 1 (exécuté sur II-2) | **conforme** |
| Art. 148(3) : 100 % par défaut, phrase maintenue | 30.1.2027 | 1 (exécuté sur XIV-3) | **conforme** |
| Art. 117(4), 148(4) : autre réassurance NP, 100 % | 30.1.2027, réserve | `cdd_qualifiante = FALSE` : σ de l'annexe | **conforme** |
| Art. 117(4)-(5), 148(4)-(5) : CDD qualifiante | 30.1.2027, réserve | refus motivé, hors domaine | **interprétation** déjà tranchée (D-S3-4) |
| « pour ce segment précis » | 30.1.2027 | un traité commun suffit | **interprétation** déjà tranchée (CV-8) |

**Pour CV-8.** Le considérant 19 de 2026/269 (p. 5) motive la réforme par la réassurance non proportionnelle que la formule standard ne prend « pas dûment » en compte. Il ne dit rien d'une couverture commune à plusieurs segments : la question n'y est pas tranchée.

## 6. Réponses

**(a) Marqueur en D(5) ? Non.** Ni la version de 2024 ni celle de 2027 ne porte de marqueur dans la section D. L'omission de M1 y persiste, alors que ce même acte est marqué en B(2)(c) et (d).

**(b) Borne de σ̂²_j ? Oui, toujours I − i − 1.**
- L'image a les mêmes octets dans les deux versions (`24000777a4e5…`). Le JO L 12, p. 278, montre la même borne.
- Mesure : la lettre s'arrête à la ligne 50 de l'image, comme le « I » et le « 1 ». Le « j » du diviseur descend à la ligne 156, alors que ses voisins s'arrêtent à 144.
- f̂_j (D(4)(c)) et S_j (D(5)(b)) impriment bien I − j − 1.

**(c) Autres actes ou rectificatifs ?**
- Un seul acte de plus : **M13**, règlement délégué (UE) 2026/269. Les cinq rectificatifs C1 à C5 sont les mêmes.
- Parmi les passages cités, M13 touche les articles 31, 117, 148, 210 et 211 (points 6), 29), 39), 70) et 71)). Il ne vise ni les articles 149 et 218 à 220, ni les annexes I, II, XIV, XVII et XVIII.
- L'article 2 (p. 94) fixe l'application au 30.1.2027, sans disposition transitoire.

**(d) Phrases du `.tex` sous la consolidation de 2027**

| Phrase | Verdict |
|---|---|
| L. 2562-2566, articles 117 et 148 lus au JO | vraie pour la version de 2024 ; **à compléter** : la consolidation de 2027 les intègre |
| « cet acte ne modifie ni les articles 218 à 220, ni les annexes II, XIV et XVII » | **vraie** |
| L. 2549, une seule référence de lecture (14.11.2024) | **périmée** par la règle selon la date |
| L. 2554-2556, formule différente de 2015, sans marqueur | **vraie** dans les deux versions |
| L. 2556, « l'acte correcteur n'est pas identifié » | **fausse** (CV-2) |
| Aucun des cinq rectificatifs ne porte sur la section D | **vraie** |
| L. 3046-3063, cinq anomalies : C(4)(e) ; 117(2)(a) ; 218(1)(c)(iv) ; 219(1)(c) « 2009/13/CE » ; 149(4), second alinéa | **toutes présentes** en 2027 |
| L. 3063-3067, article 148(4) « quatrième alinéa » | **vraie**, reprise telle quelle en 2027 |
| Liste des anomalies complète | **non** : manquent la borne de D(5)(d)(ii) (deux versions et JO) et le « v » parasite (2027 seule) |
| L. 2634-2637, marqueur ▼B des articles 117(3) et 148(3) | vraie en 2024 seulement ; en 2027, le 117(3) et la première phrase du 148(3) portent M13 |

Les autres mentions « version consolidée du 14 novembre 2024 » (l. 4071, 5354, 6304, 10857, 16373) visent des passages identiques en 2027. Elles restent exactes.

## 7. Limites

- **Vérifié** : tout ce qui précède, sauf ce qui suit.
- **Non vérifié** :
  - les formules des sections E, F1 et F2 et de l'annexe XVIII sont attestées par leurs octets, non relues au rendu ;
  - les anomalies n'ont pas été relues dans le JO de 2015, sauf celle de D(5) ;
  - les versions en d'autres langues, et l'existence d'un acte ou rectificatif publié après la génération du fichier de 2027 (14.8.2026) ;
  - les citations du `.tex` ont été cherchées, non relues une à une.
- **Hypothèse** : le « v » parasite est une coquille de conversion. Il est absent du JO L 12, p. 278, et de la version de 2024.
- Aucune des deux consolidations n'a d'effet juridique propre.

## 8. Textes proposés pour `docwriter`

Limités au texte réglementaire, à mettre au format de `docs/latex/CONVENTIONS.md`.

**T1 (#650, #653), l. 2547-2566, à substituer**

```latex
\emph{Version du règlement retenue par l'outil.} L'outil lit le règlement délégué (UE)~2015/35
dans une version consolidée, référence de lecture qui dépend de la date de référence du calcul~:
celle du 14~novembre 2024 jusqu'au 29.1.2027, celle du 30~janvier 2027 à partir du 30.1.2027.
Aucune n'a d'effet juridique propre~: l'avertissement qui les ouvre précise que le texte
«~constitue seulement un outil de documentation et n'a aucun effet juridique~», les versions qui
font foi étant celles publiées au \emph{Journal officiel de l'Union européenne}. Les articles~149
et~218 à~220 et les annexes~II, XIV et~XVII, formules comprises, y sont identiques, à un caractère
parasite près (anomalies rédactionnelles, ci-dessous)~; les articles~117 et~148 diffèrent, la
version du 30~janvier 2027 intégrant le règlement délégué (UE)~2026/269, seul acte modificatif
qu'elle ajoute. Cet acte ne modifie ni les articles~149 et~218 à~220, ni les annexes~II, XIV
et~XVII~; ses dispositions sont citées dans le texte publié au \emph{Journal officiel}
(paragraphe «~Date de référence du calcul et texte applicable~», ci-dessous). La formule de la
MSEP, en tête de l'annexe~XVII, section~D, paragraphe~5, n'est plus celle publiée en 2015~: elle
a été remplacée par le règlement délégué (UE)~2016/467 de la Commission du 30~septembre 2015,
annexe~I, point~2) (\emph{Journal officiel de l'Union européenne}, L~85 du
1\textsuperscript{er}~avril 2016, p.~18), en vigueur depuis le 2~avril 2016~; les deux versions
consolidées impriment cette formule sans porter en regard le marqueur de l'acte. L'outil applique
cette formule (§\ref{sec:mw}), [suite inchangée : « identiquement égal(e) à l'erreur... »]
```

**T2 (#653), l. 2634-2637.** Après « $\blacktriangledown$\,B » (deux occurrences), préciser « dans la version consolidée du 14~novembre 2024 ».

**T3 (#652, CV-8), après « sans que le texte la tranche. » (l. 2711)**

```latex
L'entreprise décrit donc dans son dossier la couverture qu'elle déclare~: propre à ce segment, ou
commune à plusieurs segments, et dans ce cas lesquels. L'outil ne recueille ni ne contrôle cette
description.
```

**T4 (m-50), l. 2950-2951.** Remplacer « L~85 du 1er~avril 2016, p.~6 » par « L~85 du 1\textsuperscript{er}~avril 2016, annexe~I, point~1), p.~18 ».

**T5 (#651, CV-6 ; #653), l. 3046-3048 et fin de liste.** Chapeau : « relevées sur les versions consolidées du 14~novembre 2024 et du 30~janvier 2027 » ; ajouter 278 aux pages citées. Ajouter à la liste :

```latex
l'annexe~XVII, section~D, paragraphe~5, point~d)~ii), première ligne, imprime $I-i-1$ la borne
supérieure de la somme sur~$i$ qui définit $\hat\sigma_j^2$, lue $I-j-1$ (§\ref{sec:mw})~;
```

Après l'anomalie de l'article 148(4) :

```latex
La version consolidée du 30~janvier 2027 imprime en outre, au même point~d)~ii), un «~v~»
parasite devant $\hat\sigma_j^2$, absent du \emph{Journal officiel} et sans portée.
```

**T6 (#651), l. 16093-16096.** Remplacer « sont la transcription littérale […] à~5, sous leur forme imprimée » par « transcrivent l'annexe~XVII, section~D, paragraphes~3 à~5, sous leur \emph{forme imprimée}, à une borne près, signalée à la formule de $\hat\sigma_j^2$, ».

**T7 (#650, #653), l. 16102-16123, à substituer**

```latex
\emph{Version du texte et pagination.} Les formules sont celles de la section~D dans les versions
consolidées du 14~novembre 2024 et du 30~janvier 2027 (section~\ref{sec:segments}), dont les
images de formules sont les mêmes. Les paragraphes~1 à~4 sont identiques dans la version d'origine
(\emph{Journal officiel}, L~12 du 17~janvier 2015, p.~276--277). Au paragraphe~5 (p.~277--278),
seule la formule de la MSEP a changé~: celle de la p.~277 a été remplacée par le règlement délégué
(UE)~2016/467, annexe~I, point~2) (\emph{Journal officiel}, L~85 du 1\textsuperscript{er}~avril
2016, p.~18), en vigueur depuis le 2~avril 2016. C'est la formule de cette p.~18 qui est
reproduite ci-dessous et qu'implémente \code{mw\_msep()}~; un relecteur doit s'y reporter, et non
à la p.~277. Les versions consolidées impriment la formule remplacée sans marqueur dans la
section~D. Les définitions de $S_j$, $S'_j$, $\hat Q_j$ et $\hat\sigma_j^2$, règle de minimum
comprise (points~(b) à~(d), p.~277--278), sont inchangées depuis 2015.
```

**T8 (#651, CV-6), après la règle de minimum (l. 16142)**

```latex
\emph{Borne imprimée.} Le texte imprime $I-i-1$, et non $I-j-1$, la borne supérieure de la somme
qui définit $\hat\sigma_j^2$ pour $j = 0,\dots,J-2$, dans la version d'origine
(\emph{Journal officiel}, L~12, p.~278) comme dans les deux versions consolidées. L'outil lit
$I-j-1$, pour deux raisons~: la borne d'une somme sur~$i$ ne peut dépendre de~$i$~; $I-j-1$ est le
diviseur de la même formule et la borne imprimée des sommes qui définissent $\hat f_j$
(paragraphe~4, point~c)) et $S_j$ (paragraphe~5, point~b)).
```

**T9 (#650), l. 16478-16481, limite (i) du trapèze**

```latex
(i)~La formule de la MSEP est celle de D(5), publiée au \emph{Journal officiel} (règlement délégué
(UE)~2016/467, L~85 du 1\textsuperscript{er}~avril 2016, p.~18). D(2)(e) admet $I > J$, mais D(5)
ne dit pas ce que valent $\hat Q_{I-i}$ et $S_{I-i}$ pour les années $i \le I-J$~: la restriction
des sommes est une convention de l'outil. La formule de 2015, remplacée, ne s'y étend pas
(ci-dessus).
```

**T10 (#651, CV-5), l. 20890-20892.** Recalculé sur `triangle_mw.csv` : MSEP 39 798,03 (appliquée) et 45 811,17 (2015), soit +15,1 % ; σ_USP 0,049776 et 0,050715.

```latex
Sur les trois triangles, le libellé publié en 2015 s'écarte de $+49$, $+15$ et $+55~\%$ de
\code{msep\_matrice}, et de $-27$, $-44$ et $-22~\%$ une transcription fautive de la formule de
D(5), qui omet les termes diagonaux $\hat C(i,J)^2\,\Delta_i$ et le facteur~2, recalculés
localement~: la vérification détecte ces deux erreurs. Sur le triangle de contrôle (segment~1 de
l'annexe~II, $c = 0{,}59$), $\sigma_{\mathrm{USP}}$ vaut $0{,}0498$ avec la formule appliquée et
$0{,}0507$ avec celle de 2015~: la formule en vigueur, fixée par le règlement délégué
(UE)~2016/467 (§\ref{sec:mw}), donne sur ces trois triangles une MSEP plus faible que celle
de 2015.
```

**T11 (m-51), bibliographie, après l'entrée 2015/35.** Dans l'entrée 2015/35, citer les deux versions consolidées et leur date d'emploi. Le titre de 2019/981 a été relevé le 24/12/2026 à 07:27 UTC sur l'Office des publications (CELEX 32019R0981, HTTP 200, sha256 `95149e14bf79acd046a0231bf567ba63a6dc7ab18656e4298f959c884919ad9e`).

```latex
\item Règlement délégué (UE)~2016/467 de la Commission du 30~septembre 2015 modifiant le
règlement délégué (UE)~2015/35 en ce qui concerne le calcul des exigences réglementaires de
capital pour plusieurs catégories d'actifs détenus par les entreprises d'assurance et de
réassurance, \emph{Journal officiel de l'Union européenne}, L~85 du 1.4.2016, p.~6.
\emph{Portée.} Annexe~I, p.~18~: point~1) (annexe~XVII, B(2)(c) et chapeau de B(2)(d)) et point~2)
(formule de la MSEP de D(5), appliquée par l'outil)~; article~3 (entrée en vigueur le jour suivant
la publication). Relu sur le \emph{Journal officiel}, formule en rendu graphique.

\item Règlement délégué (UE)~2019/981 de la Commission du 8~mars 2019 modifiant le règlement
délégué (UE)~2015/35 complétant la directive 2009/138/CE du Parlement européen et du Conseil sur
l'accès aux activités de l'assurance et de la réassurance et leur exercice (solvabilité~II),
\emph{Journal officiel de l'Union européenne}, L~161 du 18.6.2019, p.~1.
\emph{Portée.} Article~1\textsuperscript{er}, points~66) et~74), et annexes~I et~IX (annexes~II
et~XIV remplacées~: écarts-types standard)~; article~2 (application de ces points à partir du
1\textsuperscript{er}~janvier 2020)~; fonde le texte applicable «~2019/981~».
```

Pour 2019/981, je n'ai relu que le titre. La portée reprend le `.tex` (l. 2569-2574).

## 9. Constats et tri (ADR 0018)

| Constat | Critère | Suite proposée |
|---|---|---|
| Acte correcteur dit non identifié ; écarts inversés ; borne non déclarée | déjà suivis | #650, #651 ; textes T1, T5 à T10 |
| « v » parasite en D(5)(d)(ii), version de 2027 | aucun (défaut de la source) | T5 |
| Points de multiplication absents et « , » pour « ; », articles 117 et 148 | aucun (défaut de la source) | rapport seulement |
| Marqueur ▼B vrai pour la seule version de 2024, l. 2634-2637 | aucun | T2 |
| Articles 210 et 211 complétés au 30.1.2027, non signalés dans le document | aucun (renvoi exact) | facultatif, au choix de la session |

Aucune issue nouvelle proposée : tout relève de #650 à #653, ou du rapport.

**Critères de #653** : « `regulatory` atteste les passages cités identiques, formules lues à l'image » est rempli, sous trois réserves : le « v » parasite, les articles 31, 117, 148, 210 et 211 modifiés par M13, et les sections E, F et l'annexe XVIII attestées par les octets seuls.

Scripts et images, non versionnés : `/tmp/claude-0/s/356055783059/scratchpad/regulatory-b2/` (`ext.py`, `seg.py`, `run3.py`, `dom3.py`, `neg.py`, `cmp13b.py`, `quotes.py`, `m.R`, `m2.R`). Je n'ai rien écrit dans le dépôt.
