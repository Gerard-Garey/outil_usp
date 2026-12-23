*Rédigé par l'agent `regulatory` (IA), revue de version 4.0.0, étape 4, consultation « péréquation (art. 149) », le 23/12/2026.*

# Relecture de fond : activités soumises à un système de péréquation des risques (art. 149, ADR 0022, #634)

Tête relue : `749cb1e` (`.tex` et code identiques à `main` `3772147`). Lecture seule : aucun fichier du dépôt n'a été touché.

## 0. Résultat

1. **Le refus de l'outil ne contredit pas le règlement, mais le règlement ne l'impose pas.** Il est *permis* : c'est une limite de périmètre. Il est exactement coextensif à l'art. 149, § 3 et 4 (deux risques, segment 1 de l'annexe XIV, deux textes applicables).
2. **Le motif donné au refus dit plus que le texte.** L'outil écrit que ni l'art. 220 ni l'annexe XVII « n'attribuent de méthode » aux paramètres propres de l'art. 149, § 5. Le texte ne le dit pas : il ne cite pas l'art. 149, ce qui n'est pas la même chose. Une chaîne de renvois mène du § 5 à l'annexe XVII, et le § 5 perd tout effet si aucune méthode ne s'applique. C'est le constat **RP-1** (décision à reconfirmer).
3. **La population concernée a été cherchée sans voir la réassurance acceptée.** L'acte d'exécution vise aussi la réassurance proportionnelle : c'est le constat **RP-2** (décision à reconfirmer).
4. **Seize décisions sur vingt sont confirmées.** Quatre renvoient à un constat : D-90, D-95 et D-102 à RP-1, D-103 à RP-2.
5. **La version consolidée de la directive, « non consultée » le 29/11, est lue.** Deux autres points sont confirmés à ce jour : l'acte d'exécution est en vigueur et non modifié au 23/12/2026 ; l'art. 149 est inchangé dans la consolidation du 30.1.2027 du règlement délégué.
6. Aucun écart de calcul : aucun σ_USP, aucune p-value, aucun verdict n'est mis en cause pour une entrée que l'outil accepte.

## 1. Couverture

### 1.1 Ce qui a été lu

| Source | Étendue |
|---|---|
| Règlement délégué (UE) 2015/35, consolidé du 14.11.2024, art. 149, § 1 à 5 | en entier ; les deux formules σ′ extraites du xhtml et **lues en rendu graphique** |
| Même règlement, JOUE L 12 du 17.1.2015, p. 94, 95, 96 | en entier, **pages rendues en image** |
| Consolidé, art. 145 (fin), 146 à 148, 218, 219, 220 ; annexe XIV ; annexe XVII, A, B(1)-(6), C(1)-(5), G | en entier pour ces passages ; formule de B(4) lue à l'image |
| JOUE, annexes II (p. 230) et XIV (p. 269) ; p. 75, 142, 143, 272, 275 | passages cités par le `.tex`, prose |
| Consolidation du **30.1.2027** du règlement délégué (`02015R0035-20270130`, Cellar) | art. 148, 149, 218 à 220, annexes II, XIV et XVII, par comparaison avec celle du 14.11.2024 |
| Versions anglaise et néerlandaise du règlement délégué (Cellar) | art. 149 en entier (EN) ; en néerlandais, § 1, § 2 (hors une partie du point c)) et § 3 à 5 ; art. 117(2), 218(1)(c), 219(1)(c), 220(1) et annexe XVII, A(2), B(4), C(4) (EN) |
| Règlement délégué (UE) 2026/269 (PDF du dépôt) | point 29) en entier, point 39) en entier, art. 2, liste des annexes modifiées, points 131) à 148) ; prose |
| Règlement d'exécution (UE) 2015/2013 | en entier, français et anglais, xhtml du JO (Cellar) ; empreinte SHA-256 `f77b7b5d…3488`, **identique** à celle que consigne `docs/suivi-documentation/I.md:89` |
| Directive 2009/138/CE, consolidée au 17.1.2025 et au 30.1.2027 (Cellar) | art. 104(7), 109 bis, 110, 111(1)(j) et (k) |
| `docs/latex/doc_tests_usp.tex` | l. 2539 à 3069 **en entier** ; l. 782-808, 1755-1772, 2485-2500, 3530-3542, 5046-5060, 5112-5126, 6102-6116, 22122-22140, 22328-22340 ; toutes les occurrences de « péréquation », `perequation`, « 2015/2013 » et « 149 » |
| ADR 0022 | en entier |
| `docs/revues/20261129-a5-pl-634/` (trois rapports, `mesures/hres.R`), `docs/revues/20261129-a5-cloture/synthese.md` | en entier, **après** ma lecture du texte |
| `docs/revues/20261129-a5-cloture/revue-finale-a5.md` | passages sur #634 |
| `R/engine.R` | l. 40-92, 205-262, 785-990, 1055-1250, 19060-19090, 19415-19510, 19640-19665, 19700-19790 |
| `app.R` | l. 925-985, 1071-1079, 1245-1302, 1400-1413, 1865-1882 |
| `tests/unitaires/test_perequation.R` | en entier ; exécuté : 22 assertions, 22 ok |
| `test_calibration.R:478-500`, `test_date_reference.R:240-262`, `test_texte_2026_269.R:98-118`, `test_application_partie_2.R:1130-1185` | lus |
| Règlement délégué (UE) 2019/981 (Cellar, xhtml) | art. 1er, points 66) et 74), art. 2 |
| `CONTEXT.md:237-239`, `README.md:100-130`, `.github/etiquettes/v4.0.0.txt`, export `issue-634.md`, `pr-638.md` (passages), feuille de route, ligne E-29/11 (PL, P3, PA-2) | lus |

