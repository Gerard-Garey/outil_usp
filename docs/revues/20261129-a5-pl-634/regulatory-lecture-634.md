# Lecture complémentaire de l'issue #634 (art. 149 du règlement délégué (UE) 2015/35, systèmes de péréquation) : préalable PL du créneau A5

*Rapport de l'agent `regulatory` (IA), effort `high` (décision du mainteneur, Q-81-4 (a)), 29/11/2026, versé intégralement par la session principale. Lecture seule : l'agent n'a écrit aucun fichier du dépôt, ni issue, ni commentaire, ni commit. Script de mesure : `mesures/hres.R`. Les images des formules et pages du JOUE et les textes téléchargés de l'Office des publications sont restés dans l'espace de travail de la session, hors dépôt.*

## 0. Résultat

1. **Ma revue de S11 a omis l'art. 149, paragraphe 5. C'est une correction de ma part (C-1 bis).** Ce paragraphe dit : « Les entreprises d'assurance et de réassurance peuvent remplacer les écarts types pour risque de primes et de réserve en santé non-SLT des activités soumises à un système de péréquation par des paramètres spécifiques à l'entreprise conformément à l'article 104, paragraphe 7, de la directive 2009/138/CE. »
   - Il est au JOUE L 12 du 17.1.2015, p. 96, et dans le consolidé du 14.11.2024 (▼B).
   - Il contredit la lecture (a) telle que je l'ai rédigée dans #634 (« le paramètre remplaçable reste celui de l'art. 148 et de l'annexe XIV »). Pour les activités soumises à un système de péréquation, le paramètre remplaçable est l'écart-type de l'art. 149.
   - Je propose donc une lecture (a′), reformulée au § 4.
2. **L'acte d'exécution est identifié et lu (vérifié).** Il s'agit du règlement d'exécution (UE) 2015/2013 de la Commission du 11 novembre 2015, JO L 295 du 12.11.2015, p. 9.
   - Il désigne **un seul système : le système néerlandais** (Zorgverzekeringswet, *basisverzekering*).
   - Il fixe **2,7 %** pour le risque de primes et **5 %** pour le risque de réserve en santé non-SLT.
   - Il vise « l'assurance frais médicaux et la réassurance proportionnelle y afférente », soit le segment 1 de l'annexe XIV et lui seul.
   - **Aucun système français n'est désigné (vérifié).** Une entreprise contrôlée par l'ACPR ne relèverait du texte que si elle exerçait de l'assurance de base néerlandaise. Que le droit néerlandais l'admette, et qu'une telle entreprise existe, est **non vérifié** : le réseau de la session refuse les sources néerlandaises (§ 1).
3. **Sous (b), l'outil surévalue σ_USP**, d'exactement (1 − c)(σ_annexe − σ_HRES) ≥ 0 (sens prudent, mesuré). Au segment XIV-1, à T = 8 (c = 0,81) :
   - +0,00437 en primes ;
   - +0,00133 en réserve.
   La restitution « valeur réglementaire 0,05, conforme = FALSE » d'un σ saisi à 0,027 est alors fausse (mesuré).
4. **Requalification (Q4).** Sous (b), les critères G (majeur, à mon échelle), E1 et E4 sont réunis, et la condition littérale de l'urgence de l'ADR 0018, § 5.1, est remplie. Le comportement est le même dans l'état en service, v3.1.0 (vérifié). Sous (a′) : E4 possible, gravité mineure. Je ne tranche pas entre (a′) et (b) : avis d'`actuary`, puis décision du mainteneur.

## 1. Base de la lecture

**Arbre.** Branche `claude/creneau-a5`, tête `46d4972`. `R/engine.R` et `docs/latex/doc_tests_usp.tex` sont inchangés par rapport à la tête. La copie de travail porte des modifications non commitées d'autres acteurs (`app.R`, la feuille de route, deux fichiers de tests), sans lien avec ce rapport.

**Textes à la racine.**
- **Consolidé du 14.11.2024** (référence de lecture) :
  - art. 148, 149, 218, 219 et 220 ;
  - annexe XVII, A(2), B(4)(e), C(4)(e) et D(4)(d).
  - Les deux formules de l'art. 149 (σ′(prem,s) et σ′(res,s)) sont des images : extraites du xhtml et **lues en rendu graphique**.
  - Seul l'art. 149 mentionne la péréquation dans tout le consolidé. L'annexe XVII n'en dit rien.
- **JOUE L 12 du 17.1.2015** : pages 94 à 97 rendues en image et lues. Art. 149 :
  - § 1 à la p. 94 ;
  - § 2 et premier alinéa du § 3 à la p. 95 ;
  - second alinéa du § 3, § 4 et § 5 à la p. 96.
  - Le texte est identique au consolidé, formules comprises.
