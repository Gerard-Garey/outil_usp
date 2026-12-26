*Rédigé par l'agent `regulatory` (IA), seconde revue de version 4.0.0, étape 4, consultation « lectures réglementaires de B2, B5 et B6, et matrice de conformité », le 26/12/2026.*

# Relecture de fond : lectures réglementaires de B2, B5 et B6, et matrice de conformité

**Réponse à la question « ce que calcule l'outil est-il exactement ce que prescrit le texte ? »** Oui, partout où le texte le fixe. Je l'ai recalculé par une transcription refaite depuis les images des formules (§ 1.4) : 30 calculs de σ_USP et 8 640 combinaisons de déclarations, aucun écart. Là où le texte se tait (activité entièrement soumise à la péréquation, trapèze), l'outil applique une lecture et le dit.

Quatre constats, dont aucun ne change un σ_USP rendu par le moteur sur des données correctes :

- **G-1** (défaut, majeur) : l'aide de saisie de la réserve n° 1 fait entrer dans y_t des sinistres que le règlement en exclut (#686). Un texte est proposé.
- **G-2** (décision à reconfirmer) : la motivation de la lecture « activité entièrement soumise » omet deux textes qui l'éclairent.
- **G-3** (décision à reconfirmer) : la veille réglementaire ne couvre pas la directive 2009/138/CE, sur laquelle le calcul s'appuie depuis B6.
- **G-4** (décision à reconfirmer) : le libellé « H4 - indépendance… (annexe XVII…) » sort sans réserve dans l'export CSV des tests.

**Indépendance.** La fiche `regulatory` a rendu les lectures à l'origine de D-101 à D-103, D-141 à D-145, D-151, D-152 et D-186. J'ai relu les textes avant ses rapports, avec des scripts neufs. `actuary` est second relecteur de ces lignes, sauf D-186 (`audit`).

---

## 1. Couverture

### 1.1 Ce qui a été lu

| Source | Lecture |
|---|---|
| JOUE L 12 du 17.1.2015 | p. 94 à 96 (art. 148, 149) et 272 à 278 (annexe XVII, A à D) en entier, **en image** |
| Règlement délégué (UE) 2016/467, JO L 85 du 1.4.2016 | p. 17 et 18 en entier, **en image** |
| Règlement délégué (UE) 2026/269 | p. 25, 26, 29 et 30 en entier, **en image** ; p. 94 (article 2) en texte ; recherche dans tout l'acte des mentions des art. 149 et 218 à 220 et des annexes II, XIV et XVII |
| Consolidations du 14.11.2024 et du 30.1.2027 | art. 218 à 220, annexes II et XIV, annexe XVII (A à D, G) en entier ; comparaison automatique des 15 articles et des 5 annexes cités, texte et empreintes d'images ; formules des sections B à F2 et des art. 117, 148 et 149 regardées en image sur la version de 2027 |
| Règlement d'exécution (UE) 2015/2013 | en entier (Office des publications, SHA-256 `f77b7b5d…3488`, identique au relevé antérieur) |
| Règlement d'exécution (UE) 2015/498 | en entier (Office des publications, SHA-256 `048277ce…28df`) |
| Directive 2009/138/CE, consolidations du 17.1.2025 et du 30.1.2027 | art. 101, 104, 109 bis, 110 et 111 comparés ; art. 104(7) et 110 lus |
| ADR 0024 | en entier |
| ADR 0022, 0019, 0005 | 0022 et 0019 : corps et annotations de décembre ; 0005 : contexte, décision, annotations du 21/11, du 24/12 et du 25/12, celle du 22/11 en partie |
| `docs/latex/doc_tests_usp.tex` | `sec:segments` (l. 2575-3209), notations et spécification lognormale (l. 4100-4398, 4591-4665), cadre Merz-Wüthrich (l. 16454-16940) en entier ; diffs de B2-B3 et de B6 en entier ; énoncés de H1 à H4, fondement de la batterie, exigences non vérifiables, vérification de la MSEP, textes réglementaires de la bibliographie |
| `R/engine.R` (`568f802`, md5 `028bd6e0…`) | l. 1-360, 745-1395, 2060-2130, 2790-2815, 13655-13715, 13960-14125, 14480-14680, 15034-15050, 19620-20060 |
| `app.R`, `R/display_helpers.R`, `README.md`, `test_perequation.R` | diff de l'application et du README ; aides de saisie ; `GROUPES` ; test des formulations proscrites |
| Dossiers | revue précédente : `regulatory-3` et `regulatory-4` en entier, constats de l'état final ; B2 : attestation ; B5 : contrôle de #664 ; B6 : `regulatory-1`, `-2`, `-4`, `-5`, `actuary-2` ; tableau de #670, parties 1 et 2 |
| Issue #686 ; commentaires de veille des PR #680 et #684 | en entier |

