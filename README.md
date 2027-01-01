# Paramètres propres à l'entreprise (USP) — Solvabilité II, annexe XVII

[![CI](https://github.com/Gerard-Garey/outil_usp/actions/workflows/ci.yml/badge.svg)](https://github.com/Gerard-Garey/outil_usp/actions/workflows/ci.yml)

Application R Shiny et moteur de calcul autonome pour le calibrage des USP
(règlement délégué (UE) 2015/35, articles 218 à 220 et annexe XVII).

> **Licence : [PolyForm Noncommercial 1.0.0](LICENSE).** Usage, modification et
> redistribution permis à des fins non commerciales ; tout usage commercial
> requiert l'accord écrit du titulaire (Gerard-Garey). Les textes réglementaires
> de l'Union versionnés à la racine sont hors licence (réutilisation libre avec
> mention de la source). Aucune donnée d'exploitation ne doit être publiée dans
> le dépôt (section « Confidentialité des données »).

## Méthodes couvertes

| Méthode | Section | Entrée | Modèle |
|---|---|---|---|
| Risque de prime | B | vecteurs `xt`, `yt` | lognormal, variance quadratique |
| Risque de réserve n° 1 | C | vecteurs `xt`, `yt` | lognormal, variance quadratique |
| Risque de réserve n° 2 | D | triangle `C(i,j)` | chaîne d'échelle, MSEP à un an (Merz-Wüthrich) |

Périmètres : annexe II (non-vie, 12 segments) et annexe XIV (santé non-SLT, 4 segments).

## Prérequis

- **R ≥ 4.3** (développé et testé avec R 4.3.1).
- Moteur (`R/engine.R`) : R base + `stats` uniquement. Les fichiers Excel
  sont lus par le seul lecteur interne du moteur et écrits par son seul
  écrivain interne, qu'`openxlsx` soit installé ou non (ADR 0020, #604).
  L'archive écrite est compressée par le paquet `zip` s'il est
  installé (importé par `openxlsx`), sinon par `utils::zip()` et la commande
  `zip` du système (#488). Si `zip::zipr()` échoue (vieux paquet `zip`, par
  exemple), l'archive partielle est effacée et `utils::zip()` prend le relais
  quand la commande existe ; sinon, ou si ce repli échoue, l'erreur nomme les
  deux échecs et aucun fichier n'est laissé. Les calculs n'en dépendent pas.
- Lecture xlsx. Le lecteur interne est le seul lecteur de l'outil.
  Avant la lecture, un contrôle de forme du classeur refuse, avec un motif,
  tout ce qui sort du sous-ensemble que l'outil sait lire de façon sûre. Il
  refuse notamment une cible de feuille forgée qui mènerait à une valeur
  fausse et une balise de relation de forme non reconnue (formes de classeur
  hors de ce sous-ensemble : #574, #595 ; détail dans la documentation,
  « Contrôles de qualité des données »). `openxlsx`, déclaré en `Suggests`
  de `DESCRIPTION`, ne sert que de témoin de test, sans effet sur l'outil
  (job « Témoin openxlsx et archive zip » de la CI).
  - Précaution : relire les données affichées avant le calcul
    contre leur source. Le rapport figé donne l'empreinte md5 des données
    du calcul (table « Empreintes », `engine_empreinte()`). Recalculée à
    partir des valeurs de la source, sans le lecteur de l'outil, elle
    révèle une valeur lue de travers ; sa constance entre plateformes est
    attendue, non vérifiée.
- Application : `shiny` ; `plotly` en option (repli automatique sur les
  graphiques de base R). Dépendances déclarées dans `DESCRIPTION` :
  `remotes::install_deps(dependencies = TRUE)` les installe.
- Documentation : une distribution LaTeX (MiKTeX, TeX Live).

## Structure

    app.R                       interface Shiny (aucun calcul quantitatif)
    R/engine.R                  MOTEUR : toute la logique statistique et actuarielle
    R/charger_moteur.R          chargeur du moteur dans un environnement dédié (aucun calcul)
    R/display_helpers.R         formatage et tracés (aucun calcul)
    tests/                      tests unitaires, de reproductibilité et de non-régression
    docs/exigences.md           cahier des charges
    docs/latex/                 documentation de l'outil (.tex et PDF compilé)
    docs/agents/                configuration des agents (issues, libellés, domaine, routage, handoff, revue de version)
    docs/handoff.md             handoff de la dernière branche de travail (ADR 0025)
    .claude/                    Claude Code : sous-agents, règles, skills, workflows, hooks, outils
    AGENTS.md                   consignes de ChatGPT (Codex), contributeur épisodique
    .codex/                     Codex : fiches de rôle, procédures, script de setup (R, TeX Live)
    .github/                    intégration continue, modèles d'issues et de PR, protection de main
    DESCRIPTION                 version de R et dépendances

Non versionnés : `sources/` (textes réglementaires) et les fichiers de données
`usp_*.csv` / `usp_*.xlsx`, potentiellement confidentiels.

## Usage de l'application

    shiny::runApp(".")

Sous Windows, si R n'est pas dans le PATH :

    "C:\Program Files\R\R-4.3.1\bin\Rscript.exe" -e "shiny::runApp('.')"

Au démarrage, l'application charge les fichiers d'échange s'ils existent
(`.xlsx` prioritaire sur `.csv`) ; sinon, des données par défaut :

    usp_donnees_LN.csv        colonnes t, xt, yt          (méthodes lognormales)
    usp_donnees_MW.csv        colonnes i, j0, j1, ...     (triangle Merz-Wüthrich)

La profondeur T est déduite du fichier des séries (méthodes lognormales) ; le triangle garde la dimension de son propre fichier, et seule « Réinitialiser les données » la change (triangle par défaut de T années, T étant plafonné à 40, #194). La limite de 40 années de l'application vaut pour toutes les voies d'entrée : des séries de plus de 40 années ou un triangle de plus de 40 années d'accident sont refusés avec un motif, à l'import (données courantes conservées) comme au démarrage (fichier présent mais refusé, grille vide) (#212, #286). En méthode lognormale, « Réinitialiser les données » charge les 8 années des séries par défaut et ramène le champ T à 8 (#212).

Un triangle à plus d'années d'accident que d'années de développement (trapèze, I > J, #567) se saisit par import, ou par le fichier `usp_donnees_MW` lu au démarrage : « Réinitialiser les données » ne produit que des triangles carrés. La grille prend alors la dimension du trapèze et n'offre que ses cellules observées (i + j ≤ I). Le calcul aboutit avec un avertissement de géométrie, affiché, dès l'import, dans l'aperçu des contrôles de validité placé au-dessus de la grille de l'onglet des données, et parmi les avertissements du calcul : un trapèze ne se distingue pas d'un triangle carré privé de ses dernières colonnes, et le calcul tient pour achevé à la dernière année de développement fournie le développement des années d'accident 0 à I − J.

La date de référence du calcul (`AAAA-MM-JJ`, obligatoire) et, selon la méthode, la déclaration de réassurance non proportionnelle en place (risque de primes) ou de couverture pour développements défavorables qualifiante (risque de réserve n° 1 et n° 2) se saisissent dans le panneau de droite, ainsi que, pour le segment 1 de l'annexe XIV, la déclaration de l'activité au regard d'un système de péréquation (art. 149, trois choix : non soumise, entièrement soumise, soumise en partie ; montrée seulement quand le moteur l'exige ; ADR 0022 et 0024, #634, #670) ; le champ de date est vide au démarrage, sans valeur par défaut, et les déclarations sont sans présélection ; les motifs de refus du moteur (`engine_valider_declarations()`) s'affichent avant le clic sur « Relancer les calculs », dans l'aperçu des contrôles de validité placé au-dessus de la grille de l'onglet des données (#504).

Les textes produits par le moteur (`detail` et motifs des tests, détail des contrôles, messages de validation, libellés de dérogation et de calibration, motifs des graphiques) sont écrits en ASCII, sans accents, avec le point décimal, et l'application les restitue tels quels, alors qu'elle écrit ses propres nombres avec une virgule (#236) : choix délibéré (#294), qui ne modifie ni les références ni les textes cités par la documentation, et évite la conversion à tort des numéros d'article, références et identifiants.

## Usage sans Shiny (revue indépendante)

    source("R/charger_moteur.R")
    charger_moteur()   # charge R/engine.R dans son environnement dédié et expose run_engine()

    # date_reference obligatoire pour les trois methodes : date de reference du
    # SCR, chaine "AAAA-MM-JJ" ; sans elle, ok = FALSE avec un motif (#504)
    # a partir du 30.1.2027 (texte applicable "2026/269"), declarations exigees
    # la ou elles agissent, TRUE ou FALSE, sans valeur par defaut :
    # reassurance_np pour premium sur donnees nettes de II-1, II-4 et II-5 ;
    # cdd_qualifiante pour reserve1 et reserve2 (TRUE refuse, hors du domaine) ;
    # ailleurs, une declaration est consignee sans effet (res$metadata)
    # quelle que soit la date, activite_perequation exigee en XIV-1 (segment 1 de
    # l'annexe XIV), sans valeur par defaut : etat de toute l'activite de
    # l'entreprise dans le segment, a la date de reference, au regard du systeme
    # de perequation designe par le reglement d'execution (UE) 2015/2013
    # (art. 149) :
    #   FALSE          non soumise : ecart type de l'annexe XIV ;
    #   "entierement"  entierement soumise : ecart type de l'acte d'execution
    #                  (2,7 % primes, 5 % reserve) comme parametre standard du
    #                  melange, lecture retenue par l'outil ; avertissement ;
    #   "en_partie"    soumise en partie : refus (choix de perimetre de l'outil) ;
    #   TRUE           refus, avec demande de preciser.
    # ailleurs, consignee sans effet (ADR 0022 et 0024, #634, #670) ;
    # res$metadata$activite_perequation, logique ou chaine, se compare par
    # identical(), jamais par isTRUE()

    # méthode lognormale
    # nature_donnees obligatoire pour premium : "brutes" ou "nettes" (#55)
    res <- run_engine(xt = ..., yt = ..., methode = "premium",
                      segment = 1, annexe = "II", nature_donnees = "brutes",
                      date_reference = "2026-12-31",
                      T = 8, B = 999, seed = 20260831)

    # méthode Merz-Wüthrich
    res <- run_engine(methode = "reserve2", triangle = tri,
                      segment = 1, annexe = "II", date_reference = "2026-12-31",
                      B = 999, seed = 20260831)

    res$parametre_final$sigma_usp
    engine_table_tests(res)

    # lecture d'un fichier CSV par la fonction qu'emploie l'application (#717)
    lu <- engine_lire_donnees_csv(engine_lire_csv("usp_donnees_LN.csv"))
    lu_tri <- engine_lire_triangle(engine_lire_csv("usp_donnees_MW.csv"))

`engine_lire_donnees_csv()` et `engine_lire_triangle()` attendent un tableau lu
par `engine_lire_csv()` ou par `engine_lire_xlsx()` : lignes vides
gardées, en-têtes tels quels, cellule « NA » gardée comme chaîne, et, pour
un CSV, cellules en texte (`engine_lire_xlsx()` rend en nombres une colonne
dont toutes les cellules sont des nombres, en texte une colonne qui porte une
cellule texte).

`engine_lire_csv()` refuse un fichier dont les lignes ne se lisent pas une à
une, par une erreur de classe `usp_refus_lecture` : octet nul, nombre impair de
guillemets doubles, cellule entre guillemets étendue sur plusieurs lignes, ligne
qui n'a pas autant de valeurs que l'en-tête, plus longue ou plus courte, ligne 1
vide (#717). Une note de deux lignes se met dans un classeur `.xlsx`. Ne pas lire
le fichier par `read.csv` : deux guillemets isolés y font disparaître des années sans
message, et, avec ses réglages par défaut, les nombres sont convertis
avant le moteur, les lignes vides sont retirées et une colonne vide
sans en-tête est nommée (« X », « X.1 »…) : elle est alors prise
pour une colonne qui porte un en-tête et refusée dans un triangle ; à l'inverse,
un en-tête numérique « k » devient « Xk » et, placé en k-ième colonne, est pris
pour un en-tête absent.

Pour écrire des données dans un fichier que ces lecteurs relisent à
l'identique (nombres en point décimal, à 15 chiffres significatifs s'ils
suffisent, sinon 17), comme l'export de l'application (#488) :

    engine_ecrire_csv(data.frame(t = 1:8, xt = ..., yt = ...), "usp_donnees_LN.csv")
    engine_ecrire_xlsx(data.frame(t = 1:8, xt = ..., yt = ...), "usp_donnees_LN.xlsx")

L'en-tête du tableau est en ligne 1 : une ligne 1 qui ne porte que des
séparateurs ou des blancs (cellules absentes, vides ou faites de blancs ;
l'espace insécable n'est pas un blanc) est refusée, pour un CSV par un motif
d'`erreurs` d'`engine_lire_donnees_csv()` et d'`engine_lire_triangle()`
(par `engine_lire_csv()`, au même texte, si elle n'a aucun séparateur), pour
un classeur par une erreur de classe `usp_refus_lecture` (#522). Avec les
réglages par défaut de `read.csv`, une ligne 1 `,,` donne les noms « X »,
« X.1 »… et n'est pas visée. `engine_lire_xlsx()` refuse aussi une cellule
sans attribut de position `r` ou une balise de cellule de forme non reconnue
(#487). Les refus motivés du classeur et du fichier CSV sont des erreurs de classe
`usp_refus_lecture`
(`inherits(e, "usp_refus_lecture")`), dont le message s'adresse à
l'utilisateur et que l'application affiche tel quel ; un fichier qui n'est pas
une archive ZIP, un classeur sans feuille ou un CSV vide lève une erreur ordinaire.

Valeurs masquées d'un classeur (#749). Les deux refus n'ont pas la même forme :

- **lignes** : `engine_lire_xlsx()` lève une erreur `usp_refus_lecture` si une
  ligne qui porte une valeur est masquée, filtrée, repliée ou de hauteur nulle,
  ou si le masquage est écrit sous une forme que l'outil ne lit pas ;
- **colonnes** : `engine_lire_xlsx()` cite dans l'attribut `colonnes_masquees` du
  tableau les colonnes masquées ou de largeur nulle qui portent une valeur ;
  `engine_lire_donnees_csv()` et `engine_lire_triangle()` refusent celles qu'ils
  lisent, par un motif d'`erreurs`. Une colonne masquée qu'ils ne lisent pas est
  sans effet.

Donner donc à ces deux fonctions le tableau tel que lu. Choisir ou retirer des
colonnes avant (par exemple `df[, c("t", "xt", "yt")]`, `subset()`,
`transform()`, `as.matrix()`, `df$note <- NULL`) perd l'attribut ou le rend
faux : une colonne masquée peut alors être lue sans refus, ou une colonne
visible refusée à tort. Un fichier CSV ne dit pas quelles lignes étaient
masquées : exporté d'une feuille filtrée, il peut les contenir, et elles sont
alors lues sans message.

Formules d'un classeur (#764). L'outil ne les calcule pas, il lit leur valeur
enregistrée : `engine_lire_xlsx()` lève une erreur `usp_refus_lecture` si une
cellule de la feuille lue, même hors des colonnes utiles, porte une formule
sans valeur enregistrée (classeur écrit par un programme et jamais ouvert dans
un tableur, par exemple). Ouvrir le classeur dans un tableur, l'enregistrer,
puis le fournir de nouveau. Limite : dans une formule matricielle, seule la
première cellule porte la formule ; si les autres sont sans valeur en dernière
ligne, l'année manque sans message (forme que n'a produite aucun des logiciels
essayés : openpyxl, LibreOffice, XlsxWriter).

Série sans colonne `t` (#770). Si le tableau porte une autre colonne que `xt`
et `yt` qui a au moins une valeur, `engine_lire_donnees_csv()` le signale dans
`avertissements_lecture` (« Aucune colonne t : les annees n'ont pas ete
controlees »), sans refuser : vérifier que les lignes sont des années
consécutives, de la plus ancienne à la plus récente, sans ligne de total, ou
donner l'en-tête `t` à la colonne des années. `run_engine()` ne répète pas
cette information.

Entiers de 64 bits (#771). En appel direct, `run_engine()` refuse `T`,
`delta_equiv` et `theta_equiv` de classe `integer64` (`data.table::fread()`
rend parfois de tels entiers), par un motif de `validation`, que le paquet
`bit64` soit chargé ou non. Pour `T` et `delta_equiv`, charger d'abord `bit64`,
puis passer `as.double()` de la valeur ; sans `bit64`, la conversion rend une
valeur fausse. `theta_equiv`, compris entre 0 et 1 exclus, ne peut pas être un
entier.

`charger_moteur()` (`R/charger_moteur.R`, ADR 0016) charge le moteur dans un
environnement dédié dont la chaîne de résolution ne voit que le moteur, les
exports de `stats` et `base` : un objet de l'environnement global (une
fonction `c`, `intersect` masqué par un paquet…) ne détourne plus ses calculs
(#200). Les fonctions sont copiées dans l'environnement appelant ; une
substitution de test se pose dans `environment(run_engine)`.
`source("R/engine.R")` reste admis pour lire le code ou vérifier un point
isolé dans une session **vierge** (`Rscript -e 'source("R/engine.R"); …'`),
mais le moteur est alors exposé à tout homonyme de l'environnement global :
tout chiffre destiné au dossier, à une référence, à un tableau de
`docs/tableaux/` ou à la documentation vient d'un chargement par
`charger_moteur()` ou d'une session `Rscript` vierge.

## Reproductibilité et tests

`tests/test_reproductibilite.R` vérifie, pour les trois méthodes, deux
propriétés distinctes :

| Propriété | Ce qui est vérifié | Statut |
|---|---|---|
| Reproductibilité à graine égale | `identical()` entre deux appels de `run_engine()` à données, paramètres et `seed` identiques, sur une même machine | au bit près, mesuré |
| Non-régression | comparaison valeur par valeur (`comparer_objets()`, tolérance 1e-6, relative ou absolue pour une référence quasi nulle) contre les références versionnées (`tests/reference/*.rds`), produites par la CI (workflow `references.yml`, `ubuntu-22.04`, R 4.3.1, BLAS et LAPACK de référence monothread ; ADR 0011 amendé M34) | à tolérance explicite ; ce n'est pas du bit près |

La seconde comparaison est une garde de la CI, plateforme de production des
références : la CI reproduit ses références au bit près (depuis M34, BLAS et
LAPACK de référence ; deux exécutions successives y sont identiques au bit
près), et un écart au-delà du seuil y est un changement de résultat à
identifier et à expliquer (ADR 0006, annoté le 14/11/2026, et ADR 0011). Le
seuil n'est pas une marge calée sur la dérive d'un poste de travail, qui peut
le dépasser sans défaut (voir ci-dessous) :

    Rscript tests/test_reproductibilite.R

Les tests unitaires (`tests/unitaires/`) confrontent chaque fonction du moteur à
des références indépendantes ; les défauts connus y figurent en échecs attendus,
avec renvoi à l'issue :

    Rscript tests/test_unitaires.R

Sous Linux ou macOS, `--parallele` (ou `--parallele=N`) exécute les fichiers
en 4 (ou N) processus, avec le même bilan et le même code de sortie : environ
9 min au lieu de 32 sur 4 cœurs ; sous Windows, la batterie se replie sur le
mode séquentiel :

    Rscript tests/test_unitaires.R --parallele

`--lot=k/n` (seul ou avec `--parallele`) ne lance que le lot `k` sur `n` des
fichiers de tests : la répartition, déterministe, équilibre les durées lues dans
`tests/durees_unitaires.tsv` (une ligne par fichier, nom et durée en secondes,
mesurées en CI ; un fichier absent de la table prend 60 s). La CI s'en sert pour
répartir la batterie sur trois jobs ; la même table ordonne `--parallele`
(fichiers les plus longs d'abord). La réunion des `n` lots est la batterie
complète :

    Rscript tests/test_unitaires.R --parallele --lot=2/3

La table ne se retouche pas à la main : `tests/calculer_durees_unitaires.R` la
recalcule, par fichier, comme la moyenne des durées relevées dans les journaux
des jobs de tests unitaires d'exécutions données de la CI (lus par `gh api`,
d'où les prérequis `gh` authentifié et accès réseau) :

    Rscript tests/calculer_durees_unitaires.R ID [ID ...]

`--fichiers=a,b,c` (seul ou avec `--parallele`, jamais avec `--lot`) ne lance
que les fichiers nommés (nom avec ou sans `.R`), dans l'ordre habituel ; un nom
inconnu, répété ou vide est refusé (code de sortie 1). Le job témoin de la CI
s'en sert :

    Rscript tests/test_unitaires.R --parallele --fichiers=test_outdec,test_defauts_connus

Sous Windows, la batterie unitaire lancée sous PowerShell passe (poste du
mainteneur, 11/11/2026, R 4.3.3 ucrt) depuis la correction du lancement des
processus fils (#477), de la langue des sorties de `summary.lm()` (#478) et de
l'affichage de `fmt_p()` sous la bibliothèque C de Windows (#479). Deux points
connus demeurent :

- `tests/test_reproductibilite.R` rend `premium_interieur` non conforme : deux
  valeurs de `bootstrap$stats_boot`, celles des statistiques `BP` et `BP79`
  d'une même réplication, s'écartent de la référence au-delà du seuil 1e-6
  (1,81e-6 au plus). C'est une dérive de plateforme entre le poste et la CI.
  Sous Windows, la batterie est jugée par le critère d'effet de l'ADR 0006
  (annotation du 14/11/2026). Mesurée le 14/11/2026 sur le code gelé
  `a2f9c3a`, elle le satisfait : aucune valeur de `parametre_final` ni aucune
  p-value au-delà du seuil, p-values Monte-Carlo identiques au bit près, aucun
  verdict ni libellé modifié (#548 ; relevé :
  `docs/revues/20261114-passage-de-remise/etape-3-releve-poste.md`).
  Ce critère est appliqué par `tests/juger_batterie_windows.R` à un relevé
  déjà produit. La batterie sous Windows n'est acceptée que si, en outre, la
  batterie unitaire complète (`tests/test_unitaires.R`) y est verte
  ([ADR 0006](docs/adr/0006-plateforme-de-production-des-references.md),
  annotation du 24/12/2026) ; le script juge les deux conditions et rend un
  seul verdict.

  Le relevé comporte quatre fichiers, enregistrés en UTF-8 et hors du dépôt
  (l'arbre doit rester propre) : `codes_de_sortie.txt`,
  `sortie_comparer_references_deux_parts.txt`,
  `sortie_test_reproductibilite.txt` et `sortie_test_unitaires.txt`. Les trois
  sorties sont les sorties standard des commandes, sans la sortie d'erreur,
  gardée à part (pas de `2>&1`). `codes_de_sortie.txt` porte ces lignes, dans
  cet ordre (le SHA et l'état « avant » précèdent les commandes, l'état
  « apres » les suit ; `<instant>` s'écrit `aaaa-mm-jjThh:mm:ssZ`) :

      git rev-parse HEAD : <SHA de 40 caractères>
      git status --porcelain (avant) : []
      Rscript tests/comparer_references.R --deux-parts | debut <instant> | fin <instant> | code de sortie <0 ou 1>
      Rscript tests/test_reproductibilite.R | debut <instant> | fin <instant> | code de sortie <0 ou 1>
      Rscript tests/test_unitaires.R | debut <instant> | fin <instant> | code de sortie 0
      git status --porcelain (apres) : []

  La ligne de la batterie unitaire est exigée une fois et une seule ; absente,
  en double, avec option (`--lot`, `--fichiers`, `--parallele`) ou de code non
  nul, le relevé est refusé. Il l'est aussi :

  - si l'accord entre `tests/reference/` et le SHA relevé n'est pas vérifiable
    (SHA inconnu du dépôt, clone superficiel compris, git absent ou `git status`
    en échec) : `git fetch --unshallow`, ou `--references=<dossier>` ;
  - avec `--references`, si git connaît le SHA et que les `.rds` désignés ne
    sont pas ceux de ce SHA (SHA inconnu : avertissement « accord non
    vérifié ») ;
  - si la sortie de la batterie porte la trace d'un lancement partiel, ou si ses
    en-têtes `== test_x.R` ne sont pas, une fois chacun, les fichiers
    `tests/unitaires/test_*.R` du SHA relevé ;
  - si elle n'a pas une seule ligne `TOTAL` suivie, en dernière ligne, de `OK`,
    ou si elle ne compte aucune assertion ;
  - si elle porte une ligne `[saute]` hors de la liste admise
    (`SAUTS_ADMIS` du script, motivée ligne à ligne : plateforme Windows,
    témoin `openxlsx`, outils du dépôt et de la documentation).

  Le poste de la batterie a donc `shiny`, `plotly`, `boot`, git, un R dont
  `capabilities("png")` est vrai, le paquet
  `zip` et la commande `zip` ; `openxlsx` y est facultatif.

Lancée depuis Git Bash, dont le `pdftotext` (xpdf) ne connaît pas `-bbox`,
`tests/unitaires/test_controle_doc_nd.R` saute la passe de mesure du
remplissage au lieu d'échouer (#549).

La batterie de référence est celle de la CI, sous Linux.

Lorsqu'une modification change volontairement les résultats, lister les écarts
(`Rscript tests/comparer_references.R`) et les expliquer. Les références ne sont
plus régénérées hors de la CI, poste compris
([ADR 0011](docs/adr/0011-plateforme-ci-production-des-references.md)) : le
workflow `.github/workflows/references.yml`, déclenché manuellement en mode
`regeneration` (un ou plusieurs cas existants en une seule exécution, motifs
attendus par cas, batteries relancées une fois après le dernier cas) ou
`creation` (un cas nouveau,
ajouté à `CAS` de `tests/outils_tests.R`, sans toucher aux références
existantes), produit les `.rds` et le tableau avant / après en artefact ;
après visa et vérification, ils sont commités avec le code qui les motive
(procédure de la skill `verifier-reproductibilite`). Si aucune valeur numérique ne change, les références peuvent
être patchées (`tests/patcher_reference.R`). La CI GitHub Actions lance les tests et compile la
documentation à chaque push sur `main` et à chaque pull request.

## Confidentialité des données

Le dépôt est public : tout ce qui y est poussé (commits, issues, pull requests,
artefacts de la CI) est lisible par tous et le reste dans l'historique.

- **Aucune donnée d'exploitation** (primes, sinistres, provisions, triangles
  d'une entité réelle) n'est versionnée, jointe à une issue ou à une pull
  request, ni collée dans un message de commit. Les fichiers d'échange de
  l'application (`usp_*.csv`, `usp_*.xlsx`) sont exclus par `.gitignore` ; ne
  pas forcer leur ajout (`git add -f`).
- Les jeux de `tests/donnees/` servent aux tests de non-régression ; un jeu
  nouveau est fictif ou public, et sa provenance est indiquée dans le commit
  qui l'ajoute.
- Aucun secret (jeton, mot de passe, clé) dans le dépôt ni dans les workflows ;
  un secret poussé par erreur est révoqué aussitôt, sa suppression de
  l'historique ne suffisant pas.

## Sécurité du dépôt

Réglages GitHub du dépôt, public. « Relevé » : lu par l'API le 27/12/2026 ;
« à vérifier » : non lisible depuis une session cloud, à contrôler par le
mainteneur dans les réglages du dépôt.

| Réglage | État |
|---|---|
| Fusion par commit de fusion seulement (squash et rebase désactivés), wiki désactivé | relevé |
| Ruleset « Protection main » : suppression et push forcé interdits, pull request obligatoire, fils de discussion résolus, cinq contrôles requis à jour avec `main`, aucun contournement | relevé ; copie versionnée dans `.github/ruleset-main.json` |
| Ruleset « Protection main-GPT » (ADR 0012) : push forcé interdit, pull request obligatoire, quatre contrôles requis | relevé, non versionné |
| Contrôle « Fiches d'agents » requis sur `main` | à ajouter (#673) |
| Actions épinglées par SHA ; jeton des workflows en lecture seule, sauf `etiquettes.yml`, qui pose les étiquettes | relevé dans `.github/workflows/` |
| Secret scanning, push protection, alertes et correctifs Dependabot ; jeton par défaut en lecture seule | à vérifier |

La CI (job « Fiches d'agents ») refuse un fichier sensible versionné : `.env`,
`.Renviron`, `.httr-oauth`, clés, réglages personnels de Claude Code.

`.github/ruleset-main.json` décrit la protection de `main` et permet de la
rétablir ; le fichier ne s'applique pas de lui-même. Quand la règle change sur
GitHub, le mettre à jour dans la même branche. Pour comparer (aucune sortie :
fichier à jour), puis, par le mainteneur seulement, pour rétablir :

```bash
R=Gerard-Garey/outil_usp
ID=$(gh api repos/$R/rulesets --jq '.[] | select(.name == "Protection main") | .id')
diff <(gh api repos/$R/rulesets/$ID | jq -S '{name,target,enforcement,conditions,bypass_actors,rules}') \
     <(jq -S . .github/ruleset-main.json)
gh api -X PUT repos/$R/rulesets/$ID --input .github/ruleset-main.json
```

Ne pas limiter les actions à celles de GitHub, comme le fait le dépôt modèle :
la CI emploie aussi `r-lib/actions/setup-r` et `xu-cheng/latex-action`.

## Routage du modèle et de l'effort

`architect` et `actuary` tournent sur Opus par défaut : effort `medium` pour la routine et `high` pour le jugement, Fable réservé à une liste fermée de cas ou à l'accord du mainteneur, avec des plafonds d'escalade (`docs/agents/routage.md`, ADR 0013). Politique issue du dépôt modèle `Gerard-Garey/Modele_vibe_code`, adaptée à ce projet ; ses critères se réévaluent à mesure que le projet évolue (après les dix premières consultations, puis à chaque point d'étape d'`architect`).

Les agents de réalisation et de vérification ont leur modèle et leur effort fixés par leur fiche (`docs/agents/routage.md`, § 10, ADR 0015) : `coder` sur Sonnet en effort `high`, et `coder-approfondi` sur Opus en effort `medium`, d'office pour les évolutions méthodologiques et les corrections de conformité réglementaire (en effort `high`) et pour une tâche qui change un résultat ou touche un contrat partagé, ailleurs sur accord du mainteneur ; `audit` et `docwriter` sur Opus en effort `medium`, la revue finale complète d'`audit` et le passage de fin de branche de `docwriter` en circuits 1 et 2 en effort `high` ; `app-review` sur Sonnet en effort `high`, sa revue finale complète sur Opus quand l'interface change ; `regulatory` sur Opus en effort `medium`.

La revue de version a ses réglages propres (`docs/agents/revue-de-version.md`, ADR 0023) : relecture de fond par `actuary-approfondi`, `regulatory` et `architect-approfondi` en effort `xhigh`, sur Opus, Fable étant proposé au mainteneur à chaque revue ; audit de tout le code par `audit` en effort `xhigh`, sur Opus, jamais Fable, et de l'interface par `app-review` sur Opus ; `/code-review` sur le diff des corrections.

- **Où** : critères (matrice, contrats partagés, seuil « macro », plafonds) dans `docs/agents/routage.md` ; effort et plafond de tours de routine dans le frontmatter des fiches de base, modèle et effort des agents de réalisation et de vérification dans celui de `coder.md`, `audit.md`, `docwriter.md`, `app-review.md` et `regulatory.md` (§ 10) ; rôles dédoublés, effort et plafond de jugement dans `.claude/outils/fiches_jumelles.sh` (`ROLES`, `EFFORT_APPROFONDI`, `TOURS_APPROFONDI`), réglages propres à `coder-approfondi` dans sa fonction `parametres`, puis `bash .claude/outils/fiches_jumelles.sh` pour régénérer les fiches `-approfondi`.
- **Articulation** : les règles de `CLAUDE.md` priment (visa, décisions réservées au mainteneur, deux lectures d'une source).
- **Vérification** : `bash .claude/outils/fiches_jumelles.sh --verifier` (la CI) ; de préférence dans une session neuve (le rechargement des fiches en cours de session a été constaté avec Claude Code 2.1.302, mais avec un délai : ADR 0015), une consultation de chaque fiche puis `bash .claude/outils/bilan_journal.sh` (modèle réellement servi, journal local des sous-agents terminés, hook `SubagentStop`) ; les escalades, relances ciblées et arrêts sont notés dans la PR (section « Escalades, relances et arrêts »).
- **Limites** : un plafond de tours n'est pas un plafond de tokens ; l'effort effectif n'est pas observable dans le journal ; la politique ne supprime pas les angles morts des modèles.

## Contribuer


- Les demandes passent par les **issues GitHub** (modèles « Anomalie » et
  « Évolution »), triées avec les libellés `needs-triage`, `needs-info`,
  `ready-for-agent`, `ready-for-human` et `wontfix`.
- Pas de push direct sur `main` : une seule branche de travail à la fois,
  fusionnée par pull request une fois la CI verte
  ([ADR 0007](docs/adr/0007-une-branche-de-travail-a-la-fois.md)). Messages de commit préfixés
  par domaine (`moteur:`, `app:`, `tests:`, `docs:`, `claude:`, `repo:`).
- Les évolutions passent par sept sous-agents Claude Code : pilotage
  (`architect`), fond (`actuary`, `regulatory`), réalisation (`coder`,
  `docwriter`) et vérification (`audit`, `app-review`). Le circuit dépend de ce
  que touche la modification ; les circuits types et les revues périodiques sont
  décrits dans [CLAUDE.md](CLAUDE.md).
- Toute modification de la documentation LaTeX respecte
  [`docs/latex/CONVENTIONS.md`](docs/latex/CONVENTIONS.md).
- Toute modification du code s'accompagne de la mise à jour de la documentation
  LaTeX, faite en fin de branche (CLAUDE.md, règle 9) ; une branche qui modifie
  le `.tex` se termine par un commit du PDF recompilé (renouvelé si le `.tex` change ensuite), une branche qui ne
  le touche pas n'en a pas (ADR 0008 amendé).
- Identité des commits : adresse `noreply` de GitHub pour les commits du
  mainteneur (réglage « Keep my email addresses private » du compte), et
  `Claude <noreply@anthropic.com>` pour ceux de Claude (CLAUDE.md).
- Les pull requests sont fusionnées par le mainteneur seul, manuellement, par
  commit de fusion, une fois la CI verte ; aucune fusion automatique.
- ChatGPT (Codex) peut intervenir épisodiquement, sur sa propre branche
  `main-GPT` ([AGENTS.md](AGENTS.md), ADR 0012) ; sa fusion dans `main` suit un
  audit de Claude lancé par le mainteneur.
