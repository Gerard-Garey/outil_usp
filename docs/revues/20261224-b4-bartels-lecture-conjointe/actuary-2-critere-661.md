*Rapport de l'agent actuary (IA), 25/12/2026, versé tel quel par la session principale.*

# Avis sur #661 : critère de lecture à figer avant l'exécution officielle

**Verdict : script validé sous réserve de quatre retouches d'en-tête (E1 à E4) et d'une retouche de code (`rp_classer()`, `rp_suites()`, sorties T7), à faire avant l'exécution.** Rien n'affaiblit D.2. Aucun fichier du dépôt n'est modifié par moi, aucune issue créée.

À savoir avant de figer : **l'aperçu porte sur les mêmes graines que l'exécution officielle.** Ses jeux sont les 4 000 premiers de chaque plan, soit 20 % des 20 000. Je l'ai lu avant de fixer les suites ci-dessous. L'en-tête doit le dire (E1).
- [vérifié] `essais/regime.R` l. 20 utilise la graine 41000000 + i.
- [vérifié] `comparer_proto.R` : 64 cellules comparées, 0 écart.

## 1. Suites manquantes

| Cas | Suite | Motif |
|---|---|---|
| Non tranché, côté conservateur (toute ligne) | Documenté avec son intervalle, moteur inchangé, code 0 | Même sens que la distorsion conservatrice de D.2, moins établi |
| Non tranché, côté libéral, **test** | **Arrêt, code 2**, retour à `actuary` ; pas de question automatique au mainteneur | L'estimation dépasse 1,5 fois la taille d'une p dite exacte |
| Non tranché ou distorsion, côté libéral, **diagnostic** | Code 0, documenté ; phrase soumise à `actuary` avant `docwriter` | Aucun verdict n'en dépend, mais le document ne peut pas la dire « au niveau » |
| Écart à examiner, ou n = 0 (toute ligne) | **Arrêt, code 2**, retour à `actuary` | Anomalie, non un constat statistique |