**Non lu, et pourquoi**

- Légifrance (HTTP 403) : l'art. R. 352-5 est cité d'après le `.tex`, qui dit l'avoir relu.
- Orientations de l'AEAPP sur les paramètres propres : page ouverte, fichiers refusés (HTTP 429, deux essais). J'ignore toujours si elles traitent l'art. 149.
- JO L 161 (2019/981) et L 2 du 6.1.2022 (rectificatif C4) : non rouverts ; je reprends la première revue.
- Diffs du `.tex` de B4 et de B5 : lus seulement là où ils touchent un énoncé du règlement ; le reste est au lot d'`actuary`.
- Script du tableau de #670 et batteries : non relancés.

### 1.2 Verdict par décision

| D-n | Verdict | Justification |
|---|---|---|
| D-38 | confirmée | Aucun mot de B ni de C ne traite de l'indépendance. x_{t+1} et y_t partagent bien un terme (C(1)(a) et (b), p. 274). Les formules de C(4) à C(6) ne changent pas. Nuance de rédaction : défaut mineur 5 |
| D-40 | confirmée | Exact : le règlement écrit « stochastiquement indépendants » en D(2)(h)(i) et (ii), jamais en B ni en C |
| D-48 | → **G-4** | Le motif donné (libellé enregistré dans les références) ne tient plus depuis B4 |
| D-100 | confirmée | Même coupure que l'article 2 de 2026/269 (« applicable à partir du 30 janvier 2027 », p. 94). Aucun nombre n'en dépend |
| D-101 | confirmée, renforcée | Comparaison refaite par un script neuf : une seule différence en annexe XVII, le « v ». **Réserve levée en partie** : les formules des sections E, F1 et F2 sont maintenant regardées en image ; aucune n'est employée par l'outil. L'annexe XVIII reste attestée par ses octets |
| D-102 | confirmée | Vu en image : la fraction d'Adjust(NP,s) de la consolidation n'a pas de points de multiplication, le JO en a (p. 25 et 29). Le JO fait foi |
| D-103 | confirmée | « v » présent dans la seule version de 2027, absent de la p. 278 du JO et de la version de 2024 |
| D-104 | confirmée | P. 18 de l'acte, annexe I, point 2) : « à la partie D, paragraphe 5, la première phrase et la première formule sont remplacées ». Entrée en vigueur : article 3, p. 17 |
| D-105 | confirmée | Pages exactes. La formule de 2015 est sur la seule p. 277 ; les points (a) à (d) vont de la p. 277 à la p. 278 |
| D-106 | confirmée | Trois termes sont bien indéfinis quand I > J : C(i,I−i), Q̂_{I−i} et S_{I−i}. L'en-tête du moteur n'en nomme que deux : défaut mineur 1 |
| D-107 | confirmée | L'art. 117(3) ne demande pas cette description. L'art. 219(1)(e)(ii) demande en revanche de documenter les ajustements de réassurance des données : défaut mineur 2 |
| D-109 | → **G-3** | La liste a été fixée avant que B6 fasse reposer un calcul sur la directive |
| D-110 | confirmée | La base LEGI de la DILA est la source des données de Légifrance. Le substitut est déclaré à chaque fois |
| D-135 | confirmée | L'exigence de déclaration est coextensive à l'art. 149(3)-(4). Le visa régularise un refus permis, non imposé, par le texte |
| D-136 | confirmée | Les trois états suivent l'art. 149 : premier alinéa des § 3 et 4 (tout), second alinéa (partie), annexe XIV (rien). `TRUE` ne disait pas lequel |
| D-137 | confirmée | « une partie seulement des activités […] dans un segment s » (p. 96) porte sur le segment, non sur un risque. Le refus en primes est **plus large que le texte** : si V(prem,s,nHRES) = 0, σ′ vaut exactement 2,7 %. Ce coût a été dit au mainteneur |
| D-138 | confirmée | Les volumes de l'art. 149(3) sont ceux de l'art. 147, donc ceux du calcul de capital. Le rappel sur les années tient à la représentativité (B(2)(a), C(2)(a), D(2)(a)) |
| D-139 | confirmée | L'art. 149(2)(b) et (c) inclut les effets du système dans l'écart-type **de l'acte**, l'annexe XVII n'en dit rien. « Exigence de l'outil » est la bonne qualification |
| D-140 | confirmée | L'article 1er de l'acte dit « la réassurance proportionnelle y afférente soumises au système », sans préciser |
| D-141 | → **G-2** | La lecture tient et je la confirme sur le fond ; sa motivation est incomplète |
| D-142 | confirmée | Les art. 218 et 220 et l'annexe XVII ne citent pas l'art. 149 (relus). L'ancienne formule ne subsiste que dans le suivi documentaire et dans le corps annoté de l'ADR 0022, comme texte retiré |
| D-143 | confirmée | L'annexe XVII raisonne par segment (A(2)) et ne dit pas quelles données retenir pour un segment mêlé. Le motif cite σ′ et « choix de perimetre » (exécuté) |
| D-144 | confirmée | G(2) vise « les segments visés à l'annexe XIV ». Facteur de 100 % : art. 148(3), seconde phrase, que 2026/269 ne remplace pas. Bornes du 149(2) : elles visent l'écart-type fixé au niveau du marché, « rendu public » (h) et fondé sur la diversification moyenne des entreprises (e) |
| D-145 | confirmée | Les deux lectures existent : « tel que visé à l'annexe XIV » (p. 29) contre « en lieu et place » (149(4)). Sans effet tant que `cdd_qualifiante = TRUE` est refusée |
| D-146 | confirmée | 0,027 et 0,05 : article 1er, a) et b), relu. Aucune valeur en dur dans la règle |
| D-151 | confirmée | Exécuté : annexe 0,05 et acte 0,027 sur deux lignes, avec l'article et le paragraphe exacts ; effet −0,00437, et 0 sans signe à T = 10 |
| D-152 | confirmée | Exécuté : primes saisies à 0,027 conformes, à 0,05 non ; réserves n° 1 et n° 2 saisies à 0,05 conformes, à 0,057 non ; sans saisie, aucune ligne de dérogation |
| D-153 | confirmée (volet réglementaire) | Le règlement ne demande pas à l'outil de vérifier la déclaration ; la preuve est à l'entreprise (art. 219) |
| D-160 | confirmée | Les trois σ_USP refaits à la main : 0,1018528 ; 0,1062228 ; 0,0271779 |
| D-166 | confirmée | H1 et H2 : la relation est au texte, l'équation est à l'outil. H4 : « non du texte » est exact |
| D-172 | confirmée | Plancher de cinq années : B(2)(b), C(2)(b), D(2)(b). Une précision manque pour le triangle : défaut mineur 3 |
| D-180 | confirmée | Quatorze numéros de ligne du xhtml de 2024 rouverts, tous exacts. Les valeurs sont identiques en 2027 |
| D-186 | confirmée | J'ai passé les onze motifs sur le `.tex`, le README, `CONTEXT.md`, la règle du moteur et le tableau de #670 : ils n'y apparaissent que cités pour être écartés. Une formulation de la liste n'est pas couverte par le test : défaut mineur 6 |

