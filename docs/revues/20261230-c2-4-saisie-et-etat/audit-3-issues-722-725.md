# Audit léger du complément de #722 (`c351605`) et de #725 (`72e0027`)

> *Rédigé par l'agent audit (IA), 30/12/2026.* Compte rendu versé tel quel par la session.

# Audit léger : c351605 (#722) et 72e0027 (#725)

**Conclusions**
- **c351605 : conforme.**
- **72e0027 : conforme.**

Aucun constat bloquant ni majeur, aucune question pour `actuary`. J'ai travaillé sur un clone à la tête 72e0027 (R local, `LC_ALL=C.UTF-8`) et n'ai rien écrit dans le dépôt.

## c351605 : changement de méthode

- **Scénario de l'audit précédent : fermé.** Le clic sans liaison est refusé, `run_engine()` n'est pas appelé et la ligne 8 reste vide. Sans l'incrément (mutant m1), 5 assertions échouent, dont celle de ce scénario et celle de la réinitialisation non liée.
- **Double changement rapide.** J'ai simulé une réinitialisation non liée, puis reserve2, puis premium, avec une liaison tardive de la grille reserve2. Sur le code livré, `grille_a_jour()` vaut FALSE et le calcul n'a pas lieu.
- **Au navigateur (Chromium).**
  - Trois changements de méthode à 40 ms d'intervalle : ni refus ni signal ensuite, et σ_USP est identique au clic suivant (0,1115).
  - Changement de méthode puis clic 20 ms après : refus motivé.
- **Conservation de la saisie (#497) : tenue.** `grille_a_jour()` est lu avant l'incrément. Inverser l'ordre (m3) fait échouer 5 assertions, dont 4 étiquetées #497 seul ou avec #567.
- **Boucles : aucune.** L'observateur ne dépend que de `input$methode`.

## 72e0027 : résultat périmé et noms des CSV

**Égalité au bit : prouvée.** L'ancien appel explicite et `do.call("run_engine", e)` donnent des objets `identical()`, hors `metadata$horodatage` et `duree_sec`. Cas couverts :
- premium, reserve1 et reserve2, chacun avec et sans sigma manuel, et des arguments NULL transmis (6 cas) ;
- deux refus : date 2019 et T = NA ;
- deux défauts internes injectés, dans `usp_bootstrap` et `mw_bootstrap`.

`R/engine.R` et `tests/reference/` n'ont pas changé depuis 6908a57.

**Défaut interne et données déparsées : rien à l'écran.**
- `erreur_r` (message, appel, origine, pile) est identique par les deux chemins. Exemple : `appel = usp_bootstrap(fit, B = B, …)`, `pile = usp_bootstrap`.
- `do.call` se trouve avant le cadre du calcul protégé, donc hors de la pile relevée. Le moteur ne contient aucun `match.call`.
- Sept erreurs d'usage provoquées (B NULL, B = 5, alpha, seed, méthode, segment, annexe) ont toutes un `conditionCall` NULL.
- `conserver()` n'envoie `appel` qu'au journal.

**Signal au navigateur.** Les onglets et le bloc État concordent à chaque étape. Un `MutationObserver` a relevé tous les textes apparus dans le bandeau.

| Scénario | Signal |
|---|---|
| Juste après un calcul (3 méthodes, sigma manuel, après import) | aucun |
| Import de 10 années avec décimales longues, puis calcul | « x_t, y_t, profondeur T », sans signal intermédiaire, puis levé |
| T = 7 puis T = 10 après cet import | signalé puis levé (`profondeur_import()` ne reste pas bloquée) |
| T vidé, puis remis à 8 | signalé puis levé |
| Annexe XIV, puis retour à II | « annexe », puis levé |
| Aller-retour de méthode, y compris après import | « methode », puis levé |
| x_1 modifié pendant un calcul à B = 4999 | « x_t » dès la fin du calcul |
| Cellule modifiée ou réinitialisation en reserve2 | « triangle » |

**Entrées illisibles.**
- Un segment non recevable durable n'est pas atteignable depuis l'interface, car la liste est redessinée. Le clic est alors refusé et le résultat retiré.
- Les fonctions lues par le nouvel `observe` n'ont pas de voie d'erreur que j'aie trouvée à la lecture.

**Comparaison vide : exclue.** Les cas négatifs exécutés passent : listes NULL, vides, sans noms ou à noms répétés, et valeur de longueur nulle.

**CSV et architecture.**
- Les noms sont lus dans `res$metadata`, le contenu est inchangé à l'octet et le nom du rapport figé n'a pas changé.
- Aucun calcul quantitatif n'est ajouté hors du moteur : `identical()` après une conversion entier vers double.

**Tests #498 et #504 : non affaiblis.**
- #498 : un α vidé est désormais signalé, ce qui suit le critère de #725.
- #504 : l'assertion est plus stricte. Elle exige zéro appel direct, deux `do.call("run_engine", e)` exacts et une seule construction de `e`. Les envois « méthode et clic » séparés dans deux appels reflètent le nouvel ordre réel.

## Batteries et mutants

- `test_application.R` : 195 sur 195.
- `test_application_partie_2.R` : 238 sur 238.
- `test_rapport_html.R` : exécuté seulement sous m8, soit 342 sur 343, l'échec étant celui attendu du mutant.
- Batterie complète non lancée, comme demandé.

| Mutant | Résultat |
|---|---|
| m1, sans incrément | tué (5) |
| m2, incrément seulement si la grille est à jour | **survit** (238 sur 238) |
| m3, `a_jour` lu après l'incrément | tué (5) |
| m4, sans garde de T | tué (1) |
| m5, sans garde de grille | tué (1) |
| m6, sans garde de segment | tué (2) |
| m7, graine omise de la liste | tué (2) |
| m8, tolérance `all.equal` | tué (1) |

## Mineurs (ADR 0018, critère : aucun), une ligne chacun

- `tests/unitaires/test_application_partie_2.R`, bloc #722 : le mutant m2 survit. Il n'est pas équivalent : dans le scénario du double changement ci-dessus, il calcule sur les champs périmés (x = 1000, 1001, 1002). Le code livré est correct, il manque une assertion « recopie non faite, version tout de même incrémentée ».
- `app.R`, `conserver()` : à la lecture, sans cas rencontré, une erreur R née dans le corps même de `run_engine()` écrirait au journal la première ligne de l'appel déparsé, donc quelques valeurs saisies. Jamais à l'écran.

Fichiers d'essai : `/tmp/claude-0/s/640476571211/scratchpad/audit725.xRzE/` (`eq.R`, `nav.js`, `dbl.R`, `mut.py` et journaux).