**Non lu, et pourquoi.**
- Les sources néerlandaises : `www.dnb.nl` est refusé par le réseau de la session, et `wetten.overheid.nl` l'était déjà le 29/11 (je ne l'ai pas réessayé).
- Le rapport final de l'AEAPP sur l'acte (EIOPA-BoS-15/122) : HTTP 403.
- EUR-Lex : HTTP 202 et corps vide. L'Office des publications (Cellar) le remplace.

### 1.2 Verdict par décision

| D-n | Verdict | Justification |
|---|---|---|
| D-90 | → **RP-1** | Exiger et refuser est permis, non imposé. Le refus tient comme limite de périmètre ; la raison de texte qui l'accompagne n'est pas établie |
| D-91 | confirmée | Le refus est coextensif au texte : § 3 (primes), § 4 (réserve, donc méthodes n° 1 et n° 2) ; l'art. 149 est identique sous 2026/269 ; brut ou net sans effet (facteur de 100 % en annexe XIV). La déclaration obligatoire n'est pas demandée par le texte ; elle coûte un clic à tout utilisateur de XIV-1. « σ saisi compris » va au-delà du texte, mais reste cohérent avec un refus de périmètre |
| D-92 | confirmée | Relu en entier : considérant 2 et art. 1er, un seul système, Pays-Bas, « assurance frais médicaux et réassurance proportionnelle y afférente », soit XIV-1 (lignes 1 et 13). *Vérifié au 23/12/2026* : en vigueur, aucune relation de modification ou d'abrogation (SPARQL de l'Office des publications) |
| D-93 | confirmée | La clé (annexe, segment) lue sur une table sourcée correspond à l'objet de l'acte. Réserve mineure : le libellé et le message restent écrits pour cette seule ligne (défaut mineur 4) |
| D-94 | confirmée | L'outil n'emploie pas 2,7 % ni 5 % ; les valeurs citées dans le message sont exactes (art. 1er, a) et b)) |
| D-95 | → **RP-1** | Le § 5 est lu comme privé de méthode ; une lecture mieux fondée existe |
| D-96 | confirmée | 12.11.2015 + 20 jours = 2.12.2015, avant le 1.1.2020. L'art. 149 est identique dans la consolidation du 30.1.2027. La règle sans date tient d'autant mieux que la table ne porte aucune valeur. Le test ne détecterait ni une abrogation ni un changement de valeur : cela relève de la veille, où l'acte figure déjà (liste E11) |
| D-97 | confirmée | A(2) suppose toujours un segment ; sans segment, l'outil dit la saisie « dérogation », sans valeur réglementaire ni conformité. À savoir : ce chemin rend exactement le calcul que le refus écarte (*mesuré* : 0,1018528021 sans segment avec 2,7 %, `identical()` à XIV-1 avec 2,7 % saisi). Il n'est pas atteignable depuis l'application, qui désigne toujours un segment (`app.R:1409`) |
| D-98 | confirmée | Le sens prudent n'est pas un simple constat numérique : l'art. 149(2)(b)(i) et (c)(i) plafonne l'écart-type de l'activité soumise à la valeur de l'annexe XIV |
| D-99 | confirmée | Le message est exact. La sous-question b3 peut être fermée : l'art. 1er de l'acte s'impose à l'assurance « soumise au système », que le reste du segment le soit ou non ; la composante soumise vaut donc 2,7 % ou 5 %. Sans effet sur l'outil |
| D-100 | confirmée | La formule, ses définitions et le premier alinéa portent sur la réserve. Fait nouveau : la même erreur est dans les versions anglaise (« NSLT health **premium** risk ») et néerlandaise (« premierisico ») ; elle n'est donc pas de traduction. Elle subsiste dans la consolidation du 30.1.2027 |
| D-101 | confirmée | Écartée pour une bonne raison de texte : calculer sans rien dire avec 5 % ou 5,7 % mêlerait une valeur que l'art. 149(3)-(4) remplace, contre B(4)(e) (« le paramètre standard à remplacer ») |
| D-102 | → **RP-1** | Des deux raisons, l'une n'est pas de texte et l'autre ne vaut que pour l'activité soumise en partie |
| D-103 | → **RP-2** | Lacune sur la directive levée ; lacune sur la population maintenue, avec une voie non examinée |
| D-104 | confirmée | Avant A5, l'écart était prudent et nul dès T = 10 ; le comportement a disparu de la version 4.0.0. La gravité n'a plus d'effet |
| D-105 | confirmée | Le second alinéa des § 3 et 4 donne σ′ au segment. Le périmètre des données (segment entier ou part soumise) est, là, réellement ambigu : refuser est justifié |
| D-106 | confirmée (volet réglementaire) | Conclusion du document exacte : (1 − c)(σ_annexe − σ_acte) = 0,19 × 0,023 et 0,19 × 0,007. *Mesuré* aussi en réserve n° 2 (+0,00133) et sous les deux textes. Le signalement « sans script versionné » est inexact : `docs/revues/20261129-a5-pl-634/mesures/hres.R` existe et produit ces chiffres, son en-tête disant quoi ajouter pour le rejouer |
| D-187 | confirmée | Nom et libellé fidèles à l'acte ; deux retouches du libellé en défauts mineurs 1 et 2 |
| D-271 | confirmée | Déclarer `FALSE` est la seule façon de tester la valeur de l'annexe XIV en XIV-1 ; les valeurs attendues (0,05 ; 0,057) sont celles de l'annexe. Auteur retrouvé : `coder-approfondi`, commit `fa83766` |
| D-282 | confirmée | La question paraît là où le texte agit, et l'application ne porte aucune règle réglementaire (`app.R:1293-1300`) |

