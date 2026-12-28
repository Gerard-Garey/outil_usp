###############################################################################
#  tests/unitaires/test_garde_etiquettes.R  --  POSE DES ETIQUETTES DE VERSION
#  (issues #630 et #655, ADR 0021)
#
#  Teste .github/scripts/garde_etiquette.sh et poser_etiquettes.sh sur des
#  depots git temporaires, et la structure d'etiquettes.yml :
#  (a) sous-commande workflows : code 0 si .github/workflows/ est identique a
#      la cible et a la reference ; code 3 (avec message qui cite l'ADR 0021,
#      § 2 et le fichier) si un workflow est modifie, ajoute ou retire ; code 2
#      si la comparaison est vide (aucun workflow d'un cote ou des deux : elle
#      passerait pour identique, jamais 0), si la cible n'est pas un SHA de 40
#      caracteres minuscules, ou si un commit est introuvable ;
#  (b) sous-commande entete : code 0 et SHA sur stdout pour un en-tete conforme,
#      code 2 sinon ;
#  (c) usage : sous-commande inconnue, arguments manquants, hors depot : code 2 ;
#  (d) structure : les lignes de code d'etiquettes.yml sont exactement celles
#      attendues (declencheur, droits, checkout et appel de poser_etiquettes.sh ;
#      seuls le SHA et le commentaire de version du checkout sont libres) ; une
#      seule commande de push, de la seule etiquette ; dans ce script, ordre des gardes (nom, en-tete,
#      existence, ancetre, workflows, DESCRIPTION, git tag -a, comparaison,
#      push) et arret sur l'echec de la garde des workflows ; cas negatifs
#      executes sur un texte modifie en memoire ;
#  (e) pose reelle sur un origin nu et un clone : etiquette annotee poussee, a la
#      bonne cible, message identique au fichier octet a octet (lignes en « # »
#      comprises) ; etiquette existante jamais deplacee ; cas negatifs executes,
#      chacun sans aucune reference ajoutee ni deplacee sur origin ni dans le
#      clone ; une etiquette locale etrangere n'est jamais poussee.
#      L'alteration du message est injectee par un « git » enveloppe place en
#      tete du PATH du test, sans porte derobee dans le script ;
#  (f) voie de repli, poser_etiquette_repli.sh (#690), sur un origin nu sans
#      etiquette, un clone qui ecrit et un clone, en retard, qui pose : un cas
#      negatif par controle (sauf l'arret sur l'echec du « cd » vers le dossier
#      du script, qu'aucun cas ne provoque), y compris lance a gauche de « && »,
#      dans un « if », avec « || » ou par « source » ; a chaque refus, code non
#      nul, etiquettes d'origin et du clone inchangees. main est lu dans
#      refs/remotes/origin/main a jour, meme si la refspec du clone ne couvre pas
#      main ou si une etiquette locale s'appelle « origin/main ». Les refus sont
#      rejoues sur une copie du script privee de « set -e » : les arrets
#      explicites suffisent seuls. Les arrets sur l'echec d'une commande de
#      lecture sont eprouves par des commandes enveloppes qui tombent en panne.
#      Un « git replace » local, qui prete a la cible le DESCRIPTION d'un
#      autre commit, ne trompe pas le controle de version.
#  bash et git sont requis : absents hors CI, les cas sont sautes avec message ;
#  absents en CI (GITHUB_ACTIONS == "true"), la verification echoue.
###############################################################################

if (!exists("verifier", mode = "function")) {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  source(file.path(if (length(.f)) dirname(.f) else "tests/unitaires", "outils_unitaires.R"))
}
debut_fichier("test_garde_etiquettes.R")

.dossier <- if (exists("DOSSIER_UNITAIRES", inherits = TRUE)) DOSSIER_UNITAIRES else {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  if (length(.f)) dirname(.f) else "tests/unitaires"
}
RACINE_GARDE <- normalizePath(file.path(.dossier, "..", ".."), winslash = "/", mustWork = TRUE)
SCRIPT <- file.path(RACINE_GARDE, ".github", "scripts", "garde_etiquette.sh")
SCRIPT_POSE <- file.path(RACINE_GARDE, ".github", "scripts", "poser_etiquettes.sh")
YML <- file.path(RACINE_GARDE, ".github", "workflows", "etiquettes.yml")
verifier("garde_etiquette.sh, poser_etiquettes.sh et etiquettes.yml presents dans le depot",
         file.exists(SCRIPT) && file.exists(SCRIPT_POSE) && file.exists(YML))

## --- Prerequis : bash (pas celui de WSL) et git -------------------------------
# Sous Windows, Sys.which("bash") peut trouver le bash de WSL (System32), qui ne
# voit pas les chemins Windows : seul un bash Git Bash ou MSYS (uname -s
# commencant par MINGW ou MSYS) est retenu (meme controle que
# test_outillage_mesure.R).
BASH <- Sys.which("bash")
BASH_OK <- nzchar(BASH) && {
  .Platform$OS.type != "windows" || {
    u <- suppressWarnings(system2(BASH, c("-c", shQuote("uname -s")), stdout = TRUE, stderr = FALSE))
    length(u) >= 1L && grepl("^(MINGW|MSYS)", u[1])
  }
}
GIT_OK <- nzchar(Sys.which("git")) &&
  identical(suppressWarnings(system2("git", "--version", stdout = FALSE, stderr = FALSE)), 0L)
EN_CI <- identical(Sys.getenv("GITHUB_ACTIONS"), "true")
OUTILS_OK <- BASH_OK && GIT_OK
if (EN_CI) verifier("bash et git disponibles (obligatoires en CI : jamais un saut silencieux)", OUTILS_OK)

## --- (d) Structure (texte seul, sans bash ni git) ----------------------------
# Lignes de code seules : les commentaires sont vides.
code_seul <- function(lignes) sub("^[[:space:]]*#.*$", "", lignes)

# etiquettes.yml : toutes ses lignes de code (commentaires et lignes vides
# exclus) sont exactement celles attendues, dans l'ordre : declencheur, droits,
# concurrence (ADR 0021, § 3 et § 5), puis le seul job, le checkout et l'appel
# nu du script. Aucune ligne ne peut etre ajoutee (env:, defaults:, ref:, if:,
# pas de plus...), retiree ni modifiee (shell:...). Seule latitude : le SHA (40
# caracteres hexadecimaux) et le commentaire de version de actions/checkout, que
# Dependabot change.
APPEL <- "run: bash .github/scripts/poser_etiquettes.sh"
RX_CHECKOUT <- "^(      - uses: actions/checkout@)[0-9a-f]{40}( # v[0-9]+(\\.[0-9]+)*)?$"
YML_ATTENDU <- c(
  "name: \u00c9tiquettes annot\u00e9es",
  "on:",
  "  push:",
  "    branches: [main]",
  "    paths: [\".github/etiquettes/*.txt\"]",
  "permissions:",
  "  contents: write",
  "concurrency:",
  "  group: etiquettes",
  "  cancel-in-progress: false",
  "jobs:",
  "  etiquettes:",
  "    name: etiquettes",
  "    runs-on: ubuntu-22.04",
  "    timeout-minutes: 5",
  "    steps:",
  "      - uses: actions/checkout@<SHA>",
  "        with:",
  "          fetch-depth: 0",
  "      - name: Pose des \u00e9tiquettes absentes",
  "        shell: bash",
  paste0("        ", APPEL))
yml_conforme <- function(lignes) {
  code <- sub("[[:space:]]+$", "", code_seul(lignes))
  code <- code[nzchar(code)]
  sum(grepl(RX_CHECKOUT, code)) == 1L &&
    identical(sub(RX_CHECKOUT, "\\1<SHA>", code), YML_ATTENDU)
}
yml <- readLines(YML, encoding = "UTF-8", warn = FALSE)
verifier("etiquettes.yml : checkout et appel du script, rien d'autre ; declencheur et droit inchanges",
         yml_conforme(yml))
