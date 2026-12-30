# Revue finale complète (règle 10) : C2-4, `claude/saisie-et-etat`, PR #744

*Agent `audit`, 30/12/2026. Cible : `git diff origin/main...d5f31b0` (`main` `bb7f5b8a`), clone isolé, `LC_ALL=C.UTF-8`, rien écrit dans le dépôt.*

## Conclusion : **conforme**

- **Constats** : aucun bloquant, aucun majeur. Quatre mineurs, d'une ligne chacun, sans correction demandée. Aucune question nouvelle pour `actuary`.
- **Moteur et références** : `R/engine.R` (md5 `77ad0b9fa0117ac2f98664376a578135`), `R/charger_moteur.R` et `tests/reference/` sont inchangés. Les sept références n'ont aucun écart, même au seuil 0.
- **Jamais audités** : `c69c80e` élargit la garde sans l'affaiblir ; `d5f31b0` est conforme.
- **Reste à faire par la session** : mettre à jour le corps de la PR (fin du rapport).

## 1. Batteries

| Contrôle | Résultat |
|---|---|
| `tests/test_unitaires.R --parallele=4` | 77 fichiers, 6138 assertions, 6137 ok, 0 échec, 1 échec attendu, 0 succès inattendu |
| `tests/test_reproductibilite.R` | 7 cas conformes, 0 feuille non strictement identique, 0 échec |
| `tests/concordance_doc_moteur.R --strict` | 0 écart |
| CI de `d5f31b0` | tous les jobs exécutés en `success`, dont le témoin openxlsx/zip |
| CI de `72e0027` | échec (lot 3/3 et témoin), corrigé par `c69c80e` |

**Non exercé ici** : les scénarios à `openxlsx` ou `zip` (paquets absents, sauts annoncés). Le job témoin de la CI les couvre.

**Décomptes d'assertions** : les valeurs annoncées sont les valeurs rendues.
- Partie 1 : 82 assertions du processus Shiny, 195 dans le fichier.
- Partie 2 : 262 assertions du processus Shiny, 263 dans le fichier.
- `test_outdec` : 106.

## 2. Critères d'acceptation

« Navigateur » renvoie au relevé d'`app-review`, que je n'ai pas refait.

| Issue, critère | État | Preuve |
|---|---|---|
| #722 retrait, ajout, clic sans liaison : refus, moteur non appelé | tenu | assertions #722 ; compteur d'appels inchangé |
| #722 double ajout : ligne vide | tenu | assertion dédiée ; second clic refusé et notifié |
| #722 scénarios au navigateur | **à `app-review`** | sans objet ici |
| #723 clé d'une autre annexe, absente ou vide : refus motivé | tenu | 10 clés irrecevables sur les séries et 10 sur le triangle ; mon essai A14 |
| #723 scénarios au navigateur | **à `app-review`** | un complément mesuré, m-1 |
| #723 l'État dit « calcul refusé » | tenu | assertion ; essai A12 |
| #724 deux clics rapprochés, panneau stable | tenu côté serveur | HTML du panneau identique après deux cases ; délais 60, 300 et 500 ms à `app-review` |
| #724 « Tout conserver » : 54 cases, 54 lignes | tenu | assertions (onglet et rapport) ; 54/54 à δ̂ intérieur, 53/53 à volumes constants |
| #724 aide sans « p asymptotiques valides », avec R15, lue par `actuary` | tenu | `app.R`, onglet Personnalisation ; `actuary-1` et `actuary-2` versés |
| #724 ADR 0009, point 5 | tenu | chiffres remesurés : 47/54 et 23/25 |
| #725 signal par entrée, répété, levé au retour | tenu | une perturbation par argument transmis ; `setequal(transmises, couvertes)` |
| #725 aucune comparaison vide, aucun calcul dans `app.R` | tenu | `ENTREES_NON_COMPARABLES` sur 9 couples vides ou non nommés ; recherche dans le diff |
| #725 CSV nommés, colonnes inchangées | tenu | noms lus dans `res$metadata` ; contenu identique à l'octet |
| #726 import avant déclaration, puis calcul : aucun bandeau rouge | tenu | assertions, import et démarrage |
| #726 triangle, puis retour aux primes : statut absent | tenu | assertions ; mutation B |

**Mineurs de #736**, tous traités : 6 m-8 (valeurs relues à l'identique), 6 m-9, 6 m-12, I m-2 et I m-8.

## 3. Commits jamais audités

**`c69c80e`, garde de `test_outdec.R` : élargie.**
- La nouvelle fonction ajoute des noms à ceux d'`all.names()` et n'en retire aucun. L'égalite exacte avec les 19 points d'entrée demeure.
- **Cas négatif exécuté** : `do.call("usp_ajuster", e)` ajouté à `display_helpers.R` fait échouer la garde (105 ok, 1 échec).
- **Limite sans objet aujourd'hui** : `base::do.call("f", e)` et `do.call(args = e, what = "f")` ne sont pas vus. L'ancienne garde ne les voyait pas non plus.

**`d5f31b0`, statut d'import : conforme.**
- Les motifs retirés du statut figurent tous dans l'aperçu (cinq jeux testés).
- Un refus de lecture reste rouge et attaché à sa famille de données.
- La réinitialisation n'efface que la famille courante.

## 4. Interactions et tests creux

