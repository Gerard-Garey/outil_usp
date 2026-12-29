# Audit de la reprise de #715 (diff indexé sur `2218ceee`)

**Conclusion : conforme.** Aucun constat. M1 et M2 sont résolus.

J'ai comparé le diff indexé à l'arbre que j'avais audité. Les essais ont tourné dans des clones, sous `/tmp/claude-0/s/784234532199/scratchpad/audit715b/`. L'index du dépôt n'a pas bougé. md5 audités :
- `R/engine.R` : `ab20fe85d9982fb5796e28f347091631`
- `tests/tableau_p_values_et_lois.R` : `a23473a5d74214042a7ca5ec549204e2`
- `tableau-715.md` : `711420b0ab73b4fa13ae0ebb94b4ff80`, conforme à celui que tu donnes

**Ce qui a changé depuis mon rapport.**
- Dans `R/engine.R`, pour #715 : le texte dicté et deux lignes de commentaire, aucun calcul.
- Dans les tests : une chaîne attendue de `test_textes_inconditionnels.R` et le script de tableau.
- `R/display_helpers.R` et les trois autres fichiers de tests sont identiques à ceux déjà audités.

**M1 résolu.** « Avant » vaut `2218ceee`, tête actuelle de la branche, #716 compris. Le md5 du moteur extrait est `e276d6ed…`, égal à celui du script et du tableau. Le tableau n'isole donc plus que #715.

**M2 résolu.** « effet d'un ecart de volumes inferieur a la tolerance » figure dans l'en-tête de `usp_lr_delta()` et dans le tableau. L'ancienne formule ne subsiste nulle part dans `R/`, `app.R`, `tests/`, le `.tex` et le dossier de C2-2.

**Contrôle strict du texte.** Il échoue sur chaque altération faite dans le moteur lui-même :

| Texte altéré | Résultat |
|---|---|
| une lettre de la nouvelle lecture « LR = 0 » | code 1, bande et volumes constants |
| une lettre hors de la lecture du LR (« adequat ») | code 1, bande et volumes constants |
| une lettre du texte « LR > 0 sans p Monte-Carlo » | code 1, appel direct |

Le script non altéré rend `CONTROLES OK` : 24 cas négatifs détectés, 22 motifs couverts.

**Tableau versé.** Reproduit à l'identique : seules diffèrent la ligne « Commande » (je n'ai pas passé `--sortie`) et la durée. σ_USP, types, verdicts et p retenues sont inchangés sur les 15 cas.

**Ancien texte « borne atteinte par l'estimation ».**
- `R/`, `app.R`, tests unitaires : 0 occurrence.
- Références : 0 dans les sept `.rds`.
- Restent, à bon droit, la constante `LECTURE_AVANT` du script et les lignes « avant » du tableau.
- **À corriger par `docwriter`** : `docs/latex/doc_tests_usp.tex`, l. 15217 (« Lecture, reprise par le commentaire »), qui cite encore l'ancien texte. À joindre à la surface documentaire de mon premier rapport.

**Batteries.**
- `comparer_references.R --seuil 0` : 7 cas conformes, 0 feuille non strictement identique.
- Quatre fichiers de tests touchés : 459 assertions, 459 ok.
- `concordance_doc_moteur.R --strict` : 0 écart. Ce contrôle ne voit pas la l. 15217, qui est de la prose.
- Batterie unitaire complète et `test_reproductibilite.R` : non exécutés (CI).

**Reste ouvert, hors de cette reprise** : ma question Q2 (p_mc = 0,01 juste hors de la bande), si `actuary` n'y a pas déjà répondu, et la validation du tableau par `actuary`, critère de l'issue. Le texte étant dicté par `actuary`, sa relecture dans son contexte revient à une autre consultation (règle 9) ; mon contrôle n'en tient pas lieu.
