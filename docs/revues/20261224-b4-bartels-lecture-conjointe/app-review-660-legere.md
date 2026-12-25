*Rapport de l'agent app-review (IA), 25/12/2026, versé tel quel par la session principale.*

**Revue légère #660 (affichage) : aucun écart d'affichage.** La mesure au navigateur est partielle pour la vue de l'application, faute de Shiny et de Bootstrap. Rien n'a été modifié dans le dépôt ; `git status` montre les 9 fichiers déjà modifiés par la réalisation.

**Longueurs** (commentaire après substitution, dans `premium` et `reserve2` relancés)
- Maximum : 387 pour les lignes de famille et 391 pour la ligne globale, contre 375 et 385 avant. Les sept références donnent le même maximum de 391.
- Gabarits : 345 et 391, contre 333 et 385 avant.
- `reserve1` sur une série synthétique de 24 ans, B = 99 : maximum 391.

**Points de contrôle concernés**

*Tests et restitution : conforme.*
- `.commentaire_replie()` (`/home/user/outil_usp/R/display_helpers.R`) affiche entiers les textes de 400 caractères au plus. Aucun des textes des sept références n'est replié.
- Avec T-3a ou T-3b joint (514 et 621 caractères testés sur la ligne globale, 12 tests), le texte reste aussi entier. Aucune fin de phrase à 400 caractères ou plus ne précède la dernière phrase. Pour les lignes de famille, je le déduis des positions de fin de phrase, sans l'avoir exécuté.
- La découpe ne lit que la ponctuation. Les crochets et les parenthèses des nouveaux textes sont équilibrés.
- Je n'ai trouvé ni troncature CSS (`text-overflow`, ellipse) ni infobulle portant ces textes. La vue Synthèse n'affiche pas le commentaire.

*Échappement : conforme.* `<`, `>` et `&` passent par `.echap_html()`. Les guillemets, crochets et parenthèses sont placés dans du texte de cellule, jamais dans un attribut HTML.

*Aucune lecture du texte du `detail` : conforme.* Ni `app.R` ni `display_helpers.R` ne lisent le sens du texte. `.commentaire_replie()` ne reconnaît que les suffixes constants du moteur (`endsWith`), et les nouveaux textes n'en portent aucun. Seuls les tests unitaires comparent le texte, et ils sont mis à jour.

**Mesure Chromium**, textes avant et après substitués dans le même résultat :

| Page | Largeurs | Effet sur la hauteur des lignes |
|---|---|---|
| Vue Détail approchée de l'application | 1366 et 1920 | identique (176 px en `premium`, 146 px en `reserve2`), colonne à 370 px |
| Rapport figé, écran | 1366 et 1920 | de 0 à +30 px |
| Rapport figé, impression A4 portrait (émulée) | 794 | de 0 à +20 px |
| Rapport figé, impression A4 paysage (émulée) | 1123 | identique |

Aucune cellule n'est coupée et le texte est présent jusqu'à sa dernière parenthèse.

**Non vérifié**
- L'application Shiny réelle, avec Bootstrap : ma page n'en reprend qu'une CSS approchée.
- Firefox, un PDF réellement imprimé et le rapport en mode plotly.
- Les textes T-3a et T-3b au navigateur, et les cinq autres cas de référence au navigateur.
- Ces lignes dans l'annexe « tests exclus » (même chemin `.txt()`, lu dans le code seulement).
- Un essai `premium` sur 24 ans a été refusé par le moteur, faute de nature des données déclarée dans mon script ; je ne l'ai pas relancé.

**Lisibilité pour un actuaire** (deux remarques mineures, à l'arbitrage d'`actuary`)
1. **« dans les simulations sur 8 annees »** est ambigu. La même ligne parle de p Monte-Carlo, et le lecteur peut comprendre « les réplications de ce calcul » alors qu'il s'agit d'études de puissance externes. Piste : « dans les etudes prealables sur 8 annees » (6 caractères de plus, soit 397 pour la ligne globale).
2. **« sans designer l'hypothese en defaut »** peut laisser entendre qu'une seule hypothèse est en défaut. « sans designer d'hypothese en defaut » garde la même longueur ; le test unitaire cite la formule actuelle et serait à ajuster.

**Pour la suite**
- `/home/user/outil_usp/docs/latex/doc_tests_usp.tex`, vers les lignes 19794 à 19810, cite encore les anciens T-1 et T-2 et commente « Puissance non mesurée ». C'est à traiter par `docwriter`.
- La marge sous les 400 caractères n'est plus que de 9 caractères sur la ligne globale.

**Constat hors périmètre** (ADR 0018 : critère « aucun », préexistant, présentation seule)
- Dans le rapport figé, la colonne « Motif / commentaire » de la vue Détail n'a pas la largeur minimale que pose l'application (`LARGEURS_DETAIL`). Elle tombe à 93 px à l'écran, avec des lignes de 532 px, contre 517 px avant ce diff. Je ne propose pas d'issue.

Scripts et pages mesurées : `/tmp/claude-0/s/504854293778/scratchpad/v660/`.
