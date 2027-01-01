# Tableau avant / après — T, delta_equiv et theta_equiv au format integer64, refusés en appel direct (issue #771)

## Ce qui change

Le paquet `bit64` code les grands entiers dans un format propre, `integer64` (par exemple un décompte lu dans une base de données). Le moteur acceptait ce format, sans message, pour trois paramètres d'un appel direct :

- le nombre d'années T, avec `bit64` chargé : il était ignoré, et toutes les années étaient lues (σ_USP faux, paragraphe 1) ;
- la marge `delta_equiv` du test d'équivalence (p-value fausse, paragraphe 2). Sans `bit64`, elle était lue comme presque nulle. Avec lui, elle était bien lue, mais la constante estimée à laquelle on l'ajoute perdait ses décimales ;
- la marge `theta_equiv`, sans `bit64` : 1, valeur non admise, était accepté et lu comme presque nul (p-value fausse, paragraphe 3).

L'outil refuse maintenant ce format pour ces trois paramètres, que `bit64` soit chargé ou non. Il le refusait déjà pour B, la graine, le seuil, l'écart-type standard et le segment. Le motif de T et de `delta_equiv` dit de charger `bit64` avant de convertir la valeur : sans lui, `as.double()` rend une valeur fausse.

L'application n'est pas concernée : elle ne transmet que des nombres ordinaires. Avec des nombres ordinaires, aucun résultat ne change (paragraphe 5).

**Le coût** : des appels qui rendaient le bon σ_USP sont refusés aussi, une marge en `integer64` (paragraphes 2 et 3), et un T en `integer64` égal au nombre d'années fournies (dernière ligne du paragraphe 1).

## 1. Nombre d'années T en `integer64`, `bit64` chargé

| Jeu | Méthode | Paramètre | Années lues avant | σ_USP avant | σ_USP du même T en nombre ordinaire | TOST avant (p, verdict) | TOST du même T en nombre ordinaire | Après |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `donnees_ln.csv` | primes | `T = as.integer64(6)` | 8 | 0,1114524114 | 0,1178034897 | 0,4651, INFO | 0,6043, INFO | refusé |
| `donnees_ln.csv` | primes | `T = as.integer64(5)` | 8 | 0,1114524114 | 0,1196520418 | 0,4651, INFO | 0,5752, INFO | refusé |
| `donnees_ln.csv` | réserve n° 1 | `T = as.integer64(6)` | 8 | 0,1073524114 | 0,1121034897 | 0,4651, INFO | 0,6043, INFO | refusé |
| `donnees_ln_interieur.csv` | primes | `T = as.integer64(6)` | 8 | 0,08713086786 | 0,09339447358 | 0,1313, ALERTE | 0,1674, INFO | refusé |
| `donnees_ln.csv` | primes | `usp_charger()`, `T = as.integer64(6)` | 8 | 0,1114524114 | 0,1178034897 | 0,4651, INFO | 0,6043, INFO | refusé |
| `donnees_ln.csv` | primes | `T = as.integer64(8)` | 8 | 0,1114524114 | 0,1114524114 | 0,4651, INFO | 0,4651, INFO | refusé |

## 2. Marge `delta_equiv` en `integer64`

| Jeu | Méthode | Paramètre | `bit64` | σ_USP avant | TOST avant (p, verdict) | TOST de la même marge en nombre ordinaire | Après |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `donnees_ln.csv` | primes | `delta_equiv = as.integer64(9)` | chargé | 0,1114524114 | 0,4574, INFO | 0,4615, INFO | refusé |
| `donnees_ln.csv` | primes | `delta_equiv = as.integer64(9)` | non chargé | 0,1114524114 | 0,5255, INFO | 0,4615, INFO | refusé |
| `donnees_ln.csv` | primes | `delta_equiv = as.integer64(20)` | chargé | 0,1114524114 | 0,3813, INFO | 0,3852, INFO | refusé |
| `donnees_ln.csv` | réserve n° 1 | `delta_equiv = as.integer64(9)` | chargé | 0,1073524114 | 0,4574, INFO | 0,4615, INFO | refusé |
| `donnees_ln_interieur.csv` | primes | `delta_equiv = as.integer64(9)` | chargé | 0,08713086786 | 0,1323, ALERTE | 0,1363, ALERTE | refusé |
| `donnees_ln_interieur.csv` | primes | `delta_equiv = as.integer64(9)` | non chargé | 0,08713086786 | 0,6395, INFO | 0,1363, ALERTE | refusé |

Le verdict du TOST d'avant différait de celui du nombre ordinaire dans 1 ligne(s) du paragraphe 1 et 1 ligne(s) du paragraphe 2.

## 3. Marge `theta_equiv` en `integer64`, `bit64` non chargé

