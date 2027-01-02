**Verdicts**
- **Point 1** (aide B(2)(e)) : **conforme**, à garder telle quelle. Deux remarques mineures facultatives.
- **Point 2** (puce « Textes liés ») : **exacte, mais incomplète sur un point**, le facteur NP avant le 30.1.2027. Mineur ; texte proposé plus bas.

Rien n'a été écrit dans le dépôt. Dans le clone `/tmp/claude-0/s/692414190370/scratchpad/regA/depot` (588a9a28), les trois patchs s'appliquent et `app.R` vaut bien `1ac975a33364d9043f58f3a8b2d4d50d`. Je n'ai lancé ni les tests ni l'application : le placement est jugé à la lecture du code.

## Point 1 : aide des primes, annexe XVII, B(2)(e)

**Texte du règlement**, identique mot pour mot dans les consolidations du 14.11.2024 et du 30.01.2027, et dans la version d'origine qui fait foi (`Règlement délégué.pdf`, JOUE L 12 du 17.1.2015, p. 272) :

> « (e) les pertes agrégées sont ajustées pour tenir compte des sinistres catastrophiques dans la mesure où le risque de ces sinistres est pris en considération dans les sous-modules «risque de catastrophe en non-vie» ou «risque de catastrophe en santé»; »

Le point est sous ▼B dans les deux consolidations. ►M1 (2016/467) n'y porte que sur le point (c) et le chapeau du point (d).

**Texte de l'aide** (`app.R`, l. 1277-1281) : « Pour le risque de prime, les pertes agregees sont ajustees pour tenir compte des sinistres catastrophiques dans la mesure ou le risque de ces sinistres est pris en consideration dans les sous-modules « risque de catastrophe en non-vie » ou « risque de catastrophe en sante » (annexe XVII, B(2)(e)) ; l'outil ne le verifie pas. »

| Critère | Verdict | Motif |
|---|---|---|
| Exactitude | conforme | Calque du texte, sans accents comme le reste de l'aide. La condition « dans la mesure où » est gardée. L'aide ne dit pas plus que le texte, qui ne fixe ni le sens ni la méthode de l'ajustement. |
| « l'outil ne le verifie pas » | conforme | Le document le dit aussi (`doc_tests_usp.tex`, l. 6811-6822, « Exigences de données non vérifiables par l'outil »). |
| Portée | sans ambiguïté | L'aide est commune aux primes et à la réserve n° 1. « Pour le risque de prime » ouvre la phrase et la gouverne. Les sections C et D n'ont pas d'exigence équivalente (aucune occurrence de « catastroph » dans les deux consolidations). La phrase est absente de l'aide du triangle, et le patch ajoute un test qui le vérifie. |
| Terme « pertes agregees » | sans ambiguïté | Il est défini trois lignes plus haut (« y_t = pertes agregees »). |
| Brut ou net de réassurance | sans contradiction | B(2)(e) vaut dans les deux cas, B(2)(c) comme B(2)(d). |
| Placement | bon | Après B(2)(f), avant « Methode risque de reserve 1 ». L'ordre (f) puis (e) n'est pas celui du texte, sans effet sur le sens. |

**Deux remarques mineures, critère ADR 0018 : aucun**
1. La clausule « l'outil ne le verifie pas » ne porte que sur B(2)(e). La phrase précédente, sur les dépenses de gestion (B(2)(f)), n'en a pas, alors que l'outil ne les vérifie pas non plus. Un lecteur pourrait en déduire le contraire. Cette lacune est antérieure au patch. Pour la combler (**texte que je propose**), remplacer la fin par : « (annexe XVII, B(2)(e)) ; l'outil ne verifie ni cet ajustement ni la prise en compte des depenses de gestion. » Il faudrait aussi modifier la chaîne `cat772` du test. Le texte actuel n'étant pas faux, cela ne justifie pas à soi seul une reprise.
2. Le commentaire du code (l. 1276) ne cite que la consolidation du 14.11.2024. Il est exact, et le texte est le même dans celle du 30.1.2027.

## Point 2 : puce « Textes liés » de `.claude/agents/regulatory.md` (l. 29)

**Exactitude**

