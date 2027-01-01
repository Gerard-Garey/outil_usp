###############################################################################
#  R/display_helpers.R  --  COUCHE D'AFFICHAGE
#
#  Ce fichier ne contient AUCUN calcul statistique, actuariel ou de calibration.
#  Il se limite a :
#    - formater des nombres, des libelles et des tableaux ;
#    - tracer des graphiques a partir de quantites DEJA calculees par
#      run_engine() et exposees dans res$plots_data ;
#    - produire des messages et des regroupements de presentation.
#
#  Les graphiques utilisent plotly lorsque le paquet est disponible, et
#  retombent sinon sur les graphiques de base R, SANS changer les donnees
#  tracees. Le moteur graphique est un choix de presentation, pas de methode.
###############################################################################

# ref : lignes de reference (gris moyen) ; ref_texte : texte qui les libelle,
# gris fonce plus contraste sur fond blanc (#162). regle : point de sigma_(J-1)
# fixe par la regle de minimum (plot_mw_facteurs(), #310), ambre distinct de
# trait (reference f = 1 du meme graphique). noir : moyenne des sigma_USP
# simules de plot_boot_sigma(), distincte du gris de sigma standard (ref) ;
# ecart CIELAB simule d'au moins 40 avec trait, pt, regle et ref, en vision
# normale, deuteranopie, protanopie et tritanopie (#392).
COUL <- list(trait = "#B03A2E", pt = "#00468C", env = "#C8DCFA",
             ref = "#7F8C8D", vert = "#00B450", fond = "#FFFFFF",
             env_sim = "#E8F0FC", ref_texte = "#4D5656", regle = "#B9770E",
             noir = "#000000")

# L'option usp.graphiques_base force les branches base R des plot_*() meme si
# plotly est installe. Elle n'est posee que par rapport_html() (graphiques
# figes en PNG), qui la restaure en sortie ; l'application ne la pose jamais.
.plotly_dispo <- function()
  !isTRUE(getOption("usp.graphiques_base")) && requireNamespace("plotly", quietly = TRUE)

# --- Virgule decimale des nombres affiches (#236) ----------------------------
# Formateur d'affichage unique des notes, libelles et tableaux de
# l'application et du rapport fige. Il ne fait aucun calcul : le nombre est
# ecrit exactement comme avant, puis son point decimal (le premier et seul
# point de l'ecriture d'un nombre) devient une virgule. Arrondi, nombre de
# chiffres, signe, notation scientifique, NA, NaN et Inf sont ceux de
# l'ecriture d'origine :
#  - par defaut, sprintf(fmt, x), fmt etant une seule conversion numerique
#    ("%.4f", "%+.2f", "%.3g"...) ; pour un nombre fini, identique a
#    formatC(format = "f" ou "g", flag = "+") ;
#  - digits donne : format(x, digits = digits), valeur par valeur (sans
#    l'alignement que format() applique a un vecteur) ; digits = 15 reproduit
#    as.character(), getOption("digits") reproduit format(x) et cat(x).
# Pas d'espace des milliers : l'ecriture d'origine n'en a pas. Les exports
# CSV et xlsx, les valeurs relues (saisie, import) et les chaines lues par un
# parseur gardent le point (hors champ de #236).
# Entier ou logique (colonne tout NA) : converti en double, sprintf() refusant
# "%f" sur un entier (formatC(), utilise avant #236, l'acceptait).
.num_fr <- function(x, fmt = "%.4f", digits = NULL) {
  if (is.integer(x) || is.logical(x)) x <- as.double(x)
  s <- if (is.null(digits)) sprintf(fmt, x)
       else vapply(x, function(v) format(v, digits = digits), "", USE.NAMES = FALSE)
  sub(".", ",", s, fixed = TRUE)
}
# Formateur par defaut : reproduit format(x) et cat(x) (digits =
# getOption("digits")), en virgule decimale.
.num_fr_defaut <- function(x) .num_fr(x, digits = getOption("digits"))
# Valeur saisie restituee sans perte, en virgule decimale : 15 chiffres
# significatifs s'ils se relisent en la meme valeur, sinon 17, qui restituent
# tout double (regle de .xlsx_nombre(), moteur). x : une valeur, NA admis.
.num_fr_exact <- function(x)
  .num_fr(x, if (is.finite(x) && as.double(sprintf("%.15g", x)) != x) "%.17g" else "%.15g")

fmt_nb <- function(v, d = 4) ifelse(is.finite(v), .num_fr(v, paste0("%.", d, "f")), "\u2013")
# p-value (#323, #479) : quatre decimales a partir de 1e-4, trois chiffres
# significatifs en deca (2,48e-05), pour qu'une p-value non nulle ne
# s'affiche jamais "0,0000". Frontiere sans saut : p dans [9,995e-5 ; 1e-4)
# s'arrondit a 1,00e-4 et s'ecrit "0,0001", comme "%.4f" a 1e-4. p = 0
# exactement s'affiche "0,0000", au format de la colonne.
# Independant de la bibliotheque C (#479) : "%.3g" laisse celle-ci choisir la
# notation, et la glibc arrondit avant ce choix (9,995e-5 -> "0.0001") quand
# Windows le fait avant l'arrondi ("1e-04"). Ici seuls "%.4f" et "%.2e", dont
# le format est impose (notation forcee), sont employes ; pour 0 < |p| < 1e-4,
# l'exposant lu dans "%.2e" est celui de la valeur arrondie a trois chiffres :
# >= -4 (p arrondie a 1,00e-4) -> "%.4f", sinon mantisse et exposant de "%.2e",
# zeros finaux de la mantisse supprimes et exposant a deux chiffres au moins
# (regles de "%g" : "1e-05", "1,5e-05", "2,48e-05"), reconstruits ici pour ne
# pas dependre de l'ecriture de l'exposant. Hors du domaine d'une probabilite,
# un negatif d'au moins 1e-4 en valeur absolue garde "%.3g". Mise en forme
# seule, aucun arrondi propre ; meme formateur pour l'onglet Tests et le
# rapport fige.
fmt_p  <- function(v) {
  x <- as.double(v)
  fin <- is.finite(x)
  fixe <- fin & (x >= 1e-4 | x == 0)
  petit <- fin & !fixe & abs(x) < 1e-4
  out <- rep("\u2013", length(x))
  out[fixe] <- .num_fr(x[fixe], "%.4f")
  out[fin & !fixe & !petit] <- .num_fr(x[fin & !fixe & !petit], "%.3g")
  if (any(petit)) {
    xp <- x[petit]
    s <- sprintf("%.2e", xp)
    ex <- as.integer(sub("^.*e", "", s))
    mant <- sub("\\.?0+$", "", sub("e.*$", "", s))
    out[petit] <- ifelse(ex >= -4L, .num_fr(xp, "%.4f"),
                         sub(".", ",", paste0(mant, "e", ifelse(ex < 0L, "-", "+"),
                                              sprintf("%02d", abs(ex))), fixed = TRUE))
  }
  ifelse(is.finite(v), out, "\u2013")
}
# Statistiques de test qui sont elles-memes des probabilites (#353, decision
# Q-D1-Fm-10) : leur valeur s'affiche par fmt_p() et non fmt_nb() (M = min p_ij
# = 5,2e-09 s'ecrivait "0,0000"). Liste de noms (champ nom_statistique de
# engine_table_tests(), stat_nom du moteur), seul recensement a la main ; un
# test la confronte au moteur sur reserve2. Mise en forme seule, aucun champ
# nouveau dans add().
# Lignes de lecture conjointe (#297) : plus petite p Monte-Carlo des tests
# de la famille ou de la batterie (stat_nom d'engine_p_famille()).
STAT_NOMS_PROBABILITE <- c("M = min p_ij", "plus petite p Monte-Carlo de la famille",
                           "plus petite p Monte-Carlo de la batterie")
# Valeur d'une statistique de test : fmt_p() si son nom designe une
# probabilite, fmt_nb() sinon. nom : vecteur de meme longueur que v, ou de
# longueur 1 (recycle).
fmt_stat <- function(v, nom) ifelse(rep_len(nom %in% STAT_NOMS_PROBABILITE, length(v)),
                                    fmt_p(v), fmt_grandeur(v, nom))
# Grandeurs a valeurs entieres (#500) : comptes et rangs, ecrits sans decimales
# en vue Synthese ("S = 90", "nombre de tests de la famille = 4", et non
# "90,0000", "4,0000"). Noms (champs nom_statistique et nom_estimation de
# engine_table_tests(), stat_nom et estim_nom du moteur), seul recensement a la
# main ; un test le confronte au moteur sur les quatre methodes. Ne figurent
# pas ici les grandeurs continues qui peuvent valoir un entier au bord
# ("delta" = 1, "LR(1)" = 0) : leurs quatre decimales disent la precision.
# Mise en forme seule : une valeur non entiere sous l'un de ces noms garde
# l'ecriture a quatre decimales ; "entiere" s'entend a 1e-9 pres en relatif,
# le moteur rendant S = 69,999999999999986 (rang de Spearman, premium_interieur)
# au bruit de calcul flottant pres.
NOMS_ENTIERS <- c("S", "K", "S de Kendall", "Z observe", "nb de suites", "nb de suites R",
                  "colonnes testees", "diagonales sous le repere de 10 %",
                  "nb de cellules declarees (repere de Rosner)", "nb de valeurs aberrantes",
                  "rang de l'obs. extreme", "rang du ratio extreme",
                  "nombre de tests", "nombre de tests de la famille")
# v : vecteur ; nom : vecteur de meme longueur que v, ou de longueur 1 (recycle) ;
# d : decimales des valeurs non entieres ou hors liste (4 en Synthese et en
# Detail, 6 au tableau de robustesse).
fmt_grandeur <- function(v, nom, d = 4)
  ifelse(rep_len(nom %in% NOMS_ENTIERS, length(v)) & is.finite(v) &
           abs(v - round(v)) <= 1e-9 * pmax(1, abs(v)),
         .num_fr(round(v), "%.0f"), fmt_nb(v, d))
# Cellule qui ne se coupe pas en fin de ligne (#500) : "ne pas rejeter" tenait
# sur deux lignes dans la colonne Sens des vues Synthese.
.sans_coupure <- function(x) paste0("<span style='white-space:nowrap'>", x, "</span>")
fmt_pc <- function(v, d = 1) ifelse(is.finite(v),
                                    paste0(.num_fr(100 * v, paste0("%.", d, "f")), " %"), "\u2013")

# --- Regroupement des tests par grande hypothese -----------------------------
# engine.R prefixe chaque famille par une lettre. On la traduit ici en libelle
# lisible : c'est une pure convention d'affichage, sans effet sur les calculs.
GROUPES <- list(
  "B." = list(cle = "H1", titre = "H1 \u2014 Lin\u00e9arit\u00e9 et proportionnalit\u00e9",
              sous = paste("E[Y_t] = beta \u00b7 x_t, sans constante, beta stable dans le temps",
                           "(lecture de l'outil)"),
              ref  = "annexe XVII, B(2)(g)(i) ; C(2)(e)(i)"),
  "C." = list(cle = "H2", titre = "H2 \u2014 Structure de variance quadratique",
              sous = paste("Var(Y_t) = sigma\u00b2 [(1-delta) \u00b7 xbar \u00b7 x_t + delta \u00b7 x_t\u00b2]",
                           "(lecture de l'outil)"),
              ref  = "annexe XVII, B(2)(g)(ii) ; C(2)(e)(ii)"),
  "D." = list(cle = "H3", titre = "H3 \u2014 Lognormalit\u00e9 de la variable mod\u00e9lis\u00e9e",
              sous = "test\u00e9e comme la normalit\u00e9 des r\u00e9sidus standardis\u00e9s z_t",
              ref  = "annexe XVII, B(2)(g)(iii) ; C(2)(e)(iii)"),
  "E." = list(cle = "H4", titre = "H4 \u2014 Ind\u00e9pendance et validit\u00e9 du maximum de vraisemblance",
              sous = paste("ind\u00e9pendance conditionnelle aux volumes (en section C, factorisation",
                           "s\u00e9quentielle), sans autocorr\u00e9lation r\u00e9siduelle (lecture de",
                           "l'outil, non du texte)"),
              ref  = "annexe XVII, B(2)(g)(iv) ; C(2)(e)(iv)"),
  "F." = list(cle = "STAB", titre = "Stabilit\u00e9, ruptures et points aberrants",
              sous = "hors hypoth\u00e8ses r\u00e9glementaires, mais conditionne leur lecture",
              ref  = "hors hypoth\u00e8ses de l'annexe XVII"),
  # Les controles numeriques (condition du premier ordre, multi-demarrages)
  # ne sont plus dans la table des tests mais dans res$controles (#22).
  "G." = list(cle = "ROB", titre = "Robustesse de l'estimation",
              sous = "diagnostics de sensibilit\u00e9 (jackknife, IC bootstrap)",
              ref  = "diagnostics compl\u00e9mentaires"),
  # --- Familles propres a la methode Merz-Wuthrich (annexe XVII, section D).
  # Meme principe de presentation que H1 a H4 : une famille par hypothese du
  # modele, afin que la lecture des deux methodes soit strictement parallele.
  "M1" = list(cle = "M1", titre = "M1 \u2014 Proportionnalit\u00e9 des cumul\u00e9s",
              sous = paste("E[C(i,j+1) | C(i,j)] = f_j \u00b7 C(i,j), f_j commun aux",
                           "ann\u00e9es (interpr\u00e9tation de l'outil, D(4)(c))"),
              ref  = "annexe XVII, D(2)(h)(iii)"),
  "M2" = list(cle = "M2", titre = "M2 \u2014 Variance proportionnelle au cumul",
              sous = paste("Var[C(i,j+1) | C(i,j)] = sigma_j\u00b2 \u00b7 C(i,j), sigma_j commun",
                           "aux ann\u00e9es (interpr\u00e9tation de l'outil, D(5)(d)(ii))"),
              ref  = "annexe XVII, D(2)(h)(iv)"),
  "M3" = list(cle = "M3", titre = "M3 \u2014 Ind\u00e9pendance",
              sous = paste("ann\u00e9es de survenance ind\u00e9pendantes ; facteurs de",
                           "d\u00e9veloppement successifs non corr\u00e9l\u00e9s",
                           "(interpr\u00e9tation de l'outil pour (ii), Mack 1994)"),
              ref  = "annexe XVII, D(2)(h)(i) et (ii)"),
  "M4" = list(cle = "M4", titre = "M4 \u2014 Points aberrants et stabilit\u00e9",
              sous = "cellules atypiques du triangle",
              ref  = "hors hypoth\u00e8ses de l'annexe XVII"),
  "M5" = list(cle = "M5", titre = "M5 \u2014 Normalit\u00e9 des r\u00e9sidus",
              sous = "diagnostic seulement : le mod\u00e8le ne sp\u00e9cifie que les deux premiers moments",
              ref  = "hors annexe XVII, D(2)(h)"),
  "M6" = list(cle = "M6", titre = "M6 \u2014 Robustesse de l'estimation",
              sous = "diagnostics num\u00e9riques et de concentration",
              ref  = "diagnostics compl\u00e9mentaires"),
  # Ligne globale de lecture conjointe des deux methodes (#297, Q-D1-Fk-3 (B)) :
  # prefixe PREFIXE_LECTURE_CONJOINTE du moteur, place en dernier. Les lignes
  # de famille gardent le prefixe de leur famille (B. a F., M1 a M4).
  "LC" = list(cle = "LC", titre = "Lecture conjointe de la batterie",
              sous = paste("plus petite p Monte-Carlo des tests de toutes les familles,",
                           "situ\u00e9e dans sa loi sous le mod\u00e8le ajust\u00e9 (diagnostic sans verdict)"),
              ref  = "diagnostics compl\u00e9mentaires")
)

# Citation reglementaire d'un groupe (issue #92). Le moteur ecrit la citation
# du point de l'annexe XVII dans le champ famille, selon la methode appliquee
# (par exemple "(annexe XVII B(2)(g)(i))" pour premium, "(annexe XVII
# C(2)(e)(i))" pour reserve1) : l'affichage la lit la, pour n'avoir qu'une
# source. Extraction de chaine seulement : renvoie "annexe XVII, B(2)(g)(i)",
# ou NA si la famille ne se termine pas par une parenthese "(annexe XVII ...)".
citation_de <- function(famille) {
  m <- regmatches(famille, regexec("\\(annexe XVII ([^ ].*)\\)\\s*$", famille))[[1]]
  if (length(m) == 2L) paste0("annexe XVII, ", m[2]) else NA_character_
}

# Groupe d'affichage d'une famille. ref : citation lue dans la famille si elle
# y figure (citation_de()), sinon GROUPES$ref (repli : F., G., M4 a M6 et LC ;
# F. et M4 : "hors hypotheses de l'annexe XVII", #509).
groupe_de <- function(famille) {
  g <- GROUPES[[substr(famille, 1, 2)]]
  if (is.null(g)) g <- list(cle = "AUTRE", titre = famille, sous = "", ref = "")
  cit <- citation_de(famille)
  if (!is.na(cit)) g$ref <- cit
  g
}
cles_groupes <- function() unname(vapply(GROUPES, function(g) g$cle, character(1)))

# --- Selection des tests restitues (personnalisation de l'affichage) ---------
# La selection est un data.frame aligne ligne a ligne sur engine_table_tests() :
#   cle   = cle stable de la ligne, cle_ligne_test() (famille, test, base ;
#           controle d'alignement et report d'un calcul a l'autre, #380),
#   garde = TRUE si l'utilisateur conserve le test dans la restitution.
# La base de residus est une propriete de la ligne, lue dans la table des tests
# (tb$base), non un choix : un test calcule aussi sur les ratios bruts y a une
# ligne a part, avec sa propre case (ADR 0009, point 5, annote le 30/12/2026).
# Elle ne modifie aucun calcul : le moteur a produit toutes les lignes, la
# selection ne fait que choisir celles qui sont affichees.

# Cle stable d'une ligne de la table des tests : famille, libelle du test et
# base, concatenes (issue #380). Elle identifie la ligne d'un calcul a l'autre,
# la ou son indice change avec le nombre et l'ordre des lignes ; unique dans
# les 40 configurations mesurees (premium, reserve no 1 et reserve no 2,
# annexes II et XIV, segments 1 a 4, avec et sans marge delta). Aucun calcul :
# simple concatenation de champs de engine_table_tests().
cle_ligne_test <- function(tb) paste(tb$famille, tb$test, tb$base, sep = " | ")

# Identifiant d'une entree du panneau de personnalisation (case a cocher) :
# prefixe, numero du calcul et cle de ligne codee en hexadecimal (point de
# code de chaque caractere, utf8ToInt(), sur six chiffres : largeur fixe,
# faute de quoi des codes accoles de largeurs differentes se confondent :
# "\u03b45" et ";\u0435" donnaient tous deux 3b435), de sorte que l'identifiant ne
# contienne que [0-9a-z_] et reste injectif. Le numero du calcul rend
# inoffensive toute valeur perimee que le navigateur garde pour un identifiant
# du rendu precedent (#380).
id_entree_test <- function(prefixe, cle, version)
  vapply(cle, function(k) paste0(prefixe, "_", version, "_",
                                 paste(sprintf("%06x", utf8ToInt(k)), collapse = "")),
         character(1), USE.NAMES = FALSE)

# Selection par defaut : variantes principales uniquement, hors lignes sur
# ratios bruts (base "r"). C'est le parametrage retenu tant que l'utilisateur
# n'a rien modifie.
selection_defaut <- function(tb) {
  data.frame(
    cle = cle_ligne_test(tb),
    garde = tb$variante == "principale" & tb$base %in% c("commun", "z"),
    stringsAsFactors = FALSE)
}

# Selection d'un calcul reportee sur la table du calcul suivant (#380, decision
# du mainteneur du 27/10/2026) : une ligne qui existe encore (meme cle) garde
# sa case, une ligne nouvelle prend son defaut. NULL (aucune
# personnalisation) reste NULL.
selection_reportee <- function(s, tb) {
  if (is.null(s)) return(NULL)
  nouv <- selection_defaut(tb)
  i <- match(nouv$cle, s$cle); ok <- !is.na(i)
  nouv$garde[ok] <- s$garde[i[ok]]
  nouv
}

# Regle unique definissant un "test retenu" : une ligne dont la case est
# cochee. Une table vide, ou une selection dont les cles ne sont pas, dans
# l'ordre, celles de tb (selection d'un autre resultat), est refusee. Renvoie le
# vecteur logique des lignes de tb retenues ; sa negation designe les tests
# exclus. Utilisee par l'onglet Tests et par le rapport fige.
filtrer_selection <- function(tb, s) {
  if (!nrow(tb) || !identical(as.character(s$cle), cle_ligne_test(tb)))
    stop("filtrer_selection() : la selection ne correspond pas aux tests de ce resultat.")
  s$garde
}

# print-color-adjust (#769) : le navigateur n'imprime pas les fonds par
# defaut ; le texte blanc du badge sortait gris pale, OK, ALERTE et ECHEC de la
# meme teinte. La propriete force l'impression du fond dans le rapport fige
# (forme -webkit- pour Chromium et Safari). Sans effet dans l'application, que
# la feuille d'impression de Bootstrap 3 imprime en noir sur blanc.
badge_verdict <- function(v) {
  coul <- switch(v, "OK" = "#1E8449", "ALERTE" = "#B9770E", "ECHEC" = "#922B21", "#5D6D7E")
  sprintf(paste0("<span style='background:%s;color:#fff;padding:2px 9px;",
                 "border-radius:10px;font-size:11px;font-weight:600;",
                 "-webkit-print-color-adjust:exact;print-color-adjust:exact'>%s</span>"), coul, v)
}

badge_nature <- function(n) {
  if (is.na(n)) return("\u2013")
  # Natures du modele auxiliaire pondere (#215, decision P3 du mainteneur du
  # 07/10/2026 : TOST, poids estimes, loi de Student approchee) : p retenue
  # hors hierarchie ; badge distinct de "exacte", par sa couleur comme par
  # son libelle. Les natures "sous le modele auxiliaire MCO" (TOST avant
  # #215 ; pente et Fisher avant #169) ne sont plus posees par le moteur :
  # leur badge est garde pour un objet anterieur relu. La nature "exacte par
  # permutation" du test de Pitman (#169) recoit le badge "exacte".
  if (grepl("^sous le modele auxiliaire pondere", n))
    return("<span style='color:#7D3C98;font-weight:600'>mod\u00e8le pond\u00e9r\u00e9</span>")
  if (grepl("^sous le modele auxiliaire MCO", n))
    return("<span style='color:#7D3C98;font-weight:600'>mod\u00e8le MCO</span>")
  if (grepl("^exacte", n))      return("<span style='color:#1E8449;font-weight:600'>exacte</span>")
  if (grepl("^Monte-Carlo", n)) return("<span style='color:#00468C;font-weight:600'>Monte-Carlo</span>")
  # Approximation de la loi a n fini sous i.i.d. normal (#120, constante
  # NATURE_APPROX_N_FINI du moteur) : ni loi limite ni loi exacte ; badge
  # distinct de "asymptotique" par son libelle comme par sa couleur
  # (#6E2C00, retenue par app-review).
  if (startsWith(n, NATURE_APPROX_N_FINI))
    return("<span style='color:#6E2C00;font-weight:600'>approx. n fini</span>")
  "<span style='color:#B9770E;font-weight:600'>asymptotique</span>"
}

# --- Type et motif d'une ligne (#124) ----------------------------------------
# Libelle court du type de la ligne, lu dans tb$type (engine_table_tests()).
# Un test inoperant (regle R1, #44) est repere par la colonne logique
# inoperant de engine_table_tests(), posee par la seule fonction add() de
# engine_registre_tests() (#129, point 3) : la distinction est une lecture de
# ce champ, sans calcul ni lecture du commentaire. Colonne absente ou NA
# (objet anterieur au champ) : la ligne garde son type. Table sans colonne
# type (objet anterieur) : NA partout, rien n'est affiche. Un type hors des
# trois admis par add() (objet anterieur a #357, "procedure de decision")
# est affiche tel quel.
type_ligne <- function(tb) {
  n <- nrow(tb)
  if (is.null(tb$type)) return(rep(NA_character_, n))
  inop <- if (is.null(tb$inoperant)) rep(FALSE, n) else tb$inoperant %in% TRUE
  lib <- c("test" = "test", "diagnostic" = "diagnostic",
           "non applicable" = "non applicable")
  out <- unname(lib[tb$type])
  out[is.na(out) & !is.na(tb$type)] <- tb$type[is.na(out) & !is.na(tb$type)]
  out[inop] <- "test inop\u00e9rant"
  out
}

# Libelle du type sous le badge de verdict (vue Synthese) : seulement pour
# les lignes qui ne sont pas des tests ordinaires, qui expliquent un INFO.
# Texte echappe.
.sous_badge_type <- function(tb) {
  ty <- type_ligne(tb)
  ifelse(is.na(ty) | ty == "test", "",
         paste0("<br><span style='color:#5D6D7E;font-size:10.5px;font-style:italic'>",
                .txt(ty), "</span>"))
}

# Repere de renvoi (#215, ADR 0003 annotation du 07/10/2026) : lu dans la
# colonne renvoi de engine_table_tests(), calculee par usp_renvois() du
# moteur ; aucun calcul ici. Colonne absente (objet anterieur) ou NA : rien.
# Texte fixe sous le nom du test, dans la colonne Test des vues Synthese et
# Detail ; gris neutre #5D6D7E (celui de .sous_badge_type()), 11 px, pour ne
# pas se confondre avec le violet du badge "modele pondere".
.repere_renvoi <- function(tb) {
  if (is.null(tb$renvoi)) return(rep("", nrow(tb)))
  ifelse(is.na(tb$renvoi), "",
         paste0("<br><span style='color:#5D6D7E;font-size:11px;font-style:italic'>",
                .txt("voir aussi Spearman ratio / volume (p exacte si delta = 1)"),
                "</span>"))
}

# p de famille des lignes de lecture conjointe (#297, annotation du 25/10/2026
# de docs/specifications/fk-lecture-conjointe.md, point 7) : seconde ligne de la cellule Statistique de la
# vue Synthese, pour les seules lignes fonction == "engine_p_famille" dont
# p_monte_carlo est finie (rien sous le texte T-3b, p non calculee). La
# ligne reste un diagnostic : "p retenue" et "Nature" restent a un tiret.
# Lecture de la colonne p_monte_carlo d'engine_table_tests(), aucun calcul ;
# colonne fonction absente (objet anterieur) : rien.
.sous_stat_famille <- function(tb) {
  if (is.null(tb$fonction) || is.null(tb$p_monte_carlo)) return(rep("", nrow(tb)))
  k <- tb$fonction %in% "engine_p_famille" & is.finite(tb$p_monte_carlo)
  # ligne globale (prefixe PREFIXE_LECTURE_CONJOINTE, lu comme groupe_de()) : "p globale"
  quoi <- ifelse(substr(tb$famille, 1, 2) == PREFIXE_LECTURE_CONJOINTE, "p globale", "p de famille")
  ifelse(k,
         paste0("<br><span style='color:#5D6D7E;font-size:11px'>",
                quoi, " (Monte-Carlo) = ", fmt_p(tb$p_monte_carlo),
                " \u2014 diagnostic, aucune p retenue</span>"),
         "")
}

# Cellule "Statistique" des vues Synthese et Detail (#584) : nom et valeur de
# la statistique de test, champs nom_statistique et statistique
# d'engine_table_tests() ; tiret si la statistique n'est pas finie (ligne
# d'estimation, ou sans statistique). Lecture seule, aucun calcul.
.cel_statistique <- function(tb)
  ifelse(is.finite(tb$statistique),
         paste0("<code>", .txt(tb$nom_statistique), "</code> = ",
                fmt_stat(tb$statistique, tb$nom_statistique)), "\u2013")

# --- Tableaux (mise en forme seule) -----------------------------------------
# Les colonnes textuelles venant du moteur (test, noms de statistique et
# d'estimation, H0, H1, loi, sens, reference) sont echappees ICI, source unique
# pour l'onglet Tests et le rapport fige : elles contiennent des caracteres
# HTML (ex. H1 = "|a| < Delta"). Les badges et balises construits ci-dessous
# ne le sont pas. L'appelant passe donc la table brute du moteur.
table_synthese_groupe <- function(tb) {
  # unname() et row.names = NULL sont indispensables : vapply() conserve les
  # noms de son vecteur d'entree, et data.frame() les promeut en noms de
  # lignes. Des verdicts dupliques ou une nature de p-value manquante (cas des
  # diagnostics) produisaient alors une erreur de construction du tableau.
  data.frame(
    Verdict = paste0(unname(vapply(tb$verdict, badge_verdict, character(1))),
                     .sous_badge_type(tb)),
    Test    = paste0("<span style='font-weight:600;color:#1B2631'>", .txt(tb$test), "</span>",
                     .repere_renvoi(tb)),
    `Statistique` = paste0(.cel_statistique(tb), .sous_stat_famille(tb)),
    Estimation = ifelse(is.finite(tb$estimation),
        paste0(.txt(tb$nom_estimation), " = ", fmt_grandeur(tb$estimation, tb$nom_estimation)),
        "\u2013"),
    `p retenue` = fmt_p(tb$p_retenue),
    Nature = unname(vapply(tb$nature_p, badge_nature, character(1))),
    # Sens du test (#498) : champ sens_du_test d'engine_table_tests() (pose par
    # add()), que la regle des verdicts de html_regle_verdicts() invoque ("le
    # sens du test indique sur sa ligne") ; NA (ligne INFO) : tiret. Meme
    # colonne que la vue Detail. Sans coupure de ligne (#500) : "ne pas
    # rejeter" se repliait sur deux lignes.
    Sens = .sans_coupure(.txt(tb$sens_du_test)),
    check.names = FALSE, stringsAsFactors = FALSE, row.names = NULL)
}

# Regle des verdicts de l'onglet Tests et du rapport fige (#498, exigences
# 5.3 : seuil de decision de chaque test). Les quatre phrases sont celles
# d'engine_regle_verdicts() (moteur, texte seul), au seuil alpha du RESULTAT
# AFFICHE (res$metadata$alpha), jamais au champ alpha du panneau : le panneau
# peut avoir change depuis le dernier calcul. Aucun calcul ni aucune regle
# ici, mise en forme seule (phrases echappees : elles contiennent "<" et ">").
# NULL, donc rien d'affiche ni d'erreur : resultat absent ou refuse
# (ok = FALSE), alpha absent de metadata (objet anterieur ou relu, #263), ou
# alpha present hors du domaine du moteur (engine_regle_verdicts() leve alors
# une erreur, attrapee ici : message() au journal, rien d'affiche, #498 m4).
html_regle_verdicts <- function(res) {
  if (!inherits(res, "usp_engine") || !isTRUE(res$ok)) return(NULL)
  a <- res$metadata$alpha
  if (!(is.numeric(a) && length(a) == 1L && is.finite(a))) return(NULL)
  ph <- tryCatch(.echap_html(engine_regle_verdicts(a)), error = function(e) {
    message("html_regle_verdicts() : r\u00e8gle des verdicts non affich\u00e9e (",
            conditionMessage(e), ")")
    NULL
  })
  if (is.null(ph)) return(NULL)
  paste0("<div class='bloc regle-verdicts'>",
         "<div style='font-weight:600'>", ph[1], "</div>",
         "<ul style='margin:4px 0 0 0;padding-left:20px'>",
         paste0("<li>", ph[-1], "</li>", collapse = ""), "</ul></div>")
}

# Repere de profondeur en tete de l'onglet Tests et de la section 5 du rapport
# fige (#499), sous la regle des verdicts : texte du champ
# res$validation$repere_profondeur pose par le moteur
# (engine_valider_donnees(), mw_valider_triangle()), tel quel, en bandeau
# d'avertissement non replie (dans l'application, la liste des avertissements
# est repliee, Q-46-4 (a)). Dans le rapport, la section 3 restitue aussi le
# repere, en clair, parmi les avertissements : le texte y figure donc deux
# fois (liste de la section 3, bandeau de la section 5). Lecture du champ
# seule : ni seuil sur T ni reconnaissance du texte (#129). NULL, donc rien
# d'affiche : resultat absent ou refuse (ok = FALSE), champ absent (objet
# anterieur ou relu, #263) ou vide (character(0)).
html_repere_profondeur <- function(res) {
  if (!inherits(res, "usp_engine") || !isTRUE(res$ok)) return(NULL)
  rp <- res$validation$repere_profondeur
  if (!is.character(rp) || !length(rp)) return(NULL)
  paste0("<div class='avert repere-profondeur'>",
         paste(.echap_html(rp), collapse = "<br>"), "</div>")
}

# Resultat perime (issue #725, qui etend a toute entree le signal d'alpha de
# #498). Libelles des entrees comparees : le nom est celui de l'argument de
# run_engine() ; l'application n'en construit aucune autre (entrees_panneau()
# d'app.R). Un nom absent d'ici serait signale sous son nom d'argument, jamais
# tu.
LIBELLES_ENTREES <- c(
  methode = "methode", annexe = "annexe", segment = "segment", xt = "x_t", yt = "y_t",
  triangle = "triangle", date_reference = "date de reference",
  reassurance_np = "reassurance non proportionnelle",
  cdd_qualifiante = "couverture qualifiante", activite_perequation = "perequation",
  nature_donnees = "nature des donnees", sigma_standard = "sigma standard manuel",
  T = "profondeur T", B = "B", alpha = "\u03b1", seed = "graine",
  theta_equiv = "marge theta", delta_equiv = "marge Delta")
ENTREES_NON_COMPARABLES <- "entrees non comparables"

# Libelles des entrees du panneau (saisie) qui different de celles du calcul
# affiche (calcul), listes nommees d'arguments de run_engine() ; character(0)
# si aucune. Comparaison telle quelle, par identical(), apres la seule
# conversion entier -> double (le champ du navigateur rend 99 en entier) :
# aucune tolerance, aucun calcul. Jamais de succes par comparaison vide : liste
# absente, vide ou non nommee (noms manquants ou repetes) :
# ENTREES_NON_COMPARABLES ; nom present d'un seul cote, ou valeur de longueur
# nulle : signale. NULL des deux cotes est une valeur transmise ("non
# declaree", "non saisi") : egalite. Methode differente : "methode" seule, les
# autres entrees n'etant pas celles de la meme methode.
entrees_differentes <- function(calcul, saisie) {
  nommee <- function(l) is.list(l) && length(l) > 0L && !is.null(names(l)) &&
    all(!is.na(names(l)) & nzchar(names(l))) && !anyDuplicated(names(l))
  if (!nommee(calcul) || !nommee(saisie)) return(ENTREES_NON_COMPARABLES)
  normaliser <- function(v) { if (is.integer(v)) storage.mode(v) <- "double"; v }
  egale <- function(n) n %in% names(calcul) && n %in% names(saisie) &&
    (is.null(calcul[[n]]) || length(calcul[[n]]) > 0L) &&
    identical(normaliser(calcul[[n]]), normaliser(saisie[[n]]))
  noms <- union(names(calcul), names(saisie))
  diff <- noms[!vapply(noms, egale, logical(1))]
  if ("methode" %in% diff) diff <- "methode"
  lib <- unname(LIBELLES_ENTREES[diff])
  lib[is.na(lib)] <- diff[is.na(lib)]
  lib
}

# Texte unique du signal (bloc Etat et tete des onglets) ; NULL si aucune
# entree ne differe. Le resultat affiche n'est pas retire.
texte_resultat_perime <- function(libelles) {
  if (!length(libelles)) return(NULL)
  sprintf(paste("Resultat perime : calcule avec d'autres entrees que celles",
                "actuellement saisies (%s). Relancer les calculs."),
          paste(libelles, collapse = ", "))
}

# Nom des fichiers exportes d'un resultat (issue #725), seul assembleur :
# usp_<objet>_<methode>[_<annexe>-<segment>]_<horodatage>.<extension>, lus dans
# res$metadata, jamais dans le panneau. Le rapport fige garde son nom, sans
# segment (avec_segment = FALSE) ; segment ou annexe absents de metadata :
# aucune mention. Hors lettres, chiffres, "." et "-", un caractere devient "-".
nom_fichier_export <- function(res, objet, extension, avec_segment = TRUE) {
  m <- res$metadata
  sur <- function(x) gsub("[^A-Za-z0-9.-]+", "-", as.character(x))
  present <- function(x) length(x) == 1L && !is.na(x)
  segment <- if (avec_segment && present(m[["annexe"]]) && present(m[["segment"]]))
    sur(paste0(m[["annexe"]], "-", m[["segment"]]))
  paste0(paste(c("usp", objet, sur(m[["methode"]]), segment,
                 format(m[["horodatage"]], "%Y%m%d_%H%M%S")), collapse = "_"),
         ".", extension)
}

