*Rédigé par l'agent actuary (IA), le 26/12/2026. Lecture seule : aucune écriture dans le dépôt, aucune issue ni commentaire.*

# Visa de la calibration complète (#677), commit bc2c0a61

Marques : **[V]** vérifié (commande exécutée ou passage lu), **[H]** hypothèse, **[NV]** non vérifié.

## Résumé

1. **Visa accordé**, sur la mesure et sur sa lecture. Une phrase est à ajouter au fichier de revue (§ 3) ; elle ne conditionne pas le visa.
2. **Bartels** : le niveau de la p de Monte-Carlo est compatible avec sa référence, sur les deux plans et aux deux seuils. Aucun écart de T1 ne concerne cette ligne.
3. **Identité avec #297** : 768 000 cellules communes, 0 différence, recomptées par mon propre script.
4. **Exclusion de J2 au bord 1** : effet de la sélection par le régime, pas un défaut de la p. Une p calculée sur les vraies innovations, sans aucun ajustement, y rejette encore plus souvent (98 sur 722 contre 86).
5. **Aucune décision CV-1 à CV-18 n'est touchée ; aucun constat nouveau** à porter en seconde séance.
6. **Suppression de `claude/sauvegarde-677` : acceptable** dès maintenant.

## 1. Visa

### 1.1 Chiffres recomptés par moi [V]

