# JS3, étape 3b : consultation des sources d'E11 (30/11/2026)

> Ce relevé vient d'une session enfant cloud (`session_01TA5STMMca3ey6XHRBvpaF9`), lancée dans l'environnement « Accès complet » sur accord du mainteneur du 30/11/2026. Elle dépend de la session principale `session_01TA5STRAyxwrEaBWjM7iXKx` (jalon JS3, PR brouillon #639). Elle n'a rien écrit : aucun commit, rien sur GitHub ni dans le dépôt. Le relevé a été reçu par `send_message` à 08:25:54 UTC et la session principale l'a versé tel quel, aux corrections d'encodage près. Gabarit : `docs/revues/20261125-js2-jalon/poste-windows/etape-4b-sources.md`.
>
> La session enfant a pris la base LEGI de la DILA à la place de Légifrance sur indication du mainteneur pendant la séance (confirmée par le mainteneur à la session principale le 30/11/2026). Session enfant archivée sur son accord.

**Séance unique : 30/11/2026, de 07:59:42 à 08:24:14 UTC.** Pages lues par `curl` (HTTP, en-têtes par défaut de `curl`), texte extrait de la page, du PDF ou du XML. L'heure UTC de chaque requête est donnée entre parenthèses. La séance est longue en raison du téléchargement du stock LEGI de la DILA (1,26 Go, de 08:03:30 à 08:24:14).

## 1. Page de l'AEAPP des orientations EIOPA-BoS-25/249

`https://www.eiopa.europa.eu/publications/final-report-revised-guidelines-undertaking-specific-parameters_en` (HTTP 200, 07:59:42) :
- dates affichées : « Publication date 14 July 2025 (Last updated on: 8 September 2026) ». **Aucune mise à jour** depuis JS2 ;
- « The revised Guidelines will become applicable two months after the publication of translations into all official EU languages. Until then, the Guidelines issued in 2015 are applicable. » : formule inchangée ;
- aucune date d'application sur la page.

Page des orientations de 2015 (`https://www.eiopa.europa.eu/publications/guidelines-undertaking-specific-parameters_en`, HTTP 200, 07:59:43) : « Compliance Table 31 January 2023 » et ligne « France 31 January 2023 », inchangées.

Dernière veille de #463 : la date d'application des orientations de 2025 n'est toujours pas fixée.

## 2. ACPR : avis de conformité aux orientations EIOPA-BoS-25/249

- Page de l'avis (`https://acpr.banque-france.fr/fr/publications-et-statistiques/publications/mise-en-oeuvre-des-orientations-de-lautorite-europeenne-des-assurances-et-pensions-professionnelles-1`) : **HTTP 403** (08:00:19), réponse « Access Denied » du frontal du site (595 octets). **Page non consultable** depuis cet environnement : la date « Mise à jour le … » n'est pas relevée. Aucune autre tentative n'a été faite.
- Avis PDF (`https://acpr.banque-france.fr/system/files/2026-11/20261110_avis_conformit%C3%A9_GLs_Specific_Parameters.pdf`) : HTTP 200, `application/pdf`, 233 331 octets (08:00:34). md5 `c28d2311edd7d995f44bc8da77a77e6e`, **identique à JS2**. Le fichier est inchangé à l'octet près.
  - une page (« Page 1 sur 1 »), non daté dans son corps ; métadonnées `CreationDate` et `ModDate` au 10/11/2026 09:29:20 UTC ;
  - texte inchangé (fichier identique), relu : « L'Autorité de contrôle prudentiel et de résolution (ACPR) s'est déclarée conforme aux orientations de l'Autorité Européenne des Assurances et Pensions Professionnelles concernant les paramètres propres à l'entreprise d'assurance (EIOPA-BoS-25/249). […] conformément aux dispositions de l'article 16 du règlement (UE) n° 1094/2010 […] » ;
  - le PDF porte en pied la mention « ACPR-RESTREINT ». Le relevé de JS2 ne la citait pas ; elle figure dans le même fichier (md5 identique) et n'est donc pas nouvelle.

## 3. Règlement d'exécution (UE) 2015/498

Point d'accès SPARQL de l'Office des publications (`https://publications.europa.eu/webapi/rdf/sparql`, HTTP 200 à chaque requête) :
- aucun acte modificatif (`cdm:resource_legal_amends_resource_legal`) de 32015R0498 (08:00:42) ;
- aucune consolidation `02015R0498-*`, que la recherche passe par `cdm:act_consolidated_consolidates_resource_legal` (08:00:50) ou par le préfixe CELEX (`STRSTARTS`, 08:02:51) ;
- notice : `resource_legal_in-force` = 1, entrée en vigueur le 2015-03-26, fin de validité 9999-12-31 (08:01:00) ;
- contrôle de méthode de JS2 : la même requête sur 32015R0035 rend ses **13 actes modificatifs**, de 32016R0467 à 32026R0269 (08:00:43), et **12 identifiants** `02015R0035-*` (08:00:51). Résultat identique à JS2.

## 4. AEAPP, *Q&A*, question 2580

`https://www.eiopa.europa.eu/qa-regulation/questions-and-answers-database/2580_en` : HTTP 429 (« Too Many Requests ») à 07:59:44 et à 08:00:13, puis **HTTP 200** à 08:03:01.
- statut « Final » ; date de soumission « 13 Feb 2023 » ; article « Article 31; Annex XVII » ;
- la réponse au point 1 est **identique mot pour mot** à la citation : « The aggregated losses referred to in Annex XVII B.(1)(a) DR for a given year t should be equal to the claims paid during year t plus the best estimate of the claims outstanding at the year end of the first development year of the accident year t. » Dans le HTML, le dernier « t » est en italique (`<em>t</em>`), ce qui ne change pas les mots.

## 5. Code des assurances

- **Légifrance : non consultable.** Art. R. 352-5 (`https://www.legifrance.gouv.fr/codes/article_lc/LEGIARTI000030564441`, 08:02:58) et art. R. 356-19 (`…/LEGIARTI000036332133`, 08:02:59) : **HTTP 403**, page de défi « Just a moment... » (5 555 octets). Légifrance refuse donc aussi cet environnement.
- **Substitut : base LEGI de la DILA en données ouvertes** (`https://echanges.dila.gouv.fr/OPENDATA/LEGI/`, liste HTTP 200 à 08:03:16) :
  - stock `Freemium_legi_global_20261108-140000.tar.gz` (HTTP 200, 1 260 809 118 octets, de 08:03:30 à 08:24:14) : lu en flux, seuls les deux fichiers XML des articles ont été extraits ;
    - `LEGIARTI000030564441` : NUM `R352-5`, ETAT `VIGUEUR`, DATE_DEBUT 2016-01-01, DATE_FIN 2999-01-01. Lien `CREE` : « DÉCRET n°2015-513 du 7 mai 2015 - art. 4 ». Une seule version (`LIEN_ART` unique, en vigueur) ;
    - `LEGIARTI000036332133` : NUM `R356-19`, ETAT `VIGUEUR`, DATE_DEBUT 2017-12-31, DATE_FIN 2999-01-01. Lien `MODIFIE` : « Décret n°2017-1765 du 26 décembre 2017 - art. 1 ». Versions : `LEGIARTI000030582072` (MODIFIE, du 2016-01-01 au 2017-12-31), puis l'article en vigueur ; aucune version à venir ;
  - incréments postérieurs au stock (24 archives, du `LEGI_20261108-210452` au `LEGI_20261129-205037`, toutes HTTP 200, de 08:03:32 à 08:05:53) :
    - aucun ne contient `LEGIARTI000030564441` ni `LEGIARTI000036332133` ;
    - parmi les 215 fichiers d'articles du code des assurances (`LEGITEXT000006073984`) qu'ils portent, aucun n'a pour numéro R352-5 ni R356-19, et aucun ne cite les deux identifiants ;
    - les listes de suppression (`liste_suppression_legi*.dat`) ne les citent pas.
- Conclusion : selon la base LEGI à jour de l'incrément du 29/11/2026 (20:50), R. 352-5 est en vigueur depuis le 01/01/2016 (création par le décret n° 2015-513, art. 4) et R. 356-19 depuis le 31/12/2017 (modification par le décret n° 2017-1765, art. 1er). Ni version à venir ni abrogation. C'est le même état que dans JS2.
- Limite : la base LEGI est la source des données de Légifrance, mais ce n'est pas la page de Légifrance. L'état relevé est celui du dernier incrément publié (29/11/2026), pas un affichage du 30/11.

## 6. Règlement d'exécution (UE) 2015/2013 (ajout Q-82-5 (a))

- SPARQL : aucun acte modificatif de 32015R2013 (08:00:43). Aucune consolidation `02015R2013-*`, ni par `cdm:act_consolidated_consolidates_resource_legal` (08:00:51) ni par le préfixe CELEX (08:02:51). L'acte existe bien dans le graphe (35 propriétés, 08:00:52), et il a `resource_legal_in-force` = 1, entrée en vigueur le 2015-12-02, fin de validité 9999-12-31 et date du document 2015-11-11 (08:01:00).
- Notice EUR-Lex (`https://eur-lex.europa.eu/legal-content/FR/ALL/?uri=CELEX:32015R2013`) : **HTTP 202, corps vide** à 08:03:01 et à 08:15:34 (défi du site). Non lisible par `curl`.
- La notice a donc été lue sur l'Office des publications : `https://publications.europa.eu/resource/celex/32015R2013`, `Accept: application/xml;notice=branch` (HTTP 303 à 08:15:37, puis HTTP 200 à 08:15:43 ; 1 075 061 octets, cellar `cb4d1758-890f-11e5-b8b7-01aa75ed71a1.0009`). Elle donne :
  - `RESOURCE_LEGAL_IN-FORCE` : true (**en vigueur**) ;
  - entrée en vigueur le 2015-12-02 (publication + 20 jours), fin de validité 9999-12-31 ;
  - aucune relation de modification, de rectification, d'abrogation ni de consolidation ;
  - dernière modification de la notice de l'œuvre : 2022-12-11.

## 7. Actes modificatifs et consolidations de 32015R0035 (informatif, Q-82-5 (a))

SPARQL (08:00:43, 08:00:51, 08:02:51, 08:02:52) :
- actes modificatifs, liste complète (13) : 32016R0467, 32016R2283, 32017R0669, 32017R1542, 32018R1221, 32019R0981, 32019R1865, 32020R0442, 32020R0988, 32021R0526, 32021R1256, 32024R2765, 32026R0269 ;
- consolidations, liste complète (12) : 02015R0035-20150117, -20160402, -20170409, -20170915, -20190101, -20190708, -20200101, -20200730, -20210415, -20220802, -20241114, -20270130. La recherche par lien de consolidation et la recherche par préfixe CELEX donnent la même liste ;
- **rien n'est postérieur à 32026R0269** : aucun acte modificatif plus récent, et aucun acte ne modifie 32026R0269 lui-même. La consolidation la plus récente reste 02015R0035-20270130 ; il n'en existe pas de plus récente.

## Verdict

Sources consultées :
- (1) page de l'AEAPP des orientations EIOPA-BoS-25/249 et page de 2015 ;
- (2) avis PDF de l'ACPR ;
- (3) règlement d'exécution (UE) 2015/498 ;
- (4) question 2580 ;
- (5) code des assurances, par la base LEGI de la DILA ;
- (6) règlement d'exécution (UE) 2015/2013, par SPARQL et la notice de l'Office des publications ;
- (7) actes modificatifs et consolidations de 32015R0035.

Non consultables :
- page de l'avis de l'ACPR : HTTP 403. Sa date de mise à jour n'est pas relevée ; le PDF est identique à l'octet près ;
- Légifrance : HTTP 403 sur les deux articles ;
- notice EUR-Lex de 2015/2013 : HTTP 202, corps vide.

**Aucun fait nouveau.** Toutes les sources lues sont inchangées par rapport au relevé de JS2 du 25/11/2026 :
- AEAPP : dernière mise à jour au 8 September 2026 ; « Until then, the Guidelines issued in 2015 are applicable » ; aucune date d'application ;
- avis de l'ACPR : md5 identique ;
- règlement d'exécution 2015/498 : ni acte modificatif ni consolidation ;
- question 2580 : identique mot pour mot ;
- code des assurances : R. 352-5 et R. 356-19 dans les mêmes versions ;
- règlement d'exécution 2015/2013 : en vigueur, sans modification ;
- 32015R0035 : rien après 32026R0269.

Pas de point d'arrêt PF-3. Ce relevé ne tire aucune conclusion sur le `.tex`. Deux constats sont laissés à la décision de la session principale et du mainteneur :
- la page de l'ACPR et Légifrance n'ont pas été lues directement ;
- l'état du code des assurances repose sur la base LEGI de la DILA (incrément du 29/11/2026).

## Suite (session principale)

E11 (`docs/latex/CONVENTIONS.md`) : « une source non consultable (accès refusé) laisse la date inchangée ». Deux sources n'ont été lues que par un substitut : la page de l'ACPR, à travers son avis PDF identique à l'octet près, et Légifrance, à travers la base LEGI.

**Décision du mainteneur du 30/11/2026 : `\dateconsultation` reste au 25 novembre 2026** (application stricte d'E11). Le relevé vaut **dernière veille de #463** : aucune date d'application des orientations EIOPA-BoS-25/249. Une lecture directe au poste (Légifrance, page de l'ACPR), à la visite de l'étape 3a, pourra encore déplacer la date avant la sortie du brouillon. En conséquence, le passage de `docwriter` (étape 5) attend cette visite, afin de rester unique (règle 9).