# Commentaire du moteur replie (#178, point 1 ; regle structurelle de #517) :
# les commentaires longs (600 a 842 caracteres) donnaient des cellules tres
# hautes dans la vue Detail. Texte de `seuil` caracteres ou moins : affiche
# entier. Seuil par defaut 400, aligne sur le plafond du texte propre des
# commentaires de #514 (deux phrases au plus, 400 caracteres ; decision du
# mainteneur du 09/11/2026) ; #472 l'avait fixe a 200.
# Regle de repli, STRUCTURELLE : elle ne lit que la ponctuation, jamais le sens
# du texte (l'affichage lit les champs, jamais le detail, #129). Le texte est
# decoupe en phrases par .fins_de_phrase() ; la PREMIERE et la DERNIERE phrase
# ne sont jamais masquees (la mention de la regle R1 est en fin de detail).
# Resume : les premieres phrases, jusqu'a la premiere fin de
# phrase dont le resume fait au moins `seuil` caracteres (aucune borne
# superieure : la coupe tombe toujours a une fin de phrase, jamais au milieu
# d'une phrase ni a une longueur fixe). Suite masquee : les phrases entre ce
# resume et la derniere phrase, dans un <details> deplie au clic ; la derniere
# phrase est affichee apres lui, sur sa propre ligne (<br>). Texte entier,
# sans repli : aucune fin de phrase a `seuil` caracteres ou plus qui laisse au
# moins une phrase apres le resume et avant la derniere (moins de trois phrases,
# ou resume atteignant la derniere phrase), ou suite masquee de moins de
# `suite_min` (100) caracteres (decision du mainteneur du 07/11/2026).
# garder_derniere = FALSE (H0 et H1 de la vue Detail, #450 ; m1 d'app-review,
# decision du mainteneur du 10/11/2026) : la derniere phrase n'est pas reservee
# (la regle R1 ne concerne que le detail) ; la suite masquee va jusqu'a la fin
# du texte (resume jusqu'a la premiere fin de phrase a `seuil` caracteres ou
# plus, tout le reste dans le <details>, sans <br> final), sous la meme
# condition de suite minimale ; texte entier si aucune fin de phrase n'atteint
# `seuil` ou si la suite fait moins de `suite_min` caracteres.
# Fin de phrase (.fins_de_phrase()) : "." suivi d'un espace puis d'une
# majuscule, ou ";" suivi d'un espace, a profondeur nulle de parentheses et de
# crochets (comptee depuis le debut du texte jusqu'au signe : un ";" de
# "[0 ; 1]" ou de "min(a = 1 ; b = 2)" n'est pas une fin de phrase ; une
# parenthese jamais refermee ferme toute fin de phrase apres elle ; un fermant
# sans ouvrant ne descend pas sous 0). Un "." n'est retenu que si le mot qui le
# precede (suite de lettres, chiffres et "_" collee au point) n'est pas une
# seule lettre (initiale : "J. Econometrics", "C. B") ni une abreviation de
# `.ABREV_FIN_PHRASE` ("et al. A", "p. ex. A") ; un signe de ponctuation devant le
# point (")", "]", "%") ou un nombre ("= 8.") n'ecarte pas le point. Limites :
# un "." suivi d'une minuscule ("verdict. pi_t") ou d'un chiffre ne coupe pas ;
# une abreviation absente de la liste suivie d'une majuscule coupe a tort (la
# coupe reste alors a un espace, sans texte perdu) ; un ";" de liste est une
# fin de phrase ; un texte sans fin de phrase, ou dont les fins sont toutes
# avant `seuil`, reste entier.
# Aucun texte n'est retire : debut, suite et derniere phrase, rejoints par
# l'espace qui suit chaque fin de phrase (remplace par la frontiere du
# <summary>, du corps du <details> et du <br>), rendent le commentaire entier.
# Mise en forme seule, chaque partie echappee ; NA : tiret, comme .txt(). Aussi
# appliquee a H0 et H1 de la vue Detail (#450).
# Deux suffixes du moteur, poses apres tout le reste du detail, sortent du
# repli et sont affiches apres lui, chacun sur sa propre ligne (<br> devant
# lui, sauf s'il est seul dans la cellule) ; la regle ci-dessus s'applique au
# reste, dont la derniere phrase (mention de la regle R1) reste donc visible
# avant eux. Reconnaissance par endsWith sur la constante du moteur, jamais par
# lecture du sens, dans l'ordre inverse de pose : (1) la phrase de sensibilite
# du verdict (#244, PHRASE_VERDICT_SENSIBLE_MC), toujours le dernier element ;
# (2) le renvoi croise de #215 (USP_TXT_RENVOI_CST ou USP_TXT_RENVOI_SV, pose
# par .usp_poser_renvois() avant la phrase de #244), en texte simple. Chaque
# jonction (" " apres un point, " ; " sinon, .engine_joindre()) est retiree avec
# le suffixe (.retirer_suffixe_detail()). Sans suffixe, rendu inchange.
.ABREV_FIN_PHRASE <- c("al", "cf", "p", "pp", "vol", "no", "ed", "eds", "ch",
                       "sect", "fig", "eq", "approx", "resp", "ex")
# x sans le suffixe `suf` (x finit par suf, verifie par l'appelant) et sans sa
# jonction : " ; " si elle est presente, sinon l'espace d'apres un point.
.retirer_suffixe_detail <- function(x, suf) {
  d <- substr(x, 1L, nchar(x) - nchar(suf))
  if (endsWith(d, " ; ")) substr(d, 1L, nchar(d) - 3L)
  else if (endsWith(d, " ")) substr(d, 1L, nchar(d) - 1L)
  else d
}
.commentaire_replie <- function(com, seuil = 400L, suite_min = 100L,
                                garder_derniere = TRUE) {
  # as.character() comme .txt() : colonne facteur ou numerique sans erreur.
  vapply(as.character(com), function(x) {
    if (is.na(x)) return("\u2013")
    # Suffixes du moteur, du dernier au premier pose ; pieds en HTML dans
    # l'ordre d'affichage (renvoi de #215, puis phrase de #244).
    pied244 <- renvoi <- ""
    if (endsWith(x, PHRASE_VERDICT_SENSIBLE_MC)) {
      x <- .retirer_suffixe_detail(x, PHRASE_VERDICT_SENSIBLE_MC)
      pied244 <- paste0("<span style='color:#B9770E;font-weight:600;font-size:11px'>",
                        .echap_html(PHRASE_VERDICT_SENSIBLE_MC), "</span>")
    }
    for (rv in c(USP_TXT_RENVOI_CST, USP_TXT_RENVOI_SV)) {
      if (endsWith(x, rv)) {
        x <- .retirer_suffixe_detail(x, rv)
        renvoi <- .echap_html(rv)
        break
      }
    }
    corps <- if (!nzchar(x)) ""
      else if (nchar(x) <= seuil) .echap_html(x)
      else {
        # Fins de phrase (position du signe) ; un signe en dernier caractere
        # utile n'ouvre pas de phrase vide : il n'est pas retenu.
        fin <- .fins_de_phrase(x)
        fin <- fin[fin < nchar(sub("[[:space:]]+$", "", x))]
        j <- which(fin >= seuil)[1L]          # fin de la derniere phrase du resume
        n <- length(fin)                      # la derniere phrase suit fin[n]
        if (is.na(j) || (garder_derniere && j >= n)) .echap_html(x)
        else {
          debut <- substr(x, 1L, fin[j])
          if (garder_derniere) {
            suite <- substr(x, fin[j] + 2L, fin[n])
            dern <- substr(x, fin[n] + 2L, nchar(x))
          } else {
            suite <- substr(x, fin[j] + 2L, nchar(x))
            dern <- NULL
          }
          if (nchar(suite) < suite_min) .echap_html(x)
          else paste0("<details class='com'><summary>", .echap_html(debut), "</summary>",
                      .echap_html(suite), "</details>",
                      if (garder_derniere) paste0("<br>", .echap_html(dern)))
        }
      }
    elements <- c(corps, renvoi, pied244)
    paste(elements[nzchar(elements)], collapse = "<br>")
  }, character(1), USE.NAMES = FALSE)
}

