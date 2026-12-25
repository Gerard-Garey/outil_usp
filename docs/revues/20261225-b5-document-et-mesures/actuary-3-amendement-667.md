> *Rédigé par l'agent actuary (IA).*

# #667 — Amendement au protocole : choix des jeux simulés et effectifs sous la cible

Consultation du 25/12/2026, complément de `actuary-1-specification-mesures.md`, § 2.2. Écrit avant l'exécution officielle ; aucune graine officielle n'a été tirée. Script lu : `tests/niveau_bandes_regime_t8.R`, md5 `742bfff5b4982df9badd097184faa848` (non commité).

[V] vérifié ; [H] hypothèse ; [NV] non vérifié.

## 1. Décision

1. **Règle de choix complétée d'avance**, la même pour S2 et S1 : première graine à (a) δ̂ intérieur et (b) part intérieure estimée d'au moins 3 %. La part est évaluée sur 4 000 tirages, avant tout bootstrap, sans calculer de bande.
2. **Essais au plus : 1 000 au lieu de 200.** C'est un second trou du même protocole, trouvé en instruisant le premier (§ 2).
3. **« S1 non mesurable, deux jeux lus seuls » est écarté** : J2 et S2 ont les mêmes volumes, et la mesure perdrait son seul autre profil. Le contrôle (4) reste bloquant.
4. **L'effectif sous la cible se mentionne** dans le relevé, par une phrase toujours présente (§ 4).

## 2. Ce que montrent les chiffres

Relevé fait à des graines étrangères à la mesure (124 000 000 et suivantes) : 600 jeux simulés sur les volumes de J1, δ = 0,5 [V].

| Grandeur | Valeur |
|---|---|
| Jeux à δ̂ intérieur | 18 sur 600, soit 3,0 % [1,8 ; 4,7] |
| Part de tirages intérieurs de ces 18 jeux (4 000 tirages chacun) | 3,5 à 4,55 %, médiane 3,9 % |
| Jeux sous 3 % | 0 sur 18 |

- **L'arrêt redouté est peu probable.** À 3,5 %, un bootstrap retient en moyenne 875 tirages. La part de 3,1 % relevée par `coder` vient d'un échantillon de 1 000 tirages ; le même jeu donne 3,88 % sur 4 000 [V]. La condition (b) est donc une garantie, qui ne devrait presque jamais jouer.
- **Le trou des 200 essais était plus réel.** Avec 3 % de jeux à δ̂ intérieur, la probabilité de n'en trouver aucun en 200 essais est de 0,2 %, et de 2,7 % à la borne basse de l'intervalle. En 1 000 essais, elle est inférieure à 2e-8 [V, calcul binomial].

**Pourquoi 3 %.** Il faut 500 tirages retenus sur 25 000, soit une part de 2 % en moyenne. Il faut aussi une marge, parce que vingt bootstraps doivent passer et que la part est estimée. Avec le seuil de 120 sur 4 000, la probabilité qu'un jeu soit admis *puis* échoue au contrôle (4) est d'au plus 1,7e-4, dans le cas le plus défavorable (part vraie de 2,16 %) [V, calcul binomial]. En contrepartie, un jeu dont la part vraie est de 3,5 % est refusé à tort dans 3,6 % des cas, sans autre effet que de passer à la graine suivante.

## 3. Effet sur ce que la mesure permet de conclure

- **Pas de biais sur les taux.** La condition ne lit que les δ̂**, à une graine propre. Bandes et courbes sont tirées ensuite, à d'autres graines : une fois le jeu choisi, les estimations gardent leur validité.
- **La population visée est restreinte, et il faut le dire** : jeux à δ̂ intérieur dont la part intérieure estimée est d'au moins 3 %.
  - *Sous 2 % environ*, le moteur ne forme pas la bande simultanée conditionnelle : il n'y a pas de niveau à mesurer, et le point (iv) de la règle de lecture s'applique.
  - *Entre 2 et 3 % environ*, la bande existe, sur 500 à 750 tirages. La mesure n'en dit rien.
- K1, K2, K3 et la règle de lecture sont inchangés.

## 4. Effectif sous 8 000

**Oui, à mentionner**, pour deux raisons : l'en-tête et T0 annoncent B = 8 000, et une cible manquée sans un mot se lit comme une anomalie. Aucune conséquence statistique : `env_estimer()` emploie l'effectif obtenu, l'erreur en tient compte, et le minimum de 4 000 reste. À 4 000 courbes, la part de l'erreur due aux courbes est multipliée par √2.

