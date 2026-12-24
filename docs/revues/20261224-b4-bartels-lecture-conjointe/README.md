# B4, Bartels et lecture conjointe (24/12/2026, PR #682)

> *Synthèse rédigée par la session principale (IA).*

| Pièce | Objet | Conclusion |
|---|---|---|
| `actuary-1-specification.md` | #659 à #663 et tranche B4 de #672, spécification amont | complète ; #659 rend les p de famille E. et globale d'avant #48, σ_USP inchangé (essai hors dépôt, à confirmer par la CI) ; question Q-1 au mainteneur |
| `audit-659-leger.md` | #659, audit léger | conforme avec réserves mineures ; m1 et m2 corrigés (deux assertions, mutations détectées), m3 écarté (ADR 0018) |
| `docwriter-659-minimal.md` | #659, correction minimale du `.tex` (M32) | concordance stricte à 0 écart ; **liste de ce qui reste faux ou périmé sur Bartels**, à reprendre au passage de fin de branche |
| `essais/` | prototypes d'`actuary`, écrits hors dépôt : `proto.py` (#662), `regime.R` et `reg4000.txt` (#661, aperçu à ne pas citer au document) | repères pour `coder` ; la spécification fait foi, chemins à adapter |

**Décisions du mainteneur, 24/12/2026.** Q-1 : (a), les deux contrôles de `tests/grille_regime_t8.R` en échec avant #48 sont corrigés dans #662. #659 : ordre de régénération donné, puis visa accordé sur le tableau de l'exécution 51664364412. Numéro de version : 4.1.0 gardé, sous la condition déjà prévue (B6, gel).
