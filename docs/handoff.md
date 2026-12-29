# Handoff — claude/p-values-et-lois (29 décembre 2026, fin de branche)

> *Rédigé par la session principale (IA).* État mesuré : tête `1a905a1b` ; CI de cette tête verte (29/12/2026) ; `R/engine.R` md5 `72cb92b59a10ca68718f6bebde8f2174`, inchangé depuis `ab9661df`. Batteries complètes par `audit` à `3346e271` : 5 763 assertions, 0 échec, 1 échec attendu (#735), références au seuil 0. Concordance stricte et contrôle des fiches verts sur le `.tex` final (`3e544991`). PR #740.

## 1. Suite prévue

C2-2 est terminée. La fusion de #740 revient au mainteneur. Ensuite :

1. **Cinq minutes après la fusion** : vérifier que #712, #713, #714, #715 et #716 sont fermées ; #736 reste ouverte. Consigner la fusion au § 6 de la feuille de route.
2. **#741** : selon la réponse du mainteneur (§ 3), correctif rapide avant C2-3.
3. **C2-3**, `claude/lecture-des-fichiers` (#717 à #721, `Refs` #736) : ouverture sur accord du mainteneur ; cinq visas à prévoir. Plan : `docs/revues/20261226-revue-version-4.0.0-2/architect-4-plan-etendu.md`.

## 2. En cours, et pourquoi

Rien d'engagé. À savoir pour la suite :

- **#677** : la relance complète reste due au gel. Sa spécification (`actuary-677-specification.md`) cite d'anciens md5 du moteur et de `tests/calibration_mc_t8.R`, avec un ordre d'arrêt en cas d'écart (relevé de `coder`, supposé, non revérifié) : à mettre à jour avant.
- **Fiche `fiche:suites-wald-wolfowitz`** : 10 489 caractères sur 10 500. Tout ajout de plus de 11 caractères la met en violation.
- **`fk_recalcul()`** : son écriture indépendante du moteur est voulue ; y appeler `engine_aplatir_ex_aequo()` ôterait son sens au contrôle K-F3.
- **`tests/tableau_p_values_et_lois.R --issue 713`** : `CONTROLES ECHEC` au moteur final est attendu ; l'en-tête du script dit comment rejouer la section.
- **Reste de C2-1** : phrase de `docs/latex/CONVENTIONS.md`, § 5, à compléter en C3 (code 2 de `controle_doc_nd.R --bloquant`) ; les scripts de tableau exigent un historique complet (`git fetch --unshallow`).
- **Avis de l'ACPR** : HTTP 403 depuis la session les 28 et 29/12 ; dernier relevé le 27/12. À relire à la prochaine veille.

## 3. En attente du mainteneur

1. **Fusionner #740** (commit de fusion).
2. **Place de #741** : `architect` propose un correctif rapide entre cette fusion et l'ouverture de C2-3 ; à défaut, avec #676, après l'étiquette.
3. **Ouverture de C2-3.**
4. **Branches à supprimer** (refusé à la session) : `claude/regeneration-670` et `claude/sauvegarde-677` ; `claude/regeneration-712` une fois #740 fusionnée.
5. **#673** : « Fiches d'agents » obligatoire sur `main`, puis `.github/ruleset-main.json`.
6. **Réglages de sécurité** marqués « à vérifier » au README, non lisibles depuis une session cloud.

Aucune issue proposée.

## 4. Renvois

- PR #740 : résultats et visas, revue finale, reprises du document, textes dictés, mineurs écartés. Veille : commentaires 8165758389 et 8181266030.
- Pièces : `docs/revues/20261228-c2-2-p-values-et-lois/README.md`.
- Feuille de route : centième point (§ 1) ; § 4, lignes E-28/12 et E-29/12.
- Correction du script de tableau : `9bf0f1bd`. Document : `ff38d4dc` à `8fd54697`, puis `3e544991`. PDF : `1a905a1b`.

## 5. Skills, agents et workflows suggérés

- Session neuve : sonde des fiches (`docs/agents/routage.md`, § 2).
- `architect` (routine) pour consigner la fusion et ouvrir C2-3, premier commit `docs:` de la branche.
- #741 : `coder`, puis `audit`.
- C2-3 change des lectures en refus, ou l'inverse : skill `verifier-reproductibilite` et point d'arrêt du visa avant tout commit de code.
