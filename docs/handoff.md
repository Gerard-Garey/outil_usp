# Handoff — claude/revue-version-4.0.0-3 (31 décembre 2026, cours de branche)

> *Rédigé par la session principale (IA).* État mesuré : tête `3142eee1` ; `R/engine.R` md5 `628769146d46e15757a2a46365c1a0d4`. Batteries non relancées : `R/`, `app.R`, `tests/`, `DESCRIPTION`, le `.tex` et `docs/tableaux/` sont identiques à `main` `f6c08ce5` (`git diff --quiet`), dont la CI est verte (53009607300). CI de la tête : verte (53023415151). PR #748, en brouillon.

## 1. Suite prévue

Troisième revue de la version 4.0.0, **étape 5, première séance, en cours** (`docs/agents/revue-de-version.md`). Tout l'état est dans `docs/revue-de-version.md` : périmètre, 203 décisions, 16 constats, 47 mineurs.

**Première action** : reprendre la séance à **CV-6**. Fiches en rubrique 3 ; une question par constat, quatre au plus par tour ; puis les mineurs (rubrique 4) en une seule question. Noter chaque décision dès qu'elle est prise, avec un commit après chaque tour.

Ensuite :

1. « Seuil » : trois défauts comptés (CV-1 à CV-3), quatre corrections retenues ou plus selon la suite. Au-delà de dix **corrections retenues**, le signaler au mainteneur à la fin de la séance et lui demander s'il veut un plan de correction.
2. Étape 6 : une issue par correction retenue (la décision de séance vaut accord), code et règles seulement ; le document et les ADR attendent l'étape 9.
3. Étape 7 : audit du diff `4c5423d2..`, plus les fiches d'agents et les skills `audit-main-gpt` et `periode-gpt` en entier.

## 2. En cours, et pourquoi

- **CV-1 (lignes et colonnes masquées, refus décidé)** est la seule correction qui change un résultat : circuit 1, code sur `claude/regeneration-<issue>`, tableau avant / après, visa avant tout commit sur la branche de travail. Règle proposée et limites : `actuary-3b-relecture-complement.md`. Point ouvert : borner le refus aux colonnes lues suppose que le lecteur transmette les colonnes masquées, comme `feuille_lue` ; à soumettre à `architect` avant `coder-approfondi`. Le commit du moteur porte un nouveau relevé de `tests/tableau_perequation_entiere.R` (environ dix minutes).
- **#677 ne remesure que les primes (J1 et J2)**, pas la réserve n° 2 : la correction de CV-3 ne peut donc pas l'attendre.
- **CV-16** a été ajouté par la session, sur une question d'`architect` : le script échoue bien (rejoué) ; le second script cité n'a pas été essayé, et la cause est supposée.
- **CSV sous `docs/revues/`** : un test lit tous ceux qui y sont versés ; un CSV fautif ferait échouer la batterie. N'en verser aucun sans l'essayer.
- **Copies de travail des agents** : `git clone` dans le scratchpad, jamais `cp -r` ni `git worktree` (CV-13, non tranché).
- **À reporter à l'étape 9** : `docs/revue-de-version.md`, rubrique 1 (ADR 0023, point 7 de l'annotation du 31/12 ; CI de `main`).
- **Identifiants de modèle** : le bilan du journal en contient ; les remplacer par le nom de famille avant de le coller dans la PR.

## 3. En attente du mainteneur

1. **CV-6 à CV-16**, puis le sort des 47 mineurs.
2. **Branche `claude/regeneration-732`** : ne pas la supprimer avant la décision sur CV-15 ; elle porte le seul commit visé encore présent (`7dc0aed7`).
3. **#673** : « Fiches d'agents » obligatoire sur `main`, puis `.github/ruleset-main.json`.
4. **Réglages de sécurité** marqués « à vérifier » au README.
5. Facultatif, lié à CV-6 : classeurs enregistrés par Excel (séries, triangle, feuille filtrée) et CSV d'un triangle d'au moins 16 années, sans donnée réelle ; un rapport figé interactif imprimé depuis Firefox ou Edge.

D'ici à la correction de CV-1, pour tout calcul du dossier : afficher ou supprimer les lignes et colonnes masquées avant l'import, et vérifier le nombre d'années lues.

## 4. Renvois

- PR #748 : réponses du mainteneur, consultations, bilan du journal.
- Rapports, briefs et mesures : `docs/revues/20261231-revue-version-4.0.0-3/`.
- Décisions du mainteneur du 31/12/2026 : `docs/revue-de-version.md`, rubriques 1 et 3 ; feuille de route, § 4, pour les trois de l'ouverture ; les autres y vont à l'étape 9.
- Règle « un seul report » : ADR 0023, annotation du 31/12/2026, et `docs/agents/revue-de-version.md`.
- Gel : #678 (à compléter, CV-2), #677, #674.
- Veille réglementaire : faite le 31/12/2026 (PR #747) ; prochaine le 30/01/2027, ou au PDF de fin de branche.

## 5. Skills, agents et workflows suggérés

- Session neuve : sonde des fiches (`docs/agents/routage.md`, § 2) avant toute consultation.
- Fable est accepté pour les consultations complémentaires de la relecture de fond, relances comprises, hors plafond ; `regulatory` reste sur Opus.
- CV-1 : `actuary-approfondi` (spécification), `architect` (place de la règle), `coder-approfondi` en `high`, `audit`, puis skill `verifier-reproductibilite`.
- Étape 7 : `audit` en `xhigh` et `app-review`, tous deux sur Opus ; `/code-review` sur le diff des corrections.
