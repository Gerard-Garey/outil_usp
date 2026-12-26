*Rédigé par l'agent `coder-approfondi` (IA), seconde revue de version 4.0.0, étape 2, le 26/12/2026.*

# Inventaire des décisions inscrites dans le code et les tests (`c24c922..568f802`)

Mission de recensement, sans jugement. Aucune écriture dans le dépôt. Les numéros de ligne sont ceux de `568f802` ; depuis, seul `docs/revue-de-version.md` a changé (*vérifié*, `git diff --stat 568f802 HEAD`). `R/engine.R` : md5 `028bd6e01248871ea0463f594504b4e1`.

## 1. Ce qui a été lu

**En entier**
- Diff de `R/engine.R`, `R/display_helpers.R`, `app.R`, `DESCRIPTION`.
- Diff de `tests/`, batteries unitaires comprises (41 fichiers texte).
- Les sept `tests/reference/*.rds`, comparées feuille par feuille entre `c24c922` et la tête (résultat au § 3, point 1).
- Messages des commits `moteur:` (7), `app:` (2), `tests:` (13) et `repo:` ; un commit `docs:` (`9e9f526`) touche aussi un commentaire de test.
- ADR 0024, « Écarts et trous », « Condition de la version 4.1.0 » et « État ».
- ADR 0006, annotation du 24/12/2026 (points 1 à 5).
- Exports des PR #681, #682, #683 et #684 ; comptes rendus de `coder` (B4 et B6) ; index des dossiers `docs/revues/` de B3 à B6 ; `actuary-1-critere-windows.md` (B3).

**En partie** (pour l'auteur ou la date d'une décision)
- État final de la revue précédente : rubrique 2 (décisions d'`audit` et d'`app-review`), rubrique 3 (tableau des 38 décisions), début de la rubrique 4, rubrique 5.
- ADR 0024 : « Décision » jusqu'au point 9 ; critères d'acceptation et corrections non lus.
- `actuary-1-specification.md` (B4, parties A et D surtout), spécification et amendement de B5, `audit-670-leger.md` ; feuille de route, § 4, lignes E-23/12 à E-25/12 hors CV-n ; issues #656, #661, #662, #667, #669, #671, #672, #685 ; PR #680 (début) ; `docs/handoff.md`.

**Non lu**
- `tests/unitaires/js3_references_extrait.rds` : fichier non ouvert ; sa construction est lue dans le test.
- `.github/scripts/poser_etiquettes.sh` et `etiquettes.yml` : lot de `regulatory` ; seul le test qui les fige est lu.
- Aucune batterie ni aucun script de mesure n'a été exécuté.

**Écartées, car prises en séance de la revue précédente ou dans le plan** : principe de CV-7, CV-10, CV-12, CV-14, CV-16 à CV-20, CV-24, CV-25 et CV-28, numéro 4.1.0 et moment de son relèvement. Seule la forme retenue pour les exécuter est recensée.

## 2. Décisions

### Moteur : test de Bartels et lecture conjointe (B4)

