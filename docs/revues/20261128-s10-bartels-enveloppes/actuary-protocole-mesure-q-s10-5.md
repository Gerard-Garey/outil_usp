> *Rédigé par l'agent actuary (IA).* S10 : avis sur le protocole de la mesure de Q-S10-5 (a), mode `--familles` de `tests/puissance_t8.R`. Fiche `actuary`, 28/11/2026. Avis versé intégralement par la session.

## Avis actuary : protocole de mesure de Q-S10-5 (a), mode `--familles` (S10, PR #632)

Je n'ai rien écrit dans le dépôt ni sur GitHub.

Sources lues : § 2.3 de `docs/revues/20261128-s10-bartels-enveloppes/actuary-etape-5-validation-protocole.md` ; `git diff` du worktree de préparation (`controle_c1/c2/c3`, `rejets_ligne`, `ic_contient`, `taille_bartels`, tests (v)) ; `TOL_DELTA_BORD` et `usp_delta_bord()` dans `R/engine.R` (l. 234, 2045-2050).

### 1. C1 restreint à δ̂* == 1 exactement : validé
- **Pourquoi exactement 1.** L'égalité rangs(z) = rangs(ε'_b) n'est démontrée qu'avec π_t exactement constant.
- **La bande.** Dans la bande 1 − 1e-6 ≤ δ̂* < 1, le moteur juge déjà le bord haut atteint (`usp_delta_bord()`, `delta >= 1 - tol`) et retient la nature exacte, alors que z porte encore une pondération résiduelle par les volumes. L'égalité au bit n'y est pas garantie. Sortir cette bande du contrôle bloquant et la rapporter à part est donc correct.
- **Écriture de δ̂*.** δ̂* est écrit en `%.17g`, qui se relit sans perte : le test `== 1` est donc fiable.
- **ECHEC si comparaison vide.** Le code met C1 en ECHEC quand aucune réplication n'est comparée : c'est conforme à l'exigence.
- **Ajout conseillé, non bloquant pour le lancement.** Compter les réplications de J1 en nature exacte avec δ̂* < 1 − 1e-6. Ce compte doit être nul (cohérence entre nature et régime). Il peut être simplement rapporté.

### 2. C2 sur toutes les réplications du point N, écartées comprises : validé
- **Pourquoi toutes.** pid ne dépend que de e_b. Exclure les réplications écartées introduirait une sélection par le moteur.
- **Le code contrôle par jeu, pas une seule fois.** `controle_c2` boucle sur les jeux. Si e_b est bien commun à J1 et J2, les deux contrôles sont identiques et non indépendants, ce qui est sans inconvénient. Il faut écrire « contrôlé par jeu, deux fois le même échantillon », et non « une fois ».
- **Le caractère commun n'est pas vérifié.** Qu'e_b soit commun aux deux jeux reste une hypothèse que rien ne contrôle. Contrôle peu coûteux conseillé : `pid:Bartels` identique entre J1 et J2 au point N, b par b.
- **Faux échec possible.** C2 est exact par construction. La probabilité de faux ECHEC vaut au plus 0,1 % par seuil, donc moins de 0,2 % pour les deux seuils. Elle est à déclarer.
- **F5.** Apparier uniquement les réplications où la ligne est présente et pid défini est acceptable. Mais F5 devient alors conditionnel au fait que la réplication n'est pas écartée. Il faut rapporter, par jeu et par point, le nombre de réplications écartées et préciser que l'écart moteur / référence s'entend sur ce sous-ensemble.

### 3. Règle de rejet : validée, avec une déclaration à ajouter
- **Règle.** Rejet si p < α, au sens strict. Une ligne inopérante ou sans p retenue compte comme non-rejet et reste au dénominateur. C'est la bonne lecture de la puissance de la procédure telle qu'elle est implémentée, et les inopérants sont comptés à part.
- **À déclarer dans le tableau.** La règle R1 et le champ `inoperant` sont évalués à α = 0,10. La lecture à 0,05 porte donc sur la p du passage à 0,10, et non sur un passage du moteur à α = 0,05. C'est sans effet si la p retenue ne dépend pas d'α ; je ne l'ai pas vérifié.
- **Suites à 0,05.** Aucun rejet n'est possible à 0,05 : la plus petite p atteignable, 4/70 ≈ 0,057, dépasse 0,05. Le déclarer dans F4 est nécessaire et suffisant. À ce seuil, le McNemar Bartels contre suites ne mesure que les rejets de Bartels.