- **Règlement délégué (UE) 2026/269** : l'art. 149 n'est pas modifié (vérifié). Le point 39) vise l'art. 148, le point 40) l'art. 157. Le point 39) a) remplace l'art. 148(2)(b) : σ(res,s) devient celui « visé aux paragraphes 4 et 5 » (p. 29-30, prose lue ; les formules d'Adjust n'ont pas été utilisées).

**Sources externes (accès du 29/11/2026).**
- **Office des publications, Cellar (`publications.europa.eu`), accessible.** J'y ai lu le xhtml du JO, qui est une expression publiée mais pas la version authentique PDF :
  - règlement d'exécution (UE) 2015/2013, texte intégral et notice ;
  - directive 2014/51/UE, art. 2, point 28) ;
  - directive 2009/138/CE d'origine, art. 104(7) ;
  - directives (UE) 2019/2177, 2025/1 et 2025/2.
- **EUR-Lex : accès partiel.**
  - WebFetch de l'HTML de 32015R2013 : réussi ; texte concordant avec Cellar.
  - Téléchargements `curl` (PDF de 32014L0051 ; HTML consolidé 02009L0138-20250117) : **HTTP 202, corps vide** (protection anti-robot).
  - WebFetch de ces mêmes documents et de la page « ALL » : contenu vide.
  - **La version consolidée de la directive n'a donc pas été consultée.**
- **Refusés par le réseau de la session** (DNS, hors des domaines autorisés) : `www.legislation.gov.uk` et `wetten.overheid.nl`. Il faudrait les autoriser pour vérifier la Zorgverzekeringswet.

## 2. Question 1 : ce que prescrit l'art. 149 et son articulation

### 2.1 Texte (consolidé ▼B ; JOUE L 12, p. 94-96) : vérifié

**§ 1 (p. 94).** Aux fins de l'art. 109 bis, § 4, de la directive, les engagements soumis à un système de péréquation sont « identifiés, gérés et organisés séparément » des autres activités, sans transfert possible.

**§ 2 (p. 95).** Les écarts-types de primes et de réserve des **segments 1, 2 et 3 de l'annexe XIV**, pour les activités soumises à un système de péréquation, remplissent toutes les conditions suivantes :
- (a) ils sont déterminés séparément par segment et séparément pour les primes et la réserve ;
- (b) primes : σ = min(σ_annexe XIV ; max(σ_annexe / 3 ; estimation de l'écart-type du ratio combiné de l'entreprise sur les activités soumises au système)) ;
- (c) réserve : même construction, sur le ratio « run-off » (provision de fin d'année et règlements de l'année pour les sinistres à payer en début d'année, rapportés à la provision de début d'année) ;
- (d) à (h) : techniques adéquates ; données exhaustives, exactes et appropriées, qui rendent compte de la diversification moyenne ; hypothèses réalistes ; risques non atténués par le système ; méthode et valeur rendues publiques.

Conséquence : **σ_HRES ∈ [σ_annexe / 3 ; σ_annexe]**, donc toujours inférieur ou égal à la valeur de l'annexe XIV.

**§ 3 (p. 95-96), primes.** Quand l'acte d'exécution de l'art. 109 bis, § 4, définit un écart-type conforme au § 2, « les entreprises d'assurance utilisent cet écart type en lieu et place de l'écart type du risque de primes en santé non-SLT du segment figurant à l'annexe XIV du présent règlement aux fins du calcul de l'écart type du risque de primes et de réserve en santé non-SLT visé à l'article 148, paragraphe 1 ».

Activité soumise en partie seulement (formule lue à l'image) :
σ′(prem,s) = [σ(prem,s) · V(prem,s,nHRES) + σ(prem,s,HRES) · V(prem,s,HRES)] / [V(prem,s,nHRES) + V(prem,s,HRES)]
- σ(prem,s) est la valeur de l'annexe XIV ;
- σ(prem,s,HRES) est « calculé conformément au paragraphe 2 » ;
- les volumes se calculent comme à l'art. 147, restreints aux engagements soumis (HRES) ou non soumis (nHRES).

**§ 4 (p. 96), réserve.** Même règle. Formule σ′(res,s), lue à l'image, de même forme avec les volumes de réserve.
- *Anomalie rédactionnelle, présente au JOUE p. 96 comme au consolidé* : le second alinéa dit « un écart type pour risque de **primes** » alors que la formule et les définitions (a) à (d) portent sur la réserve. Lu comme « réserve », sens évident.

**§ 5 (p. 96).** Remplacement de ces écarts-types par des paramètres propres « conformément à l'article 104, paragraphe 7 » de la directive. L'autorité de contrôle peut l'exiger (art. 110 de la directive).

### 2.2 Articulation avec l'art. 148, les art. 218 à 220 et l'annexe XVII

**Art. 148 (p. 94).**
- σ(prem,s) de l'art. 148(2)(a) est « calculé conformément au paragraphe 3 », soit l'écart-type brut de l'annexe XIV multiplié par le facteur NP. Le facteur NP standard vaut 100 % pour l'annexe XIV, sous les deux textes applicables.
- σ(res,s) est celui de l'annexe XIV (148(2)(b) d'origine), ou celui des paragraphes 4 et 5 sous 2026/269.
- L'art. 149(3)-(4) remplace la valeur d'entrée « figurant à l'annexe XIV ». Elle se propage donc à σ(prem,s), σ(res,s) et σ_s de l'art. 148(2), puis au σ_NSLTh de l'art. 148(1).