**Décompte** : 16 décisions confirmées ; 4 renvoyées à un constat (D-90, D-95 et D-102 à RP-1 ; D-103 à RP-2).

### 1.3 Matrice de l'art. 149, paragraphe par paragraphe

| Texte | Outil et document | Verdict |
|---|---|---|
| § 1 (p. 94) : engagements soumis « identifiés, gérés et organisés séparément » | non repris | sans objet : exigence de gestion |
| § 2 (p. 95), (a) à (h) : exigences sur l'écart-type de l'acte | condition citée au `.tex`, l. 2751 | conforme |
| § 3, premier alinéa (p. 95) : l'écart-type de l'acte est utilisé « en lieu et place » de celui de l'annexe XIV | `.tex`, l. 2749-2753 ; refus en XIV-1 | conforme ; le `.tex` omet « aux fins du calcul de l'écart type […] visé à l'article 148, paragraphe 1 » (RP-1) |
| § 3, second alinéa (p. 96) : σ′(prem,s) | `.tex`, l. 2753-2756 ; message d'absence | conforme (formule vue à l'image, JOUE et consolidé) |
| § 4, premier alinéa (p. 96), réserve | idem | conforme |
| § 4, second alinéa : σ′(res,s), « primes » pour « réserve » | `.tex`, l. 2756 et 3058-3062 | conforme, anomalie bien décrite |
| § 5, première phrase (p. 96) : remplacement par des paramètres propres | `.tex`, l. 2757-2758 | citée ; **interprétation** présentée en partie comme texte (RP-1) |
| § 5, seconde phrase (p. 96) : l'autorité « peut exiger » ce remplacement | absente du `.tex`, du code, de l'ADR 0022 et de `CONTEXT.md` | **omission** (RP-1) |
| Règlement d'exécution (UE) 2015/2013, considérant 2, art. 1er et 2 | `SYSTEMES_PEREQUATION`, `.tex` l. 2758-2766 et 22122-22134 | conforme |
| Art. 218(1)(c), 220(1) ; annexe XVII, A(2), B(4)(e), C(4)(e), D(4)(d) | `.tex`, l. 2766-2771 | chaque fait cité est exact ; la conclusion qui en est tirée est une **interprétation** (RP-1) |
| Règlement délégué (UE) 2026/269 | `.tex`, l. 2564-2565 et 2748 | conforme : art. 149 et 218 à 220, annexes II, XIV et XVII inchangés (*vérifié* : textes identiques aux espaces près, un caractère isolé en annexe XVII ; les 85 images de formules de l'annexe XVII et les 2 de l'art. 149 sont identiques octet à octet) |

