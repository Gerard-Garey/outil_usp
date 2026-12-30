# Handoff — claude/graphiques-et-rapport (30 décembre 2026, fin de branche)

> *Rédigé par la session principale (IA).* État mesuré : tête `7afc1379` ; `R/engine.R` md5 `9749b19815fe09592c198cca7984298f`. Batteries complètes à `773a569f` (mêmes `R/`, `app.R` et `tests/` que la tête) : 6 169 assertions, 6 168 ok, 1 échec attendu (#735) ; `test_reproductibilite.R`, 7 cas conformes ; `concordance_doc_moteur.R --strict`, 0 écart. CI verte sur `7afc1379` (52848809838). PR #745.

## 1. Suite prévue

C2-5 est terminée : #686, #727, #728, #729 et #730 entrées, revue finale faite. Le mainteneur fusionne la PR #745 (commit de fusion).

**Première action après la fusion** : au bout de cinq minutes, vérifier que ces cinq issues sont fermées ; #736 reste ouverte. Consigner la fusion dans la feuille de route avec le premier commit de la branche suivante.

**Branche suivante** : C2-6, `claude/empreinte-et-textes`, #731, #733, #694, #732, #702 (`Refs` #736), sur demande du mainteneur. Plan : `docs/revues/20261226-revue-version-4.0.0-2/architect-4-plan-etendu.md`, § 2.9. C'est la dernière branche du plan à toucher `R/`. Elle comporte **un visa** (#732 : un refus devient un σ_USP) et des patchs de texte de références (#733, #694).

## 2. En cours, et pourquoi

Rien d'engagé. À savoir pour la suite :

- **Durée de la batterie** : une commande en arrière-plan s'arrête par défaut à 30 minutes. La batterie complète les dépasse dès que des agents travaillent en même temps : fixer un délai plus long (90 minutes ont suffi), et la lancer sur une copie figée (`git archive`).
- **Deux réalisations à la fois** : un `git worktree` détaché par agent, et un patch par issue appliqué par la session, évitent qu'une batterie voie un code en cours d'écriture.
- **Textes affichés** : confronter tout taux cité à `CONTEXT.md` (« _Avoid_ ») et aux ADR. « Environ un cas sur dix » avait passé deux consultations d'`actuary` alors que l'ADR 0014 l'exclut pour la dispersion-niveau de `premium_interieur` (`actuary-3`).
- **Règles d'impression** : `CSS_IMPRESSION_GRAPHES` et `JS_IMPRESSION_GRAPHES` (`R/display_helpers.R`) servent l'application et le rapport ; toute retouche se vérifie dans les deux.
- **Document** : rien n'a été touché ; les phrases à reprendre en C3 sont dans `audit-4-revue-finale.md`, § 6.
- **Veille réglementaire** : dernière le 30/12/2026 (PR #743) ; la prochaine, au plus tard le 30/01/2027, quel que soit l'état des branches (`CLAUDE.md`).
- **Sélectivité** (feuille de route, § 4, E-29/12) : seul un constat nouveau bloquant ou majeur se corrige.

## 3. En attente du mainteneur

1. **Fusion de la PR #745.**
2. **#673** : « Fiches d'agents » obligatoire sur `main`, puis `.github/ruleset-main.json`.
3. **Réglages de sécurité** marqués « à vérifier » au README.
4. Facultatif : un classeur `.xlsx` et un CSV d'un triangle d'au moins 16 années enregistrés par Excel, sans donnée réelle.
5. Facultatif, au poste : imprimer un rapport figé interactif depuis Firefox ou Edge ; seul Chromium a été mesuré.

Aucune issue proposée.

## 4. Renvois

- PR #745 : effets visibles, textes dictés, revue finale, mineurs écartés.
- Pièces : `docs/revues/20261230-c2-5-graphiques-et-rapport/README.md`.
- Commits : 5 m-1, `c19eab72` ; #686, `a9a2df5c` ; #729, `e4d380a0` et `9c74940c` ; #728, `17c9ebff` ; 6 m-1 et I m-3, `83642ff5` et `f6ce584b` ; #730, `7903387e` et `773a569f` ; #727, `6351201e`.
- Feuille de route : cent-septième point (§ 1).

## 5. Skills, agents et workflows suggérés

- Session neuve : sonde des fiches (`docs/agents/routage.md`, § 2).
- C2-6 : circuits et agents du plan, § 2.9 ; skill `verifier-reproductibilite` pour #732, #733 et #694.