**Art. 218(1)(c) (consolidé).**
- Le paramètre remplaçable c) i) est « l'écart type du risque de primes en santé non-SLT visé à l'article 148, paragraphe 2, point a) » ; c) ii) est l'écart-type brut du 148(3) ; c) iv) est l'écart-type de réserve, avec l'anomalie de renvoi déjà documentée au `.tex`, l. 2966-2967.
- L'art. 218 ne mentionne pas l'art. 149. Il énonce que le sous-ensemble « comprend » les paramètres listés.

**Art. 220(1).** Il n'attribue de méthode standardisée qu'aux points de l'art. 218 : (a) la méthode de primes pour a) i), a) ii), c) i) et c) ii) ; (b) les méthodes de réserve n° 1 et n° 2 pour a) iv) et c) iv). **Aucune méthode n'est attribuée nommément à l'écart-type de l'art. 149(5).**

**Directive 2009/138/CE, art. 104(7)** (version d'origine, JO L 335 du 17.12.2009, lue sur Cellar). Les paramètres propres sont calibrés « sur la base de méthodes standardisées ». *Vérifié sur le texte d'origine ; version consolidée non consultée.*

**Annexe XVII.**
- A(2) : le segment s est « l'un des segments visés à l'annexe II ou bien l'un de ceux visés à l'annexe XIV ».
- B(4)(e) et C(4)(e) : σ(prem,s) « représente le paramètre standard à remplacer par le paramètre propre à l'entreprise ».
- D(4)(d) : σ(res,s) « représente le paramètre standard pour le risque de réserve […] en santé non-SLT du segment s ».
- L'annexe ne prévoit pas de sous-périmètre « activités soumises à un système de péréquation ».

**Conséquence.** Le texte ne dit pas expressément quel terme standard entre dans le mélange de B(4), C(4) et D(4) quand l'activité du segment XIV-1 est soumise, en tout ou en partie, à un système de péréquation. C'est l'objet de la question 3.

## 3. Question 2 : l'acte d'exécution et les systèmes désignés

**Base de la directive (vérifié).** L'art. 109 bis a été inséré dans la directive 2009/138/CE par la directive 2014/51/UE (Omnibus II), art. 2, point 28) (JO L 153 du 22.5.2014, lu sur Cellar).
- § 4 : l'AEAPP élabore des projets de normes techniques d'exécution « précisant les écarts types relatifs aux mesures législatives nationales spécifiques d'États membres qui autorisent la répartition des remboursements en matière de risque de santé entre entreprises d'assurance et de réassurance et qui respectent les critères du paragraphe 5 » ; troisième alinéa : la Commission est habilitée à les adopter.
- § 5 : quatre critères :
  - (a) mécanisme transparent, fixé avant l'année ;
  - (b) réduction significative de la volatilité des pertes, en primes comme en provisionnement ;
  - (c) assurance santé obligatoire, qui se substitue en tout ou partie au régime légal de sécurité sociale ;
  - (d) garantie de l'État en cas de défaut.

**Amendements de l'art. 109 bis.**
- Directive (UE) 2025/2 (JO série L du 8.1.2025) : elle ne modifie pas l'art. 109 bis. Le seul « 109 bis » qu'elle contient figure dans les listes de délégation de l'art. 301 bis.
- Directives (UE) 2019/2177 et 2025/1 : aucune occurrence de « 109 bis » ni de « péréquation ».
- Autres actes modificatifs de la directive : **non vérifiés** (liste non établie, consolidé inaccessible).

**Acte d'exécution (vérifié, lu en entier sur le xhtml du JO, Cellar ; article 1er recoupé par WebFetch sur EUR-Lex).**
- **Règlement d'exécution (UE) 2015/2013 de la Commission du 11 novembre 2015** « définissant des normes techniques d'exécution concernant les écarts types pour les systèmes de péréquation des risques en matière de santé en application de la directive 2009/138/CE », **JO L 295 du 12.11.2015, p. 9** ; visa : « article 109 bis, paragraphe 4, troisième alinéa ».
- Considérant 2 : écarts-types établis « uniquement en ce qui concerne la Zorgverzekeringswet (loi sur l'assurance soins de santé) aux Pays-Bas, qui prévoit une assurance santé de base obligatoire (basisverzekering) ». Selon une enquête de l'AEAPP, ce système « est le seul système de ce type dans l'Union qui réponde aux critères prévus par l'article 109 bis, paragraphes 4 et 5 ».
- Article premier : « Pour l'assurance frais médicaux et la réassurance proportionnelle y afférente soumises au système de péréquation des risques en matière de santé aux Pays-Bas, les entreprises d'assurance et de réassurance utilisent les écarts types suivants pour le calcul du module « risque de souscription en santé » : a) 2,7 % pour le risque de primes en santé non-SLT ; b) 5 % pour le risque de réserve en santé non-SLT. »
- Article 2 : entrée en vigueur le vingtième jour suivant la publication.
- Notice Cellar (relevée le 29/11/2026) :
  - en vigueur (`RESOURCE_LEGAL_IN-FORCE` = true) ;
  - entrée en vigueur le 2.12.2015 ;
  - fin de validité 9999-12-31 ;
  - aucune relation « modifié par », « abrogé par » ou « rectifié par ».

