## Objet

<!-- Ce que change cette PR. Une ligne de fermeture par issue du périmètre, jamais une liste sur une ligne ; « Refs » pour une issue qui reste ouverte. -->

Closes #

## Résultats modifiés

<!-- « Aucun », ou un tableau : grandeur / avant / après / explication. Pour chaque visa du mainteneur : issue, tableau, commit d'entrée, md5 entiers du moteur et du tableau, date. Cette rubrique, lue avant la fusion, est la trace du visa (CLAUDE.md, « Régime du visa du mainteneur »). -->

## Escalades, relances et arrêts

<!-- « Aucune », ou une ligne par escalade, relance ciblée ou arrêt (docs/agents/routage.md, § 7), et par emploi de coder-approfondi hors des cas d'office ou passage à l'effort high sur accord du mainteneur, et par appel de regulatory en effort high (§ 10) : fiche / modèle / critère déclenché / statut obtenu / suite. En revue de version : la réponse du mainteneur sur Fable (docs/agents/revue-de-version.md, étape 3). -->

## Constats mineurs écartés (ADR 0018)

<!-- « Aucun », ou une ligne par constat hors périmètre écarté sans issue : emplacement — constat en une phrase — agent, date — aucun critère. -->

## Contrôles

- [ ] Les tests passent : `Rscript tests/test_reproductibilite.R`
- [ ] Les tests unitaires passent : `Rscript tests/test_unitaires.R`
- [ ] Si des résultats changent volontairement : tableau avant / après (skill `verifier-reproductibilite`), références régénérées par la CI (`references.yml`, mode `regeneration`) ou patch chirurgical (`tests/patcher_reference.R`), écarts expliqués ci-dessus
- [ ] Aucun calcul quantitatif hors de `R/engine.R`
- [ ] Documentation LaTeX mise à jour selon `docs/latex/CONVENTIONS.md` ; si le `.tex` est modifié, commit de PDF de fin de branche fait après le dernier commit du `.tex` (ADR 0008 amendé)
- [ ] Circuit d'agents suivi (voir « Sous-agents » dans `CLAUDE.md`) : vérificateurs concernés conformes (`audit`, `app-review`, `regulatory`), validation `actuary` pour toute évolution méthodologique
- [ ] Changement de σ_USP ou d'un verdict : approuvé par le mainteneur
- [ ] Revue finale complète (règle 10) faite et ses rapports versés **avant** la sortie du brouillon
- [ ] Bilan du journal des agents (`bash .claude/outils/bilan_journal.sh`) collé dans la PR après chaque lot de consultations ; journal absent : modèle servi déclaré non vérifiable
- [ ] Affichage modifié (sans objet sinon) : mesure au navigateur faite avant la sortie du brouillon
- [ ] Revue de version (branche de revue de version ; sans objet ailleurs) : chaque constat de version porte la décision du mainteneur, état final de `docs/revue-de-version.md` versé dans `docs/revues/`, puis fichier retiré, avant le handoff
- [ ] Handoff à jour (branche de travail ; sans objet pour un correctif rapide ou une PR d'étiquette) : `bash .claude/outils/controle_handoff.sh origin/<branche>` au statut 0 sur le dernier commit poussé, sortie citée ici
- [ ] Aucun secret ni donnée d'exploitation (le dépôt est public)