remplacer <- function(lignes, motif, par) sub(motif, par, lignes, fixed = TRUE)
verifier("etiquettes.yml, cas negatifs executes : appel suivi de « || true », continue-on-error, git tag en ligne, checkout non epingle : refuses",
         { variantes <- list(
             remplacer(yml, APPEL, paste(APPEL, "|| true")),
             append(yml, "        continue-on-error: true"),
             append(yml, "      - run: git tag -a v1.0.0"),
             sub("actions/checkout@[0-9a-f]{40}", "actions/checkout@v4", yml),
             remplacer(yml, "branches: [main]", "branches: [main, dev]"))
           all(vapply(variantes, function(v) !identical(v, yml) && !yml_conforme(v), logical(1))) })
ajouter_apres <- function(lignes, ligne, ajout) append(lignes, ajout, after = which(lignes == ligne)[1L])
verifier("etiquettes.yml, cas negatifs executes : declencheur ajoute (workflow_dispatch, pull_request_target), droit ajoute (actions: write), permissions au niveau du job : refuses",
         { variantes <- list(
             ajouter_apres(yml, "on:", "  workflow_dispatch:"),
             ajouter_apres(yml, "on:", "  pull_request_target:"),
             ajouter_apres(yml, "  contents: write", "  actions: write"),
             ajouter_apres(yml, "    timeout-minutes: 5", c("    permissions:", "      actions: write")))
           all(vapply(variantes, function(v) length(v) > length(yml) && !yml_conforme(v), logical(1))) })
verifier("etiquettes.yml, cas negatifs executes : shell: neutralisant sur le pas de pose, ref: sous le checkout, env: au niveau du job, defaults: avant on: : refuses",
         { variantes <- list(
             remplacer(yml, "        shell: bash", "        shell: bash -c 'true' {0}"),
             ajouter_apres(yml, "          fetch-depth: 0", "          ref: dev"),
             ajouter_apres(yml, "    timeout-minutes: 5", c("    env:", "      BASH_ENV: /dev/null")),
             append(yml, "defaults: {run: {shell: 'bash -c true {0}'}}", after = 0L))
           all(vapply(variantes, function(v) !identical(v, yml) && !yml_conforme(v), logical(1))) })
verifier("etiquettes.yml : montee de version de actions/checkout (autre SHA, autre commentaire) acceptee",
         { v <- sub("actions/checkout@[0-9a-f]{40}.*$", paste0("actions/checkout@", strrep("0123456789", 4L), " # v4.99.1"), yml)
           !identical(v, yml) && yml_conforme(v) })

# poser_etiquettes.sh : un exemplaire de chaque motif, dans l'ordre.
MOTIFS_ORDRE <- c(nom = "=~ $MOTIF_NOM", entete = "bash \"$GARDE\" entete",
                  existence = "ls-remote --exit-code", ancetre = "merge-base --is-ancestor",
                  workflows = "bash \"$GARDE\" workflows", version = "git show \"$cible:DESCRIPTION\"",
                  tag = "git tag -a \"$nom\" \"$cible\"", comparaison = "cmp -s", push = "git push origin")
positions <- function(lignes) lapply(MOTIFS_ORDRE, function(m) grep(m, code_seul(lignes), fixed = TRUE))
# L'echec de la garde des workflows arrete le script (« || true » la rendrait
# sans effet).
garde_arrete <- function(lignes) {
  p <- positions(lignes)[["workflows"]]
  length(p) == 1L && grepl("\\|\\| exit \\$\\?[[:space:]]*$", lignes[p]) &&
    any(code_seul(lignes) == "set -euo pipefail")
}
ordre_conforme <- function(lignes) {
  p <- positions(lignes)
  all(lengths(p) == 1L) && !is.unsorted(unlist(p), strictly = TRUE) && garde_arrete(lignes)
}
# Une seule commande « git ... push », ecrite exactement ainsi : une seule
# reference, sans option (--tags, --force) ni second refspec.
PUSH_ATTENDU <- "if ! git push origin \"refs/tags/$nom\"; then"
push_exact <- function(lignes) {
  p <- grep("git.*[[:space:]]push([[:space:]]|$)", code_seul(lignes))
  length(p) == 1L && identical(trimws(lignes[p]), PUSH_ATTENDU)
}
pose <- readLines(SCRIPT_POSE, encoding = "UTF-8", warn = FALSE)
verifier("poser_etiquettes.sh : chaque motif des gardes trouve exactement une fois",
         all(lengths(positions(pose)) == 1L))
verifier("poser_etiquettes.sh : gardes dans l'ordre, puis git tag -a, comparaison, push",
         ordre_conforme(pose))
# Deplace la ligne du motif « quoi » juste avant celle du motif « avant ».
deplacer <- function(lignes, quoi, avant) {
  p <- unlist(positions(lignes))
  l <- lignes[-p[[quoi]]]
  append(l, lignes[p[[quoi]]], after = p[[avant]] - 1L - (p[[quoi]] < p[[avant]]))
}
verifier("poser_etiquettes.sh, cas negatif execute : garde des workflows avant le controle d'existence, ordre refuse",
         !ordre_conforme(deplacer(pose, "workflows", "existence")))
verifier("poser_etiquettes.sh, cas negatif execute : push avant la comparaison, ordre refuse",
         !ordre_conforme(deplacer(pose, "push", "comparaison")))
verifier("poser_etiquettes.sh, cas negatif execute : garde des workflows supprimee, refuse",
         !ordre_conforme(pose[-positions(pose)[["workflows"]]]))
pose_sans_arret <- remplacer(pose, "|| exit $?", "|| true")
verifier("poser_etiquettes.sh, cas negatif execute : garde suivie de « || true » (echec sans arret), refusee",
         !identical(pose_sans_arret, pose) && !garde_arrete(pose_sans_arret) && !ordre_conforme(pose_sans_arret) &&
           garde_arrete(pose))
verifier("poser_etiquettes.sh : une seule commande de push, celle de refs/tags/<nom> seul",
         push_exact(pose))
verifier("poser_etiquettes.sh, cas negatifs executes : push --tags, --force, second refspec, second push : refuses",
         { cible_push <- "git push origin \"refs/tags/$nom\""
           variantes <- list(
             remplacer(pose, cible_push, "git push origin --tags"),
             remplacer(pose, cible_push, "git push --force origin \"refs/tags/$nom\""),
             remplacer(pose, cible_push, paste(cible_push, "HEAD:refs/heads/x")),
             append(pose, "git push origin --tags"))
           all(vapply(variantes, function(v) !identical(v, pose) && !push_exact(v), logical(1))) })