| Contrôle | Résultat |
|---|---|
| Brut du 26/12 contre brut du 26/10 (#297), comparaison de chaînes | 192 colonnes communes x 4 000 = 768 000 cellules, **0 différence**, 633 295 non NA ; 4 colonnes nouvelles, toutes de Bartels ; aucune disparue |
| Régimes (bord 1 / bord 0 / intérieur) | J1 995 / 930 / 75 ; J2 722 / 814 / 464 |
| Empreintes : moteur, script, outils, repères, `premium.rds`, brut de #297, JOURNAL | égales à celles de la spécification et du T0 |
| Commit mesuré `66502cac` | ancêtre de `bc2c0a61` ; `R/`, `tests/`, `app.R`, `DESCRIPTION` identiques |
| 40 sorties de la branche de sauvegarde | 40 md5 sur 40 égaux à ceux du JOURNAL |
| p de Bartels | aucune absente ; aucune p retenue sur 4 000 (diagnostic, conforme à #659) |

### 1.2 Niveau de la p de Monte-Carlo de Bartels [V]

| Plan | Seuil | Rejets | Taux [IC à 95 %] | Référence (taille lissée) | Lecture |
|---|---|---|---|---|---|
| J1 | 0,10 | 205 / 2 000 | 0,1025 [0,0895 ; 0,1166] | 0,0932 | compatible |
| J1 | 0,05 | 91 / 2 000 | 0,0455 [0,0368 ; 0,0556] | 0,0447 | compatible |
| J2 | 0,10 | 207 / 2 000 | 0,1035 [0,0905 ; 0,1177] | 0,0932 | compatible |
| J2 | 0,05 | 103 / 2 000 | 0,0515 [0,0422 ; 0,0621] | 0,0447 | compatible |

« Compatible » veut dire : aucune distorsion détectée à la précision de R = 2 000. Ce n'est pas une preuve d'exactitude.

**Contrôle complémentaire, plus précis (après coup, hors protocole) [V].** J'ai recalculé la p exacte de Bartels sur les innovations vraies des 2 000 jeux, sans ajustement. Son niveau est connu (0,0961 et 0,0470), ce qui permet de retirer le bruit propre à l'échantillon de jeux.

| Seuil | Rejets sur innovations vraies | J1 corrigé (erreur type) | J2 corrigé (erreur type) | Référence |
|---|---|---|---|---|
| 0,10 | 218 / 2 000 = 0,1090 | 0,0896 (0,0030) | 0,0906 (0,0053) | 0,0932 |
| 0,05 | 95 / 2 000 = 0,0475 | 0,0450 (0,0024) | 0,0510 (0,0037) | 0,0447 |

- Le léger dépassement brut à 0,10 (0,1025 et 0,1035) vient de l'échantillon de jeux, non de la procédure.
- Les quatre taux corrigés sont à moins de deux erreurs types de la référence.

### 1.3 Erreur Monte-Carlo et erreur d'approximation

| Source | Dépend de | Ici |
|---|---|---|
| Erreur Monte-Carlo sur le taux | R = 2 000 | demi-largeur d'environ 0,013 à 0,10 et 0,010 à 0,05 ; c'est tout ce que mesure l'intervalle |
| Erreur Monte-Carlo de chaque p | B = 999 | comprise dans la procédure mesurée ; la taille lissée en tient compte |
| Erreur d'approximation à T = 8 (modèle ajusté employé à la place du vrai) | T et le plan | c'est l'objet de la mesure : non détectée sous deux plans. Aucun résultat théorique ne la borne à T = 8 |

L'identité avec #297 n'a, elle, aucune erreur Monte-Carlo : mêmes jeux, mêmes graines. C'est une preuve de non-changement du calcul, **pas une réplication indépendante**.

### 1.4 Portée de l'identité

- **Établi** : p de Monte-Carlo, p retenues, p de famille et p globale, méthode lognormale, segment 1, données brutes, T = 8, sur J1 et J2.
- **Non couvert** : réserve n° 1, Merz-Wüthrich, autres segments, autres T, champs autres que les p. σ_USP n'est pas dans le brut ; il n'est contrôlé que sur J1 observé (contrôle (a), 58 061 feuilles identiques à `premium.rds`).

### 1.5 Autres écarts du rapport, tous déjà dans #297 [V]

- **T1** : 5 exclusions sur 128 intervalles, pour environ 6 attendues par hasard. Toutes mineures et conservatrices : J1 Kolmogorov-Smirnov (0,10) et Goldfeld-Quandt (0,05) ; J2 RESET (deux seuils) et Goldfeld-Quandt (0,10).
- **T2, Durbin-Watson sur J2** : 228 / 2 000 = 0,1140 [0,1004 ; 0,1287], écart mineur libéral. Même contrôle que ci-dessus : 220 rejets sur les innovations vraies, taux corrigé 0,104 (erreur type 0,005). Effet de l'échantillon, pas une distorsion.
- **T2, deux cas à part** : Cox-Stuart sur J1, 4 rejets sur 63 p retenues à δ̂ intérieur (0,0635) pour une référence de 0,0006, lecture binaire « écart à examiner », ligne très discrète (voir Q3) ; ESD sur J1, 0,1395, diagnostic sans p. Tous deux identiques à #297.
- **Distorsion matérielle** : aucune en T1 ni en T2, donc la condition d'arrêt de C3 n'est pas remplie. En T1 bis, deux cas ont un intervalle hors de la bande, déjà connus : RESET au bord 0 de J2 (`.tex`, l. 20857) et Mann-Kendall au bord 1 de J2 à 0,05 (CV-1).

## 2. Réponses aux questions de l'audit

### Q1. J2 au bord 1, référence exclue aux deux seuils

**Effet de la sélection par le régime, amplifié par le hasard. Pas un défaut de la p. À dire en une phrase, sans plus.**

| Mesure, J2, sachant δ̂ = 1 | Seuil 0,10 | Seuil 0,05 |
|---|---|---|
| p de Monte-Carlo, #677 (722 jeux) | 0,1191 [0,0964 ; 0,1450] | 0,0623 [0,0458 ; 0,0825] |
| p exacte, plan II de #661 (7 583 jeux, autres graines) | 0,1089 [0,1020 ; 0,1162] | 0,0543 [0,0493 ; 0,0597] |
| **p idéale sur innovations vraies**, #677 (722 jeux) | **0,1357** [0,1116 ; 0,1629] | 0,0623 [0,0458 ; 0,0825] |
| **p idéale sur innovations vraies**, plan II de #661 (7 583 jeux) | **0,1178** [0,1106 ; 0,1252] | 0,0617 [0,0564 ; 0,0674] |

- **[V]** La p idéale est exacte et sans ajustement. Elle dépasse pourtant sa taille dès qu'on ne garde que les jeux classés au bord 1. L'écart vient donc du tri des jeux, non de la p.
- **[V]** Le sens est confirmé par #661, sous d'autres graines ; l'ampleur y est plus faible. Les deux taux, 0,1191 et 0,1089, ne se distinguent pas (Fisher, p = 0,42).
- **[V]** Le document le dit déjà pour la p exacte : écarts libéraux « tous mineurs », Bartels sous II et III (l. 10707), dépendants de l'ordre des volumes.
- Les deux seuils ne sont pas deux preuves : les 45 rejets à 0,05 sont parmi les 86 à 0,10. Prises seules, les p valent 0,021 et 0,030, sans correction de multiplicité.
- L'écart se compense dans l'ensemble des jeux de J2 (0,1035, compatible).

### Q2. Dépendance entre J1 et J2

**Oui, il faut l'écrire. 205 et 207 ne sont pas deux confirmations indépendantes.**

- **[V]** Mêmes innovations pour J1 et J2 : corrélation des p de 0,83 ; 150 réplications rejettent dans les deux plans à 0,10, et 70 à 0,05.
- **[V]** Réunion traitée correctement, par paires de même numéro b : à 0,10, 0,1030 [0,0907 ; 0,1153], référence 0,0932 **dedans** ; à 0,05, 0,0485 [0,0398 ; 0,0572], référence 0,0447 dedans. L'exclusion de la réunion naïve (412 sur 4 000) est un artefact de l'indépendance supposée.
- Règle : lire chaque plan séparément, ne pas publier de taux réuni.

### Q3. Validité de la référence lissée hors du bord 1

**Bonne approximation numérique, à environ 0,001 près ; pas un résultat exact hors de π̂ constant.**

- **Même au bord 1, elle n'est pas exacte** : le bootstrap réajuste δ dans chaque réplication, et π̂ varie dans une partie d'entre elles. L'audit la supposait exacte au bord 1 ; elle est approchée partout.
- **Pourquoi elle convient** : la taille lissée ne dépend que de la finesse de la loi de la statistique (147 valeurs à T = 8), non de sa forme. Pour une loi sans atome, elle vaudrait 0,098 et 0,048 ; ces valeurs sont elles aussi dans les quatre intervalles par plan **[V]**.
- **Contrôle [V]**, 1 200 jeux neufs réajustés par plan :

| Loi simulée du rapport de von Neumann | Taille lissée à 0,10 | à 0,05 |
|---|---|---|
| J1 (δ = 1) | 0,0917 | 0,0438 |
| J2 (δ = 0,664) | 0,0929 | 0,0444 |
| J2 avec δ = 0 | 0,0931 | 0,0445 |
| Témoin : permutations, même effectif | 0,0925 (± 0,0008) | 0,0440 (± 0,0007) |

- **Ne pas transposer à la p exacte.** La loi de permutation, elle, ne vaut pas hors de π̂ constant : appliquée à tous les jeux du plan δ = 0, elle rejette dans 0,0843 [0,0805 ; 0,0882] pour 0,0961 (#661) **[V]**. La règle R7 ne l'y attribue pas, à raison.
- **Propre à Bartels.** L'argument tient à la finesse de sa loi. Il ne vaut pas pour une loi à très peu de valeurs, comme Cox-Stuart, dont la référence 0,0006 dépend entièrement de l'échangeabilité.
- Limite : ce contrôle porte sur la loi marginale. À δ̂ intérieur, le moteur compare à une loi conditionnelle au régime, dont la taille lissée n'a pas été recalculée **[H]** (même finesse supposée).

## 3. Textes

### 3.1 Phrase pour `docs/revue-de-version.md`, après « compatibles avec la taille lissée »

> « par plan (0,0932 et 0,0447, référence établie sous échangeabilité, approchée sinon) ; J1 et J2 partagent leurs innovations et ne sont pas deux confirmations indépendantes. Par régime, seul J2 à δ̂ = 1 exclut cette référence (86 et 45 rejets sur 722, soit 0,1191 et 0,0623), écart mineur, attribué à la sélection par le régime et non à la p, déjà mesuré par #661 sur la p exacte. Aucune distorsion matérielle par statistique ni par ligne. Visa d'`actuary` accordé le 26/12/2026 (`actuary-677-visa.md`). »

Au même endroit, pour solder m3 de l'audit : md5 de `premium.rds` `8c45a86057043ff233a9e7bd38d7dfd0` et du brut de #297 `17ee373ee1989d70e8afe5c1f8160928`.

### 3.2 Pour `docwriter`, en C3

Ne citer que des chiffres versionnés (rapport du 26/12, comptes de #661). Les contrôles du § 1.2 et de Q3 restent dans ce rapport.

| Passage (lignes à `bc2c0a61`) | À écrire |
|---|---|
| l. 8218-8219 | Retirer « sauf Bartels, absente de cette mesure » ; renvoyer à `sec:calibration-mc`, où le niveau est donné |
| l. 20302-20303 | « n'a pas été contrôlée » devient faux pour la méthode lognormale : égalité au bit près sur les 4 000 jeux de J1 et J2, au moteur livré. **Reste vrai pour Merz-Wüthrich** |
| l. 20747 et suivantes | Garder « n'y est pas mesurée » (vrai de #221) ; ajouter le renvoi à la mesure du 26/12 |
| l. 20790-20817, « Mesure sur les lignes de lecture conjointe » | Seconde exécution au moteur livré, mêmes graines : identique, donc non-changement et non réplication indépendante. Niveau de Bartels : les quatre taux avec leurs intervalles, référence, dépendance entre J1 et J2 |
| `sec:calibration-mc`, « Par régime » | Une phrase : Bartels à δ̂ = 1 sur J2, 0,1191 et 0,0623, même sens que la p exacte (0,1089 et 0,0543, tableau de `sec:base-residus`) ; la p idéale sur les innovations y donne 0,1178 et 0,0617 : effet du tri par le régime |
| Référence lissée, l. 20700 et suivantes | Préciser : établie sous échangeabilité, approchée quand π̂ varie |
| `fiche:bartels`, rubrique 6 | Remplacer comme mesure principale du niveau de la p de Monte-Carlo les 300 réplications de #48 par les 2 000 de #677 ; garder #48 pour la puissance. Fiche à 8 208 caractères : de la place sous 10 500 |
| l. 21100-21105 | Inchangé : les deux scripts du régime ne couvrent toujours pas Bartels |

À ne pas écrire : « exact », « confirmé par deux jeux », « le moteur est calibré ».

## 4. Effet sur les décisions prises

| Décision | Effet |
|---|---|
| **CV-1** (Mann-Kendall à δ̂ = 1) | **Aucun.** Le taux 0,0305 (22 / 722) et 0,0055 (4 / 722) à 0,05 est retrouvé sur le moteur livré **[V]** : il peut être cité comme tel. Mêmes graines que #229, donc pas une preuve de plus. V3b (0,0803) n'est pas remesuré |
| CV-4, #676 | Aucun : la réserve n° 1 n'est pas couverte |
| CV-8 (#694), et toute correction de C1 ou C2 qui touche le moteur | L'empreinte sans commentaires changera : le rejeu du § 5.2 de la spécification sera dû au gel. Une ligne renommée ferait échouer le comparateur (colonne disparue), à traiter alors comme un changement de texte |
| CV-19 (revue précédente) | Exécutée ; #677 reste ouverte jusqu'au contrôle du gel |
| Autres (CV-2, CV-3, CV-5 à CV-7, CV-9 à CV-18) | Sans rapport avec la mesure |

**Constat nouveau pour la seconde séance : aucun.** Un compte rendu d'une ligne suffit.

**Au gel** : référence de comparaison = brut du 26/12 (md5 `c2c2157551aa4199b929287ceaa08e18`), jamais celui du 26/10 ; consigner que la ligne « nouvelles : » du comparateur est vide (m1 de l'audit). Si une correction de l'audit touche une statistique, le bootstrap, l'ajustement ou `engine_p_famille()` : relance complète, sans passer par le rejeu.

## 5. Suppression de `claude/sauvegarde-677`

**Acceptable, sans réserve de fond.**

- **[V]** Conditions du trait 6 de l'annotation de l'ADR 0007 remplies : commit unique poussé, qui cite `66502cac` et la tête `d21e3f27` ; CI en succès sur `822d92d8`, qui contient `bc2c0a61`.
- **[V]** Mes contrôles sur cette branche sont faits (40 md5 sur 40).
- **Rien d'utile au dossier n'est perdu** : valeurs par réplication dans le brut, totaux dans le rapport, JOURNAL versé. Perdus : les tableaux et comptes par tranche, et la possibilité de rejouer `--combiner`. Le rejeu au gel n'en dépend pas.
- Reste à faire par la session : noter la suppression dans la PR #688.

## 6. Retour

- **Statut** : `complet`.
- **Résultat** : visa accordé ; Q1 à Q3 répondues ; textes au § 3 ; suppression de la branche acceptable.
- **Preuves**
  - *Vérifié* : tous les éléments marqués [V]. Scripts et sorties sous `/tmp/claude-0/s/343136038069/scratchpad/visa677/` : `v1.py` (identité, comptes, réunion appariée), `sim.R` et `sim2.R` (innovations vraies ; taille lissée sous trois plans), `dw.R` (Durbin-Watson). Coût : environ 3 min de calcul, un processus en priorité basse.
  - *Hypothèse* : à δ̂ intérieur, la loi conditionnelle au régime a la même finesse que la loi marginale.
  - *Non vérifié* : `--combiner` non rejoué par moi (fait par `audit`) ; aucune réplication de `run_engine()` recalculée ; niveau sous d'autres volumes, d'autres T ou pour la réserve n° 1.
- **Informations manquantes** : aucune. L'article de Bartels (1982) reste non relu sur pièce ; aucune affirmation de ce visa ne s'y appuie.
- **Décisions non résolues** : aucune.
- **Critères déclenchés** (`routage.md`, § 4) : aucun changement de résultat ; pas de désaccord avec `audit` (une précision en Q3 : la référence est approchée aussi au bord 1).
- **Constats hors périmètre** : aucun nouveau. m1 à m4 de l'audit : d'accord, critère « aucun » ; m2 et m3 soldés par le § 3.1, m1 par la consigne du § 4, m4 pour `architect`.
- **Prochaine action** : porter le § 3.1 au fichier de revue, verser ce rapport et celui d'`audit` dans le dossier de la revue (avec `v1.py`, `sim2.R` et `dw.R` sous `mesures/`, pour garder la preuve des § 1.2 et Q3), puis supprimer la branche.
