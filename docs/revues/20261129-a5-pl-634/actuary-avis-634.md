# Avis de l'agent `actuary` (IA) sur la lecture de l'issue #634 (art. 149, systèmes de péréquation). Préalable PL du créneau A5

*Fiche `actuary-approfondi`, sans Fable, 29/11/2026, versé intégralement par la session principale. Lecture seule : l'agent n'a écrit aucun fichier du dépôt, aucune issue, aucun commentaire ni commit. Script de mesure : `mesures/diag634.R`. Arbre : `claude/creneau-a5`, tête `7cbba79`. `R/engine.R` et le `.tex` sont identiques à `46d4972`.*

## 0. Synthèse

1. **Lecture recommandée : (a″).** Une déclaration en XIV-1 dont la réponse « soumise » fait refuser le calcul comme hors du domaine, sur le modèle de la CDD qualifiante. La porte de sortie défendable est **(b) minimale**, définie sur le **périmètre des données** et non sur l'activité de l'entreprise. Je **déconseille (a′) seule**. Ordre de préférence : (a″) > (b) minimale > (a′) > (b) complète.
2. **Sous (b)** :
   - b1 : ne pas mettre en œuvre la part soumise ;
   - b2 : retenir le seul périmètre soumis avec σ_HRES ;
   - b3 : la valeur de l'acte d'exécution ;
   - b6 : même traitement en Merz-Wüthrich.
   La version minimale est défendable. Elle supprime b1 et ramène b2 à un seul cas.
3. **Requalification de #634** :
   - sous (a′) ou (a″) : E4, gravité mineure ;
   - sous (b) : E1 et E4, « majeur » admissible à l'échelle de la conformité.
   Dans les deux cas, je déconseille l'urgence de fond : l'erreur va dans le sens prudent, la population n'est pas établie, et l'issue est déjà dans la branche ouverte.
4. **Effet sur les tests : confirmé pour les p-values et les verdicts (mesuré).** Mais il faut nuancer « aucun effet » : sous (b), les **estimations de trois diagnostics** changent, d'un facteur exact égal au rapport σ_USP outil / σ_USP (b).

## 1. Question 1 : quelle lecture

### 1.1 Faits que j'ai vérifiés moi-même

- **Art. 149, § 1 à 5** : prose relue dans le consolidé, conforme au rapport de `regulatory`. Points utiles :
  - § 3 et § 4 : « en lieu et place de l'écart type […] du segment figurant à l'annexe XIV […] aux fins du calcul de l'écart type […] visé à l'article 148, paragraphe 1 » ;
  - § 5 : « remplacer les écarts types […] **des activités soumises** à un système de péréquation par des paramètres spécifiques à l'entreprise conformément à l'article 104, paragraphe 7 » ;
  - § 2, (b) ii) B et (c) ii) B : le ratio est mesuré « y compris tout changement induit par ledit système ».
