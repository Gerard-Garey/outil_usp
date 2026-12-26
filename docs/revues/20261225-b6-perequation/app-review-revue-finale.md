> *Rapport d'`app-review` (IA, Opus), revue finale, 26/12/2026, versé tel quel.*

# Revue finale complète de l'interface, B6 (PR #684), `origin/main...3485132`

**Conclusion : conforme. Aucun écart bloquant ni majeur, aucune issue à proposer.** Du point de vue de l'interface, rien ne s'oppose à la sortie du brouillon. Deux remarques mineures et trois constats hors périmètre sont listés plus bas, sans critère de l'ADR 0018.

## Ce qui a été fait
- **Lecture** : diff entier d'`app.R` et de `R/display_helpers.R` (commits `b54e505` et `82c19d8`), avec appelants et appelés :
  - côté application : `declaration_saisie()`, `motifs_declarations()`, `perequation_requise()`, les deux appels de `run_engine()`, les bandeaux et `rapport_html()` ;
  - côté moteur : `engine_valider_declarations()` et `engine_parametre_standard()`.
- **Mesure au navigateur** : Chromium, B = 199, T = 8, jeux par défaut.
  - XIV-1, 3 méthodes × 2 dates (2026-12-31 et 2027-01-30), à 1280 px ; compléments à 1920, 800 et 400 px.
  - 9 rapports figés téléchargés depuis l'application.
- **Appels du moteur journalisés** : 60 appels de `run_engine()`, par un lanceur hors du dépôt.
- **Tests** : `test_application_partie_2` et `test_rapport_html`, 491 assertions sur 491 passées. Le reste de la batterie n'a pas été lancé.
- **État final** : `git status` propre dans `rf`, application arrêtée.

## Points demandés

| Point | Résultat | Preuve |
|---|---|---|
| Trois choix sans présélection | Conforme | Dans les 3 méthodes, rien n'est coché ni transmis au premier affichage de XIV-1. |
| Question montrée seulement si le moteur l'exige | Conforme | Visible en XIV-1 ; masquée en II-1 et en XIV-2, 3 et 4. `app.R` ne compare aucun segment (`app.R:1316-1322`). |
| Jamais `TRUE` transmis | Conforme | 60 appels : `"entierement"` 33, `NULL` 15, `"en_partie"` 6, `FALSE` 6, `TRUE` 0. Hors XIV-1, toujours `NULL`, même si un choix reste coché dans le panneau masqué. |
| Motifs de refus avant le clic | Conforme | « Saisie non exploitable » donne le motif du moteur : déclaration absente (mesurée au 2026-12-31) et « en partie » (aux 2 dates). Au clic, même motif au bandeau, aucun résultat. « En partie » avec σ saisi et x₁ = −5 donne les deux motifs. |
| Résumé replié qui nomme la déclaration | Conforme | « entièrement » : « 3 avertissements de validation du calcul, dont la déclaration de péréquation », σ saisi compris. « Non soumise », XIV-2 et II-1 : « 2 avertissements… », sans mention. |
| Avertissement déplié | Conforme | Présent une fois, avec 0.027 / 0.05 en primes et 0.05 / 0.057 en réserve, aux 2 dates. |
| Avertissement dans le rapport figé | Conforme | Une fois, en section 3, non replié, dans les 9 rapports. |
| Avertissement absent d'un refus | Conforme | « Entièrement » avec CDD qualifiante au 2027-01-30 : refus, sans avertissement de péréquation. |
| Bandeau d'un σ saisi | Conforme | « … et non le paramètre réglementaire (même s'il en égale la valeur) », dans l'application et le rapport ; ligne d'effet « sans objet : sigma standard saisi ». |
| Changement de segment, d'annexe, de méthode ou de date après un calcul | Conforme | Sans clic, σ_USP, date et résumé restent ceux du résultat affiché. Après un clic, la mention disparaît hors XIV-1 et revient en XIV-1. Méthode et date : mesurées sans clic seulement. |
| Sous-titres H1, H2, H4 (#685) | Conforme | Textes exacts en primes et en réserve n° 1, dans l'application et les rapports ; aucun en réserve n° 2, comme attendu. |
| Aucun calcul hors du moteur | Conforme | Le diff ne contient que des textes et une comparaison (`%in%`) d'un avertissement redemandé au moteur (`app.R:2005-2008`). |

## Affiché et calculé : identiques
`run_engine()` a été relancé à part ; les valeurs sont les mêmes aux deux dates.

| Méthode | Entièrement soumise | Non soumise | Effet affiché |
|---|---|---|---|
| Primes | 0,1018528021 | 0,1062228021 | −0,0044 |
| Réserve n° 1 | 0,1062228021 | 0,1075528021 | −0,0013 |
| Réserve n° 2 | 0,0271778536 | 0,0285078536 | −0,0013 |

L'application affiche ces σ_USP à 4 décimales. Ils correspondent au tableau de la PR.

## Points de contrôle de la fiche
- **Disposition** : conforme. Paramètres à droite, aucun calcul sans clic. Le bloc de déclaration fait 510 px à 1920 et 750 px à 1280, sans débordement de page.
- **Onglet Données** : conforme pour ce que touche la branche (contrôles et motifs avant clic).
- **Onglet Tests** : conforme ; seuls trois sous-titres changent.
- **Graphiques** : aucun tracé modifié. Le graphique des valeurs candidates affiche bien 0,0270, l'écart-type de l'acte.
- **Calibration** : conforme. σ_USP retenu en évidence, formule affichée égale à la formule appliquée. La ligne de l'annexe reste à 0,0500 « (remplace par l'ecart type de l'acte d'execution) », et celle de l'acte donne 0,0270 avec sa source.
- **Messages** : conforme, aucune erreur R brute.
- **ADR 0024** :

