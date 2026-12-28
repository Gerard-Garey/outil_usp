# Handoff — claude/filet-de-tests (28 décembre 2026, cours de branche)

> *Rédigé par la session principale (IA).* État mesuré : tête `7f3d1cc`, égale à `origin/claude/filet-de-tests` ; CI verte sur cette tête (trois lots unitaires, reproductibilité, concordance stricte, témoin openxlsx, compilation ; « PDF à jour » sauté : PR en brouillon). Batteries lancées aussi en session sur `bb0ea32`, vertes ; non relancées ici depuis. `R/engine.R` inchangé, md5 `1cf8d7af89edaeca9d6810890488e8f4`. PR #739, en brouillon.

## 1. Suite prévue

Finir C2-1. Les cinq issues (#707 à #711) et l'échec attendu de CV-33 sont commités et audités. Dans l'ordre :

1. **`audit` léger de `7f3d1cc`** (textes des scripts de `tests/*.R`), commité sans audit pour ne pas être perdu.
2. **Fin des mineurs de #736**, par `coder`, dans `tests/unitaires/` : 1 m-8, 3 m-8, 4b m-17, 5 m-7, 6 m-4, 8 m-9 et la partie `outils_unitaires.R` de 9 m-5 ; avec eux, les trois mineurs de texte du § 2. Puis `audit` léger.
3. **Table des durées** `tests/durees_unitaires.tsv` : plusieurs fichiers ont changé de durée et `test_transmission_arguments.R` n'y est pas (compté 60 s par défaut). Elle ne sert qu'à répartir les lots ; à décider une fois tous les tests posés.
4. **Revue finale complète** (règle 10) : `audit` en `high` et `/code-review`, rapports versés dans `docs/revues/`.
5. Case C2-1 de #736 à cocher avec ses SHA, consignation par `architect`, handoff de fin de branche, sortie du brouillon (`docs/agents/handoff.md`).

Ni visa, ni `docwriter`, ni PDF : aucun résultat ne change.

## 2. En cours, et pourquoi

- **Trois mineurs de texte de l'audit de `29e0b57`**, non repris :
  - `tests/unitaires/test_p_famille.R:448` : le libellé annonce des « numérateurs du par. 6 » pour les sept cas ; ceux de `reserve2_trapeze` sont figés depuis la référence ;
  - décomptes périmés par ce commit : `test_p_famille.R:21`, `test_verdict_sensible_mc.R:16` et `:218` (« six références », sept), `:240` (« 3 lignes marquées au total », six) ;
  - `tests/outillage/controler_md5.sh:20-22` et `:60-61` : sur zéro sortie terminée, le bilan dit « ECARTS ci-dessus » alors que rien n'est comparé, et l'en-tête ne dit pas que ce cas rend le code 1 ; `lancer_tranches.sh:52`, ligne à replier.
- **4b m-17** : le `coder` propose d'ajouter le trapèze à la liste de l'aller-retour au bit, qui ne le teste pas.
- **6 m-4** : ses libellés touchent peut-être des lignes « [saute] » que `SAUTS_ADMIS` (`tests/juger_batterie_windows.R`) reconnaît mot pour mot ; changer les deux ensemble.
- **`docs/latex/CONVENTIONS.md`, § 5** : `controle_doc_nd.R --bloquant` rend désormais aussi le code 2 pour une fiche de la partie III sans étendue lisible et pour un journal vide ou coupé (`c670d36`). Phrase à compléter par `docwriter`, en C3 avec les autres textes.
- **`tests/outils_tests.R` a changé** dans `7f3d1cc`, par des commentaires seulement : son md5 n'est plus celui que cite la calibration #677. Le `coder` n'a trouvé aucun contrôle exécuté qui le compare ; supposé, tant que l'audit de `7f3d1cc` ne l'a pas confirmé.
- **`tableau_levee_mw04.R` exige un historique complet** : dans un clone superficiel, comme celui d'une session cloud, il refuse en code 1. Travailler dans un clone complet hors du dépôt.
- **L'échec attendu de CV-33** (#735) compte pour un « échec attendu » au bilan unitaire ; c'est normal jusqu'à la correction du profil en γ.
- **TeX Live** a été installé dans le conteneur de cette session seulement.

## 3. En attente du mainteneur

Nouveaux, sans effet sur C2-1 (détail : PR #739, « Points à soumettre au mainteneur ») :

1. **#612, trois p-values** changées sur les trapèzes d'essai 8 × 5 et 8 × 7, sans trace trouvée qu'elles aient été montrées au visa. σ_USP et verdicts inchangés. À décider : simple mention, ou avis d'`actuary`.
2. **`tests/couverture_ic_sigma_mw_imbrique_t8.R --niveau M1`** s'arrête à la tête : `tests/simulation_jm1_trapeze_t8.R:312` réserve la plage de graines de #610. Mesure d'`audit` ; les deux plages ont été relues par la session, le script n'a pas été relancé. Non vérifié : s'il se relance au commit de son relevé. À décider : issue, ou mineur écarté.

Repris du handoff précédent (`git show 49c47a4:docs/handoff.md`, § 3), inchangés :

3. #678 : accord sur les trois ajouts à son texte.
4. Exception (d) de la règle 9 : confirmation expresse.
5. Place du chantier d'archivage de la feuille de route et de `CONTEXT.md`.
6. #673 : « Fiches d'agents » à rendre obligatoire, puis `.github/ruleset-main.json` à mettre à jour.
7. Réglages de sécurité marqués « à vérifier » au README.
8. Branches à supprimer : `claude/regeneration-670` et `claude/sauvegarde-677`, toutes deux présentes (`git ls-remote`).

## 4. Renvois

- PR #739 : périmètre, SHA par issue, issue des audits, mineurs écartés, bilans du journal.
- Plan : `docs/revues/20261226-revue-version-4.0.0-2/architect-4-plan-etendu.md`, § 2.4 (C2-1) et § 4 (tri des mineurs) ; le détail de chaque mineur est dans le rapport `audit-<lot>-*.md` du même dossier.
- Feuille de route : 96e point (`d7c08f4`).
- Commits : `073e15d` (CV-33), `0ef5c0e` (#708), `c670d36` (#709), `2d4b386` (#710), `bb0ea32` (#711), `b6fd342` (#707), `29e0b57` et `7f3d1cc` (#736).

## 5. Skills, agents et workflows suggérés

- Session neuve : sonde de `audit`, `coder` et `architect` (`docs/agents/routage.md`, § 2), abonnement à la PR #739.
- `coder` pour les mineurs restants, `audit` léger ensuite, puis `audit` en `high` et `/code-review` pour la revue finale, `architect` (routine) pour la consignation.
- Grouper les push : chacun annule la CI en cours de la PR.
