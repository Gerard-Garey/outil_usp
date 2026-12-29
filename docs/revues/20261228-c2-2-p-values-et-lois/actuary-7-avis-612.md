# Avis rétrospectif : #612, p-values changées par `414e723c` sur les trapèzes d'essai

*Rédigé par l'agent actuary (IA), 28/12/2026. Lecture seule, `git status` vide à la fin.*

## Verdict : validé, avec une rectification du décompte

- Les trois écarts sont retrouvés à l'identique. Ils viennent de la seule méthode approuvée (simulation de la colonne J−1 avec l'estimateur direct, « V2 »).
- σ_USP, tout `parametre_final` et les 25 verdicts sont identiques au bit sur 8 × 5, 8 × 6 et 8 × 7.
- **Rectification : il y a quatre p-values changées, pas trois.** La quatrième est la p de famille M1 du 8 × 5 (ligne 22), 0,035 → 0,027. Elle est affichée en INFO, sans p retenue. Le tableau de `tableau_levee_mw04.R` ne montre que les p retenues : il imprime « INFO (—) » et ne peut pas la révéler. Je la valide aussi.

## Tableau avant / après (B = 999, graine 20260831)

- **Avant** : `e4ecb16e` (parent de `414e723c`), md5 de `R/engine.R` `730fc4d72b8e22dbabed7c0b0362b643`
- **Après** : `414e723c`, md5 `e771524ff25b6f3b5704865d982a8813`

| Trapèze, ligne | Avant | Après | Verdict | Réplications au moins aussi extrêmes que l'observé (sur 999) |
|---|---|---|---|---|
| 8 × 5, ligne 1 (PenteIntra, bilatérale) | 0,008 | 0,010 | ECHEC → ECHEC | queue haute : 3 → 4 ; p = 2 (n+1)/1000 |
| 8 × 5, ligne 5 (Alpha, queue haute) | 0,009 | 0,006 | ECHEC → ECHEC | 8 → 5 (3 sorties, 0 entrée) ; p = (n+1)/1000 |
| 8 × 7, ligne 1 (PenteIntra, bilatérale) | 0,086 | 0,094 | ALERTE → ALERTE | queue haute : 42 → 46 |
| *En plus :* 8 × 5, ligne 22 (p de famille M1) | 0,035 | 0,027 | INFO → INFO | statistique minP : 0,008 → 0,006 |

- **σ_USP, avant = après** : 0,04948541798115022 (8 × 5) ; 0,047579706708939767 (8 × 6) ; 0,046706115948659782 (8 × 7).
- **Aucune autre p ne change**, sur les 25 lignes : ni p exacte, ni p non simulée, ni p globale, ni les autres p de famille. Sur 8 × 6, aucune p ne bouge.
- Changent aussi, comme annoncé : `sigma_boot`, `stats_boot`, `ic_bootstrap`, et `err_mc` des lignes ci-dessus.
- **Moteur `74543865`** (tête au moment de la mesure, md5 `02e2ce09…`) : mêmes valeurs « après » pour les lignes 1, 5 et 22 à 25, et même σ_USP. La tête est passée à `68a0e9ef` (#713) pendant la consultation ; je ne l'ai pas mesurée.

## Cause

Le seul changement de calcul du diff est le prédicat `.mw_simulation_sigma_direct()`. Avant, l'estimateur direct ne servait que si la règle de minimum était nulle ou négligeable ; après, il sert pour tout trapèze dont la colonne J−1 n'est pas dégénérée. Le reste du diff porte sur des textes et des commentaires.

**Preuve par isolement** : dans le moteur d'avant, j'ai remplacé ce seul prédicat. L'objet `bootstrap` obtenu est `identical()` à celui d'après, sur les trois trapèzes.

## Explication par ligne

r = σ² de la règle / σ² direct de la colonne J−1. Les tirages à B = 9 999 séparent l'effet de la méthode de l'erreur Monte-Carlo.

| Ligne | r | B = 9 999, avant → après | Lecture |
|---|---|---|---|
| 8 × 5, ligne 5 | 2,17 (0,684 / 0,315) | 0,0098 → 0,0054 | **Effet réel.** L'ancienne règle simulait une colonne trop dispersée et gonflait la p. Le sens est celui de la lecture de la mesure : V0 (moteur d'avant) conservateur quand r est grand. |
| 8 × 5, ligne 1 | 2,17 | 0,0038 → 0,0040 | **Pas d'effet mesurable.** À B = 999, l'écart tient à une réplication ; il est sous l'erreur Monte-Carlo (0,004). |
| 8 × 7, ligne 1 | 0,16 (0,030 / 0,190) | 0,0758 → 0,0848 | **Effet dans le sens attendu.** V0 était libéral quand r est petit. La p se rapproche de celle du carré 8 × 8 (0,09), ce que visait V2. |
| 8 × 5, ligne 22 | 2,17 | 0,0163 → 0,0172 | Conséquence mécanique des lignes 1 et 5. L'écart à B = 999 est surtout du bruit Monte-Carlo. |

