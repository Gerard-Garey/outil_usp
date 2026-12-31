# Revue finale complète (règle 10) : C2-5, `claude/graphiques-et-rapport`, PR #745

*Agent `audit`, 30/12/2026. Cible : `git diff origin/main...9c74940c` (`main` `64c479d`), soit dix commits : un `docs:`, un `moteur:`, huit `app:`. Revue commencée à `f6ce584b` ; `9c74940c`, arrivé en cours de route, est relu sur son diff.*

## Conclusion : **conforme avec réserves**

- **Constats** : aucun bloquant, aucun majeur. Trois mineurs, sans correction demandée.
- **Réserves**, hors du code :
  - une question pour `actuary` (§ 5) ;
  - les critères au navigateur, qui reviennent à `app-review` ;
  - les batteries de la session et la CI sur `9c74940c`. La tête distante est encore `83642ff5` (CI verte) : les quatre derniers commits ne sont pas poussés.
- **Moteur** : `R/engine.R` md5 `9749b19815fe09592c198cca7984298f`, identique de `c19eab72` à la tête. `tests/reference/`, `DESCRIPTION` et `docs/latex/` sont inchangés.
- **Références** : `tests/comparer_references.R --seuil 0` rend les sept cas CONFORME, 0 feuille non strictement identique. Exécuté à `f6ce584b` ; il vaut pour la tête, où `9c74940c` ne touche que `R/display_helpers.R` et un test.

## 1. Critères d'acceptation

« Navigateur » : à confirmer par `app-review`. Les mesures de `coder` existent, je ne les ai pas refaites.

| Issue, critère | État | Preuve |
|---|---|---|
| #686 y_t restreint aux sinistres à payer en début d'exercice | tenu | `app.R`, `output$aide_donnees` ; identique mot pour mot au texte d'`actuary` (audit 2) ; assertion sur le texte entier |
| #686 validé par `regulatory` avant codage | tenu | `regulatory-1`, « accepté tel quel » |
| #686 autres textes relus | tenu | `regulatory-1` ; ma recherche dans `README.md` et `docs/exigences.md` : aucune définition fautive de y_t |
| #686 tests d'affichage ; σ_USP, p-values et verdicts inchangés | tenu | test échouant sur l'ancien code ; références au seuil 0 |
| #729 15 × 15 : colonnes nommées ; T = 8 : aucune mention | tenu | mes calculs : j = 9 à 12 nommées, « testée en 9, 10, 11 » ; rien pour 5 × 5, 8 × 8 et le trapèze 12 × 8 |
| #729 colonne constante : graphique conservé | tenu | colonne constante en j = 0, 1 ou 10 : a et b `NA` ensemble, aucun « Graphique indisponible » en PNG ni en plotly |
| #728 lisible à 960, 1 280, 1 366 et 1 920 px, et imprimée | code tenu ; **navigateur** | structure de l'onglet testée ; `coder` : quatre largeurs et A4 |
| #727 règles et script écrits une fois, aucune ressource externe | tenu | constantes uniques dans `display_helpers.R` ; un seul script dans chacun de mes 12 rapports interactifs, aucun dans les 12 PNG ; aucun `src` ni `href` externe (audit 3) |
| #727 PDF A4 des trois méthodes : rien de coupé | **navigateur** | `coder` : trois méthodes et un trapèze |
| #730 textes d'`actuary`, relus ; choix sur les champs du moteur, sans calcul | tenu | `actuary-1`, `actuary-2` ; huit textes identiques ; **quatre** textes par graphique au lieu de trois, à signaler dans la PR |
| #730 cas vus à l'écran | **navigateur** | ici, bon texte dans 5 calculs : 4/4 (B = 300), 3/3 (B = 600, T = 5, ex æquo), aucun/3 (volumes constants) |

**Mineurs de #736**, tous traités. SHA pour les cases :
- 5 m-1 : `c19eab72`
- 6 m-1 : `83642ff5`
- I m-3 : `83642ff5` et `f6ce584b`
- I m-5 : `e4d380a0` et `9c74940c`

## 2. Commits jamais audités

**`f6ce584b`, légende du triangle carré : conforme.** Mesuré sous Chromium sur les rapports avant et après, plotly.js 2.28.0 et 2.11.1.

| | Avant | Après |
|---|---|---|
| Écart entre la légende et le titre d'axe | −7 px à l'ouverture (584 px), jusqu'à −25 px après agrandissement | **+4 px** à toutes les largeurs de 300 à 584 px, à l'ouverture comme après redimensionnement |
| Hauteur de chaque panneau | 75 px | 61 px |

- Après génération d'un PDF, l'écart et la hauteur du rapport ne changent pas.
- Le trapèze garde +2 px et des panneaux de 48 px : inchangé par ce commit.
- Cas négatif : l'ancien code rend `h` et −0,30, que les assertions refusent.