- **Art. 218(1)(c)** (« pour chaque segment figurant à l'annexe XIV ») et **art. 220(1)** : aucune méthode n'est attribuée à l'art. 149(5).
- **Je n'ai pas relu** les formules σ′ en image, ni le règlement d'exécution (UE) 2015/2013. Je reprends sur ces points la lecture de `regulatory`.
- **σ_USP est affine en σ_std.** J'ai relancé `mesures/hres.R` et retrouvé les chiffres au bit près :
  - primes : 0,1062228021 → 0,1018528021 ;
  - réserve n° 1 : 0,1075528021 → 0,1062228021.
  Contrôle arithmétique : 0,81 × 0,1194109 + 0,19 × σ_std.
- **Restitution d'un σ saisi** : 0,05 (0,057 en réserve), avec `conforme = FALSE`. Mesuré.
- **Les sept cas de référence sont en annexe II** (relu dans `$metadata`) : aucun n'est touché par une valeur de XIV-1.

### 1.2 Sens du mélange

B(4), C(4) et D(4) font une moyenne de crédibilité. Le terme standard y tient le rôle d'**estimation collective de la classe de risque à laquelle appartiennent les données**. Sur des données d'activité soumise à la péréquation (pertes après transferts du système), la classe de risque est celle des activités qu'atténue le système. L'AEAPP l'a calibrée à 2,7 % et 5 %. La mêler à 5 % ou 5,7 %, valeurs calibrées sur une activité non atténuée, revient à prendre le mauvais collectif.

Le principe de l'outil (`.tex`, l. 2658-2662) exige que le terme standard soit le paramètre que σ_USP remplace dans le même SCR. Pour ces activités, l'art. 149(3)-(4) impose 2,7 % et 5 % dans ce SCR, et ce point relève du texte, non de l'interprétation.

**Conséquence actuarielle.** Si l'outil calcule sur de telles données, il doit mêler à σ_HRES. Rien ne l'oblige en revanche à calculer. (a″) et (b) respectent toutes deux le principe. **(a′) seule ne le respecte pas** : un utilisateur de XIV-1 qui fournit des données soumises obtient sans message un σ_USP mêlé au mauvais collectif. De plus, la restitution « valeur réglementaire 0,05, non conforme » d'une saisie de 2,7 % prête au règlement une valeur standard que l'art. 149(3) remplace pour ces activités.

### 1.3 Cohérence avec le SCR et prudence

- Δ = (1 − c)(σ_annexe − σ_HRES) ≥ 0, parce que l'art. 149(2) borne σ_HRES par la valeur de l'annexe. L'erreur actuelle est donc **prudente** : elle ne peut pas conduire à sous-estimer le capital.
  - au pire, à T = 5 : 0,0152 en primes ;
  - à T = 8 : 0,00437 (primes) et 0,00133 (réserve) ;
  - nulle pour T ≥ 10.
- Ce σ_USP surévalué rendrait l'USP inutile plutôt que dangereux, puisque son adoption est facultative.
- **(b) ouvre un chemin non prudent.** Une déclaration « soumise » faite à tort abaisse σ_USP de (1 − c) × 0,023 en primes, et l'outil ne peut pas vérifier cette déclaration. Le précédent existe : réassurance non proportionnelle déclarée présente à tort, ADR 0019. Ce risque n'existe ni sous (a′) ni sous (a″).
- (b) suppose aussi une donnée attestée et invérifiable : les pertes doivent inclure les transferts de péréquation, sinon les données et le collectif ne sont pas de la même classe.

### 1.4 Population concernée

- **Vérifié par `regulatory`** : aucun système français n'est désigné. Seul l'est le système néerlandais (Zvw, *basisverzekering*), en XIV-1.
- **Non vérifié** : qu'une entreprise contrôlée par l'ACPR exerce cette assurance. Il est plausible que la population de l'outil, destiné à un dossier ACPR, soit vide.
- **Hypothèse (non vérifiée)** : un assureur néerlandais typique exerce dans la même ligne d'activité 1 de l'assurance de base, soumise, et de l'assurance complémentaire (*aanvullende verzekering*), non soumise. Le cas courant serait alors celui d'une activité **soumise en partie**, ce qui compte pour la version minimale (§ 2.4).

### 1.5 À T = 8

T n'agit que par c = 0,81 (barème court, XIV-1). Δ est déterministe et exact : il ne comporte aucune erreur d'estimation ni Monte-Carlo.

Pour comparer les ordres de grandeur : Δ représente 4,3 % de σ_USP en primes. La largeur relative de l'IC bootstrap à 90 %, sur le même jeu, vaut 0,74 (mesuré), et sa couverture est inférieure au nominal à T = 8 (`.tex`, ligne G2). Δ est donc d'un ordre de grandeur inférieur à l'incertitude d'estimation. Cet argument pèse sur l'**urgence**, **pas sur la justesse** : un biais systématique de nature réglementaire ne se compense pas par la dispersion.

### 1.6 Recommandation

**(a″)**, pour quatre raisons :

- **Cohérence avec le principe du mélange** : pas de sortie mêlée au mauvais collectif.
- **Précédent exact** : CDD qualifiante sous 2026/269. La question du terme standard du mélange y est laissée sans réponse par l'outil, la déclaration « présente » fait refuser le calcul, σ standard saisi compris (`.tex`, l. 2722-2727). Même logique pour la borne du 1.1.2020.
- **Aucune prise de position** sur le pont d'interprétation que (b) exige, pour une population non établie : méthode de l'annexe XVII appliquée à un sous-périmètre que A(2) ne connaît pas, et art. 220 muet sur l'art. 149(5).
- **Aucun chemin non prudent.**

Modalités (décision de forme pour `architect` et le mainteneur) :

- **Déclaration exigée en XIV-1 seulement**, là où elle agit. C'est ma préférence actuarielle, car la protection ne vaut que si la question est posée. Elle est sans effet sur les sept cas de référence, tous en annexe II.
- **Refus σ standard saisi compris.** Sinon la saisie de 2,7 % resterait restituée « non conforme » à 0,05.
- **Message de refus** citant l'art. 149(3)-(5) et le règlement d'exécution (UE) 2015/2013.
- **Contrainte de plan** : (a″) touche `R/engine.R` et un contrat partagé (`engine_valider_declarations()`, `$metadata`). La fiche A5 (l. 5177) l'exclut aujourd'hui, sauf pour (b). Il faut une décision expresse d'élargir le périmètre (circuit 2 allégé). Si le mainteneur refuse de toucher le moteur dans A5, (a′) est le **minimum acceptable**, à condition que la phrase de portée dise aussi que la valeur réglementaire et la conformité restituées ne valent pas pour ces activités.

## 2. Question 2 : sous-questions de (b)

### 2.1 b1 : activité soumise en partie, deux parts de volumes

D'accord avec `regulatory` : deux parts sont nécessaires, une en primes et une en réserve. Ce sont les mesures de volume de l'art. 147 à la date de référence, non des volumes historiques. **Je déconseille de mettre en œuvre ce cas.**

- **Hétérogénéité des données.** Une estimation sur des données mêlées (soumises et non soumises), dont la part varie au fil des T années, viole l'homogénéité que suppose le modèle de la section B (σ constant sur le segment). Les deux sous-populations ont des volatilités standard dans un rapport d'environ 1,85 en primes. À T = 8, je n'attends pas des tests d'hétéroscédasticité de l'outil une puissance suffisante pour déceler cet écart. **Hypothèse, non mesurée.**
- **Incohérence du collectif.** σ′ est une moyenne **linéaire** pondérée par les volumes, soit une borne supérieure de l'écart-type du portefeuille mêlé (corrélation parfaite). L'estimateur sur données agrégées, lui, mesure une volatilité diversifiée. Les mêler est prudent mais incohérent.

### 2.2 b2 : périmètre des données

**Ma préférence actuarielle : le seul périmètre soumis, avec σ_HRES comme terme standard.**

- Les données et le collectif sont alors de la même classe.
- L'art. 149(1) impose que ces engagements soient « identifiés, gérés et organisés séparément » : les données séparées existent.
- L'art. 149(5) vise « les écarts types […] des activités soumises » (σ_HRES), non σ′.

Le σ_USP obtenu remplacerait σ_HRES dans la formule σ′ du SCR, hors de l'outil, qui devrait le dire. Le choix entre ce périmètre et le segment entier avec σ′ (lecture A(2) et B(1)) reste une **interprétation** : `regulatory` la décrit, le mainteneur tranche.

### 2.3 b3 et b6

- **b3 : d'accord**, σ(·,s,HRES) est la valeur de l'acte. L'art. 149(2)(e) (« degré de diversification moyen existant au niveau des entreprises ») et (h) (valeur rendue publique) font de cet écart-type une valeur de marché, non une estimation propre à l'entreprise.
- **b6 : d'accord**, D(4)(d) est touché comme C(4)(e). Le triangle doit porter sur le même périmètre, et la même déclaration vaut pour `reserve2`.
- **b4 et b5 : sans effet**, d'accord.

### 2.4 Version minimale

**Elle est défendable**, et je recommande de la formuler sur le **périmètre des données fournies** :

- « activités non soumises seulement » : valeur de l'annexe XIV ;
- « activités soumises au système désigné seulement » : 2,7 % ou 5 % ;
- « données mêlées » : refus.

Pour une activité entièrement soumise, les deux lectures de b2 coïncident (segment = périmètre soumis, σ′ = σ_HRES), et b1 disparaît.

**Limite.** Pour une entreprise soumise en partie qui fournit des données du seul périmètre soumis, la formulation s'appuie sur la lecture « périmètre soumis » de b2. Pour n'en prendre aucune, il faudrait restreindre à « activité du segment entièrement soumise », ce qui refuserait probablement le cas néerlandais typique (§ 1.4, hypothèse).

## 3. Question 3 : requalification de #634 (ADR 0018)

- **Sous (a′) ou (a″) : E4.** La portée est muette sur une limite que le texte rend pertinente, et la restitution « valeur réglementaire 0,05 » est trompeuse pour ces activités. Gravité **mineure** du point de vue actuariel : aucun σ_USP faux dans le domaine déclaré. L'issue reste gardée (E4 suffit), dans le créneau A5 où elle est déjà.
- **Sous (b) : E1 et E4 établis par la mesure.** « Majeur » est admissible à l'échelle de la conformité. Du point de vue actuariel, je le qualifierais de modéré : biais prudent, au plus 0,0152 (T = 5), 0,0044 à T = 8, nul à T ≥ 10, sur une population non établie.
- **Urgence.** La condition littérale de l'ADR 0018, § 5.1 est remplie sous (b), puisque v3.1.0 est concernée. Je recommande pourtant de ne pas en tirer de traitement urgent de fond (ni correctif rapide, ni réordonnancement), parce que :
  - aucune sous-estimation du capital n'est possible ;
  - aucune entreprise ACPR exposée n'est établie ;
  - l'issue est déjà à l'étape 2 de la branche ouverte.
  Le mainteneur peut requalifier dans les deux sens (ADR 0018, § 3.3). Le traitement à l'étape 2 après PL suffit.

## 4. Question 4 : effet sur les tests, p-values et verdicts

**Confirmé pour les p-values et les verdicts (mesuré).** Sur `tests/donnees/donnees_ln.csv`, XIV-1, 31.12.2026, B = 99, j'ai comparé la valeur de l'annexe et la valeur HRES saisie, en primes et en réserve n° 1 :

- **Toutes les colonnes** d'`engine_table_tests()` sont identiques (`identical()`), sauf `estimation` : statistiques, trois p-values, erreur MC, p_min, p_min_mc, p retenue, nature, verdict, commentaire, `inoperant`. Également identiques : `res$controles`, et les colonnes `fort_ecart_sigma` et `plus_influente` de l'influence.
- **Trois diagnostics changent d'estimation** (type `diagnostic`, sans p-value ni verdict), d'un facteur **exact** égal à σ_USP outil / σ_USP (b) :
  - « Sensibilité au retrait d'une année (jackknife) », écart relatif max : 0,13506 → 0,14086 ;
  - « Largeur relative de l'IC bootstrap 90 % » : 0,74024 → 0,77200 ;
  - « Largeur relative de l'IC bootstrap 90 % (delta fixé à delta estimé) » : 0,73382 → 0,76530.
  - Facteur : 1,042905 en primes, 1,012521 en réserve.
  - Raison (code lu) : leurs numérateurs ne dépendent pas de σ_std, leurs dénominateurs sont σ_USP (`R/engine.R`, l. 19093-19097).
- **Lecture contre des repères.** Ces estimations se lisent contre les repères conventionnels de 10 % et 20 % (jackknife) et la coloration à `REPERE_INFLUENCE_SIGMA` = 0,10. Aucun franchissement sur ce jeu, mais un franchissement est possible sur d'autres données. Il faut aussi joindre au tableau de (b) les IC bootstrap sur l'échelle σ_USP (translatés de −Δ) et les σ_USP du jackknife (translatés de −Δ).
- **Merz-Wüthrich** : `mw_tests()` (l. 17152-17823) ne lit pas σ_USP (vérifié par recherche dans le code, non mesuré).
- **Sous (a″)** : aucun résultat pour un cas déclaré « soumis » (refus) ; aucun changement ailleurs.

Le rapport de `regulatory` (« aucune p-value ni aucun verdict ne dépend de σ_std ») est donc **exact mais incomplet** sur les grandeurs restituées.

## Retour

- **Statut** : `revue requise`. Il reste deux décisions du mainteneur : la lecture, et l'entrée du moteur dans le périmètre d'A5 sous (a″). Les preuves prévues pour mon avis sont réunies (texte relu, mesures exécutées), hors les limites listées ci-dessous.
- **Résultat** :
  - Q1 : (a″) recommandée ; (b) minimale, sur le périmètre des données, défendable ; (a′) seule déconseillée.
  - Q2 : b1 non mis en œuvre ; b2 sur le périmètre soumis avec σ_HRES ; b3 = valeur de l'acte ; b6 identique.
  - Q3 : E4 et mineur sous (a′)/(a″) ; E1, E4 et « majeur » admissible sous (b) ; urgence de fond déconseillée.
  - Q4 : p-values et verdicts inchangés ; trois estimations de diagnostics changent sous (b).
- **Preuves** :
  - **Vérifié** :
    - prose de l'art. 149 § 1-5, de l'art. 218(1)(c) et de l'art. 220(1), dans le consolidé à la racine ;
    - `usp_parametre_standard()` (l. 1026-1112) : σ toujours tiré de l'annexe ;
    - relance de `mesures/hres.R` : chiffres de `regulatory` retrouvés au bit près ;
    - script de comparaison `mesures/diag634.R` : `identical()` des colonnes d'`engine_table_tests()` hors `estimation`, facteurs 1,042905 et 1,012521 ;
    - annexe et segment des sept `.rds` de référence : tous en annexe II ;
    - précédent CDD au `.tex`, l. 2722-2727 ; principe du mélange, l. 2658-2662.
  - **Hypothèses** :
    - coexistence de l'assurance de base et de l'assurance complémentaire dans la ligne d'activité 1 des assureurs néerlandais ;
    - faible puissance, à T = 8, des tests d'hétéroscédasticité contre un mélange à part variable (non mesurée) ;
    - σ′ linéaire comme borne supérieure de l'écart-type agrégé (inégalité triangulaire, sous des poids égaux aux volumes).
  - **Non vérifié** : formules σ′ en image et règlement d'exécution 2015/2013 (je reprends `regulatory`) ; exposition d'une entreprise ACPR à la Zvw ; effet sur `reserve2` (code lu, non mesuré).
- **Informations manquantes** : sources néerlandaises (refusées par le réseau, selon `regulatory`) ; version consolidée de la directive 2009/138/CE.
- **Décisions non résolues** (le mainteneur, sur proposition d'`architect` pour la forme) :
  1. la lecture : (a′), (a″) ou (b) ;
  2. sous (a″) ou (b) : élargir A5 à `R/engine.R` et au contrat de déclarations ;
  3. déclaration exigée ou facultative en XIV-1 ;
  4. sous (b) : lecture de b2 (`regulatory` décrit, le mainteneur tranche) ;
  5. requalification de #634 en gravité et urgence.
- **Critères déclenchés** (`routage.md`, § 4) :
  - deux lectures d'une source (art. 149(5) face à A(2) et l'art. 220). Ce n'est pas un problème de documentation disponible : le texte ne tranche pas ;
  - changement de résultat sous (b) : σ_USP et trois estimations de diagnostics ;
  - contrat partagé et ADR nouveau sous (a″) ou (b) ;
  - aucun désaccord avec `audit` ni avec un ADR. Un écart de complétude avec `regulatory` sur la Q4 (diagnostics), sans désaccord de fond.
- **Constats hors périmètre** :
  1. Rapport de `regulatory`, § 4 : « aucune p-value ni aucun verdict ne dépend de σ_std » est exact mais omet les trois estimations de diagnostics, qu'il faut joindre au tableau avant / après si (b) est retenue. Critère : aucun (complément d'un rapport, sans affirmation fausse). Preuve : mesure du § 4.
  2. Corps de #634, « six cas de référence » : il y en a sept depuis #567. Critère : aucun. Preuve : `ls tests/reference/`.
  3. Fiche A5, l. 5183 et 5198, « références identiques attendues » : sous (a″) comme sous (b), de nouveaux champs de `$metadata` modifieraient la structure des `.rds`. Je rejoins C-8 de `regulatory`. Critère : E6 possible ; information, à vérifier par `audit`. Preuve : précédent `73fd059` cité par `regulatory`, non relu par moi.
- **Prochaine action recommandée** : verser cet avis avec le rapport de `regulatory` dans `docs/revues/20261129-a5-pl-634/`. Soumettre au mainteneur les décisions 1 à 5. Si (a″) ou (b) est retenue, faire rédiger par `architect` l'ADR sur le modèle de l'ADR 0019, puis lancer `coder-approfondi` en `high`, avec un tableau avant / après qui inclut les trois diagnostics sous (b).