# Positions des fins de phrase de x pour .commentaire_replie() : signe "." suivi
# d'un espace et d'une majuscule, ou ";" suivi d'un espace, a profondeur nulle
# de parentheses et de crochets, "." precede d'un mot d'au moins deux caracteres
# hors `.ABREV_FIN_PHRASE` (voir .commentaire_replie()). Le signe est toujours
# suivi d'un espace (propriete lue par le repli). Affichage seul.
.fins_de_phrase <- function(x) {
  cand <- gregexpr("(\\.(?= \\p{Lu})|;(?= ))", x, perl = TRUE)[[1]]
  cand <- cand[cand > 0L]
  if (!length(cand)) return(integer(0))
  car <- strsplit(x, "", fixed = TRUE)[[1]]
  delta <- (car %in% c("(", "[")) - (car %in% c(")", "]"))
  prof <- integer(length(car)); p <- 0L        # profondeur AVANT chaque caractere
  for (i in seq_along(car)) { prof[i] <- p; p <- max(0L, p + delta[i]) }
  garde <- vapply(cand, function(i) {
    if (prof[i] != 0L) return(FALSE)
    if (car[i] == ";") return(TRUE)
    mot <- regmatches(substr(x, 1L, i - 1L), regexpr("[\\p{L}\\p{N}_]+$", substr(x, 1L, i - 1L), perl = TRUE))
    if (!length(mot)) return(TRUE)             # ponctuation devant le point : ")." "]." "%."
    !(grepl("^\\p{L}$", mot, perl = TRUE) || tolower(mot) %in% .ABREV_FIN_PHRASE)
  }, NA)
  cand[garde]
}
# Largeur minimale de la colonne "Motif / commentaire" de la vue Detail (#517) :
# colonne etroite dans un tableau de 16 colonnes, 20 depuis #584 (constat de la
# revue finale de K1, Q-56-7 (6)) ; largeur minimale posee sur l'en-tete.
# Passee a html_table(largeurs = ) par app.R.
LARGEURS_DETAIL <- c("Motif / commentaire" = 360L)
# Regles d'impression de la vue Detail, partagees par l'application (app.R,
# ajoutees en fin de sa feuille de style) et par le rapport fige (CSS_RAPPORT),
# qui rendent le meme tableau (table_detail_groupe()) dans un
# <div class='defil-detail'>. Tableau de 20 colonnes depuis #584 (Verdict,
# Statistique, p retenue et Nature, exigences 5.3) : les largeurs sont
# POSITIONNELLES (nth-child, dans l'ordre des colonnes de table_detail_groupe()) ;
# un test (test_rapport_html.R) verifie une largeur par colonne et une somme de
# 100 % en portrait comme en paysage. Aucun calcul : mise en forme seule.
# A l'impression, le cadre defilant tronquerait le tableau (hauteur bornee,
# defilement invisible sur papier) : cadre deplie, en-tete non colle, trait
# sous l'en-tete en bordure (une ombre interne n'est pas toujours imprimee).
CSS_IMPRESSION_DETAIL <- "
@media print {
      .defil-detail { overflow:visible; max-height:none; }
      .defil-detail table.data > thead > tr > th { position:static;
        box-shadow:none; border-bottom:2px solid #ddd; }
      /* Impression (#560) : tableau de 20 colonnes (16 avant #584) ramene a la
         largeur utile de la page (A4 portrait comme paysage), sans mise a l'echelle (le
         navigateur reduit la page entiere quand un tableau deborde, ce qui
         rend le texte illisible) : largeurs de colonnes fixees en pourcentage
         (table-layout:fixed, d'apres la ligne d'en-tete ; sans cela la colonne
         Motif absorbe la largeur et ecrase les colonnes de texte), police et
         marges de cellule reduites, retour a la ligne a tout caractere. La
         largeur minimale de la colonne Motif (style en ligne de html_table())
         est levee, d'ou !important (de meme pour la colonne Sens). Largeurs
         dans l'ordre des colonnes de la vue Detail, Verdict, Statistique, p
         retenue et Nature comprises (#584 ; portrait, puis paysage
         dans le bloc orientation). */
      @page { margin:10mm; }
      .defil-detail table.data { width:100%; table-layout:fixed; font-size:6pt; }
      .defil-detail table.data > thead > tr > th,
      .defil-detail table.data > tbody > tr > td { padding:1px 2px;
        white-space:normal; overflow-wrap:anywhere; min-width:0 !important; }
      .defil-detail table.data > thead > tr > th { font-size:5pt; }
      /* Badge de verdict (colonne Verdict, #584) : son remplissage de 9 px de
         chaque cote (style en ligne, ecran) deborderait de la colonne. */
      .defil-detail table.data td > span[style*='border-radius'] {
        padding:0 2px !important; }
      /* Colonne Sens : sa coupure interdite (style en ligne, ecran) deborderait. */
      .defil-detail table.data td > span[style*='white-space:nowrap'] {
        white-space:normal !important; }
      .defil-detail table.data > thead > tr > th:nth-child(1) { width:6%; }
      .defil-detail table.data > thead > tr > th:nth-child(2) { width:6%; }
      .defil-detail table.data > thead > tr > th:nth-child(3) { width:4.5%; }
      .defil-detail table.data > thead > tr > th:nth-child(4) { width:5.5%; }
      .defil-detail table.data > thead > tr > th:nth-child(5) { width:4.5%; }
      .defil-detail table.data > thead > tr > th:nth-child(6) { width:5.5%; }
      .defil-detail table.data > thead > tr > th:nth-child(7) { width:4.5%; }
      .defil-detail table.data > thead > tr > th:nth-child(8) { width:4.5%; }
      .defil-detail table.data > thead > tr > th:nth-child(9) { width:4.5%; }
      .defil-detail table.data > thead > tr > th:nth-child(10) { width:4.5%; }
      .defil-detail table.data > thead > tr > th:nth-child(11) { width:4.5%; }
      .defil-detail table.data > thead > tr > th:nth-child(12) { width:5%; }
      .defil-detail table.data > thead > tr > th:nth-child(13) { width:5.5%; }
      .defil-detail table.data > thead > tr > th:nth-child(14) { width:4.5%; }
      .defil-detail table.data > thead > tr > th:nth-child(15) { width:4.5%; }
      .defil-detail table.data > thead > tr > th:nth-child(16) { width:4%; }
      .defil-detail table.data > thead > tr > th:nth-child(17) { width:4.5%; }
      .defil-detail table.data > thead > tr > th:nth-child(18) { width:8.5%; }
      .defil-detail table.data > thead > tr > th:nth-child(19) { width:4.5%; }
      .defil-detail table.data > thead > tr > th:nth-child(20) { width:4.5%; }
      /* Paysage : police plus grande, commentaire plus large. */
      @media (orientation:landscape) {
        .defil-detail table.data { font-size:7.5pt; }
        .defil-detail table.data > thead > tr > th { font-size:7pt; }
        .defil-detail table.data > thead > tr > th:nth-child(1) { width:7%; }
        .defil-detail table.data > thead > tr > th:nth-child(2) { width:4.5%; }
        .defil-detail table.data > thead > tr > th:nth-child(3) { width:4%; }
        .defil-detail table.data > thead > tr > th:nth-child(4) { width:6%; }
        .defil-detail table.data > thead > tr > th:nth-child(5) { width:4%; }
        .defil-detail table.data > thead > tr > th:nth-child(6) { width:4.5%; }
        .defil-detail table.data > thead > tr > th:nth-child(7) { width:5.5%; }
        .defil-detail table.data > thead > tr > th:nth-child(8) { width:5.5%; }
        .defil-detail table.data > thead > tr > th:nth-child(9) { width:5.5%; }
        .defil-detail table.data > thead > tr > th:nth-child(10) { width:3.5%; }
        .defil-detail table.data > thead > tr > th:nth-child(11) { width:3.5%; }
        .defil-detail table.data > thead > tr > th:nth-child(12) { width:3.5%; }
        .defil-detail table.data > thead > tr > th:nth-child(13) { width:3.5%; }
        .defil-detail table.data > thead > tr > th:nth-child(14) { width:3.5%; }
        .defil-detail table.data > thead > tr > th:nth-child(15) { width:3.5%; }
        .defil-detail table.data > thead > tr > th:nth-child(16) { width:3.5%; }
        .defil-detail table.data > thead > tr > th:nth-child(17) { width:4%; }
        .defil-detail table.data > thead > tr > th:nth-child(18) { width:15%; }
        .defil-detail table.data > thead > tr > th:nth-child(19) { width:5%; }
        .defil-detail table.data > thead > tr > th:nth-child(20) { width:5%; }
      }
      .defil-detail table.data tr { break-inside:avoid; }
      /* Les <span> a taille en ligne (11 px, display_helpers.R) depasseraient la
         police d'impression de la cellule. */
      .defil-detail table.data td span { font-size:inherit !important; }
      /* Idem pour les <code> (colonnes Statistique et Fonction), dont la regle
         du rapport fige (12 px) depasserait la police de la cellule. */
      .defil-detail table.data td code { font-size:inherit !important; }
}
"

# Colonnes Type et "Motif / commentaire" (#124) : le commentaire du moteur est
# restitue pour TOUTES les lignes, pas seulement les INFO : sur une ligne de
# type "test", il porte aussi des elements de lecture du verdict (ECHEC
# inatteignable, ECHEC possible - regle R1 sans p exacte -, controle sans
# objet, loi de reference non exacte). Vide :
# tiret. Colonne commentaire absente (objet anterieur) : tiret.
# replier = TRUE (vue Detail de l'onglet Tests, #178) : commentaire long replie
# par .commentaire_replie() ; H0 et H1 le sont de meme, sans reserver la
# derniere phrase (garder_derniere = FALSE : #450, le H1 de l'exposant de
# variance de M2 depasse 1 000 caracteres ; m1 d'app-review) ; FALSE (defaut,
# rapport fige) : commentaire, H0 et H1 entiers, le document fige ne dependant
# pas d'un clic pour etre lu ou imprime.
# Colonne Fonction (#178, point 3) : champ fonction pose par add() (#111),
# provenance de la ligne ; colonne absente ou NA (objet anterieur) : tiret.
# Colonne "granularite MC" (#285, option (i)) : granularite effective de la
# p Monte-Carlo de la ligne, lue dans boot$granularite_stat par
# granularite_lignes() ; boot = NULL (appel sans objet bootstrap) : tiret.
table_detail_groupe <- function(tb, replier = FALSE, boot = NULL) {
  com <- if (is.null(tb$commentaire)) rep(NA_character_, nrow(tb)) else tb$commentaire
  com[!is.na(com) & !nzchar(trimws(com))] <- NA_character_
  fon <- if (is.null(tb$fonction)) rep(NA_character_, nrow(tb)) else tb$fonction
  gr <- if (is.null(boot)) rep(NA_real_, nrow(tb)) else granularite_lignes(tb, boot)
  data.frame(
    Test = paste0("<span style='font-weight:600;color:#1B2631'>", .txt(tb$test), "</span>",
                  .repere_renvoi(tb)),
    # Verdict, Statistique, p retenue et Nature (#584, exigences 5.3) : champs
    # verdict, statistique / nom_statistique, p_retenue et nature_p de
    # engine_table_tests(), jamais le texte du detail ; memes cellules que la
    # vue Synthese (badge_verdict(), .cel_statistique(), fmt_p(), badge_nature()),
    # sans le sous-badge de type ni la sous-ligne de p de famille, que les
    # colonnes Type et p Monte-Carlo portent deja ici. La vue Detail imprimee
    # seule porte ainsi, pour chaque test, son verdict et la p-value dont il
    # decoule.
    Verdict = unname(vapply(tb$verdict, badge_verdict, character(1))),
    Type = .txt(type_ligne(tb)),
    `Statistique` = .cel_statistique(tb),
    `p retenue` = fmt_p(tb$p_retenue),
    Nature = unname(vapply(tb$nature_p, badge_nature, character(1))),
    H0 = if (replier) .commentaire_replie(tb$H0, garder_derniere = FALSE) else .txt(tb$H0),
    H1 = if (replier) .commentaire_replie(tb$H1, garder_derniere = FALSE) else .txt(tb$H1),
    `Loi sous H0` = .txt(tb$loi_sous_H0),
    `p exacte` = fmt_p(tb$p_exacte),
    `p asympt.` = fmt_p(tb$p_asymptotique),
    `p Monte-Carlo` = fmt_p(tb$p_monte_carlo),
    `erreur MC` = ifelse(is.finite(tb$erreur_MC), paste0("\u00b1 ", fmt_nb(tb$erreur_MC)), "\u2013"),
    # p-value minimale atteignable (loi de reference discrete, #44) ; colonne
    # absente d'une table anterieure au champ : tiret. Trois chiffres
    # significatifs sur toute la colonne, au-dessus de 1e-4 compris : un
    # plancher se lit a sa resolution (1/1001 = 0,000999, que fmt_p()
    # arrondirait a 0,0010 ; 2/8! = 4,96e-05 rendu de meme par les deux).
    "p min (loi discr\u00e8te)" = if (is.null(tb$p_min)) rep("\u2013", nrow(tb))
                                   else ifelse(is.finite(tb$p_min), .num_fr(tb$p_min, "%.3g"), "\u2013"),
    # Plancher Monte-Carlo (#125) : plus petite p Monte-Carlo atteignable sur
    # les replications tirees, lue par la regle R1 quand la p Monte-Carlo est
    # retenue (NA hors de cette branche : tiret). Colonne absente d'une table
    # anterieure au champ : tiret. Meme format que la colonne precedente.
    `p min MC` = if (is.null(tb$p_min_mc)) rep("\u2013", nrow(tb))
                 else ifelse(is.finite(tb$p_min_mc), .num_fr(tb$p_min_mc, "%.3g"), "\u2013"),
    # Granularite effective (#285) : meme format que les deux colonnes
    # precedentes.
    "granularit\u00e9 MC" = ifelse(is.finite(gr), .num_fr(gr, "%.3g"), "\u2013"),
    Sens = .sans_coupure(.txt(tb$sens_du_test)),
    `Motif / commentaire` = if (replier) .commentaire_replie(com) else .txt(com),
    Reference = .txt(tb$reference),
    Fonction = ifelse(is.na(fon), "\u2013", paste0("<code>", .txt(fon), "</code>")),
    check.names = FALSE, stringsAsFactors = FALSE, row.names = NULL)
}

# Granularite effective de la p Monte-Carlo de chaque ligne (#285, option
# (i), decision du mainteneur du 15/10/2026) : valeur lue dans
# bootstrap$granularite_stat (k / (B_eff + 1), calculee par le moteur par
# statistique, k = 2 en bilateral), aucun calcul ici. La statistique de la
# ligne est lue dans la colonne mc_nom d'engine_table_tests(), posee par
# add() (#330) ; aucun appariement.
# Tiret (NA) :
#  - mc_nom NA (p Monte-Carlo externe p_mc_ext - bootstrap restreint du LR
#    sur delta, permutations aleatoires de Pitman -, ou ligne sans p
#    Monte-Carlo du bootstrap) ;
#  - p Monte-Carlo de la ligne non finie (motif d'indisponibilite) ;
#  - mc_nom absent de boot$granularite_stat, ou granularite non finie ;
#  - colonne mc_nom absente (objet anterieur a #330) ou objet bootstrap sans
#    granularite_stat.
granularite_lignes <- function(tb, boot) {
  n <- nrow(tb); out <- rep(NA_real_, n)
  g <- boot$granularite_stat
  if (!n || is.null(g) || is.null(tb$mc_nom) || is.null(tb$p_monte_carlo)) return(out)
  for (i in seq_len(n)) {
    m <- tb$mc_nom[i]
    if (is.na(m) || !is.finite(tb$p_monte_carlo[i]) || !m %in% names(g)) next
    v <- unname(g[[m]])
    if (is.finite(v)) out[i] <- v
  }
  out
}

# `largeurs` (#517) : vecteur nomme de largeurs minimales en pixels, par nom de
# colonne ; une colonne nommee recoit un style min-width sur son en-tete, les
# autres restent sans attribut. NULL (defaut) : en-tetes inchanges.
html_table <- function(d, classe = "table table-condensed data", largeurs = NULL) {
  th <- ifelse(names(d) %in% names(largeurs),
               paste0("<th style='min-width:", unname(largeurs[names(d)]), "px'>"), "<th>")
  paste0("<table class='", classe, "'><thead><tr>",
         paste0(th, names(d), "</th>", collapse = ""), "</tr></thead><tbody>",
         paste(apply(d, 1, function(l)
           paste0("<tr><td>", paste(l, collapse = "</td><td>"), "</td></tr>")), collapse = ""),
         "</tbody></table>")
}

# =============================================================================
#  GRAPHIQUES  --  representation de res$plots_data uniquement
# =============================================================================

# Separateurs plotly (#236) : virgule decimale, espace insecable des
# milliers (U+00A0, qui evite la coupure d'un nombre en fin de ligne), dans les
# infobulles (hovertemplate "%{y:.3f}", "%{y:,.0f}") et les graduations ;
# attribut layout.separators de plotly.js ("decimale" puis "milliers").
.SEPARATEURS_PLOTLY <- ",\u00a0"
# Barre d'outils plotly (#481). Au survol, elle occupe le haut de la figure (de
# 2 a 22 px, a droite) et recouvrait le titre, centre par defaut dans la marge
# haute (haut du titre a 10 px sur une ligne, 17 px sur plusieurs). Le titre est
# ancre en haut du conteneur et son haut est ramene a .BARRE_PLOTLY_PX par
# title.pad.t : plotly.js place le haut d'un titre d'une ligne a pad.t - 3 px et
# celui d'un titre a plusieurs lignes (<br>) a pad.t - 13 px (mesures sous
# plotly.js 2.25.2 : 330 x 250 px, 1 a 4 lignes). Chaque marge haute des figures
# titrees est augmentee de .BARRE_PLOTLY_PX - 10 par .marge_haute(), ce qui
# conserve l'ecart entre le titre d'une ligne et la zone de trace. Le decalage
# ne depend ni de la largeur ni de la hauteur de la figure.
.BARRE_PLOTLY_PX <- 24
.titre_plotly <- function(texte, taille = 14, couleur = COUL$pt)
  list(text = texte, font = list(size = taille, color = couleur),
       yref = "container", y = 1, yanchor = "top",
       pad = list(t = .BARRE_PLOTLY_PX + if (grepl("<br>", texte, fixed = TRUE)) 13 else 3))
.marge_haute <- function(t) t + .BARRE_PLOTLY_PX - 10
# Legendes plotly hors de la zone de trace, a une position independante de la
# hauteur de la figure (#582). Trois etats successifs :
# 1. ancrage au conteneur (legend.yref = "container", #392) : attribut inconnu
#    de plotly.js 2.11.1, livre par plotly 4.10.4 ; la legende y retombait en
#    bas de la zone de trace et en masquait le bas (g_boot, mw_boot, ratio,
#    rapport fige interactif) ;
# 2. decalage en fraction de la zone de trace (y negatif au papier : -0,6 et
#    -0,4), valable sous les deux versions mais ecarte : l'ecart au titre d'axe
#    en depend, donc de la hauteur de la figure ; 10 px d'ecart a 330 px de
#    haut, 4 px avec un sous-titre ;
# 3. etat actuel, deux dispositions sans attribut propre a une version de
#    plotly.js (mesures sous Chromium, plotly.js 2.11.1 et 2.25.2, resultats
#    identiques) :
# - .legende_droite() : legende verticale a droite de la zone de trace
#   (x = 1,02 au papier), son haut au niveau du haut de la zone ; plotly.js
#   agrandit la marge droite pour la loger (198 px de legende pour
#   plot_boot_sigma(), marge droite effective de 224 px a 1 000 px de large) ;
# - .legende_haut() : legende horizontale au-dessus de la zone de trace
#   (y = 1 au papier), son bas au niveau du haut de la zone ; plotly.js ne
#   reserve pas la place du titre (a marge haute de 59 px, legende de 29 px a
#   30-59 px et titre a 24-43 px : recouvrement) : la marge haute doit couvrir
#   le titre et la legende (.marge_haute() + .LEGENDE_HAUTE_PX).
# .LEGENDE_HAUTE_PX n'est pas la hauteur de la legende (29 px mesures a
# 330 px de haut) : c'est la marge haute ajoutee a .marge_haute() pour la loger.
.LEGENDE_HAUTE_PX <- 26
.legende_droite <- function()
  list(orientation = "v", xref = "paper", x = 1.02, xanchor = "left",
       yref = "paper", y = 1, yanchor = "top", font = list(size = 10))
.legende_haut <- function()
  list(orientation = "h", xref = "paper", x = 0, xanchor = "left",
       yref = "paper", y = 1, yanchor = "bottom", font = list(size = 10))
# Titres longs a 330 px (#500). Un titre ou un sous-titre plotly ne se replie
# pas : au-dela de la largeur de la figure, il sort des deux cotes (largeurs
# mesurees sous Chromium, plotly.js 2.25.2, figure de 330 px, police par defaut :
# 14 px de titre, environ 6,7 px par caractere ; <sup>, environ 4,4 px par
# caractere). .coupe_mots() replie un texte aux espaces en lignes d'au plus
# max_car caracteres, reparties de facon egale (pas de mot isole sur la
# derniere ligne), jointes par `saut` ("<br>" en plotly, "\n" en base R) ; un
# texte qui tient, ou une valeur NA, est rendu tel quel. Mise en forme seule :
# aucun mot n'est retire ni change.
.coupe_mots <- function(x, max_car = 66L, saut = "<br>") {
  un <- function(t) {
    if (is.na(t) || nchar(t) <= max_car) return(t)
    mots <- strsplit(t, " ", fixed = TRUE)[[1L]]
    n <- ceiling(nchar(t) / max_car)
    lim <- ceiling(nchar(t) / n)
    repeat {
      lignes <- character(0); cour <- ""
      for (m in mots) {
        # Un ":" ou un ";" isole (" : " du moteur) reste sur la ligne du mot
        # qui le precede.
        if (m %in% c(":", ";") && nzchar(cour)) {
          cour <- paste(cour, m)
        } else if (nzchar(cour) && nchar(cour) + 1L + nchar(m) > lim) {
          lignes <- c(lignes, cour); cour <- m
        } else cour <- if (nzchar(cour)) paste(cour, m) else m
      }
      lignes <- c(lignes, cour)
      if (length(lignes) <= n || lim >= max_car) break
      lim <- lim + 1L
    }
    paste(lignes, collapse = saut)
  }
  vapply(x, un, "", USE.NAMES = FALSE)
}
# Titre en deux lignes : ligne principale a la taille du titre, complement en
# <sup> (meme convention que le profil de delta, #481). Le complement se coupe
# lui-meme par .coupe_mots() s'il depasse max_car caracteres.
.titre_sup <- function(principal, complement, max_car = 66L)
  paste0(principal, "<br><sup>", .coupe_mots(complement, max_car), "</sup>")
# Marge haute d'un titre suivi de nb_sup lignes de <sup> (nb_sup >= 1) : 60 pour
# une ligne, 80 pour deux (valeurs de plot_qqnorm() et plot_spread() avant
# #500), 20 de plus par ligne au-dela.
.marge_sous_titre <- function(nb_sup) .marge_haute(60 + 20 * (max(nb_sup, 1L) - 1L))
# Nombre de lignes d'un ensemble de textes qui peuvent contenir "<br>".
.nb_lignes <- function(x) sum(lengths(regmatches(x, gregexpr("<br>", x, fixed = TRUE))) + 1L)
.mep <- function(p, titre, xlab, ylab) {
  plotly::layout(p, title = .titre_plotly(titre),
                 separators = .SEPARATEURS_PLOTLY,
                 xaxis = list(title = xlab, zeroline = FALSE, gridcolor = "#EEEEEE"),
                 yaxis = list(title = ylab, zeroline = FALSE, gridcolor = "#EEEEEE"),
                 paper_bgcolor = COUL$fond, plot_bgcolor = COUL$fond,
                 margin = list(t = .marge_haute(45)), showlegend = FALSE)
}
.cadre <- function() graphics::par(mar = c(4.2, 4.2, 3, 1), bg = COUL$fond,
                                   cex.main = 1, font.main = 1, col.main = COUL$pt)

plot_ajustement <- function(pd) {
  if (is.null(pd$ajustement)) return(.vide())
  d <- pd$ajustement
  if (!.plotly_dispo()) {
    .cadre(); plot(d$x, d$y, pch = 19, col = COUL$pt, xlab = "x_t", ylab = "y_t",
                   main = "Ajustement E[Y] = beta x")
    graphics::abline(0, pd$beta, col = COUL$trait, lwd = 2); return(invisible())
  }
  p <- plotly::plot_ly()
  p <- plotly::add_lines(p, x = range(d$x), y = pd$beta * range(d$x),
        line = list(color = COUL$trait, width = 2), hoverinfo = "skip")
  p <- plotly::add_markers(p, x = d$x, y = d$y, marker = list(size = 9, color = COUL$pt),
        hovertemplate = "x = %{x:.2f}<br>y = %{y:.2f}<extra></extra>")
  .mep(p, sprintf("Ajustement E[Y] = beta x   (beta = %s)", .num_fr(pd$beta, "%.4f")), "x_t", "y_t")
}

plot_ratio <- function(pd) {
  if (is.null(pd$ratio)) return(.vide())
  d <- pd$ratio
  # Legende de la ligne pointillee (#500) : son niveau est le beta estime
  # (pd$ratio$niveau, ratio y/x attendu sous E[Y] = beta x), lu tel quel.
  lib <- sprintf("beta estime = %s (ratio attendu)", .num_fr(d$niveau[1], "%.4f"))
  if (!.plotly_dispo()) {
    # Cadrage : marge haute de 15 % de l'etendue, reservee a la legende (cadrage
    # seul, comme plot_calibration()), pour qu'elle ne recouvre aucun point.
    yl <- range(c(d$ratio, d$niveau[1]), finite = TRUE)
    yl[2] <- yl[2] + 0.15 * diff(yl)
    .cadre(); plot(d$t, d$ratio, type = "b", pch = 19, col = COUL$pt, ylim = yl,
                   xlab = "annee t", ylab = "y/x", main = "Ratio observe dans le temps")
    graphics::abline(h = d$niveau[1], col = COUL$trait, lty = 2)
    graphics::legend("topright", bty = "n", cex = 0.75, legend = lib, lty = 2, col = COUL$trait)
    return(invisible())
  }
  p <- plotly::plot_ly()
  p <- plotly::add_lines(p, x = range(d$t), y = rep(d$niveau[1], 2), name = lib,
        line = list(color = COUL$trait, dash = "dash"), hoverinfo = "skip")
  p <- plotly::add_trace(p, x = d$t, y = d$ratio, type = "scatter", mode = "lines+markers",
        showlegend = FALSE,
        line = list(color = COUL$pt), marker = list(size = 9, color = COUL$pt),
        hovertemplate = "t = %{x}<br>y/x = %{y:.4f}<extra></extra>")
  p <- .mep(p, "Ratio observe dans le temps", "annee t", "y_t / x_t")
  # Legende d'une entree, sur une ligne (29 px de haut, 204 px de large) :
  # au-dessus de la zone de trace, .legende_haut() (#582). Mesure sous Chromium,
  # plotly.js 2.11.1 et 2.25.2, resultats identiques, 330 px de haut, de 320 a
  # 600 px de large : legende de 56 a 85 px, titre de 24 a 43 px, zone de trace
  # de 85 a 270 px (185 px de haut ; 181 px avec l'ancrage au conteneur de
  # 2.25.2), largeur inchangee ; a 250 et 700 px de haut, position de la
  # legende inchangee. Marge basse de 60 px : plus de legende sous le titre
  # d'axe.
  plotly::layout(p, showlegend = TRUE, legend = .legende_haut(),
                 margin = list(t = .marge_haute(45) + .LEGENDE_HAUTE_PX, b = 60))
}

# Enveloppe du QQ-plot (issue #47) : bande simultanee (exterieure, plus
# claire) puis bande ponctuelle, lues dans pd$qqnorm (env_sim_bas,
# env_sim_haut, env_bas, env_haut) ; libelles et motif d'indisponibilite
# des bandes tires de pd$qq_enveloppe
# (engine_enveloppe_qq()). Aucun calcul : une bande dont les bornes sont NA
# n'est pas tracee, et le sous-titre le dit. Sans pd$qq_enveloppe (objet
# anterieur a l'issue #47, dont les colonnes env_bas / env_haut portaient une
# autre enveloppe), aucune bande n'est tracee ni legendee.
# Niveaux des bandes lus dans pd$qq_enveloppe (niveau_ponctuel,
# niveau_simultane), jamais ecrits ici (#162) : " 90 %" pour 0,90, chaine
# vide si le niveau n'est pas un nombre fini (le libelle omet alors le niveau).
.qq_niveau_txt <- function(niveau) {
  if (length(niveau) != 1L || !is.numeric(niveau) || !is.finite(niveau)) return("")
  paste0(" ", format(100 * niveau, digits = 4, decimal.mark = ",", trim = TRUE), " %")
}
.qq_lib_sim <- function(e)
  paste0("bande simultan\u00e9e", .qq_niveau_txt(e$niveau_simultane),
         " (tous les points \u00e0 la fois)")
.qq_lib_ponct <- function(e)
  paste0("bande ponctuelle", .qq_niveau_txt(e$niveau_ponctuel), " (point par point)")
.qq_bandes <- function(pd) {
  d <- pd$qqnorm
  if (is.null(pd$qq_enveloppe)) return(c(sim = FALSE, ponct = FALSE))
  c(sim = !is.null(d$env_sim_bas) && any(is.finite(d$env_sim_bas)),
    ponct = !is.null(d$env_bas) && any(is.finite(d$env_bas)))
}
# Titre : niveau des bandes tracees s'il leur est commun, aucun niveau sinon
# (la legende donne alors celui de chaque bande).
.qq_titre <- function(pd) {
  b <- .qq_bandes(pd)
  if (!any(b)) return("QQ-plot normal (H3) \u2014 enveloppe indisponible")
  e <- pd$qq_enveloppe
  niv <- unique(c(if (b[["sim"]]) .qq_niveau_txt(e$niveau_simultane),
                  if (b[["ponct"]]) .qq_niveau_txt(e$niveau_ponctuel)))
  paste0("QQ-plot normal (H3) \u2014 enveloppe de simulation",
         if (length(niv) == 1L) niv else "")
}
# Sous-titre en une ou deux lignes (vecteur de longueur 0, 1 ou 2), sur le
# modele de .spread_sous_titre() : ce qui est trace, puis, s'il existe, le
# motif du moteur (pd$qq_enveloppe$motif, engine_enveloppe_qq(), #385) seul
# sur la seconde ligne, tel quel ; aucune cause reconstruite ici (la bande
# simultanee peut manquer a B_eff >= 500, faute de rang admissible). Aucune
# redite (principe de .spread_sous_titre()) : quand un motif est present, la
# premiere ligne ne dit que ce qui est trace ("bande ponctuelle seule sur N
# replications", "aucune bande"), le motif disant la cause. Objet sans motif
# (anterieur a #385) : une ligne, ancien libelle avec "indisponible", aucune
# cause ecrite.
.qq_sous_titre <- function(pd) {
  e <- pd$qq_enveloppe
  if (is.null(e)) return(character(0))
  b <- .qq_bandes(pd)
  motif <- length(e$motif) == 1L && !is.na(e$motif)
  quoi <- if (b[["sim"]])
            sprintf("bande ponctuelle et bande simultan\u00e9e (rang k = %s sur %s r\u00e9plications)",
                    e$k, e$B_eff)
          else if (b[["ponct"]])
            sprintf("bande ponctuelle seule sur %s r\u00e9plications%s", e$B_eff,
                    if (motif) "" else ", bande simultan\u00e9e indisponible")
          else if (motif) sprintf("aucune bande (%s r\u00e9plications)", e$B_eff)
          else sprintf("enveloppe indisponible (%s r\u00e9plications)", e$B_eff)
  c(sprintf("bootstrap param\u00e9trique sous le mod\u00e8le ajust\u00e9, %s", quoi),
    if (motif) e$motif)
}
.qq_bande_base <- function(x, bas, haut, col) {
  o <- order(x)
  if (any(is.finite(bas)))
    graphics::polygon(c(x[o], rev(x[o])), c(bas[o], rev(haut[o])), col = col, border = NA)
}
.qq_bande_plotly <- function(p, x, bas, haut, couleur) {
  if (!any(is.finite(bas))) return(p)
  o <- order(x)
  p <- plotly::add_trace(p, x = x[o], y = haut[o], type = "scatter",
        mode = "lines", line = list(width = 0), hoverinfo = "skip")
  plotly::add_trace(p, x = x[o], y = bas[o], type = "scatter",
        mode = "lines", fill = "tonexty", fillcolor = couleur,
        line = list(width = 0), hoverinfo = "skip")
}

# Enveloppes conditionnelles au regime interieur de delta estime (#386 ; forme
# d'architect, docs/revues/20261128-s10-bartels-enveloppes/
# architect-fable-forme-386.md, par. 3 ; decisions du mainteneur Q-S10-7 (a)
# et Q-S10-8 (a)), communes a plot_qqnorm() et plot_spread() :
# superposition. Les bandes inconditionnelles restent tracees en aplats, sans
# changement ; les bandes conditionnelles de pd$enveloppes_regime$qq et
# pd$enveloppes_regime$spread (engine_enveloppes_regime()) sont tracees en
# contours sans remplissage, une paire de lignes en tirets pour la bande
# simultanee, une en pointilles pour la bande ponctuelle : le type de trait,
# et non la seule couleur, distingue les quatre objets (rapport imprime en
# noir et blanc). Elles ne sont tracees et decrites que sous la variante
# "V3b" ; sous V1 (delta estime au bord, volumes constants, refit = FALSE),
# pour un objet sans p_mc_regime et pour un objet anterieur sans
# enveloppes_regime, rien n'est trace ni ecrit (Q-S10-7 (a)) : le motif
# reste dans l'objet, et la suite des appels graphiques est celle d'un objet
# sans l'element. Aucun calcul : bornes, k, B_eff, niveaux et motifs sont lus
# dans le moteur ; une bande dont les bornes sont NA n'est pas tracee ; les
# deux enveloppes ne sont pas comparees (aucune largeur ni ecart, ADR 0001).
# Textes (forme d'architect, par. 3 ; relance d'app-review du 28/11/2026,
# majeur 1 et mineurs M2, M3 ; decision du mainteneur du 28/11/2026 apres la
# seconde revue, R1 et R2). Sous-titre : le libelle de conditionnement,
# .LIB_COND_TITRE, sur une ligne, puis ce qui est trace (k et B_eff lus dans
# le moteur) suivi du libelle de la loi, .LIB_LOI_COND, sur une seconde
# ligne d'au plus 66 caracteres a k < 10 et B_eff < 1 000 (.coupe_mots(),
# figure de 330 px) : le libelle complet "contours conditionnels au regime
# interieur de delta estime (loi de reference des p Monte-Carlo)" (95
# caracteres) ne tient pas sur une ligne. Legende des contours sur une seule
# ligne : "tirets : simultanee 90 % ; pointilles : ponctuelle 90 %"
# (.cond_legende()). "delta estime" est la graphie de texte_p_mc_regime().
# Le libelle reste le meme quel que soit le nombre de tirages retenus, y
# compris de 20 a 49, ou la bande ponctuelle existe alors que les p
# Monte-Carlo manquent (MOTIF_MC_REGIME_RARE) : il designe la loi de
# reference, non l'existence d'une p.
.LIB_COND_TITRE <- "contours conditionnels au r\u00e9gime int\u00e9rieur de delta estim\u00e9"
.LIB_LOI_COND <- "(loi de r\u00e9f\u00e9rence des p Monte-Carlo)"
# Traits des contours : base R (lty 2 tirets, 3 pointilles) et plotly (dash).
.COND_LTY <- c(sim = 2L, ponct = 3L)
.COND_DASH <- c(sim = "dash", ponct = "dot")
.COND_LWD <- 1.5
.COND_COLONNES <- list(sim = c("sim_bas", "sim_haut"), ponct = c("bas", "haut"))
# Sous-titre en base R : les lignes conditionnelles sont repliees a max_car
# caracteres (largeur mesuree sous png(), mtext() a cex = 0,7 : environ 3,8 px
# par caractere, zone de trace de 485 px pour une figure de 560 px ; le
# rapport fige trace le QQ-plot a 1 000 px et le graphique dispersion-niveau
# a 560 px). Le sous-titre plotly est replie par .coupe_mots() (66 caracteres).
.COND_MAX_CAR_BASE <- c(qq = 200L, spread = 120L)
# Enveloppe inconditionnelle du meme graphique, dont le champ motif est
# compare a celui de l'enveloppe conditionnelle (.cond_sous_titre()).
.COND_INCOND <- c(qq = "qq_enveloppe", spread = "spread_enveloppe")
# Sous-element conditionnel a tracer ("qq" ou "spread") : la liste du moteur
# sous V3b quand elle porte ses bandes, NULL sinon.
.cond_env <- function(pd, quoi) {
  er <- pd$enveloppes_regime
  if (!is.list(er) || !identical(er$variante, "V3b")) return(NULL)
  e <- er[[quoi]]
  if (is.list(e) && is.data.frame(e$bandes)) e else NULL
}
.cond_bandes <- function(e) {
  if (is.null(e)) return(c(sim = FALSE, ponct = FALSE))
  c(sim = any(is.finite(e$bandes$sim_bas)), ponct = any(is.finite(e$bandes$bas)))
}
# Sous-titre conditionnel (vecteur de longueur 0, 1 ou 2), ajoute apres celui
# des bandes inconditionnelles : ce qui est trace (k et B_eff lus dans le
# moteur), puis, s'il existe, le motif de bande du moteur (seuils de 20 et de
# 500, rang non admissible) tel quel, precede du seul contexte "enveloppe
# conditionnelle :", qui dit de quelle enveloppe il s'agit. Ce motif n'est
# pas repete quand le champ motif de l'enveloppe inconditionnelle du meme
# graphique (.COND_INCOND) lui est identique : le sous-titre le porte deja
# (cas courant a B < 500 : meme seuil des deux cotes). Comparaison de deux
# champs de plots_data, jamais d'un texte de detail. Sous V3b sans
# sous-element (objet bootstrap sans z_boot_regime, appel direct du moteur),
# le motif de pd$enveloppes_regime, tel quel et sans prefixe (il nomme deja
# l'enveloppe conditionnelle). Hors de V3b : aucune ligne.
.cond_sous_titre <- function(pd, quoi) {
  er <- pd$enveloppes_regime
  if (!is.list(er) || !identical(er$variante, "V3b")) return(character(0))
  defini <- function(m) is.character(m) && length(m) == 1L && !is.na(m)
  e <- .cond_env(pd, quoi)
  if (is.null(e)) return(if (defini(er$motif)) er$motif else character(0))
  b <- .cond_bandes(e)
  trace <- if (b[["sim"]]) sprintf("k = %s sur %s tirages retenus %s", e$k, e$B_eff, .LIB_LOI_COND)
           else if (b[["ponct"]]) sprintf("%s tirages retenus %s", e$B_eff, .LIB_LOI_COND)
           else sprintf("aucun contour (%s tirages retenus)", e$B_eff)
  m <- e$motif; m0 <- pd[[.COND_INCOND[[quoi]]]]$motif
  c(.LIB_COND_TITRE, trace,
    if (defini(m) && !identical(m, m0)) paste("enveloppe conditionnelle :", m))
}
# Legende des contours, une seule ligne et un seul texte pour les deux
# moteurs de rendu (decision du mainteneur du 28/11/2026, R1) : "tirets :
# simultanee 90 % ; pointilles : ponctuelle 90 %", la seule bande tracee
# sinon ; niveaux lus dans le moteur (niveau_simultane, niveau_ponctuel),
# jamais ecrits ici ; le type de trait est nomme, sans echantillon de trait.
.cond_legende <- function(e, b)
  paste(c(paste0("tirets : simultan\u00e9e", .qq_niveau_txt(e$niveau_simultane)),
          paste0("pointill\u00e9s : ponctuelle", .qq_niveau_txt(e$niveau_ponctuel)))[
          c(b[["sim"]], b[["ponct"]])], collapse = " ; ")
# Bornes conditionnelles tracees, pour l'etendue des ordonnees (mise en page).
.cond_ordonnees <- function(e, b)
  unlist(lapply(c("sim", "ponct")[c(b[["sim"]], b[["ponct"]])],
                function(q) unlist(e$bandes[.COND_COLONNES[[q]]], use.names = FALSE)))
# Lignes du sous-titre en base R : repli des seules lignes conditionnelles.
.cond_lignes_base <- function(st, quoi)
  unlist(strsplit(.coupe_mots(st, .COND_MAX_CAR_BASE[[quoi]], saut = "\n"), "\n", fixed = TRUE))
# Contours en base R : abscisse x (lue dans e$bandes, dans l'ordre du moteur),
# simultanee puis ponctuelle.
.cond_contours_base <- function(x, e, b) {
  for (q in c("sim", "ponct")[c(b[["sim"]], b[["ponct"]])])
    for (col in .COND_COLONNES[[q]])
      graphics::lines(x, e$bandes[[col]], lty = .COND_LTY[[q]], lwd = .COND_LWD, col = COUL$pt)
}
.cond_contours_plotly <- function(p, x, e, b) {
  for (q in c("sim", "ponct")[c(b[["sim"]], b[["ponct"]])])
    for (col in .COND_COLONNES[[q]])
      p <- plotly::add_lines(p, x = x, y = e$bandes[[col]],
             line = list(color = COUL$pt, width = .COND_LWD, dash = .COND_DASH[[q]]),
             hoverinfo = "skip")
  p
}
# Legende des contours en base R, sous celle des aplats (dont sous est la
# valeur rendue par legend(), NULL sans aplat) : une entree de texte seul,
# sans echantillon (le texte nomme les traits), alignee sur le texte des
# entrees des aplats.
.cond_legende_base <- function(e, b, sous) {
  if (!any(b)) return(invisible())
  if (is.null(sous))
    graphics::legend("topleft", bty = "n", cex = 0.75, legend = .cond_legende(e, b))
  else graphics::legend(sous$text$x[1L], sous$rect$top - sous$rect$h, bty = "n", cex = 0.75,
                        legend = .cond_legende(e, b), x.intersp = 0)
  invisible()
}
# Legende en annotations plotly empilees a pas fixe en pixels (relance
# d'app-review, majeur 1 bis) : chaque annotation est posee en haut a gauche
# de la zone de trace (y = 0,99 au papier) et decalee vers le bas (yshift)
# de .LEGENDE_LIGNE_PX par ligne de texte des annotations qui la precedent,
# a partir de la position de la derniere : l'ecart ne depend plus de la
# hauteur de la zone de trace (au pas relatif de 0,07, deux entrees se
# chevauchaient sous 200 px de zone). .LEGENDE_LIGNE_PX : hauteur d'une ligne
# d'annotation a 10 px de police, fond compris, arrondie au-dessus (non
# mesuree sous plotly en session : plotly absent).
.LEGENDE_LIGNE_PX <- 16
.annotation_empilee <- function(ann, texte, fond) {
  n <- length(ann)
  y <- if (n) ann[[n]]$y else 0.99
  dy <- if (n) (if (is.null(ann[[n]]$yshift)) 0 else ann[[n]]$yshift) -
                 .LEGENDE_LIGNE_PX * .nb_lignes(ann[[n]]$text) else 0
  ann[[n + 1L]] <- list(text = texte, x = 0.01, y = y, yshift = dy, xref = "paper",
                        yref = "paper", xanchor = "left", yanchor = "top", showarrow = FALSE,
                        bgcolor = fond, font = list(size = 10, color = COUL$pt))
  ann
}
# Legende des contours en plotly : une annotation d'une ligne a la suite de
# ann, fond blanc.
.cond_annotations <- function(ann, e, b) {
  if (!any(b)) return(ann)
  .annotation_empilee(ann, .cond_legende(e, b), COUL$fond)
}
# Nombre de lignes de la legende des contours, pour la reserve de l'etendue
# des ordonnees du graphique dispersion-niveau.
.cond_lignes_legende <- function(b) if (any(b)) 1L else 0L

plot_qqnorm <- function(pd) {
  if (is.null(pd$qqline)) return(.vide())
  d <- pd$qqnorm
  b <- .qq_bandes(pd); sim <- b[["sim"]]; ponct <- b[["ponct"]]
  # Enveloppe conditionnelle au regime interieur (#386) : contours, sous V3b
  # seulement (voir .cond_env()).
  ce <- .cond_env(pd, "qq"); cb <- .cond_bandes(ce); st_c <- .cond_sous_titre(pd, "qq")
  st_u <- .qq_sous_titre(pd); st <- c(st_u, st_c); ti <- .qq_titre(pd)
  if (!.plotly_dispo()) {
    yl <- range(c(d$empirique, if (ponct) c(d$env_bas, d$env_haut),
                  if (sim) c(d$env_sim_bas, d$env_sim_haut), .cond_ordonnees(ce, cb)), na.rm = TRUE)
    .cadre()
    # Sous-titre sur deux lignes : marge haute agrandie (comme plot_spread())
    # et titre pose une ligne plus haut par title(line = ) : a la position
    # par defaut, le titre du QQ-plot touchait la premiere ligne du
    # sous-titre (rendu PNG a 700 et 1000 px, #385). Au-dela de deux lignes
    # (lignes conditionnelles, #386), 0,75 ligne de plus par ligne, a la
    # marge et au titre.
    st <- c(st_u, .cond_lignes_base(st_c, "qq"))
    deux <- length(st) > 1L; sup <- 0.75 * max(length(st) - 2L, 0L)
    if (deux) graphics::par(mar = graphics::par("mar") + c(0, 0, 0.8 + sup, 0))
    plot(d$theorique, d$empirique, pch = 19, col = COUL$pt, ylim = yl,
         xlab = "quantiles N(0,1)", ylab = "residus", main = if (deux) "" else ti)
    if (deux) graphics::title(main = ti, line = 2.2 + sup)
    # Sous-titre : une ligne par element, la derniere au ras du cadre.
    if (length(st)) graphics::mtext(st, side = 3, line = 0.15 + 0.75 * (rev(seq_along(st)) - 1),
                                    cex = 0.7, col = COUL$ref)
    if (sim) .qq_bande_base(d$theorique, d$env_sim_bas, d$env_sim_haut, COUL$env_sim)
    if (ponct) .qq_bande_base(d$theorique, d$env_bas, d$env_haut, COUL$env)
    .cond_contours_base(ce$bandes$theorique, ce, cb)
    graphics::points(d$theorique, d$empirique, pch = 19, col = COUL$pt)
    graphics::abline(pd$qqline[["ordonnee"]], pd$qqline[["pente"]], col = COUL$trait, lwd = 2)
    leg <- if (sim || ponct)
      graphics::legend("topleft", bty = "n", cex = 0.75,
                       legend = c(.qq_lib_sim(pd$qq_enveloppe),
                                  .qq_lib_ponct(pd$qq_enveloppe))[c(sim, ponct)],
                       fill = c(COUL$env_sim, COUL$env)[c(sim, ponct)],
                       border = c(COUL$ref, COUL$ref)[c(sim, ponct)])
    .cond_legende_base(ce, cb, leg)
    return(invisible())
  }
  p <- plotly::plot_ly()
  if (sim) p <- .qq_bande_plotly(p, d$theorique, d$env_sim_bas, d$env_sim_haut,
                                 "rgba(232,240,252,0.9)")
  if (ponct) p <- .qq_bande_plotly(p, d$theorique, d$env_bas, d$env_haut,
                                   "rgba(200,220,250,0.7)")
  p <- .cond_contours_plotly(p, ce$bandes$theorique, ce, cb)
  p <- plotly::add_lines(p, x = range(d$theorique),
        y = pd$qqline[["ordonnee"]] + pd$qqline[["pente"]] * range(d$theorique),
        line = list(color = COUL$trait, width = 2), hoverinfo = "skip")
  p <- plotly::add_markers(p, x = d$theorique, y = d$empirique,
        marker = list(size = 9, color = COUL$pt),
        hovertemplate = "theorique = %{x:.3f}<br>observe = %{y:.3f}<extra></extra>")
  # Sous-titre replie par .coupe_mots() et titre a 12 px : a 14 px, le titre
  # fait 336 px et le sous-titre jusqu'a 510 px, au-dela d'une figure de 330 px
  # (#500).
  st_p <- .coupe_mots(st)
  titre <- paste0(ti, if (length(st_p)) paste0("<br><sup>", st_p, "</sup>", collapse = ""))
  p <- .mep(p, titre, "quantiles theoriques N(0,1)", "residus standardises")
  p <- plotly::layout(p, title = .titre_plotly(titre, taille = 12))
  # Legende en annotations fixes (.mep() masque la legende plotly).
  ann <- list()
  if (sim) ann[[length(ann) + 1]] <- list(
    text = .qq_lib_sim(pd$qq_enveloppe), x = 0.01, y = 0.99, xref = "paper", yref = "paper",
    xanchor = "left", yanchor = "top", showarrow = FALSE, bgcolor = COUL$env_sim,
    font = list(size = 10, color = COUL$pt))
  if (ponct) ann[[length(ann) + 1]] <- list(
    text = .qq_lib_ponct(pd$qq_enveloppe), x = 0.01, y = if (sim) 0.92 else 0.99, xref = "paper", yref = "paper",
    xanchor = "left", yanchor = "top", showarrow = FALSE, bgcolor = COUL$env,
    font = list(size = 10, color = COUL$pt))
  ann <- .cond_annotations(ann, ce, cb)
  if (length(ann) || length(st))
    p <- plotly::layout(p, annotations = ann, margin = list(t = .marge_sous_titre(.nb_lignes(st_p))))
  p
}

plot_qq2ech <- function(pd) {
  d <- pd$qq2ech
  if (is.null(d)) return(.vide("QQ-plot a deux echantillons indisponible"))
  lim <- range(c(d$faible, d$fort))
  if (!.plotly_dispo()) {
    .cadre(); plot(d$faible, d$fort, pch = 19, col = COUL$pt, xlim = lim, ylim = lim,
                   xlab = "faible volume", ylab = "fort volume", main = "QQ-plot 2 echantillons")
    graphics::abline(0, 1, col = COUL$trait, lty = 2, lwd = 2); return(invisible())
  }
  p <- plotly::plot_ly()
  p <- plotly::add_lines(p, x = lim, y = lim,
        line = list(color = COUL$trait, dash = "dash"), hoverinfo = "skip")
  p <- plotly::add_markers(p, x = d$faible, y = d$fort,
        marker = list(size = 9, color = COUL$pt),
        hovertemplate = "faible = %{x:.3f}<br>fort = %{y:.3f}<extra></extra>")
  .mep(p, "QQ-plot a deux echantillons (H2)",
       "quantiles \u2014 faible volume", "quantiles \u2014 fort volume")
}

# Enveloppe du graphique dispersion-niveau (issue #306) : bande simultanee
# (exterieure, plus claire) puis bande ponctuelle de la courbe lissee, lues
# dans pd$spread_enveloppe$bandes (x, bas, haut, sim_bas, sim_haut ;
# engine_enveloppe_spread()), sous la courbe et le nuage. Libelles et
# niveaux lus dans pd$spread_enveloppe (niveau_ponctuel, niveau_simultane)
# par les fonctions du QQ-plot, jamais ecrits ici ; motif du moteur restitue
# tel quel dans le sous-titre. Aucun calcul : une bande dont les bornes sont
# NA n'est pas tracee. Sans pd$spread_enveloppe (objet anterieur a #306),
# aucune bande n'est tracee ni legendee.
.spread_bandes <- function(pd) {
  e <- pd$spread_enveloppe
  if (is.null(e) || is.null(e$bandes)) return(c(sim = FALSE, ponct = FALSE))
  c(sim = any(is.finite(e$bandes$sim_bas)), ponct = any(is.finite(e$bandes$bas)))
}
# Sous-titre en une ou deux lignes (vecteur de longueur 0, 1 ou 2) : ce qui
# est trace, puis, s'il existe, le motif du moteur seul sur la seconde ligne
# (aucune redite : la premiere ligne ne dit que les bandes tracees).
.spread_sous_titre <- function(pd) {
  e <- pd$spread_enveloppe
  if (is.null(e)) return(character(0))
  b <- .spread_bandes(pd)
  quoi <- if (b[["sim"]])
            sprintf("bandes ponctuelle et simultan\u00e9e (k = %s sur %s r\u00e9plications)",
                    e$k, e$B_eff)
          else if (b[["ponct"]])
            sprintf("bande ponctuelle (%s r\u00e9plications)", e$B_eff)
          else "aucune bande"
  c(paste0("bootstrap param\u00e9trique ; ", quoi),
    if (length(e$motif) == 1L && !is.na(e$motif)) e$motif)
}
# Etendue de l'axe des ordonnees, commune aux branches base R et plotly :
# nuage, courbe et bandes tracees, plus, quand au moins une bande est tracee,
# une marge haute egale a 30 % de cette etendue, reservee a la legende des
# bandes (mise en page seulement). Contours conditionnels traces (#386 ; ce
# et cb : .cond_env() et .cond_bandes()) : leurs bornes entrent dans
# l'etendue et la marge haute vaut 25 % par ligne de legende (entrees des
# aplats et ligne des contours : 0,75 a trois lignes, 0,5 a deux), la
# legende plotly etant empilee a pas fixe en pixels (.annotation_empilee()) ;
# sans contour, etendue inchangee.
.spread_ylim <- function(pd, sim, ponct, ce = NULL, cb = c(sim = FALSE, ponct = FALSE)) {
  e <- pd$spread_enveloppe
  yl <- range(c(pd$spread$racine_abs_z, pd$spread_lisse$y,
                if (ponct) c(e$bandes$bas, e$bandes$haut),
                if (sim) c(e$bandes$sim_bas, e$bandes$sim_haut),
                .cond_ordonnees(ce, cb)), na.rm = TRUE)
  if (any(cb)) yl[2] <- yl[2] + 0.25 * (sim + ponct + .cond_lignes_legende(cb)) * diff(yl)
  else if (sim || ponct) yl[2] <- yl[2] + 0.3 * diff(yl)
  yl
}

plot_spread <- function(pd) {
  if (is.null(pd$spread)) return(.vide())
  b <- .spread_bandes(pd); sim <- b[["sim"]]; ponct <- b[["ponct"]]
  # Enveloppe conditionnelle au regime interieur (#386) : contours, sous V3b
  # seulement (voir .cond_env()).
  ce <- .cond_env(pd, "spread"); cb <- .cond_bandes(ce); st_c <- .cond_sous_titre(pd, "spread")
  e <- pd$spread_enveloppe; st_u <- .spread_sous_titre(pd); st <- c(st_u, st_c)
  yl <- .spread_ylim(pd, sim, ponct, ce, cb)
  if (!.plotly_dispo()) {
    .cadre()
    # Sous-titre sur deux lignes (motif du moteur) : marge haute agrandie et
    # titre pose une ligne plus haut par title(line = ), comme plot_qqnorm() :
    # a la position par defaut, le titre touchait la premiere ligne du
    # sous-titre (rendu PNG a 560 x 330 px, #392). Au-dela de deux lignes
    # (lignes conditionnelles, #386), 0,75 ligne de plus par ligne, a la
    # marge et au titre.
    st <- c(st_u, .cond_lignes_base(st_c, "spread"))
    deux <- length(st) > 1L; sup <- 0.75 * max(length(st) - 2L, 0L)
    if (deux) graphics::par(mar = graphics::par("mar") + c(0, 0, 0.8 + sup, 0))
    plot(pd$spread$x, pd$spread$racine_abs_z, pch = 19, col = COUL$pt, ylim = yl,
         xlab = "x_t", ylab = "sqrt(|z_t|)", main = if (deux) "" else "Dispersion-niveau")
    if (deux) graphics::title(main = "Dispersion-niveau", line = 2.2 + sup)
    # Sous-titre : une ligne par element, la derniere au ras du cadre.
    if (length(st)) graphics::mtext(st, side = 3, line = 0.15 + 0.75 * (rev(seq_along(st)) - 1),
                                    cex = 0.7, col = COUL$ref)
    if (sim) .qq_bande_base(e$bandes$x, e$bandes$sim_bas, e$bandes$sim_haut, COUL$env_sim)
    if (ponct) .qq_bande_base(e$bandes$x, e$bandes$bas, e$bandes$haut, COUL$env)
    .cond_contours_base(ce$bandes$x, ce, cb)
    graphics::points(pd$spread$x, pd$spread$racine_abs_z, pch = 19, col = COUL$pt)
    graphics::lines(pd$spread_lisse$x, pd$spread_lisse$y, col = COUL$trait, lwd = 2)
    leg <- if (sim || ponct)
      graphics::legend("topleft", bty = "n", cex = 0.75,
                       legend = c(.qq_lib_sim(e), .qq_lib_ponct(e))[c(sim, ponct)],
                       fill = c(COUL$env_sim, COUL$env)[c(sim, ponct)],
                       border = c(COUL$ref, COUL$ref)[c(sim, ponct)])
    .cond_legende_base(ce, cb, leg)
    return(invisible())
  }
  p <- plotly::plot_ly()
  if (sim) p <- .qq_bande_plotly(p, e$bandes$x, e$bandes$sim_bas, e$bandes$sim_haut,
                                 "rgba(232,240,252,0.9)")
  if (ponct) p <- .qq_bande_plotly(p, e$bandes$x, e$bandes$bas, e$bandes$haut,
                                   "rgba(200,220,250,0.7)")
  p <- .cond_contours_plotly(p, ce$bandes$x, ce, cb)
  p <- plotly::add_lines(p, x = pd$spread_lisse$x, y = pd$spread_lisse$y,
        line = list(color = COUL$trait, width = 2), hoverinfo = "skip")
  p <- plotly::add_markers(p, x = pd$spread$x, y = pd$spread$racine_abs_z,
        marker = list(size = 9, color = COUL$pt),
        hovertemplate = "x = %{x:.1f}<br>sqrt|z| = %{y:.3f}<extra></extra>")
  # Sous-titre replie par .coupe_mots() : jusqu'a 368 px sur une ligne, au-dela
  # d'une figure de 330 px (#500).
  st_p <- .coupe_mots(st)
  titre <- paste0("Dispersion-niveau (H2) \u2014 lissage local",
                  if (length(st_p)) paste0("<br><sup>", st_p, "</sup>", collapse = ""))
  p <- .mep(p, titre, "x_t", "sqrt(|z_t|)")
  # Meme etendue des ordonnees qu'en base R (marge haute pour la legende).
  if (sim || ponct || any(cb)) p <- plotly::layout(p, yaxis = list(range = yl))
  # Legende en annotations fixes (.mep() masque la legende plotly), empilees
  # a pas fixe en pixels (.annotation_empilee(), relance d'app-review de
  # #386, majeur 1 bis ; auparavant y = 0,99 et 0,92 au papier). Ce
  # changement de position vaut aussi sous V1 : decision du mainteneur du
  # 28/11/2026, qui amende Q-S10-7 (a) ("rien de plus n'est trace ni ecrit
  # sous V1") pour la seule position des annotations plotly de ce graphique ;
  # textes et traces sous V1 inchanges.
  ann <- list()
  if (sim) ann <- .annotation_empilee(ann, .qq_lib_sim(e), COUL$env_sim)
  if (ponct) ann <- .annotation_empilee(ann, .qq_lib_ponct(e), COUL$env)
  ann <- .cond_annotations(ann, ce, cb)
  if (length(ann) || length(st))
    p <- plotly::layout(p, annotations = ann, margin = list(t = .marge_sous_titre(.nb_lignes(st_p))))
  p
}

plot_residus <- function(pd) {
  if (is.null(pd$residus$z)) return(.vide())
  d <- pd$residus
  if (!.plotly_dispo()) {
    .cadre(); plot(d$x, d$z, pch = 19, col = COUL$pt, xlab = "x_t", ylab = "z_t",
                   main = "Residus vs volume")
    graphics::abline(h = 0, col = COUL$trait, lty = 2); return(invisible())
  }
  p <- plotly::plot_ly()
  p <- plotly::add_lines(p, x = range(d$x), y = c(0, 0),
        line = list(color = COUL$trait, dash = "dash"), hoverinfo = "skip")
  p <- plotly::add_markers(p, x = d$x, y = d$z, text = paste("annee", d$t),
        marker = list(size = 10, color = COUL$pt),
        hovertemplate = "%{text}<br>x = %{x:.1f}<br>z = %{y:.3f}<extra></extra>")
  .mep(p, "Residus standardises vs volume", "x_t", "z_t")
}

# Reperes du rapport de vraisemblance sur delta (issue #45), lus dans
# pd$lr_delta (engine_plots_data()) : ligne pointillee au repere asymptotique
# (quantile du melange 1/2 chi2(0) + 1/2 chi2(1), aide de lecture) et
# marques en delta = 0 et delta = 1 au quantile du LR simule sous chaque
# borne. Aucun calcul : les hauteurs viennent du moteur.
# Libelles construits depuis le niveau porte par le moteur
# (pd$lr_delta$niveau, LR_DELTA_NIVEAU_REPERES ; issue #190), jamais ecrit
# ici, formate par .qq_niveau_txt() comme les bandes du QQ-plot (#162) :
# " 90 %" pour 0,90. Niveau absent ou non fini (objet anterieur a #190) : les
# libelles omettent le niveau, sans en supposer un, et les reperes restent
# traces (meme regle que .qq_niveau_txt()). Rend une liste :
# - asympt : libelle long du repere asymptotique, au survol (plotly) ;
# - asympt_court : libelle court, ecrit dans le cadre le long de la ligne
#   pointillee, hors de toute legende (base R et plotly, #162) ; debut et fin
#   repris par la documentation (doc_tests_usp.tex, index des graphiques) ;
# - quantile : libelles longs des deux marques bootstrap, au survol (plotly) ;
# - quantile_court : annotations fixes courtes des marques (plotly, ou .mep()
#   masque la legende) ;
# - legende : legende des marques du trace base R.
.lr_libelles <- function(niveau) {
  n <- .qq_niveau_txt(niveau)
  a <- if (nzchar(n)) paste0(" \u00e0", n) else ""
  base <- paste0("rep\u00e8re asymptotique \u00bd\u03c7\u00b2(0) + \u00bd\u03c7\u00b2(1)", a)
  qc <- if (nzchar(n)) paste0("q", sub("^ ", "", n)) else "quantile"
  list(
    asympt = paste0(base, " (Self & Liang 1987), aide de lecture"),
    asympt_court = paste0(base, ", aide de lecture"),
    quantile = paste0("quantile", n, " du LR simul\u00e9 sous \u03b4 = ", 0:1),
    quantile_court = paste0(qc, " du LR simul\u00e9 sous \u03b4 = ", 0:1),
    legende = paste0("quantile", n, " du LR simul\u00e9 sous \u03b4 = 0 / \u03b4 = 1"))
}
# Etendue verticale du trace : courbe et reperes ; quand les reperes sont
# presents, marge haute de 30 %, pour loger au-dessus de la ligne du repere
# asymptotique son libelle puis la legende des marques (#162), et marge basse
# de 15 % (#190). Une marque bootstrap peut tomber au bas de l'etendue (a
# obj_min si le quantile du LR simule est nul) ; son annotation plotly sous la
# marque (.lr_annotations_quantile() : decalage de 8 px plus une ligne de
# police 10, fond opaque au bord oppose) pouvait alors sortir du cadre. La marge est
# posee des que les reperes sont presents, sans dependre de la position des
# marques ni du niveau : regle la plus simple, etendue continue en les
# donnees. Sans reperes, etendue de la courbe seule, inchangee.
.lr_hauteurs <- function(pd, v) {
  L <- pd$lr_delta
  if (is.null(L)) return(range(v, na.rm = TRUE))
  r <- range(c(v, L$repere_asymptotique, L$quantile_bootstrap), na.rm = TRUE)
  c(r[1] - 0.15 * diff(r), r[2] + 0.30 * diff(r))
}
# Cote du cadre ou loger legende et libelle du repere asymptotique : la
# moitie de [0 ; 1] qui ne contient pas delta estime, pour que la ligne
# verticale en delta estime ne traverse ni l'une ni l'autre (#162) ; gauche
# si delta estime n'est pas un nombre fini.
.lr_cote_libre <- function(pd) {
  d0 <- pd$delta_estime
  if (length(d0) == 1L && is.finite(d0) && d0 < 0.5) "droite" else "gauche"
}
# Trace base R : la legende ne porte que les marques ; le repere asymptotique
# est libelle sur sa ligne. Legende et libelle sont loges du cote libre
# (.lr_cote_libre()), entre le bord du cadre (le libelle, au-dela de la marque
# en delta = 0 ou 1) et la ligne verticale en delta estime, avec un ecart
# d'une lettre ; leur taille de police est reduite au besoin pour y tenir (le
# libelle passe d'abord sur deux lignes). Le libelle est au-dessus de la ligne
# si la place libre sous la legende le permet, au-dessous sinon (#162).
.lr_reperes_base <- function(pd) {
  L <- pd$lr_delta
  if (is.null(L)) return(invisible())
  s <- L$repere_asymptotique
  graphics::abline(h = s, col = COUL$ref, lty = 3, lwd = 1.5)
  libs <- .lr_libelles(L$niveau)
  q <- unname(L$quantile_bootstrap)
  ok <- is.finite(q)
  if (any(ok)) graphics::points(c(0, 1)[ok], q[ok], pch = 17, cex = 1.3, col = COUL$trait)
  u <- graphics::par("usr")
  gauche <- .lr_cote_libre(pd) == "gauche"
  d0 <- pd$delta_estime
  if (length(d0) != 1L || !is.finite(d0)) d0 <- if (gauche) u[2] else u[1]
  ecart <- graphics::strwidth("m", cex = 0.75)
  # Legende : du bord du cadre a la ligne en delta estime, ecart deduit.
  lib_leg <- libs$legende
  place_leg <- if (gauche) d0 - ecart - u[1] else u[2] - d0 - ecart
  pos_leg <- if (gauche) "topleft" else "topright"
  cex_leg <- 0.75
  for (k in 1:2) {
    w <- graphics::legend(pos_leg, bty = "n", cex = cex_leg, legend = lib_leg,
                          pch = 17, plot = FALSE)$rect$w
    if (w > place_leg) cex_leg <- cex_leg * place_leg / w
  }
  leg <- graphics::legend(pos_leg, bty = "n", cex = cex_leg, legend = lib_leg,
                          pch = 17, col = COUL$trait)
  if (length(s) == 1L && is.finite(s)) {
    # Libelle : au-dela de la marque bootstrap du bord (largeur d'un triangle
    # de cex 1,3) et en deca de la ligne en delta estime.
    # Sur une ligne si la police reste d'au moins 0,65 ; sinon coupe en deux
    # lignes avant « aide de lecture ».
    marque <- graphics::strwidth("M", cex = 1.3)
    zone <- if (gauche) c(max(u[1], 0 + marque), d0 - ecart) else c(d0 + ecart, min(u[2], 1 - marque))
    taille <- function(lib) min(0.7, 0.98 * diff(zone) / graphics::strwidth(lib, cex = 1))
    lib <- libs$asympt_court
    if (taille(lib) < 0.65) lib <- sub(", aide de lecture", ",\naide de lecture", lib, fixed = TRUE)
    cex <- taille(lib)
    h <- graphics::strheight(lib, cex = cex) + graphics::strheight("M", cex = cex)
    dessus <- s + h <= leg$rect$top - leg$rect$h
    graphics::text(mean(zone), s, lib, pos = if (dessus) 3 else 1,
                   offset = 0.3, cex = cex, col = COUL$ref_texte)
  }
  invisible()
}
# Annotations des quantiles des marques bootstrap du trace plotly (listes de
# layout, sans plotly : la logique de placement se teste hors navigateur). Chaque
# annotation est du cote de sa marque oppose a la ligne du repere
# asymptotique : au-dessus si la marque est sur la ligne ou au-dessus, au-dessous
# sinon ; la ligne horizontale du repere ne la traverse donc jamais (#162 pour
# le cote libre, #195 pour le bord oppose). L'annotation du bord oppose au
# cote libre s'etend vers l'interieur du cadre, du cote de delta estime :
# la largeur du texte n'etant connue que du navigateur, elle a un fond
# opaque, et masque la ligne verticale en delta estime au lieu d'etre
# traversee (#195). q : quantiles en delta = 0 et 1 ; s : seuil du repere ;
# libre : 1 (delta = 0, gauche) ou 2 (delta = 1, droite) ; lib : les deux
# textes (.lr_libelles()$quantile_court, #190).
.lr_annotations_quantile <- function(q, s, libre, lib, courbe = NULL, etendue = NULL) {
  s_ok <- length(s) == 1L && is.finite(s)
  # Courbe du profil sous le texte (#481). Mesure sous Chromium, plotly.js
  # 2.25.2 : une annotation fait 27 px de haut (deux lignes de police 10), plus
  # 8 px de decalage, et 93 px (Arial) a 103 px (DejaVu Sans) de large. Dans la
  # zone de trace d'une figure de 330 x 250 px (136 px de haut, 220 px entre
  # delta = 0 et 1), cela fait au plus 26 % de l'etendue verticale et 47 % de
  # [0 ; 1] : les bandes ci-dessous prennent 30 % et 45 %. Quand delta estime
  # est au bord, la courbe finit juste sous la marque de ce bord, du cote ou
  # l'annotation (fond opaque, #195) se posait et la masquait. Le texte passe
  # alors de l'autre cote de la marque si ni la courbe ni le repere asymptotique
  # n'y sont (la regle de #162 reste vraie) ; sinon il garde son cote d'origine.
  # Sans courbe ni etendue : placement de #162 et #195, inchange.
  bande <- function(k, haut) {
    zone <- 0.30 * diff(etendue)
    if (haut) c(q[k], q[k] + zone) else c(q[k] - zone, q[k])
  }
  courbe_dans <- function(k, haut) {
    if (is.null(courbe) || is.null(etendue)) return(FALSE)
    x <- courbe$delta; y <- courbe$objectif
    dans <- is.finite(x) & is.finite(y) & if (k == 1) x <= 0.45 else x >= 0.55
    b <- bande(k, haut)
    any(y[dans] >= b[1] & y[dans] <= b[2])
  }
  repere_dans <- function(k, haut) {
    if (is.null(etendue) || !s_ok) return(FALSE)
    b <- bande(k, haut)
    s >= b[1] && s <= b[2]
  }
  ann <- list()
  for (k in which(is.finite(q))) {
    haut <- !(s_ok && q[k] < s)
    if (courbe_dans(k, haut) && !courbe_dans(k, !haut) && !repere_dans(k, !haut)) haut <- !haut
    a <- list(
      text = lib[k], x = c(0, 1)[k], y = q[k], xref = "x", yref = "y",
      showarrow = FALSE, yanchor = if (haut) "bottom" else "top",
      yshift = if (haut) 8 else -8,
      xanchor = if (k == 1) "left" else "right",
      font = list(size = 10, color = COUL$trait))
    if (k != libre) a$bgcolor <- COUL$fond
    ann[[length(ann) + 1]] <- a
  }
  ann
}
.lr_reperes_plotly <- function(p, pd, xlim, courbe = NULL, etendue = NULL) {
  L <- pd$lr_delta
  if (is.null(L)) return(p)
  s <- L$repere_asymptotique
  s_ok <- length(s) == 1L && is.finite(s)
  libs <- .lr_libelles(L$niveau)
  p <- plotly::add_lines(p, x = xlim, y = rep(s, 2),
        line = list(color = COUL$ref, dash = "dot", width = 1.5),
        text = libs$asympt, hovertemplate = "%{text}<extra></extra>")
  q <- unname(L$quantile_bootstrap)
  ok <- is.finite(q)
  if (any(ok))
    p <- plotly::add_markers(p, x = c(0, 1)[ok], y = q[ok], text = libs$quantile[ok],
          marker = list(size = 11, symbol = "triangle-up", color = COUL$trait),
          hovertemplate = "%{text}<extra></extra>")
  libre <- if (.lr_cote_libre(pd) == "gauche") 1L else 2L
  # Annotations des quantiles sur deux lignes (« q90 % du LR simule<br>sous
  # delta = k », environ 105 px au lieu de 205) : sur une ligne, celles des
  # deux marques se chevauchaient, ou l'une passait sous le libelle du repere,
  # dans le cadre de l'application (environ 245 px de zone de trace, #392).
  ann <- .lr_annotations_quantile(q, s, libre,
           sub(" sous ", "<br>sous ", libs$quantile_court, fixed = TRUE),
           courbe = courbe, etendue = etendue)
  # Libelle court du cote libre (.lr_cote_libre()), du cote de la ligne oppose
  # a la marque du bord, donc a son annotation de quantile, avec un decalage
  # de 3 px seulement (la marque est de l'autre cote de la ligne). La largeur du texte n'etant connue que du
  # navigateur, le libelle a un fond opaque et vient en dernier : dans un cadre
  # trop etroit, il masque la ligne en delta estime ou une annotation de
  # quantile au lieu d'etre traverse ou recouvert. Le libelle long reste au survol de la ligne (#162).
  # Le libelle tient sur deux lignes si le cadre libre fait au moins 95 % de
  # [0 ; 1] (delta estime au bord ou presque), sur trois sinon, sur quatre
  # quand l'annotation de quantile de l'autre bord est dans sa bande verticale
  # (la bande du libelle : du repere sur 30 % de l'etendue, du cote qu'il
  # occupe ; celle de l'annotation : de sa marque sur 30 %, de son cote) : les
  # deux sont alors a la meme hauteur et se partagent la largeur du cadre
  # (#481). Largeurs mesurees sous Chromium, plotly.js 2.25.2, figure de 330 px
  # (zone de trace de 260 px), en police DejaVu Sans, de largeur proche de
  # Verdana, police de repli de plotly.js sous Windows : quatre lignes 108 px,
  # contre 126 px pour trois lignes, qui chevauchaient l'annotation de quantile
  # de l'autre bord (103 px) a delta estime de 0,66 ; deux lignes coupees apres
  # la formule 193 px, contre 234 px coupees avant "a 90 %", qui sortaient de
  # la zone de trace. Sur une seule ligne (environ 270 px en Arial), il
  # depassait la zone de trace de ce cadre (#392).
  if (s_ok) {
    gauche <- libre == 1L
    dessous <- is.finite(q[libre]) && q[libre] >= s
    d0 <- pd$delta_estime
    part <- if (length(d0) != 1L || !is.finite(d0)) 1 else if (gauche) d0 else 1 - d0
    conflit <- FALSE
    if (!is.null(etendue)) {
      zone <- 0.30 * diff(etendue)
      bande_lib <- if (dessous) c(s - zone, s) else c(s, s + zone)
      for (a in ann) if (!identical(a$x, c(0, 1)[libre])) {
        bande_a <- if (identical(a$yanchor, "bottom")) c(a$y, a$y + zone) else c(a$y - zone, a$y)
        if (max(bande_lib[1], bande_a[1]) <= min(bande_lib[2], bande_a[2])) conflit <- TRUE
      }
    }
    lib <- libs$asympt_court
    coupe_aide <- function(x) sub(", aide de lecture", ",<br>aide de lecture", x, fixed = TRUE)
    coupe_niveau <- function(x) sub(" \u00e0 ", "<br>\u00e0 ", x, fixed = TRUE)
    coupe_repere <- function(x) sub("asymptotique ", "asymptotique<br>", x, fixed = TRUE)
    lib <- if (conflit) coupe_repere(coupe_niveau(coupe_aide(lib)))
           else if (part < 0.95) coupe_repere(coupe_aide(lib))
           else if (grepl(" \u00e0 ", lib, fixed = TRUE)) coupe_niveau(lib)
           else coupe_aide(lib)
    ann[[length(ann) + 1]] <- list(
      text = lib, x = if (gauche) 0 else 1, y = s,
      xref = "x", yref = "y", xanchor = if (gauche) "left" else "right",
      align = if (gauche) "left" else "right", xshift = if (gauche) 3 else -3,
      yanchor = if (dessous) "top" else "bottom", showarrow = FALSE,
      bgcolor = COUL$fond, font = list(size = 10, color = COUL$ref_texte))
  }
  plotly::layout(p, annotations = ann)
}

plot_profil_delta <- function(pd) {
  if (is.null(pd$profil_delta)) return(.vide())
  d <- pd$profil_delta
  # Profil entierement NA (optimize() en echec a chaque point, #161) : aucun
  # trace de reperes sans courbe, message renvoyant aux lignes G.
  if (all(is.na(d$objectif)))
    return(.vide("Profil non calculable pour ces donnees (voir le motif des lignes G dans l'onglet Tests)"))
  yl <- .lr_hauteurs(pd, d$objectif)
  if (!.plotly_dispo()) {
    .cadre(); plot(d$delta, d$objectif, type = "l", lwd = 2, col = COUL$pt, ylim = yl,
                   xlab = "delta", ylab = "objectif profile",
                   main = "Profil de vraisemblance en delta")
    graphics::abline(v = pd$delta_estime, col = COUL$trait, lty = 2)
    .lr_reperes_base(pd); return(invisible())
  }
  p <- plotly::plot_ly()
  p <- plotly::add_lines(p, x = d$delta, y = d$objectif,
        line = list(color = COUL$pt, width = 2),
        hovertemplate = "delta = %{x:.3f}<br>objectif = %{y:.4f}<extra></extra>")
  p <- plotly::add_lines(p, x = rep(pd$delta_estime, 2), y = yl,
        line = list(color = COUL$trait, dash = "dash"), hoverinfo = "skip")
  p <- .lr_reperes_plotly(p, pd, range(d$delta), courbe = d, etendue = yl)
  # Titre sur deux lignes : sur une ligne, il debordait des deux cotes de la
  # figure a 330 px de large (#481).
  p <- .mep(p, sprintf("Profil de vraisemblance en delta<br><sup>(estime = %s)</sup>",
                       .num_fr(pd$delta_estime, "%.4f")),
            "delta", "objectif profile")
  plotly::layout(p, margin = list(t = .marge_haute(60)))
}

# --- Surface de la fonction objectif (delta, gamma) --------------------------
# Toutes les valeurs viennent de engine_surface_objectif(). L'interet principal
# est de voir, lorsque delta est au bord, si la surface presente un plateau :
# dans ce cas la structure de variance n'est pas identifiee par les donnees.
# S$au_bord vaut NA a volumes constants (#715) : titre sans mention de bord.
plot_surface_objectif <- function(pd) {
  if (is.null(pd$surface)) return(.vide())
  S <- pd$surface
  titre <- sprintf("Fonction objectif -2 log L%s",
                   if (isTRUE(S$au_bord)) "   \u2014   delta est AU BORD" else "")
  if (!.plotly_dispo()) {
    .cadre()
    graphics::image(S$delta, S$gamma, S$objectif, xlab = "delta", ylab = "gamma",
                    main = titre, col = grDevices::hcl.colors(40, "Blues", rev = TRUE))
    graphics::contour(S$delta, S$gamma, S$objectif, add = TRUE, col = "grey40")
    graphics::points(S$delta_opt, S$gamma_opt, pch = 4, lwd = 3, col = COUL$trait)
    return(invisible())
  }
  p <- plotly::plot_ly()
  p <- plotly::add_surface(p, x = S$gamma, y = S$delta, z = S$objectif,
        colorscale = "Blues", reversescale = TRUE, showscale = TRUE,
        contours = list(z = list(show = TRUE, usecolormap = TRUE,
                                 project = list(z = TRUE))),
        hovertemplate = paste0("gamma = %{x:.3f}<br>delta = %{y:.3f}",
                               "<br>objectif = %{z:.4f}<extra></extra>"))
  p <- plotly::add_trace(p, x = S$gamma_opt, y = S$delta_opt, z = S$objectif_opt,
        type = "scatter3d", mode = "markers",
        marker = list(size = 6, color = COUL$trait),
        hovertemplate = "optimum<br>delta = %{y:.4f}<br>gamma = %{x:.4f}<extra></extra>")
  plotly::layout(p, separators = .SEPARATEURS_PLOTLY,
    title = .titre_plotly(titre, couleur = if (isTRUE(S$au_bord)) COUL$trait else COUL$pt),
    scene = list(xaxis = list(title = "gamma"), yaxis = list(title = "delta"),
                 zaxis = list(title = "objectif"),
                 camera = list(eye = list(x = 1.6, y = -1.5, z = 0.9))),
    margin = list(t = .marge_haute(45)), showlegend = FALSE)
}

# --- Coupe de la surface a gamma optimal (lecture 2D de la platitude) --------
# Coupe exacte a gamma optimal lue dans S$objectif_coupe, posee par le moteur
# (engine_surface_objectif(), #404) : aucune colonne de la grille choisie
# ici. Resultat anterieur a #404 (sans objectif_coupe) : graphique vide.
plot_coupe_delta <- function(pd) {
  if (is.null(pd$surface)) return(.vide())
  S <- pd$surface
  v <- S$objectif_coupe
  if (is.null(v)) return(.vide("Coupe a gamma optimal indisponible : resultat produit par une version anterieure du moteur (relancer les calculs)"))
  if (!.plotly_dispo()) {
    .cadre(); plot(S$delta, v, type = "l", lwd = 2, col = COUL$pt,
                   xlab = "delta", ylab = "objectif", main = "Coupe a gamma optimal")
    graphics::abline(v = S$delta_opt, col = COUL$trait, lty = 2); return(invisible())
  }
  p <- plotly::plot_ly()
  p <- plotly::add_lines(p, x = S$delta, y = v, line = list(color = COUL$pt, width = 2),
        hovertemplate = "delta = %{x:.3f}<br>objectif = %{y:.4f}<extra></extra>")
  p <- plotly::add_lines(p, x = rep(S$delta_opt, 2), y = range(v),
        line = list(color = COUL$trait, dash = "dash"), hoverinfo = "skip")
  # Titre sur deux lignes : sur une ligne, il etait tronque dans une fenetre
  # de 960 px (#526) ; meme convention que les titres de #500.
  p <- .mep(p, .titre_sup("Coupe a gamma optimal",
                          sprintf("amplitude = %s", .num_fr(S$amplitude_delta, "%.4f"))),
            "delta", "objectif")
  plotly::layout(p, margin = list(t = .marge_sous_titre(1L)))
}

# Distribution bootstrap de sigma_USP (issue #305 ; specification
# docs/specifications/fn-incertitude-bootstrap.md, par. 3 ; decisions du
# mainteneur du 27/10/2026, Q-D1-Fn-7 et Q-D2-Fn-6 (A)), deux methodes.
# Histogramme de pd$sigma_usp_boot, dont les quantiles sont res$ic_bootstrap
# (echelle de sigma_USP) ; objet anterieur a #305 (sans sigma_usp_boot) :
# repli sur pd$sigma_boot (sigma* brut), sans reperes, libelles d'origine.
# En lognormal, histogramme empile par regime de delta** (pd$regime_boot,
# classes communes : classes de hist() en base R, bingroup en plotly).
# Reperes lus dans pd$boot_reperes, sans calcul : sigma_USP retenu, bornes
# de l'intervalle de percentile, moyenne des simulations, sigma standard et
# bornes de l'intervalle "basic" sur l'echelle logarithmique (lognormal),
# tracees distinctement (ce ne sont pas des quantiles de l'histogramme) ;
# niveau des libelles lu dans boot_reperes$niveau (.qq_niveau_txt()),
# jamais ecrit ici. Un repere non fini n'est pas trace.
# Libelles : delta** (estimateur reajuste sur un tirage bootstrap,
# CONTEXT.md), ecrit sans l'accent circonflexe combinant (U+0302), qui ne
# s'affiche pas sur le delta grec en plotly (Chromium) ni en PNG base R.
.BOOT_REGIMES <- c(bord0 = "\u03b4** au bord 0", interieur = "\u03b4** int\u00e9rieur",
                   bord1 = "\u03b4** au bord 1")
# Couleurs des regimes : interieur en bleu soutenu, bords en teintes pales
# de familles distinctes (orange, mauve), separees aussi en deuteranopie,
# protanopie et tritanopie (ecart CIELAB simule d'environ 20 au moins entre
# les deux bords, selon la matrice de simulation).
.BOOT_COUL_REGIMES <- c(bord0 = "#F5D08A", interieur = "#5B8BD0", bord1 = "#C9B3DE")
# Reperes traces : data.frame (valeur, libelle, couleur, lty base R, dash
# plotly), dans l'ordre de la legende, reperes non finis retires.
.boot_reperes_traces <- function(r) {
  if (is.null(r)) return(NULL)
  n <- .qq_niveau_txt(r$niveau)
  niv <- if (nzchar(n)) paste0(", nominal", n) else ""
  v <- function(x) if (length(x) == 1L && is.numeric(x)) x else NA_real_
  d <- data.frame(
    valeur = c(v(r$sigma_usp), v(r$ic_bas), v(r$ic_haut), v(r$basic_log_bas),
               v(r$basic_log_haut), v(r$moyenne), v(r$sigma_standard)),
    libelle = c("sigma_USP retenu", rep(paste0("percentile", niv), 2),
                rep(paste0("basic (\u00e9chelle log)", niv), 2),
                "moyenne des sigma_USP simul\u00e9s", "sigma standard"),
    couleur = c(COUL$trait, COUL$pt, COUL$pt, COUL$regle, COUL$regle, COUL$noir, COUL$ref),
    lty = c(1, 2, 2, 4, 4, 3, 5),
    dash = c("solid", "dash", "dash", "dashdot", "dashdot", "dot", "longdash"),
    stringsAsFactors = FALSE)
  d[is.finite(d$valeur), , drop = FALSE]
}

plot_boot_sigma <- function(pd) {
  usp <- !is.null(pd$sigma_usp_boot)
  v <- if (usp) pd$sigma_usp_boot else pd$sigma_boot
  if (!length(v)) return(.vide("Aucune replication bootstrap exploitable"))
  titre <- if (usp) "Distribution bootstrap de sigma_USP" else "Distribution bootstrap de sigma"
  xlab <- if (usp) "sigma_USP simul\u00e9" else "sigma simule"
  reg <- if (usp && length(pd$regime_boot) == length(v)) pd$regime_boot else NULL
  niv_reg <- if (!is.null(reg)) intersect(names(.BOOT_REGIMES), unique(reg)) else character(0)
  # Regimes non traces (volumes constants, refit = FALSE...) : motif du moteur
  # restitue tel quel en sous-titre, comme plot_spread() (#305).
  st <- if (usp && is.null(reg) && length(pd$regime_boot_motif) == 1L && !is.na(pd$regime_boot_motif))
          pd$regime_boot_motif else character(0)
  rp <- if (usp) .boot_reperes_traces(pd$boot_reperes) else NULL
  # Legende : libelles distincts des reperes (les deux bornes d'un meme
  # intervalle partagent le leur).
  leg <- if (!is.null(rp)) rp[!duplicated(rp$libelle), , drop = FALSE] else NULL
  if (!.plotly_dispo()) {
    .cadre()
    br <- graphics::hist(v, breaks = 30, plot = FALSE)$breaks
    eff <- if (length(niv_reg))
             vapply(niv_reg, function(k) graphics::hist(v[reg == k], breaks = br, plot = FALSE)$counts,
                    numeric(length(br) - 1L))
           else matrix(graphics::hist(v, breaks = br, plot = FALSE)$counts, ncol = 1L)
    eff <- matrix(eff, ncol = max(1L, length(niv_reg)))
    haut <- max(rowSums(eff))
    xl <- range(c(br, rp$valeur), finite = TRUE)
    plot(xl, c(0, haut * if (is.null(leg)) 1.05 else 1.45), type = "n",
         xlab = xlab, ylab = "effectif", main = titre)
    if (length(st)) graphics::mtext(st, side = 3, line = 0.15, cex = 0.7, col = COUL$ref)
    coul <- if (length(niv_reg)) .BOOT_COUL_REGIMES[niv_reg] else COUL$env
    bas <- rep(0, nrow(eff))
    for (k in seq_len(ncol(eff))) {
      graphics::rect(br[-length(br)], bas, br[-1L], bas + eff[, k], col = coul[k], border = "white")
      bas <- bas + eff[, k]
    }
    lib <- c(if (length(niv_reg)) unname(.BOOT_REGIMES[niv_reg]), leg$libelle)
    arg_leg <- list("topright", bty = "n", cex = 0.7, legend = lib,
                    fill = c(if (length(niv_reg)) coul, rep(NA, NROW(leg))),
                    border = c(if (length(niv_reg)) rep(COUL$ref, length(niv_reg)), rep(NA, NROW(leg))),
                    col = c(rep(NA, length(niv_reg)), leg$couleur),
                    lty = c(rep(NA, length(niv_reg)), leg$lty),
                    lwd = c(rep(NA, length(niv_reg)), rep(2, NROW(leg))))
    # Reperes : un repere dont l'abscisse tombe dans l'emprise de la legende
    # (a un caractere pres) s'arrete sous elle au lieu de la traverser ; les
    # autres vont de bas en haut du cadre (#392).
    if (!is.null(rp) && nrow(rp)) {
      u <- graphics::par("usr")
      haut_rep <- rep(u[4], nrow(rp))
      if (length(lib)) {
        r <- do.call(graphics::legend, c(arg_leg, list(plot = FALSE)))$rect
        m <- graphics::strwidth("m", cex = 0.7)
        haut_rep[rp$valeur >= r$left - m & rp$valeur <= r$left + r$w + m] <- r$top - r$h
      }
      graphics::segments(rp$valeur, u[3], rp$valeur, haut_rep,
                         col = rp$couleur, lty = rp$lty, lwd = 2)
    }
    if (length(lib)) do.call(graphics::legend, arg_leg)
    return(invisible())
  }
  p <- plotly::plot_ly()
  if (length(niv_reg)) {
    for (k in niv_reg)
      p <- plotly::add_histogram(p, x = v[reg == k], nbinsx = 40, bingroup = 1,
            name = unname(.BOOT_REGIMES[k]),
            marker = list(color = unname(.BOOT_COUL_REGIMES[k]), line = list(color = "white", width = 1)),
            hovertemplate = paste0(unname(.BOOT_REGIMES[k]),
                                   "<br>sigma_USP = %{x:.4f}<br>effectif = %{y}<extra></extra>"))
  } else
    p <- plotly::add_histogram(p, x = v, nbinsx = 40, bingroup = 1,
          name = if (usp) "sigma_USP simul\u00e9s" else "sigma simul\u00e9s", showlegend = FALSE,
          marker = list(color = COUL$env, line = list(color = "white", width = 1)),
          hovertemplate = paste0(if (usp) "sigma_USP" else "sigma",
                                 " = %{x:.4f}<br>effectif = %{y}<extra></extra>"))
  # Reperes : segments verticaux sur l'axe des ordonnees en coordonnees du
  # papier (yaxis2 superpose, de 0 a 1), une trace par libelle pour la
  # legende, la seconde borne d'un intervalle sans entree de legende.
  if (!is.null(rp) && nrow(rp))
    for (i in seq_len(nrow(rp)))
      p <- plotly::add_lines(p, x = rep(rp$valeur[i], 2), y = c(0, 1), yaxis = "y2",
            name = rp$libelle[i], legendgroup = rp$libelle[i],
            showlegend = !duplicated(rp$libelle)[i],
            line = list(color = rp$couleur[i], dash = rp$dash[i], width = 2),
            text = rp$libelle[i],
            hovertemplate = "%{text}<br>%{x:.4f}<extra></extra>")
  p <- .mep(p, paste0(titre, if (length(st)) paste0("<br><sup>", st, "</sup>")), xlab, "effectif")
  # Etendue des abscisses : histogramme et reperes, avec 5 % de marge de
  # chaque cote ; sans elle, un repere au-dela des classes (borne haute de
  # l'intervalle basic) tombait au bord du cadre et etait rogne (#392).
  # Valeurs finies seulement ; plage non posee (autorange de plotly) si elle
  # est vide ou de largeur nulle (#392, revue app-review).
  xf <- c(v, rp$valeur); xf <- xf[is.finite(xf)]
  xl <- if (length(xf)) range(xf) else c(NA_real_, NA_real_)
  xl <- xl + c(-1, 1) * 0.05 * diff(xl)
  xl_ok <- all(is.finite(xl)) && diff(xl) > 0
  # Legende verticale a droite de la zone de trace, .legende_droite() (#582) :
  # elle ne recouvre ni la zone de trace ni le titre, et sa position ne depend
  # pas de la hauteur de la figure. Marge basse de 60 px (titre d'axe seul).
  # Elle prend la largeur de la legende (198 px) a la zone de trace : g_boot et
  # mw_boot sont donc affiches en pleine largeur de la zone principale
  # (onglet_m5_mw() de app.R, cellule pleine du rapport fige) ; en demi-largeur,
  # mw_boot mesurait 0,375 W - 30 px (324 a 330 px a 960 px de fenetre) et la
  # zone de trace tombait a 64 px, recouverte de 10 px par la legende.
  # Mesures sous Chromium, plotly.js 2.11.1 et 2.25.2, resultats identiques
  # (zone de trace, hauteur x largeur ; entre parentheses, avec sous-titre) :
  # g_boot (420 px de haut, huit entrees, legende de 198 x 162 px) : 301 x 392
  # px a 690 px de large, 301 x 696 px a 1 000 px, 301 x 863 px a 1 170 px (286
  # px de haut) ; mw_boot (mesure a 330 px de haut, quatre entrees, legende de 198 x 86
  # px), pleine largeur : 211 x 392 px a 690 px, 211 x 863 px a 1 170 px,
  # 211 x 841 px dans la cellule du rapport fige (1 148 px) (196 px de haut).
  # Avant, avec l'ancrage au conteneur de 2.25.2 : g_boot 251 px de haut ;
  # mw_boot 161 x 530 px a 690 px et 161 x 1 010 px a 1 170 px.
  # Les mesures de mw_boot ci-dessus datent de sa hauteur de 330 px ; il est
  # depuis a 420 px, comme g_boot (decision du mainteneur), sans nouvelle mesure.
  plotly::layout(p, barmode = "stack",
                 xaxis = if (!is.null(rp) && nrow(rp) && xl_ok) list(range = xl),
                 yaxis2 = list(overlaying = "y", range = c(0, 1), visible = FALSE, fixedrange = TRUE),
                 showlegend = length(niv_reg) > 0L || (!is.null(rp) && nrow(rp) > 0L),
                 legend = .legende_droite(),
                 margin = list(t = .marge_haute(if (length(st)) 60 else 45), b = 60))
}

# Barres libellees par cand$variante, dans l'ordre des lignes de cand (celui du
# tableau des valeurs candidates, #500) : le libelle suit la variante, jamais
# sa position. En plotly, les categories d'un axe sont rangees par ordre
# alphabetique sauf indication : categoryarray fixe l'ordre de cand. Libelles
# replies par .coupe_mots() (ticktext en plotly, saut de ligne en base R), les
# variantes du moteur faisant jusqu'a 36 caracteres pour trois barres.
plot_calibration <- function(cand) {
  etiq <- cand$variante
  lab  <- .num_fr(cand$valeur, "%.4f")
  # Les trois valeurs sont proches : on cadre l'axe avec une marge haute
  # suffisante pour que les etiquettes placees au-dessus des barres restent
  # dans la zone de trace.
  ymax <- max(cand$valeur) * 1.22
  coul <- ifelse(cand$retenu, COUL$trait, COUL$env)
  if (!.plotly_dispo()) {
    .cadre()
    h <- graphics::barplot(cand$valeur, names.arg = .coupe_mots(etiq, 18L, "\n"), col = coul,
                           border = NA, cex.names = 0.8,
                           ylab = "ecart-type", ylim = c(0, ymax),
                           main = "Valeurs candidates")
    graphics::text(h, cand$valeur, labels = lab, pos = 3, cex = 0.95,
                   col = COUL$pt, font = 2)
    return(invisible())
  }
  p <- plotly::plot_ly(x = etiq, y = cand$valeur, type = "bar",
        marker = list(color = coul,
                      line = list(color = COUL$pt, width = 1)),
        text = lab, textposition = "outside",
        # Sans textfont explicite, plotly colore l'etiquette "outside" avec la
        # couleur de la barre : sur les barres bleu pale, elle devient
        # illisible. On force donc une couleur de texte contrastee.
        textfont = list(color = COUL$pt, size = 13),
        cliponaxis = FALSE,
        hovertemplate = "%{x}<br>sigma = %{y:.5f}<extra></extra>")
  p <- plotly::layout(p, separators = .SEPARATEURS_PLOTLY,
        title = .titre_plotly("Valeurs candidates et parametre retenu"),
        xaxis = list(title = "", zeroline = FALSE, gridcolor = "#EEEEEE",
                     categoryorder = "array", categoryarray = etiq,
                     tickmode = "array", tickvals = etiq,
                     ticktext = .coupe_mots(etiq, 18L), tickfont = list(size = 10)),
        yaxis = list(title = "ecart-type", range = c(0, ymax),
                     zeroline = TRUE, gridcolor = "#EEEEEE"),
        uniformtext = list(minsize = 11, mode = "show"),
        paper_bgcolor = COUL$fond, plot_bgcolor = COUL$fond,
        margin = list(t = .marge_haute(55)), showlegend = FALSE)
  p
}

# =============================================================================
#  GRAPHIQUES DE LA METHODE MERZ-WUTHRICH
#  Comme pour la methode lognormale, toutes les quantites proviennent de
#  res$plots_data (calculees par mw_plots_data dans engine.R).
# =============================================================================

.nuage <- function(x, y, titre, xlab, ylab, ligne0 = TRUE, groupes = NULL) {
  if (!is.null(groupes) && length(groupes$x) > 0L)
    return(.nuage_moyennes(x, y, titre, xlab, ylab, ligne0, groupes))
  if (!.plotly_dispo()) {
    .cadre(); plot(x, y, pch = 19, col = COUL$pt, xlab = xlab, ylab = ylab, main = titre)
    if (ligne0) graphics::abline(h = 0, col = COUL$trait, lty = 2)
    return(invisible())
  }
  p <- plotly::plot_ly()
  if (ligne0) p <- plotly::add_lines(p, x = range(x), y = c(0, 0),
        line = list(color = COUL$trait, dash = "dash"), hoverinfo = "skip")
  p <- plotly::add_markers(p, x = x, y = y, marker = list(size = 9, color = COUL$pt),
        hovertemplate = paste0(xlab, " = %{x}<br>", ylab, " = %{y:.3f}<extra></extra>"))
  .mep(p, titre, xlab, ylab)
}

plot_mw_residus_dev <- function(pd) {
  if (is.null(pd$residus_dev)) return(.vide())
  .nuage(pd$residus_dev$j, pd$residus_dev$residu,
         "Residus de Mack par annee de developpement (M2)", "annee de developpement j", "residu") }

# Moyennes des residus par groupe sur les nuages par annee d'accident et par
# annee calendaire (#312, Q-D1-Fm-2 ; legendes et infobulles : texte T-2 de
# la specification Fm, a la lettre). Moyennes et effectifs lus dans
# pd$residus_acc_groupes et pd$residus_cal_groupes (.mw_residus_par_groupe()
# du moteur) : aucun calcul ici. Losange plein COUL$trait, distinct des
# points des residus, trace AVANT eux : un groupe de un ou deux residus, dont
# la moyenne tombe sur un point ou entre deux, laisse ses points visibles
# au-dessus du losange. Ni bande ni repere autour des moyennes
# (specification Fm, par. 1.2). Objet anterieur a #312 (table absente) :
# nuage seul.
.LEGENDE_MOYENNE_ACC <- "moyenne par annee d'accident (n = nombre de residus)"
.LEGENDE_MOYENNE_CAL <- "moyenne par annee calendaire i + j (n = nombre de residus)"
.INFOBULLE_MOYENNE_ACC <- "i = %{x}<br>moyenne = %{y:.3f}<br>n = %{customdata}"
.INFOBULLE_MOYENNE_CAL <- "i + j = %{x}<br>moyenne = %{y:.3f}<br>n = %{customdata}"
# Au-dela de ce nombre de groupes, les effectifs de la marge haute (base R)
# sont ecrits plus petits (I = 15 : quinze groupes sur 395 px).
.NB_GROUPES_EFFECTIF_REDUIT <- 10L
# groupes : list(x, moyenne, n, legende, infobulle). En base R (rapport
# fige), l'effectif de chaque groupe est ecrit seul en marge haute, a
# l'abscisse du groupe, sous le titre, precede de l'intitule "n :" dans la
# marge gauche ; la legende est placee sous l'intitule de l'axe des
# abscisses, hors du trace. par() : comme les autres nuages, .cadre() pose
# mar et les parametres du titre sans les restaurer ; mar et xpd, modifies
# ensuite ici, reviennent en sortie (on.exit()) a leur valeur d'entree :
# celle posee par .cadre() pour mar, celle de l'appelant pour xpd, que
# .cadre() ne touche pas. En plotly, effectif dans l'infobulle
# (customdata), legende horizontale sous le trace.
.nuage_moyennes <- function(x, y, titre, xlab, ylab, ligne0, groupes) {
  if (!.plotly_dispo()) {
    .cadre()
    op <- graphics::par(mar = c(6.2, 4.2, 3, 1), xpd = FALSE)
    on.exit(graphics::par(op))
    plot(x, y, type = "n", xlab = xlab, ylab = ylab, main = titre)
    if (ligne0) graphics::abline(h = 0, col = COUL$trait, lty = 2)
    graphics::points(groupes$x, groupes$moyenne, pch = 23, cex = 1.5,
                     col = COUL$trait, bg = COUL$trait)
    graphics::points(x, y, pch = 19, col = COUL$pt)
    cex_n <- if (length(groupes$x) > .NB_GROUPES_EFFECTIF_REDUIT) 0.6 else 0.7
    graphics::mtext(as.character(groupes$n), side = 3, at = groupes$x, line = 0.2,
                    cex = cex_n, col = COUL$trait)
    graphics::mtext("n :", side = 3, at = graphics::par("usr")[1], adj = 1, line = 0.2,
                    cex = cex_n, col = COUL$trait)
    # Legende sous l'intitule de l'axe x (ligne 3 de la marge basse) : bord
    # haut a 4,2 lignes sous le bas de la zone de trace.
    y_leg <- graphics::grconvertY(graphics::grconvertY(graphics::par("usr")[3], "user", "inches") -
                                    4.2 * graphics::par("csi"), "inches", "user")
    graphics::par(xpd = NA)
    graphics::legend(graphics::par("usr")[1], y_leg, xjust = 0, yjust = 1, bty = "n",
                     cex = 0.75, legend = groupes$legende, pch = 23,
                     col = COUL$trait, pt.bg = COUL$trait)
    return(invisible())
  }
  p <- plotly::plot_ly()
  if (ligne0) p <- plotly::add_lines(p, x = range(x), y = c(0, 0), showlegend = FALSE,
        line = list(color = COUL$trait, dash = "dash"), hoverinfo = "skip")
  # Trace des moyennes avant celle des residus (ordre de dessin de plotly) :
  # les residus restent visibles au-dessus des losanges.
  p <- plotly::add_markers(p, x = groupes$x, y = groupes$moyenne, customdata = groupes$n,
        name = groupes$legende,
        marker = list(size = 12, symbol = "diamond", color = COUL$trait),
        hovertemplate = paste0(groupes$infobulle, "<extra></extra>"))
  p <- plotly::add_markers(p, x = x, y = y, showlegend = FALSE,
        marker = list(size = 9, color = COUL$pt),
        hovertemplate = paste0(xlab, " = %{x}<br>", ylab, " = %{y:.3f}<extra></extra>"))
  p <- .mep(p, titre, xlab, ylab)
  plotly::layout(p, showlegend = TRUE,
                 legend = list(orientation = "h", x = 0, xanchor = "left", y = -0.25,
                               yanchor = "top", font = list(size = 10)),
                 margin = list(t = .marge_haute(45), b = 80))
}
# Groupes lus dans une table de plots_data (colonne de cle, n, moyenne) ;
# NULL si la table est absente.
.groupes_nuage <- function(d, cle, legende, infobulle) {
  if (is.null(d)) return(NULL)
  list(x = d[[cle]], moyenne = d$moyenne, n = d$n, legende = legende, infobulle = infobulle)
}

plot_mw_residus_acc <- function(pd) {
  if (is.null(pd$residus_acc)) return(.vide())
  .nuage(pd$residus_acc$i, pd$residus_acc$residu,
         "Residus de Mack par annee d'accident (M3)", "annee d'accident i", "residu",
         groupes = .groupes_nuage(pd$residus_acc_groupes, "i",
                                  .LEGENDE_MOYENNE_ACC, .INFOBULLE_MOYENNE_ACC)) }

plot_mw_residus_cal <- function(pd) {
  if (is.null(pd$residus_cal)) return(.vide())
  .nuage(pd$residus_cal$calendrier, pd$residus_cal$residu,
         "Residus de Mack par annee calendaire (M3)", "annee calendaire i + j", "residu",
         groupes = .groupes_nuage(pd$residus_cal_groupes, "calendrier",
                                  .LEGENDE_MOYENNE_CAL, .INFOBULLE_MOYENNE_CAL)) }

plot_mw_residus_C <- function(pd) {
  if (is.null(pd$residus_C)) return(.vide())
  .nuage(pd$residus_C$C, pd$residus_C$residu,
         "Residus de Mack vs cumul C(i,j) (M1 et M2)", "C(i,j)", "residu") }

# QQ-plot des residus de Mack redresses par le levier (#311, decisions
# Q-D1-Fm-4 et Q-D1-Fm-5, option (c) : ni enveloppe ni tirage). Points et
# droite de reference lus dans plots_data : pd$qqnorm (theorique, empirique =
# r / sqrt(1 - h), mw_residus_redresses() du moteur) et pd$qqline (ordonnee,
# pente ; y = x, posee par mw_plots_data()) ; aucun calcul ici, aucun
# stats::. Meme droite dans les deux rendus, pleine, epaisseur 2, COUL$trait,
# comme plot_qqnorm() du module lognormal (base R : abline() ; plotly :
# add_lines()). Titre, axes et note : texte T-3 de la specification Fm, a la
# lettre ; le titre est affiche sur deux lignes, coupees avant
# "(M5, diagnostic)" (.TITRE_MW_QQ_LIGNES), et la note sur trois lignes
# coupees aux limites de proposition (.NOTE_MW_QQ_LIGNES) ; jointes par une
# espace, les lignes redonnent T-3. Note sous le titre en base R, en
# sous-titre en plotly.
# Objet sans qqline (resultat d'une version anterieure du moteur, avant
# #311) : son qqnorm porte les residus bruts, que le titre, l'axe et la
# droite y = x de T-3 designeraient a tort ; .vide() avec un message qui
# invite a relancer les calculs.
.TITRE_MW_QQ_LIGNES <- c("QQ-plot des residus de Mack redresses par le levier", "(M5, diagnostic)")
.TITRE_MW_QQ <- paste(.TITRE_MW_QQ_LIGNES, collapse = " ")
.AXE_X_MW_QQ <- "quantiles theoriques N(0,1)"
.AXE_Y_MW_QQ <- "r / sqrt(1 - h)"
.NOTE_MW_QQ_LIGNES <- c("droite y = x : variance unitaire a sigma_j connu ;",
                        "|r / sqrt(1 - h)| <= sqrt(n_j - 1), donc points extremes attendus",
                        "en deca de la droite, meme sous le modele")
.NOTE_MW_QQ <- paste(.NOTE_MW_QQ_LIGNES, collapse = " ")
.VIDE_MW_QQ <- "QQ-plot non disponible : resultat produit par une version anterieure du moteur (relancer les calculs)"
plot_mw_qq <- function(pd) {
  # Message coupe en trois lignes, apres "disponible :" et avant
  # "(relancer" : sur une ligne, il deborde d'un PNG de 560 px en base R, et
  # sur deux lignes encore d'un PNG de 395 px (rendus relus ; constat C1
  # d'app-review, revue finale) ; saut de ligne "\n" en base R, "<br>" en
  # plotly.
  if (is.null(pd$qqnorm) || is.null(pd$qqline)) {
    saut <- if (.plotly_dispo()) "<br>" else "\n"
    msg <- sub("disponible : ", paste0("disponible :", saut), .VIDE_MW_QQ, fixed = TRUE)
    return(.vide(sub(" (relancer", paste0(saut, "(relancer"), msg, fixed = TRUE)))
  }
  d <- pd$qqnorm; a <- pd$qqline[["ordonnee"]]; b <- pd$qqline[["pente"]]
  note <- .NOTE_MW_QQ_LIGNES
  if (!.plotly_dispo()) {
    .cadre()
    op <- graphics::par(mar = c(4.2, 4.2, 5.6, 1))
    on.exit(graphics::par(op))
    # las = 1 : graduations de l'axe des ordonnees horizontales. Verticales,
    # elles se chevauchent a 330 px de haut (marge haute de 5,6 lignes) et
    # R en omet, dont l'origine "0.0" (constat C2 d'app-review, revue
    # finale, rendus relus a 395 et 560 x 330 px).
    plot(d$theorique, d$empirique, pch = 19, col = COUL$pt, las = 1,
         xlab = .AXE_X_MW_QQ, ylab = .AXE_Y_MW_QQ, main = "")
    graphics::title(main = .TITRE_MW_QQ_LIGNES[1], line = 3.9)
    graphics::title(main = .TITRE_MW_QQ_LIGNES[2], line = 2.8)
    for (k in seq_along(note))
      graphics::mtext(note[k], side = 3, line = 0.2 + 0.75 * (length(note) - k),
                      cex = 0.7, col = COUL$ref_texte)
    graphics::abline(a, b, col = COUL$trait, lwd = 2)
    return(invisible())
  }
  p <- plotly::plot_ly()
  p <- plotly::add_lines(p, x = range(d$theorique), y = a + b * range(d$theorique),
        line = list(color = COUL$trait, width = 2), hoverinfo = "skip")
  p <- plotly::add_markers(p, x = d$theorique, y = d$empirique,
        marker = list(size = 8, color = COUL$pt),
        hovertemplate = "theorique = %{x:.3f}<br>observe = %{y:.3f}<extra></extra>")
  titre <- paste0(paste(.TITRE_MW_QQ_LIGNES, collapse = "<br>"), "<br><sup>",
                  paste(note, collapse = "<br>"), "</sup>")
  p <- .mep(p, titre, .AXE_X_MW_QQ, .AXE_Y_MW_QQ)
  plotly::layout(p, margin = list(t = .marge_haute(115)))
}

# Facteurs f_j (panneau du haut) et ecarts-types sigma_j de Mack (panneau du
# bas, meme axe j ; #310, Q-D1-Fm-9, forme en panneaux retenue par
# app-review) : f et sigma sont lus dans pd$facteurs (sigma =
# racine(sigma2_j) de mw_ajuster(), posee par mw_plots_data()). Le point
# j = J - 1, dont sigma est fixe par la regle de minimum de D(5)(d)(ii) et non
# estime, est designe par la colonne logique sigma_regle_minimum du moteur et
# trace a part (losange COUL$regle, couleur distincte de la reference f = 1 du
# panneau du haut), avec la legende T-5 de la specification Fm ; les sigma_j
# estimes sont relies entre eux, sans le relier. Axe des sigma_j lineaire
# depuis 0 (sigma_j peut valoir 0). Legende hors du trace, sous le panneau du
# bas. Colonne absente (resultat anterieur a #310) : serie legendee
# "sigma_j", aucun point distingue.
# Trapeze I > J (#567, etape 6 de S6, forme (ii) de Q-A1) : la colonne
# logique sigma_residus_direct du moteur, posee par la geometrie, designe le
# j = J - 1 ou l'estimateur direct de sigma_(J-1) (pd$facteurs$sigma_residus)
# reduit les residus ; il y est trace en second point (losange creux,
# meme couleur que le losange plein de la regle), compris dans l'axe des
# sigma_j, et les deux points J - 1 sont legendes par les libelles d'usage du
# moteur (pd$usage_sigma, noms sigma et sigma_residus), lus tels quels. Sans
# drapeau TRUE (carre), sans les colonnes (resultat anterieur a #567) ou sans
# pd$usage_sigma : aucun second point, legende T-5 inchangee.
.LEGENDE_SIGMA_REGLE <- "sigma_(J-1) fixe par la regle de minimum (annexe XVII, D(5)(d)(ii)), non estime"
# Legende plotly coupee en deux lignes apres "regle de minimum" : sur une
# ligne, elle est tronquee sous environ 395 px de large (constat
# d'app-review sur #310, non remesure ici, plotly absent) ; position de la
# legende : voir plot_mw_facteurs().
.LEGENDE_SIGMA_REGLE_PLOTLY <- sub("regle de minimum ", "regle de minimum<br>",
                                   .LEGENDE_SIGMA_REGLE, fixed = TRUE)
plot_mw_facteurs <- function(pd) {
  if (is.null(pd$facteurs)) return(.vide())
  d <- pd$facteurs
  regle <- if (is.null(d$sigma_regle_minimum)) rep(FALSE, nrow(d))
           else d$sigma_regle_minimum %in% TRUE
  marque <- any(regle)
  # [[ ]] et non $ : un data.frame complete partiellement les noms par $, et
  # d$sigma_residus rendrait sigma_residus_direct si seule cette colonne
  # existait.
  direct <- if (is.null(d[["sigma_residus"]]) || is.null(d[["sigma_residus_direct"]]) ||
                is.null(pd$usage_sigma)) rep(FALSE, nrow(d))
            else d[["sigma_residus_direct"]] %in% TRUE
  deux <- any(direct)
  # Libelles des points J - 1 : usage lu dans le moteur si un second point
  # est trace, T-5 sinon (rendu d'un carre inchange).
  leg_regle <- if (deux) unname(pd$usage_sigma[["sigma"]]) else .LEGENDE_SIGMA_REGLE
  leg_direct <- if (deux) unname(pd$usage_sigma[["sigma_residus"]])
  nom_sigma <- if (marque) "sigma_j estime" else "sigma_j"
  titre <- "Facteurs chain-ladder f_j et ecarts-types sigma_j (M6)"
  # Titre plotly sur deux lignes : sur une ligne, il debordait de la figure a
  # 330 px de large (#500).
  titre_plotly <- .titre_sup("Facteurs chain-ladder f_j", "et ecarts-types sigma_j (M6)")
  xlab <- "annee de developpement j"
  smax <- suppressWarnings(max(c(d$sigma, d[["sigma_residus"]][direct]), na.rm = TRUE))
  if (!is.finite(smax) || smax <= 0) smax <- 1
  ylim_sigma <- c(0, 1.05 * smax)
  if (!.plotly_dispo()) {
    # xpd figure ici pour que on.exit() restaure aussi celui de l'appelant
    # (la legende est tracee sous xpd = NA).
    op <- graphics::par(mfrow = c(2, 1), oma = c(4.2, 0, 1.6, 0), mar = c(0.5, 4.2, 0.5, 1),
                        mgp = c(2.4, 0.7, 0), bg = COUL$fond, xpd = FALSE)
    on.exit(graphics::par(op))
    # ylim inclut 1 : sans cela, l'axe ne couvre que l'etendue des f_j
    # elargie de 4 % de part et d'autre (yaxs = "r") et la reference f = 1
    # n'est pas tracee quand tous les f_j sont assez au-dessus de 1
    # (app-review, reserve sur #310, jointe a #311).
    # Axe j gradue aux seules annees de developpement d$j, entieres, dans les
    # deux panneaux (graduations sans libelle en haut) : par defaut, R
    # gradue par 0,5 un axe court (triangle 5 x 5, J = 4 ; constat C3
    # d'app-review, revue finale).
    plot(d$j, d$f, type = "b", pch = 19, col = COUL$pt, xaxt = "n", xlab = "", ylab = "f_j",
         ylim = range(c(d$f, 1), finite = TRUE))
    graphics::axis(1, at = d$j, labels = FALSE)
    graphics::abline(h = 1, col = COUL$trait, lty = 2)
    graphics::par(mar = c(1.6, 4.2, 0.5, 1))
    plot(d$j[!regle], d$sigma[!regle], type = "b", pch = 1, lty = 3, col = COUL$ref_texte,
         xlim = range(d$j), ylim = ylim_sigma, xaxt = "n", xlab = "", ylab = "sigma_j")
    graphics::axis(1, at = d$j)
    if (marque)
      graphics::points(d$j[regle], d$sigma[regle], pch = 23, cex = 1.4,
                       col = COUL$regle, bg = COUL$regle)
    if (deux)
      graphics::points(d$j[direct], d[["sigma_residus"]][direct], pch = 5, cex = 1.4,
                       col = COUL$regle, lwd = 1.5)
    graphics::mtext(titre, side = 3, outer = TRUE, line = 0.3, col = COUL$pt)
    graphics::mtext(xlab, side = 1, outer = TRUE, line = 0.2)
    # Legende dans la marge externe basse, sous l'intitule de l'axe j : son
    # bord haut est 1,3 ligne sous le bas de la zone interne (omd[3], en
    # coordonnees du peripherique normalisees).
    haut_leg <- graphics::par("omd")[3] - 1.3 * graphics::par("csi") / graphics::par("din")[2]
    graphics::par(xpd = NA)
    graphics::legend(graphics::grconvertX(0.01, "ndc", "user"),
                     graphics::grconvertY(haut_leg, "ndc", "user"),
                     xjust = 0, yjust = 1, bty = "n", cex = 0.7,
                     legend = c(nom_sigma, if (marque) leg_regle, if (deux) leg_direct),
                     pch = c(1, if (marque) 23, if (deux) 5),
                     lty = c(3, if (marque) NA, if (deux) NA),
                     col = c(COUL$ref_texte, if (marque) COUL$regle, if (deux) COUL$regle),
                     pt.bg = c(NA, if (marque) COUL$regle, if (deux) NA))
    return(invisible())
  }
  axe <- function(titre_axe, ...) list(title = titre_axe, zeroline = FALSE, gridcolor = "#EEEEEE", ...)
  ph <- plotly::plot_ly()
  ph <- plotly::add_lines(ph, x = range(d$j), y = c(1, 1), showlegend = FALSE,
         line = list(color = COUL$trait, dash = "dash"), hoverinfo = "skip")
  ph <- plotly::add_trace(ph, x = d$j, y = d$f, type = "scatter", mode = "lines+markers",
         name = "f_j", showlegend = FALSE,
         line = list(color = COUL$pt), marker = list(size = 9, color = COUL$pt),
         hovertemplate = "j = %{x}<br>f = %{y:.5f}<extra></extra>")
  ph <- plotly::layout(ph, yaxis = axe("f_j"))
  pb <- plotly::plot_ly()
  pb <- plotly::add_trace(pb, x = d$j[!regle], y = d$sigma[!regle], type = "scatter",
         mode = "lines+markers", name = nom_sigma,
         line = list(color = COUL$ref_texte, dash = "dot"),
         marker = list(size = 8, color = COUL$fond, line = list(color = COUL$ref_texte, width = 1.5)),
         hovertemplate = "j = %{x}<br>sigma = %{y:.5f}<extra></extra>")
  # Libelles d'usage (#567) coupes au premier " : " (textes (t3) de T0), T-5
  # apres "regle de minimum".
  if (marque)
    pb <- plotly::add_trace(pb, x = d$j[regle], y = d$sigma[regle], type = "scatter",
           mode = "markers",
           name = if (deux) sub(" : ", "<br>", leg_regle, fixed = TRUE) else .LEGENDE_SIGMA_REGLE_PLOTLY,
           marker = list(size = 11, symbol = "diamond", color = COUL$regle),
           hovertemplate = "j = %{x}<br>sigma = %{y:.5f}<br>fixe par la regle de minimum<extra></extra>")
  if (deux)
    pb <- plotly::add_trace(pb, x = d$j[direct], y = d[["sigma_residus"]][direct], type = "scatter",
           mode = "markers", name = sub(" : ", "<br>", leg_direct, fixed = TRUE),
           marker = list(size = 11, symbol = "diamond-open", color = COUL$regle,
                         line = list(color = COUL$regle, width = 1.5)),
           hovertemplate = "j = %{x}<br>sigma = %{y:.5f}<br>estime directement<extra></extra>")
  pb <- plotly::layout(pb, xaxis = axe(xlab), yaxis = axe("sigma_j", range = ylim_sigma))
  p <- plotly::subplot(ph, pb, nrows = 2, shareX = TRUE, titleX = TRUE, titleY = TRUE,
                       margin = 0.03)
  # Haut de la legende sous le titre de l'axe j. plotly.js agrandit la marge
  # basse pour loger la legende (la marge b = 80 n'est qu'un minimum), et le
  # decalage y, fraction de la zone de trace, diminue avec elle. Legende
  # verticale dans les deux cas : sa hauteur ne depend pas de la largeur.
  # Horizontale, ses entrees changeaient de rangee avec la largeur et elle
  # recouvrait le titre de l'axe j (trapeze : 1 366 a 1 920 px ; carre, a
  # y = -0,30 : 7 px des l'ouverture du rapport a 584 px, 16 px a 458 px,
  # #736). Trois entrees (trapeze, #567), dont deux sur deux lignes : y = -0,55.
  # Deux entrees (carre) : y = -0,45 (mesure sous Chromium, plotly.js 2.11.1 et
  # 2.28.0, figure de 330 px de haut, largeurs 328 a 584 px : 4 px sous le
  # titre de l'axe, deux panneaux de 61 px ; a y = -0,35, 6 px de
  # recouvrement).
  plotly::layout(p, separators = .SEPARATEURS_PLOTLY,
                 title = .titre_plotly(titre_plotly),
                 showlegend = TRUE,
                 legend = list(orientation = "v", x = 0, xanchor = "left",
                               y = if (deux) -0.55 else -0.45,
                               yanchor = "top", font = list(size = 10)),
                 paper_bgcolor = COUL$fond, plot_bgcolor = COUL$fond,
                 margin = list(t = .marge_sous_titre(1L), b = 80))
}

plot_mw_reserve <- function(pd) {
  if (is.null(pd$reserve_par_annee)) return(.vide())
  d <- pd$reserve_par_annee
  if (!.plotly_dispo()) {
    .cadre(); graphics::barplot(d$reserve, names.arg = d$i, col = COUL$env, border = NA,
                                xlab = "annee d'accident", ylab = "reserve",
                                main = "Reserve par annee d'accident"); return(invisible())
  }
  p <- plotly::plot_ly(x = d$i, y = d$reserve, type = "bar",
        marker = list(color = COUL$env, line = list(color = COUL$pt, width = 1)),
        hovertemplate = "annee %{x}<br>reserve = %{y:,.0f}<extra></extra>")
  .mep(p, "Reserve par annee d'accident", "annee d'accident i", "reserve")
}

# =============================================================================
#  GRAPHIQUES D'INFLUENCE ET DE LEVIER
#  Toutes les quantites (leviers, distances de Cook, contours, DFBETA, ecarts
#  jackknife) sont calculees dans engine.R et seulement representees ici.
# =============================================================================

# Renvoie TRUE si la table d'influence est celle de la methode lognormale.
# Les deux methodes exposent un champ `influence`, mais de colonnes distinctes :
# residu_std / cook / levier pour la regression, i / j / dfbeta pour le
# triangle. Les fonctions ci-dessous verifient donc explicitement la structure
# recue plutot que de supposer la methode.
.influence_ln <- function(pd)
  !is.null(pd$influence) && all(c("residu_std", "cook", "levier", "repere_cook") %in%
                                names(pd$influence))
.influence_mw <- function(pd)
  !is.null(pd$influence) && all(c("dfbeta_relatif", "levier", "residu") %in%
                                names(pd$influence))
# Graphique vide, renvoye lorsqu'une quantite n'est pas disponible pour la
# methode courante. Le type de trace est specifie explicitement : sans cela,
# plotly tente de l'inferer et emet un avertissement a chaque rendu.
# Message mis a la ligne (R33, constat C1 d'app-review) : sur une ligne, un
# message de plus d'une centaine de caracteres deborde de la colonne plotly
# (texte a 12 px sans retour) et du PNG de 560 px du rapport fige en base R
# (debut et fin coupes). strwrap() a `largeur` caracteres, puis "<br>" pour
# plotly et "\n" pour la base R. Un message que l'appelant a deja coupe
# (saut "\n" ou "<br>", par ex. plot_mw_qq()) est rendu tel quel.
# Entree non scalaire : longueur > 1 jointe par une espace (elements NA
# ecartes) ; vide (character(0), NULL), NA seul ou chaine vide : message par
# defaut de .vide(), jamais d'erreur.
.VIDE_MESSAGE_DEFAUT <- "Graphique non disponible pour cette methode"
.vide_message <- function(message, largeur = 48L, saut = "\n") {
  message <- as.character(message)
  message <- message[!is.na(message)]
  message <- if (length(message)) paste(message, collapse = " ") else ""
  if (!nzchar(message)) message <- .VIDE_MESSAGE_DEFAUT
  if (grepl("\n", message, fixed = TRUE) || grepl("<br>", message, fixed = TRUE))
    return(message)
  paste(strwrap(message, width = largeur), collapse = saut)
}
.vide <- function(message = .VIDE_MESSAGE_DEFAUT) {
  if (.plotly_dispo()) {
    p <- plotly::plotly_empty(type = "scatter", mode = "markers")
    return(plotly::layout(p,
      xaxis = list(visible = FALSE), yaxis = list(visible = FALSE),
      paper_bgcolor = COUL$fond, plot_bgcolor = COUL$fond,
      annotations = list(list(text = .vide_message(message, saut = "<br>"),
                              showarrow = FALSE,
                              xref = "paper", yref = "paper", x = 0.5, y = 0.5,
                              font = list(size = 12, color = COUL$ref)))))
  }
  .cadre(); plot.new()
  graphics::text(0.5, 0.5, .vide_message(message), col = COUL$ref, cex = 0.95)
  invisible()
}

# --- Methode lognormale : residus standardises vs levier -------------------
# Equivalent du 5e graphique de plot.lm : les courbes en pointilles sont les
# iso-distances de Cook, une observation situee au-dela etant influente.
plot_influence_levier <- function(pd) {
  if (!.influence_ln(pd)) return(.vide())
  # Residus standardises ou distances de Cook non finis (#153) : motif pose
  # par le moteur (engine_plots_data()), lu tel quel.
  if (!is.null(pd$influence_motif)) return(.vide(pd$influence_motif))
  d <- pd$influence; cc <- pd$contours_cook
  lim <- range(c(d$residu_std, -d$residu_std, 2.5, -2.5))
  if (!.plotly_dispo()) {
    .cadre()
    plot(d$levier, d$residu_std, pch = 19, col = ifelse(d$influent, COUL$trait, COUL$pt),
         xlim = c(0, max(d$levier, d$repere_levier[1]) * 1.15), ylim = lim,
         xlab = "levier h_t", ylab = "residu standardise",
         main = "Residus vs levier (iso-distances de Cook)")
    for (n in unique(cc$niveau)) for (sg in c("+", "-")) {
      k <- cc[cc$niveau == n & cc$signe == sg, ]
      graphics::lines(k$levier, k$residu, lty = 3, col = COUL$ref)
    }
    graphics::abline(h = 0, col = COUL$ref, lty = 2)
    graphics::abline(v = d$repere_levier[1], col = COUL$trait, lty = 2)
    graphics::text(d$levier, d$residu_std, labels = d$t, pos = 3, cex = 0.8)
    return(invisible())
  }
  p <- plotly::plot_ly()
  for (n in unique(cc$niveau)) for (sg in c("+", "-")) {
    k <- cc[cc$niveau == n & cc$signe == sg, ]
    k <- k[k$residu >= lim[1] & k$residu <= lim[2], ]
    if (nrow(k) > 1)
      p <- plotly::add_lines(p, x = k$levier, y = k$residu,
            line = list(color = COUL$ref, dash = "dot", width = 1),
            hovertemplate = paste0("Cook = ", .num_fr(n, digits = 15), "<extra></extra>"))
  }
  p <- plotly::add_lines(p, x = c(0, max(d$levier) * 1.15), y = c(0, 0),
        line = list(color = COUL$ref, dash = "dash"), hoverinfo = "skip")
  p <- plotly::add_lines(p, x = rep(d$repere_levier[1], 2), y = lim,
        line = list(color = COUL$trait, dash = "dash"),
        hovertemplate = "repere de levier 2k/T<extra></extra>")
  p <- plotly::add_markers(p, x = d$levier, y = d$residu_std,
        text = paste("annee", d$t),
        marker = list(size = 11, color = ifelse(d$influent, COUL$trait, COUL$pt)),
        hovertemplate = paste0("%{text}<br>levier = %{x:.4f}",
                               "<br>residu std = %{y:.3f}<extra></extra>"))
  p <- plotly::layout(p, yaxis = list(range = lim))
  # Titre sur deux lignes : sur une ligne, il debordait a 330 px de large (#500).
  p <- .mep(p, .titre_sup("Residus standardises vs levier", "(iso-distances de Cook)"),
            "levier h_t", "residu standardise")
  plotly::layout(p, margin = list(t = .marge_sous_titre(1L)))
}

# --- Methode lognormale : distance de Cook par annee ------------------------
plot_influence_cook <- function(pd) {
  if (!.influence_ln(pd)) return(.vide())
  if (!is.null(pd$influence_motif)) return(.vide(pd$influence_motif))
  d <- pd$influence
  if (!.plotly_dispo()) {
    .cadre()
    graphics::barplot(d$cook, names.arg = d$t, border = NA,
                      col = ifelse(d$influent, COUL$trait, COUL$env),
                      xlab = "annee t", ylab = "distance de Cook",
                      main = "Distance de Cook par annee")
    graphics::abline(h = d$repere_cook[1], col = COUL$trait, lty = 2)
    return(invisible())
  }
  p <- plotly::plot_ly(x = d$t, y = d$cook, type = "bar",
        marker = list(color = ifelse(d$influent, COUL$trait, COUL$env),
                      line = list(color = COUL$pt, width = 1)),
        hovertemplate = "annee %{x}<br>Cook = %{y:.4f}<extra></extra>")
  # inherit = FALSE : sans cela, la ligne de repere herite des marqueurs du
  # trace barre (un rond a chaque extremite), comme dans plot_mw_dfbeta().
  p <- plotly::add_lines(p, x = range(d$t), y = rep(d$repere_cook[1], 2),
        line = list(color = COUL$trait, dash = "dash"),
        hovertemplate = "repere 4/T<extra></extra>", inherit = FALSE)
  .mep(p, "Distance de Cook par annee (repere 4/T)", "annee t", "distance de Cook")
}

# --- Methode lognormale : influence sur le parametre final ------------------
# Mesure la plus directement interpretable pour le dossier : de combien
# sigma_USP se deplace si l'annee t est retiree (jackknife).
# Couleur de repere : booleen fort_ecart_sigma, calcule par le moteur
# (engine_influence(), repere REPERE_INFLUENCE_SIGMA ; issue #33).
# Annees non evaluables du jackknife, lues dans la colonne non_evaluable de la
# table d'influence, posee par le moteur (engine_influence(), meme critere que
# jack_non_evaluables de run_engine(), #224 ; #404). Lecture seulement, aucun
# test de finitude ici ; resultat anterieur a #404 (colonne absente) : aucune
# annee reperee.
.jack_non_evaluables <- function(d) d$t[d$non_evaluable %in% TRUE]
plot_influence_sigma <- function(pd) {
  if (!.influence_ln(pd)) return(.vide())
  d <- pd$influence
  if (is.null(d$ecart_sigma) || is.null(d$fort_ecart_sigma)) return(.vide())
  # Jackknife entierement non evaluable (#328, #224, #329) : aucune barre a
  # tracer, message fixe en coherence avec le detail de la ligne jackknife.
  # Annee non evaluable seule : sa barre reste absente (hauteur NA), couleur
  # neutre (fort_ecart_sigma y vaut NA) ; lecture telle quelle, aucun calcul.
  # Garde aussi sur ce que trace barplot : aucun ecart_sigma fini. Annees
  # evaluables sans ecart fini (sigma_USP nul, non fini ou trop petit, ligne jackknife du
  # moteur : ecart relatif non fini, #405) : message distinct, aligne sur le
  # moteur.
  if (length(.jack_non_evaluables(d)) == length(d$t))
    return(.vide("Aucune annee evaluable : influence sur sigma_USP non mesuree"))
  if (!any(is.finite(d$ecart_sigma)))
    return(.vide("sigma_USP nul, non fini ou trop petit : ecart relatif non fini, influence non mesuree"))
  v <- 100 * d$ecart_sigma
  coul <- ifelse(d$fort_ecart_sigma %in% TRUE, COUL$trait, COUL$env)
  if (!.plotly_dispo()) {
    .cadre()
    graphics::barplot(v, names.arg = d$t, border = NA,
                      col = coul,
                      xlab = "annee retiree", ylab = "ecart sur sigma_USP (%)",
                      main = "Influence du retrait d'une annee sur sigma_USP")
    graphics::abline(h = 0, col = COUL$pt)
    return(invisible())
  }
  p <- plotly::plot_ly(x = d$t, y = v, type = "bar",
        marker = list(color = coul,
                      line = list(color = COUL$pt, width = 1)),
        hovertemplate = "sans l'annee %{x}<br>ecart = %{y:+.2f} %<extra></extra>")
  # inherit = FALSE : comme dans plot_influence_cook().
  p <- plotly::add_lines(p, x = range(d$t), y = c(0, 0),
        line = list(color = COUL$pt), hoverinfo = "skip", inherit = FALSE)
  # Titre sur deux lignes : sur une ligne, il debordait a 330 px de large (#500).
  p <- .mep(p, .titre_sup("Influence du retrait d'une annee", "sur sigma_USP (jackknife)"),
            "annee retiree", "ecart relatif (%)")
  plotly::layout(p, margin = list(t = .marge_sous_titre(1L)))
}

# --- Merz-Wuthrich : levier des cellules du triangle -----------------------
plot_mw_levier <- function(pd) {
  if (!.influence_mw(pd)) return(.vide())
  d <- pd$influence
  if (!.plotly_dispo()) {
    .cadre()
    plot(d$levier, d$residu, pch = 19, col = ifelse(d$fort_levier, COUL$trait, COUL$pt),
         xlab = "levier dans f_j", ylab = "residu de Mack",
         main = "Residus vs levier des cellules")
    graphics::abline(h = 0, col = COUL$ref, lty = 2)
    return(invisible())
  }
  p <- plotly::plot_ly()
  p <- plotly::add_lines(p, x = range(d$levier), y = c(0, 0),
        line = list(color = COUL$ref, dash = "dash"), hoverinfo = "skip")
  p <- plotly::add_markers(p, x = d$levier, y = d$residu,
        text = paste0("i = ", d$i, ", j = ", d$j),
        marker = list(size = 10, color = ifelse(d$fort_levier, COUL$trait, COUL$pt)),
        hovertemplate = paste0("%{text}<br>levier = %{x:.4f}",
                               "<br>residu = %{y:.3f}<extra></extra>"))
  .mep(p, "Residus de Mack vs levier de la cellule dans f_j",
       "levier h(i,j) = C(i,j) / S_j", "residu standardise")
}

# --- Merz-Wuthrich : DFBETAS sur les facteurs de developpement -------------
# Valeurs (dfbetas), reperes de lecture (repere_dfbetas = c/sqrt(n_j)) et
# couleur (fort_dfbetas) calcules par le moteur (mw_influence(), repere
# REPERE_DFBETAS_MW ; issues #33, #89). Les reperes sont traces par colonne j
# (escalier), pour les seules colonnes ayant au moins un DFBETAS defini ; les
# cellules sans DFBETAS (NA : n_j = 2, colonne degeneree ou sigma2_j nul,
# DFBETAS non borne) ne sont pas tracees.
# Libelle du repere c/sqrt(n_j) : c est lu dans la constante du moteur
# REPERE_DFBETAS_MW (engine.R est source avant ce fichier) ; a defaut, le
# libelle reste litteral (c/sqrt(n_j)), sans aucun calcul.
.libelle_repere_dfbetas <- function() {
  c0 <- get0("REPERE_DFBETAS_MW", mode = "numeric", ifnotfound = NULL)
  paste0(if (is.null(c0)) "c" else .num_fr_defaut(signif(c0, 6)), "/&radic;n_j")
}
plot_mw_dfbeta <- function(pd) {
  if (!.influence_mw(pd) || is.null(pd$influence$fort_dfbetas)) return(.vide())
  d <- pd$influence
  if (all(is.na(d$dfbetas))) return(.vide("DFBETAS non definis pour ce triangle"))
  x <- seq_len(nrow(d)); v <- d$dfbetas; ok <- !is.na(v)
  etiq <- paste0("(", d$i, ",", d$j, ")")
  lib <- sub("&radic;n_j", "sqrt(n_j)", .libelle_repere_dfbetas(), fixed = TRUE)
  # Escalier des reperes : un palier par colonne j ayant au moins un DFBETAS
  # defini, de la premiere a la derniere cellule de la colonne (+/- 0,5),
  # interrompu entre colonnes.
  jr <- unique(d$j[ok])
  pal <- lapply(split(x, d$j)[as.character(jr)], function(k)
    c(min(k) - 0.5, max(k) + 0.5, NA))
  xr <- unlist(pal, use.names = FALSE)
  rr <- unlist(lapply(split(d$repere_dfbetas, d$j)[as.character(jr)],
                      function(r) c(r[1], r[1], NA)), use.names = FALSE)
  if (!.plotly_dispo()) {
    .cadre()
    plot(x[ok], v[ok], type = "h", col = ifelse(d$fort_dfbetas[ok], COUL$trait, COUL$pt),
         lwd = 2, xlab = "cellule (i, j)", ylab = "DFBETAS",
         xlim = range(xr, na.rm = TRUE),
         ylim = range(c(v[ok], rr, -rr), na.rm = TRUE),
         main = "Influence de chaque cellule sur f_j (DFBETAS)")
    graphics::abline(h = 0, col = COUL$ref)
    graphics::lines(xr, rr, col = COUL$ref, lty = 2)
    graphics::lines(xr, -rr, col = COUL$ref, lty = 2)
    return(invisible())
  }
  info <- sprintf("cellule %s<br>DFBETAS = %s (repere +/- %s ; f_j - f_j sans la cellule)<br>variation de f_j au retrait de la cellule = %s %%",
                  etiq, .num_fr(v, "%+.3f"), .num_fr(d$repere_dfbetas, "%.3f"),
                  .num_fr(100 * d$dfbeta_relatif, "%+.3f"))
  p <- plotly::plot_ly(x = x[ok], y = v[ok], type = "bar",
        text = info[ok], textposition = "none",
        marker = list(color = ifelse(d$fort_dfbetas[ok], COUL$trait, COUL$env),
                      line = list(color = COUL$pt, width = 1)),
        hovertemplate = "%{text}<extra></extra>")
  # inherit = FALSE : sans cela, les traces de repere heriteraient de
  # l'attribut `text` du trace barre (une etiquette par cellule), de longueur
  # differente, ce que plotly refuse de recycler.
  p <- plotly::add_lines(p, x = range(xr, na.rm = TRUE), y = c(0, 0),
        line = list(color = COUL$pt), hoverinfo = "skip", inherit = FALSE)
  p <- plotly::add_lines(p, x = xr, y = rr, line = list(color = COUL$ref, dash = "dash"),
        connectgaps = FALSE, hoverinfo = "skip", inherit = FALSE)
  p <- plotly::add_lines(p, x = xr, y = -rr, line = list(color = COUL$ref, dash = "dash"),
        connectgaps = FALSE, hoverinfo = "skip", inherit = FALSE)
  # Titre sur deux lignes : sur une ligne, il debordait a 330 px de large (#500).
  p <- .mep(p, .titre_sup("Influence de chaque cellule",
                          sprintf("sur son facteur f_j (DFBETAS, reperes +/- %s)", lib)),
            "cellule du triangle", "DFBETAS")
  plotly::layout(p, margin = list(t = .marge_sous_titre(1L)))
}

# --- Merz-Wuthrich : contribution des annees de survenance -----------------
plot_mw_contributions <- function(pd) {
  d <- pd$contributions
  if (is.null(d)) return(.vide("Contributions indisponibles"))
  if (!.plotly_dispo()) {
    .cadre()
    graphics::barplot(rbind(100 * d$part_reserve, 100 * d$part_terme_variance),
                      beside = TRUE, names.arg = d$i, border = NA,
                      col = c(COUL$env, COUL$trait),
                      xlab = "annee de survenance", ylab = "part (%)",
                      main = "Contribution a la reserve et a la variance")
    graphics::legend("topleft", bty = "n", fill = c(COUL$env, COUL$trait),
                     legend = c("reserve", "terme de variance"))
    return(invisible())
  }
  p <- plotly::plot_ly()
  p <- plotly::add_trace(p, x = d$i, y = 100 * d$part_reserve, type = "bar",
        name = "reserve", marker = list(color = COUL$env),
        hovertemplate = "annee %{x}<br>reserve : %{y:.1f} %<extra></extra>")
  p <- plotly::add_trace(p, x = d$i, y = 100 * d$part_terme_variance, type = "bar",
        name = "terme de variance", marker = list(color = COUL$trait),
        hovertemplate = "annee %{x}<br>variance : %{y:.1f} %<extra></extra>")
  p <- plotly::layout(p, barmode = "group", showlegend = TRUE, separators = .SEPARATEURS_PLOTLY,
        title = .titre_plotly("Contribution de chaque annee de survenance"),
        xaxis = list(title = "annee de survenance i", gridcolor = "#EEEEEE"),
        yaxis = list(title = "part (%)", gridcolor = "#EEEEEE"),
        paper_bgcolor = COUL$fond, plot_bgcolor = COUL$fond,
        margin = list(t = .marge_haute(45)))
  p
}

# --- Régressions par année de développement (M1) ------------------------------
# Petits multiples : pour chaque colonne j, le nuage C(i,j+1) contre C(i,j), la
# droite de proportionnalite y = f_j x (sans constante, comme le veut la lettre
# de l'annexe XVII, D(2)(h)(iii) ; f_j commun aux annees de survenance :
# lecture de l'outil, appuyee sur D(4)(c), non la lettre ; #409) et la droite
# ajustee avec constante. L'ecart entre les deux droites est la
# traduction visuelle du test de nullite de l'ordonnee a l'origine.
# Fenetre d'affichage d'un panneau de regression. Le trace centre sur le nuage
# de points plutot que sur l'origine : forcer l'axe a partir de zero comprime
# les observations dans un coin, alors que les cumules sont eloignes de zero.
# L'information sur l'ordonnee a l'origine reste lisible dans l'ECART entre les
# deux droites, qui traversent toute la fenetre.
.fenetre_regression <- function(C0, C1) {
  ex <- diff(range(C0)); if (!is.finite(ex) || ex == 0) ex <- max(abs(C0)) * 0.1 + 1
  ey <- diff(range(C1)); if (!is.finite(ey) || ey == 0) ey <- max(abs(C1)) * 0.1 + 1
  list(x = c(max(0, min(C0) - 0.28 * ex), max(C0) + 0.15 * ex),
       y = c(max(0, min(C1) - 0.28 * ey), max(C1) + 0.15 * ey))
}

# Limite d'affichage des petits multiples : panneaux traces par
# plot_mw_regressions(), dans l'ordre de pd$regressions.
MAX_PANNEAUX_REGRESSIONS <- 9L

# Phrase nommant les colonnes de pd$regressions au-dela de la limite
# d'affichage (#729), et celles d'entre elles qui sont dans pd$origine, dont
# l'ordonnee a l'origine est donc testee. Lecture seulement : aucune regle
# d'eligibilite du moteur n'est reprise ici. NULL si tout est trace.
.note_colonnes_non_tracees <- function(pd, max_panneaux = MAX_PANNEAUX_REGRESSIONS) {
  j <- unlist(lapply(pd$regressions, function(e) e$j))
  hors <- j[seq_along(j) > max_panneaux]
  if (!length(hors)) return(NULL)
  testees <- hors[hors %in% pd$origine$j]
  liste <- function(x) paste(x, collapse = ", ")
  paste0(
    "Graphique des r&eacute;gressions limit&eacute; &agrave; ", max_panneaux, " panneaux : ",
    if (length(hors) > 1L) paste("les colonnes de d&eacute;veloppement j =", liste(hors),
                                 "ne sont pas trac&eacute;es")
    else paste("la colonne de d&eacute;veloppement j =", hors, "n'est pas trac&eacute;e"),
    if (length(testees))
      paste0(" ; ", if (length(testees) < length(hors)) "parmi elles, " else "",
             "l'ordonn&eacute;e &agrave; l'origine est test&eacute;e en j = ", liste(testees)),
    ".")
}

plot_mw_regressions <- function(pd, max_panneaux = MAX_PANNEAUX_REGRESSIONS) {
  L <- pd$regressions
  if (is.null(L) || !length(L)) return(.vide("Regressions indisponibles"))
  L <- L[seq_len(min(length(L), max_panneaux))]
  if (!.plotly_dispo()) {
    op <- graphics::par(mfrow = c(ceiling(length(L) / 3), 3),
                        mar = c(3.4, 3.4, 2.2, 0.8), mgp = c(2, 0.7, 0),
                        bg = COUL$fond, col.main = COUL$pt, cex.main = 0.95)
    on.exit(graphics::par(op))
    for (e in L) {
      w <- .fenetre_regression(e$C0, e$C1)
      plot(e$C0, e$C1, pch = 19, col = COUL$pt, xlim = w$x, ylim = w$y,
           xlab = "C(i,j)", ylab = "C(i,j+1)",
           main = sprintf("j = %d  (n = %d)", e$j, e$n))
      graphics::abline(0, e$f, col = COUL$trait, lwd = 2)
      if (is.finite(e$a)) graphics::abline(e$a, e$b, col = COUL$ref, lty = 2)
    }
    return(invisible())
  }
  # Rangees et colonnes de subplot(), qui deduit le nombre de colonnes du
  # nombre de rangees : 2 x 2 a quatre panneaux, non trois colonnes.
  n_rangees <- ceiling(length(L) / 3)
  n_colonnes <- ceiling(length(L) / n_rangees)
  # Titres d'axes aux seuls panneaux du bord : C(i,j+1) dans la colonne de
  # gauche, C(i,j) sous le dernier panneau de chaque colonne.
  ps <- lapply(seq_along(L), function(k) {
    e <- L[[k]]
    w <- .fenetre_regression(e$C0, e$C1)
    xr <- w$x                                   # les droites traversent la fenetre
    p <- plotly::plot_ly()
    p <- plotly::add_lines(p, x = xr, y = e$f * xr,
          line = list(color = COUL$trait, width = 2), showlegend = FALSE,
          hovertemplate = paste0("f = ", .num_fr(round(e$f, 4), digits = 15), "<extra></extra>"))
    if (is.finite(e$a))
      p <- plotly::add_lines(p, x = xr, y = e$a + e$b * xr,
            line = list(color = COUL$ref, dash = "dash"), showlegend = FALSE,
            hovertemplate = "ajustement avec constante<extra></extra>")
    p <- plotly::add_markers(p, x = e$C0, y = e$C1, text = paste("i =", e$i),
          marker = list(size = 7, color = COUL$pt), showlegend = FALSE,
          hovertemplate = "%{text}<br>C(i,j) = %{x:,.0f}<br>C(i,j+1) = %{y:,.0f}<extra></extra>")
    # Etiquette ancree a gauche et en haut : ancrage automatique, elle
    # debordait sur les graduations dans les colonnes centrale et de droite.
    plotly::layout(p,
      xaxis = list(range = w$x, gridcolor = "#EEEEEE", zeroline = FALSE,
                   title = if (k + n_colonnes > length(L)) "C(i,j)" else ""),
      yaxis = list(range = w$y, gridcolor = "#EEEEEE", zeroline = FALSE,
                   title = if ((k - 1L) %% n_colonnes == 0L) "C(i,j+1)" else ""),
      annotations = list(list(text = sprintf("j = %d  (n = %d)", e$j, e$n),
        showarrow = FALSE, xref = "paper", yref = "paper", x = 0.02, y = 0.97,
        xanchor = "left", yanchor = "top",
        font = list(size = 11, color = COUL$pt))))
  })
  p <- plotly::subplot(ps, nrows = n_rangees, margin = 0.045,
                       titleX = TRUE, titleY = TRUE)
  # Titre sur deux lignes, le complement en <sup> : sur une ligne, il debordait
  # des deux cotes a 330 px de large (#500).
  plotly::layout(p, separators = .SEPARATEURS_PLOTLY, title = .titre_plotly(
      .titre_sup("Regressions par annee de developpement",
                 "trait plein = f_j (sans constante), pointille = avec constante", max_car = 70L),
      taille = 12),
    paper_bgcolor = COUL$fond, plot_bgcolor = COUL$fond,
    margin = list(t = .marge_sous_titre(1L)), showlegend = FALSE)
}

# --- Ordonnee a l'origine par colonne, avec son intervalle -------------------
# Intervalle de Student de niveau 1 - alpha (alpha : seuil des verdicts du
# calcul) : bornes bas et haut, niveau et indicateur exclut_zero lus dans
# pd$origine, poses par le moteur (.mw_origine_intervalles(), #404 ; issue
# #4, piste 3). Aucun quantile ni aucune comparaison a alpha ici. Couleur de
# repere sur les colonnes dont l'intervalle exclut 0 : lecture par colonne,
# non corrigee pour la multiplicite, sans verdict (verdict : ligne M1 du
# moteur). Resultat anterieur a #404 (sans bornes) : graphique vide.
plot_mw_origine <- function(pd) {
  d <- pd$origine
  if (is.null(d) || !nrow(d)) return(.vide("Ordonnees a l'origine indisponibles"))
  if (is.null(d$bas) || is.null(d$haut) || is.null(d$exclut_zero))
    return(.vide("Intervalles de l'ordonnee a l'origine indisponibles : resultat produit par une version anterieure du moteur (relancer les calculs)"))
  coul <- ifelse(d$exclut_zero %in% TRUE, COUL$trait, COUL$pt)
  niv <- .qq_niveau_txt(d$niveau[1L])
  titre <- paste0("Ordonnee a l'origine par colonne, intervalle de Student",
                  if (nzchar(niv)) paste0(", niveau nominal", niv) else "", " (M1)")
  if (!.plotly_dispo()) {
    .cadre()
    # Cadrage seul (#432, point 2) : les points a_j entrent dans les limites,
    # pour qu'un point dont les bornes valent NA reste dans le cadre.
    plot(d$j, d$a, pch = 19, col = coul,
         ylim = range(c(d$a, d$bas, d$haut, 0), finite = TRUE), xlab = "annee de developpement j",
         ylab = "ordonnee a l'origine a_j", main = titre)
    graphics::arrows(d$j, d$bas, d$j, d$haut, angle = 90, code = 3, length = 0.04,
                     col = coul)
    graphics::abline(h = 0, col = COUL$ref, lty = 2)
    return(invisible())
  }
  p <- plotly::plot_ly()
  p <- plotly::add_lines(p, x = range(d$j), y = c(0, 0),
        line = list(color = COUL$ref, dash = "dash"), hoverinfo = "skip")
  # Barres de l'intervalle : une trace de segments par couleur, celle de
  # exclut_zero, comme les marqueurs et la branche base R.
  for (cl in unique(coul)) {
    k <- coul == cl
    p <- plotly::add_segments(p, x = d$j[k], xend = d$j[k], y = d$bas[k], yend = d$haut[k],
          line = list(color = cl), hoverinfo = "skip")
  }
  p <- plotly::add_trace(p, x = d$j, y = d$a, type = "scatter", mode = "markers",
        marker = list(size = 10, color = coul),
        text = paste0("p = ", fmt_p(d$p)),
        hovertemplate = "j = %{x}<br>a = %{y:,.0f}<br>%{text}<extra></extra>")
  # Titre sur deux lignes : sur une ligne, il debordait des deux cotes a 330 px
  # de large (#500) ; meme texte qu'en base R, coupe apres "colonne".
  p <- .mep(p, .titre_sup("Ordonnee a l'origine par colonne",
                          paste0("intervalle de Student",
                                 if (nzchar(niv)) paste0(", niveau nominal", niv) else "", " (M1)")),
            "annee de developpement j", "ordonnee a l'origine a_j")
  plotly::layout(p, margin = list(t = .marge_sous_titre(1L)))
}

# --- Famille alpha : sensibilite du facteur a la ponderation -----------------
plot_mw_alpha <- function(pd) {
  d <- pd$alpha
  if (is.null(d) || !nrow(d)) return(.vide("Famille alpha indisponible"))
  if (!.plotly_dispo()) {
    .cadre()
    matplot(d$j, cbind(d$f0, d$f1, d$f2), type = "b", pch = 19, lty = 1,
            col = c(COUL$env, COUL$trait, COUL$ref), xlab = "annee de developpement j",
            ylab = "facteur estime", main = "Facteur selon la ponderation (famille alpha)")
    graphics::legend("topright", bty = "n", lty = 1, pch = 19,
                     col = c(COUL$env, COUL$trait, COUL$ref),
                     legend = c("alpha = 0", "alpha = 1 (chain-ladder)", "alpha = 2"))
    return(invisible())
  }
  p <- plotly::plot_ly()
  for (k in seq_along(list(1, 2, 3))) {
    v <- list(d$f0, d$f1, d$f2)[[k]]
    nm <- c("alpha = 0 (moyenne simple)", "alpha = 1 (chain-ladder)",
            "alpha = 2 (volume au carre)")[k]
    cl <- c(COUL$env, COUL$trait, COUL$ref)[k]
    p <- plotly::add_trace(p, x = d$j, y = v, type = "scatter", mode = "lines+markers",
          name = nm, line = list(color = cl, width = if (k == 2) 2.5 else 1.5),
          marker = list(size = 8, color = cl),
          hovertemplate = paste0(nm, "<br>j = %{x}<br>f = %{y:.5f}<extra></extra>"))
  }
  plotly::layout(p, separators = .SEPARATEURS_PLOTLY,
    title = .titre_plotly("Facteur estime selon la ponderation (famille alpha)"),
    xaxis = list(title = "annee de developpement j", gridcolor = "#EEEEEE"),
    yaxis = list(title = "facteur estime", gridcolor = "#EEEEEE"),
    paper_bgcolor = COUL$fond, plot_bgcolor = COUL$fond,
    margin = list(t = .marge_haute(45)), showlegend = TRUE)
}

# =============================================================================
#  TEXTES PARTAGES ENTRE L'APPLICATION ET LE RAPPORT FIGE
#  Mise en forme de valeurs deja presentes dans l'objet res ; aucun calcul
#  methodologique. Les comptages et les maxima des notes sont ceux que
#  l'application affichait deja.
# =============================================================================

# Titre du bloc "Chaine de calibration" de l'onglet Calibration (#583 (a)),
# selon la methode de l'objet affiche, lue dans res$metadata$methode : sections
# B et G (premium), C et G (reserve1), D et G (reserve2, Merz-Wuthrich). Sans
# resultat (NULL) ou methode inconnue : titre neutre, sans section nommee.
titre_chaine_calibration <- function(res = NULL) {
  m <- if (is.list(res)) res$metadata$methode else NULL
  sections <- if (is.character(m) && length(m) == 1L && !is.na(m))
    switch(m, premium = "sections B et G", reserve1 = "sections C et G",
           reserve2 = "sections D et G", NULL) else NULL
  paste0("Chaine de calibration (annexe XVII",
         if (!is.null(sections)) paste0(", ", sections), ")")
}

# Formule du parametre final, propre a chaque methode :
#  - lognormale (sections B et C) : usp_parametre() multiplie sigma(delta,
#    gamma) par la correction de taille finie sqrt((T+1)/(T-1)) ;
#  - Merz-Wuthrich (section D, paragraphe 4) : mw_parametre() rapporte
#    racine(MSEP) a la reserve chain-ladder totale, sans correction de taille
#    finie (res$parametre_final$correction_taille vaut 1) ; la duree de
#    credibilite est I + 1 (section G(3)(c)), soit res$metadata$T.
#    Trapeze I > J (#567, etape 6 de S6 ; texte (t4) de T0, corrige par
#    regulatory) : variante qui ecrit C(i, min(I-i, J)), convention de
#    l'outil, et nomme les annees d'accident i = 0 a I - J, sans
#    contribution a R ; m$I et m$J sont lus dans l'objet. Carre (ou objet
#    sans I ni J) : texte inchange.
texte_formule <- function(res) {
  p <- res$parametre_final; m <- res$metadata
  if (identical(m$methode, "reserve2") && isTRUE(m$I > m$J))
    return(sprintf(paste(
      "Formule appliquee (annexe XVII, section D, paragraphe 4) :",
      "sigma_USP = c x racine(MSEP) / R + (1-c) x sigma_standard,",
      "o\u00f9 R = somme_i (C^(i,J) - C(i,min(I-i,J))) est la reserve chain-ladder totale",
      "(min(I-i,J) : convention de l'outil pour I > J, le texte ecrivant C(i,I-i)),",
      "a laquelle les annees d'accident i = 0 a %d, observees jusqu'a J, ne contribuent pas,",
      "sans correction de taille finie, avec c = %.0f %% (bareme %s, duree %d ans)."),
      as.integer(m$I - m$J), 100 * p$credibilite, m$bareme, as.integer(m$T)))
  if (identical(m$methode, "reserve2"))
    return(sprintf(paste(
      "Formule appliquee (annexe XVII, section D, paragraphe 4) :",
      "sigma_USP = c x racine(MSEP) / R + (1-c) x sigma_standard,",
      "o\u00f9 R = somme_i (C^(i,J) - C(i,I-i)) est la reserve chain-ladder totale,",
      "sans correction de taille finie, avec c = %.0f %% (bareme %s, duree %d ans)."),
      100 * p$credibilite, m$bareme, as.integer(m$T)))
  sprintf(paste("Formule appliquee : sigma_USP = c x sigma_estime x sqrt((T+1)/(T-1))",
                "+ (1-c) x sigma_standard, avec c = %.0f %% (bareme %s)."),
          100 * p$credibilite, m$bareme)
}

# Intervalles bootstrap du bloc Calibration et de la section 4 du rapport
# fige (issue #305 ; decision du mainteneur du 27/10/2026, Q-D2-Fn-3 (A),
# textes de docs/specifications/fn-d2-lecture-couverture.md, par. 2),
# partages par app.R et rapport_html() : lignes HTML (virgule decimale,
# separateur "&nbsp;|&nbsp;"), puis note grise en texte brut sans caractere
# a echapper. Ligne de percentile (res$ic_bootstrap, quantiles 5/95 et
# 2,5/97,5 %), puis, en lognormal et si le resultat le porte, ligne de
# l'intervalle "basic" sur l'echelle logarithmique
# (res$ic_bootstrap_basic_log) ; note : constat de couverture, en lognormal
# (percentile seul pour un objet anterieur a #305) comme en Merz-Wuthrich
# (#387 : couverture mesuree a T = 8, nettement sous le nominal, sous les
# modeles ajustes a deux triangles ; aucun intervalle "basic" restitue, aucun
# de ceux mesures ne retablissant le niveau ; decision du mainteneur du
# 19/11/2026, D2 (b), texte de
# docs/revues/20261119-s5-bootstrap-mw/actuary-4-lecture-mesure-387.md,
# par. 2.1). Niveaux nominaux ecrits en clair, comme les positions des
# quantiles qu'ils designent. Aucun chiffre de couverture dans la note
# (ils vont dans la documentation). Aucun calcul.
# Sans intervalle (res$ic_bootstrap NULL) : NULL.
# Merz-Wuthrich (#492, specification d'actuary, par. A.3) : si
# res$bootstrap$n_sans_sigma est present et non nul, la note commence par le
# caractere conditionnel de l'intervalle et le compte k sur B, lus tels quels
# dans res$bootstrap$n_sans_sigma et res$bootstrap$B (entiers ecrits sans
# decimale, sans separateur des milliers), suivis du constat de couverture ;
# k = 0 ou champ absent (objet anterieur a #492) : constat de couverture
# seul.
textes_ic_bootstrap <- function(res) {
  ic <- res$ic_bootstrap
  if (is.null(ic)) return(NULL)
  sep <- "&nbsp;|&nbsp;"
  borne <- function(v) .num_fr(v, "%.4f")
  lignes <- sprintf("Intervalle bootstrap de percentile, niveau nominal 90 %% : [%s ; %s] %s 95 %% : [%s ; %s]",
                    borne(ic[2]), borne(ic[4]), sep, borne(ic[1]), borne(ic[5]))
  if (identical(res$metadata$methode, "reserve2")) {
    note <- paste("Niveaux nominaux. \u00c0 T = 8, sous les mod\u00e8les ajust\u00e9s \u00e0 deux",
                  "triangles, l'intervalle de percentile couvre nettement moins que son niveau",
                  "nominal (\u03c3 sous-estim\u00e9, borne haute d\u00e9pass\u00e9e) ; aucun intervalle",
                  "\u00ab basic \u00bb mesur\u00e9 ne r\u00e9tablit ce niveau. Constat de simulation :",
                  "voir la documentation, fiche de l'intervalle bootstrap.")
    k <- res$bootstrap$n_sans_sigma
    if (!is.null(k) && k != 0L)
      note <- paste(
        "Intervalle conditionnel \u00e0 une r\u00e9serve simul\u00e9e strictement positive.",
        "R\u00e9plications sans \u03c3 simul\u00e9 (r\u00e9serve simul\u00e9e n\u00e9gative ou nulle,",
        "ou MSEP simul\u00e9e non finie ou n\u00e9gative), \u00e9cart\u00e9es de l'intervalle mais",
        sprintf("non des p-values de Monte-Carlo : %s sur B = %s.",
                .num_fr(k, "%.0f"), .num_fr(res$bootstrap$B, "%.0f")),
        note)
    return(list(lignes = lignes, note = note))
  }
  bl <- res$ic_bootstrap_basic_log
  if (!is.null(bl))
    lignes <- c(lignes, sprintf(paste0(
      "Intervalle bootstrap \u00ab basic \u00bb sur l'\u00e9chelle logarithmique, niveau nominal ",
      "90 %% : [%s ; %s] %s 95 %% : [%s ; %s]"),
      borne(bl[["bas_90"]]), borne(bl[["haut_90"]]), sep, borne(bl[["bas_95"]]), borne(bl[["haut_95"]])))
  # Objet anterieur a #305 (sans ic_bootstrap_basic_log) : note reduite a
  # l'intervalle de percentile, seul affiche.
  if (is.null(bl))
    return(list(lignes = lignes,
                note = paste("Niveaux nominaux. \u00c0 T = 8, sous les mod\u00e8les ajust\u00e9s \u00e0 deux",
                             "jeux de r\u00e9f\u00e9rence, l'intervalle de percentile couvre nettement moins",
                             "que son niveau nominal (\u03c3 sous-estim\u00e9, borne haute d\u00e9pass\u00e9e).",
                             "Constat de simulation : voir la documentation, fiche",
                             "de l'intervalle bootstrap.")))
  list(lignes = lignes,
       note = paste("Niveaux nominaux. \u00c0 T = 8, sous les mod\u00e8les ajust\u00e9s \u00e0 deux",
                    "jeux de r\u00e9f\u00e9rence, l'intervalle de percentile couvre nettement moins",
                    "que son niveau nominal (\u03c3 sous-estim\u00e9, borne haute d\u00e9pass\u00e9e) ;",
                    "l'intervalle \u00ab basic \u00bb sur l'\u00e9chelle logarithmique couvre pr\u00e8s",
                    "de son niveau nominal. Constat de simulation : voir la documentation, fiche",
                    "de l'intervalle bootstrap."))
}

# Tableau "Parametre standard remplace" (onglet Calibration et section 4 du
# rapport fige ; issue #55) : mise en forme de engine_parametre_standard(res),
# qui fournit toutes les valeurs (nature declaree des donnees, point de
# l'art. 218, paragraphe 1, exigence relative aux donnees, sigma de l'annexe,
# NP standard, sigma standard reglementaire et retenu, origine). Une ligne
# porte une valeur, un texte, ou les deux ("valeur (texte)"). Texte brut :
# l'appelant l'echappe s'il l'ecrit en HTML.
table_parametre_standard <- function(res) {
  d <- engine_parametre_standard(res)
  if (is.null(d)) return(NULL)
  val <- ifelse(is.na(d$valeur), NA_character_, fmt_nb(d$valeur, 4))
  txt <- ifelse(is.na(val), d$texte,
                ifelse(is.na(d$texte), val, paste0(val, " (", d$texte, ")")))
  data.frame(Grandeur = d$grandeur, Valeur = txt, stringsAsFactors = FALSE)
}

# Libelle de la derogation portant sur `parametre` ("sigma_standard",
# "bareme" ou "profondeur"), ou NULL s'il n'y en a pas (issue #93) : lecture
# de engine_derogations(res), seul point de lecture des derogations (sigma
# standard saisi, #55 ; bareme de credibilite saisi ou non determine par la
# section G, #93 ; troncature des annees fournies a la profondeur T, #104).
# Aucun calcul.
libelle_derogation <- function(res, parametre) {
  d <- engine_derogations(res)
  if (is.null(d)) return(NULL)
  l <- d$libelle[d$parametre == parametre]
  if (length(l)) l[1] else NULL
}

# Generateur aleatoire et graines fixes consignes dans res$metadata (issue #37,
# decision (iii) du mainteneur du 25/09/2026 : ils sont affiches dans l'onglet
# Donnees et dans l'en-tete du rapport fige). Lecture seule de metadata, aucun
# calcul : un champ absent (objet anterieur a l'issue #37) ne produit pas
# d'element. Rend un vecteur de textes bruts nomme par champ de metadata
# (generateur ; seed_loi_nulle_sw, reserve no 2 seulement depuis #351 ;
# seed_flux_regime de #240, primes et reserve no 1 seulement ; la graine de
# l'enveloppe du QQ-plot est retiree par l'issue #47, l'enveloppe etant lue
# dans le bootstrap) ; chaque appelant choisit ses libelles (ASCII dans le
# journal d'execution, accentues dans le rapport, table lib_gen) et echappe
# s'il ecrit en HTML.
valeurs_generateur <- function(m) {
  out <- character(0)
  g <- m$generateur
  if (!is.null(g))
    out["generateur"] <- paste0("kind = ", g$kind, ", normal.kind = ", g$normal.kind,
                                ", sample.kind = ", g$sample.kind)
  if (!is.null(m$seed_loi_nulle_sw))
    out["seed_loi_nulle_sw"] <- format(m$seed_loi_nulle_sw, scientific = FALSE)
  # Graine du flux complementaire de la p-value Monte-Carlo conditionnelle au
  # regime de delta estime (issue #240, spec. par. 3.3) : primes et reserve
  # no 1 seulement, champ absent pour reserve2.
  if (!is.null(m$seed_flux_regime))
    out["seed_flux_regime"] <- format(m$seed_flux_regime, scientific = FALSE)
  out
}

# Ligne d'en-tete "P-values Monte-Carlo" (issue #240, decision Q-A4-12 (B) du
# mainteneur ; specification, par. 3.2 et 3.4) : en-tete du rapport fige et
# resume (bloc Etat) de l'application. Lecture seule de
# res$bootstrap$p_mc_regime, aucun calcul : les comptes (tirages, retenus,
# B_cible, B_max) et l'arret sont ceux du moteur, le motif de V1 est traduit
# en libelle accentue par une table de correspondance (texte du moteur repris
# tel quel s'il n'y figure pas). Rend la valeur seule (texte brut, sans le
# libelle "P-values Monte-Carlo"), ou NULL pour reserve2 et pour un objet sans
# p_mc_regime (objet anterieur a #240) : aucune ligne n'est alors affichee.
# L'appelant echappe le texte s'il l'ecrit en HTML.
texte_p_mc_regime <- function(res) {
  if (identical(res$metadata$methode, "reserve2")) return(NULL)
  r <- res$bootstrap$p_mc_regime
  if (!is.list(r) || !is.character(r$variante) || length(r$variante) != 1L) return(NULL)
  ent <- function(v) if (length(v) == 1L && is.finite(v)) format(v, scientific = FALSE) else "\u2013"
  if (identical(r$variante, "V3b")) {
    arret <- if (identical(r$arret, "cible"))
      sprintf("arr\u00eat \u00e0 la cible (B = %s retenus)", ent(r$B_cible))
    # Arret a B_max (issue #254, option (a), texte seul) : moins de B tirages
    # retenus, donc pas par statistique (granularite_stat, calcule par le
    # moteur sur B_eff <= retenus < B) plus grossier que la granularite
    # nominale 1/(B+1). Aucun pas n'est calcule ici. La mention renvoie a
    # la colonne "granularite MC" du detail des tests (#285, option (i)),
    # plus au nom de champ brut.
    else if (identical(r$arret, "B_max"))
      sprintf(paste("arr\u00eat \u00e0 B_max (%s tirages), cible B = %s non atteinte ;",
                    "granularit\u00e9 effective par statistique : colonne",
                    "\u00ab granularit\u00e9 MC \u00bb du d\u00e9tail des tests,",
                    "plus grossi\u00e8re que la granularit\u00e9 nominale"),
              ent(r$B_max), ent(r$B_cible))
    else paste("arr\u00eat", if (length(r$arret) == 1L && !is.na(r$arret)) r$arret else "\u2013")
    return(sprintf(paste("conditionnelles au r\u00e9gime int\u00e9rieur de delta estim\u00e9 \u2014",
                         "%s tirages, %s retenus, %s"), ent(r$tirages), ent(r$retenus), arret))
  }
  if (identical(r$variante, "V1")) {
    motifs <- c("delta estime au bord" = "delta estim\u00e9 au bord",
                "volumes constants : regime de delta non identifie" =
                  "volumes constants : r\u00e9gime de delta non identifi\u00e9",
                "refit = FALSE : delta** non reestime" = "refit = FALSE : delta** non r\u00e9estim\u00e9")
    mv <- if (length(r$motif_v1) == 1L && !is.na(r$motif_v1)) r$motif_v1 else NULL
    lib <- if (is.null(mv)) NULL else if (mv %in% names(motifs)) motifs[[mv]] else mv
    # Bord precise par regime_obs (code du moteur) : "au bord 0" ou "au bord 1".
    bord <- c(bord0 = " 0", bord1 = " 1")
    if (identical(mv, "delta estime au bord") && length(r$regime_obs) == 1L &&
        isTRUE(r$regime_obs %in% names(bord)))
      lib <- paste0(lib, bord[[r$regime_obs]])
    return(sprintf("marginales, sur les %s tirages%s", ent(r$tirages),
                   if (is.null(lib)) "" else paste0(" (", lib, ")")))
  }
  paste("variante", r$variante)
}

# Tableau "Robustesse du calibrage" (onglet Calibration et section 4 du
# rapport fige) : tous les diagnostics des groupes ROB (lognormal) et M6
# (Merz-Wuthrich) de engine_table_tests(), independamment de la selection de
# l'onglet Personnalisation. Texte brut : l'appelant l'echappe s'il l'ecrit en
# HTML.
# Le filtre passe par la CLE de groupe et non par le libelle de famille :
# celui-ci differe selon la methode ("G. Robustesse..." en lognormal,
# "M6. robustesse..." en Merz-Wuthrich). Un filtre litteral renvoyait zero
# ligne en Merz-Wuthrich, et paste0() sur un vecteur vide recycle a la
# longueur 1, d'ou une erreur de construction du data.frame.
table_robustesse <- function(tb) {
  cle <- vapply(tb$famille, function(f) groupe_de(f)$cle, character(1))
  tb <- tb[cle %in% c("ROB", "M6"), , drop = FALSE]
  if (!nrow(tb))
    return(data.frame(Diagnostic = "Aucun diagnostic de robustesse disponible.",
                      stringsAsFactors = FALSE))
  data.frame(Diagnostic = tb$test,
             Estimation = paste0(tb$nom_estimation, " = ", fmt_grandeur(tb$estimation, tb$nom_estimation, 6)),
             Verdict = tb$verdict, Commentaire = tb$commentaire,
             stringsAsFactors = FALSE, row.names = NULL)
}

# Aide du graphique « Profil de vraisemblance en delta » (plot_profil_delta(),
# titre du trace plotly ; #405 ; avis d'actuary transmis a l'issue, decision
# du mainteneur du 31/10/2026) : la ligne du repere asymptotique
# (pd$lr_delta$repere_asymptotique) ne vaut qu'aux bornes delta = 0 et
# delta = 1, ou la loi limite du rapport de vraisemblance est le melange
# 1/2 chi2(0) + 1/2 chi2(1) (Chernoff 1954 ; Self et Liang 1987) ; pour delta
# interieur, la loi limite serait chi2(1), de quantile plus eleve au meme
# niveau : l'ensemble des delta sous la ligne n'est pas un intervalle de
# confiance pour delta. La lecture fondee est le quantile du LR simule
# (pd$lr_delta$quantile_bootstrap), marque aux deux bornes seulement. Texte
# fixe, sans nombre calcule ; le niveau est celui que porte le moteur
# (pd$lr_delta$niveau, .qq_niveau_txt(), omis s'il est absent). NULL sans
# reperes (pd$lr_delta absent), et NULL si le profil n'est pas trace : meme
# condition, sur la meme donnee, que plot_profil_delta() (pd$profil_delta
# absent ou objectif entierement NA, #161), aucun calcul nouveau.
.note_profil_delta <- function(pd) {
  L <- pd$lr_delta
  if (is.null(L)) return(NULL)
  d <- pd$profil_delta
  if (is.null(d) || all(is.na(d$objectif))) return(NULL)
  n <- .qq_niveau_txt(L$niveau)
  a <- if (nzchar(n)) paste0(" &agrave;", n) else ""
  paste0(
    "Profil de vraisemblance en delta : la ligne pointill&eacute;e horizontale (rep&egrave;re ",
    "asymptotique &frac12;&chi;&sup2;(0) + &frac12;&chi;&sup2;(1)) ne vaut qu'aux ",
    "bornes delta = 0 et delta = 1. Pour delta int&eacute;rieur, la loi limite du ",
    "rapport de vraisemblance serait &chi;&sup2;(1), de quantile plus ",
    "&eacute;lev&eacute; au m&ecirc;me niveau : l'ensemble des delta situ&eacute;s ",
    "sous la ligne <b>n'est pas</b> un intervalle de confiance", a, " pour delta. ",
    "Aucune de ces lois limites n'est &eacute;tablie pour un petit nombre d'ann&eacute;es ",
    "(T = 8 en particulier) : la lecture fond&eacute;e est celle des marques, ",
    "quantiles", a, " du rapport de vraisemblance simul&eacute; sous chacune des ",
    "deux bornes ; elles n'ont pas d'&eacute;quivalent pour delta int&eacute;rieur.")
}

# Notes contextuelles des onglets graphiques (HTML). NULL si la quantite
# n'existe pas pour la methode du resultat. note_surface() porte aussi, dans
# un champ distinct (aide), l'aide du graphique « Profil de vraisemblance en
# delta » du meme onglet (.note_profil_delta(), #405 ; NULL si elle n'a pas
# lieu) : affichee a part, en style neutre, elle n'herite pas de la couleur
# de la note de la surface (alerte ou delta interieur).
note_surface <- function(pd) {
  S <- pd$surface
  if (is.null(S)) return(NULL)
  aide <- .note_profil_delta(pd)
  # NA pose par le moteur a volumes constants (#715) : ni au bord ni interieur.
  if (length(S$au_bord) == 1L && is.na(S$au_bord))
    list(alerte = TRUE, html = sprintf(paste(
      "Volumes constants : delta n'est <b>pas identifi&eacute;</b>, la valeur affich&eacute;e",
      "(%s) &eacute;tant celle o&ugrave; l'optimiseur s'est arr&ecirc;t&eacute;. Amplitude de",
      "l'objectif le long de delta &agrave; gamma optimal : <b>%s</b>."),
      .num_fr(S$delta_opt, "%.4f"), .num_fr(S$amplitude_delta, "%.4f")), aide = aide)
  else if (isTRUE(S$au_bord))
    list(alerte = TRUE, html = sprintf(paste(
      "delta est estim&eacute; <b>au bord</b> (%s). Amplitude de",
      "l'objectif le long de delta &agrave; gamma optimal : <b>%s</b>.",
      "Une amplitude faible confirme un plateau, donc une structure de",
      "variance non identifi&eacute;e."), .num_fr(S$delta_opt, "%.4f"),
      .num_fr(S$amplitude_delta, "%.4f")), aide = aide)
  else
    list(alerte = FALSE, html = sprintf(
      "delta = %s est int&eacute;rieur au domaine ; amplitude le long de delta : %s.",
      .num_fr(S$delta_opt, "%.4f"), .num_fr(S$amplitude_delta, "%.4f")), aide = aide)
}

# Lecture des bandes a 90 % des graphiques dispersion-niveau (onglet H2) et
# QQ-plot (onglet H3), partagee par app.R et rapport_html() (#730 ; textes
# d'actuary, docs/revues/20261230-c2-5-graphiques-et-rapport/
# actuary-1-textes-686-730.md, partie B, et actuary-3-texte-1-dispersion-niveau.md,
# repris mot pour mot ; ADR 0014 : pas de taux mesure pour la dispersion-niveau).
# Rang du texte :
# 1, sous "V3b", bande simultanee conditionnelle tracee ; 2, sous "V3b", elle
# manque ; 3, sous "V1", bande simultanee tracee ; 4, sous "V1", bande
# ponctuelle seule. Le choix ne lit ni delta_estime ni le regime : "V1" couvre
# aussi les volumes constants. Aucun calcul : la variante et les bandes
# tracees sont lues par les fonctions des graphiques.
.TEXTES_BANDES <- list(
  spread = c(
    "Dispersion-niveau : delta estim&eacute; est int&eacute;rieur, la bande &agrave; lire est la bande simultan&eacute;e en tirets, qui a la m&ecirc;me loi de r&eacute;f&eacute;rence que les p-values Monte-Carlo. Seule la courbe liss&eacute;e s'y compare, non les points. Si elle en sort, c'est un &eacute;cart, que la bande est construite pour limiter &agrave; un cas sur dix au plus sur des donn&eacute;es simul&eacute;es sous le mod&egrave;le ajust&eacute;, &agrave; delta int&eacute;rieur ; si elle y reste, cela ne prouve pas l'ad&eacute;quation. Les autres bandes (aplats et pointill&eacute;s) ne se lisent pas seules.",
    "Dispersion-niveau : delta estim&eacute; est int&eacute;rieur, mais la bande simultan&eacute;e en tirets n'a pas pu &ecirc;tre calcul&eacute;e (motif sous le titre du graphique) : aucune sortie ne se lit sur ce graphique, et les bandes en aplat ne la remplacent pas.",
    "Dispersion-niveau : la bande &agrave; lire est la bande simultan&eacute;e (aplat le plus clair). Seule la courbe liss&eacute;e s'y compare, non les points. Une courbe qui y reste ne prouve pas l'ad&eacute;quation ; une sortie de la seule bande ponctuelle n'est pas un signal.",
    "Dispersion-niveau : la bande simultan&eacute;e n'a pas pu &ecirc;tre calcul&eacute;e (motif sous le titre du graphique) : aucune sortie ne se lit sur ce graphique, et la bande ponctuelle ne la remplace pas."),
  qq = c(
    "QQ-plot : delta estim&eacute; est int&eacute;rieur, la bande &agrave; lire est la bande simultan&eacute;e en tirets, qui a la m&ecirc;me loi de r&eacute;f&eacute;rence que les p-values Monte-Carlo. Seuls les points s'y comparent, non la droite. Si au moins un point en sort, c'est un &eacute;cart, que des donn&eacute;es simul&eacute;es sous le mod&egrave;le ajust&eacute;, &agrave; delta int&eacute;rieur, produisent aussi dans environ un cas sur dix ; si tous y restent, cela ne prouve pas l'ad&eacute;quation. Les autres bandes (aplats et pointill&eacute;s) ne se lisent pas seules.",
    "QQ-plot : delta estim&eacute; est int&eacute;rieur, mais la bande simultan&eacute;e en tirets n'a pas pu &ecirc;tre calcul&eacute;e (motif sous le titre du graphique) : aucune sortie ne se lit sur ce graphique, et les bandes en aplat ne la remplacent pas.",
    "QQ-plot : la bande &agrave; lire est la bande simultan&eacute;e (aplat le plus clair). Seuls les points s'y comparent, non la droite. Des points qui y restent tous ne prouvent pas l'ad&eacute;quation ; une sortie de la seule bande ponctuelle n'est pas un signal.",
    "QQ-plot : la bande simultan&eacute;e n'a pas pu &ecirc;tre calcul&eacute;e (motif sous le titre du graphique) : aucune sortie ne se lit sur ce graphique, et la bande ponctuelle ne la remplace pas."))
# Texte du graphique `quoi` ("spread" ou "qq"), ou NULL : graphique vide,
# variante absente (objet ancien) ou NA, aucune bande tracee.
note_bandes <- function(pd, quoi) {
  if (is.null(pd[[switch(quoi, spread = "spread", qq = "qqline")]])) return(NULL)
  b <- switch(quoi, spread = .spread_bandes(pd), qq = .qq_bandes(pd))
  cb <- .cond_bandes(.cond_env(pd, quoi))
  if (!any(b, cb)) return(NULL)
  v <- pd$enveloppes_regime$variante
  rang <- if (identical(v, "V3b")) { if (cb[["sim"]]) 1L else 2L }
          else if (identical(v, "V1")) { if (b[["sim"]]) 3L else if (b[["ponct"]]) 4L }
  if (!is.null(rang)) .TEXTES_BANDES[[quoi]][rang]
}

# Note du volet M1 (#404 ; specification d'actuary-approfondi, decision
# Q-46-19 du mainteneur du 02/11/2026). Lecture seule de pd$origine, posee
# par le moteur (.mw_origine_intervalles()) : colonne de plus petite p
# designee par plus_petite_p, niveau des intervalles lu dans niveau ; aucun
# decompte, aucun minimum ni aucune comparaison a alpha ici. Aucune colonne
# n'est qualifiee de significative : les lectures par colonne ne sont pas
# corrigees pour la multiplicite, et le verdict est celui de la ligne M1 du
# moteur. Lettre et lecture de l'outil distinguees selon regulatory (#409) :
# la droite sans constante est la lettre de D(2)(h)(iii), le facteur f_j
# commun aux annees de survenance la lecture de l'outil (D(4)(c)). Derniere
# ligne : colonnes non tracees du graphique des regressions, lues dans
# pd$regressions (.note_colonnes_non_tracees(), #729). Resultat
# anterieur a #404 (colonnes absentes) : phrases du niveau et de la plus
# petite p omises.
note_m1 <- function(pd) {
  d <- pd$origine
  hors <- .note_colonnes_non_tracees(pd)
  if (is.null(d) || !nrow(d)) return(hors)
  w <- d[d$plus_petite_p %in% TRUE, , drop = FALSE]
  niv <- .qq_niveau_txt(d$niveau[1L])
  paste(c(
    paste("L'annexe XVII, D(2)(h)(iii), pose une esp&eacute;rance du cumul&eacute;",
          "<b>proportionnelle</b> au cumul&eacute; de l'ann&eacute;e de d&eacute;veloppement",
          "pr&eacute;c&eacute;dente, soit une droite <b>passant par l'origine</b>, sans constante.",
          "L'outil lit cette hypoth&egrave;se avec un facteur f_j commun aux ann&eacute;es de",
          "survenance (interpr&eacute;tation de l'outil, et non lettre du texte ; elle",
          "s'appuie sur l'estimateur unique f_j de D(4)(c)) :",
          "E[C(i,j+1) | C(i,j)] = f_j C(i,j). Le trait plein est la droite y = f_j x, au",
          "facteur f_j estim&eacute; selon D(4)(c) ; le pointill&eacute;",
          "est la droite ajust&eacute;e avec constante : un &eacute;cart marqu&eacute;",
          "entre les deux peut signaler une composante fixe non pr&eacute;vue par le",
          "mod&egrave;le ; sur une colonne courte, un &eacute;cart visible reste compatible",
          "avec la seule variabilit&eacute; d'&eacute;chantillonnage, que mesure l'intervalle",
          "de l'ordonn&eacute;e &agrave; l'origine."),
    if (nzchar(niv))
      sprintf(paste("<br>Le graphique de l'ordonn&eacute;e &agrave; l'origine porte, pour",
                    "chaque colonne, l'intervalle de Student de a_j, de niveau nominal%s",
                    "(exact sous le seul mod&egrave;le auxiliaire &agrave; erreurs gaussiennes ;",
                    "couverture non &eacute;tablie &agrave; T = 8 sous le mod&egrave;le",
                    "r&eacute;glementaire)."), niv),
    if (!is.null(d$exclut_zero))
      paste("Les colonnes dont l'intervalle exclut 0 sont marqu&eacute;es en rouge :",
            "simple rep&egrave;re de lecture, par colonne, sans verdict."),
    if (nrow(w) == 1L)
      sprintf("Plus petite p-value par colonne : <b>j = %d</b> (p = %s).", w$j, fmt_p(w$p)),
    paste("Ces lectures colonne par colonne ne sont pas corrig&eacute;es pour la",
          "multiplicit&eacute; et ne portent pas de verdict : le verdict est celui de la",
          "ligne &laquo; Nullite de l'ordonnee a l'origine, colonne par colonne &raquo;",
          "de la famille M1 des tests (combinaison de Fisher des colonnes)."),
    # Derniere ligne, au plus pres du graphique des regressions (#729).
    if (!is.null(hors)) paste0("<br><b>", hors, "</b>")),
    collapse = " ")
}

note_influence_mw <- function(pd) {
  d <- pd$influence
  if (is.null(d$dfbeta_relatif) || is.null(d$fort_dfbetas)) return(NULL)
  nf <- sum(d$fort_levier, na.rm = TRUE)
  txt <- sprintf(paste(
    "Le levier d'une cellule dans son facteur f_j vaut C(i,j) / S_j ; il somme &agrave; 1",
    "par colonne. <b>%d cellule(s)</b> d&eacute;passent le rep&egrave;re de levier 2/n_j."), nf)
  nb <- if (is.null(d$dfbetas_non_borne)) integer(0) else which(d$dfbetas_non_borne)
  # dfbetas_non_borne (moteur) : le retrait de la cellule laisse dans sa
  # colonne des cellules proportionnelles ou presque ; restitue sans verdict.
  txt_nb <- if (length(nb)) sprintf(paste(
    "DFBETAS non born&eacute; : %s ; le retrait de %s laisse dans sa colonne des",
    "cellules proportionnelles ou presque (C(k,j+1) &asymp; f C(k,j)) : son DFBETAS",
    "est trop grand pour &ecirc;tre restitu&eacute; (influence pratiquement illimit&eacute;e)."),
    paste0("(i = ", d$i[nb], ", j = ", d$j[nb], ")", collapse = ", "),
    if (length(nb) > 1) "chacune de ces cellules" else "cette cellule") else NULL
  if (all(is.na(d$dfbetas)))
    return(paste(c(txt, "Le DFBETAS n'est d&eacute;fini pour aucune cellule de ce triangle.",
                   txt_nb), collapse = " "))
  lib <- .libelle_repere_dfbetas()
  nd <- sum(d$fort_dfbetas)
  # Cellule la plus influente : designee par le moteur (colonne
  # plus_influente de mw_plots_data(), #396), lue telle quelle ; aucun
  # maximum calcule ici. Sans cellule designee unique (table d'une autre
  # forme), la phrase de la cellule la plus influente est omise.
  mx <- d[d$plus_influente %in% TRUE, , drop = FALSE]
  # Cellule a DFBETAS non borne (nb non vide, colonne du moteur) : elle n'a
  # pas de DFBETAS restitue et n'entre pas dans la designation ; la phrase le
  # dit (lecture de nb, aucun calcul). Ordre des phrases (#404) : la phrase
  # du DFBETAS non borne (txt_nb) precede celle de la cellule la plus
  # influente, qui renvoie aux cellules a DFBETAS borne.
  txt_mx <- if (nrow(mx) == 1L) sprintf(paste(
    if (length(nb)) "Parmi les cellules &agrave; DFBETAS born&eacute;, la plus influente est"
    else "La cellule la plus influente est",
    "<b>(i = %d, j = %d)</b> (DFBETAS = %s), dont le retrait d&eacute;placerait f_%d de",
    "<b>%s %%</b>."), mx$i, mx$j, .num_fr(mx$dfbetas, "%+.2f"), mx$j,
    .num_fr(100 * mx$dfbeta_relatif, "%+.2f")) else NULL
  paste(c(txt, paste(c(sprintf(paste(
    "Le DFBETAS d'une cellule est l'&eacute;cart f_j - f_j(sans la cellule) entre le facteur",
    "estim&eacute; avec et sans cette cellule, exprim&eacute; en &eacute;carts-types estim&eacute;s de f_j :",
    "positif si la cellule tire f_j vers le haut, son retrait faisant alors baisser f_j.",
    "<b>%d cellule(s)</b> ont un DFBETAS au-del&agrave; du rep&egrave;re de lecture",
    "%s (sans verdict). Sous le mod&egrave;le (erreurs gaussiennes, leviers &eacute;gaux),",
    "une cellule sans anomalie franchit ce rep&egrave;re avec une probabilit&eacute; qui d&eacute;pend",
    "du nombre n_j de cellules de sa colonne et d&eacute;cro&icirc;t quand n_j cro&icirc;t (taux",
    "chiffr&eacute;s dans la documentation des tests, fiche &laquo; Influence et leviers du",
    "triangle (Merz-W&uuml;thrich) &raquo;).",
    "Plusieurs cellules color&eacute;es sont donc attendues sans anomalie, surtout dans",
    "les colonnes courtes."), nd, lib), txt_nb, txt_mx), collapse = " ")), collapse = " ")
}

note_influence <- function(pd) {
  d <- pd$influence
  # La table d'influence du triangle n'a pas les colonnes de la regression
  # lognormale.
  if (is.null(d$cook) || is.null(d$ecart_sigma)) return(NULL)
  # Distances de Cook non finies (#153, motif pose par le moteur) : influent
  # vaut NA, le decompte est remplace par une phrase qui renvoie au motif.
  cook <- if (is.null(pd$influence_motif))
    sprintf("<b>%d</b> observation(s) au-del&agrave; du rep&egrave;re de Cook (4/T = %s)",
            sum(d$influent), .num_fr(d$repere_cook[1], "%.3f"))
  else sprintf(paste("Distance de Cook non finie : rep&egrave;re de Cook (4/T = %s) sans objet",
                     "(motif dans les graphiques) ;"), .num_fr(d$repere_cook[1], "%.3f"))
  nl <- sum(d$fort_levier)
  # Annees non evaluables du jackknife (#328, #224, #329) : lues telles
  # quelles (sigma_USP sans l'annee non fini), sans calcul ; sigma_USP n'est
  # pas mesure pour ces annees, y compris quand aucune n'est evaluable.
  ne <- .jack_non_evaluables(d)
  # Annee(s) la (les) plus influente(s) : designees par le moteur (colonne
  # plus_influente, usp_jack_annees(), la designation du detail de la ligne
  # jackknife, #327 ; #396), lues telles quelles, aucun maximum calcule ici ;
  # jamais une annee non evaluable. Sans ecart fini hors de ne, phrase fixe.
  e <- d$ecart_sigma; e[d$t %in% ne | !is.finite(e)] <- NA
  ip <- which(d$plus_influente %in% TRUE & is.finite(e))
  # Phrase des annees non evaluables, posee apres la phrase d'influence ou, a
  # defaut d'ecart fini, apres celle de sigma_USP nul, non fini ou trop petit.
  phrase_ne <- if (length(ne) == 1L)
      sprintf(paste(" Ann&eacute;e %d non &eacute;valuable (r&eacute;ajustement sans maximum de",
                    "vraisemblance &eacute;tabli, ou en &eacute;chec) : &eacute;cart&eacute;e du maximum,",
                    "influence non mesur&eacute;e."), ne)
    else if (length(ne) > 1L)
      sprintf(paste(" Ann&eacute;es %s et %d non &eacute;valuables (r&eacute;ajustements sans maximum de",
                    "vraisemblance &eacute;tabli, ou en &eacute;chec) : &eacute;cart&eacute;es du maximum,",
                    "influence non mesur&eacute;e."),
              paste(utils::head(ne, -1L), collapse = ", "), utils::tail(ne, 1L))
    else ""
  # Trois cas, lus sur les booleens du moteur (aucun calcul) : toutes les
  # annees non evaluables ; aucun ecart fini alors que des annees sont
  # evaluables (sigma_USP nul, non fini ou trop petit, ligne jackknife du moteur : ecart
  # relatif non fini, #405) ; cas general.
  jack <- if (length(ne) == length(d$t))
    paste("Aucune ann&eacute;e &eacute;valuable (r&eacute;ajustements sans maximum de",
          "vraisemblance &eacute;tabli, ou en &eacute;chec) : l'influence sur sigma_USP n'est pas mesur&eacute;e.")
  else if (!any(is.finite(e)))
    paste0("sigma_USP nul, non fini ou trop petit : &eacute;cart relatif non fini, influence non mesur&eacute;e.",
           phrase_ne)
  else paste0(
    # Amplitude affichee arrondie a 0,0 (#396) : aucun signe imprime, le sens
    # de la variation n'etant pas discernable a la precision affichee
    # (comparaison de chaines formatees, aucun calcul).
    # Annee designee nommee (#404), comme dans la phrase plurielle et le
    # detail de la ligne jackknife.
    if (length(ip) == 1L && .num_fr(abs(100 * e[ip]), "%.1f") == "0,0")
      sprintf(paste("Le retrait de l'ann&eacute;e la plus influente, %d, d&eacute;place sigma_USP de",
                    "<b>moins de 0,05 %%</b> en valeur absolue."), d$t[ip])
    else if (length(ip) == 1L)
      sprintf("Le retrait de l'ann&eacute;e la plus influente, %d, d&eacute;place sigma_USP de <b>%s %%</b>.",
              d$t[ip], .num_fr(100 * e[ip], "%+.1f"))
    # Plusieurs annees d'influence egale a la precision numerique pres :
    # toutes citees, comme dans le detail de la ligne jackknife (#327). Leurs
    # ecarts ne different qu'a tau pres : une seule amplitude est affichee,
    # celle de la premiere annee designee qui ne s'ecrit pas 0,0 (aucune
    # selection de maximum), pour ne pas faire paraitre deux valeurs
    # d'arrondi d'ecarts indiscernables.
    # Meme signe : une valeur ; signes differents : l'amplitude commune avec
    # le signe de chaque annee, retrait de chacune pris isolement ; amplitude
    # arrondie a 0,0 : phrase sans signe, comme pour une seule annee.
    else if (length(ip) > 1L) {
      sg <- sign(e[ip])
      # Amplitudes formatees : 'moins de 0,05 %' seulement si toutes
      # s'ecrivent 0,0 ; sinon amplitude de la premiere annee designee qui ne
      # s'ecrit pas 0,0, choix de chaine sans calcul. Un ecart exactement nul
      # (sign = 0) s'imprimerait '+0,0' a cote d'une amplitude non nulle : cas
      # que la designation du moteur ne produit pas (ecarts egaux a tau pres,
      # toutes les annees s'ecrivent alors 0,0).
      fa <- .num_fr(abs(100 * e[ip]), "%.1f")
      v <- .num_fr(sg * abs(100 * e[ip[match(TRUE, fa != "0,0", nomatch = 1L)]]), "%+.1f")
      sprintf(paste("Ann&eacute;es les plus influentes, d'influence &eacute;gale &agrave; la",
                    "pr&eacute;cision num&eacute;rique pr&egrave;s : %s et %d ; le retrait de",
                    "chacune d&eacute;place sigma_USP de %s."),
              paste(d$t[utils::head(ip, -1L)], collapse = ", "), d$t[utils::tail(ip, 1L)],
              if (all(fa == "0,0"))
                "<b>moins de 0,05 %</b> en valeur absolue"
              else if (length(unique(sg)) == 1L) sprintf("<b>%s %%</b>", v[1L])
              else sprintf("%s et <b>%s %%</b> respectivement",
                           paste0("<b>", utils::head(v, -1L), " %</b>", collapse = ", "),
                           utils::tail(v, 1L)))
    }
    else "Ann&eacute;e la plus influente non d&eacute;termin&eacute;e.",
    phrase_ne)
  sprintf(paste(
    "%s%s <b>%d</b>",
    "au-del&agrave; du rep&egrave;re de levier (2k/T = %s). %s Un levier &eacute;lev&eacute;",
    "seul n'est pas probl&eacute;matique : c'est sa combinaison avec un r&eacute;sidu",
    "important, mesur&eacute;e par la distance de Cook, qui l'est."),
    cook, if (is.null(pd$influence_motif)) " et" else "", nl, .num_fr(d$repere_levier[1], "%.3f"),
    jack)
}

# =============================================================================
#  RAPPORT FIGE (HTML AUTONOME)
#
#  rapport_html() ecrit un document HTML unique, sans aucune ressource
#  externe, qui fige l'objet res renvoye par run_engine() : donnees, controles,
#  parametre, tests retenus par la selection, tests exclus en annexe,
#  graphiques. Il ne relance aucun calcul et ne lit jamais la saisie courante.
#  Aucune primitive Shiny ; htmltools n'est appele que dans la branche des
#  graphiques interactifs.
#
#  Graphiques :
#    - interactif = TRUE et plotly installe : widgets plotly, dont les
#      dependances JavaScript et CSS sont integrees dans le document (balises
#      <script> et <style>), sans pandoc ;
#    - sinon : PNG produits par les branches base R des plot_*(), integres en
#      base64 (encodeur en R base ci-dessous) ;
#    - sans peripherique PNG (capabilities("png") FALSE) : un bandeau explicite
#      remplace les graphiques, sans erreur.
# =============================================================================

# Identite du code : version declaree dans DESCRIPTION et md5 des octets de
# R/engine.R et de R/charger_moteur.R (le resultat depend des deux : le
# chargeur fixe la chaine d'environnements du moteur, ADR 0016 ; ADR 0009,
# annotation du 02/11/2026, #397). Relevee par l'application au demarrage, au
# moment ou elle charge le moteur ; une seule heure de releve pour les deux
# empreintes. .gitattributes impose des fins de ligne LF dans l'arbre de
# travail : le md5 porte sur le contenu des fichiers versionnes.
identite_code <- function(racine = ".") {
  desc <- file.path(racine, "DESCRIPTION")
  eng  <- file.path(racine, "R", "engine.R")
  chg  <- file.path(racine, "R", "charger_moteur.R")
  list(version = if (file.exists(desc)) unname(read.dcf(desc, fields = "Version")[1, 1])
                 else NA_character_,
       md5_engine = if (file.exists(eng)) unname(as.character(tools::md5sum(eng)))
                    else NA_character_,
       md5_chargeur = if (file.exists(chg)) unname(as.character(tools::md5sum(chg)))
                      else NA_character_,
       releve = format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z"))
}

# Lignes du journal d'execution qui restituent l'identite du code (#584) :
# version (DESCRIPTION), md5 de R/engine.R et de R/charger_moteur.R, heure du
# releve, lues dans les champs de identite_code() (relevee au chargement du
# moteur, ADR 0009, point 4), sans calcul ni nouvelle lecture de fichier : la
# version et les empreintes se relevent ainsi a l'ecran, comme dans l'en-tete
# du rapport fige. Texte brut (le journal est un
# verbatimTextOutput), libelles ASCII alignes sur ceux de app.R (21 colonnes
# avant les deux-points) ; champ absent, NULL ou NA (fichier introuvable au
# releve) : tiret. identite = NULL : quatre tirets.
texte_identite_code <- function(identite = NULL) {
  val <- function(nom) {
    x <- identite[[nom]]
    if (length(x) == 0L || isTRUE(is.na(x[1L]))) "\u2013" else as.character(x[1L])
  }
  c(paste("Version de l'outil   :", val("version"), "(DESCRIPTION)"),
    paste("md5 R/engine.R       :", val("md5_engine")),
    paste("md5 charger_moteur.R :", val("md5_chargeur")),
    paste("Releve du code       :", val("releve")))
}

# Encodage base64 (RFC 4648, alphabet standard, remplissage "=") en R base.
# Trois octets (24 bits) donnent quatre caracteres de 6 bits.
.B64 <- c(LETTERS, letters, as.character(0:9), "+", "/")
encoder_base64 <- function(octets) {
  v <- as.integer(octets); n <- length(v)
  if (!n) return("")
  reste <- n %% 3L
  if (reste) v <- c(v, rep(0L, 3L - reste))
  m <- matrix(v, nrow = 3L)
  i <- rbind(bitwShiftR(m[1, ], 2L),
             bitwOr(bitwShiftL(bitwAnd(m[1, ], 3L), 4L), bitwShiftR(m[2, ], 4L)),
             bitwOr(bitwShiftL(bitwAnd(m[2, ], 15L), 2L), bitwShiftR(m[3, ], 6L)),
             bitwAnd(m[3, ], 63L))
  s <- .B64[as.vector(i) + 1L]
  if (reste) s[length(s) - seq_len(3L - reste) + 1L] <- "="
  paste(s, collapse = "")
}

.echap_html <- function(x) {
  x <- gsub("&", "&amp;", x, fixed = TRUE)
  x <- gsub("<", "&lt;", x, fixed = TRUE)
  gsub(">", "&gt;", x, fixed = TRUE)
}
.txt <- function(x) ifelse(is.na(x), "\u2013", .echap_html(as.character(x)))
# Valeur scalaire d'un champ de metadata pour l'en-tete du rapport fige :
# tiret si le champ est absent (NULL ou longueur nulle, cas d'un objet relu
# et nettoye par nettoyer() de tests/outils_tests.R, issue #263), sinon f(x).
# Garantit une chaine de longueur 1, pour que cles et vals restent alignes ;
# evite aussi format(NULL, ...), qui vaut la chaine "NULL". Champ present
# mais NA (scalaire) : tiret, teste avant f(), qui ecrirait "NA" ou "NA s"
# (sprintf("%.2f", NA) vaut "NA").
.ou_tiret <- function(x, f = .txt) {
  if (length(x) == 0L || (length(x) == 1L && isTRUE(is.na(x)))) return("\u2013")
  v <- f(x)
  if (length(v) != 1L || is.na(v)) "\u2013" else v
}

.bandeau_html <- function(texte, classe = "avert")
  sprintf("<div class='%s'>%s</div>", classe, texte)

.table_kv <- function(cles, valeurs) {
  d <- data.frame(a = cles, b = valeurs, stringsAsFactors = FALSE)
  names(d) <- c("\u00c9l\u00e9ment", "Valeur")
  html_table(d, classe = "data kv")
}

# Graphiques, dans l'ordre des onglets de l'application, avec leurs notes.
# h = hauteur en pixels ; plein = pleine largeur (sinon demi-largeur).
.graphiques_rapport <- function(res) {
  pd <- res$plots_data
  g <- function(f, h = 330, plein = FALSE) list(f = f, h = h, plein = plein)
  if (identical(res$metadata$methode, "reserve2")) return(list(
    list(titre = "Ajustement", note = NULL,
         g = list(g(function() plot_mw_facteurs(pd)), g(function() plot_mw_reserve(pd)))),
    list(titre = "M1 - r\u00e9gressions", note = note_m1(pd),
         g = list(g(function() plot_mw_regressions(pd), 560, TRUE),
                  g(function() plot_mw_origine(pd)),
                  g(function() plot_mw_alpha(pd)))),
    list(titre = "M2 - variance", note = NULL,
         g = list(g(function() plot_mw_residus_C(pd)), g(function() plot_mw_residus_dev(pd)))),
    list(titre = "M3 - ind\u00e9pendance", note = NULL,
         g = list(g(function() plot_mw_residus_acc(pd)), g(function() plot_mw_residus_cal(pd)))),
    list(titre = "M5 - normalit\u00e9 (diagnostic)", note = NULL,
         # Pleine largeur et memes hauteurs que l'onglet de l'application
         # (onglet_m5_mw(), #582) : la legende verticale de plot_boot_sigma()
         # laisse sinon une zone de trace trop etroite ; le QQ-plot a 420 px,
         # comme g_qq, pour ne pas etre aplati, et la distribution bootstrap a
         # 420 px, comme g_boot (decision du mainteneur).
         g = list(g(function() plot_mw_qq(pd), 420, TRUE), g(function() plot_boot_sigma(pd), 420, TRUE))),
    list(titre = "Influence et leviers", note = note_influence_mw(pd),
         g = list(g(function() plot_mw_levier(pd), 380), g(function() plot_mw_contributions(pd), 380),
                  g(function() plot_mw_dfbeta(pd), 330, TRUE)))))
  ns <- note_surface(pd)
  list(
    list(titre = "Donn\u00e9es", note = NULL,
         g = list(g(function() plot_ajustement(pd)), g(function() plot_ratio(pd)))),
    list(titre = "H2 - variance", note = note_bandes(pd, "spread"),
         g = list(g(function() plot_qq2ech(pd)), g(function() plot_spread(pd)),
                  g(function() plot_residus(pd), 330, TRUE))),
    list(titre = "H3 - normalit\u00e9", note = note_bandes(pd, "qq"),
         g = list(g(function() plot_qqnorm(pd), 420, TRUE))),
    list(titre = "Surface objectif",
         note = if (!is.null(ns)) list(html = ns$html, classe = if (ns$alerte) "avert" else "ok",
                                       aide = ns$aide),
         g = list(g(function() plot_surface_objectif(pd), 520, TRUE),
                  g(function() plot_coupe_delta(pd), 250), g(function() plot_profil_delta(pd), 250))),
    list(titre = "Influence et leviers", note = note_influence(pd),
         g = list(g(function() plot_influence_levier(pd), 380), g(function() plot_influence_cook(pd), 380),
                  g(function() plot_influence_sigma(pd), 330, TRUE))),
    list(titre = "Incertitude d'estimation", note = NULL,
         g = list(g(function() plot_boot_sigma(pd), 420, TRUE))))
}

# Un graphique fige en PNG (branche base R), integre en base64. Toute erreur
# de trace est convertie en bandeau : le rapport n'echoue jamais sur un
# graphique.
# Virgule decimale (#236) : OutDec = "," le temps du trace, pour les
# graduations des axes et les nombres ecrits par les fonctions graphiques de
# base ; restaure en sortie.
.graphique_png <- function(gr) {
  largeur <- if (isTRUE(gr$plein)) 1000 else 560
  fichier <- tempfile(fileext = ".png")
  on.exit(unlink(fichier), add = TRUE)
  ancien <- options(OutDec = ",")
  on.exit(options(ancien), add = TRUE)
  r <- tryCatch({
    grDevices::png(fichier, width = largeur, height = gr$h)
    dev <- grDevices::dev.cur()
    tryCatch({ gr$f(); TRUE }, finally = grDevices::dev.off(dev))
  }, error = function(e) conditionMessage(e))
  if (!isTRUE(r) || !file.exists(fichier) || !isTRUE(file.info(fichier)$size > 0))
    return(.bandeau_html(paste("Graphique indisponible :", .echap_html(as.character(r)))))
  sprintf("<img class='graphe' alt='graphique' src='data:image/png;base64,%s'>",
          encoder_base64(readBin(fichier, "raw", file.info(fichier)$size)))
}

# Un graphique interactif : l'objet plotly lui-meme, dont la hauteur est fixee.
.graphique_widget <- function(gr) {
  p <- tryCatch(gr$f(), error = function(e) e)
  if (inherits(p, "error"))
    return(.bandeau_html(paste("Graphique indisponible :", .echap_html(conditionMessage(p)))))
  if (!inherits(p, "htmlwidget"))
    return(.bandeau_html("Graphique indisponible : objet plotly attendu."))
  p$height <- gr$h
  p
}

.graphique <- function(gr, mode) {
  cellule <- function(x) list(sprintf("<div class='%s'>", if (isTRUE(gr$plein)) "cel plein" else "cel"),
                              x, "</div>")
  switch(mode,
         plotly = cellule(.graphique_widget(gr)),
         png    = cellule(.graphique_png(gr)),
         list())
}

# Integration inline des dependances resolues d'un rendu htmltools : chaque
# script dans une balise <script>, chaque feuille de style dans <style>. Une
# dependance sans fichier local, avec des pieces jointes (polices, images) ou
# dont le contenu fermerait prematurement sa balise fait echouer l'integration
# (le rapport retombe alors sur les PNG).
.dependances_inline <- function(deps) {
  deps <- htmltools::resolveDependencies(deps)
  out <- character(0)
  lire <- function(base, s) {
    if (is.list(s)) s <- s$src
    f <- file.path(base, s)
    if (!file.exists(f)) stop(sprintf("fichier de dependance absent : %s", f))
    txt <- rawToChar(readBin(f, "raw", file.info(f)$size))
    Encoding(txt) <- "UTF-8"
    txt
  }
  for (d in deps) {
    base <- if (!is.null(d$package)) system.file(d$src$file, package = d$package)
            else d$src$file
    if (is.null(base) || !nzchar(base) || !dir.exists(base))
      stop(sprintf("dependance %s sans copie locale", d$name))
    if (length(d$attachment) || length(d$head))
      stop(sprintf("dependance %s avec pieces jointes ou en-tete brut", d$name))
    etiq <- .echap_html(paste(d$name, d$version))
    for (s in d$stylesheet) {
      txt <- lire(base, s)
      if (grepl("</style", txt, ignore.case = TRUE))
        stop(sprintf("%s contient </style", d$name))
      out <- c(out, sprintf("<style data-dependance=\"%s\">\n%s\n</style>", etiq, txt))
    }
    for (s in d$script) {
      txt <- lire(base, s)
      if (grepl("</script", txt, ignore.case = TRUE))
        stop(sprintf("%s contient </script", d$name))
      out <- c(out, sprintf("<script data-dependance=\"%s\">\n%s\n</script>", etiq, txt))
    }
  }
  out
}

CSS_RAPPORT <- paste0("
body { font-family: 'Segoe UI', Helvetica, Arial, sans-serif; color:#1B2631;
       max-width:1180px; margin:18px auto; padding:0 16px; background:#FDFEFE; }
h1 { color:#00468C; font-size:24px; margin-bottom:4px; }
h2 { color:#00468C; font-size:19px; border-bottom:2px solid #00468C;
     padding-bottom:3px; margin-top:30px; }
h3 { color:#00468C; font-size:15.5px; margin:14px 0 4px; }
.bloc { background:#fff; border:1px solid #E5E8E8; border-radius:6px;
        padding:10px 14px; margin-bottom:12px; }
.cle { font-size:26px; font-weight:700; color:#B03A2E; }
.avert { background:#FEF9E7; border-left:4px solid #B9770E; padding:9px 12px;
         margin:8px 0; font-size:13px; }
.err { background:#FDEDEC; border-left:4px solid #922B21; padding:9px 12px;
       margin:8px 0; font-size:13px; }
.ok { color:#1E8449; margin:8px 0; font-size:13px; }
.gel { background:#EBF5FB; border-left:4px solid #00468C; padding:9px 12px;
       margin:8px 0; font-size:13px; }
.gris { color:#7F8C8D; font-size:12px; }
table.data { border-collapse:collapse; font-size:12.5px; margin:6px 0 10px; width:100%; }
table.data th { background:#EBF5FB; color:#00468C; text-align:left; padding:4px 6px;
                border-bottom:1px solid #AEB6BF; }
table.data td { padding:3px 6px; border-bottom:1px solid #EAECEE; vertical-align:top; }
table.kv td:first-child { width:34%; font-weight:600; }
.entete-groupe { border-left:4px solid #00468C; padding-left:10px; margin:14px 0 6px; }
.grille { display:flex; flex-wrap:wrap; gap:12px; }
.cel { flex:1 1 calc(50% - 12px); min-width:320px; }
.cel.plein { flex-basis:100%; }
img.graphe { max-width:100%; height:auto; border:1px solid #EAECEE; }
code { font-size:12px; }
/* Vue Detail du rapport (#584) : tableau de 20 colonnes dans un cadre qui defile
   horizontalement a l'ecran plutot que de deborder de la page ; a l'impression,
   regles de CSS_IMPRESSION_DETAIL (A4 portrait ou paysage), la page prenant toute
   la largeur utile (marges du corps retirees). */
.defil-detail { overflow-x:auto; }
@media print { body { max-width:none; margin:0; padding:0; } }
", CSS_IMPRESSION_DETAIL)

# Impression des graphiques plotly, ecrite une seule fois pour l'application
# (app.R) et pour le rapport fige interactif (rapport_html(), mode plotly ;
# #727) : une regle d'ecran, des regles @media print et un script. Sans eux,
# plotly garde sur papier la largeur en pixels de l'ecran (bord droit coupe) et
# le canevas WebGL de la surface est imprime vide.
CSS_IMPRESSION_GRAPHES <- "
    /* Graphique WebGL a l'impression (#576) : le bloc de remplacement (image ou
       mention) que pose JS_IMPRESSION_GRAPHES n'existe que le temps de
       l'impression ; il reste masque a l'ecran. */
    .impr-gl { display:none; }
    @media print {
      /* Graphiques plotly (#566) : plotly fixe en pixels la largeur de ses
         calques SVG au dernier affichage a l'ecran ; sur papier, un graphique
         plus large que la zone utile etait coupe a droite. Le script
         JS_IMPRESSION_GRAPHES (beforeprint) pose sur chaque graphique
         data-impression, un viewBox sur ses calques SVG et deux variables
         (largeur et rapport naturels) ; ici, le conteneur se limite a la
         largeur utile (jamais agrandi : max-width = largeur naturelle) et le
         dessin suit, a proportions conservees. Hors impression, ni attribut
         ni viewBox : ecran inchange. */
      .js-plotly-plot { break-inside:avoid; }
      .js-plotly-plot[data-impression] { height:auto !important; }
      .js-plotly-plot[data-impression] .svg-container { width:100% !important;
        max-width:var(--impr-largeur); height:auto !important;
        aspect-ratio:var(--impr-ratio); }
      .js-plotly-plot[data-impression] svg.main-svg { width:100% !important;
        height:100% !important; }
      /* Graphique WebGL (surface 3D, #576) : le canevas WebGL est imprime vide
         (mesure : image integree au PDF de 2,5 Ko, transparente, dans
         Chromium sans option graphique). Le graphique est remplace par une
         image de lui-meme, prise a l'ecran apres son rendu, ou, faute d'image
         fiable, par une mention neutre (sans renvoi a l'ecran, que WebGL soit
         disponible ou non) ; jamais un cadre vide. */
      .js-plotly-plot[data-impr-gl] { height:auto !important; }
      .js-plotly-plot[data-impr-gl] > :not(.impr-gl) { display:none !important; }
      .js-plotly-plot[data-impr-gl] > .impr-gl { display:block; }
      .impr-gl img { display:block; width:100%; max-width:var(--impr-largeur);
        height:auto; }
      .impr-gl-mention { border:1px dashed #888; padding:12px 16px; margin:8px 0;
        color:#333; font-size:10pt; }
    }
"
# Impression des graphiques plotly (#566) : prepare le dessin avant la mise
# en page d'impression (beforeprint, et le changement de media print pour les
# navigateurs sans beforeprint), le remet tel quel apres (afterprint). Aucun
# calcul : lecture de la taille deja affichee par plotly.
# Graphique WebGL (surface 3D, #576) : beforeprint est synchrone, alors que
# Plotly.toImage est asynchrone. L'image est donc prise a l'avance, apres
# chaque rendu du graphique (evenements plotly, fin d'un geste de la souris,
# delai de 800 ms) ; a beforeprint, elle remplace le graphique si elle est
# prete et a jour, sinon une mention neutre, exacte aussi sans WebGL (ni
# renvoi a l'ecran, ni "surface 3D" : le graphique peut etre autre chose).
# Un geste interrompu (pointercancel, lostpointercapture) leve le drapeau
# comme pointerup. Aucun calcul : image du graphique tel que plotly l'affiche.
JS_IMPRESSION_GRAPHES <- r"---(
    (function() {
      function estGL(g) { return !!g.querySelector('.gl-container canvas'); }
      function planifier(g) {
        var e = g.__impr || (g.__impr = { seq: 0, pret: false, t: null, img: null });
        e.seq++; e.pret = false; clearTimeout(e.t);
        if (e.geste) return;
        e.t = setTimeout(function() { capturer(g); }, 800);
      }
      function capturer(g) {
        var e = g.__impr, n = e.seq, w = g.offsetWidth, h = g.offsetHeight;
        if (!(w > 0 && h > 0) || !window.Plotly || !window.Plotly.toImage) return;
        try {
          window.Plotly.toImage(g, { format: 'png', width: w, height: h, scale: 2 })
            .then(function(u) {
              var im = new Image();
              im.src = u;
              return im.decode().then(function() {
                if (n !== e.seq) return;
                im.alt = 'Image du graphique prise \u00e0 l\u2019\u00e9cran';
                e.img = im; e.w = w; e.h = h; e.pret = true;
              });
            })
            .catch(function() { if (n === e.seq) e.pret = false; });
        } catch (err) { e.pret = false; }
      }
      function armer() {
        document.querySelectorAll('.js-plotly-plot').forEach(function(g) {
          // Le clone cache que Plotly.toImage cree n'a pas d'id : exclu.
          if (!g.id || g.__imprArme || typeof g.on !== 'function' || !estGL(g)) return;
          g.__imprArme = true;
          ['plotly_afterplot', 'plotly_relayout', 'plotly_restyle'].forEach(function(ev) {
            g.on(ev, function() { planifier(g); }); });
          g.addEventListener('pointerdown', function() {
            if (g.__impr) { g.__impr.geste = true; g.__impr.pret = false;
                            clearTimeout(g.__impr.t); } });
          planifier(g);
        });
      }
      // Camera vivante du graphique WebGL, ou null. Lit une propriete INTERNE de
      // plotly.js (_fullLayout.scene._scene.getCamera, plotly.js 2.11.1 de plotly
      // 4.10.4), non documentee : si elle disparait, la lecture rend null, le
      // repli est planifier(g) seul, et l'image peut alors montrer l'ancien
      // angle apres une rotation terminee hors du canevas.
      function cameraVivante(g) {
        try {
          var f = g._fullLayout, s = f && f.scene && f.scene._scene;
          if (!(s && typeof s.getCamera === 'function')) return null;
          var c = s.getCamera();
          if (!(c && c.eye && c.center && c.up)) return null;
          var v = function(o) { return { x: o.x, y: o.y, z: o.z }; };
          return { eye: v(c.eye), center: v(c.center), up: v(c.up) };
        } catch (err) { return null; }
      }
      function memeCamera(a, b) {
        if (!(a && b && a.eye && a.center && a.up && b.eye && b.center && b.up)) return false;
        return ['eye', 'center', 'up'].every(function(k) {
          return ['x', 'y', 'z'].every(function(d) {
            return Math.abs(a[k][d] - b[k][d]) <= 1e-9; }); });
      }
      // Souris relachee hors du canevas : gl3d ne reporte pas la camera dans
      // layout.scene.camera et n'emet aucun plotly_relayout ; Plotly.toImage
      // redessine depuis layout. Si la camera vivante differe de celle du layout,
      // un relayout la reporte (il replanifie la capture par plotly_relayout,
      // sans nouveau geste) ; sinon, ou en cas d'echec, planifier(g) seul.
      function finGesteGL(g) {
        var c = cameraVivante(g), l = g.layout && g.layout.scene && g.layout.scene.camera;
        if (!l && g._fullLayout && g._fullLayout.scene) l = g._fullLayout.scene.camera;
        if (!c || memeCamera(c, l) || !window.Plotly || !window.Plotly.relayout) {
          planifier(g); return;
        }
        try {
          Promise.resolve(window.Plotly.relayout(g, { 'scene.camera': c }))
            .catch(function() { planifier(g); });
        } catch (err) { planifier(g); }
      }
      function finGeste() {
        document.querySelectorAll('.js-plotly-plot').forEach(function(g) {
          if (g.__impr && g.__impr.geste) { g.__impr.geste = false; finGesteGL(g); }
        });
      }
      ['pointerup', 'pointercancel', 'lostpointercapture'].forEach(function(ev) {
        document.addEventListener(ev, finGeste, true); });
      new MutationObserver(armer).observe(document.documentElement,
        { childList: true, subtree: true });
      function remplacerGL(g) {
        if (!estGL(g) || g.querySelector('.impr-gl')) return;
        var e = g.__impr, b = document.createElement('div');
        b.className = 'impr-gl';
        if (e && e.pret && e.img) {
          g.style.setProperty('--impr-largeur', e.w + 'px');
          b.appendChild(e.img);
        } else {
          b.className += ' impr-gl-mention';
          b.textContent = 'Graphique interactif non reproduit \u00e0 l\u2019impression.';
        }
        g.appendChild(b);
        g.setAttribute('data-impr-gl', '1');
      }
      function preparer() {
        document.querySelectorAll('.js-plotly-plot').forEach(remplacerGL);
        document.querySelectorAll('.js-plotly-plot').forEach(function(g) {
          var c = g.querySelector('.svg-container');
          if (!c) return;
          // Seulement si la taille posee par plotly est en px (sinon, rien).
          if (!/px$/.test(c.style.width) || !/px$/.test(c.style.height)) return;
          var w = parseFloat(c.style.width), h = parseFloat(c.style.height);
          if (!(w > 0 && h > 0)) return;
          g.querySelectorAll('svg.main-svg').forEach(function(s) {
            s.setAttribute('viewBox', '0 0 ' + w + ' ' + h); });
          g.style.setProperty('--impr-largeur', w + 'px');
          g.style.setProperty('--impr-ratio', w + ' / ' + h);
          g.setAttribute('data-impression', '1');
        });
      }
      function restaurer() {
        document.querySelectorAll('.js-plotly-plot[data-impr-gl]').forEach(function(g) {
          g.removeAttribute('data-impr-gl');
          g.style.removeProperty('--impr-largeur');
          g.querySelectorAll(':scope > .impr-gl').forEach(function(b) { b.remove(); });
        });
        document.querySelectorAll('.js-plotly-plot[data-impression]').forEach(function(g) {
          g.removeAttribute('data-impression');
          g.style.removeProperty('--impr-largeur');
          g.style.removeProperty('--impr-ratio');
          g.querySelectorAll('svg.main-svg').forEach(function(s) {
            s.removeAttribute('viewBox'); });
        });
      }
      window.addEventListener('beforeprint', preparer);
      window.addEventListener('afterprint', restaurer);
      if (window.matchMedia) {
        var mp = window.matchMedia('print');
        var ecoute = function(e) { if (e.matches) preparer(); else restaurer(); };
        if (mp.addEventListener) mp.addEventListener('change', ecoute);
        else if (mp.addListener) mp.addListener(ecoute);
      }
    })();
)---"

# rapport_html(res, selection, chemin, interactif, identite)
#   res        objet renvoye par run_engine(), ok = TRUE (sinon erreur)
#   selection  data.frame de selection (cle, garde), aligne sur
#              engine_table_tests(res) ; NULL = selection_defaut()
#   chemin     fichier HTML a ecrire
#   interactif TRUE = graphiques plotly si le paquet est installe
#   identite   liste (version, md5_engine, md5_chargeur, releve) de identite_code()
# Valeur (invisible) : chemin, taille en octets, mode graphique effectif
# ("plotly", "png" ou "aucun"), nombre de lignes et de tests retenus,
# empreintes.
rapport_html <- function(res, selection, chemin, interactif = TRUE, identite = NULL) {
  if (!inherits(res, "usp_engine") || !isTRUE(res$ok))
    stop("rapport_html() : resultat absent ou refuse par le moteur ; aucun rapport a figer.")
  tb <- engine_table_tests(res)
  if (is.null(selection)) selection <- selection_defaut(tb)
  retenu <- filtrer_selection(tb, selection)    # refuse une selection non alignee
  m <- res$metadata; p <- res$parametre_final
  mw <- identical(m$methode, "reserve2")
  empr <- engine_empreinte(res)
  genere <- format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")

  # --- Mode graphique ---------------------------------------------------------
  png_ok <- isTRUE(capabilities("png"))
  mode <- if (isTRUE(interactif) && .plotly_dispo()) "plotly" else if (png_ok) "png" else "aucun"
  note_mode <- NULL
  if (isTRUE(interactif) && mode != "plotly")
    note_mode <- "Graphiques interactifs demand\u00e9s, mais le paquet plotly est absent."

  construire <- function(mode) {
    if (mode == "png") {
      ancien <- options(usp.graphiques_base = TRUE)
      on.exit(options(ancien), add = TRUE)
    }
    B <- list()
    ajout <- function(...) B[[length(B) + 1L]] <<- list(...)

    # --- 1. En-tete de gel ----------------------------------------------------
    lig_mc <- texte_p_mc_regime(res)
    libelle_methode <- switch(m$methode,
      premium  = "risque de prime (annexe XVII, section B)",
      reserve1 = "risque de r\u00e9serve n\u00b0 1 (annexe XVII, section C)",
      reserve2 = "risque de r\u00e9serve n\u00b0 2, Merz-W\u00fcthrich (annexe XVII, section D)",
      m$methode)
    # Date de reference du calcul et texte applicable (issue #504, ADR 0019,
    # point 7 ; docs/exigences.md, paragraphe 5.6), apres l'horodatage et
    # avant la methode, lus dans res$metadata. Un objet sans date de
    # reference ou sans texte applicable (absent, NA ; objet relu produit
    # avant #504) n'a pas de rapport : la trace du parametre standard
    # (.engine_trace_sigma(), ADR 0019, point 5) le refuse par une erreur,
    # levee par engine_parametre_standard() (via table_parametre_standard(),
    # ici meme) ou par engine_derogations(). Le tiret de .ou_tiret() n'est
    # garde que par robustesse. Le texte est designe par le dernier acte
    # modificatif du reglement delegue (UE) 2015/35 qui change le parametre
    # standard (CONTEXT.md, "Texte applicable") : son libelle est celui de la ligne
    # "Texte applicable au parametre standard" d'engine_parametre_standard(),
    # repris tel quel (via table_parametre_standard(), comme la nature des
    # donnees ci-dessous), sans etre recompose ici ; ligne introuvable :
    # tiret. Le detail (declarations, facteur NP) est en section 4.
    cles <- c("Horodatage du calcul (run_engine)", "Dur\u00e9e du calcul",
              "G\u00e9n\u00e9ration du pr\u00e9sent rapport",
              "Date de r\u00e9f\u00e9rence du calcul",
              "Texte applicable au param\u00e8tre standard",
              "M\u00e9thode", "P\u00e9rim\u00e8tre", "Segment",
              if (mw) "Profondeur (I + 1 ann\u00e9es de survenance)" else "Profondeur T",
              "R\u00e9plications B",
              paste("Granularit\u00e9 nominale d'une p-value Monte-Carlo unilat\u00e9rale,",
                    "1/(B+1) sur B nominal (bilat\u00e9rale : 2/(B_eff+1), par statistique,",
                    "colonne \u00ab granularit\u00e9 MC \u00bb du d\u00e9tail des tests)"),
              # Ligne d'en-tete de #240 (Q-A4-12 (B)) : absente pour reserve2
              # et pour un objet sans p_mc_regime.
              if (!is.null(lig_mc)) "P-values Monte-Carlo",
              "Seuil alpha des verdicts", "Graine (seed)", "Bar\u00e8me de cr\u00e9dibilit\u00e9",
              "sigma standard", "Nature des donn\u00e9es")
    # Champs absents d'un objet relu (#263) : tiret, comme pour segment.
    # Nombres en virgule decimale (#236) ; .num_fr_defaut() reproduit format(x).
    vals <- c(.ou_tiret(m$horodatage, function(x) format(x, "%Y-%m-%d %H:%M:%S %Z")),
              .ou_tiret(m$duree_sec, function(x) paste(.num_fr(x, "%.2f"), "s")), genere,
              .ou_tiret(m$date_reference),
              .ou_tiret(m$texte_applicable, function(x) {
                tp <- table_parametre_standard(res)
                v <- tp$Valeur[tp$Grandeur == "Texte applicable au parametre standard"]
                if (length(v) == 1L) paste0(.txt(v), " ; d\u00e9tail : section 4") else NA
              }),
              paste0("<code>", m$methode, "</code> \u2014 ", libelle_methode),
              paste("annexe", m$annexe),
              if (is.null(m$segment)) "\u2013" else paste0(m$segment, " \u2014 ", .txt(m$libelle_segment)),
              paste0(.ou_tiret(m$T, as.character),
                     if (!is.null(lib_prof <- libelle_derogation(res, "profondeur")))
                       paste0(" \u2014 <b>", .echap_html(lib_prof), "</b>")),
              .ou_tiret(m$B, as.character),
              .ou_tiret(res$bootstrap$granularite, function(x) .num_fr(x, digits = 6)),
              if (!is.null(lig_mc)) .txt(lig_mc),
              .ou_tiret(m$alpha, .num_fr_defaut),
              .ou_tiret(m$seed, function(x) format(x, scientific = FALSE)),
              paste0(.ou_tiret(m$bareme),
                     if (!is.null(lib_bareme <- libelle_derogation(res, "bareme")))
                       paste0(" \u2014 <b>", .echap_html(lib_bareme), "</b>")),
              paste0(.ou_tiret(m$sigma_standard, function(x) .num_fr(x, digits = 10)),
                     if (!is.null(lib_sigma <- libelle_derogation(res, "sigma_standard")))
                       paste0(" \u2014 <b>", .echap_html(lib_sigma), "</b>")),
              .txt(table_parametre_standard(res)$Valeur[1]))
    # Generateur et graines fixes (issue #37) : lignes absentes si le champ
    # manque dans metadata.
    gen <- valeurs_generateur(m)
    lib_gen <- c(generateur = "G\u00e9n\u00e9rateur al\u00e9atoire",
                 seed_loi_nulle_sw = "Graine de la loi nulle de Shapiro-Wilk",
                 seed_flux_regime = paste("Graine du flux compl\u00e9mentaire des p-values",
                                          "Monte-Carlo (r\u00e9gime int\u00e9rieur de delta estim\u00e9)"))
    cles <- c(cles, unname(lib_gen[names(gen)])); vals <- c(vals, .txt(unname(gen)))
    if (!mw) {
      cles <- c(cles, "Test d'\u00e9quivalence de la constante")
      # Marges absentes (objet relu et nettoye, #263) : tiret par .ou_tiret().
      vals <- c(vals, if (is.null(m$delta_equiv))
        sprintf("marge = %s de la perte moyenne (theta_equiv)", .ou_tiret(m$theta_equiv, .num_fr_defaut))
        else sprintf("marge Delta fix\u00e9e a priori = %s", .ou_tiret(m$delta_equiv, .num_fr_defaut)))
    }
    idt <- if (is.null(identite)) list(version = NA, md5_engine = NA, md5_chargeur = NA, releve = NA) else identite
    cles <- c(cles, "Version de R", "Version de l'outil (DESCRIPTION)")
    vals <- c(vals, .ou_tiret(m$version_R), .ou_tiret(idt$version))
    empreintes <- data.frame(
      a = c("Donn\u00e9es du calcul", "R\u00e9sultat du moteur", "Code du moteur (R/engine.R)",
            "Chargeur du moteur (R/charger_moteur.R)"),
      b = paste0("<code>", c(.ou_tiret(empr$donnees), .ou_tiret(empr$resultat),
                             .ou_tiret(idt$md5_engine), .ou_tiret(idt$md5_chargeur)),
                 "</code>"),
      c = c(paste("Texte canonique des donn\u00e9es du calcul (valeurs en %.17g, NA, fins de",
                  "ligne LF) ; ne d\u00e9pend que des valeurs. <code>engine_empreinte()</code>."),
            paste("Texte canonique de l'objet entier (valeurs en %.17g, textes en UTF-8, noms et",
                  "attributs), sans horodatage ni dur\u00e9e ;",
                  "stable sur une m\u00eame machine, <b>d\u00e9pend de la plateforme</b> :",
                  "ne se compare pas d'une machine \u00e0 l'autre. <code>engine_empreinte()</code>."),
            paste("Octets du fichier (fins de ligne LF impos\u00e9es par .gitattributes),",
                  "relev\u00e9s le", .ou_tiret(idt$releve), "au chargement du moteur par l'application."),
            paste("Octets du fichier (fins de ligne LF impos\u00e9es par .gitattributes),",
                  "relev\u00e9s le", .ou_tiret(idt$releve), "au chargement du moteur par l'application ;",
                  "le chargeur fixe la cha\u00eene d'environnements du moteur.")),
      stringsAsFactors = FALSE)
    names(empreintes) <- c("Objet", "Empreinte md5", "Statut")
    # Invariant de l'en-tete (#263) : une valeur par cle.
    if (length(cles) != length(vals))
      stop(sprintf("rapport_html() : en-tete desaligne (%d cles, %d valeurs).",
                   length(cles), length(vals)))
    ajout("<h1>Rapport fig\u00e9 \u2014 param\u00e8tres propres \u00e0 l'entreprise (USP)</h1>",
          paste("<div class='gris'>Solvabilit\u00e9 II, r\u00e8glement d\u00e9l\u00e9gu\u00e9 (UE) 2015/35,",
                "art. 218-220 et annexe XVII</div>"),
          paste("<div class='gel'>Ce document fige l'objet renvoy\u00e9 par <code>run_engine()</code>",
                "tel qu'il \u00e9tait en m\u00e9moire lors de sa g\u00e9n\u00e9ration. Il ne relance aucun",
                "calcul ; les donn\u00e9es restitu\u00e9es sont celles du calcul, non la saisie en",
                "cours dans l'application.</div>"),
          "<h2 id='gel'>1. Identification du calcul</h2>", .table_kv(cles, vals),
          "<h3>Empreintes</h3>", html_table(empreintes, classe = "data"))

    # --- 2. Donnees -----------------------------------------------------------
    # Chaque valeur est ecrite isolement comme par as.character() (15 chiffres
    # significatifs), sans l'alignement des decimales que format() applique a
    # tout le vecteur, avec la virgule decimale (#236).
    num <- function(v) ifelse(is.na(v), "\u2013", .num_fr(v, digits = 15))
    if (mw) {
      tri <- res$triangle
      d <- data.frame(i = seq_len(nrow(tri)) - 1L, matrix(num(tri), nrow(tri)),
                      stringsAsFactors = FALSE)
      names(d) <- c("i \\ j", as.character(seq_len(ncol(tri)) - 1L))
      titre_d <- "Triangle de paiements cumul\u00e9s C(i,j) utilis\u00e9 par le calcul"
    } else {
      dd <- res$donnees
      d <- data.frame(t = dd$t, x_t = num(dd$xt), y_t = num(dd$yt), r = fmt_nb(dd$ratio, 6),
                      stringsAsFactors = FALSE)
      names(d)[4] <- "y_t / x_t"
      titre_d <- "S\u00e9ries x_t et y_t utilis\u00e9es par le calcul"
    }
    sd <- res$statistiques_descriptives
    ajout("<h2 id='donnees'>2. Donn\u00e9es</h2>", paste0("<h3>", titre_d, "</h3>"),
          html_table(d, classe = "data"),
          "<h3>Statistiques descriptives</h3>",
          html_table(data.frame(Grandeur = .txt(sd$grandeur), Valeur = fmt_nb(sd$valeur, 4),
                                stringsAsFactors = FALSE), classe = "data"))

    # --- 3. Controles et validation -------------------------------------------
    v <- res$validation
    ctr <- do.call(base::rbind, lapply(res$controles, function(t)
      data.frame(a = .txt(t$test), b = badge_verdict(t$verdict), c = .txt(t$detail),
                 stringsAsFactors = FALSE)))
    if (!is.null(ctr)) names(ctr) <- c("Contr\u00f4le", "Verdict", "D\u00e9tail")
    liste <- function(x) paste0("<ul>", paste0("<li>", .txt(x), "</li>", collapse = ""), "</ul>")
    ajout("<h2 id='controles'>3. Contr\u00f4les et validation</h2>",
          if (length(v$erreurs)) .bandeau_html(paste0("<b>Erreurs :</b>", liste(v$erreurs)), "err"),
          if (length(v$avertissements))
            .bandeau_html(paste0("<b>Avertissements :</b>", liste(v$avertissements)))
          else "<div class='ok'>Donn\u00e9es valides, sans avertissement.</div>",
          if (!is.null(ctr)) html_table(ctr, classe = "data"))

    # --- 4. Parametre retenu et calibration -----------------------------------
    # Intervalles bootstrap et note de couverture (issue #305, Q-D2-Fn-3 (A)),
    # textes partages avec l'onglet Calibration.
    tic <- textes_ic_bootstrap(res)
    cal <- res$calibration; cand <- res$candidats
    ajout("<h2 id='parametre'>4. Param\u00e8tre retenu et calibration</h2>",
          "<div class='bloc'>",
          sprintf("<div><span class='cle'>sigma_USP = %s</span></div>", .num_fr(p$sigma_usp, "%.4f")),
          sprintf("<div>soit %s %% par rapport au param\u00e8tre standard de %s</div>",
                  .num_fr(100 * p$variation_relative, "%+.1f"), .num_fr(p$sigma_standard, "%.4f")),
          if (!is.null(tic))
            paste0(sprintf("<div%s>%s</div>",
                           ifelse(seq_along(tic$lignes) == 1L, " style='margin-top:6px'", ""),
                           tic$lignes), collapse = ""),
          if (!is.null(tic))
            sprintf("<div class='gris' style='margin-top:4px'>%s</div>", .echap_html(tic$note)),
          sprintf("<div class='gris' style='margin-top:6px'>%s</div>", .echap_html(texte_formule(res))),
          "</div>",
          paste("<h3>Param\u00e8tre standard remplac\u00e9 (art. 218, paragraphe 1) et",
                "bar\u00e8me de cr\u00e9dibilit\u00e9 (annexe XVII, section G)</h3>"),
          # Bandeaux des derogations (issue #93) : une ligne par derogation
          # de engine_derogations() ; partie en gras reprise du libelle du
          # moteur, suivie d'une phrase explicative du sigma standard, qui ne
          # nomme pas l'annexe (issue #670, comme app.R).
          if (!is.null(lib_sigma <- libelle_derogation(res, "sigma_standard")))
            .bandeau_html(paste(paste0("<b>", .echap_html(lib_sigma), "</b>"),
                                ": le sigma standard du m\u00e9lange est une",
                                "saisie libre, et non le param\u00e8tre r\u00e9glementaire",
                                "(m\u00eame s'il en \u00e9gale la valeur) ; nature des donn\u00e9es :",
                                paste0(.txt(table_parametre_standard(res)$Valeur[1]), "."))),
          if (!is.null(lib_bareme <- libelle_derogation(res, "bareme")))
            .bandeau_html(paste0("<b>", .echap_html(lib_bareme), "</b>.")),
          # Troncature des annees fournies a la profondeur T (issue #104) :
          # ligne "profondeur" de engine_derogations() (n_fournies > T).
          if (!is.null(lib_prof <- libelle_derogation(res, "profondeur")))
            .bandeau_html(paste0("<b>", .echap_html(lib_prof), "</b>.")),
          html_table(local({ d <- table_parametre_standard(res); d[] <- lapply(d, .txt); d }),
                     classe = "data"),
          "<h3>Cha\u00eene de calibration</h3>",
          html_table(data.frame(Etape = .txt(cal$etape), Valeur = fmt_nb(cal$valeur, 5),
                                stringsAsFactors = FALSE), classe = "data"),
          "<h3>Valeurs candidates</h3>",
          html_table(data.frame(Variante = .txt(cand$variante), Valeur = fmt_nb(cand$valeur, 5),
                                Retenu = ifelse(cand$retenu, "<b>OUI</b>", ""),
                                stringsAsFactors = FALSE), classe = "data"),
          "<div class='grille'>")
    B[[length(B) + 1L]] <- .graphique(list(f = function() plot_calibration(res$candidats),
                                           h = 300, plein = FALSE), mode)
    # Meme tableau que l'onglet Calibration : tous les diagnostics ROB / M6,
    # retenus ou non par la selection.
    rob <- table_robustesse(tb)
    rob[] <- lapply(rob, .txt)
    ajout("</div>",
          "<h3>Robustesse du calibrage</h3>",
          "<section id='section-robustesse'>",
          "<div class='gris'>Tous les diagnostics de robustesse calcul\u00e9s par le moteur,",
          "ind\u00e9pendamment de la s\u00e9lection des tests retenus (comme l'onglet Calibration).</div>",
          html_table(rob, classe = "data"),
          "</section>")

    # --- 5. Tests retenus -----------------------------------------------------
    # Table brute : table_synthese_groupe() et table_detail_groupe() echappent
    # elles-memes les colonnes textuelles (pas de pre-echappement, qui les
    # doublerait en &amp;lt;).
    te <- tb
    te$cle <- vapply(te$famille, function(f) groupe_de(f)$cle, character(1))
    # Regle des verdicts en tete de la section (#498), jamais dans la section 3
    # des controles ; NULL (aucune ligne) si alpha est absent de metadata.
    # Repere de profondeur (#499) juste dessous, NULL (rien) si le champ du
    # moteur est vide ; le repere figure aussi, en clair, dans la liste de la section 3.
    ajout("<h2 id='tests-retenus'>5. Tests retenus</h2>",
          "<section id='section-tests-retenus'>",
          html_regle_verdicts(res),
          html_repere_profondeur(res),
          sprintf(paste(
            "<div class='gel'><b>Personnalisation de la restitution, sans effet sur le calcul.</b>",
            "Le moteur a calcul\u00e9 %d lignes (tests et diagnostics) ; la s\u00e9lection de",
            "l'application en restitue %d ci-dessous, les %d autres figurent en annexe avec leur",
            "verdict, le commentaire du moteur et le motif de leur exclusion.</div>"),
            nrow(tb), sum(retenu), sum(!retenu)),
          paste("<div class='gris'>Nature de la p-value retenue :",
                "<b style='color:#1E8449'>exacte</b> &gt; <b style='color:#00468C'>Monte-Carlo</b>",
                "&gt; p non simul\u00e9e (<b style='color:#B9770E'>asymptotique</b> ou",
                "<b style='color:#6E2C00'>approx. n fini</b>).",
                "Quand la p Monte-Carlo manque, la p non simul\u00e9e n'est jamais retenue",
                "\u00e0 sa place : sauf p exacte, la ligne ne porte aucune",
                "p-value retenue.",
                "La nature <b style='color:#6E2C00'>approx. n fini</b> (Anscombe-Glynn, T &gt;= 20)",
                "est une p non simul\u00e9e qui approche la loi de la statistique \u00e0 n fini",
                "sous \u00e9chantillon i.i.d. normal ; elle occupe le rang de l'asymptotique",
                "sans \u00eatre une loi limite, et ne vaut que si cette hypoth\u00e8se tient.",
                "Les p-values <b style='color:#7D3C98'>sous le mod\u00e8le auxiliaire pond\u00e9r\u00e9</b>",
                "(TOST) sont hors hi\u00e9rarchie : sauf \u00e9quivalence non d\u00e9montrable",
                "(r\u00e8gle R14 : ligne en diagnostic, p non retenue), elles ne sont retenues que",
                "faute de p exacte ou Monte-Carlo sous le mod\u00e8le r\u00e9glementaire, et ne",
                "sont pas exactes au sens de l'outil. La p du test de Pitman est exacte par",
                sprintf("permutation lorsque l'\u00e9num\u00e9ration est compl\u00e8te (T &lt;= %d),",
                        T_MAX_ENUM_PERMUTATION),
                "Monte-Carlo sinon.</div>"))
    sel <- te[retenu, , drop = FALSE]
    if (!nrow(sel)) ajout(.bandeau_html("Aucun test s\u00e9lectionn\u00e9."))
    for (k in cles_groupes()) {
      sub <- sel[sel$cle == k, , drop = FALSE]
      if (!nrow(sub)) next
      g <- groupe_de(sub$famille[1])
      nb <- table(factor(sub$verdict, levels = c("OK", "ALERTE", "ECHEC", "INFO")))
      ajout("<div class='entete-groupe'>",
            sprintf("<h3>%s</h3>", g$titre),
            sprintf("<div style='color:#555;font-size:12.5px'>%s</div>", .echap_html(g$sous)),
            sprintf("<div class='gris'><i>%s</i></div>", .echap_html(g$ref)),
            sprintf(paste("<div style='margin-top:5px'>%s %d &nbsp; %s %d &nbsp; %s %d &nbsp;",
                          "<span class='gris'>INFO</span> %d</div>"),
                    badge_verdict("OK"), nb[["OK"]], badge_verdict("ALERTE"), nb[["ALERTE"]],
                    badge_verdict("ECHEC"), nb[["ECHEC"]], nb[["INFO"]]),
            "</div>",
            "<div class='gris'>Synth\u00e8se</div>",
            html_table(table_synthese_groupe(sub), classe = "data"),
            "<div class='gris'>D\u00e9tail</div>",
            "<div class='defil-detail'>",
            html_table(table_detail_groupe(sub, boot = res$bootstrap), classe = "data"),
            "</div>")
    }
    ajout("</section>")

    # --- 6. Annexe : tests exclus ---------------------------------------------
    ex <- te[!retenu, , drop = FALSE]
    nom_base <- c(z = "r\u00e9sidus standardis\u00e9s z_t", r = "ratios bruts", commun = "base unique")
    motif <- ifelse(ex$variante == "secondaire",
                    "variante secondaire non conserv\u00e9e dans la s\u00e9lection",
                    "test non conserv\u00e9 dans la s\u00e9lection")
    # Commentaire du moteur (#178, point 2), comme dans la vue Detail de
    # l'onglet Tests ; vide ou colonne absente (objet anterieur) : tiret.
    com_ex <- if (is.null(ex$commentaire)) rep(NA_character_, nrow(ex)) else ex$commentaire
    com_ex[!is.na(com_ex) & !nzchar(trimws(com_ex))] <- NA_character_
    tab_ex <- if (nrow(ex)) {
      d <- data.frame(ex$cle, paste0("<span style='font-weight:600'>", .txt(ex$test), "</span>"),
                      unname(nom_base[ex$base]), .txt(ex$variante),
                      unname(vapply(ex$verdict, badge_verdict, character(1))),
                      fmt_p(ex$p_retenue),
                      unname(vapply(ex$nature_p, badge_nature, character(1))),
                      # Sens du test (#498, m3), apres Nature comme dans la
                      # section 5 ; sans coupure de ligne (#500).
                      .sans_coupure(.txt(ex$sens_du_test)),
                      unname(motif), .txt(com_ex), stringsAsFactors = FALSE, row.names = NULL)
      names(d) <- c("Groupe", "Test", "Base", "Variante", "Verdict", "p retenue", "Nature", "Sens",
                    "Motif", "Commentaire du moteur")
      html_table(d, classe = "data")
    }
    ajout("<h2 id='annexe-exclus'>6. Annexe \u2014 tests exclus de la restitution</h2>",
          "<section id='section-annexe-exclus'>",
          if (!nrow(ex))
            "<div class='ok'>Aucun test exclu : toutes les lignes calcul\u00e9es sont restitu\u00e9es.</div>"
          else tab_ex,
          "</section>")

    # --- 7. Graphiques --------------------------------------------------------
    ajout("<h2 id='graphiques'>7. Graphiques</h2>",
          if (!is.null(note_mode)) .bandeau_html(note_mode),
          if (mode == "aucun") .bandeau_html(paste(
            "<b>Graphiques non produits.</b> Les graphiques interactifs n'ont pas \u00e9t\u00e9",
            "demand\u00e9s ou plotly est absent, et ce syst\u00e8me R ne dispose pas du",
            "p\u00e9riph\u00e9rique PNG (capabilities(\"png\") vaut FALSE)."), "err"),
          if (mode == "png")
            "<div class='gris'>Graphiques fig\u00e9s en PNG (branches base R des fonctions de trac\u00e9).</div>")
    for (o in .graphiques_rapport(res)) {
      ajout(sprintf("<h3>%s</h3>", o$titre))
      if (!is.null(o$note)) {
        if (is.list(o$note)) {
          ajout(sprintf("<div class='%s'>%s</div>", o$note$classe, o$note$html))
          # Aide d'un graphique de l'onglet (profil en delta, #405) : bloc
          # distinct, classe neutre, sans la couleur de la note qui precede.
          if (!is.null(o$note$aide)) ajout(sprintf("<div class='gris'>%s</div>", o$note$aide))
        }
        else ajout(sprintf("<div class='gris'>%s</div>", o$note))
      }
      ajout("<div class='grille'>")
      for (gr in o$g) B[[length(B) + 1L]] <- .graphique(gr, mode)
      ajout("</div>")
    }
    ajout(sprintf(paste("<hr><div class='gris'>Rapport g\u00e9n\u00e9r\u00e9 le %s par",
                        "<code>rapport_html()</code> (R/display_helpers.R) ; graphiques : %s.</div>"),
                  genere, switch(mode,
                    plotly = "interactifs (plotly, biblioth\u00e8ques int\u00e9gr\u00e9es au document)",
                    png = "PNG int\u00e9gr\u00e9s en base64", aucun = "non produits")))
    # Aplatissement : une liste d'elements, chacun chaine HTML ou widget.
    out <- list()
    for (b in B) for (x in b) if (!is.null(x)) out[[length(out) + 1L]] <- x
    out
  }

  # --- Assemblage -------------------------------------------------------------
  assembler <- function(items, mode) {
    tete <- character(0)
    if (mode == "plotly") {
      rt <- htmltools::renderTags(do.call(htmltools::tagList, lapply(items, function(x)
        if (is.character(x)) htmltools::HTML(paste(x, collapse = "\n")) else x)))
      # Impression (#727) : regles et script de l'application.
      tete <- c(.dependances_inline(rt$dependencies), as.character(rt$head),
                paste0("<style>", CSS_IMPRESSION_GRAPHES, "</style>"),
                paste0("<script>", JS_IMPRESSION_GRAPHES, "</script>"))
      corps <- as.character(rt$html)
    } else {
      corps <- paste(unlist(items), collapse = "\n")
    }
    c("<!DOCTYPE html>", "<html lang=\"fr\">", "<head>", "<meta charset=\"utf-8\">",
      sprintf("<title>Rapport USP fig\u00e9 \u2014 %s, calcul du %s</title>", m$methode,
              .ou_tiret(m$horodatage, function(x) format(x, "%Y-%m-%d %H:%M:%S"))),
      "<style>", CSS_RAPPORT, "</style>", tete, "</head>", "<body>", corps, "</body>", "</html>")
  }

  doc <- tryCatch(assembler(construire(mode), mode), error = function(e) e)
  if (inherits(doc, "error")) {
    if (mode != "plotly") stop(doc)
    # Repli : dependances non integrables -> graphiques figes en PNG.
    note_mode <- paste0("Graphiques interactifs impossibles \u00e0 int\u00e9grer (",
                        .echap_html(conditionMessage(doc)), ").")
    mode <- if (png_ok) "png" else "aucun"
    doc <- assembler(construire(mode), mode)
  }
  writeBin(charToRaw(enc2utf8(paste(doc, collapse = "\n"))), chemin)
  invisible(list(chemin = chemin, octets = file.info(chemin)$size, mode = mode,
                 n_lignes = nrow(tb), n_retenus = sum(retenu),
                 empreintes = empr[c("donnees", "resultat")]))
}