### 4. C3, rapporté et non bloquant, IC large : acceptable
- **Ordre de grandeur.** Avec n ≈ 100 réplications en nature exacte et une taille de 0,096, l'IC de Clopper-Pearson à 99,9 % va d'environ 0,04 à 0,21. C3 ne détecte qu'un effet de sélection grossier, de l'ordre de 0,1.
- **Formulation à imposer.** « Un IC qui contient la taille exacte n'établit pas l'absence d'effet de sélection par le régime δ̂* = 1. »
- **Deux compléments conseillés.**
  - Joindre l'IC à 95 % et l'effectif en nature exacte. Le ratio d'un tiers vient de l'essai à n = 1 : c'est une hypothèse.
  - Garder J2, comme le fait le code, et ne pas restreindre C3 à J1.
- **Sur J1.** C1 garantit que la p du moteur égale pid quand δ̂* = 1 exactement. C3 sur J1 mesure donc seulement l'effet de sélection, sans erreur de réajustement : c'est précisément ce que l'on cherche.

### 5. Colonne `delta` dans le brut : validée
Elle est nécessaire à C1 et à la ventilation par régime. Valeur NA pour une réplication écartée sans ajustement, à vérifier à l'essai.

### Verdict global : protocole valide pour lancer la campagne
- **Durée.** Le pré-vol donne 1,77 h, sous le plafond de 3 h accordé.
- **Ce qui peut attendre.** Les amendements ci-dessous ne bloquent pas le lancement. Sauf (b), ils portent sur la rédaction du tableau ou sur des contrôles qui ne changent aucune donnée brute :
  - (a) le compte de cohérence entre nature et régime de C1 ;
  - (b) le contrôle d'identité de pid entre J1 et J2 au point N, et la formulation « par jeu » ;
  - (c) les effectifs écartés rapportés dans F5 ;
  - (d) la déclaration sur la lecture à 0,05 dans le tableau des rejets ;
  - (e) l'IC à 95 % et la phrase de non-preuve pour C3.
- **Si (b) est codé avant le lancement**, il demande un audit léger sur ce diff.
- **Rappel du § 2.3.** À R = 300, un McNemar non significatif ne vaut pas équivalence entre Bartels et les suites ou DW.

## Retour
- **Statut** : complet pour ce qui m'était demandé (valider des choix de protocole). Je n'ai fait aucune mesure : je n'ai lancé ni l'essai ni la campagne.
- **Résultat** : protocole valide pour lancer. Les cinq choix sont validés, avec les amendements de rédaction (a) à (e) ci-dessus.
- **Preuves** :
  - **Vérifié par lecture** : `usp_delta_bord()` (l. 2045-2050) et `TOL_DELTA_BORD = 1e-6` (l. 234) ; `controle_c1` (égalité exacte `dl == 1`, ECHEC si comparaison vide, bande rapportée) ; `controle_c2` (boucle par jeu, réplications écartées comprises) ; `controle_c3` ; `rejets_ligne` (`p < a` strict, inopérant compté en non-rejet).
  - **Vérifié par calcul** : p_min des suites 4/70 > 0,05 ; ordre de grandeur de l'IC de C3 (approximation normale, pour situer la largeur seulement).
  - **Hypothèses** : e_b commun à J1 et J2 ; ratio d'un tiers en nature exacte ; p retenue indépendante d'α hors du champ `inoperant`.
- **Informations manquantes** : la définition précise de la règle R1 et sa dépendance éventuelle en α pour la p retenue (non relue ici).
- **Décisions non résolues** : coder (b) avant le lancement ou non ; c'est à la session de trancher (audit léger dans ce cas).
- **Critères déclenchés** : aucun. Aucun résultat du moteur ne change : c'est un outil de mesure.
- **Constats hors périmètre** : aucun.
- **Prochaine action recommandée** : lancer la campagne. Intégrer (a) et (c) à (e) à la rédaction du tableau, et (b) si la session le juge utile avant le lancement. Me soumettre ensuite le tableau pour la lecture de Q-S10-5 (a).
