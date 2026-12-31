# Handoff — claude/empreinte-et-textes (31 décembre 2026, cours de branche)

> *Rédigé par la session principale (IA).* État mesuré : tête `fd0e6773` ; `R/engine.R` md5 `628769146d46e15757a2a46365c1a0d4`. CI verte sur `fd0e6773` (52968453931), batteries unitaires et reproductibilité comprises. En session : batterie unitaire complète à `7dc0aed7` (mêmes `R/`, `app.R`), 6 316 assertions, 6 315 ok, 1 échec attendu (#735) ; à la tête, `test_fraicheur_preuves.R` (8 sur 8) et `concordance_doc_moteur.R --strict` (0 écart). PR #746, en brouillon.

## 1. Suite prévue

C2-6 : les cinq issues sont entrées (#731, #733, #694, #732, #702), l'ADR 0024 est annoté. Reste la fin de branche.

**Première action** : revue finale complète de `git diff main...HEAD` (règle 10), en une passe : `audit` en `high`, `app-review` sur Opus, `/code-review`. Le plan (§ 2.9) demande `app-review` pour le libellé de H4 et le rapport figé ; mesure au navigateur, plotly.js 2.11.1.

Ensuite : corrections groupées, rapports versés, handoff de fin de branche, `docs/agents/handoff.md`, « Sortir du brouillon ». Après la fusion : C3, `claude/textes-et-document`, sur demande du mainteneur.

## 2. En cours, et pourquoi

Rien d'engagé. À savoir :

- **Relevé obligatoire** : depuis #702, tout commit qui change `R/engine.R` ou `R/display_helpers.R`, même un commentaire, porte un nouveau relevé de `tests/tableau_perequation_entiere.R` (environ dix minutes, commande donnée par le test en échec). Grouper les corrections de la revue finale dans un seul commit.
- **Visa de #732** : il lie le md5 ci-dessus et les lignes de résultat du tableau visé. Si une correction change `R/engine.R`, refaire ce tableau dans un autre fichier (`tests/tableau_series_ts.R`, environ 130 s à trois processus) et comparer les lignes ; nouveau visa seulement si l'une change (skill `verifier-reproductibilite`).
- **Ne pas toucher au moteur pour un mineur** : les seize mineurs écartés sont dans la PR ; seul un bloquant ou un majeur se corrige (feuille de route, § 4, E-29/12).
- **Paquets simulés** : `zoo`, `xts` et `bit64` sont simulés par `tests/outils_classes_simulees.R`, faute de dépendance. La concordance avec les vrais paquets a été vérifiée à la main (`audit-6`) ; leur installation a disparu avec le conteneur (supposé).
- **Contrôle avec les vrais paquets, scripts** : ils étaient dans le répertoire temporaire de la session et ne sont pas versés ; les mesures sont dans les rapports.
- **Document** : non touché. Phrases à reprendre en C3 : feuille de route, § 3, ligne C3.
- **Veille réglementaire** : dernière le 30/12/2026 (PR #743) ; la prochaine au plus tard le 30/01/2027. C2-6 n'a pas de PDF, donc pas de veille due.

## 3. En attente du mainteneur

1. **Supprimer la branche distante `claude/regeneration-732`** : refusé à la session ; son code est entré par `e74c134e`.
2. **Au gel (#678)** : l'exception de #732 à la compatibilité avec 4.0.0 (σ_USP corrigé, `xt` en `integer64` et `yt` décimale) laisse-t-elle le numéro à 4.1.0 ? `architect` recommande oui (ADR 0024, annotation du 31/12, points 4 et 5).
3. **Facultatif** : « Test des suites sur ratios bruts » garde un motif faux à π̂ constant sans p exacte (`actuary-1`, § 6, a ; texte prêt). Écarté comme mineur ; à demander s'il doit entrer.
4. **#673** : « Fiches d'agents » obligatoire sur `main`, puis `.github/ruleset-main.json`.
5. **Réglages de sécurité** marqués « à vérifier » au README.
6. Facultatif : un classeur `.xlsx` et un CSV d'un triangle d'au moins 16 années enregistrés par Excel, sans donnée réelle ; un rapport figé interactif imprimé depuis Firefox ou Edge.

Aucune issue proposée.

## 4. Renvois

- PR #746 : résultats modifiés et visa, textes dictés, mineurs écartés, bilan du journal.
- Pièces : `docs/revues/20261231-c2-6-empreinte-et-textes/README.md`.
- Commits : #731, `4db46137` ; #733, `6d4b5679` ; #694, `5bdf406c` ; #732, `e74c134e` ; #702, `85093939`.
- Tableaux : `docs/tableaux/20261231-issue732-series-ts.md` (visé), `docs/tableaux/20261231-issue702-perequation-entiere.md`.
- Décisions : feuille de route, § 4, E-31/12 ; ADR 0009, 0023 et 0024, annotations du 31/12/2026.
- Feuille de route : cent-neuvième point (§ 1).

## 5. Skills, agents et workflows suggérés

- Session neuve : sonde des fiches (`docs/agents/routage.md`, § 2).
- Revue finale : `audit` (`effort: "high"`), `app-review` (`model: "opus"`), `/code-review`.
- Une correction du moteur : `coder-approfondi`, puis skill `verifier-reproductibilite`.
