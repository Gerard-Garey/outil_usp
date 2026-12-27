*Rédigé par l'agent `actuary-approfondi` (IA), seconde revue de version 4.0.0, étape 4, consultation « péréquation (B6), lectures réglementaires, critère de la batterie sous Windows (B3) », le 26/12/2026.*

# Relecture de fond : péréquation, lectures réglementaires, critère de la batterie sous Windows

Arbre relu : branche `claude/revue-version-4.0.0-2`, tête `7070f3a1` au moment des mesures ; `R/engine.R` au md5 `028bd6e01248871ea0463f594504b4e1` (celui de la rubrique 1 de `docs/revue-de-version.md`) ; `tests/juger_batterie_windows.R` au md5 `8e1a0d281cbe2d571b5909359a401103`. Lecture seule : aucun fichier du dépôt écrit, aucune issue, aucun commentaire.

**Résultat en une phrase.** Les vingt décisions du lot sont confirmées ; je ne rends aucun constat de version ; je rends trois défauts mineurs de rédaction et quatre questions pour d'autres relecteurs. Deux sources n'ont pas pu être relues par moi (règlement d'exécution (UE) 2015/2013, directive 2009/138/CE) : le statut est `partiel` pour cette raison.

## 1. Couverture

### 1.1 Ce qui a été lu

**En entier**

- `docs/revues/20261226-revue-version-4.0.0-2/brief-commun-etape-4.md` ; `docs/revue-de-version.md`, rubrique 1 et les lignes des décisions du lot (D-137 à D-153 lues à la suite, pour le contexte).
- ADR 0024 (409 lignes) ; ADR 0022 (182 lignes) ; ADR 0006, du second amendement à la fin (l. 114-228 : critère du 14/11, note du 25/11, annotation du 24/12/2026) ; ADR 0019, annotations du 24 et du 25/12/2026.
- `git diff 1740d01..78989c4 -- docs/latex/doc_tests_usp.tex` (504 lignes de diff) ; `docs/latex/doc_tests_usp.tex`, l. 2866-2985 (fin du paragraphe « Activités soumises à un système de péréquation », exigences de données, effet de la déclaration, déclarations non vérifiables, barème), le début du paragraphe (l. 2795-2865) étant lu dans le diff, où il est entièrement réécrit ; l. 6568-6580 et 16872-16886 (D(2)(d), exclusion d'années du triangle).
- `docs/revues/20261225-b6-perequation/` : `regulatory-1-lecture-670.md`, `actuary-2-texte-685.md`.
- `docs/revues/20261224-b3-etiquettes-et-batterie/` : `README.md`, `actuary-1-critere-windows.md`, `actuary-2-relecture-du-script.md`.
- `R/engine.R`, l. 214-273 (`SYSTEMES_PEREQUATION` et son commentaire), l. 815-894 (constantes de texte, `.engine_etat_perequation()`), l. 1150-1388 (règle de la déclaration dans `engine_valider_declarations()`, `usp_parametre_standard()`) ; `R/display_helpers.R`, l. 140-162 (`GROUPES`).
- Fiches CV-9, CV-10 et CV-24 de `docs/revues/20261223-revue-version-4.0.0/etat-final-revue-de-version.md` ; lignes A-79 à A-88, R-26 à R-28, R-64, R-66, R-70, R-78, R-97 et rubriques « Signalements » des trois inventaires.

**Textes réglementaires, lus par moi**

| Texte | Passage | Mode de lecture |
|---|---|---|
| JOUE L 12 du 17.1.2015 (`Règlement délégué.pdf`) | p. 94 (art. 148 ; art. 149, § 1), p. 95 (art. 149, § 2 et § 3, premier alinéa), p. 96 (§ 3, second alinéa, § 4, § 5, formules σ′), p. 142 (art. 218), p. 144 (art. 220) | rendu graphique des pages |
| même fichier | p. 272 (annexe XVII, B(2)(a), (b), (g)), p. 273 (B(4)(e)), p. 274-276 (C(2)(a), D(2)(a)), p. 277 (D(4)(d)) | prose seule, par extraction de texte ; aucune formule lue ainsi |
| JO du 18.2.2026 (`Règlement délégué 2026-269.pdf`) | p. 29/187 (art. 1er, point 39 : art. 148, § 2 b), § 3, § 4, formule d'Adjust(NP,s)) | rendu graphique |
| même fichier | p. 30/187 (art. 148, § 5) | prose seule (définition d) de σ(res,s,annex)) ; la formule d'ADC(rec,s) n'est pas relue au rendu et je ne m'appuie pas sur elle |
| consolidations du 14.11.2024 et du 30.1.2027 | art. 149, 218, 220 ; annexe XVII entière | comparaison par programme du texte et du contenu des images (annexe A.3) |

**En partie**

- `tests/juger_batterie_windows.R` (799 lignes) : en-tête, l. 381-432 (prédicat de position, admissibilité d'une feuille, règles R1 à R7) et l. 458-476 (recalcul de l'écart, classement) ; le reste (lecture des fichiers, gardes de `codes_de_sortie.txt`, liste des SHA exemptés, impression) n'est pas lu : il relève de l'audit de l'étape 7.
- `actuary-1-avis-et-specification-670.md` : l. 1-215 en entier, la suite (l. 215-353) avec des lignes coupées ; `actuary-5-validation-tex.md` : l. 1-60 ; `actuary-4-validation-670.md` : par recherche de mots.
- `docs/tableaux/20261225-issue670-perequation-entiere.md` : « En bref » et partie 1 ; `docs/tableaux/20261225-issue669-refus-xiv1.md` : en-tête seulement.
- `CONTEXT.md` : entrée « Activité soumise à un système de péréquation » (l. 241-243).

**Non lu**

- **Règlement d'exécution (UE) 2015/2013** : il n'est pas à la racine du dépôt ; EUR-Lex rend une page vide à l'outil de lecture (deux adresses essayées), l'Office des publications renvoie vers des métadonnées, et `www.legislation.gov.uk` n'est pas dans les domaines que le réseau de la session autorise. **Les valeurs 2,7 % et 5 %, le libellé « assurance frais médicaux et réassurance proportionnelle y afférente » et le considérant 2 reposent donc, dans ce rapport, sur les seules lectures de `regulatory`** (29/11 et 25/12/2026, SHA-256 du texte français `f77b7b5d…3488`).
- **Directive 2009/138/CE** (art. 104, § 7 ; 109 bis ; 110) : non relue, pour la même raison.
- Règlement 2015/35 : art. 147, § 3 à 5 (mesure de volume de primes) ; annexe XVII, sections A et G ; C(2) hors C(2)(a) ; D(2) hors D(2)(a) (D(2)(d) lu dans la citation qu'en fait le `.tex`). Orientations de l'AEAPP sur les paramètres propres : non lues (déjà dit dans l'ADR 0024, « Limites connues »).
- Dossier B6 : `actuary-3-avertissement-adr-0024.md` (son contenu est repris dans l'ADR 0024, lu), `regulatory-2` à `-5`, les rapports d'`audit`, de `coder`, d'`app-review` et de `docwriter`, le dossier `mesures/`. Dossier B3 : les trois rapports d'`audit`. Attestation `docs/revues/20261224-b2-textes-reglementaires/regulatory-attestation-consolidation.md` : non lue, j'ai refait la comparaison de mon côté (annexe A.3).
- `tests/unitaires/test_perequation.R`, `tests/tableau_perequation_entiere.R` (en-tête seul), `usp_parametre()` et `mw_parametre()` : non lus ; le mélange est contrôlé par mesure (annexe A.1), non par lecture du code.

### 1.2 Un verdict par décision du lot

| D-n | Verdict | Justification |
|---|---|---|
| D-101 | confirmée | Comparaison refaite sans passer par l'attestation : art. 149, 218 et 220 identiques entre les deux consolidations, texte et images ; annexe XVII entière : 85 images de même contenu, texte identique à un caractère près (annexe A.3). Non refait par moi : annexes II et XIV, lecture au rendu des formules des sections B à D de la consolidation (j'ai lu au rendu les formules σ′ du JOUE, p. 96). La réserve de l'attestation sur E, F1, F2 et l'annexe XVIII reste entière. |
| D-102 | confirmée | Les consolidations n'ont pas d'effet juridique propre : citer le JO est la règle. Art. 148, § 2 b), § 3, première phrase, et § 4, lus au rendu sur le JO du 18.2.2026, p. 29/187. Les « deux écarts de présentation » de la consolidation et l'art. 117 ne sont pas revérifiés par moi. |
| D-103 | confirmée | Le « v » est la seule différence de l'annexe XVII entre les deux consolidations (annexe A.3). Le règlement 2026/269 ne modifie pas l'annexe XVII du règlement 2015/35 : sa seule mention « annexe XVII » désigne sa propre annexe, qui modifie l'annexe XXV (point 147), et il ne cite ni l'art. 149, ni l'art. 218, ni l'art. 220 du règlement (recherche dans le texte du PDF). L'hypothèse de coquille en sort renforcée ; elle reste une hypothèse, aucun rectificatif n'ayant été cherché. |
| D-122 | confirmée | L1 est la lecture stricte : `sigma_boot`, `delta_boot`, `gamma_boot` et `z_boot` n'ont pas de statistique observée à ne pas franchir, la condition du point 5 n'y est pas vérifiable. Codé par une liste fermée (`tests/juger_batterie_windows.R:397-401`). Aucune acceptation à tort possible ; au pire un arrêt de trop, porté à `actuary`. |
| D-123 | confirmée | Sur une statistique à valeurs discrètes, un écart de plus de 1e-6 est un changement de rang ou de signe, non une dérive d'arrondi. Lu au catalogue (`extremes`, l. 407-412), sans liste recopiée. |
| D-124 | confirmée | L'absence de borne ne peut changer aucun résultat rendu : toute p-value, tout verdict, tout intervalle et tout décompte sont des feuilles comparées directement (points 1 à 3 du critère) ; une feuille `stats_boot` ne sert qu'aux décomptes. Le rapport dérive / distance est calculé pour chaque feuille admise (l. 418) et imprimé. Conseil, sans toucher au critère : à la première batterie réelle (#678), lire ce rapport ; s'il n'est pas très petit devant 1, porter la feuille à `actuary` malgré le code 0, car ce ne serait plus une dérive d'arrondi. |
| D-125 | confirmée | La marge de 1e-9 × (\|r′\| + \|o′\|) couvre deux fois l'arrondi à dix chiffres de chaque valeur ; l'égalité traitée comme arrêt est plus stricte que nécessaire dans un cas, ce qui est assumé. `motif_position()` (l. 381-388) code exactement R3 et R5. **Remesuré à la tête, donc après la régénération de B4** : la plus petite distance normalisée d'une réplication à sa statistique observée vaut 1,64e-6 (`SF`, `premium_interieur`), soit plus de mille fois la marge, et aucune égalité exacte n'existe dans les sept références (annexe A.2). La marge ne crée aucun refus à tort aujourd'hui. |
| D-126 | confirmée | Le recalcul (l. 462-471) ferme le défaut trouvé en B3 (valeur du poste fausse sous un écart imprimé intact). Classer sur l'écart imprimé (« ≥ 1e-6 », l. 472) est conservateur : un écart vrai de 0,99996e-6 s'imprime 1.000e-06, est compté au-delà et contredit le décompte de la synthèse (l. 473), d'où un arrêt ; jamais l'inverse. |
| D-139 | confirmée | (1) « Après effets du système » suit la définition que l'art. 149, § 2, donne de l'écart-type de l'acte : en primes, les sinistres « y compris tout changement induit par ledit système », sans cette mention pour la prime acquise ; en réserve, « les deux montants comprennent toute modification résultant du système » (JOUE p. 95). Le `.tex` le dit exactement (l. 2890-2893). (2) La précision « flux traités comme dans la mesure de volume » est juste et nécessaire : σ̂ est inversement proportionnel à l'échelle des x_t (mesuré : rapport 1,250000000 pour des volumes × 1,25, annexe A.1), donc σ_USP n'a de sens que rapporté au volume auquel il est appliqué. (3) L'exemple « −0,0081 » est un calcul exact (0,81 × 0,05 × 0,2). Limite : le cas de la réserve n° 2 n'est pas traité (défaut mineur m-3). |
| D-141 | confirmée | Lecture refaite sur le JOUE. L'art. 218, § 1, c), désigne les écarts-types « visé[s] à l'article 148 », non « la valeur de l'annexe XIV » (p. 142) ; l'art. 149, § 3 et § 4, substitue l'écart-type de l'acte « aux fins du calcul de l'écart type […] visé à l'article 148, paragraphe 1 » (p. 95-96) ; l'art. 220, § 1, attache les méthodes aux points de l'art. 218 (p. 144) ; B(4)(e) nomme « le paramètre standard à remplacer » (p. 273). La lecture de l'outil est donc bien appuyée, et aucun de ces textes ne cite l'art. 149 : « lecture retenue par l'outil », avec la lecture adverse « écartée, non démentie », est la qualification exacte. Les trois raisons du `.tex` (l. 2826-2831) sont celles que je lis. |
| D-142 | confirmée | Recherche des formulations proscrites dans `docs/latex/doc_tests_usp.tex`, `CONTEXT.md`, `README.md`, `R/engine.R`, `app.R`, `R/display_helpers.R` : aucune occurrence. La seconde phrase de l'art. 149, § 5 (JOUE p. 96), est citée au `.tex` et dans le message `"en_partie"` (`R/engine.R:1216-1218`). |
| D-143 | confirmée | Refus mesuré, σ standard saisi compris (annexe A.1). Le motif est exact : le paramètre standard est alors σ′ (formules lues p. 96), l'outil ne reçoit pas les deux volumes, et l'art. 149, § 5, vise les écarts-types « des activités soumises », non σ′. « Choix de périmètre » est le mot juste. Voir la question Q-2 sur l'art. 149, § 1. |
| D-144 | confirmée | Mesuré : c = 0,81 à T = 8, facteur NP 1, σ_USP identique sur données brutes et nettes et aux deux dates, calcul de réserve accepté au 30.1.2027 avec `cdd_qualifiante = FALSE`, refusé avec `TRUE` ou sans la déclaration (annexe A.1). Texte : 2026/269 ne remplace que la première phrase de l'art. 148, § 3 ; la phrase « le facteur d'ajustement par défaut […] est égal à 100 % » demeure (JO p. 29/187 ; JOUE p. 94). Les bornes de l'art. 149, § 2, portent sur « les écarts types […] pour les activités soumises », c'est-à-dire ceux de l'acte (p. 95). G(2) non relu par moi : repris de la matrice de la première revue. |
| D-145 | confirmée | Lu p. 29-30/187 : σ(res,s,annex) est défini « tel que visé à l'annexe XIV », alors que l'art. 149, § 4, remplace l'écart-type « figurant à l'annexe XIV ». Les deux lectures (5,7 % ou 5 %) existent bien. Sans effet tant que `cdd_qualifiante = TRUE` est refusé (`R/engine.R:1151-1160`). |
| D-150 | confirmée | Mesuré : l'avertissement n'apparaît que pour « entièrement » en XIV-1 (3 avertissements contre 2 pour `FALSE` ; absent en II-1 et des résultats refusés), et son texte ne porte aucun nombre qui dépende des données. Ses deux conditions (« retenu dans le mélange », « c inférieur à 100 % ») le gardent vrai quand σ est saisi et quand T ≥ 10. |
| D-151 | confirmée | Mesuré : deux lignes distinctes (annexe 0,05 ou 0,057 ; acte 0,027 ou 0,05) ; effet −0,00437 en primes et −0,00133 en réserve à T = 8, −0,01518 à T = 5, et −0,00943 avec le barème long saisi, soit (1 − 0,59) × (−0,023) : c'est bien le c retenu ; « sans objet » quand σ est saisi ; à c = 1 (T = 10, série de dix années construite pour la mesure), l'effet affiché est un zéro sans signe et σ_USP est `identical()` à celui de `FALSE` (annexe A.1). |
| D-152 | confirmée | Mesuré en primes : 0,027 conforme, 0,05 non conforme. La règle ne dépend pas de la lecture de l'outil : dans la formule standard, c'est l'art. 149, § 3 et § 4, lui-même qui met l'écart-type de l'acte à la place de celui de l'annexe. |
| D-153 | confirmée | Tableau des effets recalculé ligne à ligne (primes, réserve, repère de la réassurance non proportionnelle), bornes relatives de −46 % et −12,3 % aussi : tout est exact. Écarter tout « test de cohérence » est juste à T = 8 : sur huit points, l'incertitude d'un écart-type estimé est de l'ordre du quart de sa valeur (repère 1/√(2(n − 1)) d'un échantillon normal, qui n'est pas le modèle de la section B ; non simulé), et un σ estimé loin de 2,7 % est l'objet même d'un paramètre propre. La protection réelle est la ligne « Effet de la déclaration », qui chiffre l'écart entre les deux lectures. |
| D-166 | confirmée | B(2)(g), lu p. 272 : (i) « relation linéaire proportionnelle », (ii) « relation quadratique », (iii) loi log-normale, (iv) « l'estimation de la vraisemblance maximum est adéquate ». La proportionnalité et la relation quadratique sont dans le texte, leur écriture en équation est de l'outil ; l'indépendance n'y est pas écrite. Chaînes lues à `R/display_helpers.R:147-159`. C(2)(e) non relu par moi. |
| D-172 | confirmée | Le remède suit B(2)(a) (données représentatives des douze mois à venir) et B(2)(b) (cinq années consécutives au moins), lus p. 272, et reste dans la décision Q3, où la réduction de T et le minimum de cinq années avaient été dits au mainteneur (`actuary-1-avis-et-specification-670.md`, § 1, D-2). Deux défauts mineurs de rédaction : m-1 et m-2. |

Vingt décisions, vingt verdicts : toutes confirmées.

## 2. Constats de version

**Aucun.** Je n'ai trouvé, dans les décisions du lot et dans les lectures faites, ni défaut bloquant ou majeur, ni décision structurante dont le choix serait à reposer au mainteneur.

Ce que j'ai cherché sans le trouver, pour que l'absence de constat soit lisible :

- **un nombre faux** : σ_USP des trois méthodes, écarts, tableau du « chemin non prudent », exemple des volumes accrus : tous retrouvés par mesure ou par calcul (annexes A.1 et A.4) ;
- **un énoncé prêté à tort au règlement** : les passages de l'art. 149, de l'art. 218, de l'art. 220, de B(2), de B(4)(e) et de D(4)(d) que citent l'ADR 0024, le `.tex` et les messages du moteur sont conformes au JOUE que j'ai lu ; la seule imprécision va dans l'autre sens (m-1) ;
- **un écart entre l'ADR 0024 et le moteur** : la table, les cinq états, les messages, la trace à deux lignes, l'avertissement et la conformité d'un σ saisi sont ceux de l'ADR (lecture et mesure) ;
- **une acceptation à tort par le critère de la batterie sous Windows** : je n'en construis aucune ; les trois lectures L1 à L3 et la marge de R3 ne peuvent que refuser de trop.

Trois décisions du lot n'allaient pas de soi : D-143 (refus de l'activité soumise en partie, avec son coût : un refus dans un cas de primes où la formule du règlement donnerait exactement 2,7 %), D-153 (chemin non prudent accepté) et D-124 (aucune borne à la dérive d'une feuille admise). Elles ont été tranchées ou visées par le mainteneur du 23 au 25/12/2026, leur coût dit dans la question ou dans le tableau de visa, et aucun fait nouveau ne les touche : je ne les rends pas comme « décisions à reconfirmer ».

## 3. Défauts mineurs

Aucun ne change un résultat, une décision ni l'usage de la version.

- **m-1. Les trois exigences de données sont dites « celles de l'outil, non du règlement » ; c'est inexact pour la première.** `docs/latex/doc_tests_usp.tex:2883-2884`, et le commentaire de `R/engine.R:836-838` (« l'annexe XVII n'en dit rien »).
  - Pour les effets du système et le traitement des flux (exigences 2 et 3), l'annexe XVII est bien muette.
  - L'exigence 1 (années relevant toutes du même régime) est en revanche un cas de la représentativité que le règlement exige : « les données sont représentatives du risque de primes auquel l'entreprise d'assurance ou de réassurance est exposée pendant les douze mois à venir » (annexe XVII, B(2)(a), JOUE p. 272), et de même pour le risque de réserve (C(2)(a) et D(2)(a), p. 274-276). *Vérifié* par lecture des trois points.
  - `regulatory` l'écrivait dans sa lecture : « L'homogénéité de l'historique relève de la représentativité » (`regulatory-1-lecture-670.md`, § 7, D-2). Le document dit la même chose ailleurs, pour les années écartées : « motif de représentativité B(2)(a) ou C(2)(a) » (`docs/latex/doc_tests_usp.tex:2995-2997` et `3015-3016`). Le paragraphe de la péréquation s'en écarte donc sans raison.
  - Origine : « exigence de l'outil, non du règlement » a été décidé pour Q4 seulement (D-139) ; le `.tex` l'étend aux trois exigences.
  - **Je m'écarte ici de deux validations du 26/12/2026**, qui ont jugé cette phrase conforme : `regulatory-4-conformite-tex.md`, l. 29, et `actuary-5-validation-tex.md`, l. 85 (ma propre fiche).
  - Retouche suggérée : « la première applique à ce cas l'exigence de représentativité de B(2)(a), C(2)(a) et D(2)(a) ; les deux autres sont de l'outil, non du règlement ». Le texte de l'avertissement du moteur (« Exigences retenues par l'outil ») reste vrai et n'a pas à changer. À confirmer par `regulatory` (question Q-1).
- **m-2. Le remède « écarter les années antérieures » est donné sans renvoi ni précision par méthode.** `docs/latex/doc_tests_usp.tex:2885-2888`. (a) Pour la réserve n° 2, le document dit ailleurs ce qu'emporte un triangle réduit : D(2)(d) s'applique à la nouvelle première année d'accident, et l'exclusion se justifie au titre de l'art. 19, § 1, b) (l. 16878-16884) ; le paragraphe de la péréquation n'y renvoie pas. (b) Pour la réserve n° 1, une « année » est un exercice, dont les provisions d'ouverture portent encore des sinistres d'années d'accident antérieures : un exercice postérieur au changement de régime peut donc rester mêlé. Le texte général (« relèvent toutes de ce régime ») le couvre, sans le dire. Un `\ref` et une demi-phrase suffisent.
- **m-3. L'hypothèse de l'avis sur la réserve n° 2 n'a été ni reprise ni levée.** `actuary-1-avis-et-specification-670.md`, § 1, D-3, écrivait : « En réserve n° 2, répartir ces flux par année de développement peut contredire D(2)(h) (hypothèse). Cette répartition est à documenter par l'entreprise (art. 219(1)(e)(ii)). » Ni l'ADR 0024 (« Limites connues », l. 303-307), ni le `.tex` ne la mentionnent : le document chiffre la troisième exigence « en primes et en réserve n° 1 » seulement (l. 2894-2899) et ne dit rien de la manière dont les effets du système entrent dans un triangle de paiements cumulés. Je note que le mécanisme chiffré (volume gonflé) n'existe pas en réserve n° 2, où le résultat ne dépend pas de l'échelle du triangle ; la question est celle de la forme du développement. À ajouter aux limites connues, comme point non vérifié.

## 4. Questions pour un autre relecteur

- **Q-1, pour `regulatory`** (`docs/latex/doc_tests_usp.tex:2883-2884`) : l'exigence d'années d'un même régime est-elle, comme je le lis, une application de B(2)(a), C(2)(a) et D(2)(a) ? Si oui, « non du règlement » est à retoucher pour elle (m-1), contre son contrôle du 26/12 (`regulatory-4-conformite-tex.md`, l. 29).
- **Q-2, pour `regulatory`** (JOUE p. 94, art. 149, § 1) : ce paragraphe impose que les engagements soumis soient « identifiés, gérés et organisés séparément des autres activités ». Il n'est cité ni dans `regulatory-1-lecture-670.md`, ni dans le paragraphe du `.tex` ; les lectures du 29/11 et du 23/12 le rangeaient « sans objet : exigence de gestion ». Depuis CV-10, a-t-il une portée sur le motif du refus de l'activité soumise en partie (« l'annexe XVII […] ne précise pas les données à retenir », `R/engine.R:1214-1215`), ou doit-il au moins être cité ? Aucun nombre n'en dépend.
- **Q-3, pour `regulatory`** : je n'ai pas pu relire le règlement d'exécution (UE) 2015/2013 ni la directive. Si sa consultation les relit, les valeurs de la table (`R/engine.R:270-271`) et les citations du `.tex` (article 1er, considérant 2, article 2) auront leur second regard ; sinon elles n'en ont pas dans cette revue.
- **Q-4, pour `audit`** (étape 7) : `tests/juger_batterie_windows.R` hors des l. 381-476, que je n'ai pas lu, en particulier la liste fermée des SHA exemptés de la ligne « FIN », la lecture de `codes_de_sortie.txt` et les règles R11 à R14 (reconnaissance d'une p Monte-Carlo).
- **Pour `architect`**, sans question de fond : la prise de connaissance par le mainteneur de la précision de Q4 n'est attestée que par la transcription de la session (ADR 0024, « État au 25/12/2026 », premier point) ; le signalement « Consignation » de l'inventaire de `regulatory` porte déjà ce point.

## 5. Retour

- **Statut** : `partiel`. Les vingt décisions ont leur verdict et leurs preuves. Manque : la relecture directe du règlement d'exécution (UE) 2015/2013 et de la directive 2009/138/CE, inaccessibles depuis cette session ; plusieurs pièces du dossier B6 et la plus grande part du script de la batterie ne sont pas lues (§ 1.1).
- **Résultat** : 20 décisions confirmées, 0 renvoyée ; 0 constat de version ; 3 défauts mineurs ; 4 questions pour d'autres relecteurs.
- **Preuves**
  - *Vérifié par lecture de la source* : art. 148 et 149 (§ 1 à § 5), 218 et 220 du règlement 2015/35 au JOUE ; annexe XVII, B(2)(a), (b), (g), B(4)(e), C(2)(a), D(2)(a), D(4)(d) ; art. 148 modifié par 2026/269 (§ 2 b), § 3, § 4 ; définition de σ(res,s,annex) au § 5).
  - *Vérifié par mesure* (annexes A.1 à A.3) : σ_USP des trois méthodes pour une activité entièrement soumise et écarts au calcul avec l'annexe XIV ; identité sur données brutes et nettes et aux deux dates ; refus de `"en_partie"`, de `TRUE` et de l'absence ; avertissement ; trace ; conformité d'un σ saisi ; identité des verdicts et des p-values dans les trois méthodes ; effet au barème saisi et à c = 1 ; proportionnalité inverse de σ̂ à l'échelle des volumes ; distance minimale des réplications aux statistiques observées dans les sept références ; identité des passages des deux consolidations.
  - *Vérifié par calcul* (annexe A.4) : tableau du « chemin non prudent », bornes relatives, exemple des volumes accrus, ordre de grandeur de l'historique mêlé.
  - *Hypothèses* : le « v » de D(5)(d)(ii) est une coquille de conversion ; l'incertitude d'un σ estimé sur huit points vaut environ le quart de sa valeur (repère 1/√(2(n − 1)) = 0,27 pour n = 8, échantillon normal ; ni démontré ni simulé pour le modèle de la section B, où δ et γ sont estimés).
  - *Non vérifié* : valeurs et libellé de l'acte 2015/2013 ; art. 104, § 7, et 110 de la directive ; G(2) ; art. 147, § 3 à 5 ; rendu à l'écran des sous-titres de D-166.
- **Informations manquantes**
  - Statut comptable de la contribution de péréquation néerlandaise (prime acquise ou non), et manière dont les flux du système entrent dans un triangle de paiements : aucune source consultée, sources néerlandaises non essayées.
  - **Mesure à faire, hors du budget de deux minutes** : l'ADR 0024 donne pour hypothèse non mesurée qu'aucun test de l'outil ne décèle, à T = 8, un historique mêlant deux régimes. Protocole : simuler sous le modèle lognormal de la section B des séries de huit années, quatre à σ = 5 % puis quatre à σ = 2,7 %, volumes du jeu de contrôle ; 1 000 séries, B = 199, graines consignées ; relever par test le taux de rejet à α = 0,10, en regard du même taux sur 1 000 séries homogènes à 2,7 % ; intervalle de Clopper-Pearson sur chaque taux. Le document n'affirmant nulle part que les tests protègent de ce cas, la mesure n'est pas due pour la version ; elle dirait seulement si la phrase peut cesser d'être une hypothèse.
- **Décisions non résolues** : aucune dans ce lot. La question de l'écart-type à prendre dans Adjust(NP,s) (D-145) reste ouverte par construction ; elle revient au mainteneur le jour où le refus de `cdd_qualifiante = TRUE` serait levé.
- **Critères déclenchés** (`docs/agents/routage.md`, § 4)
  - *Deux lectures d'une source* : rattachement de l'art. 149, § 5, à l'annexe XVII (déjà tranché, CV-10) ; écart-type dans Adjust(NP,s) (D-145, sans effet). Ce n'est pas un problème de documentation disponible : le texte est lu, il admet les deux.
  - *Question qu'aucun test ni aucune source ne tranche* : traitement des flux de péréquation en réserve n° 2 (m-3).
  - *Changement de résultat* : aucun.
  - *Validité à T = 8 qu'aucun résultat exact ni aucune simulation ne tranche* : la détection d'un historique mêlé (ci-dessus), sans affirmation au document.
  - *Désaccord avec un autre expert* : un, de rédaction et sans effet sur un résultat : m-1 contredit le contrôle de `regulatory` du 26/12 et la validation d'`actuary` du même jour sur la phrase « celles de l'outil, non du règlement ». Aucun désaccord avec un ADR.
- **Constats hors périmètre** : aucun (critère de l'ADR 0018 : aucun).
- **Prochaine action recommandée** : porter Q-1 à Q-3 à `regulatory` dans sa consultation de la même étape ; si elle confirme Q-1, joindre m-1 à m-3 au passage de `docwriter` de la revue ; reprendre dans le protocole de la batterie de #678 le conseil de D-124 et la remarque de l'annexe A.2 sur `premium_interieur`.

## Annexes : mesures et calculs

Toutes les mesures : `LC_ALL=C.UTF-8`, `source("R/charger_moteur.R"); charger_moteur()`, puis `run_engine()` ; B = 99 ; jeux `tests/donnees/donnees_ln.csv` (huit années) et `tests/donnees/triangle_mw.csv` ; segment 1 de l'annexe XIV ; date de référence 2026-12-31 sauf mention ; un seul processus R à la fois, moins de deux minutes chacune. Scripts de travail dans le dossier temporaire de la session, hors dépôt, non versés ; chaque mesure est décrite ici assez pour être refaite.

### A.1 Activité déclarée entièrement soumise (D-139, D-143, D-144, D-150 à D-152)

| Appel | σ_USP « entièrement » | σ_USP `FALSE` | Écart |
|---|---|---|---|
| primes, brutes, 2026-12-31 | 0,1018528021 | 0,1062228021 | −0,004370 |
| primes, brutes, 2027-01-30 | 0,1018528021 | 0,1062228021 | −0,004370 |
| primes, nettes, 2026-12-31 | 0,1018528021 | 0,1062228021 | −0,004370 |
| primes, nettes, 2027-01-30 | 0,1018528021 | 0,1062228021 | −0,004370 |
| réserve n° 1 | 0,1062228021 | 0,1075528021 | −0,001330 |
| réserve n° 2 | 0,0271778536 | 0,0285078536 | −0,001330 |
| primes, brutes, T = 5 | 0,0714720418 | 0,0866520418 | −0,01518 |

- Contrôle à la main du mélange en primes : 0,81 × 0,1194108668 + 0,19 × 0,027 = 0,1018528021.
- Avertissements : 3 pour « entièrement », 2 pour `FALSE` ; le texte ajouté est celui de l'ADR 0024, point 6, avec « (0.027) » et « (0.05) » en primes.
- Trace en primes : « sigma brut (primes) de l'annexe XIV » 0,050, « remplace par l'ecart type de l'acte d'execution » ; « Ecart type de l'acte d'execution » 0,027, « reglement d'execution (UE) 2015/2013, article 1er, point a) ; art. 149, paragraphes 3 et 5 » ; σ réglementaire et retenu 0,027.
- Trace en réserve n° 1 au 2027-01-30, `cdd_qualifiante = FALSE` : calcul abouti, σ_USP 0,1062228 ; annexe 0,057, acte 0,050, effet −0,00133 ; barème « court, T = 8 », c = 0,81.
- σ standard saisi, « entièrement », primes : saisi 0,027, σ_USP 0,1018528021, `conforme = TRUE` ; saisi 0,05, σ_USP 0,1062228021, `conforme = FALSE`, valeur réglementaire 0,027 dans les deux cas ; ligne d'effet « sans objet : sigma standard saisi ».
- Barème long saisi, « entièrement », primes : σ_USP 0,0815224114, effet affiché −0,00943.
- Refus : `"en_partie"`, `TRUE` et l'absence rendent `ok = FALSE`, avec les messages de `R/engine.R:1184-1219`. `"en_partie"` avec un σ standard saisi (0,035) : refus aussi, aucun σ_USP, aucun avertissement de péréquation.
- Réserve n° 1 au 2027-01-30, « entièrement » : `cdd_qualifiante = TRUE` refusée, déclaration absente refusée ; ces résultats refusés ne portent pas l'avertissement de péréquation.
- Hors du segment désigné : en II-1, « entièrement » rend un calcul abouti, σ_USP `identical()` à celui de l'appel sans déclaration (0,1114524114), sans avertissement de péréquation.
- Valeurs mal formées en XIV-1 (`"Entierement"`, `"entièrement"`, `NA`, `"oui"`, `1`) : refus dans les cinq cas.
- Table des tests (`engine_table_tests()`), « entièrement » contre `FALSE`, comparaison gardée contre le vide (nombre de lignes égal et non nul, colonnes présentes) : en primes et en réserve n° 1, 54 lignes, dont 18 avec une p-value retenue ; seule la colonne `estimation` diffère, toutes les autres sont `identical()` (verdicts, p-values exactes, asymptotiques, Monte-Carlo et retenues, statistiques) ; en réserve n° 2, 25 lignes, dont 12 avec une p-value retenue, aucune colonne ne diffère.
- Échelle des volumes : volumes × 1,25, montants inchangés ; terme estimé 0,1194108668 → 0,0955286935, rapport 1,250000000027 ; effet sur σ_USP −0,01934 sur ce jeu.
- T = 10 : le jeu de contrôle n'a que huit années (« Profondeur T = 10 superieure au nombre d'annees fournies (8) »). Série de dix années construite pour cette seule mesure (les huit du jeu, précédées de deux années reprises des deux premières, volumes × 0,97, montants échangés) : σ_USP = 0,1048385965 pour « entièrement » comme pour `FALSE`, `identical()` ; c retenu 1 ; effet affiché 0, dont l'inverse vaut +Inf (zéro positif, non −0) ; l'avertissement est présent, et son texte reste vrai par sa condition sur c.

### A.2 Critère de la batterie sous Windows : distance des réplications aux statistiques observées (D-125)

Pour chaque référence de `tests/reference/` à la tête, plus petite valeur de |r − o| / (|r| + |o|) sur les colonnes de `bootstrap$stats_boot` dont le catalogue n'a pas de champ `extremes` :

| Référence | Dimensions | Colonnes continues | Distance minimale | Égalités exactes |
|---|---|---|---|---|
| `premium.rds` | 999 × 32 | 24 | 2,27e-05 (`SF`) | 0 |
| `premium_ii6.rds` | 999 × 32 | 24 | 2,27e-05 (`SF`) | 0 |
| `premium_net.rds` | 999 × 32 | 24 | 2,27e-05 (`SF`) | 0 |
| `premium_interieur.rds` | 999 × 32 | 24 | 1,64e-06 (`SF`) | 0 |
| `reserve1.rds` | 999 × 32 | 24 | 2,27e-05 (`SF`) | 0 |
| `reserve2.rds` | 999 × 13 | 7 | 2,8e-05 (`BP`) | 0 |
| `reserve2_trapeze.rds` | 999 × 13 | 7 | 1,27e-05 (`Origine`) | 0 |

La marge de R3 est de 1e-9 : aucune réplication des références n'en est proche. Une remarque sur `premium_interieur` : en relatif, la réplication de `SF` la plus proche est à environ 3,3e-06 de la statistique observée (deux fois la distance normalisée), soit moins de deux fois la dérive connue du poste sur ce cas (1,8e-06 sur deux feuilles, statistiques `BP` et `BP79`). Une dérive deux fois plus forte, sur cette réplication-là, changerait un décompte, donc une p Monte-Carlo d'un pas de 1/1 000, et le point 3 du critère arrêterait la batterie. C'est le comportement voulu ; cela dit seulement que la marge du poste est mince sur ce cas, à savoir avant la batterie de #678.

### A.3 Identité des deux consolidations (D-101, D-103)

Méthode : dans chaque fichier `.xhtml`, chaque image est remplacée par l'empreinte SHA-256 de son attribut `src` (toutes les images sont incorporées en `data:image/…;base64`, l'empreinte porte donc sur leur contenu), les balises sont retirées, les espaces normalisés ; puis comparaison des blocs.

