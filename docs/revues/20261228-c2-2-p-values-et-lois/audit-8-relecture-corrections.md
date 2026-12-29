> *Rédigé par audit (IA).*
> Relecture de la correction de C-1 et m-1 (`audit-7-revue-finale.md`), non commitée : diff de `tests/tableau_p_values_et_lois.R` contre `3346e271`. Script corrigé : md5 `fbdfa65ce3b1c85a71392c43c7e4f369`. Moteur inchangé : `72cb92b59a10ca68718f6bebde8f2174`. 28/12/2026.

# Relecture des corrections de C-1 et m-1

## Verdict : conforme avec une réserve mineure

- **C-1 : résolu dans le code.** Les deux SHA d'avant appartiennent à la branche, et les tableaux se rejouent sans la branche éphémère.
- **m-1 : résolu en partie.** La consigne de rejeu de la section 713, suivie à la lettre, échoue (r-1). Texte de l'en-tête seul, à corriger avant le commit.
- **Visas non rouverts** : `R/engine.R` et les tableaux versés ne changent pas.

## r-1, mineur : « la section 713 se rejoue au commit 68a0e9ef » est incomplet

- **Emplacement** : `tests/tableau_p_values_et_lois.R`, en-tête, l. 23.
- **Défaut** : le script de ce commit porte encore l'ancien SHA, `5ecc3cb4`. Un relecteur qui se place sur `68a0e9ef` et lance la commande est refusé dès que `claude/regeneration-712` est supprimée. Ma suggestion d'`audit-7` (m-1) avait la même lacune.
- **Mesure**, dans un clone de la seule branche :

```
$ git checkout 68a0e9ef && Rscript tests/tableau_p_values_et_lois.R --issue 713
REFUS : git show 5ecc3cb4…:R/engine.R a echoue (clone superficiel ?)      code 1
```

- Le rejeu de `coder` réussit parce que le script corrigé y a été copié (« arbre de travail modifié », script md5 `fbdfa65c…`).
- **Texte proposé**, à la place de la première phrase :

```
#  Rejeu : la section 713 se rejoue sur l'arbre du commit 68a0e9ef, avec le
#  present script copie a la place du sien, qui cite 5ecc3cb4 ; a partir du
#  moteur de #714, CONTROLES ECHEC est attendu, #714 changeant en plus le
#  champ loi de Mann-Kendall (liste fermee).
```

- **Qui tranche** : personne. Un changement de commentaire ne demande pas de nouveau rejeu.

## Vérifications

### Diff
Deux SHA, quatre lignes de commentaires périmés retirées, sept lignes d'en-tête ajoutées ; rien d'autre. Le fichier s'analyse sans erreur et reste ASCII.

### SHA et md5

| Section | `avant` | Ancêtre de la tête | md5 du moteur, recalculé | Commit de l'issue |
|---|---|---|---|---|
| 715 | `2218ceee` | oui | `e276d6ed…`, celui du script | parent de `ca790219` |
| 712 | `a7acd525` | oui | `ab20fe85…`, celui du script | même moteur que le parent de `74543865` |
| 713 | `74543865` | oui | `02e2ce09…`, celui du script | parent de `68a0e9ef` |
| 714 | `68a0e9ef` | oui | `15794301…`, celui du script | parent de `ab9661df` |

`5ecc3cb4` et `516bdd8f` ont bien les mêmes moteurs que `74543865` et `68a0e9ef`, et ne sont que sur `claude/regeneration-712`. La phrase de l'en-tête sur ce point est exacte.

### Rejeux de `coder`
Les clones ne portent que la branche de travail, et `5ecc3cb4` y est introuvable : la preuve vaut pour l'état d'après suppression. Je ne les ai pas relancés.

| Rejeu | Code | Contre le tableau versé, hors provenance |
|---|---|---|
| 712, à la tête | 0, `CONTROLES OK` | identique |
| 714, à la tête | 0, `CONTROLES OK` | identique |
| 713, arbre de `68a0e9ef`, script corrigé | 0, `CONTROLES OK` | identique |
| 713, à la tête | `CONTROLES ECHEC`, attendu | mêmes différences que mon propre rejeu, au caractère près |

L'en-tête dit vrai sur la cause : j'avais contrôlé champ par champ, sur deux jeux, que seul le champ `loi` de Mann-Kendall s'ajoute.

La section 715, dont le code et le SHA ne changent pas, n'est pas rejouée ici ; elle rendait `CONTROLES OK` à la tête dans `audit-7`.

### Tests unitaires
Relevé de `coder` avec ce script : `test_copies_fk.R` et `test_garde_ecrasement.R`, 348 assertions, 0 échec. La batterie complète n'a pas été relancée : aucun autre code ne change.

## Hors de cette relecture
Les modifications non commitées de `docs/latex/doc_tests_usp.tex` et du `README.md` des pièces n'ont pas été relues ici. Questions pour `actuary` : aucune.

## Suite
Corriger r-1, commiter, puis supprimer `claude/regeneration-712`.
