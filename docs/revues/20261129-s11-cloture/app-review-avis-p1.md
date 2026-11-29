# Avis d'`app-review` sur la mesure P1 sous Chromium (S11)

Revue légère ciblée, en lecture seule, `app-review` (modèle `opus`, appel de la session sur décision du mainteneur du 29/11/2026 : « avis d'`app-review` d'abord »), sur la tête `ef0c248`. Rapport versé intégralement par la session. Scripts et captures cités : `mesures/app-review/` (`mesure_p1x.R`, `mesure_p1y.R`, `lire.R`, trois captures PNG) ; les sorties `p1x/res.rds` et `p1y/res.rds` sont restées hors du dépôt (rejouables par les scripts).

---

## Revue légère, en lecture seule : le défaut soupçonné en S10 sous Chromium

**Réponse : défaut non confirmé.** La mesure infirme le majeur 1 de S10 (la légende des contours recouvrant les données). Il reste trois mineurs mesurés et un cas limite. P1′ à 420 px corrige le cas limite, mais ni l'un ni l'autre des deux débordements en largeur.

**Périmètre.** `R/` et `app.R` sont identiques entre `ef0c248` et `origin/main` `b8e79d4` (`git diff --stat b8e79d4 HEAD -- R app.R` est vide ; la branche locale `main`, à `5c52a2d`, est en retard). Rien n'a été écrit dans le dépôt (`git status` inchangé).

**Mesures complémentaires.** Faites hors du dépôt, dans le dossier temporaire de la session.
- Les scripts `mesure_p1x.R` et `mesure_p1y.R` reprennent `mesure_p1.R`. Ils ajoutent la position en px de chaque point et de chaque sommet de courbe (via `_fullLayout._size` et `xaxis.l2p`/`yaxis.l2p`), testent le recouvrement par les cadres des annotations et relèvent la largeur de chaque ligne du titre.
- Ils couvrent aussi `g_spread` à 330×420 et 570×420, et `g_qq` dans les cas forgés à 499 et 19 tirages retenus.
- Sorties : `p1x/res.rds`, `p1y/res.rds` (lues par `lire.R`), plus des captures `spread_B999_330x330.png`, `spread_B199_330x330.png` et `spread_B999_n19_330x330.png`.
- Lancement depuis la racine du dépôt :
  `Rscript <dossier>/mesure_p1x.R <dossier>/p1x`

### 1. Les estimations de S10 face aux mesures

**Définition des ≈ 66 et ≈ 77 px de S10.** Il s'agit de la **hauteur en px occupée par les données**, c'est-à-dire la zone de tracé divisée par (1 + réserve de légende) : réserve 0,75 à B = 999 et 0,5 à B = 199 avec contours (`.spread_ylim()`, `R/display_helpers.R:1371`). Ce n'est pas la hauteur sous les annotations : sur ce point, le constat 5 du README de P1 se trompe d'hypothèse. Contrôle :

| Grandeur | Estimation S10 | Mesure P1 |
|---|---|---|
| main, réserve 0,3 | ≈ 120 px | 156/1,3 = 120 px |
| B = 999 | ≈ 66 px | 290 − 200,9 = **89,1 px** (= 156/1,75) |
| B = 199 | ≈ 77 px | 290 − 186,0 = **104,0 px** (= 156/1,5) |
| cas 499 retenus, titre de 7 lignes | — | 290 − 223,7 = **66,3 px** (= 116/1,75) |

La formule de S10 était donc juste, mais elle supposait une zone de 116 px, celle d'un titre de 7 lignes. Dans les deux cas réels, le titre a 5 lignes et la zone 156 px. **Le soupçon est infirmé pour les cas réels.**