Les bootstraps de bandes sous 999 relèvent de la même phrase. Elle est écrite aussi quand toutes les cibles sont atteintes, pour que son absence ne soit jamais ambiguë. Exemple (essai) :

> Plafond de tirages du moteur atteint avant la cible : jeu S1, 2 bootstrap(s) de bandes sur 2 (minimum 971 tirages retenus au lieu de 999) ; jeu S1, échantillon indépendant (947 courbes intérieures au lieu de 1000). Les taux et leurs erreurs sont calculés sur les effectifs obtenus.

## 5. Règle mot pour mot, pour l'en-tête

```
#  Choix de S2 et S1, fixe d'avance, meme regle pour les deux : premiere
#  graine, dans l'ordre, qui remplit deux conditions :
#    (a) delta chapeau (usp_ajuster(), usp_regime()) interieur ;
#    (b) part interieure estimee d'au moins 3 % : sur 4 000 tirages du modele
#        ajuste au jeu (usp_simuler(), usp_ajuster_rapide()), au moins 120
#        delta** interieurs ; un reajustement en echec compte comme non
#        interieur.
#  (b) est evaluee avant tout bootstrap, a une graine propre, sur les seuls
#  delta** : ni bande, ni courbe, ni taux de sortie ne sont calcules. Raison :
#  la bande simultanee conditionnelle n'existe qu'a 500 tirages retenus, sur
#  25 000 au plus a B = 999, soit une part d'au moins 2 % environ ; en deca,
#  le moteur ne la forme pas et il n'y a pas de niveau a mesurer. 3 % laisse
#  une marge pour les 20 bootstraps du jeu. Un jeu refuse n'est pas remplace a
#  la main : la graine suivante est essayee, et le releve donne, par jeu
#  simule, le nombre de jeux refuses par (a) et par (b).
#  Portee : la mesure decrit des jeux dont la part interieure est d'au moins
#  3 % environ ; elle ne dit rien des jeux plus rares, meme quand leur bande
#  existe (entre 2 et 3 % environ).
#  Si un jeu manque malgre tout le controle (4), ou si aucune graine ne
#  convient : aucun fichier, aucune relance, retour a actuary.
```

L'en-tête modifié dit aussi, sous « Connaissance préalable », que cette condition a été écrite après les essais et le relevé des parts.

## 6. Modification du code

Correctif prêt : `/tmp/claude-0/s/703221029068/scratchpad/actuary-3-amendement-667.patch` (script et test unitaire). `git apply --check` passe sur l'état actuel [V]. Vérifications dans une copie du dépôt :

- test unitaire : 38 assertions sur 38 [V] ;
- `--essai` : code 0, 75 s, S1 retenu à l'essai 20 avec 155 tirages intérieurs sur 4 000 [V].

Ce qui change :

| Endroit | Changement |
|---|---|
| Constantes | `NB_ESSAIS_MAX` 200 → 1 000 ; `NB_PART_TIRAGES` = 4 000 ; `NB_PART_MIN` = 120 |
| `nb_graines()`, `nb_ecarts_graines()` | graines de part, 667 800 000 + 1 000 × rang + essai, incluses dans le contrôle (5) |
| `nb_compter_interieurs()` | nouvelle ; compte les δ̂** intérieurs, ni courbe ni bande |
| `nb_simuler_jeu()` | condition (b), refus comptés par motif |
| `nb_mention_plafond()` | nouvelle ; phrase de T2 |
| Relevé | T0 : graines de part ; T1 : graines refusées par (a) et (b), part au choix, phrase de portée ; T2 : phrase des effectifs |
| Test unitaire | cas négatifs : 119 sur 4 000 refusé et graine suivante essayée ; (b) refusée partout, erreur ; compte nul quand tout est au bord ; cible manquée nommée |

Durée ajoutée à l'exécution officielle : moins d'une minute attendue [H].