| Critère | Résultat |
|---|---|
| 14 | Conforme pour `app.R`. Recherche partielle, par sondage de quatre formulations ; la liste complète relève du test automatique, que je n'ai pas lancé. |
| 16 | Conforme : objet, réassurance proportionnelle, date de référence et provisions affichés. |
| 18 | Conforme au navigateur. Le défaut de calcul intercepté n'a pas été rejoué. |
| 23 | Trace, dérogations et rapport aboutissent dans 15 cas sur 15 : XIV-2, II-1 et σ saisi sans segment, × 5 états. L'identité avec la table d'avant #670 n'a pas été refaite. |
| 27 | Conforme, y compris le complément S-6 (résumé replié). |

## Remarques mineures dans le périmètre (non bloquantes, critère : aucun)
1. **Vocabulaire du refus** (`R/engine.R:1184-1196`). Déclaration absente : le motif demande de « declarer FALSE, "entierement" ou "en_partie" », alors que les boutons disent « Non soumise », « Entierement soumise » et « Soumise en partie seulement ». Le motif définit chaque valeur, donc il reste compréhensible. Ce choix vient de l'ADR 0024, point 8.
2. **À 800 px**, le mot « Zorgverzekeringswet » dépasse sa colonne de 9 px, sans sortir du cadre ni être coupé. Ce mot figurait déjà dans l'aide sur `main`.

## Hors périmètre (critère ADR 0018 : aucun)
1. **Bloc « Etat »** (`app.R:2029-2059`) : il ne donne ni la méthode, ni l'annexe, ni le segment du résultat. Si l'on change de segment sans relancer, seuls le journal et le tableau de Calibration permettent de les retrouver. Antérieur à la branche. Scénario : XIV-1 calculé, puis segment 2 sans clic.
2. **Choix resté coché** au retour en XIV-1 ou au changement de méthode : même famille que le constat déjà écarté sur la date. Aucun effet établi : le choix est visible, et le résumé du bandeau le nomme après calcul.
3. **`GLOBAL is not defined`** : revu dans les 3 méthodes. Aucun effet observé sur le graphique de Calibration ; rien de nouveau.

## Limites
- Les onglets de Graphiques n'ont pas été parcourus un à un : le code des tracés n'est pas modifié.
- L'import de fichiers n'a pas été rejoué.
- La mesure porte sur T = 8 seulement.

## Fichiers de mesure (hors du dépôt)
- Dossier : `/tmp/claude-0/s/471224103984/scratchpad/rfin/`
- Appels du moteur : `/tmp/claude-0/s/471224103984/scratchpad/rfin/appels.jsonl`
- Scénario complémentaire : `/tmp/claude-0/s/471224103984/scratchpad/rfin/m2.log`
- Captures :
  - `/tmp/claude-0/s/471224103984/scratchpad/rfin/out/calib_1920.png`
  - `/tmp/claude-0/s/471224103984/scratchpad/rfin/out/deplie_premium_2026-12-31.png`
  - `/tmp/claude-0/s/471224103984/scratchpad/rfin/out/panneau_premium.png`
  - `/tmp/claude-0/s/471224103984/scratchpad/rfin/out/h4_1920.png`
