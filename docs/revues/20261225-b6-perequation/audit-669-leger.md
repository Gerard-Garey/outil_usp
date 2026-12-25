**Audit léger #669 : conforme avec réserves** (0 bloquant, 0 majeur, 3 mineurs). Le script et le tableau sont exacts et reproductibles. Les réserves portent sur l'ADR 0022, à annoter, et sur la lisibilité pour le visa.

Périmètre : `/home/user/outil_usp/tests/tableau_refus_xiv1.R` (md5 `0f8b3e8e…`, celui que cite le tableau) et `/home/user/outil_usp/docs/tableaux/20261225-issue669-refus-xiv1.md`, non suivis, tête `74674d9`. Rien n'est écrit dans le dépôt : `git status` est inchangé, mes essais sont dans le scratchpad.

## Constats

**m1. Mineur, à solder avant la fermeture de #669 : l'ADR 0022 contredit encore CV-12.**
- Emplacement : `/home/user/outil_usp/docs/adr/0022-declaration-de-perequation-refus-hors-domaine-en-xiv-1.md:109`.
- Mesure : la ligne porte toujours « Pas de tableau avant / après numérique à viser ». `grep -n "CV-12" docs/adr/*.md` ne rend rien.
- Scénario : un lecteur de l'ADR conclut qu'aucun visa n'était dû, alors que CV-12 a renversé ce point et que l'issue range l'ADR 0022 dans ses fichiers.
- Correction : annotation datée par `architect` (décision CV-12, renvoi au tableau, date du visa), sans réécrire la ligne 109. L'ordre naturel est après le visa.
- Tri ADR 0018, si jugé hors périmètre : non nécessaire, l'issue le couvre.

**m2. Mineur : le tableau ne dit pas que le refus est déjà en service.**
- Emplacement : tableau, phrase d'ouverture ; script, second élément de `out`.
- Mesure : la phrase demande un visa sur « le passage […] d'un σ_USP rendu à un refus ». Le tableau dit que le moteur d'après est la fusion d'A5 sur `main`, mais pas que le comportement s'applique depuis, ni si le moteur actuel (md5 `4288b3a7…`, différent) se comporte de même.
- Scénario : le mainteneur peut croire viser un changement à venir, ou se demander si le tableau vaut pour le code actuel.
- Fait vérifié : sur les 16 cas XIV-1, le moteur de l'arbre de travail rend avec FALSE un σ_USP `identical()` à l'avant. Il refuse sans déclaration et avec TRUE. Le motif M1 est identique au caractère près ; pour M2, j'ai seulement contrôlé qu'il est unique et porte les marqueurs attendus.
- Correction : ajouter une phrase, par exemple « Le refus est en service sur `main` depuis la fusion de la PR #638 ; le visa régularise ce changement (CV-12). » Si le tableau doit affirmer l'accord avec le moteur actuel, le script doit le mesurer. Sinon la session le dit au mainteneur en citant cet audit.

**m3. Mineur, facultatif : deux égalités de lignes ne sont pas expliquées.**
- Emplacement : tableau, § 2.
- Mesure : « Primes, brutes » et « Primes, nettes » donnent le même σ_USP (0,1062228021 et 0,1018528021), et les deux dates aussi.
- Cause : les mêmes séries `donnees_ln.csv` servent aux deux variantes, et le facteur NP vaut 1 en XIV-1 sous les deux textes. En II-1, le facteur les sépare : 0,1114524114 et 0,1032524114.
- Scénario : un lecteur peut y voir une erreur de copie.
- Correction : une phrase sous le tableau du § 2, qui peut aussi rappeler que ce sont les jeux de test (T = 8), non des données d'entreprise.

**Observation, sans correction demandée.** La ligne HEAD porte « (script non suivi) », vrai à l'exécution, et le md5 du script lève l'ambiguïté. Toute retouche du script (m2, m3) change ce md5 : le tableau devra être régénéré par le script, jamais corrigé à la main.

## Vérifications exécutées

