###############################################################################
#  tests/unitaires/test_garde_etiquettes.R  --  GARDE DES WORKFLOWS DE
#  etiquettes.yml (issue #630, ADR 0021 annote le 29/11/2026)
#
#  Teste .github/scripts/garde_etiquette.sh sur des depots git temporaires :
#  (a) sous-commande workflows : code 0 si .github/workflows/ est identique a
#      la cible et a la reference ; code 3 (avec message qui cite l'ADR 0021,
#      § 2 et le fichier) si un workflow est modifie, ajoute ou retire ; code 2
#      si la comparaison est vide (aucun workflow d'un cote ou des deux : elle
#      passerait pour identique, jamais 0), si la cible n'est pas un SHA de 40
#      caracteres minuscules, ou si un commit est introuvable ;
#  (b) sous-commande entete : code 0 et SHA sur stdout pour un en-tete conforme,
#      code 2 sinon (meme expression que celle qu'etiquettes.yml portait en
#      ligne) ;
#  (c) usage : sous-commande inconnue, arguments manquants, hors depot : code 2 ;
#  (d) structure de .github/workflows/etiquettes.yml : controle d'en-tete, puis
#      controle d'existence de l'etiquette (ls-remote), puis garde des
#      workflows (dont l'echec arrete la boucle : « || exit 1 »), puis git tag -a ;
#      cas negatifs executes sur un texte modifie en memoire. La garde avant le
#      controle d'existence est interdite : la cible d'une etiquette deja posee
#      a pu avoir des workflows differents de main.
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
RACINE_GARDE <- normalizePath(file.path(.dossier, "..", ".."), mustWork = TRUE)
SCRIPT <- file.path(RACINE_GARDE, ".github", "scripts", "garde_etiquette.sh")
YML <- file.path(RACINE_GARDE, ".github", "workflows", "etiquettes.yml")
verifier("garde_etiquette.sh et etiquettes.yml presents dans le depot", file.exists(SCRIPT) && file.exists(YML))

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

## --- (d) Structure de etiquettes.yml (texte seul, sans bash ni git) -----------
# Lignes de code (commentaires exclus) ou chaque motif apparait ; l'ordre exige
# un exemplaire de chaque, dans l'ordre : entete < ls-remote < workflows < tag.
MOTIFS_ORDRE <- c("garde_etiquette.sh entete", "ls-remote --exit-code", "garde_etiquette.sh workflows", "git tag -a")
positions <- function(lignes) {
  code <- sub("^[[:space:]]*#.*$", "", lignes)
  lapply(MOTIFS_ORDRE, function(m) grep(m, code, fixed = TRUE))
}
# L'echec de la garde doit arreter la boucle : la ligne de la garde des
# workflows se termine par « || exit 1 » (« || true » la rendrait sans effet).
garde_arrete_boucle <- function(lignes) {
  p <- positions(lignes)[[3L]]
  length(p) == 1L &&
    grepl("garde_etiquette.sh workflows \"$cible\" HEAD || exit 1", lignes[p], fixed = TRUE) &&
    grepl("\\|\\| exit 1[[:space:]]*$", lignes[p])
}
ordre_conforme <- function(lignes) {
  p <- positions(lignes)
  all(lengths(p) == 1L) && !is.unsorted(unlist(p), strictly = TRUE) && garde_arrete_boucle(lignes)
}
yml <- readLines(YML, encoding = "UTF-8", warn = FALSE)
verifier("etiquettes.yml : chaque appel cherche (entete, ls-remote, workflows, tag) trouve exactement une fois",
         all(lengths(positions(yml)) == 1L))
verifier("etiquettes.yml : entete, puis ls-remote, puis workflows, puis git tag -a",
         ordre_conforme(yml))
verifier("etiquettes.yml : l'expression du SHA n'est plus dupliquee en ligne (elle vit dans le script)",
         !any(grepl("{40}", yml, fixed = TRUE)) && !any(grepl("\\{40\\}", yml, fixed = TRUE)))
# Cas negatif, execute : la garde des workflows placee avant le controle
# d'existence (ordre interdit) est refusee.
yml_inverse <- local({
  p <- unlist(positions(yml))
  l <- yml
  i_r <- p[2L]; i_w <- p[3L]
  # la garde est remontee juste avant la ligne « if git ls-remote ... » (i_w
  # suit i_r : l'indice i_r reste valide apres le retrait)
  garde_w <- l[i_w]
  l <- l[-i_w]
  append(l, garde_w, after = i_r - 1L)
})
verifier("etiquettes.yml, cas negatif execute : garde des workflows avant le controle d'existence, ordre refuse",
         !ordre_conforme(yml_inverse) && ordre_conforme(yml))
verifier("etiquettes.yml, cas negatif execute : un appel supprime (workflows), refuse",
         !ordre_conforme(yml[-unlist(positions(yml))[3L]]))
# Cas negatif execute : l'echec de la garde n'arrete plus la boucle
# (« || true » a la place de « || exit 1 ») ; le texte est modifie en memoire.
yml_sans_arret <- local({
  l <- yml
  i_w <- positions(l)[[3L]]
  l[i_w] <- sub("|| exit 1", "|| true", l[i_w], fixed = TRUE)
  l
})
verifier("etiquettes.yml, cas negatif execute : garde suivie de « || true » (echec sans arret de la boucle), refusee",
         grepl("|| true", yml_sans_arret[positions(yml_sans_arret)[[3L]]], fixed = TRUE) &&
           !garde_arrete_boucle(yml_sans_arret) && !ordre_conforme(yml_sans_arret) && garde_arrete_boucle(yml))
verifier("etiquettes.yml : la garde des workflows se termine par « || exit 1 » (son echec arrete la boucle)",
         garde_arrete_boucle(yml))

## --- Depots temporaires -------------------------------------------------------
if (!OUTILS_OK) {
  cat("  [saute] garde_etiquette.sh sur depots git temporaires : bash ou git introuvable\n")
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

fin_fichier()