| Élément | Verdict | Preuve |
|---|---|---|
| Article 149 | exact | « Systèmes de péréquation des risques en matière de santé ». Les paragraphes 3 et 4 font utiliser l'écart-type de l'acte d'exécution « en lieu et place » de celui de l'annexe XIV. Article sous ▼B dans la consolidation du 30.1.2027. |
| Règlement d'exécution (UE) 2015/2013 | exact | JO L 295 du 12.11.2015, p. 9, relu ce jour sur le site de l'Office des publications. Article premier : « 2,7 % pour le risque de primes en santé non-SLT », « 5 % pour le risque de réserve en santé non-SLT ». `SYSTEMES_PEREQUATION` porte ces valeurs. |
| « segment XIV-1 » | exact pour l'acte et pour l'outil | L'acte vise « l'assurance frais médicaux et la réassurance proportionnelle y afférente ». L'article 149(2) vise, lui, les segments 1, 2 et 3. La parenthèse peut faire croire qu'il se limite au segment 1. |
| Règlement (UE) 2026/269 | exact | Article 2 : « Il est applicable à partir du 30 janvier 2027 » (p. 94). Article 1er, points 29) et 39), sur les articles 117 et 148 : facteur NP « s'il existe une telle réassurance non proportionnelle pour ce segment précis, ou par un facteur de 100 % dans les autres cas ». |
| « ses déclarations » | à comprendre comme celles de l'outil | `reassurance_np` et `cdd_qualifiante` sont des déclarations de l'outil, pas du règlement. Même raccourci dans `CLAUDE.md`. |

**Complétude**
- **Les trois textes manquants sont bien ajoutés** (constat `audit-6` m-2 : art. 149, 2015/2013, facteur NP de 2026/269).
- **Reste un manque : le facteur NP avant le 30.1.2027.** La puce ne le cite qu'à partir de cette date, et la puce « Paramètres et barèmes » ne parle que des annexes II et XIV. Or l'article 117, paragraphe 3, le fixe déjà (consolidation du 14.11.2024) : « Dans le cas des segments 1, 4 et 5 visés à l'annexe II, le facteur d'ajustement pour la réassurance non proportionnelle est égal à 80 % ». L'article 148, paragraphe 3, le fixe à 100 % pour l'annexe XIV. Le moteur l'applique sur données nettes, donc il entre dans σ_USP.
- **Le risque de réserve n'est pas nommé.** À partir du 30.1.2027, 2026/269 y étend le facteur (art. 117 et 148, paragraphes 4 et 5, couverture pour développements défavorables).
- **Rien d'autre à ajouter.** Les actes 2016/467 (MSEP) et 2019/981 (annexes II et XIV) sont déjà couverts par les puces « Formules » et « Paramètres et barèmes ». Le règlement 2015/498, la directive et le code des assurances relèvent de la veille de `CLAUDE.md`, pas de ce que calcule le moteur.

**Texte que je propose** pour remplacer la puce. Il est dicté par moi : une autre consultation doit le relire.

> - **Textes liés** : facteur d'ajustement pour la réassurance non proportionnelle du paramètre standard, articles 117 et 148 du règlement délégué (paragraphe 3 ; à partir du 30.1.2027, paragraphes 3 à 5 dans leur version issue du règlement délégué (UE) 2026/269, facteur conditionnel, primes et réserves) et déclarations de l'outil qui en dépendent ; article 149 du règlement délégué et règlement d'exécution (UE) 2015/2013 (JO L 295 du 12.11.2015, p. 9, non versé à la racine : le lire sur EUR-Lex ou à l'Office des publications), écarts-types des systèmes de péréquation des risques en santé, que l'outil applique au segment XIV-1.

Gravité : mineur, sans effet sur un résultat. Critère ADR 0018 : aucun (fiche d'agent).

**Hors des deux points, même fiche, antérieur au commit 588a9a28** : la puce « Conditions » limite les exigences sur les données aux « points (b) à (e) des sections ». Elle omet B(2)(a), (f) et (g), C(2)(a), et D(2)(a) et (f) à (h). Ce sont par exemple les dépenses de gestion et les hypothèses de la méthode. Correction possible (**texte que je propose**) : « exigences sur les données (articles 218-220 et paragraphe 2 des sections B, C et D) ». Mineur, critère : aucun.

Je ne propose aucune issue : il n'y a pas d'écart entre le moteur et le règlement.

Fichiers : `/home/user/outil_usp/.claude/agents/regulatory.md` (l. 29-30), `/tmp/claude-0/s/692414190370/scratchpad/regA/depot/app.R` (l. 1269-1292), `/tmp/claude-0/s/692414190370/scratchpad/lotA/3-772.patch`.
