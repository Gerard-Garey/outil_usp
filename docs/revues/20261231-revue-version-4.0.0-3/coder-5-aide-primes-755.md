Complément de #755 fait dans la copie (branche `claude/regeneration-749`, HEAD `673c8a98`). Rien n'est commité ni poussé, et `git status` du dépôt d'origine est vide.

**Patch** : `/tmp/claude-0/s/250433500012/scratchpad/cod755b/755b.patch` (md5 `5f75f2317d3ce2c1dd8ad6cde15c73c8`). `git apply --check` sur `/home/user/outil_usp` passe.

- **`app.R`** (`output$aide_donnees`, partie primes) : texte de `regulatory` posé tel quel entre « retenue par l'outil) » et le point. L'aide dit désormais « (annexe XVII, B(1)(a), lecture retenue par l'outil) ; y_t comprend les depenses de gestion des engagements (B(2)(f)). ».
- **`tests/unitaires/test_application_partie_2.R`** : l'assertion #686 inclut la nouvelle proposition, son libellé cite #755 et le commentaire au-dessus le signale. Rien d'autre n'a changé, et `R/engine.R` n'est pas touché (md5 `24daec703d0d5fb699e14cceff8c266b`).

**Sorties** de `LC_ALL=C.UTF-8 Rscript tests/unitaires/test_application_partie_2.R` :

Avec le nouvel `app.R` (code 0, `scratchpad/cod755b/apres.txt`) :
```
271 assertions : 271 ok, 0 echec(s), 0 echec(s) attendu(s), 0 succes inattendu(s)  (240.9 s)
OK
```

Avec l'`app.R` d'avant et le test adapté (code 1, `scratchpad/cod755b/avant.txt`) :
```
[ECHEC] Application : aide de saisie des methodes lognormales : [...] (#686) ; depenses de gestion comprises dans y_t en prime, B(2)(f) (#755)
        -> valeur obtenue : FALSE
271 assertions : 270 ok, 1 echec(s), 0 echec(s) attendu(s), 0 succes inattendu(s)  (244.5 s)
ECHEC
```
L'`app.R` modifié a ensuite été remis, et le `git diff` de la copie est identique au patch.

**Résultats modifiés** : aucun attendu, seul un texte d'aide change. Je n'ai lancé que ce fichier de tests, comme demandé : la batterie complète reste à passer avant le push (#759).

**Commit proposé** :
```
app: aide de saisie, y_t en prime comprend les dépenses de gestion (B(2)(f)) (Refs #755)

L'aide ne le disait que pour les réserves. Assertion #686 adaptée.
Surface d'impact documentaire : aucune.

Co-Authored-By: Claude Sonnet 5.6 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01TA5STLuujiLoX6WBiV63MZ
```
Pour la surface « aucune » : une recherche dans le `.tex` (aide de saisie, `aide_donnees`, panneau de saisie) ne trouve rien, et B(2)(f) y est déjà cité pour les primes (l. 6823).

**Pour `actuary`** : pas de doute statistique. Je n'ai pas relu l'annexe XVII, la référence B(2)(f) vient de `regulatory` (`regulatory-3-relecture-755.md`).