### 1.4 Le reste de la plage l. 2539-3069

J'ai contrôlé contre les sources, sans trouver d'écart :
- les trente-deux écarts-types et les libellés des annexes II et XIV, et les neuf valeurs de 2015 ;
- les points 66) et 74) et l'art. 2 du règlement (UE) 2019/981 ; les barèmes de la section G et leur affectation ;
- les paraphrases des art. 117 et 148 modifiés (points 29) et 39)), alinéas et pages ; l'anomalie « quatrième alinéa » (p. 29) ;
- l'inversion des renvois de B(2)(c)-(d) en 2015 (p. 272) ; les anomalies des p. 75, 96, 142, 143 et 275 ;
- les cinq rectificatifs : aucun ne porte sur la section D.

J'ai rejoué et retrouvé : 0,1114524 ; 0,1157228 ; 0,1119228 ; 0,1032524 (barèmes et nature) ; les conformités de σ saisi à 0,08 et 0,10 aux deux dates ; 1,4·10⁻¹⁷.

Non contrôlés : les numéros de page du JO L 161 (acte lu en xhtml), et la mesure à n = 10 années fournies.

## 2. Constats de version

### RP-1 — Le refus est un choix de l'outil, mais il est motivé comme si le règlement ne prévoyait aucune méthode