```diff
--- a/tests/niveau_bandes_regime_t8.R
+++ b/tests/niveau_bandes_regime_t8.R
@@ -17,15 +17,34 @@
 #             ajustes a J2, delta = 0,5 ;
 #    S1 (3) : volumes de J1 (tests/donnees/donnees_ln.csv), de meme avec beta
 #             et gamma ajustes a J1.
-#  Choix de S2 et S1, fixe d'avance : premiere graine, dans l'ordre, dont le
-#  delta chapeau (usp_ajuster(), usp_regime()) est interieur.
+#  Choix de S2 et S1, fixe d'avance, meme regle pour les deux : premiere
+#  graine, dans l'ordre, qui remplit deux conditions :
+#    (a) delta chapeau (usp_ajuster(), usp_regime()) interieur ;
+#    (b) part interieure estimee d'au moins 3 % : sur 4 000 tirages du modele
+#        ajuste au jeu (usp_simuler(), usp_ajuster_rapide()), au moins 120
+#        delta** interieurs ; un reajustement en echec compte comme non
+#        interieur.
+#  (b) est evaluee avant tout bootstrap, a une graine propre, sur les seuls
+#  delta** : ni bande, ni courbe, ni taux de sortie ne sont calcules. Raison :
+#  la bande simultanee conditionnelle n'existe qu'a 500 tirages retenus, sur
+#  25 000 au plus a B = 999, soit une part d'au moins 2 % environ ; en deca,
+#  le moteur ne la forme pas et il n'y a pas de niveau a mesurer. 3 % laisse
+#  une marge pour les 20 bootstraps du jeu. Un jeu refuse n'est pas remplace a
+#  la main : la graine suivante est essayee, et le releve donne, par jeu
+#  simule, le nombre de jeux refuses par (a) et par (b).
+#  Portee : la mesure decrit des jeux dont la part interieure est d'au moins
+#  3 % environ ; elle ne dit rien des jeux plus rares, meme quand leur bande
+#  existe (entre 2 et 3 % environ).
+#  Si un jeu manque malgre tout le controle (4), ou si aucune graine ne
+#  convient : aucun fichier, aucune relance, retour a actuary.
 #
 #  TIRAGES. Bandes : G = 20 bootstraps usp_bootstrap(fit, B = 999) par jeu,
 #  graine 667000000 + 1000 x rang + g. Courbes independantes : un bootstrap de
 #  B = 8 000 par jeu, graine 667900000 + rang ; z_boot_regime donne les
 #  courbes du regime interieur, z_boot toutes les courbes, avec leur regime.
-#  Choix des jeux simules : graines 667500000 + 1000 x rang + essai, 200
-#  essais au plus. Flux complementaire du moteur : graine + 539 169.
+#  Choix des jeux simules : graines 667500000 + 1000 x rang + essai, 1 000
+#  essais au plus ; part interieure (condition b) : graines 667800000 + 1000 x
+#  rang + essai. Flux complementaire du moteur : graine + 539 169.
 #
 #  BANDES : simultanees conditionnelle (engine_enveloppes_regime()) et
 #  inconditionnelle (engine_enveloppe_qq(), engine_enveloppe_spread()), pour
@@ -67,7 +86,10 @@
 #  decidee et repose sur la loi de reference, non sur la mesure.
 #  Connaissance prealable : la relecture de la revue de version (graines 1001
 #  a 1008, 424242) et un pilote (graines 123000000 et suivantes) etaient
-#  connus quand ce critere a ete ecrit ; l'execution officielle, a des graines
+#  connus quand ce critere a ete ecrit ; la condition (b) du choix des jeux
+#  l'a ete apres les essais (graines 555000000 et suivantes) et un releve des
+#  parts interieures (124000000 et suivantes), sans qu'aucune graine
+#  officielle ait ete tiree ; l'execution officielle, a des graines
 #  qui n'ont servi ni a l'une ni a l'autre, en est une confirmation
 #  independante.
 #
@@ -158,7 +180,9 @@
 NB_GRAINE_BASE <- 667000000
 NB_GRAINE_BASE_ESSAI <- 555000000
 NB_GRAINE_REFERENCE <- 20260831
-NB_ESSAIS_MAX <- 200L
+NB_ESSAIS_MAX <- 1000L
+NB_PART_TIRAGES <- 4000L                # condition (b) du choix des jeux
+NB_PART_MIN <- 120L                     # soit 3 % de NB_PART_TIRAGES
 NB_DELTA_SIMULE <- 0.5
 NB_JEUX <- c("J2", "S2", "S1")          # rangs 1, 2, 3
 NB_COURBES <- list(qq = env_courbes_qq, spread = env_courbes_spread)
@@ -166,17 +190,19 @@
 
 # --- Definitions (testees par tests/unitaires/test_niveau_bandes_regime.R) ---
 # Graines du plan : bandes (jeux x g), courbes independantes (une par jeu),
-# choix des jeux simules S2 et S1 (rangs 2 et 3, x essai).
+# choix des jeux simules S2 et S1 (rangs 2 et 3, x essai), part interieure de
+# ces jeux (de meme).
 nb_graines <- function(base, G, essais = NB_ESSAIS_MAX)
   list(bandes = outer(1:3, seq_len(G), function(r, g) base + 1000 * r + g),
        independant = base + 900000 + 1:3,
-       choix = outer(2:3, seq_len(essais), function(r, e) base + 500000 + 1000 * r + e))
+       choix = outer(2:3, seq_len(essais), function(r, e) base + 500000 + 1000 * r + e),
+       part = outer(2:3, seq_len(essais), function(r, e) base + 800000 + 1000 * r + e))
 # Controle (5), graines : toutes distinctes, flux complementaires des
 # bootstraps compris (libelles des ecarts, vecteur vide si aucun).
 nb_ecarts_graines <- function(gr) {
   b <- c(gr$bandes, gr$independant)
-  if (!length(b) || !length(gr$choix)) return("aucune graine a comparer")
-  tout <- c(b, gr$choix, vapply(b, usp_graine_flux_regime, numeric(1)))
+  if (!length(b) || !length(gr$choix) || !length(gr$part)) return("aucune graine a comparer")
+  tout <- c(b, gr$choix, gr$part, vapply(b, usp_graine_flux_regime, numeric(1)))
   sprintf("graine %.0f employee deux fois", unique(tout[duplicated(tout)]))
 }
 # Controle (5), echantillons : nombre de lignes z* finies de A presentes au
@@ -189,19 +215,34 @@
   }
   sum(cle(A) %in% cle(B))
 }
+# Condition (b) du choix des jeux : nombre de delta** interieurs sur n
+# tirages du modele ajuste h (reajustement du bootstrap du moteur ; echec
+# compte comme non interieur). Ne calcule ni courbe ni bande.
+nb_compter_interieurs <- function(h, graine, n = NB_PART_TIRAGES)
+  engine_sous_graine(graine, sum(vapply(seq_len(n), function(i) {
+    g <- try(usp_ajuster_rapide(h$x, usp_simuler(h), h$delta, h$gamma), silent = TRUE)
+    !inherits(g, "try-error") && is.finite(g$delta) && !usp_regime(g$delta, h$x)$delta_au_bord
+  }, logical(1))))
 # Jeu simule : ajustement de (x, y), delta impose, puis premiere graine dont
-# le delta chapeau des montants simules est interieur.
-nb_simuler_jeu <- function(x, y, graines, delta = NB_DELTA_SIMULE) {
+# les montants simules remplissent (a) delta chapeau interieur et (b)
+# compter(ajustement, graine de part) >= mini. refus : nombre de graines
+# ecartees par (a) et par (b) ; interieurs : compte du jeu retenu.
+nb_simuler_jeu <- function(x, y, graines, graines_part, delta = NB_DELTA_SIMULE,
+                           mini = NB_PART_MIN, compter = nb_compter_interieurs) {
+  stopifnot(length(graines) == length(graines_part))
+  refus <- c(a = 0L, b = 0L)
   f <- usp_ajuster(x, y)
   f$delta <- delta
   f$pi <- usp_noyau(delta, f$gamma, f$x, f$y, f$xbar)$pi
   for (e in seq_along(graines)) {
     ys <- engine_sous_graine(graines[e], usp_simuler(f))
     h <- usp_ajuster(f$x, ys)
-    if (!usp_regime(h$delta, h$x)$delta_au_bord)
-      return(list(x = f$x, y = ys, essai = e, graine = graines[e], fit = h))
+    if (usp_regime(h$delta, h$x)$delta_au_bord) { refus[["a"]] <- refus[["a"]] + 1L; next }
+    n_int <- compter(h, graines_part[e])
+    if (n_int < mini) { refus[["b"]] <- refus[["b"]] + 1L; next }
+    return(list(x = f$x, y = ys, essai = e, graine = graines[e], fit = h, refus = refus, interieurs = n_int))
   }
-  stop("nb_simuler_jeu : aucun jeu a delta chapeau interieur en ", length(graines), " essais")
+  stop("nb_simuler_jeu : aucun jeu en ", length(graines), " essais (refus (a) : ", refus[["a"]], ", (b) : ", refus[["b"]], ")")
 }
 # Bandes simultanees (et ponctuelles) d'un bootstrap, par graphique : cond
 # (regime interieur) et incond, rendues par les fonctions du moteur.
@@ -280,6 +321,22 @@
        incond_tous = Hm, incond_bord = Hm[!interieur, , drop = FALSE],
        ponct_cond_int = H(Lc, "cond", "bas", "haut"), cond_tous = H(Lu, "cond"))
 }
+# Phrase de T2 sur les cibles non atteintes (plafond de 25 (B + 1) tirages du
+# moteur), par jeu ; toujours rendue, y compris quand toutes sont atteintes.
+nb_mention_plafond <- function(cellules, independants, B, B_ind) {
+  stopifnot(nrow(cellules) > 0L, nrow(independants) > 0L)
+  l <- character(0)
+  for (j in independants$jeu) {
+    n <- sum(cellules$retenus[cellules$jeu == j] < B); i <- independants$n_int[independants$jeu == j]
+    if (n) l <- c(l, sprintf("jeu %s, %d bootstrap(s) de bandes sur %d (minimum %d tirages retenus au lieu de %d)", j, n,
+                             sum(cellules$jeu == j), as.integer(min(cellules$retenus[cellules$jeu == j])), as.integer(B)))
+    if (i < B_ind) l <- c(l, sprintf("jeu %s, \u00e9chantillon ind\u00e9pendant (%d courbes int\u00e9rieures au lieu de %d)", j,
+                                     as.integer(i), as.integer(B_ind)))
+  }
+  if (!length(l)) return("Plafond de tirages du moteur : atteint par aucun bootstrap ; toutes les cibles sont remplies.")
+  paste0("Plafond de tirages du moteur atteint avant la cible : ", paste(l, collapse = " ; "),
+         ". Les taux et leurs erreurs sont calcul\u00e9s sur les effectifs obtenus.")
+}
 # Controle (6) : classes de Q7, nommees par cellule.
 nb_ecarts_negatif <- function(classes, attendues = 6L) {
   if (length(classes) != attendues) return(sprintf("%d cellules au lieu de %d", length(classes), attendues))
@@ -356,8 +413,8 @@
 
 # --- Jeux ---------------------------------------------------------------------
 JEUX <- list(J2 = list(x = j2$xt, y = j2$yt, essai = NA_integer_, graine = NA_real_, fit = f_j2),
-             S2 = nb_simuler_jeu(j2$xt, j2$yt, GRAINES$choix[1L, ]),
-             S1 = nb_simuler_jeu(j1$xt, j1$yt, GRAINES$choix[2L, ]))
+             S2 = nb_simuler_jeu(j2$xt, j2$yt, GRAINES$choix[1L, ], GRAINES$part[1L, ]),
+             S1 = nb_simuler_jeu(j1$xt, j1$yt, GRAINES$choix[2L, ], GRAINES$part[2L, ]))
 stopifnot(identical(names(JEUX), NB_JEUX),
           !usp_regime(JEUX$J2$fit$delta, JEUX$J2$x)$delta_au_bord)
 
@@ -514,21 +571,29 @@
   ligne_md("Plateforme", plateforme_calcul()),
   ligne_md("G\u00e9n\u00e9rateur", paste(ENGINE_RNG_KIND, collapse = " / ")),
   ligne_md("Graines", sprintf(paste("bandes %.0f + 1000 x rang + g ; courbes ind\u00e9pendantes %.0f + rang ; choix des jeux",
-                                    "simul\u00e9s %.0f + 1000 x rang + essai ; flux compl\u00e9mentaire : graine + %d"),
-                              BASE, BASE + 900000, BASE + 500000, as.integer(DECALAGE_GRAINE_FLUX_REGIME))),
+                                    "simul\u00e9s %.0f + 1000 x rang + essai ; part int\u00e9rieure %.0f + 1000 x rang + essai ;",
+                                    "flux compl\u00e9mentaire : graine + %d"),
+                              BASE, BASE + 900000, BASE + 500000, BASE + 800000, as.integer(DECALAGE_GRAINE_FLUX_REGIME))),
   ligne_md("Plan", sprintf("G = %d bootstraps de B = %d par jeu ; bootstrap ind\u00e9pendant de B = %d par jeu",
                            G_PLAN, NB_B, B_IND)),
   ligne_md("Essai", if (OPT_ESSAI) "oui" else "non"),
   ligne_md("Dur\u00e9e", sprintf("%.0f s au total (%d processus)", secondes(t_debut), NB_PROC)),
   ligne_md("Comptes (-brut.tsv)", if (is.na(md5_tsv)) "non \u00e9crits" else sprintf("%s, md5 %s", basename(CIBLES[2]), md5_tsv)),
   "", "### T1 -- jeux", "",
-  entete_md(c("Jeu", "Rang", "Volumes x", "Montants y", "\u03b4 estim\u00e9", "\u03c3 estim\u00e9", "Essai retenu", "Graine retenue")),
+  entete_md(c("Jeu", "Rang", "Volumes x", "Montants y", "\u03b4 estim\u00e9", "\u03c3 estim\u00e9", "Essai retenu", "Graine retenue",
+              "Graines refus\u00e9es (a) ; (b)", "Part int\u00e9rieure au choix")),
   vapply(1:3, function(rang) {
     J <- JEUX[[rang]]
     ligne_md(NB_JEUX[rang], rang, suite(J$x, 6), suite(J$y, 6), num(J$fit$delta), num(J$fit$sigma),
              if (is.na(J$essai)) "\u2014 (fichier)" else J$essai,
-             if (is.na(J$essai)) "\u2014" else sprintf("%.0f", J$graine))
+             if (is.na(J$essai)) "\u2014" else sprintf("%.0f", J$graine),
+             if (is.na(J$essai)) "\u2014" else sprintf("%d ; %d", J$refus[["a"]], J$refus[["b"]]),
+             if (is.na(J$essai)) "\u2014" else sprintf("%s %% (%d sur %d)", pc(J$interieurs / NB_PART_TIRAGES),
+                                                      as.integer(J$interieurs), NB_PART_TIRAGES))
   }, ""),
+  "", paste("Choix des jeux simul\u00e9s : premi\u00e8re graine \u00e0 (a) \u03b4 estim\u00e9 int\u00e9rieur et (b) part int\u00e9rieure",
+            "estim\u00e9e d'au moins 3 %, \u00e9valu\u00e9e avant tout bootstrap et sans calculer de bande. La mesure ne dit rien",
+            "des jeux dont la part int\u00e9rieure est plus faible."),
   "", "### T2 -- effectifs", "",
   paste("Bootstraps de bandes : plages sur les graines. Courbes ind\u00e9pendantes : nombre du r\u00e9gime int\u00e9rieur, nombre",
         "de toutes les courbes \u00e0 r\u00e9sidus finis, dont au bord."), "",
@@ -539,6 +604,7 @@
     ligne_md(NB_JEUX[rang], plage(c_j$retenus), plage(c_j$tirages), i_j$n_int, i_j$n_tous, i_j$n_bord,
              pc(mean(resultat(rang, 0L)$interieur)), sprintf("%.0f", i_j$tirages))
   }, ""),
+  "", nb_mention_plafond(CELLULES, INDEPENDANTS, NB_B, B_IND),
   "", "### T3 -- bande conditionnelle, courbes du r\u00e9gime int\u00e9rieur (Q1, crit\u00e8re K1)", "",
   "Marge fix\u00e9e avant la mesure : [8 ; 12] %.", "",
   entete_md(c("Jeu", "Graphique", "k*", "Taux", "Erreur MC", "IC 95 %", "Min. des graines", "Max. des graines", "K1")),
```

