> *Rédigé par l'agent app-review (IA), le 30/12/2026. Revue finale complète de l'interface, PR #744, `claude/saisie-et-etat`. Avant : `bb7f5b8` ; après : `d5f31b0`. `R/engine.R` identique (md5 `77ad0b9f…`).*

# Revue finale de l'interface — C2-4, saisie et état

**Conclusion : conforme. Aucun constat bloquant ni majeur ; aucun σ_USP faux n'a été obtenu après correction.**

- **#722** : sur 58 passages, un σ_USP portant l'année retirée est rendu 20 fois avant, 0 fois après.
- **#723** : sur 24 passages, le segment de l'ancienne liste est calculé sous la nouvelle annexe 4 fois avant (XIV-3 trois fois, II-3 une fois), 0 fois après.
- **Aller-retour de méthode pendant un calcul** : reproduit au navigateur, avant la branche et sur le commit intermédiaire `54183fd`. `c351605` le corrige, il est donc nécessaire.
- **#724, #725, #726 et les cinq mineurs de #736** : critères vérifiables à l'écran tenus. La lecture de l'aide par `actuary` n'est pas de mon ressort.
- **Un cas à connaître, non faux** : II-3 → XIV → II, puis relance avant que la liste ait suivi. Le calcul porte sur II-3, segment montré au clic, alors que la liste finit sur II-1. Après correction, l'État dit « Segment = 3 » et le signal « (segment) » s'affiche.

## 1. Conditions de mesure

- Chromium par Playwright, R 4.3.3, shiny 1.8.0, plotly 4.10.4. B = 99 au repos ; B = 1999 pendant un calcul (environ 20 s) ; clics espacés de 700 ms pendant un calcul.
- plotly.js 2.11.1 (version du poste, paquet npm `plotly.js-dist-min`) substitué au 2.28.0 pour #724 à #726, les largeurs et les graphiques. #722, #723 et les compléments ont été joués sous 2.28.0, sans graphique affiché.
- L'écran est relevé à l'instant du clic, avant que Shiny le traite. Les arguments de `run_engine()` sont journalisés à chaque appel.
- La machine était chargée (charge de 6 à 9 pour quatre cœurs) : les délais en ms sont des ordres de grandeur. La fenêtre au repos s'est fermée entre 30 et 150 ms selon les cas.

## 2. Relevé avant et après — #722

Départ : primes, II-1, 8 lignes, dernière ligne 131,22 / 117,37. σ_USP avec cette ligne : 0,1115.
- « Refus grille » : « Calcul non lance : la grille de saisie est en cours de mise a jour », moteur non appelé.
- « Refus valeurs » : valeurs manquantes, moteur non appelé.

