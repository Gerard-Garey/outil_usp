*Rédigé par l'agent actuary (IA). Avis et spécification en amont de #670 (P26, B6), 25/12/2026, tête `74674d9`. Lecture seule : aucun fichier du dépôt ni issue écrits. Deux prototypes du moteur et les scripts de mesure sont hors dépôt.*

# Avis d'actuaire et spécification, #670

## 0. Conclusions

1. **La condition 4.1.0 peut être tenue (vérifié par exécution).** L'option A la tient strictement. L'option B la tient à un champ de `metadata` près. Aucun arrêt ni passage en 5.0.0.
2. **Précision nécessaire.** « Résultat `identical()` à 4.0.0 » n'est vrai que de `parametre_final`, donc de σ_USP. L'objet complet diffère déjà de `v4.0.0` à la tête actuelle, avant #670 : verdict de Bartels OK → INFO en lognormal, et plusieurs `detail`. Le mainteneur a accepté ce point (E-24/12 (B4, séance), 3). La référence de #670 est donc double :
   - objet complet : identique à la **tête d'avant #670** ;
   - σ_USP et trace : identiques à **`v4.0.0`**.
3. **Forme recommandée : option A.** `activite_perequation` admet deux valeurs de plus, `"entierement"` et `"en_partie"`. `FALSE` et `TRUE` gardent leur sens. Aucun `.rds` à patcher.
4. **D-1 à D-4** :
   - D-1 : un seul état pour le segment ;
   - D-2 : état à la date de référence, avec une exigence de données sur les années fournies ;
   - D-3 : données après effets du système ;
   - D-4 : mots de l'acte repris, sans choisir.
5. **Chemin non prudent** : réel, borné à (1 − c) × 0,023 en primes et (1 − c) × 0,007 en réserve, nul dès T = 10. Il ne suffit pas à écarter le calcul. Il appelle un avertissement, une trace chiffrée et des exigences de données.

## 1. Avis sur D-1 à D-4

### D-1. État par segment ou par risque

| Option | Effet |
|---|---|
| **(a) Un état pour le segment** | « Entièrement » : aucun engagement non soumis, ni en cours, ni en provisions. Une entreprise soumise en primes, mais qui garde d'anciennes provisions non soumises, est refusée partout |
| (b) Un état par risque calculé | Primes calculées et réserve refusée dans ce même cas |

**Recommandation : (a).**
- **Texte** : l'art. 149(3) et (4) parle des « activités d'une entreprise d'assurance dans un segment s ». Les provisions sont des engagements du segment.
- **Actuariat** : les deux lectures ne divergent que si des contrats non soumis ont existé récemment. C'est le cas où un historique de 5 à 8 ans risque de mêler deux régimes (hypothèse).
- **Usage** : la réponse ne change pas quand on change de méthode.
- **Coût à dire au mainteneur** : (a) refuse un cas de primes où σ′ vaudrait exactement 2,7 %.
- L'option (b) ne demanderait aucun argument de plus, chaque appel portant sur un seul risque. Seul le libellé changerait.

### D-2. À quelle date

| Option | Effet |
|---|---|
| **(a) À la date de référence, plus une exigence de données écrite** | L'état fixe le paramètre standard. Les années fournies doivent relever du même régime, sinon l'entreprise réduit T |
| (b) État exigé sur toutes les années | Deux notions dans une réponse ; refus d'une entreprise pourtant entièrement soumise au sens du texte |
| (c) Date de référence seule | L'homogénéité de l'historique n'est signalée nulle part |

**Recommandation : (a).**
- L'écart-type remplacé est celui du SCR à la date de référence.
- Les données relèvent d'exigences distinctes : B(2)(a), C(2)(a) et D(2)(a) demandent qu'elles soient représentatives des douze mois à venir (relu au consolidé).
- **Sens de l'erreur, si l'historique est mêlé** (ordre de grandeur calculé, non simulé) : 4 années à 5 % et 4 à 2,7 % relèvent σ_USP d'environ 0,012 à T = 8. L'erreur est prudente si le régime ancien est le plus volatil (hypothèse).
- Réduire T abaisse c, avec un minimum de 5 années.
- Je n'attends pas des tests de l'outil qu'ils décèlent un historique mêlé à T = 8 (hypothèse, non mesurée).

