**Conclusion : conforme.** La correction de #762 ne laisse aucun constat bloquant ni majeur. Il reste deux remarques mineures, qui ne justifient pas de reprise.

Copie de travail : `/tmp/claude-0/s/133555905580/scratchpad/aud762/depot`, à `8d6f2ac7`, où le patch s'applique sans erreur. Je n'ai rien écrit dans le dépôt. `R/engine.R` n'est pas touché.

## Réponses aux quatre points

**1. Plage admise à partir de `graine_tri(1, 0)` : justifié.**
- Cette base (387000000) n'est jamais tirée. Les triangles commencent à r = 1, et la première ligne du brut publié porte `g_tri = 387000001`.
- Avec `reserve <- c(min(M), max(M))` (mutant M12), le contrôle 10 échoue sur 387000000 et 393100000. Le point de départ choisi est donc nécessaire, puisque les trois scripts voisins déclarent cette forme.
- L'exception ne libère pas la valeur elle-même. Un `set.seed(387000000)` dans un autre fichier fait échouer le contrôle 10 (injection I1).

**2. Exception de rejeu : assez étroite.** J'ai injecté des lignes dans une copie, puis exécuté le vrai bloc du contrôle 10 :

| Injection | Contrôle 10 |
|---|---|
| `set.seed(387000007)` dans un nouveau script | ÉCHEC, 387000007 |
| la même ligne de rejeu dans un autre script de `tests/` | ÉCHEC, 387000000 et 387500000 |
| `GRAINE_NEUVE <- 388000000` dans le script imbriqué lui-même | ÉCHEC, 388000000 |

Une vraie collision écrite en littéral reste donc refusée, y compris dans le fichier admis.

**3. Mutations : 12 mutants sur 12 détectés.** Chacun fait échouer exactement une des 10 vérifications (x). Sans mutation, il y a 0 échec. Mutants essayés :
- **Déclaration `PLAGE_`** : toute plage admise, `any` au lieu de `all`, inclusion, ligne effacée en entier, fin de motif non ancrée.
- **Ligne de rejeu** : toutes valeurs admises, commentaire perdu, fin non ancrée, `R_FIL` libre, admise partout (à l'appel, puis dans la fonction).
- **Plage réservée** : `min(M)`.

Pour 11 de ces mutants (tous sauf M12), le contrôle 10 seul reste OK sur le dépôt actuel. Ce sont donc bien les cas (x) qui protègent la fonction.

**4. Fichiers figés et valeurs publiées : rien de touché.**
- `git status` ne montre que les deux fichiers de tests.
- Le md5 du script avant patch (`b5cca034…`) n'est cité nulle part. Les sorties publiées citent `76c92d9d…` (commit `e6547adb`), déjà différent de celui de la tête avant ce patch.

## Point que `coder` laissait ouvert : les valeurs publiées se retrouvent

J'ai lancé une mesure partielle à B = 999 : `--R 10 --processus 1`, 288 s. J'ai comparé ses 50 lignes à `docs/tableaux/20261119-issue387-couverture-ic-sigma-mw-brut.tsv` : **les 94 colonnes sont identiques, texte à texte (`%.17g`), sur les 50 triangles** (r = 1 à 10 de P1 à P5). #712 n'a donc rien déplacé sur cet échantillon. Le reste des 10 100 lignes et l'oracle n'ont pas été comparés.

Cette exécution finit par `INTEGRITE ECHEC : 7 (i2)`. **Ce n'est pas un défaut.** Hors `--essai`, ce contrôle exige 5 triangles admis de P4 et 2 de P1 (`n_att == 7L`), et mes 10 tirages n'en donnaient que 3 pour P4. Ses trois comparaisons répondent « oui », et les 14 autres contrôles sont OK, dont le 10.

## Remarques mineures (ADR 0018 : critère « aucun »)

1. **Homonyme admis.** `tests/couverture_ic_sigma_mw_t8.R`, l. 1072 : le fichier admis est reconnu par `basename(f)`.
   - Mesure (I6) : un fichier de même nom dans `tests/unitaires/`, portant la ligne de rejeu, laisse le contrôle 10 à OK.
   - Cas très improbable. Correction possible : comparer le chemin complet.
2. **Ligne de rejeu non comptée.** Même fonction, l. 1049-1053 : une seconde ligne identique dans le script imbriqué, avec `R_FIL <- 99999L`, est aussi écartée (I5).
   - Le contrôle ne voit pas non plus une graine calculée depuis une constante déclarée, par exemple `set.seed(PLAGE_X[1]+1)` (I7).
   - I7 est la limite de toute recherche de littéraux, déjà présente dans le modèle #741.
   - Correction possible pour I5 : n'admettre qu'une ligne de rejeu.

## Vérifications exécutées (`LC_ALL=C.UTF-8`)

| Vérification | Résultat |
|---|---|
| `couverture_ic_sigma_mw_t8.R --essai` | code 0, `INTEGRITE OK`, 60 s ; `touche une plage : aucun` |
| `tests/unitaires/test_outillage_mesure.R` | 136/136, 387 s |
| 12 mutants et 7 injections (`/tmp/claude-0/s/133555905580/scratchpad/aud762/mut.R`) | voir ci-dessus |
| Mesure partielle à B = 999 contre le brut publié | 50 lignes identiques |

Non lancés : la batterie complète, la mesure complète, la reproductibilité, la concordance, et `test_garde_ecrasement.R` (321/321 selon `coder`, non rejoué).

**Questions pour `actuary` : aucune.** Aucun `detail` ni `reference` du registre des tests du moteur n'est touché.

**Second script, `tests/niveau_mw_trapeze_t8.R`** : non modifié par ce patch, donc hors de cet audit. Je n'ai pas rejoué ses trois échecs. Le choix que `coder` renvoie au mainteneur reste ouvert.
