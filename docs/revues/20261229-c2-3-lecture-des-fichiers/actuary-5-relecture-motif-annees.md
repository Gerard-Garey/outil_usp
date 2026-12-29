**Relecture du motif de `.motif_colonne_annees()` (#718, règle 9) — verdict : ACCEPTÉ, sans réserve.**
*Agent actuary (IA), 29/12/2026. Clone `f718`, index, `R/engine.R` md5 `cbf6a3c5…`, non modifié.*

1. **La critique de ma version était fondée.** Je n'avais vérifié mon remède que sur le trapèze droit. Le nouveau texte la corrige : il ne tranche plus entre années d'accident et de développement, et donne un remède pour chacune.
2. **Exact dans les 20 affichages obtenus**, sur le carré 8 × 8 et le trapèze 8 × 6 : numéro de colonne, première et dernière valeurs, nature du titre. « Semble porter des années » reste prudent, y compris pour un simple numéro de ligne (« num », 1 à 8) ou de vrais montants.
3. **Chaque remède suivi dans son cas mène au bon σ_USP** (0,0498 pour le carré, 0,0476 pour le trapèze), ou à un nouveau refus qui indique la suite :
   - titre `i` : colonne « annee » ou sans titre en tête, « annee » en dernier ;
   - colonne retirée quand `i` existe déjà ; la titrer `i` par erreur est refusé (en-tête en double) ;
   - « num » puis « annee » : signalées l'une après l'autre, résultat juste à la fin ;
   - triangle transposé titré « dev », remis dans le bon sens : juste ; si le coin garde « dev » ou « annee », nouveau refus, puis `i` ;
   - montants 10 à 17 titrés `j0` : même σ_USP que le fichier déjà titré `j0`.
4. **Aucun σ_USP faux n'est plus conseillé.** Il en reste un si l'utilisateur donne `i` à des années de développement d'un carré (0,0743, mesure de la consultation précédente) : c'est contraire au texte, et cette limite est déjà à écrire au document.
5. **Tests** : `test_entetes_triangle.R`, 54 sur 54. Non rejoués : classeurs, autres batteries, tableau complet.

**Retour** : statut `complet` ; preuve `/tmp/claude-0/s/743482382977/scratchpad/act717/m3.R` ; aucun texte dicté ici ; aucun critère d'escalade ni constat hors périmètre. Prochaine action : figer le moteur, puis visa du mainteneur sur #718.