| Scénario | Écran au clic | **Avant** : reçu par `run_engine()` → rendu | Écran final avant | **Après** : reçu → rendu |
|---|---|---|---|---|
| **Au repos** | | | | |
| Retrait, ajout, relance à 0 et 50 ms | 7 lignes | 8 lignes, 131,22 → **0,1115, faux** | 8ᵉ ligne vide | non appelé → refus grille |
| Idem à 150, 300, 600 ms | 8ᵉ ligne vide | non appelé → refus valeurs | 8ᵉ ligne vide | non appelé → refus valeurs |
| Retrait, ajout, relance, d'un seul trait | 8 lignes, 131,22 | 8 lignes, 131,22 → **0,1115, faux** | 8ᵉ ligne vide | non appelé → refus grille ; ajout refusé avec notification |
| Double clic sur Ajouter (souris, puis 0, 30, 60 ms), relance 2 s après | 8 ou 9 lignes, dernière vide | non appelé → refus valeurs | lignes vides | non appelé → refus valeurs ; lignes vides |
| Double clic sur Ajouter, relance immédiate | dernière ligne vide | non appelé → refus valeurs | dernière ligne vide | non appelé → refus grille ou valeurs |
| Ajout, reserve2, retour, relance, d'un seul trait | 7 lignes | 8 lignes, 131,22 → **0,1115, faux** | 8ᵉ ligne vide | non appelé → refus grille |
| Ajout et reserve2 d'un seul trait, attente, retour, relance à 0 et 60 ms | triangle pas encore remplacé | 8 lignes, 131,22 → **0,1115, faux** | 8ᵉ ligne vide | non appelé → refus grille |
| Ajout, reserve2 à 100 ms, attente, retour, attente, relance | **131,22 réapparue** (1 passage sur 2) | 8 lignes, 131,22 → **0,1115, année retirée revenue** | 131,22 | non appelé → refus valeurs ; jamais réapparue |
| **Pendant un calcul** | | | | |
| Retrait, ajout, relance | écran figé, 131,22 | 8 lignes, 131,22 → **0,1115, faux** | 8ᵉ ligne vide | non appelé → refus grille ; retrait fait, ajout refusé avec notification |
| … puis nouvelle relance au repos | avant : 8ᵉ vide ; après : 7 lignes | non appelé → refus valeurs | 8ᵉ ligne vide | 7 lignes → refus du moteur (T = 8 > 7) |
| Retrait, double clic sur Ajouter, relance | écran figé, 131,22 | non appelé → refus valeurs | 9 lignes | non appelé → refus grille |
| T = 7, année 8 déjà retirée : ajout, relance | 7 lignes | 8 lignes, 131,22 → **0,1145, faux** | 8ᵉ ligne vide | non appelé → refus grille |
| Retrait, ajout, reserve2, retour, relance | écran figé, 131,22 | 8 lignes, 131,22 → **0,1115 ; 131,22 réapparue** | 131,22 | non appelé → refus grille |
| **Calcul du triangle en cours** (ajout et reserve2 envoyés ensemble avant lui) : retour, relance | triangle | 8 lignes, 131,22 → **0,1115, faux** | 8ᵉ ligne vide | non appelé → refus grille |
| Idem, reserve2 100 ms après l'ajout | triangle | non appelé → refus valeurs | 131,22 réapparue | non appelé → refus grille |

- **Constat d'origine reproduit autrement** : la réapparition de 131,22 après un double clic sur « Ajouter » (`audit-6`) n'a pas été revue. Je l'obtiens avant correction par l'aller-retour de méthode.
- **Ajout non lié sur `54183fd`** (après `d70135c`, avant `c351605`) : 0,1115 faux à 0, 60 et 150 ms, et pendant le calcul du triangle à 700 ms. Il faut que « Ajouter » et le changement de méthode partent ensemble. Avec 20 ms ou plus entre les deux, ce commit refuse.

## 3. Relevé avant et après — #723

« Refus liste » : « Calcul non lance : la liste des segments est en cours de mise a jour… verifier le segment affiche », moteur non appelé.

| Scénario | Écran au clic | **Avant** : reçu → rendu | **Après** : reçu → rendu | Écran final |
|---|---|---|---|---|
| **Au repos** | | | | |
| Témoin II-3 | II-3 | II-3 → 0,1252 | II-3 → 0,1252 | II-3 |
| II-3 puis XIV, relance à 0 et 30 ms | XIV, liste de l'annexe II sur 3 | **XIV-3 → 0,1150, faux** | non appelé → refus liste | XIV-1 |
| Idem à 60, 100, 150, 250, 600 ms | XIV-1 | XIV-1 → refus du moteur (péréquation) | idem | XIV-1 |
| XIV-3 puis II, relance à 0 ms | II, liste de XIV sur 3 | **II-3 → 0,1252, faux** | non appelé → refus liste | II-1 |
| II-3, XIV, II à 0 ou 30 ms, relance 0 à 30 ms après | II-3 | II-3 → 0,1252, **sans signal** | II-3 → 0,1252, **signal (segment)** | II-1 |
| II-3, XIV, II entre 60 et 600 ms, relance tant que la liste n'a pas suivi | II, liste de XIV sur 1 | II-1 → 0,1115 | non appelé → refus liste | II-1 |
| Idem, liste à jour | II-1 | II-1 → 0,1115 | II-1 → 0,1115 | II-1 |
| **Pendant un calcul** | | | | |
| II-3 puis XIV, relance | XIV, liste de l'annexe II sur 3 | **XIV-3 → 0,1150, faux** | non appelé → refus liste | XIV-1 |
| … puis nouvelle relance au repos | XIV-1 | XIV-1 → refus du moteur | idem | XIV-1 |
| II-3, XIV, II, relance | II-3 (écran figé) | II-3 → 0,1252, **sans signal** | II-3 → 0,1252, **signal (segment)**, État « Segment = 3 » | II-1 |