### D-3. Flux de péréquation dans les données

| Option | Effet |
|---|---|
| **(a) Données après effets du système, présentées comme cohérence retenue par l'outil** | Données et terme standard de la même classe de risque |
| (b) Ne rien exiger, le signaler | Fidèle au silence de l'annexe XVII, mais laisse le plus gros écart possible |
| (c) Données avant effets | Données non atténuées mêlées à un écart-type atténué |

**Recommandation : (a).** L'art. 149(2) définit l'écart-type de l'acte ainsi (relu) :
- **primes** (b)(ii)(B) : sinistres « y compris tout changement induit par ledit système », rapportés à la prime acquise ;
- **réserve** (c)(ii)(B) : les effets du système sont inclus **au numérateur et au dénominateur**.

**Point sensible : la convention sur x_t.** σ estimé est inversement proportionnel à l'échelle de x_t (vérifié : x_t × 1,5 donne σ / 1,5). Si la contribution de péréquation est ajoutée à x_t mais pas au volume du SCR, σ_USP est trop faible. À T = 8, pour un σ estimé de 5 % :

| x_t gonflé de | 10 % | 25 % | 50 % |
|---|---|---|---|
| Effet sur σ_USP | −0,0037 | −0,0081 | −0,0135 |

Cet effet peut dépasser celui de la déclaration elle-même (0,00437). Exigence : **x_t suit la même définition que la mesure de volume de l'art. 147 à laquelle σ_USP est appliqué**.
- Je n'ai pas vérifié si la contribution néerlandaise est une « prime acquise ».
- En réserve n° 2, répartir ces flux par année de développement peut contredire D(2)(h) (hypothèse). Cette répartition est à documenter par l'entreprise (art. 219(1)(e)(ii)).

### D-4. Réassurance proportionnelle acceptée

| Option | Effet |
|---|---|
| **(a) Reprendre les mots de l'acte, sans choisir** | L'entreprise qualifie et documente. Le `.tex` dit que le texte ne précise pas |
| (b) Soumise dès que l'assurance couverte l'est | Lecture large, abaisse σ_USP, sans appui écrit |
| (c) Refuser la réassurance acceptée | Contraire à l'article 1er de l'acte, qui la vise |

**Recommandation : (a).** Aucun effet sur la formule. Citer l'article 1er du règlement d'exécution (UE) 2015/2013 avec l'art. 149, qui ne nomme que les entreprises d'assurance.

## 2. Chemin non prudent par déclaration invérifiable

**Déclaration « entièrement » faite à tort, activité en réalité non soumise.** Effet exact, indépendant des données :

| T | c | Primes | Réserve n° 1 et n° 2 | Repère : NP déclarée à tort, II-1 |
|---|---|---|---|---|
| 5 | 0,34 | −0,01518 | −0,00462 | −0,0132 |
| 6 | 0,51 | −0,01127 | −0,00343 | −0,0114 |
| 7 | 0,67 | −0,00759 | −0,00231 | −0,0098 |
| 8 | 0,81 | −0,00437 | −0,00133 | −0,0082 |
| 9 | 0,92 | −0,00184 | −0,00056 | −0,0066 |
| 10 | 1,00 | 0 | 0 | −0,0052 |

T = 5 à 8 mesurés en primes et réserve n° 1 ; réserve n° 2 mesurée à T = 8 seulement. Le reste, dont la colonne NP, est calculé en forme close.

**En relatif, sur σ_USP** :

| σ estimé (corrigé) | Primes T = 5 | Primes T = 8 | Réserve T = 5 | Réserve T = 8 |
|---|---|---|---|---|
| 2,7 % | −36,0 % | −13,9 % | −9,9 % | −4,1 % |
| 5 % | −30,4 % | −8,7 % | −8,5 % | −2,6 % |
| 10 % | −22,7 % | −4,8 % | −6,5 % | −1,4 % |

