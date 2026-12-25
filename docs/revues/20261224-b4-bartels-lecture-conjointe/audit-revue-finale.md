*Rapport de l'agent audit (IA), 25/12/2026, versé tel quel par la session principale.*

# Revue finale complète de B4 (PR #682), `git diff origin/main...HEAD`, tête f1659ec

**Verdict : conforme avec réserves.** Aucun constat bloquant ni majeur. Trois mineurs, tous de texte (document, suivi, corps de PR), sans effet sur un résultat. Rien n'a été écrit dans le dépôt : `git status` est propre après mes essais.

## Constats

### m1. Mineur : le cas T = 5 manque à la liste des échantillons sans ligne de famille E.
- **Emplacement** : `docs/latex/doc_tests_usp.tex:20053`, `fiche:p-famille`, « de même E. (Durbin–Watson seul) à T = 6 et 7, δ̂ = 1 (mesuré) ».
- **Preuve** : j'ai lancé `run_engine()` (B = 99) sur les cinq premiers volumes de J1, avec trois tirages donnant δ̂ = 1. Durbin-Watson y est le seul test de E., et les lignes de famille rendues sont B., D., F. et LC. Le corps de la PR dit d'ailleurs « à T = 5, 6 et 7 ».
- **Correction** : écrire « à T = 5, 6 et 7 », avant le PDF. Aucune décision requise.
- **Tri ADR 0018** : aucun critère. La phrase est vraie mais incomplète.

### m2. Mineur : une entrée du suivi est devenue fausse
- **Emplacement** : `docs/suivi-documentation/IV.md:272`, fin de l'entrée B4, « `\versiondoc` (5.4) et `\dateconsultation` inchangées ».
- **Preuve** : `doc_tests_usp.tex:49` porte `5.5` depuis `0b40317`. Une recherche de « 5.5 » dans `docs/suivi-documentation/` ne trouve aucune entrée pour ce passage, alors que ceux de 5.1 à 5.2 et de 5.3 à 5.4 y sont tracés (l. 232 et 237).
- **Correction** : écrire « `\versiondoc` 5.4 → 5.5 (`0b40317`) ; `\dateconsultation` inchangée ».

### m3. Mineur : la phrase de la PR sur #661 dit plus que la mesure, et trois faits annoncés n'y sont pas
- **Emplacement** : corps de la PR #682, « Résultats modifiés », ligne #661, « dans l'ordre des volumes le plus défavorable (0,098 à 0,106) ».
- **Preuve 1** : le document dit le contraire : « rien n'établit qu'ils soient les plus défavorables », et parle d'« un ordre défavorable par plan ».
- **Preuve 2** : le `README.md` du dossier de revue (ligne `actuary-6`) dit « trois faits signalés dans la PR ». Je ne les trouve ni dans le corps ni dans les trois derniers commentaires :
  - les volumes de J1 sont concernés aussi ;
  - Mann-Kendall est à 0,060 au seuil 0,05 sous le plan I ;
  - Durbin-Watson est à 0,135 au seuil 0,10 sous le plan IV.
- **Correction** : écrire « dans un ordre défavorable par plan (0,098 à 0,106, volumes de J1 compris) » et ajouter les deux autres faits. C'est le texte que lira le mainteneur avant la fusion.

### Remarques, sans correction demandée
- Le `detail` de la p globale fait 398 caractères sur les sept références, pour une règle à 400. Il reste donc 2 caractères de marge : toute retouche la fera dépasser.
- `c1b0470`, pris seul, a 7 écarts à la concordance stricte. Ils sont levés par `6536e79`, poussé avec lui (cas M32, admis).
- `\datedoc` est au 25/12/2026 : à changer si le PDF est produit un autre jour.

Je n'ai relevé aucun mineur déjà écarté dont la gravité serait à revoir.

## Vérifications exécutées

| Contrôle | Résultat |
|---|---|
| `tests/test_reproductibilite.R` (tête) | code 0, sept cas conformes, 0 feuille non strictement identique |
| Batterie unitaire (ton journal, terminé) | 4854 assertions, 4854 ok ; témoins `openxlsx` et `zip` sautés, paquets absents |
| `tests/concordance_doc_moteur.R --strict` (tête) | 0 écart |
| CI de f1659ec | verte ; « Mots-clés de fermeture » vert |

