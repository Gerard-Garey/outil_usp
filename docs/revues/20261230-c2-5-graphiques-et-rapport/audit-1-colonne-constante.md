**Audit léger de `c19eab72` (`moteur:`, Refs #729, #736) : conforme.** Aucun constat bloquant, majeur ou mineur. Aucune question pour `actuary`.

J'ai comparé par exécution le moteur du commit et celui de son parent, sur deux copies hors dépôt : `/tmp/claude-0/s/806248881350/scratchpad/audit-1/{old,new}`, scripts `m.R` et `c.R` du même répertoire.

**Correction** (`R/engine.R`, `mw_plots_data()`, bloc `regressions`)

| Triangle | Avant | Après |
|---|---|---|
| T4 (colonne constante exacte), T4e (écart relatif de 1e-8) | j = 1 : a = 1736,4 et b = NA ; base R en erreur « 'a' and 'b' must be finite » | a et b NA ; tracé complet |
| Première colonne constante (j = 0) | même erreur | a et b NA ; tracé complet |
| Deux colonnes constantes (j = 1 et j = 4) | même erreur | a et b NA sur les deux ; tracé complet |
| Colonne presque constante (pas de 1e-7 ou 1e-6) | pente finie très grande (783 804 ou 78 380), tracé correct | inchangé |
| Témoin sans colonne constante | tracé correct | inchangé |

- **n < 3** : a et b restent NA, comme avant (j = 5).
- **Poids** : `1 / C0` et le `try()` ne sont pas touchés par le diff. Je n'ai pas mesuré le cas C0 ≤ 0.

**Affichage**
- **Rapport figé en PNG** (`rapport_html(interactif = FALSE)`, `run_engine()` sur T4 et T4e) : on passe d'un bandeau « Graphique indisponible » et 14 images à aucun bandeau et 15 images.
- **plotly** : le graphique n'était pas perdu avant. Il contenait seulement une trace « avec constante » d'ordonnées NA, qui disparaît (17 traces, puis 16). Le rapport interactif n'a de bandeau ni avant ni après.

**Rien d'autre ne change dans `res`**
- Sur T4 et T4e (B = 99), la comparaison récursive par `identical()`, fonctions exclues, ne relève que `plots_data/regressions/2/a` (1736,423 → NA), plus l'horodatage et la durée du calcul.
- `tests/comparer_references.R --seuil 0` : les sept cas sont CONFORMES, avec 0 feuille non strictement identique.

**Tests** (`test_origine_non_identifiable.R`)
- Nouveau code : 17 assertions sur 17 réussies.
- Ancien code : 11 réussies et 6 échecs, exactement les six assertions #729 (moteur, base R et plotly, sur T4 et T4e). Le cas négatif est donc exécuté, et aucune n'est vide.

**Autres points de contrôle**
- **Architecture** : le calcul reste dans le moteur, et l'affichage n'est pas modifié.
- **Aléa** : aucune source nouvelle.
- **Registre des tests** : aucun `detail` ni `reference` nouveau ou modifié.
- **Documentation** : la précision à porter dans `sec:graph-mw` (« et si C(i,j) n'est pas constant sur la colonne ») est bien déclarée dans le message de commit et reportée à C3. Le `.tex` n'est pas à jour d'ici là.

**Non refait, selon la consigne** : la batterie unitaire complète (6 144 assertions, déclaration de `coder-approfondi`). Je n'ai lancé ni `test_reproductibilite.R` ni la concordance.

Je n'ai rien écrit dans le dépôt. `git status` ne montre que `docs/revues/20261230-c2-5-graphiques-et-rapport/`, non suivi et déjà présent à mon arrivée.