- Borne quand σ estimé tend vers 0 : −46 % en primes, −12,3 % en réserve.
- Sur `donnees_ln.csv` à T = 8 : −4,1 % et −1,2 %.

**Autres erreurs**
- Activité soumise **en partie** déclarée « entièrement » : (1 − c) × w × l'écart, w étant la part non soumise. À T = 8 et w = 30 %, −0,00131 en primes, par rapport à un mélange fait avec σ′, que l'outil ne calcule pas.
- « Non soumise » déclarée à tort : même montant, dans le sens **prudent**.

**Avis : l'argument n'est pas suffisant pour refuser. Je révise sur ce point mon avis du 29/11.**
- L'outil accepte déjà des déclarations invérifiables qui abaissent σ_USP. Celle-ci pèse moins que la réassurance NP en II-1 dès T = 6, et plus à T = 5.
- L'effet est borné, connu et nul dès T = 10.
- Aucun test ne peut contrôler la déclaration. Un σ estimé loin de 2,7 % ne la dément pas : c'est l'objet même d'un paramètre propre. N'ajouter aucun « test de cohérence ».

**Protections à offrir**
1. **Déclaration sans valeur par défaut**, `TRUE` toujours refusé.
2. **Avertissement du moteur**, dans `validation$avertissements`, pour le seul état « entièrement ». Le bandeau de l'application et le rapport figé affichent déjà ce champ.
3. **Trace** : écart-type de l'annexe et de l'acte sur deux lignes, plus une ligne donnant l'effet de la déclaration sur σ_USP.
4. **Exigences de données** écrites près de la question et au `.tex` (D-2, D-3).
5. **Pas de ligne dans `engine_derogations()`** : appliquer la valeur de l'acte n'est pas une dérogation.

## 3. Forme de la déclaration

### Options

- **A. Valeurs supplémentaires** : `FALSE` / `"entierement"` / `"en_partie"`. `TRUE` bien formé, mais refusé là où la déclaration est exigée. `metadata$activite_perequation` porte la valeur déclarée.
- **B. Second argument** : `TRUE` accompagné de `etendue_perequation = "entiere"` ou `"partielle"`, avec un champ de `metadata` de plus.
- **C. Argument nouveau à trois valeurs, l'ancien conservé** : deux arguments pour une même réponse, donc conflits possibles. Écartée, non prototypée.
- **A bis. Garder un champ logique** (`TRUE` pour « entièrement »). Écartée : la trace ne distinguerait plus un `TRUE` refusé d'un « entièrement », et l'état déclaré serait perdu.

### Condition 4.1.0, mesurée sur prototypes

Cas : 3 méthodes × (XIV-1 `FALSE`, II-1 sans déclaration, II-1 `TRUE`, XIV-2 `TRUE`), B = 99.

| Exigence | A | B |
|---|---|---|
| Objet complet `identical()` à la tête d'avant #670, hors champs d'exécution | **oui, 12/12** | non ; oui hors le champ ajouté |
| `parametre_final` `identical()` à `v4.0.0` | oui, 12/12 | oui |
| `TRUE` et absence en XIV-1 | refusés | refusés |
| Objet 4.0.0 relu par `engine_parametre_standard()`, `engine_derogations()` et `rapport_html()` | **accepté, 12/12**, tableau du paramètre standard identique | accepté, 12/12, idem |
| Sept `.rds` | **conformes, 0 feuille différente** | 7 non conformes (champ ajouté) : patch non numérique |
| `test_texte_2026_269.R`, `test_date_reference.R` | 17/17 et 31/31 | 17/17 et 31/31 |

**Les deux options tiennent la condition.** Le mécanisme est prouvé ; le code définitif devra refaire ces mesures.

### Recommandation : A

