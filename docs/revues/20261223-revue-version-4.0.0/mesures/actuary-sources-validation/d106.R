# Mesure D-106 : effet d'une declaration de perequation fausse (XIV-1), T = 8
source("R/charger_moteur.R"); charger_moteur()
d <- read.csv("tests/donnees/donnees_ln.csv")
print(dim(d)); print(names(d))
x <- d[[2]]; y <- d[[3]]
f <- function(methode, sigma_standard = NULL, nature) {
  res <- run_engine(xt = x, yt = y, methode = methode, segment = 1, annexe = "XIV",
                    nature_donnees = nature, date_reference = "2026-12-31",
                    T = 8, B = 99, seed = 20260831, sigma_standard = sigma_standard,
                    activite_perequation = FALSE)
  if (!isTRUE(res$ok)) { print(res$validation$erreurs); return(NA) }
  res$parametre_final
}
a <- f("premium", NULL, "brutes"); b <- f("premium", 0.027, "brutes")
cat("premium : sigma_usp annexe =", format(a$sigma_usp, digits = 12),
    " ; acte =", format(b$sigma_usp, digits = 12),
    " ; ecart =", format(a$sigma_usp - b$sigma_usp, digits = 10), "\n")
str(a[intersect(names(a), c("sigma_usp","c","credibilite","sigma_standard","sigma_hat","facteur"))])
a2 <- f("reserve1", NULL, "nettes"); b2 <- f("reserve1", 0.05, "nettes")
cat("reserve1 : sigma_usp annexe =", format(a2$sigma_usp, digits = 12),
    " ; acte =", format(b2$sigma_usp, digits = 12),
    " ; ecart =", format(a2$sigma_usp - b2$sigma_usp, digits = 10), "\n")
print(names(a))
