# B4, Bartels et lecture conjointe (24 et 25/12/2026, PR #682)

> *Synthèse rédigée par la session principale (IA).*

| Pièce | Objet | Conclusion |
|---|---|---|
| `actuary-1-specification.md` | #659 à #663 et tranche B4 de #672, spécification amont | complète ; #659 rend les p de famille E. et globale d'avant #48, σ_USP inchangé (essai hors dépôt, à confirmer par la CI) ; question Q-1 au mainteneur |
| `audit-659-leger.md` | #659, audit léger | conforme avec réserves mineures ; m1 et m2 corrigés (deux assertions, mutations détectées), m3 écarté (ADR 0018) |
| `docwriter-659-minimal.md` | #659, correction minimale du `.tex` (M32) | concordance stricte à 0 écart ; **liste de ce qui reste faux ou périmé sur Bartels**, à reprendre au passage de fin de branche |
| `audit-660-leger.md`, `audit-660-relecture.md` | #660, audit léger puis relecture de la reprise | conforme |
| `actuary-3-textes-660.md` | #660, textes finals | « le plus souvent faible ou non mesurée » : la puissance de D. et M2 n'est mesurée contre aucun des écarts qu'elles visent ; remplace C.1 de la spécification |
| `app-review-660-legere.md` | #660, longueur et rendu | aucun écart d'affichage ; deux remarques de lisibilité, retenues |
| `audit-662-leger.md`, `audit-662-relecture.md` | #662, audit léger puis relecture | un majeur (chemin `--scenario` sans contrôle), corrigé ; conforme |
| `actuary-2-critere-661.md` | #661, critère de lecture complété avant l'exécution | corrige D.2 (« valide comme borne » retiré) |
| `audit-661-leger.md`, `audit-661-relecture.md` | #661, script de calibration | conforme |
| `actuary-4-lecture-661.md` | #661, lecture de la sortie officielle et textes du document | écarts conservateurs sous les volumes de J2 ; le sens dépend de l'ordre des volumes ; Q-2 |
| `actuary-5-ordre-volumes-et-visa.md` | protocole de la mesure d'ordre ; visa du `.tex` | validé avec réserves V-1 à V-4 ; texte à emplacements, rempli par `actuary-6` |
| `coder-661-ordre-volumes.md`, `audit-661-ordre-volumes.md` | mesure d'ordre | conforme, trois mineurs sans reprise |
| `actuary-6-textes-definitifs.md` | #661, textes définitifs du document sur l'ordre des volumes, V-1 à V-5 | plan I cité (0,1061, le plus haut) ; ordres défavorables non uniques ; aucun cas d'information du mainteneur rencontré, trois faits signalés dans la PR |
| `actuary-7-visa-final.md` | relecture de la dernière retouche du `.tex` | visa plein, réserves levées ; une phrase du suivi `II.md` corrigée |
| `docwriter-fin-de-branche.md` | passage de fin de branche du document | complet ; quatre écarts aux textes d'`actuary`, acceptés |
| `audit-revue-finale.md` | revue finale complète (règle 10), tête `f1659ec` | conforme avec réserves : m1 (cas T = 5, `fiche:p-famille`), m2 (suivi `IV.md`), m3 (corps de la PR), corrigés ; `/code-review` sur le même diff : aucun constat important |
| `essais/` | prototypes d'`actuary`, écrits hors dépôt : `proto.py` (#662), `regime.R` et `reg4000.txt` (#661, aperçu à ne pas citer au document) | repères pour `coder` ; la spécification fait foi, chemins à adapter |

**Décisions du mainteneur, 24/12/2026.** Q-1 : (a), les deux contrôles de `tests/grille_regime_t8.R` en échec avant #48 sont corrigés dans #662. #659 : ordre de régénération donné, puis visa accordé sur le tableau de l'exécution 51664364412. Numéro de version : 4.1.0 gardé, sous la condition déjà prévue (B6, gel).

**Décisions du mainteneur, 25/12/2026.** Q-2 : documenter l'écart de Mann-Kendall, moteur inchangé. Mesure de l'ordre des volumes : versionnée dans B4. `tests/conservatisme_interieur_t8.R` : une phrase d'en-tête (la variante « valeurs brutes du moteur courant » proposée par `architect` s'est révélée fausse à l'exécution : voir `coder-661-ordre-volumes.md`).
