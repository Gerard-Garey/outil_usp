# Seconde revue de version 4.0.0 : inventaire présenté au mainteneur, par relecteur (26/12/2026)

*Mis en forme par la session principale (IA) à partir de `docs/revue-de-version.md`, rubrique 2, qui donne aussi la date, la consignation et le domaine. L'auteur est entre parenthèses. Rien n'est jugé à ce stade.*

## `architect` — 53

- **D-3** (`actuary-approfondi`) : L'entrée `Bartels` reste dans `USP_CATALOGUE_MC` (32 entrées, 14 statistiques à `extremes`) ; la retirer est écarté.
- **D-11** (mainteneur) : Le visa de #659 vaut avec le numéro 4.1.0 gardé, malgré un verdict changé, sous la condition déjà prévue (B6, gel).
- **D-16** (plan ; `coder`, `actuary-approfondi`) : Les sept références reçoivent un patch non numérique du seul champ `detail`, sans régénération.
- **D-25** (mainteneur) : La mesure de l'effet de l'ordre chronologique des volumes est versionnée dans B4, par extension du périmètre de #661.
- **D-32** (mainteneur, sur reco. d'`actuary`) : **Q-1 (a)** : les deux contrôles de `tests/grille_regime_t8.R` déjà en échec avant #48 sont corrigés dans #662, par extension de périmètre.
- **D-71** (`docwriter`, accepté par `actuary`) : Des redites et valeurs sont retirées de fiches pour tenir le plafond de caractères, avec la liste au suivi.
- **D-72** (session, `docwriter`, sans objection d'`actuary`) : `\versiondoc` est relevée à chaque branche qui change le `.tex` (5.4 à 5.7), par usage, et `\dateconsultation` n'est pas déplacée.
- **D-73** (session, `docwriter`) : La correction minimale M32 de #659 retire la rubrique 7 de `fiche:bartels` et laisse une quinzaine de passages faux jusqu'au passage de fin de branche, listés dans un rapport.
- **D-74** (session) : Le passage unique de `docwriter` est suivi, dans B4 comme dans B5, de rappels bornés après le visa et la revue finale.
- **D-75** (`architect`, en exécution de CV-29) : Les commits de S10 contraires à M30 (#48, #386) sont laissés tels quels et ne font pas précédent.
- **D-76** (session (choix), `architect-approfondi` (avis), mainteneur (confirmation)) : Le code qui change un résultat **sans** régénération attend le visa sur `claude/regeneration-<issue>`, poussée, sans PR ni `references.yml` ; écartés : code non commité, `claude/sauvegarde-<issue>`, commit puis visa.
- **D-77** (session (critère A11 du plan)) : « Un seul commit » se lit, sans régénération : un commit `moteur:` avec ses tests (et le patch éventuel), puis, si l'interface change, un commit `app:`, CI verte à chacun.
- **D-78** (session ; gardé par le mainteneur) : Rang (b) du visa : la session consigne dans la PR chaque condition de l'autorisation d'avance et sa vérification, ajout à la décision CV-30.
- **D-79** (session, sur `/code-review` et `audit` (C3, N1 à N3)) : Le code visé est contrôlé deux fois contre la tête visée (`git diff --quiet`, sur l'index avant tout commit, puis après le dernier) ; un écart demande un nouveau tableau et un nouveau visa.
- **D-80** (session, `architect-approfondi`) : La CI ne tournant pas sur la branche éphémère, les batteries y sont lancées dans la session avant la demande de visa ; un patch non numérique n'y est pas commité.
- **D-81** (session, `architect-approfondi`, sur CV-33) : Procédure de revue : sept écarts au dépôt modèle soldés un par un ; le document se suit sans table de correspondance.
- **D-82** (session, `architect-approfondi`, sur CV-3) : Revue ciblée : le diff part de la **fusion de la revue précédente**, le SHA de départ de la version ne changeant pas ; audit complet par exception si l'étape 7 n'a pas eu lieu.
- **D-83** (session, sur CV-3 et CV-38) : Dans une revue ciblée, la matrice de `regulatory` porte sur ce qui a changé, celle de la revue précédente valant pour le reste.
- **D-84** (session, `architect-approfondi`) : Les décisions de séance se consignent en une ligne datée du § 4, `E-jj/mm (CV-n)`, sans numéro M.
- **D-85** (session, sur CV-33) : L'état final du fichier de revue est versé dans `docs/revues/` avant son retrait, et la revue suivante l'y lit, non dans l'historique git.
- **D-86** (mainteneur (CV-33) ; rédaction `architect-approfondi`) : Une branche de revue de version s'ouvre sans périmètre fermé ; une décision de séance tient lieu de décision expresse au-delà de cinq numéros.
- **D-87** (`architect-approfondi`) : La branche `claude/sauvegarde-78e-point` est déclarée cas unique, sans précédent ; les six traits de l'ADR 0007 restent seuls en vigueur.
- **D-88** (`architect-approfondi` (rapprochement avec l'ADR 0010)) : Sur une branche de revue de version, la règle 10 est dérogée : la revue finale complète ne porte que sur ce qui suit la tête auditée ; sans audit, la règle ordinaire s'applique.
- **D-89** (`architect-approfondi`, sur CV-32) : Une fiche d'attente ne contient que rubriques vides, noms, rangées et décomptes exigés par la concordance ; elle ne compte pas comme le passage de `docwriter` ; rendre `--strict` tolérante est écarté.
- **D-90** (`architect-approfondi`) : Les tris de constats antérieurs ne sont pas repris après l'extension d'E5 et la règle du seuil 0,10.
- **D-91** (session, sur CV-34) : Sonde des fiches : citation sans lecture du dépôt, jumelle comprise ; en cas d'écart, attente de 15 minutes au plus, seconde sonde, puis arrêt ou session neuve ; résultat dans la PR.
- **D-92** (session, sur CV-37) : Point d'étape hors branche en deux consultations : `architect-approfondi` rend sans écrire, puis `architect` consigne au premier commit de la branche suivante.
- **D-93** (session) : `architect` écrit aussi `docs/feuille-de-route.md` quand le brief lui demande de consigner.
- **D-95** (session, sur CV-37) : Une session enfant n'est lancée que sur accord du mainteneur, en lecture seule, et rend requête, heure, réponse et SHA-256.
- **D-96** (session, sur CV-37) : Une issue dépendant d'une pièce extérieure n'a pas de ligne de fermeture, sauf date butoir et repli fixés au plan.
- **D-97** (mainteneur ; intégration par la session) : B2 s'ouvre avant la fusion de #642, ce qui lève l'ordre fixé la veille ; #642 est ensuite intégrée à B2 par un commit de fusion.
- **D-98** (mainteneur) : Fenêtre de compactage automatique à 1 million de tokens (session et dix fiches) et `idleCompaction` à `false`, comme le dépôt modèle, hors des cinq issues de B2.
- **D-111** (session, en exécution de (plan, 1) et (plan, 2)) : `Version` passe à 4.1.0 en B2 alors que R/ n'y change que par des commentaires, sous condition vérifiée en B6 et confirmée au gel.
- **D-112** (session) : Les commentaires du moteur entrent en trois commits `moteur:` au lieu d'un seul prévu au plan.
- **D-113** (mainteneur, sur avis d'`architect` et d'`actuary`) : m-23 (libellé `loi` de Bartels, chaîne enregistrée dans quatre références) est reporté de B2 à B4, avec la régénération de #659.
- **D-114** (session, `docwriter`, par la règle E11) : `\dateconsultation` n'est pas déplacée en B2 ni en B6, ces branches n'étant pas des jalons, alors que toutes les sources ont été relues en B2.
- **D-121** (`architect-approfondi`, sur CV-26) : L'écart de `v4.0.0` est chiffré à une ligne ; `.github/etiquettes/v4.0.0.txt` sur `main` fait foi, et le contenu de l'erratum est fixé.
- **D-129** (mainteneur (CV-24) ; `architect`, `coder` (séparation)) : La batterie unitaire complète sous Windows est une seconde condition que le script ne juge pas ; il imprime un rappel, son verdict restant inchangé.
- **D-130** (`architect-approfondi`, sur CV-4) : Une seule définition d'une version, dans `CONTEXT.md` : c'est la fusion de la revue qui clôt la version, et l'étiquette désigne ce commit ; 2.1.0 à 3.1.0 et `v4.0.0` sont des exceptions nommées.
- **D-131** (`architect-approfondi`) : Rang du numéro : majeur si un appel ou un objet valable est refusé, mineur si la version ajoute une capacité, correctif sinon ; règle tirée des précédents.
- **D-132** (`architect-approfondi`) : Le refus d'une entrée mal formée ou forgée n'est pas une rupture au sens de cette règle.
- **D-133** (`architect-approfondi`) : Quatre cas de rang et deux cas de moment du relèvement sont laissés sans choix par défaut, à soumettre au mainteneur.
- **D-156** (`actuary`, `architect-approfondi`) : Condition de la 4.1.0 : double référence, objet complet contre la tête d'avant #670, `parametre_final` et trace contre `v4.0.0`, l'objet entier différant déjà de `v4.0.0` depuis B4.
- **D-157** (`architect-approfondi`, avis d'`actuary`) : Le cas (c) de l'ADR 0023 (« champ qui change de sens ») est jugé non atteint, bien que le type du champ s'élargisse.
- **D-161** (session, dit au mainteneur avec la question de visa) : Le code visé entre sur la branche de travail avant la fin de la dernière relecture d'`audit`, la session s'engageant à revenir vers le mainteneur si elle touchait les résultats.
- **D-162** (session, `coder-approfondi`, `architect-approfondi`) : Le tableau reporté est régénéré après le visa (mention du visa, 63 cas négatifs au lieu de 60) ; l'équivalence avec le tableau visé tient à l'identité des lignes de résultat et du md5 du moteur.
- **D-165** (mainteneur) : #685 est créée et rattachée à B6, puis étendue à H1 et H2 ; cinq lignes de fermeture, dont quatre comptent au plafond.
- **D-170** (session, `architect`) : Le tableau de #670 est relancé sur le moteur de #671 ; le visa est tenu pour valable sans nouvelle demande, aucune ligne de résultat ne changeant.
- **D-171** (session, `architect-approfondi`) : La rédaction de l'ADR 0024 sur Fable et ses relances bornées comptent pour une seule consultation (1 sur 3).
- **D-173** (session) : Le PDF de fin de branche de B6 est produit alors qu'une source de veille (avis de conformité de l'ACPR) n'était pas consultable, signalée comme telle.
- **D-174** (session (proposition) ; sort laissé au mainteneur) : `claude/regeneration-670`, consommée, est gardée après la fusion, parce qu'elle seule porte le commit du tableau visé, contre la règle de suppression immédiate.
- **D-176** (mainteneur (instruction expresse)) : Le handoff est versé dans un fichier, `docs/handoff.md`, par une branche et une PR qui ne sont pas une branche de travail, faute de PR ouverte.
- **D-194** (session (m-64, règle du script)) : La table des durées est recalculée sur trois exécutions de `ci.yml` à la même tête, `4f06768`.

## `actuary` — 48

- **D-1** (mainteneur) : L'ordre de régénération des cinq références lognormales, puis le visa du tableau (cinq verdicts OK → INFO, p de famille E. et p globale), sont donnés.
- **D-4** (`actuary-approfondi`, écrit par `architect`) : Le classement par l'atteignabilité (ADR 0001) n'est pas rouvert : la ligne devient diagnostic parce qu'un seul test est désigné par base contre une même alternative, non à cause de sa puissance.
- **D-5** (`actuary-approfondi`) : La règle R1 ne lit plus le plancher Monte-Carlo de Bartels : `p_min_mc` vaut `NA` sur la ligne et reste dans `bootstrap$p_min_mc`.
- **D-8** (`actuary-approfondi`) : Le tableau de #379 redevient la source citée pour la puissance de E. et de la p globale ; les taux « avec Bartels » de #48 quittent le document.
- **D-9** (`docwriter`, accepté par `actuary`) : Le document dit que l'égalité des p-values de la composition courante avec celles de l'état mesuré par #297 n'a pas été contrôlée.
- **D-10** (`actuary-approfondi`) : Les mesures de puissance de Bartels restent au document, en rubrique 6, à l'état du moteur où la ligne était un test.
- **D-15** (`docwriter`, accepté par `actuary`) : Le document écrit « faible, ou non distinguée du niveau, dans la plupart des cellules mesurées », le texte du moteur restant plus court.
- **D-17** (`actuary-approfondi`) : Protocole : quatre plans conformes au modèle (volumes de J1 à δ = 1 ; volumes de J2 à δ = 0,664, 1 et 0), T = 8, 20 000 jeux par plan, graines 41000000 + rang, aucun B.
- **D-22** (`actuary-approfondi`) : « La p reste valide comme borne » est retiré : deux seuils et quatre plans ne prouvent pas une borne ; il est interdit de le récrire.
- **D-23** (mainteneur, sur reco. d'`actuary`) : **Q-2** : l'écart de niveau de Mann-Kendall sachant π̂ constant (0,017 à 0,020 pour une taille de 0,061 avec les volumes de J2) est documenté, moteur inchangé ; l'option (c) de CV-18, qui changerait la p retenue, n'est pas retenue.
- **D-24** (`actuary-approfondi`) : Le motif donné pour Q-2 est corrigé avant la question : non pas « le niveau n'est pas dépassé », mais « l'écart se compense en moyenne sur les ordres et reste voisin du seuil nominal ».
- **D-26** (`actuary-approfondi`) : Cette mesure est exploratoire et sans suite : elle couvre Mann-Kendall, suites et Durbin-Watson seuls, sur les 40 320 ordres, l'ordre défavorable étant choisi sur la moitié paire des jeux et lu sur la moitié impaire.
- **D-27** (`actuary-approfondi`) : Deux cas seulement imposaient d'informer le mainteneur ; aucun n'étant rencontré, trois faits lui sont signalés par la PR sans question : effet aussi sur J1, Mann-Kendall à 0,060 au seuil 0,05, Durbin-Watson à 0,135 au seuil 0,10 (plan IV).
- **D-28** (`actuary-approfondi` (argument), `docwriter` (rédaction)) : Le document affirme comme résultat exact que le taux de rejet sachant π̂ constant d'une statistique de rangs dans le temps, moyenné sur les T! ordres, égale sa taille, propriété non établie pour Durbin-Watson.
- **D-29** (`actuary-approfondi`, `docwriter`) : L'ancien tableau de calibration par régime (scénarios A et B, 10 000 jeux, sans script) est retiré du document et recopié au suivi ; Shapiro-Wilk à loi nulle simulée n'y est pas remesurée.
- **D-30** (`actuary-approfondi`) : Les tableaux du document ne disent plus « Distribution exacte à privilégier » mais « Loi exacte sous π_t constant ; niveau sachant π̂_t constant mesuré » (m-24).
- **D-31** (`docwriter`, accepté par `actuary`) : Le document ne dit plus que l'effet de sélection motive la règle R7, dont le motif écrit reste la non-échangeabilité.
- **D-35** (mainteneur ; rectifié par `coder`) : `tests/conservatisme_interieur_t8.R`, troisième script arrêté par Bartels, reçoit une phrase d'en-tête et n'est pas réparé ; il ne se rejoue qu'au commit `139031d`.
- **D-36** (`docwriter`) : Le document dit que ces scripts s'exécutent sans que cela prouve la reproduction des mesures publiées.
- **D-37** (`actuary-approfondi` (choix), `docwriter` (nature)) : Le rappel final de la synthèse illustre la faiblesse de la puissance par quatre chiffres : 26 %, 13 et 34 %, 45 %, 13 à 40 %, dont la nature (calcul ou simulation) est dite.
- **D-39** (`actuary-approfondi`) : À δ < 1, x̄ (qui contient des volumes postérieurs) est tenu pour une constante.
- **D-41** (`actuary-approfondi`) : Le niveau est déclaré **non établi** pour 18 des 54 lignes de la section C (dont six pouvant porter un verdict), 28 lignes n'étant pas touchées à δ = 1, 8 étant sans niveau.
- **D-42** (`actuary-approfondi`) : La réserve est étendue à **toutes** les lignes et à l'intervalle bootstrap de σ_USP quand δ < 1, ce que CV-1 ne disait pas.
- **D-43** (`actuary-approfondi`, dans le cadre de CV-1 (moteur inchangé avant la mesure)) : Les natures « exacte » et « exacte par permutation » restent inscrites par le moteur en réserve n° 1, le document les disant non fondées.
- **D-44** (`actuary-approfondi` (critère de #664)) : Aucun taux simulé hors moteur (0,12 et 0,21 de la revue précédente) n'est cité ; ni le sens ni l'ampleur de l'écart ne sont dits.
- **D-45** (`actuary-approfondi`, consigné par `architect`) : #676 devrait comprendre un plan à δ < 1 et une ligne témoin non touchée à δ = 1.
- **D-46** (`actuary-approfondi`) : En primes, un lien économique entre y_t et x_{t+1} est dit possible et non examiné.
- **D-47** (`regulatory` (F2), amendé par `actuary-approfondi`) : À π_t variable en réserve n° 1, les résidus et les ratios bruts ne sont plus dits tester la même hypothèse d'indépendance.
- **D-49** (`actuary-approfondi`) : La propriété est présentée comme une propriété exacte du calcul, démontrée par lecture du code, qui fait dépendre le niveau du trapèze dégénéré de celui de la géométrie plus courte.
- **D-50** (`actuary-approfondi`, sur constats d'`audit` et de `/code-review`) : Pour la famille α, la borne relative de 10⁻⁹ est retirée au profit d'un terme absolu de l'ordre de 10⁻¹² et d'une condition sur les p-values (réplications proches de l'observée, ou entre elles pour les p de famille et globale).
- **D-51** (`actuary-approfondi`) : Le 8 × 5 est excepté pour son niveau, non pour l'égalité, le 8 × 4 étant refusé en entrée et jamais mesuré.
- **D-53** (`actuary-approfondi`) : La graine des références reste exclue de la lecture de Grubbs pour effet de sélection, et le document ajoute que l'y joindre ne change pas la conclusion (cinq graines : 0,0999, intervalle à 99 % [0,0964 ; 0,1034]).
- **D-54** (`actuary-approfondi`, dans le cadre de CV-16) : Règle de lecture en quatre points : la bande se choisit par le régime de δ̂, jamais par la position de la courbe ; une sortie de la seule bande inconditionnelle n'est pas un écart ; si la bande conditionnelle manque, l'autre ne la remplace pas.
- **D-55** (`actuary-approfondi`) : Le point (i) dit « 10 % au plus » par construction du rang, au lieu de « environ un cas sur dix ».
- **D-56** (`actuary-approfondi`) : Le niveau est mesuré dans le monde du bootstrap seulement ; la mesure sous un vrai modèle, estimée à près d'une heure, n'est pas demandée.
- **D-58** (`actuary-approfondi`) : Plan : trois jeux (J2 et deux jeux simulés à δ = 0,5 sur les volumes de J2 et de J1), 20 bootstraps de B = 999, 8 000 courbes indépendantes visées, exécution unique.
- **D-60** (`actuary-approfondi`) : La cellule non tranchée (J2, dispersion-niveau, 8,62 % [7,77 ; 9,47]) est donnée en chiffres, sans relance ni appel au pilote ou à la relecture, et signalée au mainteneur sans question.
- **D-63** (`actuary-approfondi`) : La bibliographie s'ouvre par une **liste fermée des textes lus**, tout le reste étant déclaré non relu, au lieu d'une mention sur chacune des notices.
- **D-64** (`actuary-approfondi`) : Une propriété dite « classique, non relue » reste citée, à condition d'être déclarée non contrôlée sur le texte.
- **D-65** (`docwriter`, forme arrêtée par `actuary`) : Les textes réglementaires et les sources secondaires sont hors du champ de cette phrase de tête.
- **D-66** (`actuary-approfondi`) : Le document cesse de s'appuyer sur des sources non lues là où un argument propre suffit : loi F de RESET, choix de B, pondération de Ljung-Box, bootstrap de Mack.
- **D-67** (`actuary-approfondi`, `docwriter`) : L'inventaire des textes non relus passe de 110 à 117, six textes absents et Royston (1995) y étant ajoutés et quatre statuts relevés ; la classe A reste à 17.
- **D-68** (`actuary-approfondi`) : Les lignes de lecture conjointe restent des diagnostics au seul motif de l'ambiguïté du dossier ; la puissance mesurée en partie n'est plus un motif (m-16).
- **D-69** (`actuary-approfondi`) : Le document ne dit plus que deux ECHEC simultanés de Durbin-Watson et du test calendaire (réserve n° 2) signalent deux écarts distincts : leur indépendance n'est mesurée que sous le modèle ajusté (m-37).
- **D-70** (`actuary-approfondi`) : Les 100 tests de classe de puissance restent sans correction de multiplicité, ce qui est déclaré avec la puissance du test de McNemar (m-14).
- **D-108** (`docwriter`, `actuary-approfondi`, sur CV-5) : L'écart entre la formule de 2015 et la formule appliquée est présenté comme constat sur trois triangles, non comme résultat général (contre-exemples simulés).
- **D-195** (`actuary-approfondi` (siège, silence sur #676) ; rappels étendus à son visa) : La réserve sur la réserve n° 1 a un siège unique (`sec:t8`), rappelé là où une loi est dite exacte ; les fiches Breusch-Pagan, White, Goldfeld-Quandt et Brown-Forsythe n'en portent pas de rappel, et le document n'annonce pas la mesure à venir (#676).
- **D-196** (`actuary-approfondi`) : Le prix en puissance des p de famille se lit sur les puissances brutes, la comparaison des gains en excès sur le niveau étant retirée (m-13).

## `actuary`, `audit` — 21

- **D-2** (`actuary-approfondi`) : La ligne garde p exacte, p Monte-Carlo, erreur et `p_min`, et perd verdict, sens, p retenue et nature, sur le modèle de « Spearman ratio / temps ».
- **D-6** (`actuary-approfondi` ; dit au mainteneur dans la PR) : À T = 5, 6 et 7 avec δ̂ = 1, la ligne de p de la famille E. disparaît (un seul membre), et cet effet hors références est accepté.
- **D-7** (`actuary-approfondi`) : `tests/puissance_t8.R` revient à son contenu d'avant les compléments de #48, au lieu d'être figé par un arrêt nommé ; les mesures de #48 ne se rejouent plus qu'à `89177c7`.
- **D-18** (`actuary-approfondi`, reprises de `sec:calibration-mc`) : Classes de lecture : compatible, écart mineur (estimation entre la moitié et 1,5 fois la taille), non tranché, distorsion matérielle ; la référence est la taille exacte, non le seuil nominal.
- **D-19** (`actuary-approfondi`, sur question d'`audit`) : Suites fixées avant l'exécution : un écart libéral, matériel ou non tranché, sur une ligne à verdict arrête (code 2) ; un écart conservateur, ou libéral sur un diagnostic, se documente ; aucun changement de graine, de R, de seuil ou de bande ne lève un arrêt.
- **D-20** (`actuary-approfondi`) : Les contrôles de simulation restent à 99,9 % ; un échec isolé ouvre droit à une seule confirmation, à 80 000 jeux neufs.
- **D-21** (`actuary-approfondi`) : L'exécution officielle garde les graines de l'aperçu de 4 000 jeux, lu avant que le critère soit complet ; cela est déclaré, et non évité par d'autres graines.
- **D-33** (`actuary-approfondi` (forme), `coder`) : La liste fermée des statistiques non couvertes est une constante unique, `STATS_APRES_221 <- "Bartels"`, dans un fichier partagé, avec arrêt si la liste est périmée dans un sens ou dans l'autre.
- **D-52** (`actuary-approfondi`, `coder`) : Le test unitaire compare des bootstraps à tirages alignés, par substitution d'une fonction du moteur, à B = 99, avec cinq cas négatifs et deux tolérances sur Alpha (1e-11 et 1e-8).
- **D-57** (`actuary-approfondi`) : Marge « au niveau » fixée à [8 ; 12] % pour l'intervalle à 95 %, avec trois classes et sans correction de multiplicité.
- **D-59** (`actuary-approfondi`, sur question d'`audit`) : Protocole amendé avant tout tirage officiel : un jeu simulé doit avoir au moins 3 % de tirages intérieurs (120 sur 4 000), et 1 000 essais sont admis au lieu de 200.
- **D-62** (`actuary-approfondi`, `coder`) : Les fonctions pures de mesure des bandes sont partagées par deux scripts (`tests/outils_mesure_enveloppes.R`), l'ancien perdant ses copies.
- **D-122** (mainteneur, sur proposition d'`actuary`) : L1 : au-delà de 1e-6, seule une feuille `bootstrap$stats_boot[k]` est admise ; tout autre tirage arrête la batterie.
- **D-123** (mainteneur, sur proposition d'`actuary`) : L2 : une statistique discrète au-delà du seuil arrête la batterie.
- **D-124** (mainteneur, sur proposition d'`actuary`) : L3 : aucune borne d'ampleur sur la dérive d'une feuille admise ; le script imprime l'écart et le rapport à la distance.
- **D-125** (`actuary`) : Le critère est codé en quinze règles (R1 à R15), dont une marge relative de 1e-9 et l'égalité à la statistique observée traitée comme un arrêt.
- **D-126** (`actuary`) : L'écart et la mesure de chaque ligne sont recalculés sur le `.rds`, avec une tolérance propre ; le classement au-delà du seuil reste fait sur l'écart imprimé.
- **D-178** (`actuary-approfondi` (A.5)) : Les p de famille et globale sont figées par `identical()` aux valeurs d'avant #48 (316/1000, 131/1000 ; 423/1000, 650/1000), sans tolérance de 1/1000.
- **D-190** (inconnu (`coder` probable)) : `calibration_mc_t8.R` garde Bartels : sa p Monte-Carlo reste mesurée, sa ligne étant « sans objet » dans la mesure sur p retenue.
- **D-191** (`actuary-approfondi` (contrôle 0) ; `coder`) : Ce script charge par `parse()` les définitions du script officiel et exige son md5 et celui du fichier par jeu, tels que cités au relevé daté.
- **D-193** (`actuary-approfondi`) : L'erreur Monte-Carlo compose l'aléa des graines et celui des courbes, avec un Student à G − 1 degrés de liberté.

## `architect`, `audit` — 21

- **D-115** (`coder`, `architect-approfondi`, sur CV-25) : Toute la pose passe dans `poser_etiquettes.sh`, en neuf étapes ordonnées ; le premier échec arrête tout, et l'étiquette locale non poussée est retirée.
- **D-116** (`coder`, `architect-approfondi`) : Cinq garde-fous nouveaux : message non vide, `Version` à la cible égale au nom, objet relu octet à octet avant le push, absence de fichier en échec, erreur de lecture d'`origin` jamais prise pour une absence.
- **D-117** (`coder`) : Une étiquette déjà sur `origin` est laissée telle quelle sans qu'aucun autre contrôle ne lui soit appliqué.
- **D-118** (`coder`) : L'auteur déclaré de l'étiquette est posé par l'environnement du script, non par la configuration du job.
- **D-119** (`architect-approfondi`, `audit`) : La voie de repli manuelle est un bloc à coller sous Git Bash, avec les mêmes contrôles ; le script ne sert pas dans ce cas.
- **D-120** (`coder`, sur `audit` (m1)) : `etiquettes.yml` est comparé ligne à ligne à une liste figée : toute modification hors du SHA du checkout demande de mettre à jour le test.
- **D-127** (`coder`, `audit`) : `test_reproductibilite.R` finit par « FIN : n echec(s) », exigée par le juge ; les relevés de JS3 et 3.1.1 en sont exemptés par une liste fermée de SHA, avec une limite dite.
- **D-128** (`actuary`, `architect`) : Un relevé se juge avec les références de son SHA (`--references`), les catalogues restant ceux de l'arbre courant ; l'extrait figé de JS3 n'est pas à reconstruire après B4.
- **D-134** (`coder`, `audit` (m2), sur CV-20) : Les copies `fk_*` sont comparées en CI, code et commentaires ; le contrôle refuse une cinquième copie par `<-`, `=`, `<<-` ou `assign()`, les autres voies étant déclarées non relevées.
- **D-147** (`architect-approfondi`, conséquence de Q1) : Exception bornée à « un seul type par entrée » (ADR 0019) : le champ et l'argument sont logiques ou caractère, sans conversion ; ils se lisent par `identical()`, jamais par `isTRUE()`.
- **D-148** (`actuary`, `architect-approfondi`) : `engine_valider_declarations()` rend treize éléments, dont `sigma_acte` et `avertissements`, premier élément non bloquant ; une seule fonction interne classe les états.
- **D-149** (`architect-approfondi`) : `sigma_acte` n'est pas stocké dans l'objet : la trace le recalcule, aucun champ n'est ajouté, et les sept références restent conformes sans patch.
- **D-158** (`architect-approfondi`, accord d'`actuary`) : **S-5** : la CI ne teste la compatibilité 4.0.0 que sur un objet de même forme ; seul le script du tableau, hors CI et obligatoire, la prouve.
- **D-163** (`coder-approfondi`, session) : Le commit `moteur:` de #670 porte une version intermédiaire d'un test d'interface, contre la lettre de la skill, pour garder la CI verte.
- **D-164** (`audit` (C1, C1 bis, par Q-79-5), `coder-approfondi`) : Tout contrôle d'un script de tableau est un motif nommé d'une fonction de jugement, avec un cas négatif chacun, la comparaison elle-même étant mise à l'épreuve.
- **D-167** (mainteneur (CV-28) ; formulation `architect`, `coder`) : #671 : règle « trace réglementaire, rapport figé compris : refus ; aide graphique et champs seulement affichés : tolérance » ; un objet est antérieur au regard d'un champ, non d'un numéro.
- **D-168** (`coder`, relu par `audit`) : Un siège unique (`.engine_champ_trace()`) sépare « absent » (objet antérieur) et « invalide » (objet altéré) ; seuls les champs ajoutés après coup sont couverts, `metadata$T` et le barème gardant leur ancien message.
- **D-183** (`coder`, `coder-approfondi` (#669 : SHA fixés, critère de l'issue)) : Les deux scripts de tableau extraient les anciens moteurs par `git show`, à SHA et md5 figés, et refusent un clone trop superficiel.
- **D-188** (`actuary` (principe) ; `coder`) : Le jugement est testé sur le relevé de JS3 et un extrait figé de ses références (`.rds`, valeurs inutiles à `NA`), à ne pas reconstruire.
- **D-189** (`coder`, en exécution de CV-25) : La pose est testée réellement sur un dépôt temporaire, l'altération étant injectée par un `git` enveloppé, sans porte dérobée dans le script.
- **D-192** (`actuary-approfondi` ; `coder`) : Les trois scripts nouveaux n'ont pas `--remplacer` : un relevé existant n'est jamais écrasé ; ils sortent en code 2 (deux d'entre eux) quand le critère demande un arrêt.

## `regulatory`, `actuary` — 13

- **D-101** (`regulatory`) : L'identité des passages employés entre les deux consolidations est attestée par comparaison du texte et des octets d'images ; formules des sections B, C et D relues au rendu ; E, F1, F2 et annexe XVIII par les seuls octets.
- **D-102** (`regulatory`, `architect-approfondi`) : Pour les articles 117 et 148 modifiés, c'est le texte de 2026/269 publié au JOUE qui se cite, la consolidation ayant deux écarts de présentation.
- **D-103** (`regulatory`) : Le « v » parasite de D(5)(d)(ii) (version de 2027) est traité comme coquille de conversion, sans portée ; c'est une hypothèse dite.
- **D-139** (mainteneur ; précision d'`actuary`, dite au mainteneur avec le visa) : **Q4** : données après effets du système, exigence de l'outil et non du règlement ; « volumes de même définition que le SCR » est précisé en « flux du système traités comme dans la mesure de volume ».
- **D-141** (`regulatory`, `architect-approfondi`, sur CV-10) : Le rattachement des paramètres propres de l'art. 149(5) à l'annexe XVII est présenté comme « lecture retenue par l'outil » ; la lecture adverse est écartée par décision, non démentie par le texte ; liste de formulations proscrites opposable à tous les textes.
- **D-142** (`regulatory`, `architect-approfondi`) : Le motif du refus de l'ADR 0022 (« aucune méthode attribuée ») est qualifié d'interprétation présentée comme texte, et remplacé partout.
- **D-143** (mainteneur (CV-10) ; qualification de `regulatory`) : Activité soumise en partie : refus maintenu, σ saisi compris, comme « choix de périmètre de l'outil » et non « hors du domaine » ; σ′ n'est pas calculé.
- **D-144** (`regulatory`, `actuary` ; ADR `architect-approfondi`) : Le barème reste court (G(2)), le facteur NP vaut 1, `cdd_qualifiante` reste exigée en réserve au 30.1.2027, et aucune borne de l'art. 149(2) n'est appliquée à σ_USP.
- **D-145** (`regulatory`, `architect-approfondi`) : Sous 2026/269, l'écart-type à prendre dans Adjust(NP,s) pour une activité soumise (5,7 % ou 5 %) est laissé ouvert, tant que `cdd_qualifiante = TRUE` est refusé.
- **D-151** (`actuary`, `regulatory`, `architect-approfondi`) : La trace gagne deux lignes conditionnelles (écart-type de l'acte ; effet sur σ_USP au facteur c **retenu**), et la ligne de l'annexe n'affiche jamais 0,027.
- **D-152** (`actuary`, `regulatory`) : L'emploi de l'écart-type de l'acte n'est pas une dérogation ; un σ saisi se juge conforme contre la valeur de l'acte.
- **D-153** (`actuary-approfondi` ; visa du mainteneur en connaissance) : Le chemin non prudent par déclaration invérifiable est accepté avec protections ; `actuary` révise son avis du 29/11, et tout « test de cohérence » sur σ estimé est écarté.
- **D-172** (`docwriter`, `actuary-approfondi` (A-1), contrôle de `regulatory`) : `.tex` : si l'historique mêle deux régimes, les années antérieures sont à écarter, avec justification ; si moins de cinq années en relèvent, l'exigence ne peut pas être tenue.

## `regulatory` — 12

- **D-100** (mainteneur (principe) ; session, `architect-approfondi` (alignement sur la table)) : Référence de lecture par date de référence du calcul, avec la même coupure que `TEXTES_APPLICABLES` (14.11.2024 jusqu'au 29.1.2027, 30.1.2027 ensuite).
- **D-104** (`architect-approfondi`, sur CV-2) : E7 est clos : l'acte qui a remplacé la formule de D(5) est le règlement délégué (UE) 2016/467 ; l'hypothèse d'un rectificatif sans marqueur est écartée.
- **D-105** (`architect-approfondi`) : Règle de citation : la formule appliquée se cite JO L 85 du 1.4.2016, p. 18 ; L 12/277-278 vaut pour les points (a) à (d) et pour la formule de 2015.
- **D-106** (`architect-approfondi`, `docwriter`, `actuary` (R-1)) : La limite (i) du trapèze est réécrite : ce qui reste conventionnel est la valeur de trois termes que D(5) laisse indéfinis quand I > J, fixée par la lecture (B), non prescrite.
- **D-107** (`actuary-approfondi` (R-2), sur CV-8) : La description de la couverture déclarée est présentée comme une demande de l'outil, que le texte n'exige pas, et que l'outil ne recueille ni ne contrôle.
- **D-109** (session, sur CV-11) : Règle de veille : trois échéances (PDF de fin de branche, avant toute étiquette, 30.1.2027), liste fermée de sources, consignation en commentaire de PR, puis lecture de `regulatory` et issue proposée si fait nouveau.
- **D-110** (session) : Quand Légifrance n'est pas accessible, les incréments de la base LEGI de la DILA en tiennent lieu dans la veille.
- **D-135** (mainteneur) : Visa du refus en XIV-1 (16 cas sur 16, σ_USP rendu puis refus), qui **régularise** un changement en service depuis le 30/11/2026.
- **D-137** (mainteneur, sur avis d'`actuary`) : **Q2** : un seul état pour tout le segment ; d'anciennes provisions non soumises font une activité « en partie », refusée aussi en primes.
- **D-138** (mainteneur ; précision d'`actuary`) : **Q3** : l'état s'apprécie à la date de référence, avec rappel que les années (« retenues dans le calcul ») relèvent du même régime.
- **D-140** (mainteneur, sur avis d'`actuary`) : **Q5** : réassurance proportionnelle acceptée, mots de l'acte repris sans dire quand elle est « soumise ».
- **D-160** (mainteneur) : **Visa des σ_USP de #670** (refus puis 0,1018528021 en primes, 0,1062228021 en réserve n° 1, 0,0271778536 en réserve n° 2, à T = 8).

## `audit` — 7

- **D-34** (`audit` (constat majeur M1), `coder`) : Le contrôle de la liste s'exécute avant tout calcul, sur tous les chemins, contre le relevé brut J1 de #221.
- **D-99** (session, sur `audit` (A-4, F-3)) : La CI refuse toute fiche sans `autoCompactWindow` ; elle contrôle la présence du champ, non sa valeur.
- **D-169** (`coder` ; mineur M-1 d'`audit`) : `n_fournies` est lu par son nom exact, sans correspondance partielle : un refus change dans un cas construit seulement.
- **D-177** (`actuary-approfondi` ; `coder-approfondi`) : Une statistique de Bartels non définie laisse la ligne « non applicable » (le type « test » est rendu à `add()`) ; le motif d'ex æquo est joint en fin de `detail` par l'appelant.
- **D-184** (`coder`) : Ces tableaux sont mesurés à B = 99, σ_USP ne dépendant pas de B.
- **D-185** (`coder`) : Les 40 cas hors XIV-1 portent sur cinq lieux choisis par le script, ceux de la revue d'A5 n'étant pas nommés.
- **D-187** (`coder-approfondi`, après `audit`) : Une analyse de l'arbre syntaxique interdit de lire la déclaration dans un contexte logique ; un alias passé par une autre fonction ou par `assign()` n'est pas suivi.

## `app-review` — 5

- **D-155** (`actuary`, `architect-approfondi`) : L'application propose trois choix sans présélection et n'envoie plus jamais `TRUE`.
- **D-159** (mainteneur, option b d'`app-review`) : **S-6** : le résumé du bandeau replié nomme la déclaration, dans `app.R` seul ; `actuary` jugeait l'existant suffisant, l'affichage déplié n'est pas retenu.
- **D-175** (mainteneur) : #686 (aide de saisie de la réserve n° 1, y_t) est créée hors de B6 et non rattachée au plan.
- **D-179** (`coder-approfondi`, sur relecture) : Le motif « nature des données non déclarée » mentionne la péréquation pour tous les segments.
- **D-182** (`coder-approfondi`, sur relecture) : Le bandeau du σ saisi ne nomme plus l'annexe, dans l'application et le rapport figé, pour tous les segments.

## `actuary`, `app-review` — 4

- **D-12** (`actuary-approfondi` ; signalé au mainteneur) : La formule de CV-14 est complétée : « puissance le plus souvent faible **ou non mesurée** », parce que D. et M2 ne sont mesurées contre aucun des écarts qu'elles visent.
- **D-13** (`actuary-approfondi`) : « études préalables sur 8 années » remplace « simulations sur 8 années », et « sans désigner d'hypothèse en défaut » remplace « l'hypothèse », sur deux remarques d'`app-review`.
- **D-14** (`actuary-approfondi`) : « Le plus souvent faible » résume 44 cellules sur 50 faibles ou non distinguées du niveau, au seuil 0,10, constat repris tel quel pour `reserve2` et le trapèze, ce dernier sans mesure propre.
- **D-61** (`actuary-approfondi` (constat, dans le cadre de CV-16)) : L'affichage n'est pas touché : les deux bandes gardent à l'écran le même libellé, sans dire laquelle se lit.

## `actuary`, `regulatory` — 3

- **D-38** (`actuary-approfondi` ; contrôle de `regulatory`) : L'hypothèse de l'outil en section C devient la **factorisation séquentielle** (sachant x_t et le passé, la loi de Y_t ne dépend que de x_t), et non plus l'indépendance conditionnelle à la série des volumes.
- **D-40** (`actuary-approfondi`, `regulatory`) : L'indépendance n'est plus présentée comme une lecture de l'annexe XVII, dans aucune des deux méthodes : c'est une hypothèse de l'outil.
- **D-48** (`regulatory`) : Le libellé de famille « E. H4 - independance… (annexe XVII C(2)(e)(iv)) » du moteur n'est pas changé, parce qu'il est enregistré dans les références.

## `architect`, `app-review` — 3

- **D-94** (session, sur CV-37) : La mesure au navigateur est un point d'arrêt, non une condition levable : sans elle, le rapport d'`app-review` reste « partiel ».
- **D-154** (`architect-approfondi`) : **S-4** : tout texte de fond est une constante du moteur que l'application affiche sans la recopier ; seuls les intitulés des boutons sont du texte d'interface.
- **D-181** (`coder-approfondi`) : Pour cela, l'application redemande l'avertissement au moteur, sans date de référence, et le compare tel quel, au lieu de lire son texte ou de connaître le segment.

## `regulatory`, `architect` — 2

- **D-136** (mainteneur, sur avis d'`actuary`) : **Q1** : `activite_perequation` admet `"entierement"` et `"en_partie"` ; `FALSE` inchangé, `TRUE` refusé en XIV-1 avec demande de préciser ; second argument, argument nouveau et champ gardé logique sont écartés.
- **D-146** (`actuary`, `architect-approfondi`) : `SYSTEMES_PEREQUATION` reçoit deux colonnes numériques sourcées (0,027 ; 0,05), ce qui renverse « aucune colonne numérique » de l'ADR 0022.

## `regulatory`, `audit` — 2

- **D-180** (inconnu (B2 : `coder` et `regulatory` y sont intervenus)) : Quelle que soit la date de référence, les valeurs et numéros de ligne cités par le moteur renvoient à la consolidation du 14.11.2024.
- **D-186** (`regulatory` (liste) ; `coder-approfondi` (test)) : Une liste de onze formulations proscrites est cherchée dans `R/` et `app.R` par la batterie unitaire.

## `actuary`, `architect` — 1

- **D-150** (`architect-approfondi` ; texte validé par `actuary`) : **S-1** : l'avertissement est un texte fixe, sans effet chiffré, contre la spécification d'origine ; il n'est porté que par un résultat `ok = TRUE`.

## `regulatory`, `actuary`, `app-review` — 1

- **D-166** (`actuary-approfondi`) : Sous-titre de H4 : « indépendance conditionnelle… (lecture de l'outil, non du texte) » ; H1 et H2 : « (lecture de l'outil) » seulement, la proportionnalité et la relation quadratique étant dans le règlement.