- **Pour** : aucun `.rds` touché, un seul argument, pas de combinaison incohérente (`FALSE` avec « entière »). `declaration_saisie()` de `app.R` transmet déjà telle quelle toute valeur autre que « oui » et « non » (lu).
- **Contre** : le champ devient logique **ou** caractère. Un lecteur externe qui écrit `isTRUE(...)` lirait « entièrement » comme faux, sans erreur. À documenter : comparer par `identical()`.
- **Piège vérifié** : sans adaptation, `.engine_trace_sigma()` refuse le résultat « entièrement » que le moteur vient de produire (« absent ou invalide »). Dans `engine_parametre_standard()`, `if (ps$activite_perequation)` lèverait aussi une erreur sur une chaîne.
- **Sens inverse** : un objet « entièrement » lu par le moteur 4.0.0 est refusé, sans lecture fausse (vérifié).
- **ADR 0023, cas (c)** (« un champ change de sens ») : je ne le crois pas atteint. Les valeurs existantes gardent leur sens, et la nouvelle ne vient que d'appels auparavant refusés. `architect` devrait l'écrire dans l'ADR.

## 4. Spécification pour `coder-approfondi` (option A)

### 4.1 Règle

| Déclaration | XIV-1 | Autre segment, ou aucun segment |
|---|---|---|
| absente | refus, message complété | inchangé |
| `FALSE` | annexe XIV, inchangé | inchangé |
| `TRUE` | refus, demande de préciser | consigné sans effet, inchangé |
| `"entierement"` | calcul, 0,027 en primes (brutes et nettes), 0,05 en réserve n° 1 et n° 2 | consigné sans effet |
| `"en_partie"` | refus, σ saisi compris | consigné sans effet |
| toute autre valeur | refus de forme | refus de forme |

