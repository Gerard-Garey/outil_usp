# ADR 0009, point 5, et forme du code de #724

> *Rédigé par l'agent architect-approfondi (IA), 30/12/2026.* Compte rendu versé tel quel par la session.

## Retour : #724, ADR 0009, point 5

**Statut : complet.** L'annotation du 30/12/2026 est ajoutée en fin de `/home/user/outil_usp/docs/adr/0009-rapport-fige-html-autonome-et-empreintes.md` (18 lignes). C'est le seul fichier du dépôt que j'ai écrit ; rien n'est commité.

J'ai vérifié la forme ci-dessous sur une copie de `HEAD` (`bb7f5b8`), dans `/tmp/claude-0/s/640476571211/scratchpad/proto`. Les correctifs d'essai sont à côté : `patch.py` (code) et `patcht.py` (tests). `coder` peut s'en inspirer, mais pas les appliquer tels quels : `app.R` et `R/display_helpers.R` ont changé depuis dans l'arbre de travail.

### Ce que dit l'annotation
- **Pourquoi rouvrir** : le point 5 faisait dépendre un test retenu de la case et d'une base choisie, alors que chaque base a déjà sa propre ligne.
- **Ce qui change** : un test retenu est une ligne cochée ; le bouton et la base disparaissent de la sélection, ainsi qu'un motif d'exclusion ; `isolate()` pour CV-38.
- **Ce qui reste** : la règle unique, le refus d'une sélection non alignée, la sélection par défaut, l'annexe avec sa colonne « Base », et les points 1 à 4, 6 et 7.

### Forme du code

**`R/display_helpers.R`**
1. **Colonne `base` de la sélection** : supprimée. La sélection ne porte plus que `cle` et `garde` ; la base se lit dans `tb$base`.
2. **`selection_defaut()`** : garder la condition `garde` **mot pour mot** : `tb$variante == "principale" & tb$base %in% c("commun", "z")`.
   - Piège : les cinq lignes sur ratios sont de variante `principale`. Réduire la condition à la variante les cocherait à l'ouverture (52 lignes au lieu de 47).
3. **`selection_reportee()`** : retirer la ligne `nouv$base[ok] <- ...`, rien d'autre.
4. **`filtrer_selection(tb, s)`** : garder le nom et les deux arguments, car le `.tex` (l. 603), `CONTEXT.md` et les tests la citent.
   - Corps : refus si `!nrow(tb)` ou si `s$cle` diffère de `cle_ligne_test(tb)`, puis `s$garde`.
   - Le contrôle d'alignement de `rapport_html()` (l. 3636-3637) y est **déplacé**, pas dupliqué. Sans cela, `tb` serait un argument inutilisé, et l'onglet Tests profite ainsi du même contrôle.
5. **Annexe du rapport figé** : retirer `sx` et la branche « calculé sur … ; base retenue pour ce test : … ». Garder les deux autres motifs, ainsi que `nom_base`, qui sert à la colonne « Base ».
6. **Commentaires à corriger** : l. 227-236, `id_entree_test()` (« case ou radio »), `selection_defaut()`, `selection_reportee()` (« sa case et sa base »), `filtrer_selection()`, en-tête de `rapport_html()`.

