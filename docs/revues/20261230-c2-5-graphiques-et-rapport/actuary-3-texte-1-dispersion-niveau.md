# Texte 1, « environ un cas sur dix » : avis révisé

**Avis : (b). Le texte 1 de la dispersion-niveau est à corriger ; gravité : majeur. `audit` a raison.** Je retire mon acceptation de ce texte. Les sept autres restent acceptés, dont le texte 1 du QQ-plot.

**Mon erreur.** J'avais relevé le 8,62 % et la mention « la mesure ne tranche pas », mais je les avais classés en mineur. Je n'avais pas cherché la consigne dans `CONTEXT.md` ni dans l'ADR 0014.

## Pourquoi (a) ne tient pas *(vérifié)*

- **La consigne est écrite à quatre endroits concordants**, tous issus de #667 :
  - critère K1, fixé avant la mesure (`tests/niveau_bandes_regime_t8.R`, l. 70-79) : pour une cellule non tranchée, le texte « retire "environ un cas sur dix" pour elle » ;
  - ADR 0014, annotation du 25/12/2026, l. 154 : l'expression « ne s'y écrit pas » ;
  - `CONTEXT.md:50`, sous « _Avoid_ » ;
  - `.tex`, l. 16086-16091.
- **Le texte s'affiche sur le jeu exclu.** `premium_interieur` donne le texte 1 à B = 999. L'écran énonce donc le taux que l'ADR interdit d'écrire pour lui. Parler « de la méthode » ne suffit pas : l'utilisateur lit la phrase à côté de ce graphique.
- **Annoter `CONTEXT.md` pour l'admettre** reviendrait à assouplir après coup un critère fixé avant la mesure.

**Pourquoi majeur et non bloquant.** L'écran contredit un ADR accepté et le document, sur un cas de référence. L'effet sur la lecture est faible et va dans le sens prudent : la sortie y est plutôt plus rare qu'annoncé. Aucun résultat n'est touché.

## Texte final exact, dispersion-niveau, texte 1

> « Dispersion-niveau : delta estimé est intérieur, la bande à lire est la bande simultanée en tirets, qui a la même loi de référence que les p-values Monte-Carlo. Seule la courbe lissée s'y compare, non les points. Si elle en sort, c'est un écart, que la bande est construite pour limiter à un cas sur dix au plus sur des données simulées sous le modèle ajusté, à delta intérieur ; si elle y reste, cela ne prouve pas l'adéquation. Les autres bandes (aplats et pointillés) ne se lisent pas seules. »

**Seul changement** : « que des données simulées sous le modèle ajusté, à delta intérieur, produisent aussi dans environ un cas sur dix » devient « que la bande est construite pour limiter à un cas sur dix au plus sur des données simulées sous le modèle ajusté, à delta intérieur ».

**Pourquoi c'est vrai sur tous les jeux** *(vérifié, code et mesure)* :
- La phrase énonce la règle de construction, non un taux mesuré. `engine_rang_simultane_dh()` ne retient un rang que si le taux (4.17) est ≤ 0,10. Sur `premium_interieur`, ce taux vaut 0,091.
- C'est la formulation du document : un écart que la règle « destine à 10 % au plus des tirages » à delta réestimé intérieur (l. 16068-16069).
- « Est construite pour » est nécessaire. Écrire « au plus un cas sur dix » comme un fait serait faux : le taux hors échantillon atteint 10,07 % sur un jeu simulé.
- Elle couvre aussi les jeux non mesurés (T différent de 8, régime intérieur plus rare), réserve que je laissais en hypothèse.

## Ce qui ne change pas

- **QQ-plot, texte 1 : maintenu.** Les trois cellules mesurées satisfont le critère (9,12 à 9,71 %, intervalles dans [8 ; 12] %), et aucune consigne ne l'exclut. La différence de rédaction entre les deux graphiques reflète la mesure.
- **`CONTEXT.md`, ADR 0014 et `.tex` : aucune annotation**, ils sont justes. C'est le texte de l'écran qui s'en écartait.

## Suites

- **Test à adapter** : dans `tests/unitaires/test_rapport_html.R`, la constante `SIM` (l. 4207) sert aux deux graphiques (l. 4214 et 4223). Il faut une chaîne propre à la dispersion-niveau.
- **Relecture** : ce texte est dicté par moi ; une consultation neuve d'`actuary-approfondi`, ni moi ni `actuary-1`, le relit en place (règle 9).
- **PR** : consigner que mon acceptation du texte 1 (H2) est remplacée par le présent avis.

**Statut** : `complet`. **Critère déclenché** : le désaccord avec `audit` est levé, je me range à son constat. **Décision non résolue** : aucune. **Constat hors périmètre** : aucun. Aucun fichier du dépôt modifié.