- **Forme admise** : chaîne unique, sans attribut, égale exactement à l'une des deux valeurs. Refuser `NA`, `NA_character_`, `""`, `"oui"`, `"TRUE"`, `"Entierement"`, `"entièrement"`, un vecteur, un facteur, un nombre.
- **Table** : `SYSTEMES_PEREQUATION` gagne `sigma_primes = .027` et `sigma_reserve = .05` (source : règlement d'exécution (UE) 2015/2013, article 1er, a) et b)).
- **Siège unique** : `engine_valider_declarations()` rend, en fin de liste, `sigma_acte` (`NA_real_` sauf « entièrement » en XIV-1) et `avertissements` (`character(0)` sinon). `usp_parametre_standard()` rend aussi `sigma_acte`.
- **Valeurs** : `sigma_annexe` reste 0,05 ou 0,057. `sigma_reglementaire` prend `sigma_acte` s'il n'est pas `NA`, multiplié par le facteur NP (1) sur données nettes. Aucune borne de l'art. 149(2) sur σ_USP.
- **Inchangés** : barème court, `reassurance_np` sans effet, `cdd_qualifiante` exigée en réserve à partir du 30.1.2027 avec `TRUE` refusé.
- **Avertissement** : ajouté à `validation$avertissements` dans les deux branches, **seulement s'il n'est pas vide**, pour garder l'identité de `FALSE`.

### 4.2 Trace

Toute ligne nouvelle est conditionnelle à « entièrement » en XIV-1. La première ligne et les trois dernières restent en place, car elles sont lues par position.

- **Paramètre remplacé** : ajouter « , valeur standard remplacee par celle de l'acte d'execution (art. 149, paragraphe 3) », ou 4 en réserve.
- **Activité soumise** : « declaree entierement soumise ; exigee pour ce segment : ecart type de l'acte d'execution (lecture retenue par l'outil) ».
- **Sigma de l'annexe XIV** : valeur 0,05 ou 0,057, texte « remplace, non retenu dans le melange ».
- **Ligne nouvelle** « Ecart type de l'acte d'execution » : 0,027 ou 0,05, texte « reglement d'execution (UE) 2015/2013, article 1er, point a) ; art. 149, paragraphes 3 et 5 » ; point b) et paragraphes 4 et 5 en réserve.
- **Ligne nouvelle** « Effet de la declaration sur sigma_USP » : (1 − c) × (σ_acte − σ_annexe). `NA` avec « sans objet : sigma standard saisi » si σ est saisi.
- **Sigma réglementaire** : texte « ecart type de l'acte d'execution », et non « sigma brut » ni « sigma(res,s) ».
- **Ligne CDD sous 2026/269** : remplacer « sigma(res,s) de l'annexe » par « ecart type de l'acte d'execution ».

**Dérogations, activité entièrement soumise** :

| Méthode | σ saisi | `conforme` | Statut |
|---|---|---|---|
| Primes | 0,027 | `TRUE` | vérifié |
| Primes | 0,05 | `FALSE` | vérifié |
| Réserve | 0,05 | `TRUE` | attendu |
| Réserve | 0,057 | `FALSE` | attendu |

Toute saisie reste signalée.

### 4.3 Textes proposés (moteur, sans accents)

**Libellé** : « activite de l'entreprise dans le segment 1 de l'annexe XIV (assurance frais medicaux et reassurance proportionnelle y afferente), provisions des contrats anciens comprises, a la date de reference du calcul, au regard du systeme de perequation des risques en matiere de sante designe par le reglement d'execution (UE) 2015/2013 (Pays-Bas, Zorgverzekeringswet) : FALSE si aucun engagement n'y est soumis, "entierement" si tous le sont, "en_partie" si certains le sont et d'autres non, quelles que soient les donnees fournies »

**Absente** : texte actuel, dont la fin devient « … declarer FALSE, "entierement" ou "en_partie" (%s), sigma standard saisi ou non, sans valeur par defaut. »

**`TRUE`** : « Declaration a preciser (activite_perequation = TRUE) : pour %s, indiquer "entierement" ou "en_partie". Activite entierement soumise : le parametre standard du melange est l'ecart type de l'acte d'execution (reglement d'execution (UE) 2015/2013 : 2,7 %% pour le risque de primes, 5 %% pour le risque de reserve). Activite soumise en partie seulement : c'est une moyenne ponderee par les volumes (art. 149, paragraphes 3 et 4, second alinea, du reglement delegue (UE) 2015/35), et la methode n'est pas calculee. Aucun calcul n'est fait sans cette precision, sigma standard saisi compris. »

**`"en_partie"`** : le message de `regulatory` (§ 2.3), précédé de « (activite_perequation = "en_partie") », accepté tel quel sinon.

**Refus de forme** : « … ; FALSE, "entierement" ou "en_partie" est attendu (chaine unique exacte, sans attribut), sans conversion. »

**Avertissement** : « Activite declaree entierement soumise a un systeme de perequation : le parametre standard du melange est l'ecart type de l'acte d'execution (%s), non celui de l'annexe XIV (%s), soit un effet de %s sur sigma_USP. L'outil ne peut pas verifier cette declaration : une declaration faite a tort sous-estime sigma_USP. Exigences retenues par l'outil, a la charge de l'entreprise : annees fournies relevant toutes de ce regime, montants apres effets du systeme de perequation, volumes de meme definition que la mesure de volume a laquelle sigma_USP est applique. »
- Si σ est saisi, omettre la mention d'effet et dire que σ saisi est retenu.

**Application** : trois choix sans présélection, « Entièrement soumise » (`"entierement"`), « Soumise en partie seulement » (`"en_partie"`), « Non soumise » (`"non"`, transmis `FALSE`). L'application n'envoie plus jamais `TRUE`. L'aide reprend les trois exigences de données.

### 4.4 Contrôles à la main, T = 8, c = 0,81 (mesurés sur prototype)

| Cas | Terme estimé | Calcul | σ_USP « entièrement » | σ_USP `FALSE` | Écart |
|---|---|---|---|---|---|
| Primes, brutes et nettes | 0,1194108668 | 0,81 × est. + 0,19 × 0,027 | **0,1018528021** | 0,1062228021 | **−0,00437** = −0,19 × 0,023 |
| Réserve n° 1 | 0,1194108668 | 0,81 × est. + 0,19 × 0,05 | **0,1062228021** | 0,1075528021 | **−0,00133** = −0,19 × 0,007 |
| Réserve n° 2 | 0,0218245107 | 0,81 × est. + 0,19 × 0,05 | **0,0271778536** | 0,0285078536 | **−0,00133** |

- Mêmes valeurs aux deux dates. σ_USP ne dépend ni de B ni de la graine.
- **Piège de test** : sur ce jeu, réserve n° 1 « entièrement » et primes `FALSE` donnent le même nombre, car le terme standard y vaut 5 % dans les deux cas. Ne jamais tester la réserve par sa seule valeur.

### 4.5 Tests (`tests/unitaires/test_perequation.R`)

1. **Énumération** : 3 méthodes × 16 segments × 2 textes × 5 états, soit 480 cas, primes brutes et nettes en plus. Vérifier que l'ensemble a la longueur attendue, non nulle. Seul XIV-1 est affecté (prototype : 640 cas ; les états 4.0.0 rendent les mêmes champs qu'avant).
2. **Valeurs** : σ standard `identical()` à 0,027 et 0,05 ; trois σ_USP du § 4.4 à 1e-8 ; écarts à 1e-12 près (m-40) ; σ_USP non `NULL`, fini, de longueur 1 avant toute comparaison.
3. **Équivalence forte** : l'objet « entièrement » est `identical()` à l'objet `FALSE` avec σ saisi à la valeur de l'acte, hors `activite_perequation`, `sigma_standard_saisi`, champs d'exécution et avertissement ajouté. Vérifié sur 4 variantes × 2 dates.
4. **Table réellement lue** : remplacer `sigma_primes` dans `environment(run_engine)` change σ_USP de (1 − c) fois l'écart.
5. **Cas négatifs exécutés** : `"en_partie"`, `TRUE` et absence, avec et sans σ saisi, dans les trois méthodes ; formes refusées du § 4.1, en XIV-1 et en II-1 ; permutation de 0,027 et 0,05 détectée par le test ; CDD qualifiante `TRUE` avec « entièrement » refusée.
6. **Trace** : champ altéré en `TRUE`, `NA`, `"en_partie"` ou `"oui"` en XIV-1 refusé ; objet « entièrement » accepté par la trace et `rapport_html()` ; la ligne de l'annexe n'affiche jamais 0,027.
7. **Compatibilité** : objets produits par le moteur `v4.0.0` (md5 `393cfe9d…3740`) relus par les trois fonctions. L'étiquette peut manquer en CI : à défaut, mesure du tableau de visa.
8. **Avertissement** : présent pour « entièrement » seul ; `validation` inchangée pour `FALSE`.
9. **Textes** : aucune formulation proscrite dans `R/` et `app.R`.

