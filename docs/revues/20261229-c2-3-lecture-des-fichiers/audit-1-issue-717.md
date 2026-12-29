# Audit léger, issue #717 : lecture d'un CSV par `engine_lire_csv()`

**Objet** : `git diff a3d7f5c2..2e3e8c38` (`3b7134e4` moteur, `2e3e8c38` app). `R/engine.R` md5 `25d9e5802edd8c14ddb1ebf8120b0706`. R 4.3.3, Linux, `LC_ALL=C.UTF-8`.

## Verdict : conforme avec réserves

- **Aucun constat bloquant ni majeur. Six mineurs.** Rien ne s'oppose à la demande de visa.
- **À dire au mainteneur au moment du visa** : m-1 (deux lectures fausses qui restent, que la règle ne peut pas voir) et m-2 (une forme de fichier juste désormais refusée, absente du tableau).
- **Incident de ma part, réparé** : voir la fin du rapport.

## Constats

### Bloquants, majeurs
Aucun.

### Mineurs

**m-1. Deux lectures fausses et silencieuses subsistent quand le nombre de champs reste cohérent.**
- Emplacement : `R/engine.R`, `usp_lire_vecteur()` et `engine_lire_csv()`.
- Mesure (`sil.R`, primes, segment II-1, données brutes, B = 99) :

| Fichier | Lu | σ_USP rendu | σ_USP voulu |
|---|---|---|---|
| Vecteurs en ligne, `104,2,102,25,…` (cinq valeurs à virgule décimale, `sep = ","`), avant comme après | T = 10, `ok = TRUE` | 0,4835391791 | 0,08881703045 (T = 5) |
| Séries `t,xt,yt,note`, ligne 6 = `5,118,41,88.96` (virgule décimale et note omise) | xt = 118, yt = 41, `ok = TRUE` | 0,1705971572 | 0,1114524114 |

- Pourquoi mineur : ces deux défauts existaient avant le diff et ne sont pas décidables sur la forme (`104,2,102,25` est aussi une série valide de quatre valeurs). Le premier ne touche ni l'application ni le README. Le second demande deux fautes qui se compensent sur la même ligne.
- L'effet porte toutefois sur σ_USP : critère E1 de l'ADR 0018 si on le jugeait marquant.
- Suggestion : une phrase de limite au `.tex` lors du passage de `docwriter`, et ne pas écrire que toute virgule décimale est détectée. Pas de code.

**m-2. Triangle juste, tronqué en bloc à droite : refusé, et ce cas n'est pas dans le tableau.**
- Emplacement : `engine_lire_csv()`, règle de longueur.
- Mesure (`t20.R`) : triangle 20 × 20 dont les lignes 18 à 21 du fichier ont 20 champs au lieu de 21. Avant, il était lu à l'identique du fichier complet (`identical` : TRUE). Après : « la ligne 1 du fichier compte 21 valeur(s)… (ligne(s) 18 : 20, 19 : 20, 20 : 20, 21 : 20) ».
- Portée : de mémoire, Excel omet les séparateurs finaux par blocs de 16 lignes. **Non vérifié ici**, faute d'Excel. Si c'est exact, un export CSV d'Excel de plus de 15 années peut être refusé. T = 8 n'est pas concerné.
- Pourquoi mineur : le refus applique le critère de l'issue (« ligne de longueur différente où qu'elle soit »), il est motivé, et il renvoie au classeur. Le § 2 du tableau montre déjà ce type de refus (« triangle sans les virgules de fin de ligne »).
- Le mainteneur peut en être informé. LibreOffice 24.2 exporte des lignes complètes : triangle 20 × 20 et séries à notes `5"`, relus avec `ok = TRUE`.

**m-3. Dernière ligne parasite : le motif de longueur remplace celui de l'interprétation.**
- Cas : octet Ctrl-Z, espace insécable seul, `""` seul, ou `Total` sans séparateur en fin de fichier. Avant, la ligne était lue comme une année de plus. Elle est maintenant refusée par « (ligne(s) 7 : 1) » (`man.R`).
- Le numéro de ligne est juste. Une ligne finale `""` est inoffensive, mais aucun export essayé n'en écrit.

**m-4. Commentaire inexact.**
- L'en-tête d'`engine_lire_csv()` dit qu'un fichier vide « leve une erreur ordinaire ». C'est vrai avec `entete = TRUE` (`no lines available in input`), faux avec `entete = FALSE` : un tableau sans ligne est rendu.
- Sans conséquence : `usp_lire_vecteur()` refuse ensuite (« Aucune valeur numerique exploitable »).

**m-5. `CONTEXT.md`, « Refus motivé de lecture » : décrit encore le seul classeur.**
- Déjà listé par le coder dans sa surface d'impact. À faire avec la documentation de fin de branche.

**m-6. Lecture environ dix fois plus lente, sans effet pratique.**
- 100 000 lignes (1,3 Mo) : 0,03 s avant, 0,31 s après. 500 000 lignes (6,7 Mo) : 0,29 s puis 2,2 s.

## Épreuves

