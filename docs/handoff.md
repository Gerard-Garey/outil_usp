# Handoff : B6 fusionnée, la seconde revue de version est la suite (26/12/2026)

> *Rédigé par la session principale (IA), à la demande du mainteneur. Il remplace le commentaire 8078255188 (25/12, PR #684, B6), entièrement consommé. Versé en fichier parce qu'aucune PR de branche de travail n'était ouverte.*

## État

- `main` est à `78989c4`, commit de fusion de la PR #684 (B6), le 26/12 à 09:52 UTC ; sa CI est **verte**.
- **Aucune branche de travail n'est ouverte.** La branche `claude/handoff-b6`, qui porte ce fichier, n'en est pas une. Les six branches du plan de correction de la 4.0.0 (B1 à B6) sont fusionnées.
- #669, #670, #671, #672 (56 cases sur 56) et #685 sont fermées.
- `Version` 4.1.0, non étiquetée. `R/engine.R` au md5 `028bd6e01248871ea0463f594504b4e1`. Document en version 5.7, 497 pages.
- Restent ouvertes : #673 à #678, et #686.

## Ce que B6 a changé

- **σ_USP** : en XIV-1, une activité déclarée `"entierement"` soumise à péréquation donne un σ_USP au lieu d'un refus. À T = 8, sur jeux de test : 0,1019 en primes, 0,1062 en réserve n° 1, 0,0272 en réserve n° 2. C'est une lecture retenue par l'outil (ADR 0024).
- **Objet antérieur** : toujours refusé par les traces réglementaires, avec sa cause et la conduite à tenir (`CONTEXT.md`, « Objet antérieur »).
- **Pièces** : `docs/revues/20261225-b6-perequation/README.md`.

## Reste à faire, dans cet ordre

1. **Seconde revue de version**, `claude/revue-version-4.0.0-2`, **sur commande du mainteneur**. Suivre `docs/agents/revue-de-version.md` et sa fiche (`docs/feuille-de-route.md`, § 3, « Plan de correction de la version 4.0.0 ») :
   - fond ciblé sur B1 à B6 : départ de la version inchangé (`3dae8bb`), diff relu depuis la fusion de #644 ;
   - **audit complet du code** et de toute l'interface, par exception ;
   - Fable à proposer au mainteneur pour la relecture de fond.
2. **À l'ouverture**, point d'étape d'`architect` : consigner la fusion de B6 (la feuille de route s'arrête avant) et proposer le rattachement de #686.
3. **#677**, calibration complète, sur accord exprès du mainteneur : nombre de segments, et `claude/sauvegarde-677` ou poste. Environ 3,5 h d'horloge sur quatre processus, estimation non mesurée. Résultat attendu avant la seconde séance de la revue.
4. **#674** : tri des cinq contrôles manuels, à soumettre au mainteneur avant l'audit de la revue.
5. **#673** : une fois le réglage fait, exécuter le cas négatif sur la branche de la revue.
6. **#678**, seulement si cette revue clôt la version : gel, batterie sous Windows, puis étiquette après la fusion.
7. **Ensuite** : #676, première branche après l'étiquette ; #675, avant la remise.

## Points d'attention

- **Tableau de #670** : il ne vaut que pour le moteur au md5 ci-dessus. Après tout changement de `R/engine.R`, relancer `tests/tableau_perequation_entiere.R` (4 à 9 minutes) et vérifier qu'aucune ligne de résultat ne change.
- **Art. 149** : formulations proscrites dans `docs/revues/20261225-b6-perequation/regulatory-1-lecture-670.md`, § 2.3.
- **Veille du 26/12** (commentaire 8088791714 de la PR #684, avec le bilan du journal des agents) : rien de nouveau, mais l'avis de l'ACPR n'était pas consultable (HTTP 403). À relire à la prochaine veille.
- **Conteneur neuf** : installer `r-cran-shiny` et `r-cran-plotly`, sinon les tests d'application n'exercent rien. Sonder les fiches avant toute consultation (`docs/agents/routage.md`, § 2).
- **CI** : pousser pendant une exécution l'annule, et le job récapitulatif affiche alors un échec sans défaut réel.

## Au mainteneur

- **Visa de #670** : aucune reconfirmation trouvée dans les commentaires de la PR #684 ; une phrase sur cette PR en laisserait une trace indépendante des transcriptions de la session.
- **`claude/regeneration-670`** : à garder, elle seule contient le commit du tableau visé, `2d41b4a`.
- **`claude/perequation`** : fusionnée, elle existe encore sur le dépôt distant et peut être supprimée.
- **#673** : ajouter « Fiches d'agents » aux vérifications requises.
- **Avant #676** : trancher les cas de numérotation que l'ADR 0023 ne règle pas.
- **`\dateconsultation`** : à régler avec #678.
