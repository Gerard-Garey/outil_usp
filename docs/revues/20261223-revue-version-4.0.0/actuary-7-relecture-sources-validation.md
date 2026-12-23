*Rédigé par l'agent `actuary-approfondi` (IA), revue de version 4.0.0, étape 4, consultation « sources, validation et inventaire des fonctions », le 23/12/2026.*

# Revue de version 4.0.0 — relecture de fond : sources bibliographiques, vérification empirique, synthèse, inventaire des fonctions

Branche `claude/revue-version-4.0.0`, tête `749cb1e` (le `.tex` et le code y sont ceux de `main` `3772147`). Travail en lecture seule : aucun fichier du dépôt écrit, aucune issue, aucun commentaire. Les scripts de mesure sont hors dépôt, sous `/tmp/claude-0/s/684373063455/scratchpad/actuary7/`.

## 1. Couverture

### 1.1 Ce qui a été lu

**En entier**

- Le brief commun de l'étape 4 ; `docs/agents/revue-de-version.md` ; dans `docs/revue-de-version.md`, la rubrique 1 et les lignes des treize décisions du lot.
- `docs/exigences.md` (161 lignes).
- `docs/latex/doc_tests_usp.tex`, l. 20148 à 23087 (Partie IV : vérification empirique, compléments bibliographiques, traçabilité, synthèse et lecture des verdicts) et l. 717 à 2538 (inventaire des fonctions), par tranches consécutives, jusqu'à la dernière ligne de chaque plage.
- Passages du `.tex` désignés par le lot : l. 2740-2811 (déclaration de péréquation, D-106), l. 11922-11965 (puissance enveloppe), l. 15330-15342, l. 18470-18482, l. 18700-18712, l. 18960-18972 ; en plus, l. 6660-6676 (fiche de la procédure de Monte-Carlo, pour une contradiction relevée en Partie IV).
- `docs/references/verifications-fl.md` (relevés du 25/10, du 27/10 et du 29/11/2026).
- `docs/revues/20261129-s11-cloture/synthese.md` ; `docs/revues/20261129-a5-cloture/synthese.md`. Pour la première, et pour `etape-6-visa-actuary.md` ci-dessous, les lignes les plus longues ont été tronquées à l'affichage (2 600 et 1 500 caractères) : la fin de quelques puces n'a pas été lue.
- `docs/revues/20261130-js3-jalon/poste-windows/README.md`, `codes_de_sortie.txt`, `sortie_test_reproductibilite.txt` ; `docs/revues/20261130-js3-jalon/etape-6-visa-actuary.md`.
- `docs/revues/20261126-jalon-3.1.1/poste-windows/README.md` et `codes_de_sortie.txt`.
- `.github/etiquettes/v4.0.0.txt`.
- Export : `issue-501.md` (corps et commentaire du 29/11), `pr-627.md` (corps).
- `R/engine.R` : `usp_pi()`, `usp_noyau()`, `usp_objectif()` (l. 1929-1964), `usp_kkt_satisfaite()` et `usp_ajuster()` (l. 2243-2382), `usp_valider_ajustement()` (l. 2490-2545), `.usp_puissance_enveloppe_h2_calcul()` (l. 3851-3866), `stat_bartels()` (l. 3433-3438).

**En partie**

