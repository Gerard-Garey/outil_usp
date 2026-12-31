**Verdict : les deux motifs sont conformes, aucune reprise nécessaire.** Aucun texte faux ni trompeur ; je ne dicte aucune correction.

**Lu**
- Annexe XVII, sections A, B et C en entier, dans les deux consolidations à la racine (14.11.2024 et 30.01.2027). Leur texte extrait hors formules est identique, à l'octet près (même md5 `e38f9f14…`) : les citations valent quelle que soit la date de référence.
- Les passages cités ne contiennent aucune formule. B(2)(b), B(3)(c) et (d), C(2)(b), C(3)(c) et (d) sont sous ▼B dans la consolidation du 14.11.2024 (les marqueurs M1 et C4 portent sur B(2)(c), B(2)(d) et C(2)(e)(ii)). Je n'ai pas relu les PDF du JOUE.
- Code : `/tmp/claude-0/s/524208687384/scratchpad/wt-732/R/engine.R`, md5 `9163fff54f958238464005ad8b5c78d4`, `.engine_defauts_forme()`, avec messages rendus par exécution (`Rscript`).

**Motif 1, « Serie ts de frequence %g (%s)… » : conforme**

| Élément du motif | Texte | Verdict |
|---|---|---|
| B/C(2)(b) | B : « les données sont disponibles pour cinq années d'accident consécutives au moins » ; C : « pour cinq exercices consécutifs au moins » | exact : l'unité est l'année, pas une fraction ni un multiple |
| B/C(3)(c) | B : pertes accumulées « durant une année d'accident donnée t », y_t ; C : montant du paragraphe 1, point a), « durant un exercice donné t », y_t | exact : un y_t par t |
| B/C(3)(d) | B : primes acquises « durant une année d'accident donnée t », x_t ; C : meilleure estimation « durant un exercice donné t », x_t | exact : un x_t par t |
| « annee d'accident (primes) » / « exercice (reserve no 1) » | vocabulaire respectif des sections B et C ; définitions A(1)(a) et A(1)(d) (« l'année au cours de laquelle… ») | exact, sections non croisées |
| « est exigee » | déduction de ces points et de A(1), sans citation littérale | fondé |

Rendu vérifié pour les fréquences 12 et 0,5 : dans les deux cas, le refus est justifié par le texte.

**Motif 2, « Series ts de periodes differentes… » : conforme**
- « x_t et y_t de meme rang doivent porter sur le meme exercice » : conforme à B/C(3)(a), (c) et (d), où le même indice t porte les deux grandeurs. Le motif ne cite aucun article, donc aucune citation n'est à corriger.
- « en reserve no 1, montant d'ouverture x_t date de la fin de l'exercice precedent » : exact. C(1)(b) définit x_t comme la meilleure estimation « au début de l'exercice » et C(3)(d) la rattache à l'exercice t. Le bilan de clôture de t − 1 en est la date usuelle ; le rattachement correct est bien l'exercice t.
- La distinction entre « Si les exercices different » et « Si seules les dates different » est nécessaire et juste. Sans elle, un utilisateur en réserve n° 1 garderait les dates communes et marierait l'ouverture de t + 1 avec y_t, contre C(1) et C(3).

**Observations mineures, sans reprise (ADR 0018 : aucun critère)**
1. Le motif 2 emploie « exercice » aussi pour les primes. Au sens strict de A(1)(d), l'exercice est l'année du paiement, et la section B parle d'« année d'accident ». C'est une imprécision de vocabulaire, sans effet : l'instruction (même année pour x_t et y_t) reste juste. Le motif d'ordre inverse et celui de zoo/xts font de même.
2. « Fournir une serie annuelle » ne dit pas comment. En réserve n° 1, un x_t infra-annuel ne se somme pas (c'est un montant d'ouverture, C(1)(b)). Le motif ne prescrit aucune agrégation, il n'est donc pas trompeur.
3. B(1) et C(1), dernier alinéa (« disponibles séparément pour chaque année d'accident » / « pour des exercices différents »), appuieraient aussi le motif 1. Leur absence n'est pas une erreur.

Aucune issue proposée. Aucun fichier du dépôt ni du worktree modifié.
