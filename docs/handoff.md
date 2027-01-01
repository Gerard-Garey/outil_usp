# Handoff — claude/revue-version-4.0.0-3 (1er janvier 2027, fin de branche, PR gardée en brouillon)

> *Rédigé par la session principale (IA).* État mesuré : tête `2111acee` ; `R/engine.R` md5 `3a07c6041b1b2d42bb4a5df9c7d5c098`, `app.R` md5 `8d6c1c0e7fa84ea9a87206e6809c851d`. Batteries passées sur cette tête : reproductibilité, 7 cas, 0 échec ; unitaires, 6 423 assertions, 0 échec, 1 échec attendu (#735) ; concordance stricte, 0 écart. CI de la tête : verte (53190289464). PR #748, en brouillon.

## 1. Suite prévue

Tout ce qui se fait sans le poste est fait. Il reste **Windows, puis la fusion** : le mainteneur a demandé que les essais au poste soient menés par cette prochaine session, **avant la fusion** (réponses du 01/01/2027).

**Première action**, au poste Windows, clone complet (`git fetch --unshallow` si besoin), branche `claude/revue-version-4.0.0-3` à jour :

1. **Essai** (CV-24), sans relevé formel : `Rscript tests/test_unitaires.R`.
2. **Batterie du gel**, arbre propre, au SHA de la tête : quatre fichiers de relevé, format et commandes au `README.md`, « Reproductibilité et tests » (point Windows) ; jugement par `Rscript tests/juger_batterie_windows.R <dossier>`, code 0, sans `--references` ni avertissement.
3. Depuis Git Bash : `Rscript tests/unitaires/test_garde_etiquettes.R` (#678).
4. À la même visite : contrôles 1 et 5 de #674, une pièce chacun.

Si l'essai est vert, la batterie du point 2 peut suivre aussitôt : elle le contient.

**Ensuite** : verser le relevé sous `docs/revues/`, réécrire ce handoff (dernier commit), puis « Sortir du brouillon » (`docs/agents/handoff.md`) : CI verte, sortie du brouillon, second passage vert, et le mainteneur fusionne. Après la fusion : fermetures #749 à #773 à vérifier, #677 à fermer à la main, PR d'étiquette `v4.1.0` (#678, ADR 0021).

**En cas d'échec sous Windows** : correction sur cette branche (circuit selon l'objet), revue sur son diff, batterie à refaire. Si `R/engine.R` change, voir la rubrique 2, calibration.

## 2. En cours, et pourquoi

- **Code gelé** : `R/`, `app.R`, `tests/` et `DESCRIPTION` n'ont pas bougé depuis `eed775d0`. Garde avant la sortie du brouillon : `git diff --quiet <SHA de la batterie> HEAD -- R app.R tests DESCRIPTION` rend 0.
- **Calibration #677** : relancée, versée, visée. Elle vaut tant que l'empreinte sans commentaires du moteur reste `421aee616f48324fb9137d369fb60dfb` ; sinon, rejeu du § 5.2 de `actuary-677-specification.md` contre le brut du 01/01/2027, jamais celui du 26/12.
- **Dates** : `\datedoc` et `\dateconsultation` sont au 1er janvier 2027, le PDF aussi. Si une correction touche le `.tex` un autre jour : nouveau PDF, `\datedoc`, et veille à refaire ce jour-là. Le document imprime « 1 janvier 2027 », sans « er » : les motifs du contrôle ne l'admettent pas, écarté.
- **Fichier de revue retiré** : l'état final est `docs/revues/20261231-revue-version-4.0.0-3/etat-final-revue-de-version.md`.
- **Message de l'étiquette** : sa matière est dans les critères de #678, dont le rang du numéro, tranché (« Garder 4.1.0 » malgré #771). Y ajouter #773, sans effet sur un résultat.
- **Conteneur cloud** : un redémarrage a coupé une tâche de fond le 01/01 ; lancer les mesures longues par tranches, avec leur branche de sauvegarde.

## 3. En attente du mainteneur

1. **Poste Windows** : rubrique 1.
2. **Branches distantes à supprimer** : `claude/regeneration-732`, `claude/regeneration-749`, `claude/regeneration-764`, et `claude/sauvegarde-677` (sorties versées ; suppression jugée acceptable par `actuary` une fois la CI verte).
3. **#673** : « Fiches d'agents » obligatoire sur `main`, puis `.github/ruleset-main.json`.
4. **Fusion** de la PR #748, après la sortie du brouillon ; elle vaut preuve des trois visas (#749, #764, #771).

Aucun visa en attente, aucune question ouverte sur les constats, aucune issue proposée non créée.

## 4. Renvois

- PR #748 : visas, escalades, textes dictés et leurs relecteurs, mineurs écartés, bilan du journal ; veille du 01/01/2027 en commentaire (aucun fait nouveau).
- #678 (gel, critères et message de l'étiquette), #677, #674.
- Commits de la session : `git log 49598091..2111acee` ; documentation `4ccc4d17` à `9b8472e9`, reprises `06db89aa` à `4375a7f3` et `a72e9737`, date de consultation `4ef459c7`, interface `eed775d0`, calibration `a5b03327`, PDF `65450a61`.
- Rapports : `docs/revues/20261231-revue-version-4.0.0-3/` (`docwriter-1` à `-4`, `actuary-12` à `-15`, `regulatory-5` à `-8`, `audit-9` et `-10`, `app-review-4` et `-5`, `architect-4`, `code-review-2`, `coder-8`) ; scripts sous `mesures/`.
- Décisions du mainteneur : feuille de route, § 4, lignes E-31/12 (CV-1) à E-01/01 ; état de la version, § 8.
- Prochaine veille réglementaire : jour d'un nouveau PDF, et le 30/01/2027.

## 5. Skills, agents et workflows suggérés

- Aucun agent si Windows est vert : versement du relevé, handoff, sortie du brouillon.
- En cas d'échec : sonde des fiches (`docs/agents/routage.md`, § 2), `coder`, puis `audit` ; skill `verifier-reproductibilite` si le moteur est touché ; skill `compiler-doc`, mode fin de branche, si le `.tex` change.
- Après la fusion : `architect`, point d'étape et section « Versions ».
