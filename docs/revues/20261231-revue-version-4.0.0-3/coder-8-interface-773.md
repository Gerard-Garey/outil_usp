#773 est implémentée dans le clone `/tmp/claude-0/s/250433500012/scratchpad/clone-coder` (tête `e7af61bd46fd36c9ea85994a3e0cf9c27e82f0b2`). Rien n'est commité ni poussé, et `R/` n'est pas touché.

**Patch** : `/tmp/claude-0/s/250433500012/scratchpad/773.patch`, md5 `056656228aaec8dc42072a0cce8d175a` (`git diff --binary`, aucun fichier nouveau).

| Fichier | md5 | Lignes |
|---|---|---|
| `app.R` | `8d6c1c0e7fa84ea9a87206e6809c851d` | +13 / -6 |
| `tests/unitaires/test_application.R` | `b46e233f19945fa529050c16bae1016b` | +6 (en-tête seul) |
| `tests/unitaires/test_application_partie_2.R` | `876d8cb7b539206de1f8c0112e6c7606` | +98 / -4 |
| `R/engine.R` (inchangé) | `3a07c6041b1b2d42bb4a5df9c7d5c098` | |
| `R/display_helpers.R` (inchangé) | `adba1724b409b68037fb8b51d631774a` | |

**Changements dans `app.R`**
- `refuser_import()` reprend `statut_import()$avertissements`, ceux du dernier import accepté de la même famille. Un second refus les garde ; un import accepté ou une réinitialisation les remplace ou les efface.
- `statut_ui()` titre ces avertissements « Avertissements sur les donnees conservees : » sur un refus (boîte rouge). Sans ce titre, ils semblaient porter sur le fichier refusé. Le titre « Avertissements : » des succès est inchangé. Ce libellé est de moi.
- `helpText(HTML(AIDE_VIRGULE))` est ajouté sous le champ « sigma standard », avec la même constante que sous les grilles.
- Le démarrage n'a demandé aucun changement : son statut survit déjà au refus, et le refus ne répète pas l'information.

**Vérifications** (`LC_ALL=C.UTF-8`, un processus R à la fois)
- `Rscript tests/unitaires/test_application_partie_2.R` avec la correction : `282 assertions : 282 ok, 0 echec(s)`, code 0. Le fichier a 10 assertions nouvelles (total attendu 271 porté à 281).
- Même commande avec `app.R` remis à la tête (md5 `1ac975a33364d9043f58f3a8b2d4d50d`) : `277 ok, 5 echec(s)`, code 1. Les 5 échecs sont :
  - import sans colonne `t` puis refus ;
  - second refus ;
  - retour aux séries ;
  - triangle avec deux refus ;
  - aide sous sigma standard.
- Les 5 autres assertions nouvelles passent aussi sans la correction. Ce sont des gardes de non-régression : pas de fuite entre familles, effacement par import accepté, effacement par réinitialisation (séries et triangle), démarrage.
- `Rscript tests/unitaires/test_application.R` : `199 assertions : 199 ok`, code 0.
- Chargement du moteur : « moteur charge ».
- `Rscript tests/concordance_doc_moteur.R --strict` : `BILAN : 0 ecart(s)`, code 0.
- La batterie complète n'a pas été lancée, comme demandé ; elle reste due avant le push.
- Aucun contrôle dans un vrai navigateur : l'écran n'est vérifié que par `testServer` et le HTML de l'interface. `app.R` étant touché, le déclencheur `app-review` s'applique.
- Aucun résultat ne change, donc pas de tableau avant / après. Aucun relevé de péréquation n'est dû (`engine.R` et `display_helpers.R` inchangés).

**Message de commit proposé**

```
app: avertissements de lecture gardés après un import refusé, aide sur la virgule sous sigma standard

Au refus d'un import, le motif s'affiche et les avertissements de lecture du
dernier import accepté de la même famille (séries ou triangle) restent
dessous, sous le titre « Avertissements sur les donnees conservees » ; un
import accepté ou une réinitialisation les remplace ou les efface. L'aide sur
la virgule décimale (AIDE_VIRGULE, #772) est reprise sous le champ sigma
standard saisi à la main. Aucun calcul ni résultat changé ; R/ non touché.

Surface d'impact documentaire : docs/latex/doc_tests_usp.tex, paragraphe de
l'application (forme unique du refus d'import, l. 5475-5481) et paragraphe
« Lecture des fichiers » (restitution sous le statut, l. 5907-5909), incomplets
sur le maintien des avertissements après un refus. README : aucune.

Refs #773

Co-Authored-By: Claude Sonnet 5.6 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01TA5STLuujiLoX6WBiV63MZ
```

**Surface d'impact documentaire** (rien n'est devenu faux ; deux passages incomplets)
- `docs/latex/doc_tests_usp.tex`, l. 5475-5481 : le refus y est décrit par son seul motif, sans les avertissements gardés dessous.
- `docs/latex/doc_tests_usp.tex`, l. 5907-5909 : « sous le statut du fichier, au démarrage et à l'import » ne dit pas que l'information reste après un refus.
- L. 6741-6751 (avertissements du triangle) : reste vrai.
- L'aide sur la virgule n'est décrite ni dans le `.tex` ni dans le README, d'après mes recherches par motif.

**Points à signaler**
- H-1 note aussi que θ et α perdent la virgule (« 0,05 » devient 005). L'issue ne vise que sigma standard, je n'ai donc rien ajouté sous ces deux champs.
- Les avertissements gardés sont le texte produit à l'import. Une retouche de la grille (par exemple retirer la ligne de total) ne le met pas à jour ; c'était déjà le cas du statut d'un import accepté.
- Aucun doute statistique pour `actuary`.