- **Nature** : décision à reconfirmer. Je ne la classe pas en défaut : prise à la lettre, la phrase contestée se défend (l'art. 220 ne cite pas l'art. 149), et mon contrôle du 29/11 l'avait jugée « exacte sur la lettre ». Je reviens sur cette appréciation, sans pouvoir prouver que la phrase est fausse.
- **Importance** : normale.
- **Objet** : D-90, D-95, D-102 ; `R/engine.R:220-222` et `1099-1101` ; `.tex`, l. 2769-2771 et 2793-2800 ; `CONTEXT.md:238` ; ADR 0022, « Contexte », « Décision » (message) et « Options écartées ».

**Constat et preuve**

1. *Ce que l'outil affirme.* Message de refus (exécuté) : « … ses parametres propres relevent de l'art. 149, paragraphe 5, auquel ni l'art. 220 ni l'annexe XVII n'attribuent de methode ». Le document qualifie d'« *Interprétation*, et non texte » la seule lecture adverse, au motif qu'elle supposerait « une méthode que ni l'article 220 ni l'annexe XVII ne lui attribuent » (l. 2793-2796).

2. *Ce que dit le texte* (*vérifié*). Une chaîne de renvois va du § 5 à l'annexe XVII :
   - art. 149(5) : remplacement permis « conformément à l'article 104, paragraphe 7, de la directive » ;
   - directive, art. 104(7) : ces paramètres sont calibrés « sur la base de méthodes standardisées » ;
   - art. 218(1), chapeau : le sous-ensemble remplaçable « comme énoncé à l'article 104, paragraphe 7 », dont, en c) i), « l'écart type du risque de primes en santé non-SLT visé à l'article 148, paragraphe 2, point a) » ;
   - art. 149(3) : l'écart-type de l'acte prend la place de celui de l'annexe XIV précisément « aux fins du calcul de l'écart type […] visé à l'article 148, paragraphe 1 », donc à l'endroit que vise l'art. 218 ;
   - art. 220(1) : l'entreprise qui calcule des paramètres propres « utilise, pour chaque paramètre, les méthodes standardisées figurant à l'annexe XVII », la méthode de primes pour c) i) et c) ii), les méthodes de réserve pour c) iv) ;
   - annexe XVII, B(4)(e) : σ(prem,s) est « le paramètre standard à remplacer par le paramètre propre ».

   Pour une activité **entièrement** soumise, cette chaîne se lit sans pont : le segment reste celui de l'annexe XIV (A(2)), et le terme standard est celui que l'on remplace, 2,7 % ou 5 %. C'est la lecture (b), réduite à ce cas.