Après un refus, l'État dit « Calcul refuse : aucun resultat n'est produit (voir le bandeau). », au lieu d'« Aucun calcul lance. » avant.

**Complément sur le champ T**, mis à jour par l'application (`s_profondeur.js`, après seulement, 14 passages) : le moteur a toujours reçu le T et le nombre de lignes montrés au clic, ou n'a pas été appelé.

## 4. #724 à #726 et mineurs

| Point | Avant | Après |
|---|---|---|
| **#724**, deux clics à 0 / 60 / 300 / 500 ms (relevé de 12 s, deux passages) | 0 et 60 ms : 35 à 44 dessins, encore en cours à la fin ; 300 ms : 31 dessins au premier passage, 2 au second ; 500 ms : 2. Sélection fausse à 60 ms (deux passages) et à 300 ms (un passage) | 0 dessin, état final juste aux quatre délais |
| « Tout conserver » | 54 cases, **49 lignes** | **54 cases, 54 lignes** |
| Réserve n° 1, δ̂ intérieur | aucune ligne sur ratios bruts affichée | les 5 lignes affichées avec leur verdict, p de Monte-Carlo comme le dit l'aide |
| Aide | « p-values exactes et asymptotiques sont valides » | phrase retirée, règle R15 présente ; lisible, longue (six phrases) |
| **#725**, signal pour 25 modifications | α seul, dans l'État seulement | signalé 25 fois sur 25, même texte en tête et dans l'État, levé au retour |
| Signal, autres contrôles | — | visible sur les cinq onglets ; aucun signal pendant ou juste après six calculs ; aucun quand T change sous la réserve n° 2, où il est sans effet |
| Noms des CSV | `usp_tests_T8_B99.csv`, `usp_calibration_T8.csv` | `usp_tests_premium_II-1_20261230_180355.csv`, etc. ; contenu identique (md5) sur les quatre fichiers comparés |
| **#726**, import avant déclaration, puis calcul | bandeau rouge « ne passent pas les controles » maintenu à côté de σ_USP | statut vert de lecture ; le refus n'est que dans l'aperçu, et disparaît à la déclaration |
| **#726**, import d'un triangle, retour aux primes | « Triangle 8 x 8 importe » au-dessus des séries | statut du triangle absent ; celui des séries reparaît |
| 6 m-8, notification du retrait | 1234568 | 1234567,89 |
| 6 m-9, État après un refus | « Aucun calcul lance. » | « Calcul refuse… » |
| 6 m-12, commentaire (lu) | faux | juste |
| I m-2, texte de progression | « …(bootstrap parametrique) au régime intérieur… » | deux phrases distinctes, « Si δ estimé est intérieur… » |
| I m-8, libellés de segments | coupés à 40 caractères | entiers |

Les 25 modifications : données (x, y, valeur vide, ajout, retrait, import, cellule du triangle), méthode, segment, périmètre, date, quatre déclarations, T, B, α, graine, marges θ et Δ, σ manuel.

**Largeurs 1280, 1366 et 1920 px** : liste ouverte sans option coupée (libellé le plus long : 67 caractères, deux lignes) ; bandeau du signal sur une ligne ; aucun débordement de page.

