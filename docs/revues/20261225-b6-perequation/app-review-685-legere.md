> *Rapport d'`app-review` (IA), 26/12/2026, versé tel quel.*

## Revue légère (app-review) du diff non commité de `/home/user/outil_usp/R/display_helpers.R`, #685

**Conclusion : conforme. Aucun écart, aucune issue à proposer.**

### Points de contrôle concernés

| Point | Résultat |
|---|---|
| Diff | Seul le champ `sous` change, pour les groupes `B.` (H1), `C.` (H2) et `E.` (H4) de `GROUPES` (l. 148-161). Titres, `cle`, `ref` et les autres groupes sont identiques à `HEAD`. |
| Textes | Ce sont ceux demandés par #685. Le texte H4 reprend les mots du document (`sec:h4`) et dit « lecture de l'outil, non du texte ». |
| Onglet Tests et rapport figé : même texte | Conforme. Pour chaque méthode, les sous-titres relevés sont identiques dans l'application et le rapport, à toutes les largeurs et dans les deux vues. |
| Aucun calcul hors du moteur | Conforme, ce sont des chaînes seules. |
| Merz-Wüthrich | Inchangé : les entrées M1 à M6 et `LC` sont identiques à `HEAD`, et l'affichage mesuré ne présente ni troncature ni débordement de sous-titre. |
| Disposition, Données, graphiques, Calibration, messages | Non touchés par le diff. |

### Mesure au navigateur (Chromium)
- **Conditions :** primes, réserve n° 1 et Merz-Wüthrich, données par défaut, B = 99. Rapport téléchargé depuis l'application.
- **Largeurs :** application en vues Synthèse et Détail et rapport à l'écran à 1440, 1280, 800 et 400 px ; rapport en média impression à 718 et 1047 px.
- **Sous-titres :** dans toutes les combinaisons, aucun n'est tronqué, ne sort de son bloc ou de la fenêtre, ni ne chevauche la ligne suivante. Ils se replient normalement, en 12,5 px.

Nombre de lignes du sous-titre H4 (150 caractères), identique en primes et en réserve n° 1 :

| Largeur | Application | Rapport à l'écran |
|---|---|---|
| 1440 et 1280 | 1 | 1 |
| 800 | 2 | 2 |
| 400 | 3 | 3 |

À l'impression, il tient sur 2 lignes à 718 px et 1 ligne à 1047 px. H1 et H2 tiennent sur 1 ligne, sauf à 400 px (2 lignes). La lisibilité est bonne sur les captures ; il n'y a pas lieu de retirer « résiduelle ».

### Constats hors périmètre (sans effet de ce diff)
1. **Débordement horizontal de tableaux dans le rapport figé.** La largeur de page atteint 746 px pour 400 (662 en Merz-Wüthrich), et 730 px pour 718 à l'impression en primes et réserve n° 1 (tableau de l'annexe des tests exclus). La largeur reste la même quand on remet les anciens sous-titres dans la page. ADR 0018 : aucun critère.
2. **Erreur JavaScript `ReferenceError: GLOBAL is not defined`**, dans l'application et dans le rapport. Elle vient du script embarqué « typedarray 0.1 » (`rapport_premium.html`, l. 1976), une dépendance de plotly telle qu'installée dans cette session. Les graphiques du rapport primes s'affichent quand même (14 graphiques plotly). Je n'ai pas vérifié si elle apparaît avec une autre installation de plotly. ADR 0018 : aucun critère.

### Limites
- Je n'ai pas lancé les batteries de tests. J'ai seulement vu que `test_application_partie_2.R` et `test_rapport_html.R` figent les trois nouvelles chaînes.
- L'annexe XIV n'a pas été mesurée.
- Je n'ai pas revu les autres fichiers modifiés (`R/engine.R`, `CONTEXT.md` au-delà de la cohérence du texte H4, ADR 0022).

Le dépôt n'a pas été modifié et l'application lancée pour la mesure est arrêtée. Les scripts et captures sont dans `/tmp/claude-0/s/471224103984/scratchpad/r685/` (mesures : `/tmp/claude-0/s/471224103984/scratchpad/r685/m.log` ; captures : `/tmp/claude-0/s/471224103984/scratchpad/r685/out/`).
