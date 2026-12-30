# Aide de l'onglet Personnalisation (#724) : relecture en place

> *Rédigé par l'agent actuary-approfondi (IA), 30/12/2026.* Compte rendu versé tel quel par la session.

**Verdict : accepté.** Les deux passages dictés restent tels quels dans `/tmp/claude-0/s/640476571211/scratchpad/c724/app.R` (l. 847-851). Je ne propose aucune correction.

**Lecture en contexte (l. 839-854).** L'aide se suit sans contradiction :
- Elle vise la seule méthode lognormale et nomme cinq tests, repris en lignes à part sur ratios bruts.
- Elle distingue deux cas exclusifs et exhaustifs, π_t estimé constant ou variable.
- « Qu'elle porte ou non un verdict » évite de laisser croire que l'homologue conclut toujours. « Éventuel » évite de promettre un verdict à chaque ligne sur ratios bruts.

**Vérifié dans le code et la documentation** (`R/engine.R`, md5 77ad0b9f…, identique à celui de `/home/user/outil_usp`)
- **Régime :** `usp_regime()` pose `pi_constant` pour δ̂ au bord haut ou pour des volumes constants. Le bord δ̂ = 0 n'y entre pas. La parenthèse de l'aide, « bord 1, ou volumes constants », est donc juste.
- **Règle R15 :** à π_t constant, les cinq lignes passent en `diagnostic` et `add()` met la p retenue à NA. `txt_r15()` écrit « la ligne "…" fait foi. », même terme que l'aide.
- **p-value à π_t variable :** `usp_runsr_p_exacte()` rend NA et aucune des cinq lignes ne fournit de p non simulée. Seule la p de Monte-Carlo peut être retenue ; si elle manque, il n'y a pas de verdict.
- **Documentation :** `docs/latex/doc_tests_usp.tex`, l. 8381-8385, dit que « fait foi » s'entend du type et du verdict de la ligne homologue, « qui peut n'avoir elle-même aucun verdict ». Les lignes 8396-8397 donnent la p de Monte-Carlo à π̂_t variable. L'aide concorde avec les deux.

**Mesuré** : `run_engine()`, `premium`, segment II-1, T = 8, B = 999, graine par défaut, `LC_ALL=C.UTF-8`.

| Cas | π_t constant | 5 lignes sur ratios bruts | Homologues sur z_t |
|---|---|---|---|
| δ̂ = 1 (`donnees_ln.csv`), α = 0,10 | oui | diagnostic, INFO, p retenue NA | 5 tests, OK |
| δ̂ = 1, α = 0,05 | oui | idem | **suites : diagnostic, INFO, sans p retenue** ; 4 autres OK |
| Volumes constants | oui | idem | 5 tests, OK |
| δ̂ = 0,664 (`donnees_ln_interieur.csv`), α = 0,10 | non | 5 tests, p retenue = p de Monte-Carlo | 5 tests, OK |
| δ̂ = 0,664, α = 0,05 | non | 4 tests, p de Monte-Carlo ; **suites : test inopérant, INFO, sans p retenue** | suites sans verdict, 4 autres OK |
| δ̂ = 0, volumes variables (jeu construit) | non | 5 tests, p retenue = p de Monte-Carlo | 5 tests, OK |

- À δ̂ = 1 et α = 0,05, la ligne homologue des suites n'a pas de verdict : « ou non » est nécessaire.
- À δ̂ intérieur et α = 0,05, la ligne des suites sur ratios bruts est inopérante : « éventuel » est nécessaire.
- À π_t constant, la p exacte des suites sur ratios bruts est calculée (0,7429 à δ̂ = 1) sans être retenue. « Sans verdict ni p-value retenue » est donc exact.
- La phrase R15 est présente sur les cinq lignes à δ̂ = 1 (α = 0,05) et à volumes constants. L'homologue qu'elle nomme existe chaque fois dans la table. La phrase est absente à δ̂ intérieur.

**Reste de l'aide, non dicté :** « lignes sur ratios bruts retirées » par défaut est exact. `selection_defaut()` ne garde que les bases `commun` et `z`, et j'ai mesuré 0 ligne sur ratios bruts gardée dans tous les cas.

**Retour**
- **Statut :** complet.
- **Résultat :** les deux passages sont acceptés sans changement.
- **Preuves :** ci-dessus. Je n'ai pas mesuré la bande de tolérance (δ̂ à moins de 1e-6 de 1) ni l'absence de la p de Monte-Carlo ; pour ces cas, la conclusion vient de la seule lecture du code. Je n'ai pas regardé l'aide rendue dans un navigateur.
- **Informations manquantes :** aucune.
- **Décisions non résolues :** aucune.
- **Critères déclenchés :** aucun.
- **Constats hors périmètre :** aucun.
- **Prochaine action :** garder le texte tel quel et noter dans la PR qu'il est dicté et relu par cette consultation (règle 9).

Aucun fichier du dépôt n'a été modifié ; mes deux scripts temporaires sont supprimés.