3. *Ce que la lecture de l'outil laisse sans effet* (*vérifié* pour le texte, *hypothèse* pour la conclusion). Si aucune méthode ne s'applique, le remplacement que le § 5 autorise est impossible, et l'autorité ne peut pas non plus l'« exiger » (seconde phrase du § 5, qui renvoie à l'art. 110 de la directive). Cette seconde phrase n'apparaît ni dans le document, ni dans le code, ni dans l'ADR, ni dans `CONTEXT.md`.

4. *Un mot s'est perdu.* Ma lecture du 29/11 écrivait : « Aucune méthode n'est attribuée **nommément** » (`regulatory-lecture-634.md:90`), et jugeait (b) « plus proche de la lettre » que la lecture (a) de l'issue (l. 237). « Nommément » a disparu de l'ADR, du code, du document et du glossaire. La ligne de décision de la feuille de route (E-29/11 (PL, P3, PA-2)) ne mentionne pas non plus cette appréciation.

5. *Le motif contredit l'intention.* L'avis d'`actuary` retient (a″) parce qu'elle n'implique « aucune prise de position » sur ce point (`actuary-avis-634.md:73`). Le message, lui, prend position. Le document se contredit aussi : il parle du « terme standard du mélange de B(4), C(4) et D(4) » de ces activités, puis dit qu'aucune méthode ne leur est attribuée (l. 2769-2771).

6. *Les deux raisons d'écarter (b)* (ADR 0022, « Options écartées ») :
   - « pont d'interprétation, sous-périmètre inconnu de A(2) » : vrai pour l'activité soumise **en partie**, non pour l'activité entièrement soumise ; le document le reconnaît à demi (l. 2796) ;
   - « chemin non prudent par une déclaration invérifiable » : ce n'est pas une raison de texte, et l'outil admet déjà deux déclarations invérifiables qui abaissent σ_USP : données « nettes » et réassurance non proportionnelle en place (−0,0082 chacune en II-1, à T = 8, *mesuré*).

   La raison qui porte, à mon avis, est celle que l'ADR cite en dernier : un calcul nouveau pour une population non établie.

**Ce que cela change**
- σ_USP, verdicts, p-values : rien pour une entrée acceptée.
- Un assureur ou un réassureur concerné lit que le règlement ne lui donne pas de méthode, alors que l'art. 149(5) lui ouvre ce droit et permet à son autorité de l'y contraindre.
- Dossier ACPR : une lecture de l'outil y figure en partie comme un constat du règlement. Critère de l'ADR 0018 : E4.

**Solutions**

| | Effet | Coût |
|---|---|---|
| **A. Maintenir le refus, corriger le motif** | Le message et le document disent : choix de périmètre ; l'art. 149(5) permet ces paramètres propres et l'autorité peut les exiger ; les art. 218 et 220 et l'annexe XVII ne citent pas l'art. 149 ; l'outil ne tranche pas quel terme standard mêler | faible : une chaîne et un commentaire du moteur (aucun nombre ; aucune référence, les refus n'y figurant pas ; les fragments que lisent les tests sont conservés dans la rédaction ci-dessous), un paragraphe du `.tex`, une entrée de `CONTEXT.md`, une annotation de l'ADR 0022 |
| **B. Calculer pour l'activité entièrement soumise**, refuser les autres cas | σ_USP mêlé à 2,7 % ou 5 %. Par rapport au calcul fait avec l'annexe XIV : −0,00437 (primes) et −0,00133 (réserve) à T = 8 ; −0,01518 et −0,00462 à T = 5 ; 0 dès T = 10 | élevé : déclaration à trois états, valeurs réglementaires dans la table, circuit 2 complet, visa, nouvel ADR ; à n'envisager que si RP-2 révèle un utilisateur |
| **C. Maintenir tel quel** | aucun | aucun ; le motif contestable reste au dossier |

Rédaction possible pour A (chaîne du moteur, sans accents) : « … et ses parametres propres relevent de l'art. 149, paragraphe 5, qui permet leur emploi conformement a l'art. 104, paragraphe 7, de la directive 2009/138/CE ; les art. 218 et 220 et l'annexe XVII ne citent pas l'art. 149, et l'outil ne tranche pas le parametre standard a meler : choix de perimetre de l'outil ; la methode n'est pas calculee, sigma standard saisi compris. »

**Avis du relecteur** : **A**. Le refus est une limite légitime et sans danger ; c'est sa justification qui doit cesser de parler au nom du règlement. B serait la solution la plus fidèle au texte pour l'activité entièrement soumise, mais elle n'a pas d'utilisateur connu.

*Issue proposée si A est retenue* — titre : « docs/moteur : art. 149(5), le motif du refus présente une lecture de l'outil comme un constat du règlement » ; libellés `bug`, `needs-triage` ; corps : « *Rédigé par l'agent regulatory (IA).* » puis les points 1 à 5 ci-dessus et la rédaction proposée ; Refs #634.

### RP-2 — Qui est concerné reste inconnu, et une voie n'a pas été examinée : la réassurance acceptée

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-103 ; `regulatory-lecture-634.md:15` et `141` ; `actuary-avis-634.md`, § 1.4 ; ADR 0022, « Contexte » ; libellé `R/engine.R:794-798`.

