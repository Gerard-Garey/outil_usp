# Handoff — claude/lecture-des-fichiers (30 décembre 2026, fin de branche)

> *Rédigé par la session principale (IA).* État mesuré : tête `47ade68b` ; `R/engine.R` md5 `77ad0b9fa0117ac2f98664376a578135`. Batteries complètes par `audit` à `50ff728e` (mêmes `R/`, `app.R` et tests unitaires que la tête) : 6 037 assertions, 6 036 ok, 1 échec attendu (#735) ; `test_reproductibilite.R`, 7 cas à 0 ; `concordance_doc_moteur.R --strict`, 0 écart. CI : verte sur `47ade68b`. PR #743.

## 1. Suite prévue

C2-3 est terminée : #717 à #721 entrées et visées, document et PDF à jour. Le mainteneur fusionne la PR #743 (commit de fusion).

**Première action après la fusion** : au bout de cinq minutes, vérifier que #717 à #721 sont fermées ; #736 reste ouverte. Consigner la fusion dans la feuille de route avec le premier commit de la branche suivante.

**Branche suivante** : C2-4, `claude/saisie-et-etat`, #722 à #726, sur demande du mainteneur. Plan : `docs/revues/20261226-revue-version-4.0.0-2/architect-4-plan-etendu.md`, § 2.7. `R/engine.R` n'y est pas touché.

## 2. En cours, et pourquoi

Rien d'engagé. À savoir pour la suite :

- **Veille réglementaire** : faite le 30/12/2026 (commentaire de la PR #743). La page de la question 2580 répond HTTP 429 à `curl` ; l'agent `web-fetch` l'a lue. Pour l'Office des publications, interroger les numéros CELEX exacts (`"…"^^xsd:string`) : un filtre par préfixe n'aboutit pas en deux minutes.
- **Veille du 30/01/2027** : due à cette date, quel que soit l'état des branches (`CLAUDE.md`).
- **Sélectivité** (feuille de route, § 4, E-29/12) : seul un constat nouveau bloquant ou majeur se corrige ; un mineur a une ligne dans la PR.
- **Limites gardées, écrites au document** : colonne en plus au titre avec chiffre ou à case vide ; feuille de classeur sans relation valable, passée sans refus.
- **Excel non essayé** : aucun fichier enregistré par Excel n'était disponible.
- **Copies pour les agents** : `git clone`, jamais `cp -r` d'un worktree.

## 3. En attente du mainteneur

1. **Fusion de la PR #743.**
2. **Branches à supprimer** (présentes le 30/12) : `claude/regeneration-670`, `claude/regeneration-712`, `claude/sauvegarde-677` ; après la fusion, `claude/regeneration-717`.
3. **#673** : « Fiches d'agents » obligatoire sur `main`, puis `.github/ruleset-main.json`.
4. **Réglages de sécurité** marqués « à vérifier » au README.
5. Facultatif : un classeur `.xlsx` et un CSV d'un triangle d'au moins 16 années enregistrés par Excel, sans donnée réelle.

Aucune issue proposée.

## 4. Renvois

- PR #743 : résultats et visas, extensions de périmètre, textes dictés, revue finale, mineurs écartés, veille.
- Pièces : `docs/revues/20261229-c2-3-lecture-des-fichiers/README.md`.
- Derniers commits : seconde extension de #718, `d028dd34` ; document, `d3691eb6`, `23a04b31`, `bf1dd3bc` ; PDF, `47ade68b`.
- Feuille de route : cent-troisième point (§ 1) ; § 4, lignes E-29/12 et E-30/12.

## 5. Skills, agents et workflows suggérés

- Session neuve : sonde des fiches (`docs/agents/routage.md`, § 2).
- C2-4 : `coder-approfondi` pour les deux premières tâches (accord inclus dans le plan), `coder` pour le reste, `audit`, `app-review` sur Opus avec mesure au navigateur, `architect-approfondi` pour l'annotation de l'ADR 0009.