- [vérifié] Le précédent (#166, #206, `sec:calibration-mc`) ne déclenche **aucune** décision sur un « non tranché » ni sur un « à examiner ». Je suis donc plus strict, et seulement du côté libéral d'un test et sur les anomalies.
- [vérifié, calcul] « Écart à examiner » est inatteignable dans l'exécution officielle. Pour une taille non nulle, il faudrait n < 71 (Smirnov, 2/0,0286). Pour une taille nulle, k > 0 est déjà bloqué par le contrôle (3).

**Correction de fond de D.2.** « La p reste valide comme borne » dit trop : deux seuils sur quatre plans ne prouvent pas P(p ≤ u) ≤ u pour tout u. La suite (moteur inchangé) ne change pas, seule la raison est corrigée. `docwriter` ne doit pas reprendre l'ancienne phrase.

### E1. Remplacer les l. 68 à 81
```
#  Suites, completees avant l'execution officielle (tableau de D.2 ; avis
#  d'actuary du 25/12/2026 pour les cas que D.2 ne fixe pas). Cote d'un ecart
#  non tranche ou d'une distorsion : conservateur si le taux est sous la
#  taille exacte, liberal s'il est au-dessus. Les suites se cumulent ; l'arret
#  prime.
#    compatible ou ecart mineur partout  -> tableau et phrases du document,
#                                           cote de chaque ecart dit ;
#    distorsion materielle ou ecart non
#    tranche, cote CONSERVATEUR          -> documente avec son intervalle,
#                                           aucune modification du moteur : aux
#                                           seuils et sous les plans mesures, la
#                                           ligne rejette moins souvent que sa
#                                           taille exacte, au prix de la
#                                           puissance (constat de simulation,
#                                           non une borne) ;
#    distorsion materielle LIBERALE sur
#    une ligne a verdict                 -> ARRET, retour a actuary, puis
#                                           question au mainteneur (option (c)
#                                           de CV-18) ;
#    ecart non tranche, cote LIBERAL, sur
#    une ligne a verdict                 -> ARRET, retour a actuary, qui dit si
#                                           la question va au mainteneur ;
#    distorsion materielle ou ecart non
#    tranche, cote LIBERAL, sur un
#    diagnostic                          -> documente avec son intervalle, sans
#                                           arret (aucun verdict n'en depend) ;
#                                           phrase du document soumise a actuary
#                                           avant redaction ;
#    ecart a examiner, ou n = 0          -> ARRET, retour a actuary (anomalie :
#                                           cas exclu par les controles (3) et
#                                           (5) au protocole R = 20 000).
#  Un arret ne se leve ni par un changement de graine, ni par un changement de
#  R, de seuil ou de bande.
#  Une p non finie sort de n, un reajustement en echec sort de la mesure ; T2
#  les compte. S'il y en a un seul, le tableau est porte a actuary avant toute
#  citation.
#  Connaissance prealable : un apercu a R = 4 000 a ete lu avant que ce critere
#  soit complete. Il a les memes graines : ses jeux sont les 4 000 premiers de
#  chaque plan de l'execution officielle (20 %). Le critere n'est donc pas
#  aveugle a ces jeux.
```

### Code
Dans `rp_classer()`, remplacer le dernier `else CLASSES[3]` par :
```r
  else { cote <- if (t < ref) "conservatrice" else "lib\u00e9rale"; CLASSES[3] }
```
`rp_suites()` : logique essayée hors dépôt sur 13 cas, tous conformes. [vérifié]
```r
rp_suites <- function(d) {
  hors <- d$classe %in% CLASSES[3:4]
  liberale <- hors & !is.na(d$cote) & d$cote == "lib\u00e9rale"
  list(arret = which((liberale & d$type == "test") | d$classe %in% CLASSES[5:6]),
       conservatrices = which(hors & !liberale),
       liberales_diagnostic = which(liberale & d$type != "test"),
       partout_conforme = all(d$classe %in% CLASSES[1:2]))
}
```
- **T3** : afficher le côté pour les deux classes, en gras pour la seule distorsion matérielle.
- **T7**, trois puces au lieu de quatre (la puce `non_fixees` disparaît) :
  - « Écarts libéraux (distorsion matérielle ou non tranché) sur une ligne à verdict, écarts à examiner, cellules non évaluables (ARRÊT) : »
  - « Distorsions matérielles et écarts non tranchés du côté conservateur (à documenter, moteur inchangé) : »
  - « Distorsions matérielles et écarts non tranchés du côté libéral sur un diagnostic (à documenter, phrase soumise à actuary) : »
- **Ligne « Suite »** :
  - arrêt : « ARRÊT — retour à actuary ; pour une distorsion matérielle libérale sur une ligne à verdict, puis question au mainteneur (option (c) de CV-18). » ;
  - partout conforme : inchangée ;
  - sinon : « aucun arrêt ; écarts listés ci-dessus à documenter, moteur inchangé. »
- **Tests unitaires** : l. 51, « 3 NA » devient « 3 conservatrice ». Ajouter non tranché libéral sur un test (arrêt), sur un diagnostic (pas d'arrêt), et écart à examiner (arrêt). Adapter l. 58-66.

## 2. Contrôles (1) et (2) : garder à 99,9 %

- [vérifié, calcul exact] 50 cellules, dont 42 à taille non nulle et 38 distinctes (Smirnov a la même taille aux deux seuils). La probabilité d'au moins un faux échec est **d'au plus 3,6 %** (somme des risques exacts à n = 20 000).
- Élargir l'intervalle réduirait la détection pour un gain faible. Une règle écrite d'avance suffit.
- [vérifié, approximation normale] La confirmation ci-dessous détecte à plus de 99,9 % un écart réel égal au plus petit écart qui fait échouer le contrôle.
- [hypothèse] 42000000 + rang est libre : aucun littéral trouvé dans `tests/` ni `R/`, mais les graines calculées par d'autres scripts ne sont pas toutes vérifiées.

### E2. Remplacer les l. 107 à 110
```
#  Les controles (1) et (2) sont des tests a 99,9 % repetes sur 50 cellules (38
#  distinctes a taille non nulle) : la probabilite d'au moins un faux echec
#  est d'au plus 3,6 %. Regle fixee avant l'execution, sans changement de
#  graine de l'execution officielle :
#    - tout echec : code 1, aucun tableau, retour a actuary ;
#    - echec ISOLE (cellules en echec d'une seule ligne et d'un seul plan, un
#      ou deux seuils, controles (0), (3), (4) et (5) passes) : une
#      confirmation et une seule, sur ces cellules, 80 000 jeux neufs, graine
#      42000000 + rang du plan, memes fonctions. Taille exacte dans
#      l'intervalle a 99 % de chaque cellule : echec attribue au hasard ; un
#      commit du script nomme la cellule admise, l'execution officielle est
#      rejouee aux memes graines, T6 montre l'echec et sa confirmation. Sinon :
#      defaut, aucun tableau avant sa correction ;
#    - echec non isole : traite comme un defaut, sans confirmation ;
#    - controles (0), (3), (4), (5) : deterministes, tout echec est un defaut.
#  La confirmation ne remplace jamais une valeur de l'execution officielle.
```
Aucun code n'est à écrire maintenant pour la confirmation.

## 3. Compléments de `coder`

| Complément | Avis |
|---|---|
| Contrôle (0), tailles énumérées | **Validé.** Il emploie les mêmes fonctions que D.1 : il prouve la concordance et la non-régression, pas une vérification indépendante. |
| Repère Cox-Stuart p ≤ 0,125 parmi les évaluables (56) | **Validé** : 14 cellules × 4 plans. [vérifié] Smirnov y compte deux fois la même information (52 distinctes). Le hasard en exclut 2,6 et non 2,8, Clopper-Pearson étant conservatif [vérifié, calcul aux effectifs de l'aperçu × 5] : écrire « au plus 2,8 ». |
| Contrôle (3) sur tous les comptes | **Validé.** Hors ex æquo, k = 0 est certain (p minimales 0,0571 et 0,125) : plus strict que D.1, sans faux échec possible. |
| Code 2 à l'arrêt, sorties écrites | **Validé**, étendu aux arrêts de E1. Sous code 2, le tableau n'alimente pas le document avant l'avis d'`actuary`. |

### E3. Remplacer les l. 85 à 88
```
#  Exclusions attendues par hasard : au plus 5 % des cellules evaluables
#  (mesure principale, n > 0 et taille exacte > 0, repere de Cox-Stuart
#  compris : a taille nulle, aucune exclusion n'est possible). Les intervalles
#  d'un meme plan sont correles ; Smirnov a la meme taille, donc le meme
#  compte, aux deux seuils.
```
Dans la phrase de T7, remplacer « %s attendue(s) par hasard (5 %%) » par « au plus %s attendue(s) par hasard (5 %%) ».

## 4. Fond de l'en-tête

**Aucune phrase n'annonce le résultat de l'aperçu** [vérifié, lecture des l. 1 à 132]. E1 dit qu'il existe et qu'il a été lu, sans rien en dire.

Une affirmation fausse et deux trop fortes ou incomplètes :
1. **Fausse [vérifié]**, l. 24-25 : « Shapiro-Wilk à loi nulle simulée n'est plus une ligne du moteur ». `mw_tests()` appelle encore `sw_p_loi_nulle()` (diagnostic M5, `reserve2`). D.1 porte la même erreur : ne pas la recopier dans le document.
2. **Trop forte**, l. 72-74 : « valide comme borne », corrigée par E1.
3. **Incomplète**, l. 26 : sous P2 et P4, π vrai varie. Les r_t n'ont donc pas la même loi, et l'écart mesuré ne vient pas de la seule sélection par le régime. [vérifié par le modèle ; l'aperçu, tous jeux, va dans ce sens pour P4]

Le reste est exact [vérifié] : convention p < seuil, identique à `add()` ; taille de Durbin-Watson, la fonction centrant elle-même ses données ; préfixe des jeux ; indépendance au nombre de processus (sorties à R = 400 identiques).

### E4. Remplacer les l. 24 à 26 (de « Shapiro-Wilk » à « T = 8 : »)
```
#  pour Spearman), sans effet hors ex aequo. Shapiro-Wilk a loi nulle
#  simulee n'est plus une ligne d'usp_tests() (#302) : il n'est pas mesure.
#  Quatre plans, tous conformes au modele reglementaire, T = 8. Sous P1 et P3
#  (pi vrai constant), les r_t sont i.i.d. et l'ecart mesure a pi chapeau
#  constant vient de la seule selection par le regime ; sous P2 et P4 (pi vrai
#  variable), il reunit cette selection et l'inegale dispersion des r_t et
#  des z_t :
```

## Retour

- **Statut** : `complet`.
- **Résultat** : critère complété. Script validé sous réserve de E1 à E4 et de la retouche de `rp_classer()`, `rp_suites()` et T7, à commiter avant l'exécution officielle.
- **Preuves**
  - *Vérifié* : spécification D.1 et D.2, script entier, moteur aux points cités, précédents #166, #206 et `sec:calibration-mc`, calculs exacts des faux échecs et des exclusions, 64 cellules identiques à l'aperçu, logique de `rp_suites()` essayée.
  - *Hypothèse* : liberté de la graine 42000000 + rang.
  - *Non vérifié* : le script retouché n'a pas été exécuté.
- **Réserve de lecture** : l'arbre `/home/user/outil_usp` contient des modifications non commitées de `R/engine.R`, des références et d'un test, qui ne sont pas de moi. J'ai lu le moteur dans cet état.
- **Informations manquantes** : aucune.
- **Décisions non résolues** : aucune pour lancer. Le mainteneur n'intervient que sur une distorsion matérielle libérale d'une ligne à verdict, ou si `actuary` lui porte un non tranché libéral.
- **Critères déclenchés** : aucun. À signaler, sans escalade : je corrige deux phrases de la spécification précédente (« valide comme borne », « plus une ligne du moteur »), sans toucher à ses suites.
- **Constats hors périmètre** : aucun.
- **Prochaine action recommandée** : `coder` applique les retouches et les tests unitaires ; contrôle du diff ; commit ; puis exécution officielle à R = 20 000 avec `--brut` et `--ecrire`.