**`9c74940c`, titres d'axes des régressions : conforme.**
- `n_colonnes = ceiling(n / n_rangees)` est la formule même de `plotly::subplot()` (lue dans son code).
- J'ai exécuté le nouveau contrôle, de 1 à 9 panneaux, sur les deux versions. Nouveau code : neuf réussites. Ancien code : échec à quatre panneaux seulement, comme le dit le message.
- Le contrôle lit la position réelle des axes et ne peut pas passer à vide (`nrow(P) == n`).
- Rapport interactif d'un triangle 6 × 6 regardé au navigateur : quatre titres bien placés. En base R, chaque panneau porte ses titres.

## 3. Cohérence d'ensemble

- **Scénarios adverses** : 13 calculs, 26 rapports. T = 5, ex æquo, volumes constants, B = 300, triangles de 5 × 5 à 15 × 15, trapèze, colonnes constantes. Aucun graphique perdu, un script d'impression au plus.
- **δ̂ intérieur** : non recalculé ici. Couvert par les sept références et par six calculs d'`actuary-2`.
- **Architecture** : aucun calcul quantitatif ajouté hors du moteur. `note_bandes()` et `.note_colonnes_non_tracees()` ne font que lire `plots_data`.
- **Registre des tests** : aucun `detail` ni `reference` touché, aucune source d'aléa nouvelle, aucune grandeur dépendante de la plateforme imprimée.
- **Tests** : assertions adaptées de #566 et #576 non affaiblies ; décomptes attendus à jour (83 et 265).
- **Messages de commit** : aucun mot-clé de fermeture dans tout l'historique de la branche ; auteur conforme. Les surfaces documentaires de `c19eab72`, `e4d380a0`, `7903387e` et `6351201e` sont à compléter par le § 6.

## 4. Mineurs (ADR 0018 : aucun critère)

- **m-1** `R/display_helpers.R:2404`, `plot_mw_facteurs()` : le commentaire dit « 16 px a 458 px ». Dans le rapport, je retrouve 7 px entre 408 et 584 px, 11 px à 368 px et 25 px après agrandissement. Le « 16 px » vient peut-être de l'application, que le commentaire ne nomme pas. Sans effet sur la correction.
- **m-2** `R/display_helpers.R:3310-3318`, `note_m1()` : sur une colonne constante, la note annonce un pointillé qui n'y est pas tracé, sans dire pourquoi. La ligne M1 des tests nomme la colonne.
- **m-3** `tests/durees_unitaires.tsv` : durées antérieures aux assertions ajoutées. Effet sur la seule répartition des lots.

Mineurs des audits légers déjà rendus, à écarter aussi :
- répétition de « j = 9 » ;
- `note_bandes()` sous V3b sans aucune bande ;
- avertissement d'impression affiché sans plotly ;
- deux assertions sensibles à la mise en forme.

## 5. Question pour `actuary` (non bloquante)

**« Environ un cas sur dix » pour la dispersion-niveau de `premium_interieur`.**
- `CONTEXT.md:50` range cette expression, pour ce cas précis, sous « _Avoid_ ».
- Le `.tex` (lecture fixée avant la mesure) ne l'admet que si l'intervalle à 95 % tient entre 8 et 12 %. Ici : 8,62 % [7,77 ; 9,47].
- Or le texte 1 (`display_helpers.R:3266`) l'affiche sur ce cas, qui est celui de #730.
- `actuary-1` et `actuary-2` ont vu le 8,62 % et accepté « environ », dans le sens prudent. Aucun des deux ne cite la consigne de `CONTEXT.md`.
- **À trancher** : garder le texte général et annoter `CONTEXT.md`, ou nuancer le texte. Critère possible : E5. Aucun chiffre du moteur n'en dépend.

## 6. Surface documentaire pour C3, `docs/latex/doc_tests_usp.tex`

**Phrases devenues fausses, ou déjà fausses et à corriger**

| Lignes | Phrase | Correction proposée |
|---|---|---|
| 16573-16575 | « seules les neuf premières années de développement sont représentées […]. Les colonnes suivantes comptent de toute façon moins de trois observations et ne sont pas testées. » (fausse dès T = 13) | « Limite : au plus neuf panneaux (`MAX_PANNEAUX_REGRESSIONS`), dans l'ordre des années de développement. Au-delà, la dernière ligne de `note_m1()`, dans l'application et au rapport figé, nomme les colonnes non tracées et celles dont l'ordonnée à l'origine est testée ; à T = 8, toutes les colonnes à au moins deux facteurs sont tracées. » |
| 16114-16115 | « Sous la variante marginale […] : rien de plus n'est **tracé ni écrit** » (non signalée par le commit `7903387e`) | « aucun contour n'est ajouté, le motif restant dans l'objet […] ; l'aide de lecture de `note_bandes()` désigne alors la bande simultanée inconditionnelle, ou dit qu'elle manque » |
| 16507-16508 | « à partir de trois points, la droite ajustée avec constante » | ajouter « si C(i,j) n'est pas constant sur la colonne (pente non identifiable : aucune droite avec constante) » |