**Constat et preuve**

1. *Ce qui a été retenu le 29/11.* Une entreprise française « n'est concernée que si elle exerce de l'assurance de base néerlandaise (Zvw) » (l. 141, rapport de `regulatory`), ou au niveau d'un groupe. L'avis d'`actuary` en tire qu'il est « plausible » que la population soit vide.
2. *Ce que dit l'acte* (*vérifié*), art. 1er : « Pour l'assurance frais médicaux **et la réassurance proportionnelle y afférente** soumises au système […], les entreprises d'assurance **et de réassurance** utilisent les écarts types suivants ». Un réassureur contrôlé par l'ACPR qui accepte en quote-part un assureur santé néerlandais entre donc dans le texte, sans exercer lui-même aux Pays-Bas. Cette voie n'est examinée dans aucune des pièces du 29/11.
3. *Existence d'un tel cas* : **non vérifié**. Le dépôt n'en dit rien et les sources néerlandaises sont refusées par le réseau.
4. *Lacunes du 29/11 levées aujourd'hui* (*vérifié*) :
   - directive consolidée au 17.1.2025 et au 30.1.2027 : art. 104, 109 bis et 110 identiques entre les deux ;
   - art. 109 bis, § 5, c) et d) : le système doit porter sur une assurance **obligatoire** qui se substitue au régime légal, avec garantie de l'État. L'absence de tout système français s'explique donc par des critères de fond, et non par un oubli de l'acte.
5. *Élément de veille* (*repérage seulement*, extrait de moteur de recherche, document non lu) : la banque centrale néerlandaise a publié un rapport de recalibration de 2024 sur ces écarts-types, destiné à une recommandation à l'AEAPP. Aucun acte modificatif n'existe à ce jour.

**Ce que cela change** : l'argument « population non établie » est la principale raison de ne pas calculer (RP-1, solution B). S'il tombe, ce choix est à revoir. Sinon, il est confirmé par un fait et non par une absence d'information.

**Solutions**

| | Effet | Coût |
|---|---|---|
| **A. Le mainteneur répond** à une question simple : une entreprise destinataire de l'outil a-t-elle, en direct ou en réassurance proportionnelle acceptée, de l'assurance santé de base néerlandaise ? | la réponse est consignée (décision M-n) et l'ADR 0022 annoté | presque nul |
| **B. Autoriser `dnb.nl` et `wetten.overheid.nl`** et relancer une lecture | lève le volet néerlandais, non l'existence d'un utilisateur | une consultation |
| **C. Maintenir** | la limite reste « non vérifiée » et l'ADR incomplet sur la réassurance | aucun |

**Avis du relecteur** : **A**, avec la retouche du libellé (défaut mineur 1) si RP-1 fait de toute façon rouvrir le message.

## 3. Défauts mineurs