```diff
--- a/tests/unitaires/test_niveau_bandes_regime.R
+++ b/tests/unitaires/test_niveau_bandes_regime.R
@@ -27,7 +27,8 @@
   env <- new.env(parent = globalenv())
   sys.source(file.path(.dossier, "..", "outils_mesure_enveloppes.R"), envir = env)
   noms <- c("NB_GRAINE_BASE", "NB_ESSAIS_MAX", "NB_DELTA_SIMULE", "NB_COURBES", "nb_graines", "nb_ecarts_graines",
-            "nb_lignes_communes", "nb_simuler_jeu", "nb_bande", "nb_bandes", "nb_ecarts_reference",
+            "nb_lignes_communes", "NB_PART_TIRAGES", "NB_PART_MIN", "nb_compter_interieurs",
+            "nb_simuler_jeu", "nb_mention_plafond", "nb_bande", "nb_bandes", "nb_ecarts_reference",
             "nb_compte_conforme", "nb_ecarts_417", "nb_ecarts_md5", "nb_ecarts_effectifs", "nb_indicatrices",
             "nb_ecarts_negatif")
   for (e in as.list(parse(SCRIPT_NB, keep.source = FALSE, encoding = "UTF-8")))
@@ -137,10 +138,11 @@
 
 ## --- Controles du script : cas conforme et cas negatifs ----------------------
 GR_nb <- ENB$nb_graines(ENB$NB_GRAINE_BASE, 20L)
-verifier("nb_graines() : 3 x 20 graines de bandes, 3 independantes, 2 x 200 de choix ; aux bases du protocole, toutes distinctes, flux compris",
+verifier("nb_graines() : 3 x 20 graines de bandes, 3 independantes, 2 x 1 000 de choix et de part interieure ; aux bases du protocole, toutes distinctes, flux compris",
          identical(dim(GR_nb$bandes), c(3L, 20L)) && GR_nb$bandes[1L, 1L] == 667001001 && GR_nb$bandes[3L, 20L] == 667003020 &&
-           identical(GR_nb$independant, ENB$NB_GRAINE_BASE + 900000 + 1:3) && identical(dim(GR_nb$choix), c(2L, 200L)) &&
-           GR_nb$choix[1L, 1L] == 667502001 && GR_nb$choix[2L, 200L] == 667503200 &&
+           identical(GR_nb$independant, ENB$NB_GRAINE_BASE + 900000 + 1:3) && identical(dim(GR_nb$choix), c(2L, 1000L)) &&
+           identical(dim(GR_nb$part), c(2L, 1000L)) && GR_nb$part[1L, 1L] == 667802001 && GR_nb$part[2L, 1000L] == 667804000 &&
+           GR_nb$choix[1L, 1L] == 667502001 && GR_nb$choix[2L, 1000L] == 667504000 &&
            !length(ENB$nb_ecarts_graines(GR_nb)))
 verifier("Controle (5), negatif : graine en double",
          { g <- GR_nb; g$independant[2L] <- g$bandes[2L, 3L]
@@ -149,7 +151,7 @@
          { g <- GR_nb; g$choix[1L, 1L] <- usp_graine_flux_regime(g$bandes[1L, 1L])
            length(ENB$nb_ecarts_graines(g)) == 1L })
 verifier("Controle (5) : aucune graine, ecart signale (pas de comparaison vide)",
-         length(ENB$nb_ecarts_graines(list(bandes = numeric(0), independant = numeric(0), choix = numeric(0)))) == 1L)
+         length(ENB$nb_ecarts_graines(list(bandes = numeric(0), independant = numeric(0), choix = numeric(0), part = numeric(0)))) == 1L)
 verifier("nb_lignes_communes() : 0 entre echantillons distincts, lignes communes comptees au bit pres, comparaison vide refusee",
          { A <- Z_nb[1:50, ]; B <- Z_nb[51:100, ]
            ENB$nb_lignes_communes(A, B) == 0 && ENB$nb_lignes_communes(A, rbind(B, A[c(3L, 7L), ])) == 2 &&
@@ -206,7 +208,32 @@
 
 ## --- Jeu simule --------------------------------------------------------------
 # Graines du test, etrangeres a la mesure.
-JS_nb <- ENB$nb_simuler_jeu(j2_nb$xt, j2_nb$yt, 667901001 + 1:200)
+# compter() factice : la condition (b) est acceptee partout, puis refusee pour
+# le premier jeu a delta chapeau interieur, puis pour tous.
+JS_nb <- ENB$nb_simuler_jeu(j2_nb$xt, j2_nb$yt, 667901001 + 1:200, 667902001 + 1:200, compter = function(h, g) 120L)
+verifier("nb_simuler_jeu(), condition (b) : 119 tirages interieurs sur 4 000 refuses, graine suivante essayee ; refus comptes ; graine de part appariee a l'essai",
+         { vues <- numeric(0)
+           J <- ENB$nb_simuler_jeu(j2_nb$xt, j2_nb$yt, 667901001 + 1:200, 667902001 + 1:200,
+                                   compter = function(h, g) { vues <<- c(vues, g); if (length(vues) == 1L) 119L else 120L })
+           identical(c(ENB$NB_PART_TIRAGES, ENB$NB_PART_MIN), c(4000L, 120L)) &&
+             J$essai > JS_nb$essai && identical(vues, 667902001 + c(JS_nb$essai, J$essai)) &&
+             identical(J$refus, c(a = J$essai - 2L, b = 1L)) && identical(JS_nb$refus, c(a = JS_nb$essai - 1L, b = 0L)) })
+verifier("nb_simuler_jeu() : erreur si la condition (b) refuse toutes les graines",
+         leve_erreur(ENB$nb_simuler_jeu(j2_nb$xt, j2_nb$yt, 667901001 + 1:5, 667902001 + 1:5, compter = function(h, g) 0L)))
+verifier("nb_compter_interieurs() : deux appels identiques, compte entre 0 et n ; 0 a delta** toujours au bord (seuil du regime remplace)",
+         { h <- usp_ajuster(j2_nb$xt, j2_nb$yt)
+           n1 <- ENB$nb_compter_interieurs(h, 667902999, 100L)
+           f <- ENB$nb_compter_interieurs
+           environment(f) <- list2env(list(usp_regime = function(...) list(delta_au_bord = TRUE)), parent = environment(f))
+           identical(n1, ENB$nb_compter_interieurs(h, 667902999, 100L)) && n1 > 0L && n1 < 100L &&
+             f(h, 667902999, 100L) == 0L })
+verifier("nb_mention_plafond() : cibles atteintes ; bootstrap et echantillon independant sous la cible nommes avec leurs effectifs",
+         { ce <- data.frame(jeu = rep(c("J2", "S1"), each = 2L), retenus = c(999, 999, 999, 938))
+           id <- data.frame(jeu = c("J2", "S1"), n_int = c(8000, 7900))
+           m <- ENB$nb_mention_plafond(ce, id, 999L, 8000L)
+           grepl("atteint par aucun bootstrap", ENB$nb_mention_plafond(ce[1:3, ], transform(id, n_int = 8000), 999L, 8000L), fixed = TRUE) &&
+             grepl("jeu S1, 1 bootstrap(s) de bandes sur 2 (minimum 938 tirages retenus au lieu de 999)", m, fixed = TRUE) &&
+             grepl("(7900 courbes int\u00e9rieures au lieu de 8000)", m, fixed = TRUE) && !grepl("J2", m, fixed = TRUE) })
 verifier("nb_simuler_jeu() : premiere graine dont le delta chapeau est interieur, les precedentes au bord",
          { f <- usp_ajuster(j2_nb$xt, j2_nb$yt); f$delta <- ENB$NB_DELTA_SIMULE
            f$pi <- usp_noyau(f$delta, f$gamma, f$x, f$y, f$xbar)$pi
@@ -216,7 +243,7 @@
            }, logical(1))
            identical(JS_nb$graine, 667901001 + JS_nb$essai) && !au_bord[JS_nb$essai] && all(au_bord[-JS_nb$essai]) })
 verifier("nb_simuler_jeu() : erreur si aucune graine ne convient",
-         leve_erreur(ENB$nb_simuler_jeu(j2_nb$xt, j2_nb$yt, numeric(0))))
+         leve_erreur(ENB$nb_simuler_jeu(j2_nb$xt, j2_nb$yt, numeric(0), numeric(0))))
 
 ## --- Refus d'usage du script, avant tout calcul -------------------------------
 refus_nb <- function(args, motif) {
```

