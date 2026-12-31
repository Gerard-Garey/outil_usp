> *Rédigé par la session principale (IA), le 31/12/2026.*

# `/code-review` des corrections de l'étape 6

Effort `high`, sur `93dee7ae...673c8a98` (branche `claude/regeneration-749` ; la phrase des primes de #755, postérieure, a été relue à part). Trois constats, classés « important » par l'outil :

| Constat | Suite |
|---|---|
| Le relevé de compatibilité (#702) ne suit pas le moteur de #749 | attendu : le relevé entre dans le même commit que le code |
| Attribut `colonnes_masquees` faux après `df$note <- NULL`, perdu après une sélection de colonnes ; une colonne masquée peut alors être lue (appel direct seulement) | déjà jugé par `actuary` (`actuary-6-validation-749.md`, § 3 : l'écrire suffit) et `audit` (M1) ; README complété ; touche σ_USP : porté à la question de fin de branche (plancher de CV-12) |
| La règle « Copies de travail » casserait le workflow `circuit-technique` | corrigé dans `CLAUDE.md` |