**Scénario `testServer` d'un seul tenant**, 23 étapes, signal attendu à chacune. Il enchaîne calcul, retrait, ajout, ressaisie, réserve n° 2, import refusé, retour, import accepté, réinitialisation d'une autre famille, B vide, annexe XIV, segment XIV-1 sans déclaration, σ manuel vide, boutons de sélection, volumes constants et δ̂ intérieur.
- Le résultat de l'application est `identical()` à un appel direct de `run_engine()`, hors horodatage et durée. Le passage à `do.call()` ne change donc rien.
- La liaison en retard de la grille, de la liste des segments ou du champ T garde le signal précédent, sans faux signal.
- Un refus vide le résultat, les entrées gardées et le signal.

**Mutations** : toutes détectées.

| Mutation | Échecs |
|---|---|
| B : statut non attaché à sa famille | 5 (#726) |
| C : sans `isolate()` | 2 (#724) |
| C : version non incrémentée au changement de méthode ; garde de segment retirée du signal | 7 (#722, #723, #725) |

**Tests adaptés, non affaiblis** : je les ai lus un par un. Les changements de `texte_alpha_divergent()`, du statut `ok = FALSE` et des clés de segment suivent le nouveau comportement. Le contrôle des deux appels de `run_engine()` est plus strict qu'avant.

**Architecture** : aucun calcul ajouté hors du moteur. Aucun nombre dépendant de la plateforme n'entre dans un `detail` ou une référence. Aucun `detail` ni `reference` du registre des tests n'est touché.

**Textes** : ADR 0009 et `CONTEXT.md` (« Test retenu ») concordent avec le code. La feuille de route est exacte à l'ouverture (29 issues ouvertes, vérifié). Aucun mot-clé de fermeture dans les messages de commit.

## 5. Constats mineurs (sans correction demandée)

- **m-1** `app.R:1448` (`output$choix_segment`) : annexe II → XIV → II pendant un calcul, puis clic. **Mesuré au navigateur** (Chrome, B = 1500) : à 14 s la liste affiche II-1, le second calcul se termine à 28 s sur II-3.
  - Au clic, l'écran montrait encore II-3. L'État dit « Segment = 3 », et le signal « Resultat perime (segment) » apparaît.
  - C'est A-m1 de l'audit 2, qui le disait sans signal : #725 l'a comblé. Critère ADR 0018 : aucun, σ_USP étant juste et bien étiqueté.
  - Remède possible, non testé : `selected = isolate(input$segment)` quand la clé est de l'annexe.
- **m-2** `app.R:200-204` : le commentaire dit « Memes formules que les notifications ». Après une erreur d'usage (B vide), l'État écrit « Calcul refuse », la notification « Erreur d'usage ».
- **m-3** `test_application.R:175` et `test_application_partie_2.R:8-11` : « seize des vingt-deux blocs » n'est plus le compte, les blocs de #722, #723, #725 et #726 s'y ajoutant.
- **m-4** `tests/durees_unitaires.tsv` : durée de la partie 2 (186,9 s) antérieure aux 95 assertions ajoutées. Effet sur la seule répartition des lots.

## 6. Surface d'impact documentaire pour C3

**`docs/latex/doc_tests_usp.tex`, phrases devenues fausses**

| Lignes | Phrase | Pourquoi |
|---|---|---|
| 5349-5352 | « Un cinquième titre, propre à l'interface, refuse le clic quand la grille […] n'a pas encore été relue […] après un import ou une réinitialisation » | aussi après un ajout ou un retrait de ligne et un changement de méthode ; un **sixième** titre existe (liste des segments) |
| 5354 | « et les données importées sont conservées » | incomplet : la saisie courante l'est aussi |
| 5354-5355 | « Hors ce cas, le motif affiché vient toujours du moteur » | deux cas désormais : grille et segment |
| 11217-11218 | « la bascule de l'application ne fait que filtrer l'affichage » | la bascule de base n'existe plus : une case par ligne |

**À compléter, sans phrase fausse**
- Vers 5371-5375 : le signal de résultat périmé, et le bloc État (méthode, annexe, segment, « calcul refusé »).
- Vers 5386 : le statut d'import, limité à la lecture et attaché à sa famille.
- Vers 2578 : le nom des CSV, facultatif.

**À relire par `actuary` en C3** : l'encadré qui commence l. 11197, qui dit z_t « la seule [base] sur laquelle les p-values exactes et asymptotiques sont valides ». Cette branche ne l'a pas rendu faux, mais l'aide de l'application ne le dit plus.

**Vérifiés, toujours exacts** : l. 601-604 (tests retenus), 5337-5341 (refus), 5793-5795 (statut et contrôles), 5830 (feuille lue), 11226-11229 (variantes).

**`README.md` et `docs/exigences.md`** : aucune phrase devenue fausse.

## 7. À porter dans la PR #744 par la session

- « Relevé à venir », « en cours » et les cases à cocher sont à mettre à jour ; la rubrique des mineurs écartés est « À compléter ».
- Dire que deux phrases de l'aide sont dictées par `actuary` et relues par une autre consultation (règle 9).
- Dire que `72e0027` a une CI rouge, corrigée par `c69c80e`, sans réécriture.
- `docs/revues/20261230-c2-4-saisie-et-etat/` n'est pas encore suivi par git.

**Limites** : clics rapprochés, rendu et libellés de segments entiers relèvent d'`app-review` ; aucune mesure sur le poste Windows.