### Lecture
- **Tirage aléatoire** (`fuzz.R`) : 40 000 textes courts (virgules, guillemets, `\n`, `\r\n`, tabulations, `\`, `#`), lus avec et sans en-tête, comparés à un analyseur écrit à part.
  - Résultat : 6 116 lectures acceptées, 10 différences, aucun avertissement.
  - Les 10 ont la même forme : une dernière ligne `""` sans fin de ligne, que mon analyseur oublie et que le moteur garde. **Aucune cellule fausse.**
- **Encodage et locale** : octet `E9` avant une virgule, un guillemet ou une fin de ligne, et BOM devant un en-tête cité contenant une virgule : lus comme avant. Cellules identiques sous `LC_CTYPE=C`. Latin-1 non éprouvé, locale absente du conteneur.
- **Options de session** (`encoding`, `OutDec`, `stringsAsFactors`, `warn = 2`, `scipen`, `digits`) : tableau identique.
- **Connexions** : aucune laissée ouverte après 200 appels, refus et erreurs compris ; options restituées.
- **Chemins** : absent, `NULL`, nombre et dossier donnent une erreur ordinaire. Un chemin contenant `%` et une espace est cité correctement.
- **`usp_lire_vecteur()`** : `sep = ""`, tabulation, espaces doubles et titre au-dessus de la série : même résultat qu'avant.
- **README** : les deux lignes, exécutées sur les fichiers du dépôt, rendent `TRUE 8` et `TRUE 8 8`.

### Architecture
- Aucun calcul dans `app.R`, aucune dépendance nouvelle (`utils` était déjà employé), une seule fonction du moteur lit un tableau.
- `lire_tableau()` et le README n'ont plus de recette propre.

### Tests
- **Aucun test affaibli.** Assertions retournées ou adaptées :
  - ligne courte acceptée, maintenant refusée (#518) ;
  - ligne 1 vide, au nouveau motif (#522) ;
  - `a,b` au-dessus de `1,2,3` (#95) : ancien motif gardé sur un fichier voisin, nouveau motif ajouté ;
  - garde `row.names`, remplacée par une garde plus large avec cas négatif.
- **Mutations** : 12 défauts injectés un à un, contrôlés par `test_lecture_csv.R`, 11 détectés. Le douzième (retrait de `row.names = NULL`) ne change rien, les longueurs inégales étant refusées avant.

| Vérification | Résultat |
|---|---|
| `test_lecture_csv.R` | 51 / 51 |
| `test_outdec.R` | 106 / 106 |
| `test_application.R` | 190 / 190 |
| `test_application_partie_2.R` | 160 / 160 |
| `test_merz_wuthrich_trapeze.R` | 166 / 166 |
| `test_controles_entree.R` | 518 / 518 |
| Commit `3b7134e4` seul : `test_outdec.R`, `test_lecture_csv.R`, `test_application.R` | 102, 51 et 188, 0 échec |
| `concordance_doc_moteur.R --strict`, aux deux commits | 0 écart |
| `comparer_references.R --seuil 0` | sept cas conformes, 0 feuille non strictement identique |

Non relancées : la batterie complète, sur consigne, et `test_reproductibilite.R`. Le volet `identical()` entre deux exécutions n'est donc pas vérifié ici.

### Tableau avant / après
- Le moteur d'avant, `a3d7f5c2`, est atteignable depuis `origin/main`. Les md5 du moteur et de l'`app.R` d'avant, du moteur d'après et des trois fichiers annexes sont exacts.
- **Rejoué en entier**, avec un seul processus : `CONTROLES OK`. Aucune ligne de résultat, de motif ou de contrôle ne diffère. Seules changent la commande, le HEAD, la durée et le md5 du script (nombre de processus réduit dans ma copie).
- Les 13 cas négatifs passent par les fonctions de jugement réelles, et chacun des 12 motifs en a au moins un.
- La provenance indique « arbre de travail modifié, script non suivi » : normal pour un relevé fait avant le commit, et le md5 du script est celui du fichier commité.

## Questions pour `actuary`
Aucune : le diff n'ajoute ni ne modifie aucun `detail` ni aucune `reference` du registre des tests.

## Incident pendant l'audit
- **Ce qui s'est passé** : `audit717` est un worktree lié. Mes copies partageaient donc son `.git`, et un `git checkout 3b7134e4` lancé dans l'une d'elles a déplacé le HEAD et l'index d'`audit717`. C'est contraire à la consigne de ne rien y écrire.
- **Étendue** : ses fichiers n'ont pas changé (aucun écart avec `2e3e8c38`). Le dépôt principal, `regen` et les branches ne sont pas touchés.
- **Réparation** : HEAD et index remis à `2e3e8c38` (`git update-ref --no-deref HEAD`, `git read-tree`), `git status` vide. Il en reste des lignes dans le reflog de ce worktree. Le lien `.git` de mes copies est supprimé.
- **Pour la suite** : une copie `cp -r` d'un worktree n'est pas isolée ; employer `git clone`.

Scripts et journaux : `/tmp/claude-0/s/743482382977/scratchpad/aud717/` (`fuzz.R`, `man.R`, `sil.R`, `t20.R`, `mut.py`, `tab.md`, `refs.log`, `*.log`).
