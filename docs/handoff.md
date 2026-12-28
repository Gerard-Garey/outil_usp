# Handoff — claude/p-values-et-lois (28 décembre 2026, cours de branche)

> *Rédigé par la session principale (IA).* État mesuré : tête `76409526` ; CI verte sur `a7acd525`, dernier commit de code (depuis, `docs/` seul), mais incomplète sur `1ac433d3` : lot 2 bloqué sur l'installation de R, avant tout test (même incident de runner que sur C2-1) ; CI de la tête à contrôler. Batteries du code en attente de visa (`claude/regeneration-712`, `30f5f9e6`), en session : 74 fichiers unitaires, 5 756 assertions, 0 échec, 1 échec attendu (#735) ; reproductibilité, références au seuil 0 et concordance stricte vertes. PR #740, en brouillon.

## 1. Suite prévue

1. **Séance de visa** : #712, #713 et #714, une réponse exprès par issue (§ 3). Aucun visa n'est donné à ce jour. Jusque-là, aucun commit sur `R/`, `app.R` ni `tests/` de la branche de travail.
2. **Entrée des commits visés**, un par un, CI verte entre deux : skill `verifier-reproductibilite`, « Résultat changé sans régénération », points 3 et 4, puis « Visas groupés », points 6 et 7. SHA au § 2. Retirer du message la ligne « Visa du mainteneur attendu… » et y mettre la date du visa.
3. **Annotation de l'ADR 0003** par `architect-approfondi`, et `CONTEXT.md`, « Test sans p-value retenue » : ce régime n'y connaît que Cox-Stuart ; #713 y ajoute les suites avec ex aequo à la médiane.
4. **Document** : `docwriter` en `high`, un commit par issue, puis relecture des textes dictés par une autre consultation, et validation d'`actuary-approfondi`.
5. **Rejeu de 50 réplications de #677** (plan, § 2.5, « Alerte précoce ») : aucune différence attendue ; un écart arrête la branche.
6. Revue finale (`audit` en `high`, `actuary-approfondi`, `app-review` sur Opus, `/code-review`), mesure au navigateur (aide de la marge, surface à volumes constants), veille réglementaire du jour, PDF, handoff de fin de branche.

## 2. En cours, et pourquoi

- **Entrées** : #716 (`cb2c6103`, `2218ceee`) ; #715 et le mineur 3 m-4 de #736 (`ca790219`, `a7acd525`), tableau visé par `actuary`.
- **En attente de visa**, sur `claude/regeneration-712`, partie de `a7acd525` :

  | Issue | Commit | Moteur (md5) | Tableau (md5) |
  |---|---|---|---|
  | #712 | `5ecc3cb4` | `02e2ce09e28691a7ab8b0787c1ce5695` | `35dbec7585b0712786907e9335b607a2` |
  | #713 | `516bdd8f` | `15794301c584db13f8d3a7d2b81ef8df` | `fc035ab436b288f39eaafab6bea67253` |
  | #714 | `30f5f9e6` | `72cb92b59a10ca68718f6bebde8f2174` | `0aa9dcd91efe477be698b214f85eb8ed` |

- **Tableaux rejoués au moteur final** : #712 identique. #713 : dans chaque jeu à ex aequo, une ligne changée de plus, le libellé `loi` de Mann-Kendall (effet de #714), sans p ni verdict (vérifié sur quatre jeux). Le script rend alors `CONTROLES ECHEC`, sa liste étant fermée : attendu, y compris au point 7 des visas groupés. À montrer en séance.
- **`fk_recalcul()`** : l'écriture indépendante du moteur est voulue. Y appeler `engine_aplatir_ex_aequo()` ôterait son sens au contrôle K-F3.
- **#677, relance au gel** : la spécification (`actuary-677-specification.md`) cite d'anciens md5 du moteur et de `tests/calibration_mc_t8.R`, que #712 change, avec un ordre d'arrêt en cas d'écart (relevé de `coder`, non revérifié). À mettre à jour avant la relance.
- **Passages dictés du document**, dans `docs/revues/20261228-c2-2-p-values-et-lois/` : #715, `actuary-1` (B à E) et `actuary-2` (A) ; #712, `actuary-5` (A à E) ; #713 et #714, `actuary-6` (D1 à D19). Les versions antérieures ne valent plus.
- **Reste de C2-1** : phrase de `docs/latex/CONVENTIONS.md`, § 5, à compléter en C3 (code 2 de `controle_doc_nd.R --bloquant`) ; l'échec attendu de #735 reste normal ; `tests/tableau_levee_mw04.R` et les tableaux de cette branche exigent un historique complet (`git fetch --unshallow`).

## 3. En attente du mainteneur

**Visas**, σ_USP inchangé partout ; avis d'`actuary` favorable aux trois ; textes de séance : `actuary-4` (§ 5) et `actuary-6` (§ 5).

1. **#712**, égalités comptées à 1e-12 près : coin 7 × 7, p 0,042 → 0,050, `ECHEC` → `ALERTE`.
2. **#713**, suites avec ex aequo à la médiane : `ALERTE` → `INFO` à T = 8, où elle était infondée ; à partir de T = 9, un verdict perdu pouvait être fondé (`ECHEC` → `INFO` dans l'exemple à T = 12) ; à π̂ constant, un `ECHEC` exact subsiste mais ne compte plus dans la p globale (0,025 → 0,320).
3. **#714**, Mann-Kendall exact de 13 à 49 années : verdicts changés dans les deux sens près d'un seuil ; rien à T = 8.

**Points antérieurs, sans changement** :

4. #612, trois p-values changées sans trace au visa : simple mention, ou avis d'`actuary` (PR #739).
5. `tests/couverture_ic_sigma_mw_imbrique_t8.R --niveau M1`, arrêté sur son contrôle des graines : issue, ou mineur écarté (PR #739).
6. #678, trois ajouts à son texte : (a) relevé Windows jugé dans un clone complet, sans `--references` ni avertissement ; (b) batterie unitaire comprise dans le relevé jugé ; (c) `Rscript tests/unitaires/test_garde_etiquettes.R` lancé depuis Git Bash au poste.
7. Exception (d) de la règle 9 (au gel, `docwriter` déplace la date des sources) : confirmation expresse.
8. Archivage de la feuille de route et de `CONTEXT.md` : `architect` recommande après la revue `-3` et l'étiquette 4.1.0.
9. #673 : « Fiches d'agents » obligatoire sur `main`, puis `.github/ruleset-main.json`.
10. Réglages de sécurité marqués « à vérifier » au README.
11. Branches à supprimer : `claude/regeneration-670` et `claude/sauvegarde-677`.

Aucune issue proposée.

## 4. Renvois

- PR #740 : résultats modifiés, arrêts, mineurs écartés, bilan du journal.
- Pièces : `docs/revues/20261228-c2-2-p-values-et-lois/README.md`.
- Tableaux en attente : même dossier, sur `claude/regeneration-712`.
- Plan : `docs/revues/20261226-revue-version-4.0.0-2/architect-4-plan-etendu.md`, § 2.5.
- Feuille de route : 98e point (ouverture) ; la réalisation n'y est pas encore consignée.
- Handoff précédent : `45ad8421`, repris ici ou fait.

## 5. Skills, agents et workflows suggérés

- Session neuve : sonde des fiches (`docs/agents/routage.md`, § 2), abonnement à la PR #740.
- Skill `verifier-reproductibilite` pour l'entrée des commits visés ; `compiler-doc` pour le `.tex` et le PDF.
- `architect` (routine) pour consigner les visas (§ 4 de la feuille de route) et la réalisation.