- `docs/references/inventaire-non-relu.md` : en-tête, statuts, classes d'effet, tableau de la classe A (colonnes référence, statut, effet), bilan chiffré (l. 138-147). Classes B et C non lues ligne à ligne.
- `docs/revues/20261129-s11-cloture/actuary-revue-cloture-s11.md` : plan, synthèse, § 1.2, § 3 (Bartels) et « Retour », par recherche.
- `docs/revues/20261129-s11-cloture/regulatory-matrice-cloture-s11.md` : les trois passages qui portent la vigilance V1 (l. 109, 199, 253).
- `docs/adr/0006-plateforme-de-production-des-references.md` : annotation du 14/11/2026 et note du 25/11/2026 (l. 160-200), qui portent le critère de la batterie sous Windows.
- `docs/revues/20261130-js3-jalon/README.md` (45 premières lignes) et `etape-3b-sources.md` (§ 1 à 7, lignes tronquées à l'affichage).
- `docs/revues/20261130-js3-jalon/poste-windows/sortie_comparer_references_deux_parts.txt` (9 781 lignes) : tête, et recherche des chemins `p_mc`, `p_retenue`, `p_exacte`, `p_asymptotique`, `parametre_final`, `B_effectif`, `ic_bootstrap`, `err_mc`.
- `docs/suivi-documentation/IV.md` et `III-M.md` : entrées d'A5 et de JS3, par recherche.
- `docs/feuille-de-route.md` : lignes de Q-63-10, Q-81-5 et Q-81-6, par recherche (l. 5127-5180).
- Export : `pr-638.md` (lignes PA-2 et visa), `issue-388.md` (commentaire du 29/11), `issue-377.md` (commentaire `7261769706`, par recherche).

**Non lu**

- Export : `pr-633.md`, `pr-639.md`, `issue-625.md`, `issue-463.md`.
- `docs/revues/20261129-a5-cloture/revue-finale-a5.md` ; les rapports d'`app-review` de S11 ; les dossiers `mesures/` ; la sortie brute de la batterie de 3.1.1 ; le reste de l'ADR 0006 ; `CONTEXT.md`.
- **Aucune source externe n'a pu être consultée.** `www.actuaries.org.uk` (Mack, 1997) est refusé par le proxy de la session (« connect_rejected, HTTP 403 ») ; `projecteuclid.org` (Bickel et Freedman, 1981 ; Singh, 1981) n'est pas résolu par l'outil de lecture de pages. Je n'ai pas essayé d'autre hôte. Toute affirmation de ce rapport sur le contenu d'une source externe est donc marquée *non vérifiée sur pièce* ; pour la lever, ces deux hôtes doivent être autorisés dans les réglages réseau de la session.

### 1.2 Mesures exécutées

R 4.3.3, `LC_ALL=C.UTF-8`, moteur chargé par `charger_moteur()`. Scripts : `d106.R`, `v1.R`, `v1b.R`, `t54.R` (dossier cité en tête).

| Mesure | Résultat |
|---|---|
| **D-106** : `run_engine()` sur le jeu de contrôle (`tests/donnees/donnees_ln.csv`), segment 1 de l'annexe XIV, T = 8, B = 99, `activite_perequation = FALSE`, σ standard de la table contre σ saisi à la valeur de l'acte | primes : 0,106222802122 contre 0,101852802122, écart **0,00437** ; réserve n° 1 : 0,107552802122 contre 0,106222802122, écart **0,00133** ; crédibilité 0,81. Les deux valeurs du `.tex` (l. 2804) sont retrouvées |
| **V1** (D-83) : volumes du jeu de contrôle, pertes construites pour que γ̂ tombe au voisinage d'une borne de `BORNES_GAMMA` = [−12 ; 3] ; les 54 démarrages d'`usp_ajuster()` rejoués un à un | **borne haute** : 3 cas V1 sur 15 points (γ̂ visé de 3 − 4e-6 à 3 − 1,2e-6). Exemple : γ̂ retenu 2,999999717 (sur la borne à `TOL_DELTA_BORD` près), 27 démarrages sur la borne et 27 qui satisfont KKT, calcul accepté ; σ̂ retenu 282,749778863 contre 282,748809222 pour les démarrages KKT, **écart relatif 3,4e-06** ; σ_USP = 189,2 (soit 18 920 %), avec l'avertissement « Ratio y_t/x_t hors de la plage plausible ». **Borne basse** : 0 cas sur 75 points (23 de −12 − 2e-6 à −12 + 1e-4, puis 52 de −12 + 9,75e-7 à −12 + 1,0005e-6 au pas de 5e-10) : tous les démarrages basculent ensemble |
| **Table des tests du jeu de contrôle** (méthode de primes, II-1, T = 8, B = 999, graine par défaut) | 54 lignes, 28 colonnes ; 13 p-values de Monte-Carlo retenues, 6 exactes (dont celle de Pitman, par permutation), 34 diagnostics et 1 ligne non applicable ; 5 des 6 lignes à p exacte portent une p de Monte-Carlo non retenue ; verdicts : 17 `OK`, 1 `ALERTE`, 1 `ECHEC`, 35 `INFO` ; Bartels : p exacte 0,4703373, p de Monte-Carlo 0,490 ; σ_USP 0,1114524114. Les décomptes du `.tex` (l. 20225-20228, 22912-22916, 2478) sont retrouvés |

Vérifications par le calcul, sans exécution : bornes de Clopper-Pearson pour zéro événement (l. 21105-21107 et 21854-21857 : 2,0e-5, 2,0e-2 et 1,5 %) ; niveaux 0,099, 0,049, 0,098 et 0,048 à B = 999 (l. 20270-20271, 21675) ; 1 − 0,9^13 = 0,746 et 1 − 0,9^12 = 0,718 ; médiane de F(1, 7) = 0,506 (l. 22855) ; variance 1/9 de la projection du noyau de Kendall (l. 21553) ; graine 20 260 831 + 539 169 = 20 800 000 (l. 20639) ; seuils de Cox-Stuart (l. 22973-22976) ; valeurs de DW du vecteur alterné, 4(T−1)/T et 4T/(T+1) (l. 1371-1372) ; erreur de Monte-Carlo bilatérale √(p(2−p)/B) (l. 22316) ; (1−c)(σ_annexe − σ_acte) = 0,19 × 0,023 et 0,19 × 0,007 (l. 2802-2804). Toutes exactes.

### 1.3 Verdict par décision

| Décision | Verdict | Justification |
|---|---|---|
| D-78 | confirmée | Le relevé du 29/11 (`verifications-fl.md`, R29.0 et R29.1) consigne la requête (HTTP 200), l'empreinte SHA-256 identique à l'empreinte attendue, les pages lues en rendu graphique et les 24 cellules de la p. D6.49 ; les trois lieux du `.tex` (l. 18706, 20820, 22497-22507) disent exactement ce que le relevé établit, sans plus. *Non revérifiée par moi sur le document* (hôte refusé) |
| D-79 | confirmée | Citation relevée sur pièce (#377, commentaire `7261769706` : « As a final check for calendar year effects we can plot all standardized residuals […] against the calendar years », figure 14, p. D6.51) ; le résidu tracé est celui de `mw_residus()` ; le `.tex` (l. 15335-15338, 22503-22506) borne l'attribution au tracé et dit les moyennes par diagonale « propres à l'outil ». *Non revérifiée par moi sur le document* |
| D-80 | → AV-1 | Fermeture le jour de la première tentative, sources de classe A laissées non lues alors que cinq d'entre elles sont lisibles gratuitement par une personne |
| D-81 | confirmée | [P] est le statut que donne la convention de l'inventaire (notice vérifiée, texte non lu) ; la classe A est juste, la p exacte de Bartels étant retenue avec un verdict à π̂_t constant (mesuré : 0,4703, `OK`). Le risque est borné : loi, p_min et doublement sont recalculés par l'outil et confrontés à l'énumération brute (l. 20178-20181), seule la définition de RVN vient de l'article. Reste couvert par AV-1 |
| D-82 | confirmée | Dérivation refaite (raisonnement) : la densité de la direction de w sous N(0, s²A) est proportionnelle à \|A\|^(−1/2) (w′A⁻¹w)^(−m/2), d'où, par Neyman-Pearson, le rejet pour w′(A_n⁻¹ − k A_a⁻¹)w > 0 ; le code (l. 3851-3866) calcule bien, dans les deux sens, P(Σ(1 − k/a_j)χ²_j > 0) = α puis P(Σ(a_j − k)χ²_j > 0). Le résultat ne dépend d'aucun énoncé de l'ouvrage ; la mention « non relue » (l. 11940-11943, 22052-22055) est exacte et suffit |
| D-83 | confirmée | Mesure faite ici (§ 1.2) : V1 est atteignable, mais seulement quand γ̂ est à 1e-6 près de la borne haute (σ̂ de l'ordre de vingt fois le ratio moyen, σ_USP de 18 920 % dans l'exemple), avec un écart relatif de σ̂ de 3,4e-6 au plus ; non atteinte à la borne basse. Aucun effet sur un σ_USP qu'un dossier puisse porter : pas d'issue. La mesure est à consigner (défaut mineur 7) |
| D-84 | confirmée | Le `.tex` dit « Lecture proposée, non démontrée » et « ne s'appuie sur aucune source » (l. 18473-18478, 18966-18967), ce que le relevé établit (R29.0, ligne 1g). C'est la conduite que demande le cahier des charges (§ 3.4). Une formulation plus affirmative subsiste dans la fiche (défaut mineur 5) |
| D-85 | confirmée, pour la part actuarielle | Faits vérifiables retrouvés : σ_USP des sept cas égaux aux références dans les deux relevés ; limite de Bartels à T ≤ 9 sans ex æquo (l. 1323-1329) ; sources de classe A en mention datée (inventaire). La liste des limites omet deux points de fond de la version (défaut mineur 6). La part réglementaire et la part d'organisation ne sont pas de mon ressort |
| D-86 | → AV-1 | Pour la part de fond : la date butoir appliquée aux sources n'a laissé aucun délai. La règle d'organisation elle-même relève d'`architect` |
| D-106 | confirmée | Les deux valeurs sont retrouvées par `run_engine()` (§ 1.2) et égales à l'identité (1 − c)(σ_annexe − σ_acte) qu'écrit le `.tex`. L'absence de script versionné est un défaut mineur (n° 8). Le qualificatif « sens prudent » et la lecture de l'article 149 relèvent de `regulatory` |
| D-143 | confirmée, pour la part actuarielle | Mêmes deux feuilles qu'à JS3, mêmes valeurs ; voir D-275. Le fait d'accepter une batterie dont les scripts rendent le code 1 relève d'`audit` et d'`architect` (§ 4) |
| D-274 | confirmée | Ne pas élargir d'avance les écarts admis est la bonne règle : toute feuille nouvelle au-delà du seuil reste portée à un expert. Les tests de péréquation et de Bartels, verts sous Windows (22/22 et 29/29), n'ont pas à conditionner l'acceptation : aucun des sept cas n'exerce le premier, et la p exacte de Bartels ne tire rien |
| D-275 | confirmée | Vérifié sur la sortie brute : aucune feuille `p_mc`, `parametre_final`, `B_effectif`, `ic_bootstrap` ni `err_mc` dans la part numérique des sept cas ; seules trois p non simulées diffèrent, de 4,0e-15 au plus. Les deux feuilles au-delà du seuil sont la statistique d'une réplication (483) de `BP` et de `BP79`, à 0,0158 et 0,0024 pour des statistiques observées de 0,0750 et 0,0551 : aucun décompte Monte-Carlo ne peut basculer. Les p de famille, qui lisent les rangs, sont identiques au bit. **Sans effet sur σ_USP, une p-value, un verdict ou un intervalle.** Réserve déjà écrite dans l'ADR 0006 : les tirages du flux complémentaire ne sont pas stockés, leur marge au bord n'est pas mesurable |

Bilan : onze décisions confirmées, deux renvoyées au constat AV-1.

### 1.4 Réponses aux quatre points de la session

1. **Les quatre statuts sont-ils distingués partout en Partie IV ?** Oui. Chaque mesure porte son statut (« constat de simulation sous ce plan », « quantité exacte évaluée par quadrature », « vérification numérique d'une même définition »), « compatible » est défini comme « aucune distorsion détectée », jamais « exact », et l'erreur liée à B est séparée de l'erreur liée à T et de celle liée au nombre de jeux simulés (l. 20709-20719, 21065-21068, 21506-21509). Je n'ai relevé aucune confusion de statut. Une seule phrase attribue à une référence plus qu'elle ne porte (défaut mineur 1).
2. **Une référence, une page ou une vitesse sont-elles affirmées sans vérification sur pièce ?** Aucun numéro de page n'est donné pour un texte non lu : les pages citées sont celles de textes lus, et la notice dit sur quel support (aperçu Google Books, prépublication, version de travail). En revanche, des **contenus** et deux **vitesses** sont affirmés sur des textes que le document déclare lui-même non relus. C'est l'objet du constat AV-1.
3. **La synthèse dit-elle ce que les tests permettent de conclure à T = 8 ?** Elle le dit pour un rejet, pas pour un non-rejet. C'est l'objet du constat AV-2.
4. **La vigilance V1 mérite-t-elle une issue ?** Non (D-83, mesure du § 1.2).

## 2. Constats de version

### AV-1 — Des références qui fondent des résultats sont restées non lues, alors que plusieurs sont lisibles gratuitement par une personne

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-80 et D-86 ; `docs/latex/doc_tests_usp.tex`, section `sec:biblio` (l. 21519-22603).

**Constat et preuve**

- Le cahier des charges demande de « vérifier que chaque référence soutient réellement l'affirmation » et de ne fabriquer « aucun théorème, numéro de page ou vitesse de convergence » (`docs/exigences.md:77-78`). *Vérifié.*
- À la clôture de la version, 110 notices ne sont pas vérifiées sur le texte intégral, dont 17 de classe A, celle des sources qui fondent un résultat restitué (`docs/references/inventaire-non-relu.md:142-147`). Dans `sec:biblio`, 36 lignes portent une mention « non relu » pour 61 entrées (décompte par recherche sur les l. 21519-22603). *Vérifié.*
- La date butoir a été déclarée atteinte le jour de la tentative. Pour Lehmann et Romano, la tentative du 29/11 à 20:01 UTC est la « première tentative documentée » (`issue-501.md`, commentaire `7261778959`) ; la décision de fermeture est du même jour (`pr-638.md`, l. 31 : « date butoir atteinte pour les autres sources, mention datée gardée ») ; #388 et #501 sont fermées à la fusion du 30/11 à 06:04 UTC. *Vérifié.*
- Le motif de fermeture est le « cas (3) » de la décision Q-63-10, accès payant ou institutionnel (`docs/feuille-de-route.md:5172`). Or le relevé écrit que « les défis anti-robot […] sont le premier barrage partout », et il range sous le cas (3) un « compte JSTOR personnel » pour Mann (1945), Best et Roberts (1975), Pitman (1937), Cox et Stuart (1955) et Breusch et Pagan (1979) (`issue-388.md`, commentaire `7261787180`) ; l'inventaire parle de « compte JSTOR personnel gratuit assimilé » (en-tête, mise à jour du 29/11). Cinq sources de classe A ne sont donc bloquées que par l'ouverture d'un compte gratuit. *Vérifié sur les pièces du dépôt ; l'offre de JSTOR elle-même n'est pas vérifiée.*
- Des contenus de textes non relus alimentent les tableaux de fond du document. *Vérifié, lieux cités :*
  - deux vitesses en O(T^(−1/2)) : Berry (1941) et Esseen (1942), l. 21538-21544 ; Callaert et Janssen (1978), l. 21546-21557 (« Texte non relu ») ;
  - Jöckel (1986) et Marriott (1979), qui « fondent le choix d'un B de l'ordre du millier » et « justifient la ligne (B) du tableau » des convergences, l. 21690-21692 ;
  - Bowman et Shenton (1975), « lenteur de convergence », repris au tableau de la synthèse, l. 21925-21930 et 22986 ;
  - Shapiro, Wilk et Chen (1968), cités pour qu'« une p-value élevée n'apporte quasiment aucune information à T faible », l. 21935-21938 ;
  - Milliken et Graybill (1970), loi F exacte de RESET, « confirmé par une source secondaire », l. 21960-21968 ;
  - England et Verrall (2002), fondement du bootstrap de résidus, l. 22564-22569.
- La réserve est écrite à chaque entrée et dans le message de l'étiquette (« sources de classe A gardées en mention datée »). Rien n'est caché. *Vérifié.*
- Je ne connais aucun résultat du moteur qui dépende de ces textes : les lois exactes sont recalculées et confrontées à des énumérations (l. 20170-20186), et les vitesses ne servent à aucun calcul. *Hypothèse, étayée par la lecture de la Partie IV, non par une relecture des 110 notices.* Je ne peux pas dire si chacun de ces textes soutient l'affirmation qui lui est prêtée : aucun n'a pu être consulté dans cette session.

**Ce que cela change.** Aucun σ_USP, aucune p-value, aucun verdict. Le risque est celui du dossier : un relecteur de l'ACPR qui ouvre un de ces articles et n'y trouve pas ce que le document lui prête. La mention « non relu » protège de la faute, pas de la question. Pour l'organisation : une date butoir déclarée atteinte le jour même ne laisse à personne le temps d'obtenir la pièce.

**Solutions**

1. **Maintenir.** Les mentions restent, la limite reste dans l'étiquette. Coût nul ; le dossier part avec 17 notices de classe A non lues.
2. **Réécrire sans lire.** Ramener chaque portée qui affirme le contenu d'un texte non lu à ce qui a été vu, sur le modèle déjà employé pour Davies, Triggs et Newbold (« d'après son titre et sa notice », l. 21914-21918), et retirer du tableau des convergences les vitesses sans source lue ou les dire « résultat classique, non relu ». Un passage court de `docwriter`, un visa. Aucune source nouvelle.
3. **Lire avant la remise.** Une séance d'une personne (compte JSTOR gratuit pour les cinq articles cités ; les *Annals* pour Callaert et Janssen, Dwass, Jöckel, Bickel et Freedman, Singh), relevé au format de Q-63-10, puis `docwriter`. De l'ordre d'une demi-journée pour le mainteneur, ou une session à réseau complet si les hôtes s'ouvrent. La date butoir devient la remise du dossier, fixée avant la tentative.
4. **2 puis 3** : la réécriture maintenant, la lecture de la classe A et des deux vitesses avant la remise.

**Avis du relecteur.** Solution 4. La fermeture du 29/11 était défendable pour clore la phase, et la transparence du document est réelle. Mais la raison donnée (« payant ») ne vaut pas pour les cinq articles de JSTOR, et la classe A est précisément celle qu'un contrôleur regardera. La règle de la date butoir avec repli (D-86) est bonne ; elle demande seulement que la date soit postérieure à la première tentative.

### AV-2 — La synthèse explique qu'un échec peut être fortuit, mais ne dit pas qu'un `OK` prouve peu à T = 8

- **Nature** : défaut, majeur. Rien de chiffré n'est faux ; le défaut est une omission dans la section qui porte les conclusions. Je le classe majeur parce qu'il touche l'usage de la version, pas un résultat.
- **Importance** : normale.
- **Objet** : `docs/latex/doc_tests_usp.tex`, section `sec:synthese` (l. 22710-23086).

**Constat et preuve**

- La ligne `OK` du tableau des verdicts est définie par la seule mécanique : « p-value retenue […] au-dessus du seuil d'alerte » (l. 22720-22725). La ligne `ECHEC` porte une mise en garde : « N'invalide pas mécaniquement l'USP » (l. 22728-22730). *Vérifié.*
- Le « Rappel final » ne chiffre que les faux échecs : « au moins un verdict `ECHEC` survient dans 37,55 % (J1) et 39,95 % (J2) des jeux simulés » sous le modèle (l. 23073-23083). Le paragraphe qui suit le tableau fait de même pour Merz-Wüthrich (l. 22778). *Vérifié.*
- Dans toute la section, la seule phrase sur la valeur d'un non-rejet concerne les lignes de lecture conjointe : « une valeur élevée n'atteste pas l'adéquation (puissance mesurée sous plans, le plus souvent faible) » (l. 22937-22940). Rien de tel pour les verdicts `OK` des lignes de test. *Vérifié par lecture intégrale de la section.*
- Le document sait pourtant que la puissance est faible, et le dit ailleurs :
  - sur le jeu de contrôle, « même l'écart le plus grand de la famille ne serait détecté que dans 13 % des cas par le meilleur test invariant : un `OK` n'y démontrerait pas la structure de variance » (l. 11962-11964) ;
  - D'Agostino : puissance de 39 % contre une loi exponentielle (l. 22985) ;
  - encadré de la vérification : la validation « ne dit rien de la puissance du dispositif contre des écarts réalistes au modèle, laquelle reste faible » (l. 20774-20775).
- Sur le jeu de contrôle, 17 des 19 lignes de type test sortent `OK` (mesure du § 1.2). C'est ce tableau qu'un lecteur prendra pour une validation.
- Le cahier des charges veut que T = 8 soit « explicitement pris en compte dans toutes les conclusions statistiques » (`docs/exigences.md:9`). *Vérifié.*

**Ce que cela change.** Qui ne lit que la synthèse retient que les échecs sont souvent fortuits et que les `OK` valent validation. L'asymétrie va dans le sens favorable à l'entreprise qui demande l'approbation : c'est le reproche qu'un contrôleur fera en premier. Aucun résultat ne change.

**Solutions**

1. **Deux phrases symétriques** (`docwriter`, visa d'`actuary`) : à la ligne `OK`, « non-rejet, qui n'établit pas l'hypothèse : à T = 8 la puissance mesurée est le plus souvent faible (tableau `tab:tracabilite-puissance`) » ; au rappel final, les trois chiffres ci-dessus en regard des taux de faux échecs. Coût : un commit `docs:` court.
2. **Un tableau « ce qu'un `OK` permet de conclure »** par hypothèse (H1 à H4, M1 à M5), avec la plus forte puissance mesurée de chaque famille et son plan. Plus utile au lecteur, plus long : un avis d'`actuary` pour choisir les chiffres, puis `docwriter`.
3. **Porter la même phrase dans l'application et le rapport figé** (avertissement lié à T = 8, exigences § 5.3 et 5.6). À instruire par `app-review` : je n'ai pas lu ce que l'interface affiche (§ 4).
4. **Laisser en l'état**, les fiches le disant test par test. Coût nul ; l'asymétrie reste dans la section la plus lue.

**Avis du relecteur.** Solution 1 dans cette revue ; la solution 3 si `app-review` constate le même manque à l'écran.

## 3. Défauts mineurs

1. `docs/latex/doc_tests_usp.tex:20715-20717` — « la validité du bootstrap paramétrique est asymptotique en T (Bickel et Freedman, 1981 ; Singh, 1981) » prête à ces deux articles ce que la fiche de la procédure leur refuse : « pour le bootstrap non paramétrique d'échantillons i.i.d. […] dont la transposition au présent modèle […] n'est pas démontrée » (l. 6668-6671). Même glissement à l'entrée de `sec:biblio`, « ce qui fonde […] l'emploi du bootstrap ici » (l. 21723-21728). Aligner sur la fiche.
2. `docs/latex/doc_tests_usp.tex:20726-20727` — « (54 démarrages, `factr = 1e5`, puis `1e2`) » se lit comme deux passes d'`usp_ajuster()`. Le code n'en fait qu'une, à `factr = 1e2` (`R/engine.R:2272-2273`) ; 1e5 est la valeur antérieure, d'après le commentaire du code. L'inventaire, lui, est juste (l. 1229-1231).
3. `docs/latex/doc_tests_usp.tex:21690-21692` — « fondent le choix d'un B de l'ordre du millier » : contenu affirmé pour deux textes déclarés non relus. Repris par AV-1.
4. `docs/latex/doc_tests_usp.tex:22564-22565` — le bootstrap de résidus est dit « seul possible ici » : il est le seul qui n'ajoute pas d'hypothèse de loi au modèle de Mack, ce qui n'est pas la même chose. Texte déclaré non relu.
5. `docs/latex/doc_tests_usp.tex:18962-18964` — « deux `ECHEC` simultanés sont deux signaux distincts » est affirmé dans la fiche, alors que la tête de section présente la même lecture comme « proposée, non démontrée » (l. 18473-18477). L'indépendance des deux p-values sous le modèle ne dit rien de leur réaction commune à un même écart.
6. `.github/etiquettes/v4.0.0.txt` — le message ne dit pas que la liste des tests a changé (une ligne de type test de plus, Bartels ; familles E. et lecture conjointe recomposées), et les « Limites » omettent que le niveau de la p de Monte-Carlo de cette ligne n'est pas mesuré (`.tex` l. 20324-20327). L'étiquette est posée et ne se réécrit pas : à porter dans la feuille de route.
7. `docs/revues/20261129-s11-cloture/synthese.md` (ligne « `regulatory` V1 ») — « atteignabilité non mesurée » : elle l'est désormais (§ 1.2). À consigner à l'étape 9, V1 étant close sans issue.
8. `docs/latex/doc_tests_usp.tex:2804-2806` — « mesuré par `run_engine()` » sans script versionné. Les valeurs sont exactes ; une assertion de `tests/unitaires/test_perequation.R` les fixerait.

## 4. Questions pour un autre relecteur

- **`audit` et `architect`** (D-143, D-275) : la batterie sous Windows est acceptée par lecture des sorties contre les cinq points de l'ADR 0006, les deux scripts rendant le code 1. Le critère n'est porté par aucun script. Faut-il un mode qui l'applique et rende un code de sortie, pour que l'acceptation ne repose pas sur une lecture ? Pièces : `docs/revues/20261130-js3-jalon/poste-windows/README.md`, `codes_de_sortie.txt`.
- **`regulatory`** (D-106) : le qualificatif « sens prudent » (`.tex` l. 2803) et le cas de l'activité soumise en partie ; (D-85) la limite « consultation de sources par substitut le 30/11 ».
- **`app-review`** (AV-2) : l'onglet Tests et le rapport figé disent-ils qu'un `OK` n'établit pas l'hypothèse à T = 8 (exigences § 5.3 et 5.6) ?
- **`architect`** (D-86) : la règle de la date butoir doit-elle exiger une date postérieure à la première tentative ?

## 5. Retour

- **Statut** : `complet` pour la mission (treize verdicts, deux plages du `.tex` et `docs/exigences.md` lus jusqu'à la dernière ligne, rapport écrit). Les sources du lot listées « non lu » au § 1.1 ne l'ont pas été.
- **Résultat** : onze décisions confirmées, deux renvoyées à AV-1 ; deux constats de version (AV-1, décision à reconfirmer ; AV-2, défaut majeur), tous deux d'importance normale ; huit défauts mineurs ; quatre questions.
- **Preuves**
  - *Vérifiées* : les trois mesures du § 1.2 (commandes et sorties) ; les vérifications par le calcul du § 1.2 ; les citations `fichier:ligne` de chaque constat ; la dérivation de la puissance enveloppe et sa concordance avec le code ; le contenu de la sortie brute de la batterie de JS3.
  - *Hypothèses* : aucun résultat du moteur ne dépend d'un texte non lu (AV-1) ; l'exemple de V1 vaut pour les volumes du jeu de contrôle, je n'ai pas balayé d'autres volumes ni cherché le cas de deux bassins d'objectif égal à 1e-6 près.
  - *Non vérifiés* : le contenu de Mack (1997) (D-78, D-79), que je tiens du relevé du 29/11 ; le contenu de toute autre source externe ; l'offre de lecture gratuite de JSTOR ; la batterie de 3.1.1, lue sur son README seulement ; le nombre de pages du PDF et les empreintes cités par l'étiquette.
- **Informations manquantes** : accès à `www.actuaries.org.uk` et à `projecteuclid.org`, refusés dans cette session.
- **Décisions non résolues** : AV-1 et AV-2, au mainteneur.
- **Critères déclenchés** (`docs/agents/routage.md`, § 4) : aucun changement de résultat ; aucun désaccord avec un autre agent ou un ADR. Pour AV-1, la question « chaque référence soutient-elle l'affirmation » n'est tranchée par aucune pièce disponible : c'est un problème de documentation accessible, non de lecture divergente.
- **Constats hors périmètre** : aucun au-delà des défauts mineurs du § 3 (critère de l'ADR 0018 : « aucun » pour chacun, sauf le n° 1 et le n° 2, E5 possible, affirmation du document sur une source ou sur le code).
- **Prochaine action recommandée** : présenter AV-1 et AV-2 en séance ; si la réécriture est retenue, la joindre au passage unique de `docwriter` de l'étape 9 avec les défauts mineurs 1, 2, 4 et 5.
