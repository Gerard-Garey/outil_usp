# Audit léger de #722 (`d70135c`)

> *Rédigé par l'agent audit (IA), 30/12/2026.* Compte rendu versé tel quel par la session.

**Audit léger de d70135c (#722, m-8, m-12) — conclusion : conforme avec réserves.** Le scénario de N6-1 est corrigé. Il reste un constat majeur : un chemin résiduel, par changement de méthode, rend le même σ_USP faux.

Travail fait sur un clone, sans écriture dans l'arbre partagé.

## Constat majeur : la valeur retirée entre encore dans σ_USP après un aller-retour de méthode

**Emplacement** : `app.R`, `observeEvent(input$methode, …)` (vers les lignes 1613-1636) et `grille_a_jour()` (ligne 1553).

**Cause** : un changement de méthode redessine la grille sans incrémenter `version_grille()`. La liaison d'une autre grille portant la même version (celle du triangle) valide donc des champs `x_i` jamais renvoyés.

**Scénario** :
1. « Retirer », grille liée.
2. « Ajouter », puis passage à `reserve2` avant la liaison (donc pas de recopie). La grille du triangle est liée avec la version courante.
3. Retour à `premium`, puis « Relancer » avant que `x_8` vide soit renvoyé.

**Mesure** : bloc `testServer` ajouté à une copie de `test_application_partie_2.R`, sous `LC_ALL=C.UTF-8`.
- `a_jour=TRUE donnees[8]=NA calcule=TRUE x8=131.22 retiree=131.22 sigma=0.111452411422309`
- C'est le σ_USP faux de N6-1 (0,111452).

**Antériorité** : le défaut n'est pas introduit par ce commit. Le chemin de #637 l'a aussi : réinitialisation non liée, `reserve2` liée, retour, clic. Sortie : `calcule=TRUE x8=262.44 affichee=131.22`. Je ne l'ai pas exécuté sur le commit parent ; je le déduis de la réinitialisation et de l'observateur de méthode, dont la logique n'est pas modifiée.

**Portée** :
- Il faut deux fenêtres sans liaison successives, ce qui est rare au repos (environ 250 ms chacune).
- Pendant un calcul, d'après la file des messages, la fenêtre durerait tout le calcul. Exemple : « Ajouter » et `reserve2` cliqués pendant un premier calcul, puis `premium` et « Relancer » pendant un second.
- Je ne l'ai pas mesuré au navigateur : à faire rejouer par `app-review`.
- J'ai retenu « majeur » pour l'effet (σ_USP rendu sur une case vide) et non pour la fréquence.

**Correction suggérée**, une ligne, après `if (is.null(prec)) return()` :

`on.exit(version_grille(version_grille() + 1L), add = TRUE)`

La recopie qui suit lit encore l'ancienne version, donc elle n'est pas affectée. Essai sur une copie : les deux scénarios sont refusés et les 178 assertions existantes passent. Le seul échec est le compteur « 178 assertions rendues », dû à mon assertion en plus. Ajouter les deux scénarios aux tests, et compléter les commentaires et le journal de refus, qui ne citent pas le changement de méthode.

**Tri ADR 0018** : E1. Le chemin de l'ajout relève de #722 ; celui de l'import et de la réinitialisation vient de #637, et la même ligne le corrige. À la session de trancher si elle l'étend à ce second cas.

## Points vérifiés sans défaut

- **Ordre `donnees()` / `version_grille()`** (lecture du code) : les deux sont écrits dans le même observateur, donc un seul rendu au flush. Un « Relancer » traité ensuite voit la nouvelle version et refuse.
- **Lecteurs de la grille** : clic, aperçu, export, recopie et les deux boutons passent tous par `grille_a_jour()`.
- **Import et réinitialisation** : ils incrémentent déjà la version. Rien à signaler hors du constat ci-dessus.
- **`.num_fr_exact()`** : 21 valeurs relues, toutes exactes. Elles couvrent `NA`, `NaN`, ±Inf, entier, `NA_integer_`, 0, 1e22, 123456789012345678, 1e-320 (dénormalisé), `double.xmin`, `double.xmax` et 0,1+0,2. La règle est celle de `.xlsx_nombre()`. m-8 est corrigé.
- **m-12** : le commentaire est exact.
- **Architecture** : aucun calcul ajouté hors du moteur, aucune source d'aléa nouvelle.

## Portée des 11 assertions

| Version exécutée | Résultat |
|---|---|
| d70135c | 179/179 |
| sans l'incrément de « Ajouter » | 9 échecs |
| sans l'incrément de « Retirer » | 2 échecs (version au retrait, version à l'ajout) |
| `.num_fr_defaut()` remis dans la notification | 1 échec |

Chacune des 11 assertions échoue sous au moins un mutant : aucune n'est creuse.

## Mineurs

- En-tête de `test_application_partie_2.R` : #722 est ajouté à la liste, mais les comptes « seize des vingt-deux blocs » ne sont pas relevés (dix-sept issues citées). Critère ADR 0018 : aucun.

## Questions pour `actuary`

Aucune. Le diff ne touche ni `detail` ni `reference` du registre des tests.

## Non couvert

Relevé au navigateur (`app-review`) et batterie complète (déjà faite, non relancée).