**Contrôle de cohérence avec l'art. 149(2)(b)(c) (calcul de ma part).**
- XIV-1 primes : 1,67 % ≤ 2,7 % ≤ 5 %.
- XIV-1 réserve : 1,9 % ≤ 5 % ≤ 5,7 %. La valeur de 5,7 % est celle de l'annexe XIV sous M6. En 2015, l'annexe donnait 5 %, soit une valeur HRES égale à la valeur de l'annexe.
- Que l'acte réponde aux exigences du § 2 (condition du § 3) n'est pas énoncé dans ses considérants, qui ne citent que l'art. 109 bis, § 4 et 5. Je n'en déduis rien.

**Portée pour l'outil.**
- Seul le **segment 1 de l'annexe XIV** est concerné : frais médicaux, lignes d'activité 1 et 13.
- XIV-2 et XIV-3 : aucune valeur d'acte d'exécution, donc le § 3 ou le § 4 n'est pas déclenché et la valeur reste celle de l'annexe XIV.
- XIV-4 : hors du § 2 (segments 1 à 3 seulement) et de l'acte (réassurance proportionnelle seulement).
- Le règlement est en vigueur depuis le 2.12.2015, avant la borne du domaine de l'outil (1.1.2020) : une seule valeur sur tout le domaine.