| Bloc | 14.11.2024 | 30.1.2027 | Résultat |
|---|---|---|---|
| art. 149 | 8 536 caractères, 2 images | 8 536 caractères, 2 images | identiques |
| art. 218 | 5 645 caractères | 5 645 caractères | identiques |
| art. 220 | 1 877 caractères | 1 877 caractères | identiques |
| annexe XVII | 31 988 caractères, 85 images | 31 990 caractères, 85 images | une différence |

Seule différence de l'annexe XVII : « …telle que définie au paragraphe 4, point c); ii. [image] représente le montant suivant: » devient « …point c); ii. **v** [image] représente le montant suivant: », les deux images étant les mêmes de part et d'autre.

### A.4 Calculs refaits (D-153, D-139)

- Effet d'une déclaration « entièrement » faite à tort, (1 − c) × 0,023 en primes et (1 − c) × 0,007 en réserve, au barème court (c = 0,34 ; 0,51 ; 0,67 ; 0,81 ; 0,92 ; 1 pour T = 5 à 10) : 0,01518 ; 0,01127 ; 0,00759 ; 0,00437 ; 0,00184 ; 0 en primes, et 0,00462 ; 0,00343 ; 0,00231 ; 0,00133 ; 0,00056 ; 0 en réserve. Conformes à l'ADR 0024.
- Repère de la réassurance non proportionnelle en II-1, (1 − c) × 0,02 au barème long (c = 0,34 ; 0,43 ; 0,51 ; 0,59 ; 0,67 ; 0,74) : 0,0132 ; 0,0114 ; 0,0098 ; 0,0082 ; 0,0066 ; 0,0052. Conformes.
- Bornes relatives quand σ estimé tend vers 0 : 0,023 / 0,05 = 46 % ; 0,007 / 0,057 = 12,3 %. Conformes.
- Volumes accrus de 25 % : 0,81 × 0,05 × (1 − 1/1,25) = 0,0081. Conforme.
- Historique mêlé, quatre années à 5 % et quatre à 2,7 % : écart-type quadratique moyen √((0,05² + 0,027²)/2) = 0,0402, soit +0,0132 par rapport à 2,7 % ; × 0,81 × √(9/7) = +0,0121. Conforme à « environ 0,012 » (ordre de grandeur, non simulé).
