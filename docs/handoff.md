# Handoff — claude/saisie-et-etat (30 décembre 2026, fin de branche)

> *Rédigé par la session principale (IA).* État mesuré : tête `860de1d8` ; `R/engine.R` md5 `77ad0b9fa0117ac2f98664376a578135`, inchangé sur la branche. Batteries complètes par `audit` à `d5f31b06` (mêmes `R/`, `app.R` et `tests/` que la tête) : 6 138 assertions, 6 137 ok, 1 échec attendu (#735) ; `test_reproductibilite.R`, 7 cas à 0 ; `concordance_doc_moteur.R --strict`, 0 écart. CI : verte sur `c70821b` ; la tête n'en diffère que par un chemin corrigé dans la feuille de route. PR #744.

## 1. Suite prévue

C2-4 est terminée : #722 à #726 entrées, revue finale conforme. Le mainteneur fusionne la PR #744 (commit de fusion).

**Première action après la fusion** : au bout de cinq minutes, vérifier que #722 à #726 sont fermées ; #736 reste ouverte. Consigner la fusion dans la feuille de route avec le premier commit de la branche suivante.

**Branche suivante** : C2-5, `claude/graphiques-et-rapport`, #686, #729, #728, #727, #730 (`Refs` #736), sur demande du mainteneur. Plan : `docs/revues/20261226-revue-version-4.0.0-2/architect-4-plan-etendu.md`, § 2.8.

## 2. En cours, et pourquoi

Rien d'engagé. À savoir pour la suite :

- **Batterie complète avant tout push de code** : `72e0027` (#725) a été poussé après les seuls tests de l'application, et sa CI est rouge ; `test_outdec.R` contrôle aussi `app.R`.
- **Tests de l'application** : un changement de méthode et un clic doivent partir dans deux `setInputs()` séparés, sinon le clic est refusé (#722). Toute nouvelle entrée de `run_engine()` se déclare dans `entrees_panneau()` (`app.R`) et `LIBELLES_ENTREES` (`R/display_helpers.R`).
- **Navigateur** : les scripts versés `scripts-app-review/` lancent l'application, jouent un scénario et arrêtent le serveur ; ils sont sans chemin de session et réutilisables en C2-5 (`graphiques.js`, `largeurs.js`). plotly.js 2.11.1, version du poste, s'obtient par npm.
- **Document** : rien n'a été touché ; les phrases à reprendre en C3 sont dans `audit-4-revue-finale.md`, § 6.
- **Veille réglementaire** : dernière le 30/12/2026 (PR #743) ; la prochaine, au plus tard le 30/01/2027, quel que soit l'état des branches (`CLAUDE.md`).
- **Sélectivité** (feuille de route, § 4, E-29/12) : seul un constat nouveau bloquant ou majeur se corrige.

## 3. En attente du mainteneur

1. **Fusion de la PR #744.**
2. **#673** : « Fiches d'agents » obligatoire sur `main`, puis `.github/ruleset-main.json`.
3. **Réglages de sécurité** marqués « à vérifier » au README.
4. Facultatif : un classeur `.xlsx` et un CSV d'un triangle d'au moins 16 années enregistrés par Excel, sans donnée réelle.

Aucune issue proposée. Les branches éphémères signalées au handoff précédent sont supprimées.

## 4. Renvois

- PR #744 : relevé avant et après, textes dictés, revue finale, mineurs écartés.
- Pièces : `docs/revues/20261230-c2-4-saisie-et-etat/README.md`.
- Commits : #722, `d70135c` et `c351605` ; #723, `54183fd` ; #724, `8cb4ec6` et `0c0932d` ; #725, `72e0027` et `c69c80e` ; #726, `d5f31b0`.
- Feuille de route : cent-cinquième point (§ 1).

## 5. Skills, agents et workflows suggérés

- Session neuve : sonde des fiches (`docs/agents/routage.md`, § 2).
- C2-5 : circuits et agents du plan, § 2.8 ; `app-review` sur Opus, avec mesure au navigateur.