**Entreprise contrôlée par l'ACPR.**
- Aucun système français n'est désigné (vérifié par l'article 1er et le considérant 2).
- Une entreprise française n'est concernée que si elle exerce de l'assurance de base néerlandaise (Zvw), en libre établissement ou en libre prestation de services. Que la Zvw l'admette, et qu'une telle entreprise existe : **non vérifié** (`wetten.overheid.nl` refusé ; la recherche web n'a rendu que des sources secondaires, inexploitables).
- Une entreprise d'un groupe contrôlé par l'ACPR pourrait aussi être concernée au niveau du groupe : **non examiné**.

## 4. Question 3 : les deux lectures

**Lecture retenue par le code (vérifié).**
- `usp_parametre_standard()` (`R/engine.R`, l. 1026-1112) prend toujours `sigma_regl` dans l'annexe XIV : l. 1045-1048 en primes, l. 1073-1075 en réserve.
- `engine_valider_declarations()` (l. 802-987) n'a aucune déclaration de péréquation.
- `engine_derogations()` (l. 19548-19629) compare un σ saisi à cette valeur (l. 19564-19566).
- L'en-tête (l. 45-80) ne dit rien de l'art. 149.
- `.tex`, `sec:segments` : rien sur l'art. 149 (l. 2526-2976, encadré « Portée » l. 2828-2853).
- Même comportement à l'étiquette v3.1.0 (`3dae8bb`, `ANNEXE_XIV` l. 136, `sigma_regl <- sigma_annexe` l. 1075 ; vérifié).

### Lecture (a′) : précision de portée, sans effet sur le calcul (reformule le (a) de #634)

**Lecture.**
- Les paramètres que l'outil calibre sont ceux de l'art. 218(1)(c) pour un **segment** de l'annexe XIV (A(2)), avec la valeur standard des art. 148 et de l'annexe XIV.
- L'écart-type des activités soumises à un système de péréquation est un paramètre distinct, remplaçable au titre de l'art. 149(5). Ni l'art. 218, ni l'art. 220, ni l'annexe XVII ne lui attribuent une méthode ou un sous-périmètre. L'outil ne le couvre pas.

**Arguments.**
- Lettre de l'art. 218 et de l'art. 220 : seuls les points de l'art. 218 ont une méthode.
- A(2) définit le segment s par les annexes et ne connaît pas de sous-périmètre HRES.
- L'art. 149(5) renvoie à l'art. 104(7) de la directive, sans renvoi à l'annexe XVII.

**Faiblesse.**
- Elle laisse l'art. 149(5) sans méthode standardisée applicable.
- Elle heurte le principe que l'outil s'est donné : le mélange « n'a de sens que si son terme standard est le paramètre que σ_USP remplace dans ce même calcul » (`.tex`, l. 2658-2662). Une entreprise dont le capital de solvabilité requis applique 2,7 % ne peut pas se servir d'un σ_USP mêlé à 5 %.

**Effets.**
- σ_USP : aucun, sur aucune entrée.
- Documentation : une phrase de l'encadré « Portée » (`sec:segments`, l. 2828-2853). Elle dirait que les activités du segment 1 de l'annexe XIV soumises au système néerlandais (art. 149 ; règlement d'exécution (UE) 2015/2013) sont hors du domaine, en tout ou en partie, et que l'outil ne restitue pas leur paramètre standard. Éventuellement une ligne d'en-tête du moteur (commentaire).
- Application : aucune modification requise.
- Variante (a″), possible mais non demandée : une déclaration dont la réponse « oui » fait refuser le calcul comme hors du domaine, sur le modèle de la CDD qualifiante (D-S3-4). Elle touche le moteur et l'application : circuit 2 allégé, pas circuit 4.

**Circuit.** 4 : `docwriter`, puis contrôle de `regulatory` ; `actuary` si le fond change.

### Lecture (b) : paramètre standard substitué, à intégrer

**Lecture.**
- L'art. 149(3)-(4) substitue la valeur de l'acte d'exécution à celle de l'annexe XIV dans la chaîne art. 148(3) → 148(2) → 148(1).
- Pour l'activité soumise au système, le paramètre c) i), c) ii) ou c) iv) de l'art. 218 a donc pour valeur standard 2,7 % (primes) ou 5 % (réserve). Activité soumise en partie : σ′ pondéré par les volumes.
- L'art. 149(5) confirme que ce sont ces écarts-types que remplace le paramètre propre. Les méthodes de l'art. 220(1)(a)-(b) s'appliquent, et le terme standard de B(4)(e), C(4)(e) et D(4)(d) est la valeur substituée.

**Arguments.**
- « En lieu et place » et « aux fins du calcul de l'écart type […] visé à l'article 148, paragraphe 1 ».
- L'art. 149(5) suppose une méthode standardisée existante. Seule (b) lui en donne une.
- Cohérence avec le principe de l'outil (`.tex`, l. 2658-2662).

**Sous-questions à trancher sous (b)** (interprétation, non texte) :
- **(b1) Activité soumise en partie.** Il faut deux parts de volumes, une pour les primes et une pour la réserve (art. 147 restreint), car σ′(prem,s) et σ′(res,s) n'ont pas les mêmes poids.
- **(b2) Périmètre des données.** L'art. 149(5) vise les activités soumises, alors que B(1), C(1) et D(1) exigent des données « dans le segment s ». Il faut choisir entre une estimation sur le seul périmètre soumis (avec σ_HRES comme terme standard) et une estimation sur tout le segment (avec σ′).
- **(b3) Activité soumise en partie, valeur de σ(·,s,HRES).** Le texte dit « calculé conformément au paragraphe 2 », et non « défini par l'acte d'exécution ». Lecture probable : la valeur de l'acte, qui est conforme au § 2.
- **(b4) Brut ou net.** L'acte dit « 2,7 % pour le risque de primes », sans qualificatif. Effet numérique nul : le facteur NP standard de l'annexe XIV vaut 100 % sous les deux textes, la seconde phrase de l'art. 148(3) étant maintenue par 2026/269, point 39) b).
- **(b5) Texte 2026/269, réserve avec CDD qualifiante.** Adjust(NP,s) se fonde sur σ(res,s,annex) « tel que visé à l'annexe XIV » ; reste à savoir si c'est la valeur substituée ou non. Sans effet immédiat : `cdd_qualifiante = TRUE` est refusé (D-S3-4).
- **(b6) Méthode n° 2.** D(4)(d) est affecté de la même façon que C(4)(e).

**Effet sur σ_USP (mesuré et exact).**
- σ_USP est affine en σ_std (B(4), C(4), D(4)). L'écart entre l'outil et la lecture (b) vaut Δ = (1 − c)(σ_annexe − σ_std(b)), où σ_std(b) = σ_HRES, ou σ′ pour une activité soumise en partie.
- Δ ≥ 0 toujours, puisque σ_HRES ≤ σ_annexe par l'art. 149(2)(b)(i) et (c)(i). **L'outil surévalue σ_USP : erreur dans le sens prudent.** Δ = 0 pour c = 1 (T ≥ 10 au barème court).
- Activité soumise en partie : Δ = (1 − c) · w_HRES · (σ_annexe − σ_HRES).
- Mesures de `run_engine()` sur `tests/donnees/donnees_ln.csv`, XIV-1, date de référence 31.12.2026, B = 99, avec la valeur HRES saisie pour figurer (b) (script `mesures/hres.R`) :

| Méthode | Annexe XIV | Valeur HRES (b) | σ_USP outil | σ_USP sous (b) | Δ |
|---|---|---|---|---|---|
| primes, données brutes | 0,05 | 0,027 | 0,1062228021 | 0,1018528021 | 0,00437 = 0,19 × 0,023 |
| réserve n° 1 (aussi au 30.1.2027, `cdd_qualifiante = FALSE`) | 0,057 | 0,05 | 0,1075528021 | 0,1062228021 | 0,00133 = 0,19 × 0,007 |

- Au plus fort, à T = 5 (c = 0,34) : primes 0,66 × 0,023 = 0,01518 ; réserve 0,66 × 0,007 = 0,00462 (calcul).
- Aucune p-value ni aucun verdict ne dépend de σ_std. Aucun des sept cas de référence n'est en XIV-1 soumis à un système de péréquation.

**Restitution (mesurée).** Pour un σ saisi à 0,027 (ou 0,05 en réserve), `engine_derogations()` rend `valeur_reglementaire` 0,05 (0,057) et `conforme = FALSE`. C'est faux sous (b).

**Documentation.**
- `sec:segments` : tableau XIV, paragraphe « Paramètre remplacé », encadré « Portée », paragraphe « Date de référence… ».
- Les phrases des l. 2941-2945 (« La valeur réglementaire est celle du texte applicable à la date de référence ») deviennent inexactes pour ces activités.
- Ajouter la source (règlement d'exécution 2015/2013) et l'anomalie de l'art. 149(4), second alinéa, à l'encadré des anomalies (l. 2958-2975).
- En-tête du moteur à compléter.

**Moteur.**
- Une déclaration : activité soumise, non soumise, ou soumise en partie avec ses parts. Elle serait exigée en XIV-1 seulement, sans valeur par défaut, et consignée sans effet ailleurs.
- La valeur de l'acte entre dans une table réglementaire datée.
- Fonctions touchées : `engine_valider_declarations()`, `usp_parametre_standard()`, `.engine_trace_sigma()`, `engine_parametre_standard()` ; `engine_derogations()` suit d'elle-même.
- Nouveaux champs de `$metadata`.
- Précédent : le commit S3 `73fd059` (champs de `$metadata` ajoutés) a modifié six fichiers `tests/reference/*.rds`. Les « références identiques attendues » de la fiche A5 sont donc **une hypothèse à vérifier** par `audit` ; un patch non numérique (`tests/patcher_reference.R`) est possible.

**Application.** Saisie de la déclaration et des parts ; tableau « Paramètre standard remplacé » ; en-tête du rapport figé ; journal.

**Circuit.** 2 :
- lecture de `regulatory` (ce rapport) ;
- avis d'`actuary` ;
- décision du mainteneur, σ_USP changeant pour les activités déclarées ;
- ADR par `architect` sur le modèle de l'ADR 0019 ;
- `coder-approfondi` (`high`), puis `audit`, puis `app-review` ;
- contrôle de conformité de `regulatory` ;
- `docwriter` (`high`).

**Mon appréciation, qui ne tranche pas.** Le § 5 de l'art. 149, que ma revue de S11 avait omis, rend (b) plus proche de la lettre que le (a) de #634. (a′) reste soutenable par l'art. 220 et A(2), comme limite de domaine déclarée.

## 5. Question 4 : requalification sous (b) (ADR 0018)

- **Critères réunis sous (b).**
  - **G** : majeur à mon échelle. Le moteur rend, sans message, un σ_USP différent de celui que prescrit le texte pour une entrée admissible (XIV-1, données d'une activité soumise au système). Deux atténuations : sens prudent, population restreinte.
  - **E1** : σ_USP « rendu à tort », mesuré (§ 4).
  - **E4** : paramètre standard, et texte restitué « non conforme » qui prête au règlement ce qu'il ne dit pas.
  - L'ADR précise que l'effet se juge sur toute entrée admissible, et non sur les seuls cas de référence.
- **Placement.** La condition littérale du § 5.1 (urgente : « σ_USP, verdict ou conformité faux sur une entrée admissible de l'état en service ») est remplie : comportement identique à v3.1.0 (vérifié). En pratique, #634 est déjà dans le périmètre de la branche de travail ouverte (A5). La requalification change donc sa gravité (mineur → majeur), son traitement avant le reste d'A5, et l'exigence d'une décision expresse du mainteneur. Elle ne demande pas de branche nouvelle.
- **Réserve de la fiche A5, l. 5179.** Je n'ai pas pu établir qu'une entreprise contrôlée par l'ACPR relève du système néerlandais (§ 3, non vérifié). L'ADR ne subordonne pas E1 et E4 à cette exposition. Le mainteneur peut toutefois en tenir compte pour l'urgence (§ 3.3 de l'ADR : il requalifie dans les deux sens).
- **Sous (a′).** E4 possible (silence de la portée sur une limite que le texte rend pertinente), gravité mineure, placement inchangé (créneau d'absorption).

## 6. Matrice de conformité (périmètre de PL)

| Texte | Code | `.tex` | Verdict |
|---|---|---|---|
| Art. 149(1), séparation des engagements | rien (exigence de gestion) | rien | sans objet pour l'outil |
| Art. 149(2)(a)-(h), exigences sur σ_HRES | rien (valeur fixée par l'acte) | rien | sans objet ; borne σ_HRES ≤ σ_annexe utilisée au § 4 |
| Art. 149(3), primes, substitution et σ′(prem,s) (p. 95-96, formule lue à l'image) | `usp_parametre_standard()` l. 1045-1048 : annexe XIV seule | rien | **interprétation** ((a′) ou (b)) ; sous (b) : **écart**, Δ = +0,00437 à T = 8 |
| Art. 149(4), réserve, substitution et σ′(res,s) (p. 96) | l. 1073-1075 : annexe XIV seule | rien | **interprétation** ; sous (b) : **écart**, Δ = +0,00133 à T = 8 ; anomalie « primes » du second alinéa à documenter |
| Art. 149(5), paramètres propres des activités soumises (p. 96) | rien | rien | **interprétation** (domaine de l'outil) ; omis par ma revue de S11 |
| Règlement d'exécution (UE) 2015/2013, art. 1er (JO L 295, p. 9) | rien | rien | sous (b) : valeur absente ; sous (a′) : à citer dans la portée |
| Art. 218(1)(c) et 220(1) au regard de l'art. 149 | `point_art218` l. 1097 | l. 2856-2916 | conforme pour un segment non soumis ; interprétation sinon |
| Annexe XVII, B(4)(e), C(4)(e), D(4)(d), terme standard | `sigma_standard` | l. 2856-2916 | conforme hors activités soumises ; interprétation sinon |
| `engine_derogations()`, σ saisi égal à la valeur de l'art. 149 | l. 19564-19566 | l. 2937-2945 | sous (b) : **écart** (« non conforme » à tort, mesuré) ; sous (a′) : conforme |
| 2026/269 et art. 149 | — | l. 2550-2551 | conforme : art. 149 non modifié (vérifié) ; (b5) ouvert, sans effet tant que CDD = TRUE est refusé |

## 7. Constats (critères de l'ADR 0018)

| N° | Emplacement | Constat | Gravité | Critère |
|---|---|---|---|---|
| C-1 (rappel, #634) | `R/engine.R` l. 1045-1048, 1073-1075, 19564-19566 ; `.tex` l. 2828-2853, 2937-2945 | Lecture de l'art. 149 à trancher, précisée ci-dessus | mineur sous (a′) ; **majeur sous (b)** | (a′) : E4 possible ; (b) : **G, E1, E4** (mesuré, § 4) |
| C-1 bis | ma matrice de S11, `docs/revues/20261129-s11-cloture/regulatory-matrice-cloture-s11.md` l. 193, et corps de #634 | Art. 149(5) omis ; la lecture (a) y est rédigée d'une façon que contredit le § 5 ; pagination « à partir de la p. 94 » à préciser (p. 94-96) | mineur (pièce du dossier) | E4 (le texte versé prête au règlement ce qu'il ne dit pas, pour (a)) : correction par commentaire de #634 et dans la synthèse de PL |
| C-7 | `.tex` l. 2958-2975 (anomalies) | Anomalie de l'art. 149(4), second alinéa (« primes » pour « réserve »), JOUE p. 96 et consolidé ; à ajouter si l'art. 149 entre au `.tex` | mineur | aucun (silence) |
| C-8 | fiche A5, `docs/feuille-de-route.md` l. 5181 et 5196 | « Références identiques attendues » sous (b) : hypothèse contredite par le précédent `73fd059` (six `.rds` modifiés par l'ajout de champs de `$metadata`) | information | aucun (à vérifier par `audit`) |

## 8. Commentaire proposé pour #634 (à poster sur accord du mainteneur ; non posté)

Pas d'issue nouvelle : l'issue existe. Je propose de compléter son corps par ce commentaire.

> *Rédigé par l'agent regulatory (IA).*
>
> **Lecture complémentaire (préalable PL du créneau A5, 29/11/2026).** Rapport complet versé dans `docs/revues/` (voir la synthèse de PL).
>
> 1. **Correction.** L'art. 149, paragraphe 5 (JOUE L 12 du 17.1.2015, p. 96 ; consolidé ▼B), omis par ma revue de S11, permet de remplacer « les écarts types […] des activités soumises à un système de péréquation » par des paramètres propres, « conformément à l'article 104, paragraphe 7 » de la directive. La lecture (a) ci-dessus est reformulée en (a′) : le domaine de l'outil est celui des paramètres de l'art. 218 par segment de l'annexe XIV ; l'écart-type de l'art. 149(5), sans méthode attribuée par l'art. 220 ni sous-périmètre dans l'annexe XVII (A(2)), est hors de ce domaine et doit être déclaré tel. Pagination de l'art. 149 au JOUE : p. 94-96.
> 2. **Acte d'exécution (vérifié).** Règlement d'exécution (UE) 2015/2013 de la Commission du 11 novembre 2015, JO L 295 du 12.11.2015, p. 9, en vigueur. Seul le système néerlandais est désigné (Zorgverzekeringswet, *basisverzekering*). Pour l'assurance frais médicaux et la réassurance proportionnelle y afférente, c'est-à-dire le segment 1 de l'annexe XIV et lui seul : 2,7 % (primes) et 5 % (réserve). Aucun système français. Application à une entreprise contrôlée par l'ACPR : non vérifiée.
> 3. **Effet sous (b), mesuré.** Δσ_USP = (1 − c)(σ_annexe − σ_HRES) ≥ 0 (sens prudent) : +0,00437 en primes et +0,00133 en réserve à T = 8 au segment XIV-1. Le σ saisi égal à 2,7 % ou 5 % est restitué « non conforme » à tort. Critères sous (b) : G (majeur), E1, E4 ; condition littérale du § 5.1 de l'ADR 0018 remplie (v3.1.0 concernée). Sous (a′) : E4 possible, mineur.
> 4. Sous-questions à trancher sous (b) : activité soumise en partie (σ′, deux parts de volumes), périmètre des données (art. 149(5) / annexe XVII A(2)), CDD qualifiante sous 2026/269 (sans effet tant qu'elle est refusée).
>
> Refs #55, #93.

## 9. Sources

**Dans le dépôt :**
- `TEXTE consolidé_ 32015R0035 — FR — 14.11.2024.xhtml` : art. 148, 149, 218, 219 et 220 ; annexe XVII, A(2), B(4), C(4) et D(4) ; images de l'art. 149 lues en rendu graphique
- `Règlement délégué.pdf` : p. 94-97, rendues en image
- `Règlement délégué 2026-269.pdf` : point 39) a)-c), p. 28-30 (prose) ; points 39) → 40)
- `R/engine.R` : l. 45-80, 136-155, 802-987, 1026-1112, 19548-19629
- `docs/latex/doc_tests_usp.tex` : l. 2526-2976
- `docs/adr/0018-tri-des-constats-hors-perimetre-apres-la-remise.md`
- `docs/revues/20261129-s11-cloture/regulatory-matrice-cloture-s11.md`

**Externes :**
- Règlement d'exécution (UE) 2015/2013 : [Cellar, xhtml FR](https://publications.europa.eu/resource/celex/32015R2013) ; [EUR-Lex, HTML FR](https://eur-lex.europa.eu/legal-content/FR/TXT/HTML/?uri=CELEX:32015R2013) ; [ELI](https://eur-lex.europa.eu/eli/reg_impl/2015/2013/oj/eng)
- [Directive 2014/51/UE, Cellar](https://publications.europa.eu/resource/celex/32014L0051.FRA) : art. 2, point 28), art. 109 bis
- [Directive 2009/138/CE d'origine, Cellar](https://publications.europa.eu/resource/celex/32009L0138.FRA) : art. 104(7)
- Directives [(UE) 2025/2](https://publications.europa.eu/resource/celex/32025L0002), [(UE) 2025/1](https://publications.europa.eu/resource/celex/32025L0001) et [(UE) 2019/2177](https://publications.europa.eu/resource/celex/32019L2177), sur Cellar
- Repérage seulement, non utilisés comme preuve : [rapport final de l'AEAPP sur les normes techniques](https://register.eiopa.europa.eu/Publications/Reports/EIOPA-BoS-15-122_Final_report_ITS_Health_Risk.pdf) ; [consultation de l'AEAPP](https://register.eiopa.europa.eu/Publications/Consultations/EIOPA_EIOPA-CP-14-060-ITS_Health_Risk.pdf)

**Refusés par le réseau :** `www.legislation.gov.uk` et `wetten.overheid.nl` (DNS, hors des domaines autorisés). EUR-Lex en téléchargement direct a répondu HTTP 202 avec un corps vide (32014L0051 PDF ; 02009L0138-20250117).