**À compléter, sans phrase fausse**

| Lignes | Ajout |
|---|---|
| 16106-16113 (« Tracé ») | `note_bandes()` : un texte sous chacun des onglets H2 et H3 et au rapport ; quatre cas par graphique, choisis sur `variante` et sur les bandes tracées ; rien si aucune bande |
| 16267-16268 et 16486-16487 | renvoi facultatif à cette aide |
| 16534-16541 | `note_m1()` lit aussi `plots_data$regressions` pour nommer les colonnes non tracées |
| 16528-16530 | « les dernières colonnes ne reposent que sur trois puis deux points » : visible au graphique seulement jusqu'à neuf panneaux (T ≤ 11 en triangle carré) |
| 15934-15935 | « une vignette par année de développement » : ajouter « neuf au plus » |
| 552-555 | rapport interactif : règles et script d'impression intégrés, communs à l'application ; surface 3D remplacée par une image, ou par une mention si elle n'est pas prête ; version PNG sans script |
| 498-502 | rôle de `display_helpers.R` : ajouter les règles et le script d'impression |
| 17842-17844 | sur une colonne constante, le panneau des petits multiples garde le nuage et la droite f_j |

**Vérifiés, toujours exacts** : 4201-4204, 4259-4264 et 6771-6774 (y_t) ; 15921-15925 (facteurs) ; 16011 (aide du profil) ; 16066-16081 (règle de lecture).

**`README.md`, `docs/exigences.md`** (§ 5.4 et 5.6) : aucune phrase devenue fausse. **`CONTEXT.md`** : exact, sauf la question du § 5.

## 7. À faire par la session

- Pousser les quatre commits et attendre la CI. Verser `docs/revues/20261230-c2-5-graphiques-et-rapport/`, encore non suivi.
- Compléter le corps de la PR, dont trois rubriques sont « en cours » ou « à confirmer » : résultats inchangés, mineurs écartés, contrôles.
- Y dire que les textes de #686 et #730 sont dictés par `actuary` et relus par `regulatory` et `actuary-2`, et qu'un quatrième texte s'ajoute aux trois de #730.

**Non lancés, selon la consigne** : batterie complète, reproductibilité, concordance. Rien écrit dans le dépôt. Mesures : `/tmp/claude-0/s/806248881350/scratchpad/audit-4` (`refs.log`, `adv.R`, `adv.log`, `leg.js`, `leg2.js`, `leg3.js`, `last.R`, `six.R`, `six.png`).

---

# Complément : relecture de `773a569f`

**`773a569f`, relu sur son diff : conforme.** La question du § 5 est levée. Aucun constat bloquant ni majeur.

- **Texte** : décodé, il est `identical()` à la citation d'`actuary-3`. Les sept autres textes sont inchangés, et « environ un cas sur dix » ne reste que dans le texte 1 du QQ-plot. Sur la référence `premium_interieur`, c'est bien ce nouveau texte qui s'affiche.
- **Test** : j'ai évalué les attendus du test sur les deux versions du code.
  - Ancien code (`9c74940c`) : échec sur le texte 1 de la dispersion-niveau, et lui seul.
  - Nouveau code : huit textes sur huit conformes.
- **Message** : exact. L'ADR 0014 (l. 154), `CONTEXT.md:50` et le `.tex` disent bien ce qu'il leur prête, et il ne contient aucun mot-clé de fermeture. `R/engine.R` est inchangé (md5 `9749b198…`).
- **Commentaire** : les renvois sont exacts.
  - Mineur, une ligne, aucun critère ADR 0018 : « ADR 0014 : pas de taux mesure pour la dispersion-niveau » (`R/display_helpers.R`, en-tête de `.TEXTES_BANDES`) est plus large que l'ADR, qui n'exclut l'expression que pour `premium_interieur`. À écarter.

**Conclusion de la revue finale, à la tête `773a569f` : conforme avec réserves.** Aucune réserve ne porte sur le code :
- relecture du texte posé par une consultation neuve d'`actuary-approfondi` (règle 9), demandée par `actuary-3` ; je n'en ai pas trouvé trace dans le dossier de revue ;
- critères au navigateur, à `app-review` ;
- batteries et CI sur cette tête ;
- corps de la PR à compléter, en y consignant qu'`actuary-3` remplace l'acceptation du texte 1 (H2) par `actuary-2`.

La surface documentaire du § 6 ne change pas : le `.tex` est déjà d'accord avec ce texte.

Rien écrit dans le dépôt. Mesure : `/tmp/claude-0/s/806248881350/scratchpad/audit-4/t1.R`.