**Graphiques et tables** : les 29 graphiques des deux méthodes ont des données tracées identiques avant et après, sous plotly.js 2.11.1. Les tables des onglets Tests (vue par défaut) et Calibration sont identiques.

**Rapport figé** :
- Sélection modifiée (Durbin-Watson sur ratios bruts coché, celui sur z_t retiré), puis relance : la sélection est gardée. Les 47 lignes du rapport sont celles de l'écran, dans le même ordre.
- L'annexe liste les 7 tests exclus. Durbin-Watson sur z_t y figure avec son verdict et le motif « test non conservé dans la sélection ».
- Rapport par défaut : identique avant et après, hors durée du calcul et heure de génération.

## 5. Points de contrôle

| Point | Verdict | Appui |
|---|---|---|
| Disposition, aucun calcul sans clic | conforme | journal : aucun appel hors clic |
| Onglet Données | conforme | § 2, § 4 ; refus et retraits notifiés, rien de modifié en silence |
| Onglet Tests | conforme | 54/54 ; table identique avant et après |
| Onglets graphiques | conforme | données identiques ; aucun tracé touché par le diff |
| Calibration | conforme | tables et CSV identiques |
| Aucun calcul hors du moteur | conforme | diff lu en entier ; `recherche_calcul.sh` : aucune ligne. `entrees_differentes()` compare par `identical()`, sans tolérance, et signale les listes vides |
| Messages | conforme | motifs lisibles, aucune erreur R brute |
| Rapport figé (§ 5.6) | conforme | § 4 |

Le clic et le signal partagent une seule liste d'entrées (`entrees_panneau()`, `app.R`) : ce qui est comparé est ce que le moteur a reçu.

## 6. Mineurs (une ligne chacun, critère ADR 0018 : aucun)

- À 1280 px, la flèche de la liste des segments touche la fin des libellés les plus longs (`largeur-1280-II-apres.png`) ; le texte reste lisible.
- Pendant un calcul, « Retirer » puis « Ajouter » : le retrait est fait, l'ajout refusé. La notification le dit, le bandeau de refus non.

Aucune issue proposée.

## 7. Non couvert

- Poste Windows, données réelles, classeurs Excel, impression.
- Rapport figé interactif : seule la version PNG a été ouverte après sélection modifiée.
- Une erreur JavaScript « GLOBAL is not defined » subsiste, identique avant et après ; elle vient du paquet plotly (`audit-6`, § 4).
- `.tex` : l. 598-606 et 11220-11234 relues, toujours exactes ; je n'ai pas relu le reste du document.
- La batterie de tests n'a pas été relancée : elle relève d'`audit`.

## 8. Pièces à verser

Dossier : `/tmp/claude-0/s/640476571211/scratchpad/ar-c24/`

- `scripts/` : `jouer.sh` (lance l'application, joue le scénario, arrête le serveur), `lancer.R`, `commun.js`, `s722.js`, `s723.js`, `s724.js`, `s725.js`, `s726.js`, `s_mineurs.js`, `s_profondeur.js`, `largeurs.js`, `graphiques.js`, `rapport_defaut.R`, `recherche_calcul.sh`. Aucun chemin de session. Prérequis et variables en tête de `jouer.sh`.
- Exemple : `scripts/jouer.sh apres <copie> s722.js 17501 calcul`. `s724.js` et `s726.js` prennent en dernier argument le dossier `tests/donnees`.
- `sorties/` : `repos/` et `calcul/` (relevé, avec journaux ; `inter` = `54183fd`), `repos1/` (premier passage de #722 au repos), `autres/`. À ne pas verser en entier : 11 Mo, dont les rapports HTML et les CSV.
- `captures/` : `s722-calcul-*`, `s723-calcul-*`, `s723-retour-*`, largeurs et bandeaux.

Serveurs arrêtés, copies de travail supprimées, dépôt non modifié. Un dossier non suivi, `docs/revues/20261230-c2-4-saisie-et-etat/`, est apparu dans `/home/user/outil_usp` pendant la revue ; il n'est pas de moi.