| Jeu | Méthode | Paramètre | σ_USP avant | TOST avant (p, verdict) | TOST sans marge fournie (theta = 0,10) | theta = 1 en nombre ordinaire | Après |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `donnees_ln.csv` | primes | `theta_equiv = as.integer64(1)` | 0,1114524114 | 0,5255, INFO | 0,4651, INFO | refusé | refusé |
| `donnees_ln_interieur.csv` | primes | `theta_equiv = as.integer64(1)` | 0,08713086786 | 0,6395, INFO | 0,1313, ALERTE | refusé | refusé |

`bit64` chargé, `theta_equiv` en `integer64` était déjà refusée, par le même motif (test unitaire de #771).

## 4. Déjà refusés : le motif seul change

| Jeu | Méthode | Paramètre | `bit64` | Motif avant |
| --- | --- | --- | --- | --- |
| `donnees_ln.csv` | primes | `T = as.integer64(6)` | non chargé | Profondeur T = structure(2.96439387504748e-323, class = "integer64") : un nombre entier d'annees est attendu (annexe XVII, B/C(2)(b)) ; la serie n'est pas tronquee. |
| `donnees_ln.csv` | primes | `usp_charger()`, `T = as.integer64(6)` | non chargé | Profondeur T = structure(2.96439387504748e-323, class = "integer64") : un nombre entier d'annees est attendu ; la serie n'est pas tronquee. |
| `donnees_ln.csv` | primes | `T = as.integer64(12)` | chargé | Profondeur T = 5.928788e-323 superieure au nombre d'annees fournies (8). |

## 5. Nombres ordinaires : inchangés

| Jeu | Méthode | Paramètre | T ou années | σ_USP avant | σ_USP après | TOST (p, verdict) | Objets identiques |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `donnees_ln.csv` | primes | ni T ni marge | 8 | 0,1114524114 | 0,1114524114 | 0,4651, INFO | oui |
| `donnees_ln.csv` | primes | `T = 6` | 6 | 0,1178034897 | 0,1178034897 | 0,6043, INFO | oui |
| `donnees_ln.csv` | primes | `T = 6L` | 6 | 0,1178034897 | 0,1178034897 | 0,6043, INFO | oui |
| `donnees_ln.csv` | primes | `T = 8` | 8 | 0,1114524114 | 0,1114524114 | 0,4651, INFO | oui |
| `donnees_ln.csv` | primes | `T = 5` | 5 | 0,1196520418 | 0,1196520418 | 0,5752, INFO | oui |
| `donnees_ln.csv` | primes | `delta_equiv = 9` | 8 | 0,1114524114 | 0,1114524114 | 0,4615, INFO | oui |
| `donnees_ln.csv` | primes | `delta_equiv = 9L` | 8 | 0,1114524114 | 0,1114524114 | 0,4615, INFO | oui |
| `donnees_ln.csv` | primes | `delta_equiv = 20` | 8 | 0,1114524114 | 0,1114524114 | 0,3852, INFO | oui |
| `donnees_ln.csv` | primes | `T = 6`, `delta_equiv = 9` | 6 | 0,1178034897 | 0,1178034897 | 0,6039, INFO | oui |
| `donnees_ln.csv` | réserve n° 1 | `T = 6` | 6 | 0,1121034897 | 0,1121034897 | 0,6043, INFO | oui |
| `donnees_ln.csv` | réserve n° 1 | `delta_equiv = 9` | 8 | 0,1073524114 | 0,1073524114 | 0,4615, INFO | oui |
| `donnees_ln_interieur.csv` | primes | ni T ni marge | 8 | 0,08713086786 | 0,08713086786 | 0,1313, ALERTE | oui |
| `donnees_ln_interieur.csv` | primes | `T = 6` | 6 | 0,09339447358 | 0,09339447358 | 0,1674, INFO | oui |
| `donnees_ln_interieur.csv` | primes | `delta_equiv = 9` | 8 | 0,08713086786 | 0,08713086786 | 0,1363, ALERTE | oui |
| `donnees_ln.csv` | primes | `usp_charger()`, `T = 6` | 6 | 0,1178034897 | 0,1178034897 | 0,6043, INFO | oui |
| `triangle_mw.csv` | réserve n° 2 | ni T ni marge | 8 | 0,04977646129 | 0,04977646129 | — | oui |

## 6. Textes complets des motifs

- Profondeur T de classe integer64 (entiers du paquet bit64) : ce format n'est pas admis pour ce parametre. Charger d'abord bit64 (loadNamespace("bit64")), puis fournir un nombre ordinaire, as.double(T) ; sans bit64, cette conversion rend une valeur fausse. La serie n'est pas tronquee.
- Marge Delta du test d'equivalence (delta_equiv) de classe integer64 (entiers du paquet bit64) : ce format n'est pas admis pour ce parametre. Charger d'abord bit64 (loadNamespace("bit64")), puis fournir un nombre ordinaire, as.double(delta_equiv) ; sans bit64, cette conversion rend une valeur fausse.
- Marge theta du test d'equivalence (theta_equiv) = structure(4.94065645841247e-324, class = "integer64") : un nombre fini, 0 < theta < 1 (fraction de la perte moyenne), est attendu.

## Contrôles

| Contrôle | Cas | Résultat |
| --- | --- | --- |
| T ignoré avant, σ_USP faux : refusé après | 5 / 5 attendus | tenu |
| T égal au nombre d'années, résultat juste avant : refusé après | 1 / 1 attendus | tenu |
| marge Delta, p du TOST fausse et σ_USP juste avant : refusé après | 6 / 6 attendus | tenu |
| p du TOST d'avant expliquée : marge nulle sans `bit64`, constante sans ses décimales avec lui (à 1e-12) | 6 / 6 attendus | tenu |
| marge theta = 1, calculée avant : refusé après, comme le nombre ordinaire | 2 / 2 attendus | tenu |
| déjà refusés : motif nouveau | 3 / 3 attendus | tenu |
| nombres ordinaires : objets identiques au bit | 16 / 16 attendus | tenu |
| Témoins des cas négatifs (entrées non altérées, aucun motif) | 7 | oui |
| Cas négatifs détectés (motifs rendus exactement égaux aux attendus) | 14 | oui |
| Motifs de jugement couverts par un cas négatif | 12 | oui |

| Altération | Motifs attendus | Détectée |
| --- | --- | --- |
| objet réduit, jugé inchangé | resultat absent ou presque vide | oui |
| refus jugé inchangé | resultat absent ou presque vide | oui |
| T ignoré, jugé inchangé | objets differents | oui |
| entier64 calculé après comme avant | calcule apres ; motif de refus inattendu | oui |
| T ignoré, déclaré juste | effet d'avant autre que declare | oui |
| marge Delta, déclarée à σ_USP faux | effet d'avant autre que declare | oui |
| refus d'avant, jugé comme un calcul | calcul d'avant ou de comparaison presque vide | oui |
| refus de T au motif de la marge | motif de refus inattendu | oui |
| refus par un défaut de calcul | defaut de calcul intercepte | oui |
| marge lue avec `bit64`, déclarée presque nulle | p d'avant autre que la cause declaree | oui |
| theta, calcul d'avant d'un autre jeu | sigma_USP d'avant autre que sans marge | oui |
| theta ordinaire recevable, déclaré refusé | nombre ordinaire non refuse, ou motif change | oui |
| calcul d'avant, jugé déjà refusé | calcule avant | oui |
| motif d'avant gardé | motif inchange ; motif de refus inattendu | oui |

## Provenance

| Grandeur | Valeur |
| --- | --- |
| Date | 2027-01-01 |
| Commande | `LC_ALL=C.UTF-8 Rscript tests/tableau_parametres_entier64.R --coeurs 2 --avant 9b6585dd7089b3f11656a862e9aeafee52d979b6 --md5-avant cbd59529e7d67799b9bcbafb09c8a317 --sortie docs/tableaux/20270101-issue771-parametres-entier64.md` (racine du dépôt) |
| Moteur avant | `R/engine.R` de `9b6585dd7089b3f11656a862e9aeafee52d979b6` (`git show`), md5 `cbd59529e7d67799b9bcbafb09c8a317` |
| Moteur après | `R/engine.R` de l'arbre de travail, md5 `3a07c6041b1b2d42bb4a5df9c7d5c098` (le relevé ne vaut que pour ce fichier) |
| Autres fichiers (arbre de travail) | `R/charger_moteur.R` md5 `5ed6226c768d5ad781ea03a7306ccc11` ; `tests/outils_tests.R` md5 `4b530d6e711bd308978d2f010c8061b0` ; `tests/outils_classes_simulees.R` md5 `10674e44395257b52e6f3988f8951f4a` ; `tests/tableau_parametres_entier64.R` md5 `d731f53b1ab61a1119a1be767eb4dc87` |
| HEAD à l'exécution | `9b6585dd7089b3f11656a862e9aeafee52d979b6 (arbre de travail modifié)` |
| Format `integer64` | simulé (`tests/outils_classes_simulees.R`) ; « chargé » : méthodes de `bit64` réduites, posées le temps du calcul |
| R, plateforme | R version 4.3.3 (2024-02-29) ; Ubuntu 24.04.5 LTS ; BLAS : /usr/lib/x86_64-linux-gnu/blas/libblas.so.3.12.0 |
| Paramètres | segment II-1 ; primes, données brutes ; B = 99 ; graine 20260831 ; alpha = 0,10 ; date de référence 2026-12-31 |
| Processus, durée | 2 ; 44 s |

CONTROLES OK
