# Handoff — claude/filet-de-tests (28 décembre 2026, fin de branche)

> *Rédigé par la session principale (IA).* État mesuré : tête `a3ea582d` ; CI verte sur cette tête (trois lots unitaires, reproductibilité, concordance stricte, témoin openxlsx, compilation ; « PDF à jour » sauté : PR en brouillon ; lot 3 relancé une fois, runner bloqué sur l'installation de R avant tout test). Batteries complètes lancées aussi en session par `audit` sur `bd6136f2`, vertes ; depuis, hors `docs/`, seuls des fichiers de `tests/unitaires/` ont changé, tous relancés. `R/engine.R` identique à celui de `main`, md5 `1cf8d7af89edaeca9d6810890488e8f4`. PR #739.

## 1. Suite prévue

1. **Fusion de la PR #739 par le mainteneur.** Cinq minutes après : vérifier que #707 à #711 sont fermées ; #735 et #736 doivent rester ouvertes.
2. **C2-2**, `claude/p-values-et-lois`, quatrième des neuf branches du plan de correction : #716, #715, #712, #713, #714, et le mineur 3 m-4 de #736. Première action : ouverture par `architect` (routine), PR en brouillon. Première branche du plan qui change des résultats : trois visas du mainteneur, en une séance (#712, #713, #714) ; #715 : tableau validé par `actuary`.

## 2. En cours, et pourquoi

Rien d'engagé sur C2-1. À savoir pour la suite :

- **#677, relance au gel** : relever les md5 de `tests/outils_tests.R` et de `tests/taux_franchissement_reperes.R` sur le SHA de la relance, sans recopier la spécification. Ils ont changé dans `7f3d1cc8` par des commentaires seuls ; aucun contrôle exécuté ne compare ces valeurs (`audit`).
- **`docs/latex/CONVENTIONS.md`, § 5** : `controle_doc_nd.R --bloquant` rend aussi le code 2 pour une fiche de la partie III sans étendue lisible et pour un journal vide ou coupé (`c670d36e`). Phrase à compléter par `docwriter`, en C3 avec les autres textes.
- **`tests/tableau_levee_mw04.R` exige un historique complet** : dans un clone superficiel, comme celui d'une session cloud neuve, il refuse en code 1 (`git fetch --unshallow`).
- **L'échec attendu de CV-33** (#735) figure au bilan unitaire ; c'est normal jusqu'à la correction du profil en γ, où il faudra retirer la marque.

## 3. En attente du mainteneur

Sans effet sur la fusion de #739. Détail des deux premiers : PR #739, « Points à soumettre au mainteneur ».

1. **#612, trois p-values** changées sur les trapèzes d'essai 8 × 5 et 8 × 7, sans trace trouvée qu'elles aient été montrées au visa. σ_USP et verdicts inchangés. À décider : simple mention, ou avis d'`actuary`.
2. **`tests/couverture_ic_sigma_mw_imbrique_t8.R --niveau M1`** s'arrête sur son contrôle des plages de graines (constat d'`audit`, non relancé par la session). À décider : issue, ou mineur écarté.
3. **#678**, accord sur trois ajouts à son texte : (a) au gel, juger le relevé Windows dans un clone complet, sans `--references` et sans avertissement ; (b) la batterie unitaire fait partie du relevé jugé ; (c) lancer `Rscript tests/unitaires/test_garde_etiquettes.R` depuis Git Bash au poste.
4. **Exception (d) de la règle 9** (au gel, `docwriter` déplace la date des sources) : confirmation expresse.
5. **Place du chantier d'archivage** de la feuille de route et de `CONTEXT.md`. `architect` recommande : après la revue `-3` et l'étiquette 4.1.0, dans une branche à part.
6. **#673** : « Fiches d'agents » à rendre obligatoire sur `main`, puis `.github/ruleset-main.json` à mettre à jour.
7. **Réglages de sécurité** marqués « à vérifier » au README, non lisibles depuis une session cloud.
8. **Branches à supprimer** : `claude/regeneration-670` et `claude/sauvegarde-677`, toutes deux présentes (`git ls-remote`).

Aucune issue proposée.

## 4. Renvois

- PR #739 : périmètre, SHA par issue, audits, mineurs écartés, bilans du journal.
- Revue finale et relecture : `docs/revues/20261228-c2-1-filet-de-tests/`.
- Feuille de route : 97e point ; tableau des branches et des visas au § 3, fiche « Plan de correction, seconde revue de la version 4.0.0 ».
- Plan de C2-2 : `docs/revues/20261226-revue-version-4.0.0-2/architect-4-plan-etendu.md`, § 2.5 et § « Branche C2-2 ».
- Handoff précédent : `5038e4c5`, entièrement repris ici ou fait.

## 5. Skills, agents et workflows suggérés

- Session neuve : sonde des fiches (`docs/agents/routage.md`, § 2), abonnement à la PR en cours.
- C2-2 (circuit 1) : `actuary-approfondi`, `coder-approfondi` en `high`, `audit`, `app-review` pour l'aide de saisie, `docwriter` en `high`, puis PDF ; skill `verifier-reproductibilite` pour les tableaux et le point d'arrêt du visa.
- Toute correction de la PR #739 après ce handoff : revue sur son diff, puis handoff réécrit (`docs/agents/handoff.md`, « Sortir du brouillon »).