**Tests existants à adapter**
- Trois assertions de `test_perequation.R` échouent sur le prototype A : « aucune colonne numérique », « onze champs », « deux derniers champs ».
- S'y ajoutent celles qui lisent « (activite_perequation = TRUE) : calcul hors du domaine », « declarer TRUE ou FALSE » ou l'ancien message `TRUE`.
- `test_application_partie_2.R` est aussi à adapter : choix « oui ».

### 4.6 Tableau de visa

**Tableau 1, résultats changés.** Lignes : primes brutes, primes nettes, réserve n° 1, réserve n° 2, aux deux dates, à T = 8 ; puis primes et réserve n° 1 à T = 5, 6 et 7. Colonnes :
- résultat 4.0.0 avec `TRUE` : **refus** ;
- résultat nouveau avec `"entierement"` : σ_USP ;
- c, σ standard, σ estimé ;
- calcul avec l'annexe XIV (`FALSE`), écart, écart relatif.

| T | Primes `FALSE` → « entièrement » | Réserve n° 1 `FALSE` → « entièrement » |
|---|---|---|
| 5 | 0,0866520418 → 0,0714720418 | 0,0912720418 → 0,0866520418 |
| 6 | 0,0966157669 → 0,0853457669 | 0,1000457669 → 0,0966157669 |
| 7 | 0,1025140681 → 0,0949240681 | 0,1048240681 → 0,1025140681 |

Dire sous le tableau que −0,00437 et −0,00133 se comparent au calcul avec l'annexe XIV, **non à la version 4.0.0, qui refusait**.

**Tableau 2, grandeurs liées, à T = 8** (mesuré, B = 99). Verdicts et p-values identiques ; seule la colonne `estimation` de trois diagnostics lognormaux change :