| Point | Résultat |
|---|---|
| SHA et md5 | `46d4972` (fusion de S11, PR #633) → `16432601…`, md5 cité par l'ADR 0022 ; `5320788` → `393cfe9d…` ; tous deux conformes |
| Commit d'après | Fusion de la PR #638, premier parent `46d4972` ; sous `R/`, seul `engine.R` change entre les deux, et uniquement pour la péréquation |
| Isolement des moteurs | Trois environnements distincts (avant, après, arbre de travail) ; chaîne `usp_moteur` → `imports:usp_moteur` → `base` ; toute fonction a pour enclos son propre moteur ; `SYSTEMES_PEREQUATION` absente de l'avant, présente dans l'après |
| Champs écartés (primes brutes et réserve 2, XIV-1, FALSE) | Sans `nettoyer()`, seul `metadata` diffère : `horodatage`, `duree_sec` et l'ajout `activite_perequation` ; `version_R` est identique ; aucune différence de résultat masquée |
| Relance hors dépôt | Code 0, `CONTROLES OK`, 96 s ; `diff` : seules les lignes Commande et Durée diffèrent |
| Paramètres annoncés | B = 999, alpha = 0,10 et graine 20260831 sont bien les défauts ; σ_USP `identical()` à B = 99 et B = 199 (un cas) |
| Gardes de sortie | `--sortie README.md` refusé (code 1) ; md5 faussé refusé (code 1) ; source en ASCII |
| `concordance_doc_moteur.R --strict` | 0 écart |

Je n'ai pas relancé `test_unitaires.R` ni `test_reproductibilite.R` : le diff ne touche ni `R/`, ni `tests/outils_tests.R`, ni les références.

**σ_USP recalculés sans le moteur** (code écrit pour l'audit, T = 8, c = 0,81 en XIV-1) :

| Méthode | Recalcul | Tableau |
|---|---|---|
| Primes brutes et nettes, XIV-1 (annexe ; 2,7 %) | 0,1062228299 ; 0,1018528299 | 0,1062228021 ; 0,1018528021 |
| Réserve 1, XIV-1 (annexe ; 5 %) | 0,1075528299 ; 0,1062228299 | 0,1075528021 ; 0,1062228021 |
| Réserve 2, XIV-1 (annexe ; 5 %) | 0,02850785363 ; 0,02717785363 | identiques |
| II-1 : primes brutes, primes nettes, réserve 1 (c = 0,59) | 0,1114524316 ; 0,1032524316 ; 0,1073524316 | 0,1114524114 ; 0,1032524114 ; 0,1073524114 |

L'écart lognormal, inférieur à 3e-7 en relatif, vient de l'optimiseur de mon recalcul (sans gradient analytique).

**Cas négatifs du script : 6 sur 6, pour la bonne raison.**
- σ_USP décalé (résultat ou moteur altéré) : « sigma_USP different » et « resultat complet different ».
- Réplication décalée : « resultat complet different » seul.
- Table vidée : « pas de refus », « un parametre final est rendu », « forme du refus inattendue », « nombre de motifs different de 1 ».

**Perturbations ajoutées par l'audit, toutes détectées :**
- valeur déclarée inattendue, texte applicable erroné, champ déjà présent avant ;
- `detail` d'un test modifié, champ de `metadata` en trop ;
- motif du mauvais type, motif vidé de ses références, paramètre final joint à un refus.

**Bout en bout** : copie du script avec `mw_parametre()` de l'après décalé de 1e-12 → 12/16 et 30/40 cas, 68 échecs listés, `CONTROLES ECHEC`, code 1, fichier non écrit. Réserve 2, que les cas négatifs du script ne couvrent pas, est donc bien protégée aussi.

**Revue d'A5** : rien ne lui est prêté. `revue-finale-a5.md:17` donne « 4 variantes de méthode × 5 lieux × 2 dates » sans nommer les lieux, et le tableau dit que les siens sont choisis par le script. Il n'affirme pas reproduire le 40/40 d'origine.

**Critères de #669** : script et SHA fixés, tenu ; identité avec FALSE et refus sinon, tenu (16/16 et 40/40) ; visa du mainteneur, en attente.

**Registre des tests** : aucun `detail` ni `reference` touché. **Questions pour `actuary`** : aucune.

**Conclusion : conforme avec réserves.** Rien n'empêche de présenter le tableau au visa. Je conseille de traiter m2 d'abord, car il porte sur ce que le mainteneur vise ; m1 se solde avant la fermeture de #669.