1. `R/engine.R:795` (`LIBELLE_ACTIVITE_PEREQUATION`), repris par `app.R:975` et cité au `.tex`, l. 2777 : « (frais médicaux) » omet « et réassurance proportionnelle y afférente », que l'acte vise expressément.
2. Définition variable de l'objet déclaré : « activité […] **dont les données sont fournies** » dans l'ADR 0022 (tableau du point 1) et `CONTEXT.md:238` ; « activité du segment 1 […] soumise, en tout ou en partie » dans le moteur, l'application et le `.tex`. Une entreprise soumise en partie qui fournit les seules données non soumises répond « non » selon l'un, « oui » selon l'autre. La seconde formule est la bonne : A(2) et B(1) raisonnent par segment.
3. Message pour `TRUE`, `R/engine.R:1094-1102` : il ne mentionne pas σ′, contrairement au message d'absence, alors qu'une activité soumise en partie y conduit.
4. `R/engine.R:794-798` et `1093-1103` : « segment 1 de l'annexe XIV », « 2015/2013 », « Pays-Bas » et les deux valeurs sont écrits en dur ; le commentaire de la table n'annonce une reprise que pour le message (l. 228-229), pas pour le libellé. Déjà écarté comme mineur le 29/11.
5. `.tex`, l. 2757 : « **ces** écarts-types peuvent être remplacés » suit la mention de σ′ ; le § 5 vise les écarts-types « des activités soumises », non la moyenne du segment.
6. `.tex`, l. 2804-2806 : la mesure ne renvoie pas à son script (`docs/revues/20261129-a5-pl-634/mesures/hres.R`), alors que le passage voisin (l. 2995) cite le sien. L'écart vaut aussi en réserve n° 2, ce que le texte ne dit pas.
7. `.tex`, l. 2937-2940 : la voie « sans segment saisi » n'est ouverte que par l'interface de programmation ; le document le précise pour le barème (l. 2835-2836), non ici.
8. ADR 0022, l. 8 : l'en-tête dit encore que la forme « attend la confirmation du mainteneur », que l'annotation finale donne pour acquise.
9. `.tex`, l. 3051-3056 (enrichissement, rien de faux) : deux des anomalies sont propres à la traduction française. La version anglaise porte « paragraph 3 » à l'art. 117(2)(a) et « Article 148(2)(b) » à l'art. 218(1)(c)(iv), ce qui prouve les deux lectures que le document appuie sur le « parallélisme » et le « sens évident ». Les anomalies de l'art. 219(1)(c), de C(4)(e) et de l'art. 149(4) sont, elles, communes aux deux langues.

## 4. Questions pour un autre relecteur

- **`regulatory`, lot du règlement 2026/269 et de la version de référence** (`.tex`, l. 2548-2565 ; `CLAUDE.md`, « Contexte ») : la consolidation au **30.1.2027** du règlement délégué est publiée (créée sur Cellar le 8.7.2026 ; déjà relevée par JS3, `docs/revues/20261130-js3-jalon/etape-3b-sources.md:70`). La référence de lecture doit-elle devenir, pour les dates à partir du 30.1.2027, cette consolidation plutôt que celle du 14.11.2024 complétée par le JO ? Aucun effet de calcul attendu sur les annexes II, XIV et XVII, formules comprises (§ 1.3).
- **`actuary`** (D-102, D-106) : l'argument du « chemin non prudent » peut-il écarter la lecture (b), quand l'outil admet déjà deux déclarations invérifiables qui abaissent σ_USP ?

## 5. Retour

- **Statut** : `complet` sur le lot. Les limites du réseau portent sur des pièces extérieures au lot.
- **Preuves** :
  - textes cités ci-dessus ;
  - mesures par `charger_moteur()` puis `run_engine()`, B = 99, `tests/donnees/donnees_ln.csv` et `triangle_mw.csv`, dates du 31.12.2026 et du 30.1.2027 : XIV-1 primes 0,1062228021 (annexe) contre 0,1018528021 (2,7 %) ; réserve n° 1 0,1075528021 contre 0,1062228021 (5 %) ; réserve n° 2 0,02850785363 contre 0,02717785363 ;
  - messages de refus et d'absence exécutés et lus ;
  - `test_perequation.R` : 22 assertions sur 22 ; `git status` propre après les mesures.
- **Informations manquantes** : existence d'une entreprise concernée ; droit néerlandais ; rapport de recalibration de 2024 ; rapport de l'AEAPP sur l'acte.
- **Décisions non résolues** : RP-1 (A, B ou C) ; RP-2 (réponse du mainteneur). RP-2 est à poser **avant** RP-1 : sa réponse décide si la solution B de RP-1 mérite d'être étudiée.
- **Critères déclenchés** : deux lectures d'une source (art. 149(5)) ; changement de résultat seulement sous RP-1, solution B. Désaccord avec une appréciation antérieure de `regulatory` (contrôle du 29/11, ligne 7), assumé et motivé au § 2.