## --- Depots temporaires -------------------------------------------------------
if (!OUTILS_OK) {
  cat("  [saute] garde_etiquette.sh, poser_etiquettes.sh et poser_etiquette_repli.sh sur depots git temporaires : bash ou git introuvable\n")
} else {
  ancien_nosystem <- Sys.getenv("GIT_CONFIG_NOSYSTEM", unset = NA)
  ancien_plafond <- Sys.getenv("GIT_CEILING_DIRECTORIES", unset = NA)
  ancien_wd <- getwd()
  Sys.setenv(GIT_CONFIG_NOSYSTEM = "1")
  base <- tempfile("garde_etiquettes_")
  dir.create(base)
  nettoyer <- function() {
    setwd(ancien_wd)
    if (is.na(ancien_nosystem)) Sys.unsetenv("GIT_CONFIG_NOSYSTEM") else Sys.setenv(GIT_CONFIG_NOSYSTEM = ancien_nosystem)
    if (is.na(ancien_plafond)) Sys.unsetenv("GIT_CEILING_DIRECTORIES") else Sys.setenv(GIT_CEILING_DIRECTORIES = ancien_plafond)
    unlink(base, recursive = TRUE)
  }
  tryCatch({

  depot <- file.path(base, "depot")
  dir.create(depot)
  git <- function(..., sortie = FALSE)
    suppressWarnings(system2("git", c("-C", shQuote(depot), ...), stdout = if (sortie) TRUE else FALSE, stderr = FALSE))
  ecrire <- function(f, x) {
    d <- dirname(file.path(depot, f))
    if (!dir.exists(d)) dir.create(d, recursive = TRUE)
    writeLines(x, file.path(depot, f))
  }
  valider <- function(msg) {
    git("add", "-A")
    git("commit", "-q", "-m", shQuote(msg))
    git("rev-parse", "HEAD", sortie = TRUE)
  }
  init_ok <- identical(git("init", "-q"), 0L) &&
    identical(git("config", "user.name", "test"), 0L) &&
    identical(git("config", "user.email", "test@example.invalid"), 0L) &&
    identical(git("config", "commit.gpgsign", "false"), 0L)
  verifier("depot git temporaire initialise (identite et signature fixees dans ce depot seul)", init_ok)

  # C0, C0p : sans .github/workflows/ ; C1 : ci.yml (a) et autre.yml ; C2 : ci.yml
  # modifie ; C3 : seul .github/etiquettes/v9.9.9.txt ; C4 : ajoute nouveau.yml ;
  # C5 : retire autre.yml.
  ecrire("README.md", "zero")
  C0 <- valider("C0")
  ecrire("README.md", "zero bis")
  C0p <- valider("C0p")
  ecrire(".github/workflows/ci.yml", "a")
  ecrire(".github/workflows/autre.yml", "autre")
  C1 <- valider("C1")
  ecrire(".github/workflows/ci.yml", "b")
  C2 <- valider("C2")
  ecrire(".github/etiquettes/v9.9.9.txt", c(paste("cible", C2), "", "Message."))
  C3 <- valider("C3")
  ecrire(".github/workflows/nouveau.yml", "nouveau")
  C4 <- valider("C4")
  file.remove(file.path(depot, ".github/workflows/autre.yml"))
  C5 <- valider("C5")
  verifier("depot temporaire : six commits distincts de 40 caracteres",
           { s <- c(C0, C0p, C1, C2, C3, C4, C5); all(grepl("^[0-9a-f]{40}$", s)) && !anyDuplicated(s) })

  lancer <- function(args, dans = depot) {
    ancien <- setwd(dans)
    on.exit(setwd(ancien))
    o <- suppressWarnings(system2(BASH, c(shQuote(SCRIPT), vapply(args, shQuote, "")), stdout = TRUE, stderr = TRUE))
    st <- attr(o, "status")
    list(o = paste(o, collapse = "\n"), code = if (is.null(st)) 0L else as.integer(st))
  }
  wf <- function(cible, ref) lancer(c("workflows", cible, ref))

  ## (a) workflows
  r <- wf(C2, C3)
  verifier("workflows C2 C3 (identiques) : code 0", identical(r$code, 0L) && grepl("identiques", r$o, fixed = TRUE))
  r <- wf(C1, C3)
  cat(sprintf("  workflows C1 C3 : code %d\n", r$code))
  verifier("workflows C1 C3 (ci.yml modifie) : code 3, message qui cite ADR 0021, § 2, #630, ci.yml, etiquette non posee",
           identical(r$code, 3L) && grepl("ADR 0021", r$o, fixed = TRUE) && grepl("§ 2", r$o, fixed = TRUE) &&
             grepl("#630", r$o, fixed = TRUE) && grepl("ci.yml", r$o, fixed = TRUE) &&
             grepl("étiquette non posée", r$o, fixed = TRUE))
  r <- wf(C3, C4)
  verifier("workflows C3 C4 (workflow ajoute) : code 3, nouveau.yml cite",
           identical(r$code, 3L) && grepl("nouveau.yml", r$o, fixed = TRUE))
  r <- wf(C4, C5)
  cat(sprintf("  workflows C4 C5 : code %d\n", r$code))
  verifier("workflows C4 C5 (workflow retire) : code 3, autre.yml cite",
           identical(r$code, 3L) && grepl("autre.yml", r$o, fixed = TRUE))
  r <- wf(C0, C1)
  verifier("workflows C0 C1 (cible sans workflow) : code 2, comparaison vide, jamais 0",
           identical(r$code, 2L) && grepl("comparaison vide", r$o, fixed = TRUE))
  r <- wf(C0, C0p)
  cat(sprintf("  workflows C0 C0p : code %d\n", r$code))
  verifier("workflows C0 C0p (aucun workflow des deux cotes, diff vide) : code 2, jamais 0",
           identical(r$code, 2L) && grepl("comparaison vide", r$o, fixed = TRUE))
  verifier("workflows C1 C0 (reference sans workflow) : code 2",
           identical(wf(C1, C0)$code, 2L))
  verifier("workflows : cible vide : code 2", identical(wf("", C1)$code, 2L))
  verifier("workflows : reference vide : code 2", identical(wf(C1, "")$code, 2L))
  verifier("workflows : cible 'abc' : code 2", identical(wf("abc", C1)$code, 2L))
  verifier("workflows : cible de 39 caracteres : code 2", identical(wf(substr(C2, 1, 39), C3)$code, 2L))
  verifier("workflows : cible en majuscules (SHA existant) : code 2", identical(wf(toupper(C2), C3)$code, 2L))
  verifier("workflows : cible de 40 caracteres absente du depot : code 2, introuvable",
           { r <- wf(strrep("0", 40), C3); identical(r$code, 2L) && grepl("introuvable", r$o, fixed = TRUE) })
  verifier("workflows : reference introuvable : code 2, introuvable",
           { r <- wf(C2, "reference-inexistante"); identical(r$code, 2L) && grepl("introuvable", r$o, fixed = TRUE) })
  verifier("workflows : reference HEAD acceptee (usage du workflow) : C2 contre HEAD = C5, code 3",
           identical(wf(C2, "HEAD")$code, 3L))

  ## (b) entete
  ent <- function(lignes, nom = "v1.0.0.txt") {
    f <- file.path(base, nom)
    if (is.null(lignes)) { if (file.exists(f)) file.remove(f) } else {
      con <- file(f, open = "wb"); writeLines(lignes, con); close(con)
    }
    lancer(c("entete", f))
  }
  r <- ent(c(paste("cible", C2), "", "Message de l'etiquette."))
  verifier("entete valide : code 0 et SHA seul sur stdout", identical(r$code, 0L) && identical(r$o, C2))
  r <- ent(c(paste0("cible   ", C2, "  "), "", "Message."))
  verifier("entete valide, espaces multiples et finaux admis (comme avant) : code 0, SHA sur stdout",
           identical(r$code, 0L) && identical(r$o, C2))
  verifier("entete sans ligne 'cible' : code 2", identical(ent(c("autre chose", "", "Message."))$code, 2L))
  verifier("entete SHA de 39 caracteres : code 2",
           identical(ent(c(paste("cible", substr(C2, 1, 39)), "", "Message."))$code, 2L))
  verifier("entete SHA en majuscules : code 2 (minuscules seulement, comme avant)",
           identical(ent(c(paste("cible", toupper(C2)), "", "Message."))$code, 2L))
  verifier("entete ligne 2 non vide : code 2",
           identical(ent(c(paste("cible", C2), "texte", "Message."))$code, 2L))
  verifier("entete fichier vide : code 2", identical(ent(character(0))$code, 2L))
  verifier("entete fichier inexistant : code 2", identical(ent(NULL, "absent.txt")$code, 2L))
  verifier("entete sans argument : code 2", identical(lancer("entete")$code, 2L))

  ## (c) usage
  verifier("sous-commande inconnue : code 2", identical(lancer("inconnue")$code, 2L))
  verifier("aucune sous-commande : code 2", identical(lancer(character(0))$code, 2L))
  verifier("workflows avec un seul argument : code 2", identical(lancer(c("workflows", C2))$code, 2L))
  verifier("workflows avec trois arguments : code 2", identical(lancer(c("workflows", C2, C3, C3))$code, 2L))
  hors <- file.path(base, "hors_depot")
  dir.create(hors)
  Sys.setenv(GIT_CEILING_DIRECTORIES = base)
  verifier("hors d'un depot git : code 2 (workflows et entete)",
           identical(lancer(c("workflows", C2, C3), hors)$code, 2L) &&
             identical(lancer(c("entete", file.path(base, "v1.0.0.txt")), hors)$code, 2L))
  }, finally = nettoyer())
}