**`app.R`** (chercher par motif, les lignes bougent)
1. **Observateur** : retirer `idb` et le bloc `vb`.
2. **`panneau_personnalisation`** : `s <- isolate(sel_courante())`. Garder les dépendances à `TB()` et `version_tests()`, qui assurent le redessin après un calcul ou l'un des trois boutons.
3. **Bouton radio** : le remplacer par un texte gris sans saisie : « base unique », « z_t » ou « ratios ».
4. **Commentaires** : « sa case et sa base » (`conserver()`), « boutons radio », « apparies par leur libelle de base » (déjà faux aujourd'hui).
5. **Aide** : retirer « la base de résidus est également réglable » et « p-values exactes et asymptotiques sont valides ». Dire que les lignes sur ratios sont des lignes à part, décochées par défaut, et donner la règle R15. **Le texte est lu par `actuary`** (critère de l'issue).

**Tests**
- **`test_rapport_html.R:143-155`** : remplacer `s$base[c(i_z, i_r)] <- "r"` par `s$garde[i_z] <- FALSE`, et réécrire le commentaire (on décoche la ligne z_t, on coche la ligne sur ratios).
- **`test_rapport_html.R`, « motifs d'exclusion »** : la ligne z_t porte « test non conservé », et « base retenue pour ce test » a zéro occurrence dans le fichier. Changer aussi le libellé de l'assertion.
- **`test_application.R:1068`** : préfixe `b_test`, à changer par cohérence seulement.
- **`test_application.R:1075-1081`** : décocher la ligne 2 au lieu de changer sa base ; `garde` attendu `c(FALSE, FALSE, TRUE)` ; remplacer le contrôle de `.r380$base` par `names() = c("cle", "garde")`.
- **`test_application.R:1306-1333` et 1410** : supprimer `radios()` et son appel, le commentaire « cases et radios », et `identical(s$base, def$base)`.

**À ajouter**
- Tout cocher : `all(filtrer_selection(tb, s))` sur 54 lignes, et 54 lignes dans `output$tests_par_hypothese`.
- Une case décochée ne change pas le HTML du panneau, mais change la sélection (CV-38).
- Aucun `b_test_` dans le panneau.
- Cas négatifs directs de `filtrer_selection()` : clés d'une autre table, table vide.
- La sélection par défaut écarte les lignes `r`, avec `sum(tb$base == "r") > 0` vérifié d'abord.
- Le nombre d'assertions attendu du bloc Shiny (partie 1) est contrôlé (« 78 assertions rendues » en échec dès qu'on en ajoute une) : l'ajuster.

### Preuves (toutes *vérifiées* par exécution)

| Conclusion | Mesure |
|---|---|
| Sélection par défaut inchangée | Les 7 références : anciennes et nouvelles lignes retenues identiques (47 sur 54 en lognormal, 23 sur 25 en Merz-Wüthrich) |
| Rapport figé par défaut inchangé | `premium`, `reserve1`, `reserve2` : HTML PNG identique avant et après, heure de génération neutralisée |
| Même contrôle sur `premium_interieur` | Seule l'empreinte du résultat différait au premier passage ; identique ensuite. Le code d'origine seul fait de même : c'est CV-48, déjà suivi en #731 |
| « Tout conserver » | Avant : 49 sur 54. Après : 54 sur 54, et 25 sur 25 pour `reserve2` |
| `isolate()` | Panneau non redessiné après un clic ; redessiné si on le retire |
| Tests adaptés | `test_application` et `test_rapport_html` : 525 assertions, 525 ok |

**Non vérifié** : les deux clics à 60, 300 et 500 ms dans un navigateur, à la charge d'`app-review`. Je n'ai pas lancé la batterie complète sur la copie.

### Fiche et critères déclenchés
- **Fiche : `coder`**, comme au plan (§ 2.7). Aucun contrat de la liste du § 4.2 n'est touché : la sélection est un état local entre `app.R` et `R/display_helpers.R`, hors de `res`, de `GROUPES` et du moteur. Aucun résultat ne change.
- **Signalé** : un ADR accepté est modifié (§ 4.2, premier tiret), sur décision du mainteneur déjà prise.
- **Vérificateurs** : `audit`, `app-review` (Opus), et `actuary` pour le texte d'aide.

### À décider ou à consigner par la session
- **`CONTEXT.md`, l. 118, « Test retenu »** devient faux. Je ne l'ai pas modifié, votre consigne se limitant à l'ADR. Remplacer « cochée par l'utilisateur et calculée sur la base de résidus choisie pour ce test, ou à base unique » par « dont l'utilisateur garde la case cochée ; un test calculé sur deux bases de résidus a deux lignes, donc deux cases ». À faire dans le commit de l'ADR ou celui du code.
- **`docs/exigences.md` § 5.6 et le `.tex` (l. 601-604)** restent exacts : rien à reprendre.

**Prochaine action** : confier #724 à `coder` avec cette forme, puis faire lire l'aide par `actuary`. Commiter l'annotation avec le code ou après lui, car elle décrit le nouvel état au présent.
