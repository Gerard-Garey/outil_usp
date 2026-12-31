p="proto/R/engine.R"; t=open(p,encoding="utf-8").read()
def rep(a,b):
    global t
    assert t.count(a)==1,(t.count(a),a[:60]); t=t.replace(a,b)
fn=r'''
TEXTE_LIGNES <- "Classeur refuse : dans la feuille lue, des lignes masquees ou de hauteur nulle portent des valeurs (ligne(s) %s)."
TEXTE_FORME <- "Classeur illisible : masquage de forme non lue (%s)."
.xlsx_masquage <- function(xml, partagees, cc) {
  j <- .xlsx_jetons(xml)
  # cellules a valeur, au sens de .retirer_lignes_colonnes_vides()
  val <- cc$v; s <- !is.na(val) & cc$typ %in% "s"
  val[s] <- partagees[.xlsx_indice_partage(val[s])]
  st <- !is.na(val) & cc$typ %in% "str"; val[st] <- .xml_decoder(val[st])
  if (any(cc$is)) val[cc$is] <- vapply(cc$is_contenu[cc$is], .xml_textes, "", USE.NAMES = FALSE)
  a <- which(!is.na(val) & nzchar(.nettoyer_cellules(val)))
  lit <- function(tok, nom) { n <- sub("[[:space:]]*=.*$", "", .xlsx_paires(tok)); n <- n[sub("^.*:", "", n) == nom]
    if (!length(n)) return(NA_character_); if (!identical(n, nom)) return("?"); .xlsx_attribut(tok, nom, local = FALSE) }
  juger <- function(tok, dim) { h <- vapply(tok, lit, "", nom = "hidden", USE.NAMES = FALSE); d <- vapply(tok, lit, "", nom = dim, USE.NAMES = FALSE)
    num <- grepl(XML_MOTIF_NOMBRE, d, perl = TRUE); x <- suppressWarnings(as.numeric(d))
    list(forme = (!is.na(h) & !h %in% c("0","1","true","false")) | (!is.na(d) & (!num | x < 0)),
         masque = h %in% c("1","true") | (num & x %in% 0)) }
  r <- which(j$nom == "row" & j$genre != "f"); k <- r[findInterval(cc$deb[a], j$deb[r])]
  u <- unique(k); g <- juger(j$tok[u], "ht"); lig <- sub("^[A-Z]+", "", cc$ref[a])
  if (any(g$forme)) .refus_lecture(sprintf(TEXTE_FORME, paste("ligne", .xlsx_cinq(lig[k %in% u[g$forme]], function(i) unique(lig[k %in% u[g$forme]])[i]))))
  sd <- which(j$nom == "sheetData")[1L]
  av <- seq_len(sd - 1L); px <- av[grepl(":cols?$", j$nom[av])]
  if (length(px)) .refus_lecture(sprintf(TEXTE_FORME, "balise <cols> prefixee"))
  cl <- av[j$nom[av] == "col" & j$genre[av] != "f"]; cm <- integer(0)
  col <- .xlsx_colonnes(sub("[0-9]+$", "", cc$ref[a])); cu <- sort(unique(col))
  if (length(cl)) {
    c1 <- juger(j$tok[cl], "width")
    b <- function(n) vapply(j$tok[cl], lit, "", nom = n, USE.NAMES = FALSE); mi <- b("min"); ma <- b("max")
    ok <- grepl("^[0-9]+$", mi) & grepl("^[0-9]+$", ma); mi <- suppressWarnings(as.numeric(mi)); ma <- suppressWarnings(as.numeric(ma)); ok <- ok & mi >= 1 & mi <= ma & ma <= 16384
    couvre <- vapply(seq_along(cl), function(i) !isTRUE(ok[i]) || any(cu >= mi[i] & cu <= ma[i]), NA)
    f <- (c1$forme & couvre) | (c1$masque & !ok)
    if (any(f)) .refus_lecture(sprintf(TEXTE_FORME, paste("balise <col>", paste(which(f), collapse = ", "))))
    m <- which(c1$masque); if (length(m)) cm <- as.integer(cu[vapply(cu, function(x) any(mi[m] <= x & x <= ma[m]), NA)])
  }
  m <- k %in% u[g$masque]
  if (any(m)) { l <- unique(lig[m]); .refus_lecture(sprintf(TEXTE_LIGNES, .xlsx_cinq(l, function(i) l[i]))) }
  if (length(cm)) cm else NULL
}
MOTIF_COL <- "Colonne(s) %s de la feuille lue masquee(s) ou de largeur nulle."
.lettres <- function(k) .liste_positions(vapply(k, .col_lettre, ""))
'''
rep('.xlsx_admettre <- function(chemin, d, entete = TRUE) {',fn+'.xlsx_admettre <- function(chemin, d, entete = TRUE) {')
rep('  list(rang = feuille$rang, xml = xml, partagees = partagees, cellules = cc, nom = feuille$nom)','  list(rang = feuille$rang, xml = xml, partagees = partagees, cellules = cc, nom = feuille$nom, masquees = .xlsx_masquage(xml, partagees, cc))')
rep('  attr(df, "feuille_lue") <- adm$nom\n','  attr(df, "feuille_lue") <- adm$nom\n  attr(df, "colonnes_masquees") <- adm$masquees\n')
rep('  # Lignes et colonnes vides (#483), avant toute autre interpretation des\n','  km <- intersect(attr(df, "colonnes_masquees"), which(noms %in% c("t", "xt", "yt")))\n  if (length(km)) return(refus(sprintf(MOTIF_COL, .lettres(km))))\n  # Lignes et colonnes vides (#483), avant toute autre interpretation des\n')
rep('  if (.ligne1_sans_valeur(df)) return(refus(MOTIF_LIGNE1_VIDE))\n  # Etape A','  if (.ligne1_sans_valeur(df)) return(refus(MOTIF_LIGNE1_VIDE))\n  if (length(attr(df, "colonnes_masquees"))) return(refus(sprintf(MOTIF_COL, .lettres(attr(df, "colonnes_masquees")))))\n  # Etape A')
open(p,"w",encoding="utf-8").write(t)
