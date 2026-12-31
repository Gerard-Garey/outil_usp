« Rends, pour chaque point de contrôle : conforme ou écart, avec l'emplacement (fichier, ligne ou sortie Shiny) et un scénario reproductible. »

# Revue légère du diff de #755 (aide de saisie des réserves)

**Conclusion : conforme.** Aucun écart bloquant ni majeur. Deux remarques mineures, facultatives. Aucune issue proposée.

**Objet relu** : `755.patch` appliqué sur `8d6f2ac7`. Il touche `app.R` (aide `output$aide_donnees`, l. 1245-1275) et `tests/unitaires/test_application_partie_2.R`. Mon diff est identique à celui du dépôt du `coder`. Le fond du texte est laissé à `regulatory`. Je n'ai pas lu l'issue #755 ; le périmètre vient de CV-9 (`docs/revue-de-version.md`) et de `actuary-5-specification-749-et-texte-755.md`, § B.

## Points de contrôle

| Point | Verdict |
|---|---|
| Disposition, bouton « Relancer les calculs » | Conforme. Le patch n'ajoute que des chaînes littérales : aucun observateur ni déclenchement. Le panneau de droite est inchangé. |
| Onglet Données | Conforme. Les deux phrases affichées sont identiques au texte dicté par `actuary` (comparaison du texte rendu au navigateur avec les citations du § B). Aucune donnée ni contrôle n'est touché. La mention « Pour le risque de reserve 1 » lève l'ambiguïté avec les primes, qui admettent des données brutes. |
| Aucun calcul hors du moteur | Conforme. Les lignes ajoutées à `app.R` sont du texte seul. |
| Messages | Conforme. Aucune erreur JavaScript ni console, aucune erreur R affichée sur les captures examinées. « L'outil ne le verifie pas » ne contredit pas le moteur : il refuse la déclaration « brutes » en réserve (`R/engine.R`, `.nature_erreurs()`), mais ne contrôle pas les montants. |
| Onglets Tests, graphiques, Calibration | Non concernés par le diff. |

## Mesure au navigateur

Chromium, `deviceScaleFactor` 1, application avec et sans patch, trois méthodes plus l'import du trapèze `tests/donnees/triangle_mw_trapeze.csv`. Aucun débordement horizontal.

Nombre de lignes de l'aide, avant puis après (hauteur ajoutée) :

| Fenêtre | Primes | Réserve n° 1 | Réserve n° 2 |
|---|---|---|---|
| 1920 x 1080 | 4 → 5 (+20 px) | 4 → 5 (+20) | 3 → 5 (+40) |
| 1366 x 768 | 5 → 7 (+40) | 5 → 7 (+40) | 5 → 7 (+40) |
| 1280 x 900 | 5 → 8 (+60) | 5 → 8 (+60) | 5 → 7 (+40) |
| 1024 x 768 | 7 → 10 (+60) | 7 → 10 (+60) | 6 → 9 (+60) |
| 768 x 1024 | 9 → 13 (+80) | 9 → 13 (+80) | 8 → 12 (+80) |
| 390 x 844 | 15 → 21 (+120) | 15 → 21 (+120) | 13 → 20 (+140) |

- **Longueur** : environ 680 → 985 caractères pour les séries, 580 → 865 pour le triangle.
- **Aperçu des contrôles après import du trapèze (acquis de #567)** :
  - En 1366 x 768, il reste entièrement visible (bas à 752 px sur 768), comme en 1280 x 900.
  - En 1024 x 768, son bas sortait déjà de la fenêtre avant le patch (795 px, 855 après). Le premier avertissement, sur la géométrie du triangle, reste lisible en entier.
- **Primes en 1366 x 768** : le haut de la grille descend de 667 à 707 px. Le bouton de calcul, dans le panneau de droite, ne bouge pas.

## Qualité des assertions

- Les comparaisons sont exactes (`fixed = TRUE`) et bornées des deux côtés par le texte voisin : une phrase déplacée, altérée ou glissée dans la partie « primes » ferait échouer.
- Les négations vérifient que la phrase d'une méthode n'apparaît pas dans l'aide de l'autre.
- La méthode est remise à `premium` avant la suite du bloc, et le décompte passe de 265 à 267, soit les deux assertions ajoutées.
- Journaux du `coder`, que je n'ai pas réexécutés (cœurs partagés) : témoin sans patch à 3 échecs sur 268, puis 268 ok avec le patch.

## Remarques mineures

Aucune n'a d'effet sur σ_USP, un verdict ou la conformité.

1. **Lisibilité** (sur la branche, critère ADR 0018 : aucun) : `app.R:1246-1275`.
   - L'information nouvelle est au milieu d'un paragraphe gris d'un seul bloc, où un utilisateur peut la manquer.
   - Des sauts de paragraphe l'isoleraient sans changer les mots. Il faudrait alors adapter les assertions à comparaison contiguë.
2. **Assertions** (critère : aucun) :
   - L'aide des séries est la même en primes et en réserve n° 1. L'assertion ajoutée sous `reserve1` recoupe donc largement celle de #686.
   - Le libellé de cette dernière ne mentionne pas #755, alors qu'elle contrôle désormais aussi la phrase nouvelle.

**Hors diff** (critère : aucun) : « laiss&eacute;es » (`app.R:1249`) est le seul mot accentué de cette aide, écrite sans accents. Le patch déplace la ligne sans créer ce défaut.

## Pièces

- Captures : `/tmp/claude-0/s/133555905580/scratchpad/app755/captures/`
- Mesures : `/tmp/claude-0/s/133555905580/scratchpad/app755/mesures.json`
- Script : `/tmp/claude-0/s/133555905580/scratchpad/app755/mesure.js`

Je n'ai rien écrit dans `/home/user/outil_usp`. Les fichiers non suivis de `docs/revues/` ne viennent pas de moi. Mes deux applications de test sont arrêtées (les notifications « exit code 144 » viennent de cet arrêt).