| Diagnostic | Primes | Réserve n° 1 |
|---|---|---|
| Jackknife, écart relatif maximal | 0,13506 → 0,14086 | 0,13339 → 0,13506 |
| Largeur relative de l'IC à 90 % | 0,74024 → 0,77200 | 0,73109 → 0,74024 |
| Même largeur, δ fixé | 0,73382 → 0,76530 | 0,72474 → 0,73382 |

- Réserve n° 2 : aucune colonne de test ne change.
- Bornes des IC bootstrap de percentile : translatées de l'écart.
- Variation affichée par rapport au standard : primes +112,4 % → +277,2 % ; réserve n° 1 +88,7 % → +112,4 % ; réserve n° 2 −50,0 % → −45,6 %. Le changement vient surtout du dénominateur : à expliquer au visa.

**Tableau 3, non-changements.** `FALSE`, `TRUE`, absence, segments hors XIV-1, sept références, objets 4.0.0 relus. Indiquer le nombre de cas comparés, non nul.

### 4.7 Les 17 critères de `regulatory`

| N° | Avis |
|---|---|
| 1 à 7, 10, 15, 17 | acceptés |
| 8 | accepté, avec primes brutes et nettes |
| 9 | **amendé** : objet complet comparé à la tête d'avant #670 ; σ_USP et trace comparés à `v4.0.0` ; les listes rendues par `engine_valider_declarations()` et `usp_parametre_standard()` peuvent gagner des éléments en fin |
| 11 | accepté, complété par casse, accent, facteur, `NA_character_` |
| 12 | **amendé** : ajouter la ligne d'effet sur σ_USP |
| 13 | accepté ; préciser que la valeur conforme en réserve est 0,05 |
| 14 | **amendé** : test automatique sur `R/` et `app.R` ; le reste relève de `docwriter`, d'`architect` et de la revue finale. « Hors du domaine » reste admis pour la date et la CDD |
| 16 | **amendé** : libellé du § 4.3, qui ajoute date et provisions |

**Critères ajoutés**
- 18 : avertissement pour « entièrement » seul.
- 19 : équivalence avec σ saisi (test 3).
- 20 : sept références conformes sans patch.
- 21 : README, l. 110-114, décrit les trois états.

## 5. Questions au mainteneur (arrêt 2)

**Q1. Comment l'utilisateur dit-il « entièrement » ou « en partie » ?**
Aujourd'hui, il répond vrai ou faux. Il faut une troisième réponse, sans casser les appels existants.
- (a) Deux réponses de plus dans la même déclaration. Rien ne change pour les anciens résultats ; aucune référence à retoucher.
- (b) Une seconde question, « étendue », posée quand la réponse est oui. Plus régulier pour un programme, mais un champ de plus dans chaque résultat et sept références à compléter.

*Recommandation : (a).* Les deux tiennent la condition de la 4.1.0, vérifiée par exécution. Le numéro n'est pas à rediscuter.

**Q2. Une entreprise dont les contrats actuels sont tous soumis, mais qui garde d'anciennes provisions non soumises, est-elle « entièrement soumise » ?**
- (a) Non : un seul état pour tout le segment. L'outil refuse, en primes comme en réserve.
- (b) Oui pour les primes, non pour la réserve : l'état se juge risque par risque.

*Recommandation : (a).* Plus simple et plus proche des mots du texte. Prix : un refus dans un cas où la formule du règlement donnerait exactement 2,7 % en primes.

**Q3. À quelle date l'activité doit-elle être entièrement soumise ?**
- (a) À la date de référence du calcul. L'outil rappelle que toutes les années fournies doivent relever du même régime, sinon il faut en retirer.
- (b) Sur toutes les années fournies, sous peine de refus.
- (c) À la date de référence, sans rappel.

*Recommandation : (a).* Le règlement ne demande expressément que la date de référence. L'historique est une question de qualité des données.

**Q4. L'outil doit-il demander des données qui incluent les versements du système de péréquation ?**
L'annexe XVII n'en dit rien. Mais 2,7 % et 5 % ont été définis en les incluant.
- (a) Oui, comme exigence de cohérence de l'outil, avec un volume défini comme dans le SCR.
- (b) Non, seulement signaler le silence du texte.

