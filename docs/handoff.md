# Handoff — claude/empreinte-et-textes (31 décembre 2026, fin de branche)

> *Rédigé par la session principale (IA).* État mesuré : tête `d91543cb` ; `R/engine.R` md5 `628769146d46e15757a2a46365c1a0d4`. CI verte sur `d91543cb` (52975141026). Batteries : non relancées en session, `R/`, `app.R`, `tests/` et `DESCRIPTION` étant inchangés depuis `fd0e6773`, dont la CI verte (52968453931) comprend les batteries unitaires et la reproductibilité. PR #746.

## 1. Suite prévue

C2-6 est terminée : revue finale conforme, sans correction de code. Reste la fusion de #746 par le mainteneur (commit de fusion).

**Première action après la fusion** : cinq minutes plus tard, vérifier que #731, #733, #694, #732 et #702 sont fermées (`CLAUDE.md`, « Git et GitHub »).

Ensuite, C3, `claude/textes-et-document`, dernière branche du plan de correction avant la troisième revue de la 4.0.0, **sur demande du mainteneur** : point d'étape d'`architect`, puis ouverture depuis `main`.

## 2. En cours, et pourquoi

Rien d'engagé. À savoir pour C3 :

- **C3 porte le document** : les phrases du `.tex` rendues fausses par C2-4, C2-5 et C2-6 sont listées sur sa ligne (feuille de route, § 3), dont « objet sérialisé » à l'index d'`engine_empreinte()`.
- **Relevé obligatoire** : tout commit qui change `R/engine.R` ou `R/display_helpers.R`, même un commentaire, verse un nouveau relevé de `tests/tableau_perequation_entiere.R` (environ dix minutes ; commande donnée par `test_fraicheur_preuves.R` en échec). C3 ne devrait pas toucher `R/`.
- **Paquets simulés** : `zoo`, `xts` et `bit64` le sont par `tests/outils_classes_simulees.R` ; la concordance avec les vrais paquets a été vérifiée une fois, à la main (`audit-6`).
- **plotly.js** : le paquet du conteneur sert la version 2.28.0, tout en déclarant 2.11.1 (`app-review-1-revue-finale.md`) ; pour mesurer sous 2.11.1, la substituer dans le navigateur.
- **Veille réglementaire** : dernière le 30/12/2026 (PR #743). C3 aura un PDF de fin de branche, donc une veille le jour même ; et, dans tous les cas, le 30/01/2027.

## 3. En attente du mainteneur

1. **Fusionner #746.**
2. **Supprimer la branche distante `claude/regeneration-732`** : refusé à la session ; son code est entré par `e74c134e`.
3. **Au gel (#678)** : l'exception de #732 à la compatibilité avec 4.0.0 (σ_USP corrigé, `xt` en `integer64` et `yt` décimale) laisse-t-elle le numéro à 4.1.0 ? `architect` recommande oui (ADR 0024, annotation du 31/12, points 4 et 5). Dire aussi quand la preuve de #702 cesse d'être exigée (`audit-7`, m-2).
4. **Facultatif** : « Test des suites sur ratios bruts » garde un motif faux à π̂ constant sans p exacte (`actuary-1`, § 6, a ; texte prêt). Écarté comme mineur.
5. **#673** : « Fiches d'agents » obligatoire sur `main`, puis `.github/ruleset-main.json`.
6. **Réglages de sécurité** marqués « à vérifier » au README.
7. Facultatif : un classeur `.xlsx` et un CSV d'un triangle d'au moins 16 années enregistrés par Excel, sans donnée réelle ; un rapport figé interactif imprimé depuis Firefox ou Edge.

Aucune issue proposée.

## 4. Renvois

- PR #746 : résultats modifiés et visa, textes dictés, mineurs écartés, bilan du journal.
- Pièces : `docs/revues/20261231-c2-6-empreinte-et-textes/README.md`, dont `audit-7-revue-finale.md` et `app-review-1-revue-finale.md`.
- Commits : #731, `4db46137` ; #733, `6d4b5679` ; #694, `5bdf406c` ; #732, `e74c134e` ; #702, `85093939`.
- Tableaux : `docs/tableaux/20261231-issue732-series-ts.md` (visé), `docs/tableaux/20261231-issue702-perequation-entiere.md`.
- Décisions : feuille de route, § 4, E-31/12 ; ADR 0009, 0023 et 0024, annotations du 31/12/2026.
- Feuille de route : cent-dixième point (§ 1).

## 5. Skills, agents et workflows suggérés

- Session neuve ou nouvelle branche : sonde des fiches (`docs/agents/routage.md`, § 2).
- Ouverture de C3 : `architect-approfondi` (plan détaillé), puis `architect` (consignation).
- C3 : `docwriter`, `actuary`, `regulatory`, puis skill `compiler-doc`.