## --- (e) Pose reelle sur un origin nu et un clone ------------------------------
if (OUTILS_OK) local({
  variables <- c("GIT_CONFIG_NOSYSTEM", "GIT_CONFIG_GLOBAL", "GIT_COMMITTER_NAME", "GIT_COMMITTER_EMAIL",
                 "MUTATION", "AUTRE_CIBLE", "TEMOIN")
  anciennes <- Sys.getenv(variables, unset = NA)
  base <- tempfile("pose_etiquettes_")
  dir.create(base)
  base <- normalizePath(base, winslash = "/")
  on.exit({
    for (v in variables) {
      if (is.na(anciennes[[v]])) Sys.unsetenv(v) else do.call(Sys.setenv, as.list(anciennes[v]))
    }
    unlink(base, recursive = TRUE)
  })
  # Configuration git isolee de celle du poste (signature, hooks, nettoyage).
  ecrire_octets <- function(f, x) writeBin(charToRaw(enc2utf8(x)), f)
  ecrire_octets(file.path(base, "gitconfig"), "")
  Sys.setenv(GIT_CONFIG_NOSYSTEM = "1", GIT_CONFIG_GLOBAL = file.path(base, "gitconfig"),
             GIT_COMMITTER_NAME = "autre auteur", GIT_COMMITTER_EMAIL = "autre@example.invalid")

  origine <- file.path(base, "origine.git")
  clone <- file.path(base, "clone")
  git_dans <- function(d, ..., sortie = FALSE)
    suppressWarnings(system2("git", c("-C", shQuote(d), ...), stdout = sortie, stderr = FALSE))
  g <- function(...) git_dans(clone, ...)
  ecrire <- function(f, x) {
    dir.create(dirname(file.path(clone, f)), recursive = TRUE, showWarnings = FALSE)
    ecrire_octets(file.path(clone, f), paste0(x, "\n"))
  }
  valider <- function(msg) {
    g("add", "-A"); g("commit", "-q", "-m", shQuote(msg))
    g("rev-parse", "HEAD", sortie = TRUE)
  }
  dir.create(origine); dir.create(clone)
  init <- c(git_dans(origine, "init", "-q", "--bare"), g("init", "-q"),
            g("symbolic-ref", "HEAD", "refs/heads/main"),
            g("config", "user.name", "test"), g("config", "user.email", "test@example.invalid"),
            g("remote", "add", "origin", shQuote(origine)))

  # C1 : workflows differents de main ; C2 : sans DESCRIPTION ; C3 : sans
  # Version ; C4 : Version illisible ; C5 : 1.2.3 ; C6 : 1.3.0 (tete de main) ;
  # CH : 1.2.3 sur une branche hors de main.
  ecrire(".github/workflows/ci.yml", "a")
  ecrire("DESCRIPTION", "Title: essai\nVersion: 1.2.3")
  C1 <- valider("C1")
  ecrire(".github/workflows/ci.yml", "b")
  file.remove(file.path(clone, "DESCRIPTION"))
  C2 <- valider("C2")
  ecrire("DESCRIPTION", "Title: essai")
  C3 <- valider("C3")
  ecrire("DESCRIPTION", "Version: abc")
  C4 <- valider("C4")
  ecrire("DESCRIPTION", "Title: essai\nVersion: 1.2.3")
  C5 <- valider("C5")
  g("checkout", "-q", "-b", "cote")
  ecrire("README.md", "hors de main")
  CH <- valider("CH")
  g("checkout", "-q", "main")
  ecrire("DESCRIPTION", "Title: essai\nVersion: 1.3.0")
  C6 <- valider("C6")
  # Etiquette temoin, posee a la main : la liste des etiquettes d'origin n'est
  # jamais vide, une comparaison avant / apres ne peut pas etre vide (Q-79-5).
  init <- c(init, g("push", "-q", "origin", "main"),
            g("tag", "-a", "v0.0.1", C1, "-m", "temoin"),
            g("push", "-q", "origin", "refs/tags/v0.0.1"),
            # Etiquette locale etrangere : elle ne doit jamais etre poussee.
            g("tag", "-a", "etrangere", C5, "-m", "locale"))
  verifier("pose : origin nu et clone montes, sept commits, etiquette temoin poussee",
           all(init == 0L) && { s <- c(C1, C2, C3, C4, C5, C6, CH); all(grepl("^[0-9a-f]{40}$", s)) && !anyDuplicated(s) })

  # Toutes les references (branches comprises), sans filtre.
  references <- function(d) git_dans(d, "for-each-ref", shQuote("--format=%(refname) %(objectname)"),
                                     sortie = TRUE)
  # Vrai si la seule difference est l'ajout de l'etiquette « nom » sur origin.
  seule_ajoutee <- function(avant, apres, nom)
    all(avant %in% apres) && identical(sub(" .*$", "", setdiff(apres, avant)), paste0("refs/tags/", nom))
  dossier <- file.path(clone, ".github", "etiquettes")
  dir.create(dossier)
  entete <- function(cible) paste0("cible ", cible, "\n\n")
  # Le dossier ne contient que les fichiers nommes (contenus complets).
  deposer <- function(...) {
    contenus <- list(...)
    unlink(list.files(dossier, full.names = TRUE))
    for (nom in names(contenus)) ecrire_octets(file.path(dossier, paste0(nom, ".txt")), contenus[[nom]])
  }
  # Lanceur et « git » enveloppe : l'enveloppe n'altere que « git tag -a », selon
  # MUTATION, et laisse un temoin de son passage.
  ecrire_octets(file.path(base, "lancer.sh"), paste(c(
    "#!/usr/bin/env bash",
    "set -u",
    "if [ \"$1\" != \"-\" ]; then",
    "  REAL_GIT=$(command -v git); export REAL_GIT",
    "  d=\"$1\"",
    "  if command -v cygpath > /dev/null 2>&1; then d=$(cygpath -u \"$d\"); fi",
    "  PATH=\"$d:$PATH\"",
    "fi",
    "exec bash \"$2\"", ""), collapse = "\n"))
  dir.create(file.path(base, "enveloppe"))
  ecrire_octets(file.path(base, "enveloppe", "git"), paste(c(
    "#!/usr/bin/env bash",
    "set -eu",
    "args=(\"$@\")",
    "if [ \"${1-}\" = tag ] && [ \"${2-}\" = -a ]; then",
    "  [ \"${args[5]}\" = -F ] || exit 99",
    "  msg=\"${args[6]}\"",
    "  : > \"$TEMOIN\"",
    "  case \"$MUTATION\" in",
    "    ajout) cp \"$msg\" \"$msg.alt\"; echo 'ligne injectee' >> \"$msg.alt\"; args[6]=\"$msg.alt\" ;;",
    "    fin) head -c -1 \"$msg\" > \"$msg.alt\"; args[6]=\"$msg.alt\" ;;",
    "    nettoyage) args=(\"${args[@]:0:4}\" \"${args[@]:5}\") ;;",
    "    cible) args[3]=\"$AUTRE_CIBLE\" ;;",
    "    *) exit 98 ;;",
    "  esac",
    "fi",
    "exec \"$REAL_GIT\" \"${args[@]}\"", ""), collapse = "\n"))
  Sys.chmod(file.path(base, "enveloppe", "git"), "755")
  temoin <- file.path(base, "temoin")
  Sys.setenv(TEMOIN = temoin, AUTRE_CIBLE = C4, MUTATION = "")

  poser <- function(mutation = "") {
    Sys.setenv(MUTATION = mutation)
    ancien <- setwd(clone)
    on.exit(setwd(ancien))
    o <- suppressWarnings(system2(BASH, c(shQuote(file.path(base, "lancer.sh")),
                                          shQuote(if (nzchar(mutation)) file.path(base, "enveloppe") else "-"),
                                          shQuote(SCRIPT_POSE)), stdout = TRUE, stderr = TRUE))
    st <- attr(o, "status")
    list(o = paste(o, collapse = "\n"), code = if (is.null(st)) 0L else as.integer(st))
  }
  # Cas negatif : code et motif attendus, et aucune reference ajoutee ni
  # deplacee, sur origin comme dans le clone.
  refus <- function(nom, code, motif, mutation = "") {
    avant <- list(references(origine), references(clone))
    unlink(temoin)
    r <- poser(mutation)
    ok <- identical(r$code, code) && grepl(motif, r$o, fixed = TRUE) && grepl("::error", r$o, fixed = TRUE) &&
      length(avant[[1L]]) >= 2L && identical(list(references(origine), references(clone)), avant) &&
      (!nzchar(mutation) || file.exists(temoin))
    verifier(paste("pose refusee :", nom),
             if (ok) TRUE else sprintf("code %d ; sortie : %s", r$code, r$o))
  }

  # Message : lignes en « # », lignes vides repetees et finales, espaces finaux.
  message <- paste0("v1.2.3 \u2014 jalon d'essai\n\nVersion : 1.2.3.\n# ligne qui commence par un di\u00e8se\n",
                    "#463 : veille\n\n\n   retrait et espaces finaux   \n\n\n")

  ## cas negatifs
  deposer(v1.2.3 = paste0(entete(C5), message))
  refus("message altere (ligne ajoutee a la creation)", 4L, "diff\u00e8re du fichier", "ajout")
  refus("nettoyage par defaut de git (lignes en « # » retirees)", 4L, "diff\u00e8re du fichier", "nettoyage")
  refus("dernier saut de ligne perdu", 4L, "diff\u00e8re du fichier", "fin")
  refus("etiquette creee sur un autre commit", 4L, "ne d\u00e9signe pas la cible", "cible")
  deposer(v1.2.4 = paste0(entete(C5), message))
  refus("Version de DESCRIPTION (1.2.3) differente du nom (v1.2.4)", 2L, "Version de DESCRIPTION")
  deposer(v1.2.3 = paste0(entete(C2), message))
  refus("DESCRIPTION absent a la cible", 2L, "DESCRIPTION absent")
  deposer(v1.2.3 = paste0(entete(C3), message))
  refus("DESCRIPTION sans ligne Version", 2L, "Version illisible")
  deposer(v1.2.3 = paste0(entete(C4), message))
  refus("Version illisible", 2L, "Version illisible")
  deposer(v1.2.3 = paste0("cible ", substr(C5, 1, 39), "\n\n", message))
  refus("en-tete faux (SHA de 39 caracteres)", 2L, "ligne 1")
  deposer(v1.2.3 = paste0("cible ", C5, "\n", message))
  refus("en-tete faux (ligne 2 non vide)", 2L, "ligne 1")
  deposer(v1.2.3 = paste0(entete(CH), message))
  refus("cible hors de main", 2L, "anc\u00eatre de main")
  deposer(v1.2.3 = paste0(entete(strrep("0", 40)), message))
  refus("cible introuvable", 2L, "anc\u00eatre de main")
  deposer(v1.2.3 = paste0(entete(C1), message))
  refus("workflows de la cible differents de ceux de main", 3L, "ADR 0021")
  deposer(v1.2 = paste0(entete(C5), message))
  refus("nom invalide (v1.2)", 2L, "invalide")
  deposer("v1.2.3-rc" = paste0(entete(C5), message))
  refus("nom invalide (v1.2.3-rc)", 2L, "invalide")
  deposer(v1.2.3 = entete(C5))
  refus("message vide (en-tete seul)", 2L, "message d'\u00e9tiquette vide")
  deposer(v1.2.3 = paste0(entete(C5), "\n  \n\t\n"))
  refus("message de blancs seuls", 2L, "message d'\u00e9tiquette vide")
  deposer()
  refus("aucun fichier d'etiquette (jamais un succes silencieux)", 2L, "aucun fichier")

  deposer(v1.2.3 = paste0(entete(C5), message))
  g("remote", "set-url", "origin", shQuote(file.path(base, "inexistant.git")))
  refus("origin inaccessible : ls-remote en erreur, pas une absence", 5L, "lecture des \u00e9tiquettes d'origin impossible")
  g("remote", "set-url", "origin", shQuote(origine))
  crochet <- file.path(origine, "hooks", "pre-receive")
  dir.create(dirname(crochet), showWarnings = FALSE)
  ecrire_octets(crochet, "#!/bin/sh\nexit 1\n")
  Sys.chmod(crochet, "755")
  refus("push refuse par origin, etiquette locale retiree", 5L, "push refus\u00e9")
  unlink(crochet)

  ## cas positifs : memes depots, meme fichier que les cas d'alteration
  # Message relu dans l'objet d'origin, en octets (apres la premiere ligne vide).
  message_origine <- function(nom) {
    f <- file.path(base, "objet")
    system2("git", c("-C", shQuote(origine), "cat-file", "tag", nom), stdout = f, stderr = FALSE)
    o <- readBin(f, "raw", file.size(f))
    n <- which(o[-length(o)] == as.raw(10L) & o[-1L] == as.raw(10L))[1L]
    # Objet absent (pose refusee a tort) : echec des assertions, pas une erreur.
    if (is.na(n)) return(list(entete = "", message = raw(0)))
    list(entete = rawToChar(o[seq_len(n)]), message = o[-seq_len(n + 1L)])
  }
  cible_de <- function(nom) as.character(git_dans(origine, "rev-parse", shQuote(paste0(nom, "^{commit}")), sortie = TRUE))
  type_de <- function(nom) as.character(git_dans(origine, "cat-file", "-t", nom, sortie = TRUE))

  avant <- references(origine)
  r <- poser()
  verifier("pose : code 0, etiquette annotee poussee sur origin, a la bonne cible, aucune autre reference",
           if (identical(r$code, 0L) && identical(type_de("v1.2.3"), "tag") && identical(cible_de("v1.2.3"), C5) &&
               seule_ajoutee(avant, references(origine), "v1.2.3")) TRUE
           else sprintf("code %d ; sortie : %s", r$code, r$o))
  lu <- message_origine("v1.2.3")
  verifier("pose : message de l'objet identique au fichier octet a octet, lignes en « # » comprises",
           identical(lu$message, charToRaw(enc2utf8(message))) && length(lu$message) > 0L)
  verifier("pose : auteur Claude <noreply@anthropic.com>, malgre l'environnement et la configuration du clone",
           grepl("\ntagger Claude <noreply@anthropic.com> ", lu$entete, fixed = TRUE, useBytes = TRUE))
  verifier("pose : la configuration git du clone n'est pas modifiee",
           identical(g("config", "user.name", sortie = TRUE), "test"))

  # Etiquettes existantes : fichiers modifies (autre cible, autre message ;
  # workflows differents et Version differente pour le temoin) : rien ne bouge.
  deposer(v0.0.1 = paste0(entete(C2), "autre"), v1.2.3 = paste0(entete(C6), "autre message\n"))
  avant <- references(origine)
  r <- poser()
  verifier("etiquettes existantes : code 0, « existe deja », aucune deplacee ni reecrite",
           identical(r$code, 0L) && length(gregexpr("existe d\u00e9j\u00e0", r$o, fixed = TRUE)[[1L]]) == 2L &&
             identical(references(origine), avant))

  # Fichier sans saut de ligne final, a cote d'une etiquette deja posee.
  sans_fin <- "v1.3.0\n\n#dernier : sans saut de ligne"
  deposer(v1.2.3 = paste0(entete(C5), message), v1.3.0 = paste0(entete(C6), sans_fin))
  avant <- references(origine)
  r <- poser()
  lu <- message_origine("v1.3.0")
  verifier("pose d'une seconde etiquette, fichier sans saut de ligne final : message identique, cible C6",
           if (identical(r$code, 0L) && identical(cible_de("v1.3.0"), C6) &&
               identical(lu$message, charToRaw(sans_fin)) &&
               seule_ajoutee(avant, references(origine), "v1.3.0")) TRUE
           else sprintf("code %d ; sortie : %s", r$code, r$o))
})