## 7. Retouche des textes de la spécification (§ 2.4)

- **`.tex`, « Niveau mesuré »** : « trois jeux à $\hat\delta$ intérieur, dont \code{premium\_interieur}~; » devient :

  ```latex
  trois jeux à $\hat\delta$ intérieur, dont \code{premium\_interieur}, où au moins 3~\% environ des
  tirages sont intérieurs~;
  ```

  « jusqu'à 8\,000 courbes indépendantes » reste exact.
- **`.tex`, « Ce qui n'est pas établi »** : ajouter « , ni le niveau de la bande pour des jeux où les tirages intérieurs sont plus rares ».
- **ADR 0014, point 3** : ajouter « La mesure ne dit rien des jeux dont moins de 3 % environ des tirages sont intérieurs. »
- **`CONTEXT.md`** : inchangé.

## 8. Retour

- **Statut** : `complet`.
- **Résultat** : règle de choix complétée, essais portés à 1 000, mention des effectifs ; correctif prêt.
- **Preuves** :
  - *vérifié* : parts des 18 jeux, risques binomiaux, test unitaire, essai complet, applicabilité du correctif, dépôt non modifié par cette consultation ;
  - *hypothèse* : durée ajoutée ; aucun refus par (b) attendu à l'exécution officielle ;
  - *non vérifié* : niveau de la bande pour une part entre 2 et 3 %.
- **Informations manquantes** : aucune.
- **Décisions non résolues** : aucune. L'amendement précise un protocole d'`actuary` avant tout tirage officiel ; il ne touche pas à la décision CV-16.
- **Critères déclenchés** : aucun.
- **Constats hors périmètre** : aucun.
- **Prochaine action recommandée** : `coder` applique le correctif, `audit` le relit, commit du script, puis exécution officielle sur arbre propre. Verser le présent amendement au dépôt avant cette exécution, l'en-tête du script renvoyant à la spécification.
