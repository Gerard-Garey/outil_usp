# Handoff — claude/p-values-et-lois (28 décembre 2026, cours de branche)

> *Rédigé par la session principale (IA).* État mesuré : tête `14230276` ; CI de la tête à contrôler (celle de `8fd54697`, document compris, était en cours sans échec quand ce handoff a été poussé, ce qui l'annule) ; en session, compilation de contrôle, contrôles des fiches et concordance stricte verts ; CI verte sur chaque commit de code (`cb2c6103`, `2218ceee`, `ca790219`, `a7acd525`, `74543865`, `68a0e9ef`, `ab9661df`). `R/engine.R` md5 `72cb92b59a10ca68718f6bebde8f2174`. Batterie unitaire complète en session sur ce code : 5 756 assertions, 0 échec, 1 échec attendu (#735). PR #740, en brouillon.

## 1. Suite prévue

Réalisation de C2-2 terminée : cinq issues entrées, document écrit. Reste la fin de branche, dans cet ordre :

1. **Réponse du mainteneur** à la réserve du document (§ 3, point 1) ; si elle se corrige, un rappel borné de `docwriter`, relu sur son diff.
2. **Revue finale complète** de `git diff main...HEAD` : `audit` en `high`, `actuary-approfondi`, `app-review` sur Opus (`app.R` et `R/display_helpers.R` touchés), `/code-review`. Rapports versés.
3. **Mesure au navigateur** : aide de la marge d'équivalence ; graphique et note de la surface à volumes constants.
4. **Veille réglementaire** datée du jour du PDF, en commentaire de la PR.
5. **PDF**, commit seul (skill `compiler-doc`, mode fin de branche). `\datedoc` dit le 28 décembre 2026 : à corriger si le PDF se fait un autre jour.
6. Consignation par `architect` (routine), handoff de fin de branche, sortie du brouillon.

Ensuite : place de #741, puis C2-3 (`claude/lecture-des-fichiers`), qui demande cinq visas.

## 2. En cours, et pourquoi

Rien d'engagé. À savoir :

- **Visas** de #712, #713 et #714 donnés par le mainteneur le 28/12/2026, un par issue (feuille de route, § 4). Code et tableaux entrés identiques aux commits visés.
- **`tests/tableau_p_values_et_lois.R --issue 713`** rend `CONTROLES ECHEC` au moteur final : attendu, sa liste est fermée et #714 change en plus le libellé `loi` de Mann-Kendall (PR #740, « Résultats modifiés »). Les sections 715, 712 et 714 y rendent `CONTROLES OK`, lignes de résultat inchangées.
- **`fk_recalcul()`** : l'écriture indépendante du moteur est voulue. Y appeler `engine_aplatir_ex_aequo()` ôterait son sens au contrôle K-F3.
- **#677** : rejeu de 50 réplications identique au bit près au moteur `72cb92b5`. Il ne vaut pas relance : elle reste due au gel. Sa spécification (`actuary-677-specification.md`) cite d'anciens md5 du moteur et de `tests/calibration_mc_t8.R`, avec un ordre d'arrêt en cas d'écart (relevé de `coder`, non revérifié) : à mettre à jour avant.
- **Document** : une seule reprise de `docwriter` par vérification est admise ; elle est faite. Perfectible, sans réserve : `actuary-9`, « Perfectible ».
- **Reste de C2-1** : phrase de `docs/latex/CONVENTIONS.md`, § 5, à compléter en C3 (code 2 de `controle_doc_nd.R --bloquant`) ; les scripts de tableau exigent un historique complet (`git fetch --unshallow`).

## 3. En attente du mainteneur

1. **Document, fiche des suites sur ratios bruts, rubrique 5** : la parenthèse « vérifié par `test_regimes_p_exactes.R` » suit deux cas, mais ce fichier n'en vérifie qu'un ; l'autre (test inopérant) l'est dans `test_ex_aequo.R`. Mineur, sans effet sur un résultat. Corriger en citant les deux fichiers (recommandé), ou accepter tel quel.
2. **Place de #741** : `architect` propose un correctif rapide entre la fusion de C2-2 et l'ouverture de C2-3 ; à défaut, avec #676, après l'étiquette.
3. **Branches à supprimer** par le mainteneur (refusé à la session) : `claude/regeneration-670`, `claude/sauvegarde-677`, et `claude/regeneration-712`, entièrement entrée.
4. **#673** : « Fiches d'agents » obligatoire sur `main`, puis `.github/ruleset-main.json`.
5. **Réglages de sécurité** marqués « à vérifier » au README, non lisibles depuis une session cloud.

Aucune issue proposée.

## 4. Renvois

- PR #740 : résultats et visas, arrêts, textes dictés, mineurs écartés, bilan du journal.
- Pièces : `docs/revues/20261228-c2-2-p-values-et-lois/README.md`.
- Feuille de route : 99e point et lignes E-28/12 du § 4. Le document et sa validation n'y sont pas encore consignés.
- Document : `ff38d4dc` à `8fd54697`. ADR 0003 et `CONTEXT.md` : `258e808a`.
- Plan : `docs/revues/20261226-revue-version-4.0.0-2/architect-4-plan-etendu.md`, § 2.5 et § 2.6.
- Handoff précédent : `ae5c6f6a`, repris ici ou fait.

## 5. Skills, agents et workflows suggérés

- Session neuve : sonde des fiches (`docs/agents/routage.md`, § 2), abonnement à la PR #740.
- `compiler-doc` pour le PDF ; `docs/agents/handoff.md`, « Sortir du brouillon », pour la fin.
- Ne pas rappeler `coder` sans constat de la revue finale : le code est visé, et tout changement du moteur rouvre les visas selon la skill `verifier-reproductibilite`.