## --- (f) Voie de repli : poser_etiquette_repli.sh (#690) ----------------------
SCRIPT_REPLI <- file.path(RACINE_GARDE, ".github", "scripts", "poser_etiquette_repli.sh")
verifier("poser_etiquette_repli.sh present dans le depot", file.exists(SCRIPT_REPLI))

if (OUTILS_OK && file.exists(SCRIPT_REPLI)) local({
  variables <- c("GIT_CONFIG_NOSYSTEM", "GIT_CONFIG_GLOBAL", "GIT_CEILING_DIRECTORIES", "GIT_COMMITTER_NAME",
                 "GIT_COMMITTER_EMAIL", "GIT_NO_REPLACE_OBJECTS", "TMPDIR", "MUTATION", "AUTRE_CIBLE",
                 "TEMOIN", "PANNE")
  anciennes <- Sys.getenv(variables, unset = NA)
  restaurer <- function(v)
    if (is.na(anciennes[[v]])) Sys.unsetenv(v) else do.call(Sys.setenv, as.list(anciennes[v]))
  base <- tempfile("repli_etiquette_")
  dir.create(base)
  base <- normalizePath(base, winslash = "/")
  on.exit({
    for (v in variables) restaurer(v)
    unlink(base, recursive = TRUE)
  })
  ecrire_octets <- function(f, x) writeBin(charToRaw(enc2utf8(x)), f)
  ecrire_octets(file.path(base, "gitconfig"), "")
  Sys.setenv(GIT_CONFIG_NOSYSTEM = "1", GIT_CONFIG_GLOBAL = file.path(base, "gitconfig"),
             GIT_CEILING_DIRECTORIES = base)
  Sys.unsetenv(c("GIT_COMMITTER_NAME", "GIT_COMMITTER_EMAIL", "GIT_NO_REPLACE_OBJECTS"))

  origine <- file.path(base, "origine.git")
  auteur <- file.path(base, "auteur")
  poseur <- file.path(base, "poseur")
  git_dans <- function(d, ..., sortie = FALSE)
    suppressWarnings(system2("git", c("-C", shQuote(d), ...), stdout = sortie, stderr = FALSE))
  ga <- function(...) git_dans(auteur, ...)
  gp <- function(...) git_dans(poseur, ...)
  ecrire <- function(f, x) {
    dir.create(dirname(file.path(auteur, f)), recursive = TRUE, showWarnings = FALSE)
    ecrire_octets(file.path(auteur, f), paste0(x, "\n"))
  }
  valider <- function(msg) {
    ga("add", "-A"); ga("commit", "-q", "--allow-empty", "-m", shQuote(msg))
    ga("rev-parse", "HEAD", sortie = TRUE)
  }
  identite <- function(d, nom)
    c(git_dans(d, "config", "user.name", shQuote(nom)),
      git_dans(d, "config", "user.email", "essai@example.invalid"))

  dir.create(origine); dir.create(auteur)
  init <- c(git_dans(origine, "init", "-q", "--bare"), git_dans(origine, "symbolic-ref", "HEAD", "refs/heads/main"),
            ga("init", "-q"), ga("symbolic-ref", "HEAD", "refs/heads/main"), identite(auteur, "auteur essai"),
            ga("remote", "add", "origin", shQuote(origine)))
  # C0 : sans DESCRIPTION ; C1 : 1.2.3 ; C2 : 1.3.0 ; CH : 1.2.3, hors de main ;
  # LE : sur CH, avec un fichier d'etiquette qui vise CH (leurre hors de main).
  ecrire("README.md", "zero")
  C0 <- valider("C0")
  ecrire("DESCRIPTION", "Title: essai\nVersion: 1.2.3")
  C1 <- valider("C1")
  ga("checkout", "-q", "-b", "cote")
  ecrire("README.md", "hors de main")
  CH <- valider("CH")
  ga("checkout", "-q", "-b", "leurre")
  ecrire(".github/etiquettes/v1.2.3.txt", paste0("cible ", CH, "\n\nleurre"))
  LE <- valider("LE")
  ga("checkout", "-q", "main")
  ecrire("DESCRIPTION", "Title: essai\nVersion: 1.3.0")
  C2 <- valider("C2")
  init <- c(init, ga("push", "-q", "origin", "main", "cote", "leurre"),
            system2("git", c("clone", "-q", shQuote(origine), shQuote(poseur)), stdout = FALSE, stderr = FALSE),
            identite(poseur, "poseur essai"))
  verifier("repli : origin nu, clone qui ecrit et clone qui pose montes, cinq commits",
           all(init == 0L) && { s <- c(C0, C1, C2, CH, LE); all(grepl("^[0-9a-f]{40}$", s)) && !anyDuplicated(s) })

  # Publie (contenu NULL : retire) le fichier d'etiquette sur main. Le clone qui
  # pose n'est pas mis a jour : seul le script le fait.
  publier <- function(nom, contenu) {
    f <- file.path(auteur, ".github", "etiquettes", paste0(nom, ".txt"))
    dir.create(dirname(f), recursive = TRUE, showWarnings = FALSE)
    if (is.null(contenu)) unlink(f) else ecrire_octets(f, contenu)
    valider(paste("etiquette", nom))
    ga("push", "-q", "origin", "main")
  }
  entete <- function(cible) paste0("cible ", cible, "\n\n")
  message <- paste0("v1.2.3 \u2014 jalon d'essai\n\nVersion : 1.2.3.\n# ligne qui commence par un di\u00e8se\n",
                    "#463 : veille\n\n\n   retrait et espaces finaux   \n\n\n")
  conforme <- paste0(entete(C1), message)

  # Appelant : lance le script dans les formes ou « set -e » est ignore, ou le
  # charge par « source ».
  ecrire_octets(file.path(base, "appelant.sh"), paste(c(
    "#!/usr/bin/env bash",
    "set -u",
    "if [ \"$1\" != \"-\" ]; then",
    "  REAL_GIT=$(command -v git); export REAL_GIT",
    "  d=\"$1\"",
    "  if command -v cygpath > /dev/null 2>&1; then d=$(cygpath -u \"$d\"); fi",
    "  PATH=\"$d:$PATH\"",
    "fi",
    "forme=\"$2\"",
    "shift 2",
    "case \"$forme\" in",
    "  direct) exec bash \"$@\" ;;",
    "  et) bash \"$@\" && echo SUITE ;;",
    "  si) if bash \"$@\"; then echo SUITE; else echo \"SINON $?\"; fi ;;",
    "  ou) bash \"$@\" || echo \"SINON $?\" ;;",
    "  source) s=\"$1\"; shift; source \"$s\" \"$@\" && echo SUITE ;;",
    "  *) exit 97 ;;",
    "esac", ""), collapse = "\n"))
  dir.create(file.path(base, "enveloppe"))
  ecrire_octets(file.path(base, "enveloppe", "git"), paste(c(
    "#!/usr/bin/env bash",
    "set -eu",
    "args=(\"$@\")",
    "if [ \"${1-}\" = tag ] && [ \"${2-}\" = -a ]; then",
    "  [ \"${args[5]}\" = -F ] || exit 99",
    "  msg=\"${args[6]}\"",
    "  : > \"$TEMOIN\"",
    "  case \"$MUTATION\" in",
    "    ajout) cp \"$msg\" \"$msg.alt\"; echo 'ligne injectee' >> \"$msg.alt\"; args[6]=\"$msg.alt\" ;;",
    "    fin) head -c -1 \"$msg\" > \"$msg.alt\"; args[6]=\"$msg.alt\" ;;",
    "    nettoyage) args=(\"${args[@]:0:4}\" \"${args[@]:5}\") ;;",
    "    cible) args[3]=\"$AUTRE_CIBLE\" ;;",
    "    leger) args=(tag \"${args[2]}\" \"${args[3]}\") ;;",
    "    vide) : > \"$msg.alt\"; args[6]=\"$msg.alt\" ;;",
    "    *) exit 98 ;;",
    "  esac",
    "fi",
    "exec \"$REAL_GIT\" \"${args[@]}\"", ""), collapse = "\n"))
  Sys.chmod(file.path(base, "enveloppe", "git"), "755")
  # Panne : la commande dont le nom et les arguments suivent le motif PANNE
  # echoue et laisse le temoin ; les autres appels passent a la vraie commande.
  dir.create(file.path(base, "panne"))
  for (commande in c("git", "head", "tail", "sed")) {
    ecrire_octets(file.path(base, "panne", commande), paste(c(
      "#!/usr/bin/env bash",
      "if [[ \"${0##*/} $*\" == $PANNE ]]; then : > \"$TEMOIN\"; exit 1; fi",
      "PATH=\"${PATH#*:}\" exec \"${0##*/}\" \"$@\"", ""), collapse = "\n"))
    Sys.chmod(file.path(base, "panne", commande), "755")
  }
  temoin <- file.path(base, "temoin")
  Sys.setenv(TEMOIN = temoin, AUTRE_CIBLE = C2, MUTATION = "", PANNE = "")

  # Copie privee de « set -e » (avec la garde qu'elle appelle).
  dir.create(file.path(base, "sans_e"))
  sans_e <- file.path(base, "sans_e", "poser_etiquette_repli.sh")
  repli <- readLines(SCRIPT_REPLI, encoding = "UTF-8", warn = FALSE)
  writeLines(sub("^set -euo pipefail$", "set -uo pipefail", repli), sans_e, useBytes = TRUE)
  file.copy(SCRIPT, file.path(base, "sans_e", "garde_etiquette.sh"))
  verifier("repli : la copie ne differe du script que par le retrait de « set -e »",
           sum(readLines(sans_e, encoding = "UTF-8") != repli) == 1L &&
             any(readLines(sans_e) == "set -uo pipefail"))

  lancer <- function(args, script = SCRIPT_REPLI, mutation = "", forme = "direct", dans = poseur,
                     panne = "") {
    Sys.setenv(MUTATION = mutation, PANNE = panne)
    enveloppe <- if (nzchar(panne)) file.path(base, "panne")
                 else if (nzchar(mutation)) file.path(base, "enveloppe") else "-"
    ancien <- setwd(dans)
    on.exit(setwd(ancien))
    o <- suppressWarnings(system2(BASH, c(shQuote(file.path(base, "appelant.sh")),
                                          shQuote(enveloppe), forme, shQuote(script), vapply(args, shQuote, "")),
                                  stdout = TRUE, stderr = TRUE))
    st <- attr(o, "status")
    list(o = paste(o, collapse = "\n"), code = if (is.null(st)) 0L else as.integer(st))
  }
  tags_de <- function(d) as.character(git_dans(d, "for-each-ref", shQuote("--format=%(refname) %(objectname)"),
                                               "refs/tags", sortie = TRUE))
  # git ls-remote de l'origin temporaire : vide n'a de sens que si la lecture
  # aboutit (branche main listee).
  etiquettes_origine <- function() {
    lire <- function(...) suppressWarnings(system2("git", c("ls-remote", ..., shQuote(origine)),
                                                   stdout = TRUE, stderr = FALSE))
    t <- lire("--tags")
    if (!is.null(attr(t, "status")) || !any(grepl("refs/heads/main", lire("--heads"), fixed = TRUE))) NA
    else as.character(t)
  }

  # Refus : code et motif attendus, etiquettes d'origin et du clone inchangees,
  # et, sauf mention contraire, aucune etiquette sur origin.
  refus <- function(nom, args, code, motif, script, mutation = "", forme = "direct", dans = poseur,
                    vide = TRUE, panne = "") {
    avant <- list(etiquettes_origine(), tags_de(poseur))
    unlink(temoin)
    r <- lancer(args, script, mutation, forme, dans, panne)
    enchaine <- forme %in% c("si", "ou")
    ok <- identical(r$code, if (enchaine) 0L else code) &&
      (!enchaine || grepl(paste("SINON", code), r$o, fixed = TRUE)) &&
      grepl("ARR\u00caT", r$o, fixed = TRUE) && grepl(motif, r$o, fixed = TRUE) &&
      !grepl("SUITE", r$o, fixed = TRUE) && !grepl("pos\u00e9e sur", r$o, fixed = TRUE) &&
      !anyNA(avant[[1L]]) && (!vide || length(avant[[1L]]) == 0L) &&
      identical(list(etiquettes_origine(), tags_de(poseur)), avant) &&
      (!nzchar(paste0(mutation, panne)) || file.exists(temoin))
    verifier(paste0("repli refuse", if (identical(script, sans_e)) " (sans set -e)" else "", " : ", nom),
             if (ok) TRUE else sprintf("code %d ; sortie : %s", r$code, r$o))
  }

  hors <- file.path(base, "hors_depot")
  dir.create(hors)
  inexistant <- file.path(base, "inexistant.git")
  crochet <- file.path(origine, "hooks", "pre-receive")
  dir.create(dirname(crochet), showWarnings = FALSE)
  ordinaire <- c("v1.2.3", C1)

  # Remplacant de C1 (Version 1.2.3) : l'arbre de C2 (Version 1.3.0), parent C0.
  R1 <- as.character(gp("commit-tree", shQuote(paste0(C2, "^{tree}")), "-p", C0, "-m", "remplacant",
                        sortie = TRUE))
  piege <- c(gp("replace", C1, R1) == 0L,
             identical(as.character(gp("show", paste0(C1, ":DESCRIPTION"), sortie = TRUE)),
                       c("Title: essai", "Version: 1.3.0")))
  verifier("repli : « git replace » prete a C1, dans le clone qui pose, le DESCRIPTION de version 1.3.0",
           all(piege))
  gp("replace", "-d", C1)

  for (s in c(SCRIPT_REPLI, sans_e)) {
    refus("aucun argument", character(0), 2L, "usage", s)
    refus("un seul argument", "v1.2.3", 2L, "usage", s)
    refus("quatre arguments", c(ordinaire, "f", "g"), 2L, "usage", s)
    publier("v1.2.3", conforme)
    refus("nom invalide (v1.2)", c("v1.2", C1), 2L, "nom d'\u00e9tiquette invalide", s)
    refus("cible abregee", c("v1.2.3", substr(C1, 1, 12)), 2L, "40 caract\u00e8res", s)
    refus("hors d'un depot git", ordinaire, 2L, "hors d'un d\u00e9p\u00f4t git", s, dans = hors)
    refus("charge par « source », a gauche de « && »", ordinaire, 2L, "jamais par \u00ab source \u00bb", s,
          forme = "source")
    Sys.setenv(TMPDIR = file.path(base, "absent"))
    refus("dossier temporaire impossible", ordinaire, 2L, "dossier temporaire", s)
    restaurer("TMPDIR")
    # fetch en echec, push possible : seul l'arret du fetch empeche la pose
    # depuis un origin/main en retard.
    gp("fetch", "-q", "origin")
    gp("remote", "set-url", "origin", shQuote(inexistant))
    gp("remote", "set-url", "--push", "origin", shQuote(origine))
    refus("fetch de main en echec", ordinaire, 5L, "git fetch de main depuis origin a \u00e9chou\u00e9", s)
    gp("config", "--unset", "remote.origin.pushurl")
    gp("remote", "set-url", "origin", shQuote(origine))

    # Refspec du clone qui ne couvre pas main : le fichier, retire de main,
    # reste dans la reference de suivi tant qu'elle n'est pas nommee au fetch.
    publier("v1.2.3", conforme)
    gp("fetch", "-q", "origin")
    publier("v1.2.3", NULL)
    gp("config", "remote.origin.fetch", shQuote("+refs/heads/cote:refs/remotes/origin/cote"))
    refus("refspec sans main, reference de suivi perimee", ordinaire, 2L, "absent d'origin/main", s)
    gp("config", "remote.origin.fetch", shQuote("+refs/heads/*:refs/remotes/origin/*"))

    # Etiquette locale « origin/main », que la reference courte designerait : un
    # cas pour chacune des trois lectures de main.
    leurre <- function(commit, nom, args, motif) {
      gp("tag", "origin/main", commit)
      refus(paste("etiquette locale « origin/main » :", nom), args, 2L, motif, s)
      gp("tag", "-d", "origin/main")
    }
    publier("v1.2.3", conforme)
    gp("fetch", "-q", "origin")
    ancien <- as.character(gp("rev-parse", "refs/remotes/origin/main", sortie = TRUE))
    publier("v1.2.3", NULL)
    leurre(ancien, "fichier retire de main", ordinaire, "absent d'origin/main")
    publier("v1.2.3", conforme)
    ecrire_octets(file.path(base, "local.txt"), paste0(entete(C1), "autre message\n"))
    leurre(C2, "fichier sur main, copie locale", c(ordinaire, file.path(base, "local.txt")),
           "existe d\u00e9j\u00e0 sur origin/main")
    publier("v1.2.3", paste0(entete(CH), message))
    leurre(LE, "cible hors de main", c("v1.2.3", CH), "anc\u00eatre d'origin/main")

    publier("v1.2.3", paste0(entete(CH), message))
    refus("cible hors d'origin/main", c("v1.2.3", CH), 2L, "anc\u00eatre d'origin/main", s)
    refus("cible introuvable", c("v1.2.3", strrep("0", 40)), 2L, "anc\u00eatre d'origin/main", s)
    publier("v1.2.3", paste0(entete(C0), message))
    refus("DESCRIPTION absent a la cible", c("v1.2.3", C0), 2L, "DESCRIPTION absent", s)
    publier("v1.2.4", conforme)
    refus("Version (1.2.3) differente du nom (v1.2.4)", c("v1.2.4", C1), 2L, "ne porte pas la ligne", s)
    refus("meme controle, a gauche de « && »", c("v1.2.4", C1), 2L, "ne porte pas la ligne", s, forme = "et")
    refus("meme controle, dans un « if »", c("v1.2.4", C1), 2L, "ne porte pas la ligne", s, forme = "si")
    refus("meme controle, avec « || »", c("v1.2.4", C1), 2L, "ne porte pas la ligne", s, forme = "ou")
    publier("v1.3.0", paste0(entete(C1), message))
    gp("replace", C1, R1)
    refus("« git replace » local prete a la cible la version du nom", c("v1.3.0", C1), 2L,
          "ne porte pas la ligne", s)
    gp("replace", "-d", C1)
    publier("v1.3.0", NULL)

    publier("v1.2.3", NULL)
    refus("fichier d'etiquette absent d'origin/main", ordinaire, 2L, "absent d'origin/main", s)
    refus("fichier local introuvable", c(ordinaire, file.path(base, "absent.txt")), 2L,
          "fichier de message illisible", s)
    publier("v1.2.3", conforme)
    ecrire_octets(file.path(base, "local.txt"), paste0(entete(C1), "autre message\n"))
    refus("fichier local alors que le fichier est sur main", c(ordinaire, file.path(base, "local.txt")), 2L,
          "existe d\u00e9j\u00e0 sur origin/main", s)
    publier("v1.2.3", paste0("autre chose\n\n", message))
    refus("en-tete sans ligne « cible »", ordinaire, 2L, "en-t\u00eate", s)
    publier("v1.2.3", paste0("cible ", C1, "\ntexte\n", message))
    refus("en-tete : ligne 2 non vide", ordinaire, 2L, "en-t\u00eate", s)
    publier("v1.2.3", paste0(entete(C2), message))
    refus("ligne 1 d'une autre cible", ordinaire, 2L, "la ligne 1 du fichier n'est pas", s)
    publier("v1.2.3", paste0("cible  ", C1, " \n\n", message))
    refus("ligne 1 avec espaces en trop (admise par la garde seule)", ordinaire, 2L,
          "la ligne 1 du fichier n'est pas", s)
    publier("v1.2.3", entete(C1))
    refus("message vide", ordinaire, 2L, "message d'\u00e9tiquette vide", s)
    publier("v1.2.3", paste0(entete(C1), "\n  \n\t\n"))
    refus("message de blancs seuls", ordinaire, 2L, "message d'\u00e9tiquette vide", s)

    publier("v1.2.3", conforme)
    gp("tag", "-a", "v1.2.3", C0, "-m", "anterieure")
    refus("etiquette locale anterieure, non touchee", ordinaire, 2L, "git tag -a a \u00e9chou\u00e9", s)
    gp("tag", "-d", "v1.2.3")
    refus("objet non annote", ordinaire, 4L, "n'est pas un objet tag", s, mutation = "leger")
    refus("etiquette creee sur un autre commit", ordinaire, 4L, "ne d\u00e9signe pas la cible", s,
          mutation = "cible")
    refus("message relu vide", ordinaire, 4L, "message relu vide", s, mutation = "vide")
    refus("message altere (ligne ajoutee)", ordinaire, 4L, "diff\u00e8re du fichier", s, mutation = "ajout")
    refus("message altere, a gauche de « && »", ordinaire, 4L, "diff\u00e8re du fichier", s, mutation = "ajout",
          forme = "et")
    refus("lignes en « # » retirees", ordinaire, 4L, "diff\u00e8re du fichier", s, mutation = "nettoyage")
    refus("dernier saut de ligne perdu", ordinaire, 4L, "diff\u00e8re du fichier", s, mutation = "fin")

    pannes <- list(
      list("head -n 1 *", 2L, "fichier d'\u00e9tiquette illisible"),
      list("tail -n +3 *", 2L, "message illisible"),
      list("git cat-file -t *", 4L, "\u00e9tiquette cr\u00e9\u00e9e illisible"),
      list("git rev-parse refs/tags/*", 4L, "cible de l'\u00e9tiquette cr\u00e9\u00e9e illisible"),
      list("git cat-file tag *", 4L, "objet \u00e9tiquette illisible"),
      list("sed 1,/^$/d *", 4L, "message de l'objet \u00e9tiquette illisible"))
    for (x in pannes)
      refus(paste("commande en panne :", x[[1L]]), ordinaire, x[[2L]], x[[3L]], s, panne = x[[1L]])
    publier("v1.2.3", NULL)
    refus("commande en panne : git ls-tree (fichier local)", c(ordinaire, file.path(base, "local.txt")), 2L,
          "lecture d'origin/main impossible", s, panne = "git ls-tree *")
    publier("v1.2.3", conforme)

    ecrire_octets(crochet, "#!/bin/sh\nexit 1\n")
    Sys.chmod(crochet, "755")
    refus("push refuse par origin, etiquette locale retiree", ordinaire, 5L, "push refus\u00e9", s)
    unlink(crochet)
  }

  ## cas nominaux
  message_origine <- function(nom) {
    f <- file.path(base, "objet")
    system2("git", c("-C", shQuote(origine), "cat-file", "tag", nom), stdout = f, stderr = FALSE)
    o <- readBin(f, "raw", file.size(f))
    n <- which(o[-length(o)] == as.raw(10L) & o[-1L] == as.raw(10L))[1L]
    if (is.na(n)) return(list(entete = "", message = raw(0)))
    list(entete = rawToChar(o[seq_len(n)]), message = o[-seq_len(n + 1L)])
  }
  cible_de <- function(nom) as.character(git_dans(origine, "rev-parse", shQuote(paste0(nom, "^{commit}")), sortie = TRUE))
  noms_origine <- function() sort(sub("^.*\t", "", etiquettes_origine()))

  publier("v1.2.3", conforme)
  # Etiquette locale etrangere et push.followTags : elle ne doit pas partir.
  gp("tag", "-a", "etrangere", C0, "-m", "locale")
  gp("config", "push.followTags", "true")
  r <- lancer(ordinaire, forme = "et")
  lu <- message_origine("v1.2.3")
  verifier("repli, cas nominal (clone en retard) : code 0, seule v1.2.3 sur origin, a la bonne cible",
           if (identical(r$code, 0L) && grepl("SUITE", r$o, fixed = TRUE) && identical(cible_de("v1.2.3"), C1) &&
               identical(noms_origine(), c("refs/tags/v1.2.3", "refs/tags/v1.2.3^{}"))) TRUE
           else sprintf("code %d ; sortie : %s", r$code, r$o))
  verifier("repli : message distant identique au fichier octet a octet, lignes en « # » comprises",
           identical(lu$message, charToRaw(enc2utf8(message))) && length(lu$message) > 0L)
  verifier("repli : auteur de l'etiquette = identite git de celui qui lance",
           grepl("\ntagger poseur essai <essai@example.invalid> ", lu$entete, fixed = TRUE, useBytes = TRUE))
  refus("relance apres la pose : etiquette ni deplacee ni reecrite", ordinaire, 2L, "git tag -a a \u00e9chou\u00e9",
        SCRIPT_REPLI, vide = FALSE)
  # Etiquette differente sur origin, inconnue du clone : le push est refuse par
  # git. Message autre : un objet identique a l'octet pres (meme seconde) serait
  # deja en place, et rien ne serait deplace.
  publier("v1.2.3", paste0(entete(C1), "autre message\n"))
  gp("tag", "-d", "v1.2.3")
  gp("config", "remote.origin.tagOpt", "--no-tags")
  refus("etiquette deja sur origin, inconnue du clone : push refuse", ordinaire, 5L, "push refus\u00e9",
        SCRIPT_REPLI, vide = FALSE)

  # Second cas du § 2 : fichier pas encore sur main, copie locale en chemin
  # relatif au repertoire d'appel.
  second <- "v1.3.0\n\n#dernier : sans saut de ligne"
  ecrire_octets(file.path(poseur, "copie.txt"), paste0(entete(C2), second))
  r <- lancer(c("v1.3.0", C2, "copie.txt"))
  lu <- message_origine("v1.3.0")
  verifier("repli, fichier pas encore sur main : pose depuis la copie locale, message identique, cible C2",
           if (identical(r$code, 0L) && identical(cible_de("v1.3.0"), C2) &&
               identical(lu$message, charToRaw(second))) TRUE
           else sprintf("code %d ; sortie : %s", r$code, r$o))
})

fin_fichier()