| N° | Décision | Auteur | Date, SHA ou PR | Consignée | Domaine | Ce qu'elle engage |
|---|---|---|---|---|---|---|
| C-1 | La ligne de Bartels est un diagnostic par décision dans tous les régimes ; elle garde p exacte, p Monte-Carlo et p_min, sans verdict ni p retenue, et renvoie à Durbin-Watson, qui « fait foi ». | `actuary-approfondi` (spécification A.1, A.2), en exécution de CV-17 | 24/12, `c1b0470`, #682 | `R/engine.R:7951-8002` ; spécification B4, A.1 | fond (`actuary`) ; code | verdict OK → INFO sur cinq cas ; visa du mainteneur le 24/12 |
| C-2 | L'entrée `Bartels` reste au catalogue Monte-Carlo (32 entrées) bien que ses extrémités ne soient plus lues par la règle R1 ; le retrait est écarté. | `actuary-approfondi` | 24/12, `c1b0470` | `R/engine.R:4955-4962` ; spécification B4, A.4 | fond (`actuary`) ; code | forme de l'objet `bootstrap`, colonnes des références |
| C-3 | La sortie de la famille E. et de la p globale tient au seul champ `type` : `engine_p_famille()` n'admet que les lignes de type « test ». Aucun code propre à Bartels. | `actuary-approfondi` | 24/12, `c1b0470` | spécification B4, A.3 ; `tests/unitaires/test_bartels.R:357` | architecture ; pèse sur un résultat | p de famille E. et p globale ; à T = 5 à 7 et δ̂ = 1, la ligne E. disparaît |
| C-4 | Une statistique de Bartels non définie laisse la ligne « non applicable » (le type « test » est rendu à `add()`) ; le motif d'ex æquo est joint en fin de `detail` par l'appelant. | `actuary-approfondi` ; `coder-approfondi` | 24/12, `c1b0470` | `R/engine.R:7976`, `7982` ; `test_bartels.R` | code | priorité des motifs d'une ligne |
| C-5 | Le libellé dit la loi « sur les T! ordres », « calculée » et non « énumérée » ; changé avec la régénération de #659, non en B2 (m-23). | mainteneur (report en B4) ; `actuary-approfondi` (texte) | 24/12, `c1b0470` | § 4, E-24/12 (B3, séance) ; `R/engine.R:5384`, `7990` | code | champ `loi`, enregistré dans quatre références |
| C-6 | Les p de famille et globale sont figées par `identical()` aux valeurs d'avant #48 (316/1000, 131/1000 ; 423/1000, 650/1000), sans tolérance de 1/1000. | `actuary-approfondi` (A.5) | 24/12, `c1b0470` | `test_bartels.R:350` ; `test_p_famille.R` (`ORACLES297`) | fond (`actuary`) ; code | un écart d'un comptage est une régression |
| C-7 | Les textes sous les p de famille et globale disent « puissance le plus souvent faible ou non mesurée, études préalables sur 8 années » ; « ou non mesurée » complète la formule de CV-14. | `actuary-approfondi` | 25/12, `c5f3d1d` | `R/engine.R:5975`, `5990` ; `actuary-3-textes-660.md` ; PR #682 | fond (`actuary`) ; interface | portée annoncée d'une p élevée |
| C-8 | Ces textes sont imprimés pour tout T et pour la réserve n° 2, sans qualificatif du T du jeu traité. | `actuary` (#506), reconduit | 25/12, `c5f3d1d` | `R/engine.R:5966-5974` | fond (`actuary`) ; interface | texte unique des trois méthodes |
| C-9 | Références : cinq régénérées par la CI pour #659 (code et `.rds` en un commit), puis sept patchées sans valeur numérique pour #660. | mainteneur (ordre et visa) ; `coder-approfondi`, `coder` | 24 et 25/12, `c1b0470`, `c5f3d1d` | messages de commit ; `docs/tableaux/20261224-issue659-*.md` | organisation ; pèse sur un résultat | état des références de la 4.1.0 |

### Moteur : péréquation, segment XIV-1 (B6)

| N° | Décision | Auteur | Date, SHA ou PR | Consignée | Domaine | Ce qu'elle engage |
|---|---|---|---|---|---|---|
| C-10 | `activite_perequation` prend deux chaînes de plus, `"entierement"` et `"en_partie"` ; `TRUE` est refusé en XIV-1 avec demande de préciser. Un second argument, ou un argument nouveau, est écarté. | mainteneur (Q1) | 25/12, `4a5ffa7`, #684 | ADR 0024, points 1 et 2 ; § 4, E-25/12 (B6, séance) | fond (`regulatory`) ; architecture | contrat d'appel ; exception à « un seul type par entrée » (ADR 0019) |
| C-11 | Un seul état vaut pour tout le segment, provisions anciennes comprises, à la date de référence ; l'historique hors régime est rappelé, non refusé. | mainteneur (Q2, Q3) | 25/12, `4a5ffa7` | ADR 0024, point 1 ; `R/engine.R:824-838` | fond (`regulatory`, `actuary`) | qui obtient un σ_USP, qui est refusé |
| C-12 | Les données sont exigées après effets du système, flux traités comme dans la mesure de volume : exigence de l'outil, affichée et non contrôlée par le moteur. | mainteneur (Q4), précisé par `actuary` | 25/12, `4a5ffa7` | ADR 0024, point 1 ; `R/engine.R:839` | fond (`actuary`, `regulatory`) | validité des données d'entrée |
| C-13 | La réassurance proportionnelle est couverte par les mots de l'acte, sans dire quand elle est soumise. | mainteneur (Q5) | 25/12, `4a5ffa7` | ADR 0024, point 1 ; `R/engine.R:819-823` | fond (`regulatory`) | portée de la déclaration |
| C-14 | Les écarts-types de l'acte (2,7 % et 5 %) entrent comme colonnes numériques de `SYSTEMES_PEREQUATION`, nommées `sigma_primes` et `sigma_reserve`, sans « brut », l'acte ne le disant pas. | `architect-approfondi` (Fable) | 25/12, `4a5ffa7` | ADR 0024, point 3 ; `R/engine.R:264-271` | fond (`regulatory`) ; architecture | table réglementaire ; renverse l'ADR 0022, point 2 |
| C-15 | L'écart-type de l'acte remplace celui de l'annexe dans le mélange ; barème court, facteur NP et refus de la CDD qualifiante sont inchangés, et aucune borne de l'art. 149, § 2, n'est appliquée. | mainteneur (CV-10, visa) ; `actuary-approfondi`, `architect-approfondi` (détail) | 25/12, `4a5ffa7` | ADR 0024, point 5 ; `R/engine.R:1279-1289`, `1310-1344` | fond (`regulatory`, `actuary`) | σ_USP rendu en XIV-1 |
| C-16 | Une activité soumise en partie reste refusée, dite « choix de périmètre de l'outil » et non plus « hors du domaine », σ saisi compris. | mainteneur (CV-10) ; `regulatory` (termes) | 25/12, `4a5ffa7` | ADR 0024, point 8 ; `R/engine.R:1208` | fond (`regulatory`) | motif du refus |
| C-17 | Une seule fonction, `.engine_etat_perequation()`, connaît les valeurs admises, par `identical()` seul et sans conversion ; `NULL` et `NA` se lisent différemment selon qu'il s'agit d'un argument ou d'un champ relu. | `architect-approfondi` ; `coder-approfondi` | 25/12, `4a5ffa7` | ADR 0024, point 4 ; `R/engine.R:859-878` | architecture | 21 formes refusées (`test_perequation.R:171`) |
| C-18 | `engine_valider_declarations()` et `usp_parametre_standard()` rendent leurs éléments nouveaux (`sigma_acte`, `avertissements`) en fin de liste ; les anciens gardent leur rang. | `architect-approfondi` | 25/12, `4a5ffa7` | ADR 0024, points 4 et 5 | architecture | contrat entre fonctions (treize éléments) |
| C-19 | `metadata$activite_perequation` devient logique ou chaîne, se compare par `identical()`, et aucun champ n'est ajouté ; `sigma_acte` est recalculé par la trace, non stocké. | `architect-approfondi` | 25/12, `4a5ffa7` | ADR 0024, point 7 ; `R/engine.R` (en-tête de `run_engine()`) | architecture | format de l'objet `usp_engine` ; références sans patch |
| C-20 | L'avertissement est un texte fixe, sans nombre dépendant des données ; l'effet chiffré n'est que dans la table du paramètre standard. | `architect-approfondi` (S-1), texte d'`actuary` | 25/12, `4a5ffa7` | ADR 0024, point 6 et S-1 ; `R/engine.R:849` | fond (`actuary`) ; code | texte figé mot pour mot par un test |
| C-21 | L'avertissement n'est joint qu'à l'assemblage du résultat abouti : aucun objet `ok = FALSE` ne le porte. | `architect-approfondi` ; `coder-approfondi` | 25/12, `4a5ffa7` | ADR 0024, point 6 ; `R/engine.R:18479`, `18631`, `19529` | code | contenu de `validation` |
| C-22 | Aucun contrôle de cohérence entre σ estimé et la valeur de l'acte ; la déclaration est dite invérifiable. | `actuary-approfondi` | 25/12 | ADR 0024, point 6, dernier tiret | fond (`actuary`) | chemin non prudent, signalé et non bloqué |
| C-23 | La ligne « Effet de la déclaration » vaut (1 − c retenu) × (acte − annexe), barème saisi compris ; sans objet si σ est saisi ; `+ 0` évite l'affichage « -0,0000 ». | `architect-approfondi`, `actuary` | 25/12, `4a5ffa7` | ADR 0024, point 7 ; `R/engine.R:19903-19909` | code ; interface | table du paramètre standard |
| C-24 | Employer la valeur de l'acte n'est pas une dérogation ; un σ saisi se juge conforme contre la valeur de l'acte. | `architect-approfondi` | 25/12, `4a5ffa7` | ADR 0024, point 7 | fond (`regulatory`) | `engine_derogations()` |
| C-25 | Les textes de fond de la déclaration sont quatre constantes du moteur, séparées des valeurs de programmation et affichées telles quelles par l'application. | `architect-approfondi` (S-4) | 25/12, `4a5ffa7` | ADR 0024, point 8 ; `R/engine.R:812-857` | architecture | partage des textes moteur / application |
| C-26 | Le motif « nature des données non déclarée » mentionne la péréquation pour tous les segments. | `coder-approfondi`, sur relecture | 25/12, `4a5ffa7` | `R/engine.R:784-786` ; `coder-2-670-reprise.md`, § 7 | code ; interface | message lu aussi hors de XIV-1 |

### Moteur : objet antérieur et références de lecture (B2, B6)

| N° | Décision | Auteur | Date, SHA ou PR | Consignée | Domaine | Ce qu'elle engage |
|---|---|---|---|---|---|---|
| C-27 | Les traces distinguent deux causes, écrites en un seul lieu : champ absent (objet antérieur, relancer le calcul) et champ présent non recevable, `NULL` compris (objet altéré). | `coder`, en exécution de CV-28 | 26/12, `64304f0` | `R/engine.R:19655-19678` ; `CONTEXT.md`, « Objet antérieur » | architecture | huit champs relus par les traces |
| C-28 | `n_fournies` est lu par son nom exact, sans correspondance partielle ; `metadata$T` garde l'ancien message « absent ou invalide ». | `coder` | 26/12, `64304f0` | message de commit ; `R/engine.R:19770-19776` ; `coder-4-685-671.md` | code | portée exacte de la règle C-27 |
| C-29 | Quelle que soit la date de référence, les valeurs et numéros de ligne cités par le moteur renvoient à la consolidation du 14.11.2024. | inconnu (B2 : `coder` et `regulatory` y sont intervenus) | 24/12, `7036ff9` | `R/engine.R:47-58`, `13670-13682` | fond (`regulatory`) | lecture des sources à partir du 30.1.2027 |

### Application et affichage (B6)

| N° | Décision | Auteur | Date, SHA ou PR | Consignée | Domaine | Ce qu'elle engage |
|---|---|---|---|---|---|---|
| C-30 | L'application propose trois choix sans présélection et ne transmet plus jamais `TRUE`. | `architect-approfondi` | 25/12, `b54e505` | ADR 0024, point 9 ; `app.R:977`, `1270-1276` | interface | saisie en XIV-1 |
| C-31 | Le résumé du bandeau replié nomme la déclaration de péréquation ; le bandeau reste replié. | mainteneur (S-6, option b) | 25/12, `b54e505` | § 4, E-25/12 (B6, S-6) | interface | visibilité de l'avertissement |
| C-32 | Pour cela, l'application redemande l'avertissement au moteur, sans date de référence, et le compare tel quel, au lieu de lire son texte ou de connaître le segment. | `coder-approfondi` | 25/12, `b54e505` | `app.R:1993-2009` ; `coder-3-670-derniere-passe.md` | architecture ; interface | dépendance à `engine_valider_declarations()` |
| C-33 | Le bandeau du σ saisi ne nomme plus l'annexe, dans l'application et le rapport figé, pour tous les segments. | `coder-approfondi`, sur relecture | 25/12, `b54e505` | `app.R:2381` ; `R/display_helpers.R:3832` | interface | texte de dérogation |
| C-34 | Les sous-titres de H1, H2 et H4 se disent « lecture de l'outil » ; H4 devient « indépendance conditionnelle aux volumes (en section C, factorisation séquentielle) ». | mainteneur (création et extension de #685) ; `actuary` (texte) | 26/12, `82c19d8` | § 4, E-25/12 (B6, #685) et (extension) ; `R/display_helpers.R:148-161` | fond (`actuary`, `regulatory`) ; interface | énoncé affiché des hypothèses |

### Tests : péréquation, trace, compatibilité (B6)

| N° | Décision | Auteur | Date, SHA ou PR | Consignée | Domaine | Ce qu'elle engage |
|---|---|---|---|---|---|---|
| C-35 | La compatibilité avec la 4.0.0 n'est prouvée que hors CI, par le script du tableau de visa ; la CI ne teste que des objets « de même forme ». | `architect-approfondi` (S-5), accord d'`actuary` | 25/12, `4a5ffa7` | ADR 0024, S-5 ; `test_perequation.R:821` ; `test_trace_metadata.R:13` | architecture | preuve de la condition de la 4.1.0 |
| C-36 | « Identique » se lit contre deux références : objet complet contre la tête d'avant #670 ; `parametre_final` et trace contre `v4.0.0`. | `architect-approfondi` | 25/12 | ADR 0024, « Condition de la version 4.1.0 » ; `tests/tableau_perequation_entiere.R:247` | architecture ; pèse sur un résultat | sens de « condition tenue » (136 cas) |
| C-37 | Les deux scripts de tableau extraient les anciens moteurs par `git show`, à SHA et md5 figés, et refusent un clone trop superficiel. | `coder`, `coder-approfondi` (#669 : SHA fixés, critère de l'issue) | 25/12, `e6381bc`, `4a5ffa7` | `tableau_refus_xiv1.R:81-86` ; `tableau_perequation_entiere.R:69-72` | architecture | rejouabilité des tableaux visés |
| C-38 | Ces tableaux sont mesurés à B = 99, σ_USP ne dépendant pas de B. | `coder` | 25/12, `e6381bc` | `tableau_refus_xiv1.R:87` ; `tableau_perequation_entiere.R:73` | code | portée des grandeurs bootstrap du tableau |
| C-39 | Les 40 cas hors XIV-1 portent sur cinq lieux choisis par le script, ceux de la revue d'A5 n'étant pas nommés. | `coder` | 25/12, `e6381bc` | `tests/tableau_refus_xiv1.R` (en-tête) et `:176` | code | couverture du non-changement |
| C-40 | Chaque contrôle est un motif nommé ; chaque motif a un cas négatif jugé par la même fonction et comparé exactement, et le script vérifie cette couverture sur son propre code. | `coder-approfondi`, après un majeur d'`audit` | 25/12, `06dc05a`, `4a5ffa7` | `tableau_perequation_entiere.R` (en-tête, « Gardes ») | architecture | forme des contrôles d'un tableau de visa |
| C-41 | Une liste de onze formulations proscrites est cherchée dans `R/` et `app.R` par la batterie unitaire. | `regulatory` (liste) ; `coder-approfondi` (test) | 25/12, `4a5ffa7` | `test_perequation.R:847` ; ADR 0024, point 8 | organisation ; code | toute rédaction future du moteur sur l'art. 149 |
| C-42 | Une analyse de l'arbre syntaxique interdit de lire la déclaration dans un contexte logique ; un alias passé par une autre fonction ou par `assign()` n'est pas suivi. | `coder-approfondi`, après `audit` | 25/12, `4a5ffa7` | `test_perequation.R:890` | architecture | règle de lecture du champ C-19 |
| C-43 | Le commit `moteur:` de #670 porte une version intermédiaire du test d'application, pour que la CI reste verte à chaque commit. | `coder-approfondi` | 25/12, `4a5ffa7` | `coder-1-670.md`, § 6 | organisation | découpe `moteur:` / `app:` |

### Tests : batterie sous Windows, étiquettes, copies `fk_*` (B3)

| N° | Décision | Auteur | Date, SHA ou PR | Consignée | Domaine | Ce qu'elle engage |
|---|---|---|---|---|---|---|
| C-44 | Au-delà de 1e-6, seules les feuilles `bootstrap$stats_boot` sont admises ; les autres tirages (σ, δ, γ, z, `lr_boot`) refusent le relevé. | mainteneur (L1), reco. d'`actuary` | 24/12, `1a2c7d3`, #681 | § 4, E-24/12 (B3, séance) ; ADR 0006 | fond (`actuary`) ; pèse sur un résultat | acceptation de la batterie d'étiquette |
| C-45 | Une statistique discrète au-delà du seuil refuse toujours ; elle se reconnaît au champ `extremes` du catalogue. | mainteneur (L2) ; `actuary` (R2) | 24/12, `1a2c7d3` | mêmes sources ; `tests/juger_batterie_windows.R:410` | fond (`actuary`) | idem ; lien avec le catalogue du moteur |
| C-46 | Aucune borne d'ampleur n'est posée sur la dérive d'une réplication ; l'écart et son rapport à la distance à l'observée sont imprimés. | mainteneur (L3) | 24/12, `1a2c7d3` | mêmes sources | fond (`actuary`) | une forte dérive du même côté est admise |
| C-47 | Une réplication doit rester strictement du même côté de l'observée, à 1e-9 près en relatif ; une égalité refuse, même sans effet sur le décompte. | `actuary` (R3 à R5) | 24/12, `1a2c7d3` | `juger_batterie_windows.R:89`, `381` | fond (`actuary`) ; code | faux refus possibles, assumés |
| C-48 | Toute p Monte-Carlo listée refuse, même à 1e-16 ; sa nature se lit dans `nature_p` de la référence, non dans le chemin. | `actuary` (R11, R12, R14) | 24/12, `1a2c7d3` | `juger_batterie_windows.R:530-545` | fond (`actuary`) | point 3 du critère |
| C-49 | Écart et mesure imprimés sont recalculés ; toute ligne non reconnue refuse le relevé. | `actuary` (réserve de relecture) ; `coder` | 24/12, `1a2c7d3` | `juger_batterie_windows.R:466` ; `actuary-2-relecture-du-script.md` | code | dépendance au format imprimé de deux scripts |
| C-50 | Un relevé se juge avec les références de son SHA ; git le vérifie, mais un SHA inconnu ou git absent ne donne qu'un avertissement et des md5. | `actuary` (R9) ; `coder` | 24/12, `1a2c7d3` | `juger_batterie_windows.R:689` | architecture | un ancien relevé est refusé avec les références courantes |
| C-51 | `test_reproductibilite.R` finit par « FIN : n echec(s) » ; l'absence de cette ligne refuse, sauf pour deux SHA en liste fermée. | `coder`, après `audit` | 24/12, `1a2c7d3` | `test_reproductibilite.R:62`, `67` ; `juger_batterie_windows.R:97` | code | contrat de sortie entre deux scripts |
| C-52 | La batterie unitaire sous Windows n'est pas jugée par le script : un échec consigné donne un avertissement et un rappel, sans changer le verdict. | `architect` (ADR 0006, point 4), en exécution de CV-24 ; `coder` | 24/12, `6bd1830` | ADR 0006, annotation du 24/12 ; `juger_batterie_windows.R:101` | organisation | seconde condition de l'étiquette, contrôlée à la main |
| C-53 | Le jugement est testé sur le relevé de JS3 et un extrait figé de ses références (`.rds`, valeurs inutiles à `NA`), à ne pas reconstruire. | `actuary` (principe) ; `coder` | 24/12, `1a2c7d3` | `test_juger_batterie_windows.R:42-43` ; handoff de B3 | architecture | un test unitaire lit `docs/revues/20261130-js3-jalon/` |
| C-54 | `etiquettes.yml` est comparé ligne à ligne à un texte attendu ; seuls le SHA et le commentaire de version du checkout sont libres. | `coder`, après `audit` | 24/12, `6bd1830` | `test_garde_etiquettes.R:81-82` | organisation ; code | toute modification du workflow passe par le test |
| C-55 | La pose est testée réellement sur un dépôt temporaire, l'altération étant injectée par un `git` enveloppé, sans porte dérobée dans le script. | `coder`, en exécution de CV-25 | 24/12, `fb19365` | `test_garde_etiquettes.R` (en-tête, (e)) | code | preuve de la pose hors de GitHub |
| C-56 | Les copies `fk_*` sont comparées en code et en texte à celles de `calibration_mc_t8.R` ; une cinquième copie est interdite, certaines formes d'affectation n'étant pas relevées. | `coder`, en exécution de CV-20 | 24/12, `fb67da6`, `6bd1830` | `test_copies_fk.R:34-37` et en-tête | architecture | modification simultanée des quatre scripts |

### Tests : mesures par régime (B4)

| N° | Décision | Auteur | Date, SHA ou PR | Consignée | Domaine | Ce qu'elle engage |
|---|---|---|---|---|---|---|
| C-57 | Bartels est exclue des deux mesures de #229 par une liste fermée, dans un fichier commun ; toute autre statistique sans valeurs brutes, ou une liste périmée, arrête les scripts. | `actuary-approfondi` (D.3), en exécution de CV-19 | 25/12, `257606a` | `tests/outils_mesure_regime.R:20-26` | architecture ; fond (`actuary`) | périmètre de ces mesures : 31 statistiques, 44 lignes |
| C-58 | Le contrôle de cette liste précède tout calcul, sur tous les chemins, et exige les valeurs brutes de J1 même quand le chemin ne les lit pas. | `coder`, après un majeur d'`audit` | 25/12, `257606a` | `p_conditionnelle_regime_t8.R:2793-2803` | code | les scénarios dépendent d'un fichier de J1 |
| C-59 | Les deux contrôles de la grille en échec avant #48 sont corrigés : liste fermée des statistiques retirées, et graine 20800000 écartée des seuls `R/engine.R` et tests unitaires. | mainteneur (Q-1 (a)) ; `actuary-approfondi` | 25/12, `257606a` | § 4, E-24/12 (B4, séance) ; `grille_regime_t8.R:698`, `803`, `832` | code | extension de périmètre de #662 |
| C-60 | `conservatisme_interieur_t8.R` reste non exécutable sur le moteur courant ; une phrase d'en-tête le dit et renvoie au commit 139031d. | mainteneur | 25/12, `97251be` | § 4, E-25/12 (B4, séance), 3 ; en-tête du script | fond (`actuary`) ; code | preuve non rejouable à la tête |
| C-61 | `puissance_t8.R` revient à son état d'avant les compléments de #48 ; la mesure avec et sans Bartels ne se rejoue qu'au commit 89177c7. | `actuary-approfondi` (B.2) | 25/12, `59e1f3e` | `puissance_t8.R:370-372` | code | idem |
| C-62 | `calibration_mc_t8.R` garde Bartels : sa p Monte-Carlo reste mesurée, sa ligne étant « sans objet » dans la mesure sur p retenue. | inconnu (`coder` probable) | 25/12, `257606a` | `calibration_mc_t8.R:103-108` | fond (`actuary`) ; code | contenu de la calibration complète (#677) |
| C-63 | #661 : quatre plans conformes au modèle, 20 000 jeux chacun, huit lignes, rejet à p < seuil strict (sauf le repère de Cox-Stuart) ; mesure principale sachant π̂ constant. | `actuary-approfondi` (D.1) | 25/12, `bc0e4dd` | `calibration_regime_p_exactes_t8.R:14-58` | fond (`actuary`) | niveau publié des p exactes |
| C-64 | La référence est la taille exacte énumérée sur 40 320 ordres ; pour Durbin-Watson, le seuil, non énuméré. | `actuary-approfondi` | 25/12, `bc0e4dd` | même fichier, `:247` | fond (`actuary`) | classement de chaque écart |
| C-65 | Critère : bande [réf/2 ; 3 réf/2] ; un écart libéral d'une ligne à verdict, matériel ou non tranché, arrête ; un écart conservateur se documente sans toucher au moteur. | `actuary-approfondi` (D.2 complétée) | 25/12, `bc0e4dd` | même fichier, `:59-107` ; `actuary-2-critere-661.md` | fond (`actuary`) | suites d'une distorsion ; dit plus strict que #166 |
| C-66 | Le critère a été complété après lecture d'un aperçu à 4 000 jeux, qui sont les premiers de l'exécution officielle ; l'en-tête le déclare. | `actuary-approfondi` | 25/12, `bc0e4dd` | même fichier, `:108-111` | fond (`actuary`) | portée confirmatoire de la mesure |
| C-67 | Un contrôle isolé en échec admet une seule confirmation, sur 80 000 jeux neufs, sans changer la graine officielle. | `actuary-approfondi` | 25/12, `bc0e4dd` | même fichier, `:138-153` | fond (`actuary`) | règle d'arrêt, non employée à ce jour |
| C-68 | L'effet de l'ordre des volumes est versionné comme mesure descriptive, sans décision attachée, sur trois lignes à verdict. | mainteneur (extension de périmètre) ; `actuary-approfondi` (protocole) | 25/12, `8f4b6db` | § 4, E-25/12 (B4, séance), 2 ; `calibration_regime_ordre_volumes_t8.R` | fond (`actuary`) | portée du constat sur Mann-Kendall |
| C-69 | L'ordre défavorable est choisi à 0,10 sur une moitié des jeux et lu sur l'autre ; minimum et maximum ne sont pas rendus. | `actuary-approfondi` | 25/12, `8f4b6db` | même fichier, `:42-60` | fond (`actuary`) | biais de sélection écarté |
| C-70 | Ce script charge par `parse()` les définitions du script officiel et exige son md5 et celui du fichier par jeu, tels que cités au relevé daté. | `actuary-approfondi` (contrôle 0) ; `coder` | 25/12, `8f4b6db` | même fichier, `:105`, `154`, `277` | architecture | un octet changé au script officiel arrête celui-ci |
| C-71 | Les trois scripts nouveaux n'ont pas `--remplacer` : un relevé existant n'est jamais écrasé ; ils sortent en code 2 (deux d'entre eux) quand le critère demande un arrêt. | `actuary-approfondi` ; `coder` | 25/12, `bc0e4dd`, `8f4b6db`, `b2bd26d` | en-têtes ; `test_garde_ecrasement.R:276` | architecture | contrat des scripts de mesure |

### Tests : trapèze et bandes (B5)

| N° | Décision | Auteur | Date, SHA ou PR | Consignée | Domaine | Ce qu'elle engage |
|---|---|---|---|---|---|---|
| C-72 | Le trapèze à colonne J−1 dégénérée est comparé au trapèze réduit à tirages alignés : un `sample()` de plus est injecté dans le trapèze réduit par substitution dans le moteur. | `actuary-approfondi`, en exécution de CV-7 | 25/12, `221e31d`, #683 | `test_merz_wuthrich_trapeze.R:739` | fond (`actuary`) ; code | sans alignement, égalité en loi seulement |
| C-73 | Douze statistiques sont exigées au bit ; Alpha au facteur près, à 1e-11, ou 1e-8 si la colonne n'est dégénérée qu'à la tolérance, sans borne relative générale. | `actuary-approfondi` ; borne corrigée après `/code-review` | 25/12, `221e31d`, `9e9f526` | même fichier, `:715-725` ; ADR 0005 | fond (`actuary`) | portée de la propriété publiée |
| C-74 | Le 8 × 5 est testé par les fonctions internes, `run_engine()` refusant le 8 × 4 auquel il se réduit ; son niveau reste excepté. | `actuary-approfondi` | 25/12, `221e31d` | même fichier ; spécification B5, § 1.2 | fond (`actuary`) | domaine de la propriété |
| C-75 | #667 : trois jeux, vingt graines, B = 999, 8 000 courbes indépendantes, dans le monde du bootstrap. | `actuary-approfondi` | 25/12, `b2bd26d` | `niveau_bandes_regime_t8.R:42`, `179-191` | fond (`actuary`) | niveau publié des bandes, non celui sous le vrai modèle |
| C-76 | Critère fixé d'avance : au niveau si l'intervalle à 95 % tient dans [0,08 ; 0,12], sans correction de multiplicité ; hors niveau : arrêt. | `actuary-approfondi` | 25/12, `b2bd26d` | même fichier, `:70-87` ; `outils_mesure_enveloppes.R:72` | fond (`actuary`) | une cellule sur six « non tranchée » |
| C-77 | Un jeu simulé n'est retenu que si δ̂ est intérieur et la part intérieure d'au moins 3 % (120 sur 4 000), en 1 000 essais au plus. | `actuary-approfondi` (amendement) | 25/12, `b2bd26d` | même fichier, `:185-187` ; `actuary-3-amendement-667.md` | fond (`actuary`) | la mesure ne dit rien des jeux plus rares |
| C-78 | L'erreur Monte-Carlo compose l'aléa des graines et celui des courbes, avec un Student à G − 1 degrés de liberté. | `actuary-approfondi` | 25/12, `b2bd26d` | `outils_mesure_enveloppes.R:49-69` | fond (`actuary`) | largeur des intervalles |
| C-79 | Le code commun aux mesures d'enveloppes va dans un fichier partagé ; `mesure_enveloppe_qq_t8.R`, déjà versionné, est modifié pour l'employer. | `coder`, en exécution de CV-20 | 25/12, `b2bd26d` | `tests/outils_mesure_enveloppes.R` (en-tête) | architecture | un script à relevé publié change de code |

### Tests : outillage

| N° | Décision | Auteur | Date, SHA ou PR | Consignée | Domaine | Ce qu'elle engage |
|---|---|---|---|---|---|---|
| C-80 | La table des durées est recalculée sur trois exécutions de `ci.yml` à la même tête, `4f06768`. | session (m-64, règle du script) | 24/12, `0a8fa62` | `tests/durees_unitaires.tsv` (en-tête) | organisation | équilibre des lots de CI |

## 3. Signalements, sans jugement

1. **Références** (comparaison refaite sur les sept `.rds`) : mêmes chemins de part et d'autre. Changent la ligne de Bartels, les lignes de famille et la ligne globale, comme l'annonce `c1b0470` ; en `reserve2` et `reserve2_trapeze`, seuls quatre `detail`. Aucune feuille de `parametre_final` ni de `bootstrap` ne diffère.
2. **Échecs attendus : aucun**, ni à `c24c922` ni à la tête ; `echec_attendu()` n'est appelée nulle part. Le défaut reconnu de CV-1 (réserve n° 1, volumes non fixes), dont la mesure est remise à #676, n'a pas de marque dans les tests.
3. **Décisions trouvées seulement dans le code ou un compte rendu**, sans ADR ni ligne au § 4 de la feuille de route : C-26, C-28, C-32, C-39, C-58, C-62.
4. **Moteur des mesures.** Les relevés de #661 et #667 portent sur `R/engine.R` au md5 `4288b3a7…` ; la tête est à `028bd6e0…`, après #670 et #671. Le tableau de #670 cite le md5 de la tête.
5. **Chaîne de md5** (C-70) : le md5 actuel du script officiel est bien celui du relevé (`1b2a706d…`). Le fichier par jeu, hors dépôt, est à régénérer pour rejouer la mesure d'ordre (environ 16 minutes selon le script).
6. **Commit visé.** Le script du tableau de #670 écrit en dur la phrase du visa, qui cite `2d41b4a`, commit présent sur `claude/regeneration-670` seulement (ADR 0024, réserve 3).
7. **Table des durées** : quatre fichiers de test n'y figurent pas (`test_calibration_regime_ordre_volumes.R`, `test_calibration_regime_p_exactes.R`, `test_niveau_bandes_regime.R`, `test_trace_metadata.R`), comptés 60 s par défaut (`tests/test_unitaires.R:128`). La durée de `test_perequation.R` y est de 77,8 s, pour environ 140 s mesurées par `audit`.
8. **Dates du texte 2026/269** : `tableau_refus_xiv1.R` emploie le 31.12.2027, `tableau_perequation_entiere.R` le 30.1.2027.
9. **Point pour #677** : C-62 fixe ce que la calibration complète mesurera pour Bartels.
10. **Question ouverte de l'ADR 0024**, sans effet tant que `cdd_qualifiante = TRUE` est refusé : pour une activité entièrement soumise, le facteur Adjust(NP,s) se lirait avec 5,7 % ou avec 5 %.

## 4. Retour

- **Statut** : complet pour le lot confié, aux lectures partielles du § 1 près.
- **Résultat** : 80 décisions, C-1 à C-80 ; dix signalements ; aucun échec attendu.
- **Vérifié par exécution** : comparaison des sept références ; recherche d'`echec_attendu()` aux deux SHA ; md5 des scripts et du moteur contre les relevés ; fichiers absents de la table des durées. Le reste vient de la lecture.
- **Auteurs** : établis par les PR, les spécifications et les ADR ; « inconnu » ailleurs. Tous les commits sont signés `Claude`, ce qui ne dit pas quel agent a décidé.
- **Recoupements probables** : C-1 à C-9 et C-57 à C-79 avec `actuary-approfondi` ; C-10 à C-34, C-44 à C-46 et C-52 avec `regulatory`.
- **Écritures** : ce rapport, et des fichiers de travail dans `/tmp/claude-0/s/677853716254/scratchpad/coder1/`.
