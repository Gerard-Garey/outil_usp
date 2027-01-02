#755 : les deux textes d'actuary sont posés dans l'aide de saisie d'`app.R`, et le fichier de tests passe. Rien n'est commité ni poussé, et je n'ai rien écrit dans le dépôt d'origine.

**Patch** : `/tmp/claude-0/s/133555905580/scratchpad/cod755/755.patch` (79 lignes). `git apply --check` passe sur `/home/user/outil_usp`.

**Changements**
- `app.R`, `output$aide_donnees` :
  - Réserve n° 2 : la phrase « Les montants C(i,j) sont nets […] (annexe XVII, D(2)(f) et (g)) ; l'outil ne le verifie pas. » suit « les cellules restantes sont laiss&eacute;es vides. ».
  - Séries : la phrase « Pour le risque de reserve 1, […] (annexe XVII, C(2)(c) et (d)) ; l'outil ne le verifie pas. » suit « C(1)(a)). » et précède « Le fichier d'echange est ».
- `tests/unitaires/test_application_partie_2.R` :
  - L'assertion #686 (méthode primes) inclut la phrase de la réserve n° 1 à sa place.
  - Nouvelle assertion en réserve n° 1 : phrase présente à sa place, aucune trace de `C(i,j)` ni de `D(2)(f)`.
  - Nouvelle assertion en réserve n° 2 : phrase présente à sa place, aucune trace de la phrase de la réserve n° 1 ni de `C(2)(c)`.
  - Le décompte attendu passe de 265 à 267, aux deux endroits.

L'aide des séries est un seul paragraphe pour les primes et la réserve n° 1. La phrase de la réserve n° 1 s'affiche donc aussi en méthode primes, où son début « Pour le risque de reserve 1 » en borne la portée, comme le veut la spécification. « Absente de l'autre » vaut entre le triangle et les séries, pas entre primes et réserve n° 1.

**Vérifications**
- `LC_ALL=C.UTF-8 Rscript tests/unitaires/test_application_partie_2.R`, code 0 (sortie : `/tmp/claude-0/s/133555905580/scratchpad/cod755/test_apres.txt`) :
  ```
  268 assertions : 268 ok, 0 echec(s), 0 echec(s) attendu(s), 0 succes inattendu(s)  (237.4 s)
  OK
  ```
  Les 268 sont les 267 assertions de l'application plus celle du décompte.
- Témoin négatif, mêmes tests sur l'`app.R` d'origine : code 1, `268 assertions : 265 ok, 3 echec(s)`. Les trois échecs sont #686 et les deux assertions #755 (`/tmp/claude-0/s/133555905580/scratchpad/cod755/test_temoin.txt`).
- `tests/concordance_doc_moteur.R` : `BILAN : 0 ecart(s)`.
- `R/engine.R` inchangé (md5 `628769146d46e15757a2a46365c1a0d4`). Aucun résultat ne change, donc pas de tableau avant / après.
- La batterie complète n'a pas été lancée, conformément à la consigne.

**Surface d'impact documentaire : aucune.**
- Aucune fiche, aucun décompte ni aucune fonction citée n'est touché.
- Le document écrit déjà que « nettes » s'entend au sens de B(2)(d), C(2)(c) et D(2)(f), et que l'outil ne le vérifie pas (vers l. 3176-3180). Une recherche de `aide_donnees` dans le `.tex` et le README ne rend rien.

**Commit proposé**
```
app: aide de saisie des réserves, montants nets de réassurance et de titrisation (Refs #755)

L'aide de saisie dit, pour la réserve n° 1 (annexe XVII, C(2)(c) et (d)) et pour
le triangle (D(2)(f) et (g)), que les montants sont nets et comprennent les
dépenses de gestion, et que l'outil ne le vérifie pas. Textes dictés par actuary.

Surface d'impact documentaire : aucune.

Co-Authored-By: Claude Sonnet 5.6 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01TA5STLuujiLoX6WBiV63MZ
```

**Restant avant commit, selon la spécification**
- `regulatory` relit les textes dictés en place.
- `app-review` juge la longueur de l'aide.
- La PR dit que les textes sont dictés et qui les a relus.

Je n'ai aucun doute nouveau à soumettre à `actuary`.

Le `git status` du dépôt d'origine montre un fichier non suivi, `docs/revues/20261231-revue-version-4.0.0-3/coder-2-scripts-de-mesure-762.md`. Il n'est pas de moi.