Aux deux valeurs de B, les verdicts sont les mêmes avant et après. σ_USP ne dépend pas de B.

## Les écarts étaient-ils annoncés ?

**Leur nature, oui ; leurs valeurs, non.**
- La lecture soumise à PA-2 (`docs/revues/20261123-a2-creneau/actuary-4-lecture-mesure-612.md`, § 6) dit : « Verdicts et p changent sur d'autres trapèzes, par construction ».
- L'annotation du 25/11/2026 de l'ADR 0005 (point 6) nomme PenteIntra et Alpha. Ce sont exactement les deux statistiques touchées.
- La PR #614 ne chiffre que `reserve2_trapeze` (8 × 6), où aucune p ne change. Ni les valeurs des 8 × 5 et 8 × 7, ni l'effet sur la p de famille M1 n'y figurent.

**Portée du manque.** σ_USP et les verdicts étant inchangés, ces p relevaient de la validation d'`actuary`, non du visa du mainteneur (`CLAUDE.md`, « Approbation des changements de résultats »). Le manque était un défaut de trace, que le présent avis comble. Aucun nouveau visa ni correction du moteur n'est nécessaire.

## Commande de mesure

Dossier : `/tmp/claude-0/s/784234532199/scratchpad/avis612/` (temporaire, à verser si vous voulez le garder)
- `LC_ALL=C.UTF-8 Rscript mesure.R` (md5 `68436a7c…`) : avant, après, isolement ; 203 s
- `Rscript lire.R` (md5 `07779716…`) : comptes de réplications
- `Rscript grand.R <moteur> <J> <B> 20260831` (md5 `d7364b63…`) : B = 9 999 et moteur `74543865`

Moteurs extraits par `git show` et chargés par `charger_moteur()` de `414e723c`. Appel : `run_engine(methode = "reserve2", triangle, segment = 1, annexe = "II", date_reference = "2026-12-31")`, sur les colonnes de `tests/donnees/triangle_mw.csv` (md5 `3e9a584d…`).

## Retour

- **Statut** : `complet`.
- **Résultat** : validé ; quatre p changées au lieu de trois.
- **Preuves**
  - *Vérifiées* : tout ce qui précède, par mesure exécutée ou passage cité.
  - *Hypothèse* : le rattachement du 8 × 5 à « r grand ». La lecture stratifiée détaillée portait sur le 8 × 7 ; pour Alpha sur 8 × 5, je m'appuie sur les quartiles extrêmes cités au § 1 de la même lecture, sans avoir vérifié leurs bornes.
  - *Validité à T = 8* : aucun résultat exact ne couvre ces tests. V2 repose sur une simulation sous un plan (ADR 0005) ; le présent avis n'y ajoute rien.
- **Informations manquantes** : aucune qui change l'avis. Moteur `68a0e9ef` non mesuré.
- **Décisions non résolues** : aucune.
- **Critères déclenchés** : changement de résultat (ancien, expliqué). Pas de désaccord de fond avec `audit`, dont le relevé est exact pour les p retenues et incomplet pour la ligne 22.
- **Constats hors périmètre** : l'en-tête de `tests/tableau_levee_mw04.R` cite « des p-values des lignes 1 et 5 » sans la ligne 22. Incomplet, non faux ; critère ADR 0018 : aucun.
- **Prochaine action recommandée** : consigner cet avis dans la PR en cours, avec le tableau et la mention « quatre p, dont une p de famille en INFO », puis clore le point. Ne pas retoucher le rapport d'`audit` déjà versé.