**Les soupçons un par un :**
- **Majeur 1 de S10** (B ≥ 500, moins de 500 tirages retenus, recouvrement estimé à ≈ 15 px) : **infirmé**. Dans le cas forgé à 499 retenus, à 330 px, le bas de la dernière annotation est à 222,5 px et le haut des données (bande simultanée) à 223,7 px. Il n'y a aucun recouvrement, mais la marge n'est que de **1,2 px**.
- **Titre de 8 lignes** : **non tranché**. Aucun cas mesuré ne l'atteint, et je n'en ai pas trouvé de voie atteignable courante. S'il existait, un calcul (non mesuré) donne un recouvrement d'environ 7 px.
- **N1** (largeur de la légende des contours sur une ligne) : **confirmé**.
  - Sa boîte fait 276 px et finit à 339,5 px, dans une figure de 330.
  - Sur la capture, le « % » final de « ponctuelle 90 % » est coupé.
- **Chevauchement des annotations de `g_qq` à 420 px** :
  - Cas réels (titre de 5 ou 6 lignes) : **infirmé**, 3 px d'écart.
  - Cas forgés à 499 et 19 retenus (titre de 7 lignes, zone de 206 px) : les cadres des deux premières annotations se chevauchent de **1 px** (191,5 contre 190,5), sans que les textes se touchent. La cause est le pas relatif de 0,07 (`display_helpers.R:1298`). C'est négligeable.

### 2. Les annotations recouvrent-elles des points ou des courbes ? (mesuré)

**Cas réels** (B = 999 et B = 199, aux quatre tailles 330/570 × 330/420) et **cas forgé à 499 retenus** : aucun recouvrement. Ni les points (rayon 4,5 px), ni les courbes, ni les contours, ni les bords de bande ne passent sous une annotation.
- Exemple, B = 999 à 330×330 : bas des annotations à 183,5 px, haut du tracé le plus élevé à 200,9 px.
- Même résultat pour `g_qq` aux deux largeurs.

**Cas forgé à 19 retenus, à 330 px de haut** : **recouvrement mesuré**.
- L'annotation 2 (« bande ponctuelle… », 191,5 à 206,5 px) couvre le point 3, centré en (141,0 ; 205,5) : environ 5,5 px du marqueur de 9 px sont masqués, et la capture le montre presque caché. Elle couvre aussi le bord haut de la bande simultanée (200,9 px).
- Cause : sans contour, la réserve reste à 0,3 (`display_helpers.R:1372`), soit environ 27 px dans une zone de 116 px, alors que deux annotations en demandent 34,5.
- À 420 px de haut, le même cas n'a **aucun recouvrement**.

**Constat annexe, antérieur à S10, vu sur les captures** : à B = 199 (330 et 420 px), le point le plus bas, à x = 150, est **coupé à moitié** par le bas de la zone de tracé.
- Quand une bande est tracée, l'axe des ordonnées est fixé sur `yl` (`display_helpers.R:1432`) sans marge basse, et le minimum de `yl` (l. 1367-1370) est ici ce point.
- La moitié inférieure du marqueur (4,5 px) est donc hors zone. Cela ne dépend pas de la hauteur de la figure.

### 3. Les deux débordements à 330 px de large (§ 5.4 : « organisés lisiblement » ; titres et légendes compréhensibles)

Les deux dépendent de la largeur seule. Les relevés sont identiques à 330×330 et à 330×420.

**a) Légende des contours de `g_spread` à B = 999.**
- La boîte dépasse de 9,5 px et le « % » final est coupé. Le niveau « 90 » reste lisible.
- **Mineur**, critère ADR 0018 : **aucun** (ni p-value, ni verdict, ni σ_USP ; le texte reste compréhensible).
- Le texte sur une ligne est une décision du mainteneur (R1, 28/11).