**Décompte** : 30 décisions confirmées, 3 renvoyées à un constat (D-48, D-109, D-141).

### 1.3 Ce qui est repris de la première revue

J'ai comparé le moteur de `c24c922` à celui de `568f802`, objet par objet, après analyse syntaxique :

- **Identiques** : les trois tables de segments, les deux barèmes, `TEXTES_APPLICABLES`, et toutes les fonctions qui portent les sections B, C, D et G (`usp_pi`, `usp_noyau`, `usp_objectif`, `usp_ajuster`, `usp_parametre`, `usp_credibilite`, `usp_bareme_segment`, `mw_ajuster`, `mw_msep`, `mw_parametre`), ainsi que les contrôles de données.
- **Changés** : quinze objets (déclaration de péréquation, traces, textes de lecture conjointe, Bartels). Six objets ajoutés, aucun retiré.

Les lignes « conforme » de la matrice du 23/12 (`regulatory-4`, § 5.1 à 5.4) valent donc encore. Le § 5 dit lesquelles sont reprises et lesquelles changent.

### 1.4 Contrôles chiffrés (*vérifiés*)

Transcription neuve de B(4) à B(6), de D(3) à D(5) (formule de la p. 18 de l'acte de 2016) et de G, comparée à `run_engine()` ; `LC_ALL=C.UTF-8`, B = 99, 46 s.

| Cas | Nombre | Écart relatif maximal |
|---|---|---|
| XIV-1, primes et réserve n° 1, « entièrement » et « non soumise », deux dates, deux jeux | 16 | 3,6e-8 (précision de mon optimiseur) |
| XIV-1, réserve n° 2, carré 8 × 8 et trapèze 8 × 6 | 8 | 2,2e-16 |
| II-1, primes brutes et nettes, réassurance non proportionnelle déclarée ou non à partir du 30.1.2027 | 4 | 1,1e-8 |
| II-1, réserve n° 2, carré et trapèze | 2 | 2,2e-16 |

- **Déclarations** : 3 méthodes × 16 segments × 3 dates × nature × réassurance × couverture qualifiante × 5 états de péréquation, soit 8 640 cas ; écart-type standard et refus conformes dans tous les cas.
- **Bornes de date** : refus au 31.12.2019, calcul au 1.1.2020.

---

## 2. Constats de version

### G-1 — L'aide de saisie de la réserve n° 1 fait entrer dans y_t des sinistres que le règlement en exclut

- **Nature** : défaut, **majeur**. **Importance** : normale.
- **Objet** : `app.R`, l. 1421-1424 ; issue #686 (que `architect` propose de traiter dans cette revue).
- **Constat et preuve** (*vérifié*)
  - L'application affiche : « Methode risque de reserve 1 : x_t = provision d'ouverture, y_t = paiements de l'exercice + meilleure estimation de cloture. »
  - Le texte restreint les deux termes de y_t aux « sinistres **qui étaient à payer en début d'exercice** » (annexe XVII, C(1)(a), p. 274, relu en image ; identique dans les deux consolidations).
  - Le document est exact (`.tex`, l. 4150-4152, 4208-4212 et 6565-6568). Le moteur ne peut pas vérifier ce périmètre. L'aide contredit donc la documentation, à l'endroit où l'utilisateur prépare ses données.
- **Ce que cela change** : un utilisateur qui suit l'aide à la lettre ajoute les paiements et la provision des sinistres survenus dans l'année. σ_USP est alors faux, sans aucun message, et **le sens n'est pas toujours prudent**. Exemple construit sur le jeu de contrôle (II-1, T = 8, montant ajouté fictif) :

| y_t | σ_USP |
|---|---|
| conforme à C(1)(a) | 0,1074 |
| majoré de 30 % chaque année | 0,1285 |
| majoré d'un montant qui varie en sens contraire | 0,0952 |

- **Solutions**
  1. **Corriger l'aide avec le texte ci-dessous.** Un commit `app:`, un test d'affichage, relecture par `app-review` ; aucun résultat ne change. Solde #686.
  2. **Corriger aussi l'aide de la méthode de primes** (seconde phrase proposée). Même coût. Elle ne dit rien de faux, mais « pertes agregees » n'est pas expliqué, alors que réestimer d'anciennes années est l'erreur la plus naturelle.
  3. **Laisser #686 à une branche ultérieure.** L'étiquette porterait une aide qui contredit le règlement.
- **Avis du relecteur** : solutions 1 et 2 ensemble, dans cette revue.

**Texte proposé** (sans accents, comme le reste du panneau ; `app-review` juge la longueur) :

> « Methode risque de prime : x_t = primes acquises de l'annee d'accident t ; y_t = pertes agregees de cette annee (paiements de l'annee + meilleure estimation, a la fin de cette meme annee, de la provision pour ses sinistres ; lecture retenue par l'outil de l'annexe XVII, B(1)(a)). Methode risque de reserve 1 : x_t = meilleure estimation, au debut de l'exercice t, de la provision pour sinistres a payer ; y_t = pour ces memes sinistres seulement, paiements de l'exercice + meilleure estimation de la provision a la fin de l'exercice. Les sinistres survenus pendant l'exercice n'entrent pas dans y_t (annexe XVII, C(1)(a)). »

Autres textes vus, pour le troisième critère de #686 : le README et le rapport figé ne décrivent pas y_t pour la réserve n° 1, rien à corriger ; le commentaire de `run_engine()` (`R/engine.R`, l. 19163-19165) dit « montant de liquidation », à préciser à l'occasion (défaut mineur 7). Critère de l'ADR 0018 : E4.

### G-2 — La lecture « activité entièrement soumise » est motivée par le silence du règlement, alors que deux textes de procédure l'éclairent

- **Nature** : décision à reconfirmer. **Importance** : normale.
- **Objet** : D-141 ; `.tex`, l. 2826-2849 ; ADR 0024, Contexte. Le principe (CV-10) est tranché et je ne le rouvre pas. **Fait nouveau** : ces deux textes n'ont été rapprochés de l'art. 149(5) ni par ma lecture du 25/12, ni par l'ADR 0024.
- **Constat et preuve**
  - Le document fonde sa lecture sur l'art. 149 et sur le fait que les art. 218 et 220 et l'annexe XVII « ne citent pas l'article 149 ». Il conclut que le texte « ne dément pas » la lecture contraire. C'est exact pour le règlement délégué.
  - **Règlement d'exécution (UE) 2015/498, article 6, a)** (*vérifié*, relu en entier) : l'autorité peut révoquer l'approbation quand l'entreprise « a cessé de respecter les conditions énoncées à l'article 101 de la directive 2009/138/CE et **aux articles 218, 219 et 220** du règlement délégué ». La règle vaut pour tout paramètre propre, sans exception pour l'art. 149. L'article 1er, § 3, d), demande « pour chaque segment, la méthode standardisée utilisée ».
  - **Code des assurances, art. R. 352-5 (V)** (cité d'après le `.tex`, l. 22683-22689 ; *non relu*, Légifrance refusé) : le sous-ensemble remplaçable est « un sous-ensemble des paramètres précisés **à l'article 218** », et les modalités « sont précisées aux articles 218 à 220 ».
  - *Ce que j'en déduis* (raisonnement, non texte) : pour une entreprise contrôlée par l'ACPR, un paramètre propre ne peut être approuvé que s'il est un paramètre de l'art. 218 calculé selon l'art. 220. C'est la lecture de l'outil : le paramètre remplacé est celui de l'art. 218(1)(c), dont l'acte fixe la valeur standard. La lecture contraire viderait l'art. 149(5) de tout effet.
  - *Limite* : un contrôleur strict peut retourner l'art. R. 352-5, en disant que l'écart-type de l'acte n'est pas « précisé à l'article 218 ». Mieux vaut que le dossier y réponde d'avance.
- **Ce que cela change** : aucun nombre. La seule nouveauté de résultat du plan de correction (refus devenu σ_USP) repose sur cette lecture ; sa défense devant l'ACPR s'en trouve plus solide.
- **Solutions**
  1. **Maintenir la lecture et compléter sa motivation** : deux phrases au `.tex`, une annotation de l'ADR 0024. Aucun code.
  2. **Maintenir et interroger l'ACPR** si un dossier concerné se présente (population non établie, CV-9).
  3. **Maintenir tel quel** : le document cite déjà ces deux textes ailleurs sans en tirer parti.
- **Avis du relecteur** : solution 1. Rédaction possible, après « Trois raisons […] coïncident. » : « Deux textes de procédure vont dans le même sens : l'approbation d'un paramètre propre suppose le respect des articles 218, 219 et 220 (règlement d'exécution (UE) 2015/498, article 6, point a)), et l'article R. 352-5 (V) du code des assurances borne le sous-ensemble remplaçable aux paramètres de l'article 218 ; un paramètre propre au titre de l'article 149, paragraphe 5, doit donc être l'un d'eux. » À faire contrôler par `actuary`, puisque je suis l'auteur de la lecture. Critère de l'ADR 0018 : aucun, rien n'est faux.

### G-3 — La veille réglementaire ne couvre pas la directive, sur laquelle l'outil s'appuie depuis B6

- **Nature** : décision à reconfirmer. **Importance** : normale.
- **Objet** : D-109 ; `CLAUDE.md`, « Veille réglementaire », ligne « Sources ».
- **Constat et preuve** (*vérifié*)
  - La liste vise le règlement 2015/35, les orientations, trois pièces de doctrine, deux règlements d'exécution et le code des assurances. **La directive 2009/138/CE n'y est pas.** Les relevés du 24/12 et du 26/12 ne la mentionnent pas.
  - Depuis B6, un calcul repose sur elle : l'art. 109 bis fonde l'acte d'exécution, l'art. 104(7) le remplacement, et l'art. 110 est cité par le message de refus.
  - La directive change au 30.1.2027. Sa consolidation à cette date est publiée. Comparée à celle du 17.1.2025 : **art. 101, 104, 109 bis et 110 identiques** ; art. 111 modifié, que le document ne cite pas.
  - Le document ne cite que la consolidation du 17.1.2025 (l. 419 et 22523-22524).
  - La lettre de la règle ne nomme pas non plus les rectificatifs **des actes modificatifs** (2026/269 en a déjà trois, aucun en français, selon le relevé du 24/12). Le relevé du 24/12 les a pourtant contrôlés : la pratique est meilleure que la règle.
- **Ce que cela change** : rien à ce jour. Le moteur n'a pas de borne supérieure de date : la veille est le seul garde-fou.
- **Solutions**
  1. **Compléter la ligne « Sources »** : « rectificatifs des actes modificatifs » et « directive 2009/138/CE, art. 101, 104, 109 bis, 110 (actes modificatifs, consolidations) ». Une ligne, sans tâche nouvelle avant la prochaine veille.
  2. La même, et **dire au `.tex`** que l'art. 104(7) est identique dans la consolidation du 30.1.2027.
  3. **Maintenir** : un changement de ces articles s'accompagnerait sans doute d'un acte modifiant le règlement 2015/35, mais rien ne l'assure.
- **Avis du relecteur** : solution 2, avec les autres retouches de cette revue. Critère de l'ADR 0018 : aucun.

### G-4 — L'export CSV des tests rattache encore l'indépendance à l'annexe XVII, sans la réserve affichée à l'écran

- **Nature** : décision à reconfirmer. **Importance** : normale.
- **Objet** : D-48 ; `R/engine.R:6683` ; `app.R:2529`.
- **Constat et preuve** (*vérifié*)
  - Le champ `famille` vaut « E. H4 - independance et validite du MV (annexe XVII C(2)(e)(iv)) » (exécuté). Le bouton d'export écrit ce champ tel quel dans `usp_tests_T8_B999.csv`.
  - C(2)(e)(iv) dit seulement : « l'estimation de la vraisemblance maximum est adéquate » (p. 275). `CONTEXT.md` (l. 13) proscrit « indépendance lue en C(2)(e) ».
  - À l'écran et dans le rapport figé, le sous-titre corrige depuis #685 : « lecture de l'outil, non du texte ». Dans le CSV, rien ne le dit.
  - Le motif de D-48 était que le libellé est enregistré dans les références. Depuis, B4 a patché les sept références sans toucher un nombre (`c5f3d1d`, champ `detail`) : le coût est connu.
- **Ce que cela change** : ni σ_USP, ni p-value, ni verdict. Un CSV joint au dossier prête au règlement une exigence d'indépendance qu'il n'écrit pas. Critère E4, portée faible, celui qui avait fait créer #685.
- **Solutions**
  1. **Changer le libellé** en « E. H4 - independance (lecture de l'outil) et validite du MV (annexe XVII …) ». La citation reste lisible par l'affichage (motif vérifié). Coût : un commit `moteur:`, un patch non numérique des références lognormales, un test (`test_calibration.R:971`).
  2. **Le faire au prochain commit qui touche les références.** Même effet, sans patch propre ; l'étiquette 4.1.0 garde l'ancien libellé.
  3. **Maintenir** : le document explique le titre (l. 13466), et l'export est un fichier de travail.
- **Avis du relecteur** : solution 1 si une correction de cette revue patche déjà les références ; sinon solution 2. Cela ne justifie pas un patch à soi seul.

---

## 3. Défauts mineurs

1. `R/engine.R:13690-13694` : pour I > J, l'en-tête nomme deux termes indéfinis, C(i,I−i) et Q_(I−i). Il en manque un, S_(I−i), que le document et l'ADR 0005 nomment.
2. `doc_tests_usp.tex:2755` : « sans que le texte l'exige » vaut pour l'art. 117(3). La déclaration n'agit que sur données nettes, où l'art. 219(1)(e)(ii) demande de documenter « les ajustements en ce qui concerne les créances de réassurance ». À nuancer.
3. `doc_tests_usp.tex:2886` : « triangle réduit avant d'être fourni » ne renvoie pas à D(2)(c) à (e). Retirer des années d'accident oblige à retirer aussi des années de développement, et D(2)(d) s'applique alors à la nouvelle première année. C'est dit au § trapèze (l. 16878-16883), sans renvoi ici.
4. `doc_tests_usp.tex:22521-22531` : la portée de la directive à la bibliographie omet les art. 109 bis et 110, cités depuis B6 (l. 2801-2811).
5. `doc_tests_usp.tex:4173` et `CONTEXT.md:12` : « la définition des données contredit cette indépendance » est catégorique ; le même texte dit plus loin (l. 4217) que le terme commun peut être nul. « En général » suffirait.
6. `tests/unitaires/test_perequation.R:847` : le test dit couvrir la liste de `regulatory` (§ 2.3). La formulation « ces écarts-types peuvent être remplacés », juste après σ′, n'y est pas (elle dépend du contexte) ; le dire en commentaire.
7. `R/engine.R:19163-19165` : y_t de la réserve n° 1 y est un « montant de liquidation » ; renvoyer à C(1)(a).

---

## 4. Questions pour un autre relecteur

- **`actuary`** (G-2) : la rédaction proposée appelle un second regard, l'auteur de la lecture étant cette fiche.
- **`actuary`** (G-1) : l'exemple chiffré est construit ; « le sens n'est pas toujours prudent » est-il à garder tel quel dans la fiche soumise au mainteneur ?
- **`app-review`** (G-1) : longueur de l'aide proposée dans la zone de saisie.
- **`architect`** (G-3) : place des deux ajouts dans `CLAUDE.md` ; (G-4) regroupement éventuel avec un autre patch des références.

---

## 5. Matrice de conformité moteur ↔ règlement

Tête `568f802`. « Repris » : verdict du 23/12 (`regulatory-4`, § 5), code identique (§ 1.3) et texte relu quand la ligne le dit. Numéros de ligne du `.tex` à cette tête.

### 5.1 Ce qui a changé

| Texte | Moteur | `.tex` | Verdict |
|---|---|---|---|
| Art. 149(3) et (4), premier alinéa (p. 95-96) ; 2015/2013, article 1er | `SYSTEMES_PEREQUATION` (l. 264), `engine_valider_declarations()` (l. 971), `usp_parametre_standard()` (l. 1290) | 2795-2824 | **conforme** : 2,7 % et 5 % |
| Art. 149(3) et (4), second alinéa (σ′) | refus motivé (`"en_partie"`) | 2804-2807, 2844-2848 | formule **conforme** (image) ; refus : **interprétation** déclarée (choix de périmètre) |
| Art. 149(5), deux phrases ; directive, art. 104(7) et 110 | commentaire de la table ; message `"en_partie"` | 2807-2812 | **conforme** |
| Art. 149(5) rattaché à l'art. 218(1)(c) et à l'annexe XVII | terme standard du mélange = écart-type de l'acte | 2826-2837 | **interprétation** déclarée ; motivation à compléter (**G-2**) |
| Art. 149(2), bornes | aucune borne sur σ_USP | 2839-2841 | **conforme** |
| A(2), « entièrement » : un état pour le segment, à la date de référence | définitions des états (constantes du moteur) | 2849-2869 | **interprétation** déclarée |
| B(4)(e), C(4), D(4)(d), G(2) pour XIV-1 entièrement soumise | mélange inchangé, barème court | 2826-2843 | **conforme** au calcul (écart ≤ 3,6e-8) ; C(4)(e) : anomalie déclarée |
| Effets du système dans les données | non vérifiés ; avertissement | 2883-2900 | **interprétation** déclarée (exigence de l'outil) |
| Art. 148(3)-(5) dans la version de 2026/269, activité soumise | facteur de 100 % ; couverture qualifiante refusée | 2776-2793 | **conforme** ; Adjust(NP,s) : question ouverte, déclarée |
| D(5), formule de la MSEP : acte 2016/467, p. 18 | `mw_msep()` (l. 14596) ; commentaires corrigés | 2596-2601, 16506-16524, 16678-16694 | **conforme** (RX-1 soldé) |
| Écart à la formule de 2015 | sans objet | 21322-21330 | **conforme** (RX-2 soldé) ; σ_USP 0,0498 retrouvé |
| D(5)(d)(ii), borne imprimée I − i − 1 | `mw_ajuster()`, I − j − 1 | 16545-16551 ; anomalies, 3183-3207 | **conforme**, lecture déclarée (RX-3 soldé) |
| D(4) et D(5) quand I > J | convention (B) | 16845-16862, 16888-16891 | **interprétation** déclarée ; trois termes exacts |
| Référence de lecture selon la date | commentaires de tête (l. 47-58) | 2584-2606 | **conforme** (deux versions comparées) |
| Art. 117(3) modifié, « pour ce segment précis » | `reassurance_np` | 2723-2762 | **interprétation** déclarée et maintenue (CV-8) |
| C(1)(a) et (b), volumes prédéterminés | sans effet sur C(4) à C(6) | 4205-4232 | **conforme** ; déduction dite telle |
| B(2)(g)(iv), C(2)(e)(iv) | libellé de famille ; sous-titre de l'affichage | 13455-13468 | document et écran **conformes** ; export CSV : **G-4** |
| C(1)(a) à la saisie | aide de `app.R` | — | **écart** (**G-1**) |

### 5.2 Ce qui est repris

| Texte | Verdict | Relu aujourd'hui |
|---|---|---|
| Art. 218(1)(a)(i), (ii), (iv) et (c)(i), (ii), (iv) ; 219 ; 220(1)(a), (b) et (2) | **conforme** | texte relu |
| Art. 218(1)(a)(iii), (b), (c)(iii), (d), (2) à (4) ; 220(1)(c), (d) ; sections E, F1, F2 | hors périmètre, déclaré | texte relu |
| Annexes II et XIV, 32 écarts-types | **conforme**, 32 sur 32 | valeurs relues, recomparées |
| Art. 117(3) et 148(3), facteur de réassurance non proportionnelle | **conforme** | p. 94 (art. 148) et p. 25 et 29 de 2026/269 en image |
| B(1) à B(3) ; C(2), C(3) | **conforme** ; interprétations déclarées (B(1)(a), années écartées) | p. 272 à 275 en image |
| B(4) à B(6) ; C(4) à C(6) | **conforme** | p. 273 à 276 en image ; calcul refait |
| D(1) à D(3) ; D(4) ; D(5)(b) à (d) | **conforme** | p. 276 à 278 en image ; calcul refait |
| D(4), cas R̂ ≤ 0 et triangle totalement dégénéré | interprétation déclarée | texte relu ; refus non réexécutés |
| D(2)(h)(i) à (iv) | **conforme** ; facteurs communs aux années : interprétation déclarée | p. 276-277 en image |
| G(1), G(2), G(3) | **conforme** | valeurs relues et recalculées |
| 2026/269, art. 2 et annexes modifiées | **conforme** | article 2 relu ; annexes II, XIV et XVII identiques entre consolidations |

**Où cette matrice s'écarte de celle du 23/12** : RX-1, RX-2 et RX-3 sont soldés, et la ligne « art. 149, mise hors domaine » est remplacée par le calcul de l'activité entièrement soumise.

---

## 6. Retour

- **Statut** : `complet` pour les 33 décisions, la matrice et l'avis sur #686 ; réserves de lecture au § 1.1.
- **Preuves** : pages du JOUE citées ; scripts et sorties hors dépôt, `/tmp/claude-0/s/677853716254/scratchpad/reg2/` (`ext.py`, `seg.py`, `d.py`, `sheet.py`, `m2.R`, `m3.R`, `dl/dir.py`) ; `git status` vide après les mesures.
- **Informations manquantes** : orientations de l'AEAPP sur l'art. 149 ; art. R. 352-5 non relu sur Légifrance ; existence d'une entreprise concernée par la péréquation (CV-9, non rouvert).
- **Décisions non résolues** : G-1 à G-4, au mainteneur.
- **Critères déclenchés** : deux lectures d'une source (G-2, déjà tranchée). Aucun changement de σ_USP, de p-value ni de verdict. Aucun désaccord entre agents.
- **Issues** : #686 couvre G-1, à compléter par le texte ci-dessus. Aucune issue nouvelle proposée : G-2 à G-4 se décident en séance.
- **Écritures** : ce rapport seul ; rien dans le dépôt ni sur GitHub.