*Recommandation : (a).* Un volume mal défini peut fausser σ_USP plus que la déclaration elle-même. L'outil dira que cette exigence est la sienne, non celle du règlement.

**Q5. Quand la réassurance proportionnelle acceptée est-elle « soumise » ?**
- (a) L'outil reprend les mots de l'acte, et l'entreprise répond sous sa responsabilité.
- (b) L'outil décide qu'elle l'est dès que l'assurance couverte l'est.

*Recommandation : (a).* Le texte ne tranche pas, et (b) abaisserait σ_USP sans appui écrit.

**À lui signaler, sans question** : avertissement et ligne d'effet (§ 2) ; comparaison à `v4.0.0` portant sur σ_USP et la trace, non sur l'objet entier (§ 0, point 2).

## Retour

- **Statut** : `revue requise`. Cinq décisions du mainteneur ; les preuves prévues sont réunies, hors les points non vérifiés ci-dessous.
- **Résultat** : option A recommandée ; condition 4.1.0 tenable ; D-1 (a), D-2 (a), D-3 (a), D-4 (a) ; 17 critères acceptés, dont 4 amendés (9, 12, 14, 16), et 4 ajoutés.
- **Preuves**
  - **Vérifié** :
    - prose de l'art. 149 § 1 à 5, de l'annexe XVII B(1)-(2), C(1)-(2) et D(1)-(2), de l'art. 219(1), au consolidé du 14.11.2024 ;
    - tableau du § 3, exécuté sur prototypes ; valeurs du § 4.4 et des tableaux 1 et 2 ;
    - objet complet de la tête différent de `v4.0.0`, `parametre_final` identique ;
    - σ estimé inversement proportionnel à l'échelle de x_t.
  - **Repris de `regulatory`, non relu** : formules σ′ en image, règlement d'exécution (UE) 2015/2013, art. 218, directive.
  - **Hypothèses** : historique mêlé quand primes et réserve divergent ; ancien régime plus volatil ; faible puissance des tests à T = 8 contre un historique mêlé ; flux de péréquation incompatibles avec D(2)(h).
  - **Non vérifié** : batterie unitaire complète et application sous l'option A ; σ saisi en réserve ; avertissement et lignes nouvelles, non prototypés ; statut comptable de la contribution néerlandaise.
- **Informations manquantes** : sources néerlandaises, orientations de l'AEAPP sur l'art. 149(5), existence d'un utilisateur (CV-9, non rouvert).
- **Décisions non résolues** : Q1 à Q5, au mainteneur. Rédaction de l'ADR : `architect`.
- **Critères déclenchés** :
  - deux lectures d'une source (D-1 à D-4) : le texte ne tranche pas, ce n'est pas un défaut de documentation ;
  - changement de résultat (refus → σ_USP), visa requis ;
  - contrat partagé (`run_engine()`, `metadata`, `SYSTEMES_PEREQUATION`).
  - Aucun désaccord avec `regulatory`. L'ADR 0022 est amendé par décision déjà prise (CV-10).
- **Constats hors périmètre** : aucun à garder. Le critère de #670 « résultat `identical()` », lu contre 4.0.0 sur l'objet entier, est irréalisable depuis B4 (critère ADR 0018 : aucun ; à préciser dans l'ADR et la PR).
- **Prochaine action recommandée** : poser Q1 à Q5, puis `architect` pour l'ADR, puis `coder-approfondi` en `high` sur `claude/regeneration-670`, et tableau de visa avant tout commit de code sur la branche de travail.

**Fichiers de travail (hors dépôt, éphémères)** : `/tmp/claude-0/s/598891991756/scratchpad/patch.py` (prototypes A et B), `/tmp/claude-0/s/598891991756/scratchpad/mes.R` et `/tmp/claude-0/s/598891991756/scratchpad/m2.R` (mesures). À verser dans `/home/user/outil_usp/docs/revues/20261225-b6-perequation/mesures/` si la session veut garder la preuve.