**b) Ligne 3 du titre de `g_spread` à B = 199.**
- Texte : « moins de 500 replications retenues : bande simultanee non calculee », 66 caractères, 336,8 px, de −3,3 à 333,5 px. Le « m » et le « e » des bords sont coupés à moitié.
- Cette ligne apparaît dès que B < 500 dans un cas comme celui-ci. B vaut 999 par défaut et peut descendre à 99.
- Elle est antérieure à S10 : `.coupe_mots()` à 66 caractères, en vigueur depuis `a09ed39` (#500), est calibré sur environ 4,4 px par caractère, la taille du `<sup>` du QQ-plot en titre de 12 px. `plot_spread()` utilise un titre de 14 px, soit environ 5,1 px par caractère. À B = 999, la ligne 5 (66 caractères) passe à 1 px près (328,2 px).
- **Mineur**, critère : **aucun**.

**Fenêtres concernées.** D'après P1 (330 px à 960 px de fenêtre, 570 px à 1 600), la largeur est d'environ 0,375 × fenêtre − 30. Le titre tient à partir d'environ 980 px de fenêtre, la légende des contours à partir d'environ 995 px. En dessous de 960 px, toute l'application sort du calibrage de #500.

**P1′ (passage à 420 px de haut).**
- Il corrige le cas à 19 retenus (point masqué) et élargit la marge du cas à 499 retenus.
- Il ne casse pas le calibrage en px de `display_helpers.R` : titre, haut de zone (134 et 174 px) et annotations restent à la même position à 420 px (au plus 1 px d'écart, dû à `y = 0,99` en coordonnées papier). Les marges sont en px fixes (`.marge_sous_titre()`, l. 926 ; `.titre_plotly()`, l. 848-851).
- Il **ne corrige ni a) ni b)**, ni le point coupé en bas.

**Ce que demanderaient a) et b), sans rien implémenter ici :**
- Pour b) : un `max_car` plus petit dans `plot_spread()`, environ 60 au lieu de 66, ou un titre de 12 px comme `plot_qqnorm()`.
- Pour a) : ramener la boîte sous 266 px. Il faudrait une police de 9 px ou un texte plus court, ce qui suppose de revenir sur la décision R1 du mainteneur.
- Pour le point coupé : une marge basse de mise en page dans `.spread_ylim()`.

### Constats hors périmètre de la branche (aucune issue proposée ; la session trie)

- `R/display_helpers.R:1163-1166` et `:1223-1226` (légende des contours, 276 px) — dépasse de 9,5 px à 330 px de large, « % » coupé — mineur — critère aucun — preuve : `p1x/res.rds`, cas `spread_B999_330x330`, et `spread_B999_330x330.png`.
- `R/display_helpers.R:1427` (`.coupe_mots(st)` à 66 caractères sous un titre de 14 px) — ligne de 336,8 px qui dépasse de 3 px de chaque côté à B < 500 — mineur — critère aucun — preuve : cas `spread_B199_330x330`.
- `R/display_helpers.R:1372` (réserve de 0,3 sans contour, titre de 7 lignes) — l'annotation masque environ 5,5 px sur 9 d'un point observé, dans le seul cas forgé à moins de 20 tirages retenus avec B ≥ 500, non atteint sur les données de test — mineur, cas limite rare et graphique d'aide sans p-value ni verdict — critère aucun. Ce serait un majeur s'il était courant (précédent #582). Corrigé par P1′ (mesuré). Preuve : cas `spread_B999_n19_330x330` et sa capture.
- `R/display_helpers.R:1367-1370` et `:1432` (pas de marge basse) — point le plus bas coupé à moitié à B = 199 — mineur — critère aucun — preuve : `spread_B199_330x330.png`.
- `R/display_helpers.R:1298` (pas relatif 0,07 du QQ-plot) — cadres qui se chevauchent de 1 px avec un titre de 7 lignes (cas forgés) — mineur — critère aucun, déjà écarté en S10 (/code-review).

Je ne propose pas d'issue tant que le tri de la session ne garde aucun de ces constats.

### Conclusion

**Défaut non confirmé.** Le majeur de S10 est infirmé par la mesure. Restent trois mineurs mesurés : les deux débordements en largeur à 330 px, que P1′ ne corrige pas, et le point coupé en bas. S'y ajoute un cas limite rare, corrigé par P1′ (point masqué à moins de 20 tirages retenus).