**Résultats, références de `main`, `c1b0470` et la tête comparées feuille à feuille**
- **#659** : seules changent la ligne de Bartels, la ligne de famille E. et la ligne globale des cinq cas lognormaux, avec les valeurs des tableaux. σ_USP et `bootstrap` sont identiques au bit près, et `reserve2` et `reserve2_trapeze` sont intacts.
- **#660** : seuls des champs `detail` changent dans les sept références, 0 feuille numérique. Le patch est bien non numérique.

**Code**
- Architecture : `app.R` et `R/display_helpers.R` ne sont pas touchés, aucun calcul hors du moteur.
- Scénarios adverses avec `run_engine()`, tous corrects :
  - T = 5 à 8 et T = 10 ; δ̂ à 0, intérieur et à 1 ;
  - volumes constants, bande de tolérance, ex æquo, tendance forte, perturbation de 1e-9.
  - Bartels y est toujours INFO, sans p retenue ni bascule, et absent des familles. Aucune p hors de [0, 1].
- Mutation (type diagnostic retiré de la ligne de Bartels) : 10 assertions sur 33 de `test_bartels.R` échouent. Les contrôles ajoutés pour #661 et #662 ont chacun un cas négatif, relu.

**Mesures**
- **#661, calibration** : les 300 comptes du TSV sont recalculés par un code à part, depuis le fichier brut de md5 conforme, avec 0 écart. Les 68 intervalles de T3 et les 52 cellules du tableau du document (valeurs, signes, gras) sont conformes.
- **#661, ordre des volumes** : script rejoué en entier. La sortie est identique au tableau versé, hors commit, durée et md5 des comptes. Les md5 du moteur et des scripts cités sont ceux de la tête.
- **#662** : `p_conditionnelle_regime_t8.R --jeu J1 --R 2 --essai` et `grille_regime_t8.R` en paramètres réduits finissent « Bilan : OK », Bartels déclarée non couverte.

**Document et décomptes**
- Conformes aux références et aux tableaux :
  - lignes : 54 au total, 5 p exactes, 13 p Monte-Carlo, 35 diagnostics ; 22 p Monte-Carlo sur `premium_interieur` ; 32 sur 54 pour `mc_nom` ;
  - membres : 17, 22 et 13 ; planchers Monte-Carlo ;
  - puissances : 0,227, 0,180, 0,130 et 0,397 ; 3 rejets sur 95 ;
  - les 32 comptes « sans Bartels » de F6, égaux à ceux de #379.
- Décomptes de l'ADR 0003 mesurés avant #48 (31 entrées, 7 à `extremes`) et à la tête (32 et 8 ; Merz-Wüthrich 13 et 6), et de l'ADR 0001 (19 → 18, 25 → 24) : exacts.

**Commits et consignation**
- Le code, les tests et les `.rds` de #659 sont dans un seul commit ; de même pour #660. L'auteur est conforme sur les 25 commits.
- Aucun mot-clé de fermeture dans les messages ; cinq lignes `Closes` distinctes dans la PR.
- Feuille de route (point 88, décisions des 24 et 25/12), ADR 0001 et 0003 et `CONTEXT.md` sont annotés.

## Non vérifié
- Compilation du `.tex` et `controle_doc_nd.R` : non lancés ici.
- Batterie unitaire à chaque commit intermédiaire : non rejouée. À `c1b0470` et `c5f3d1d`, je n'ai lancé que la concordance et `test_p_famille.R`, qui passe.
- Simulation de #661 : non refaite, seuls les comptes sont recalculés depuis le fichier brut.
- Scripts de #662 : non lancés en paramètres complets.
- Rendu à l'écran, qui relève d'`app-review`.
- Identité des `.rds` de `c1b0470` avec l'artefact de l'exécution 51664364412 : je n'ai vu que son succès sur `claude/regeneration-659`.

## Questions pour `actuary`
Aucune nouvelle. Les `detail` modifiés portant une affirmation de fond sont ceux de Bartels, de `DETAIL_P_FAMILLE` et de `DETAIL_P_GLOBALE`. Les avis d'`actuary` sur les textes de Bartels (`actuary-1`) et de lecture conjointe (`actuary-3`) sont versés, ainsi que son visa plein du `.tex` (`actuary-7`).

**Suite** : corriger m1 et m2 avant le PDF, m3 dans la PR. Ces corrections se relisent sur leur seul diff.
