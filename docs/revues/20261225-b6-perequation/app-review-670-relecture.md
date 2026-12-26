**Relecture bornée de l'interface de #670 à `2809539` (diff depuis `3b3d445`) : conforme, E1 et E2 levés, aucun nouvel écart.**

Mesure au navigateur à 1280×800 et 1920×1080, B = 199, date 31.12.2026, jeux par défaut. Application arrêtée, `git status` propre. Les batteries de tests n'ont pas été lancées.

| Point | Constat |
|---|---|
| E1 (aide « Nature des données ») | **Levé.** La phrase « Activite declaree entierement soumise … l'ecart type de l'acte d'execution remplace le sigma brut de l'annexe » est affichée. Elle est en fin de paragraphe, et la première phrase « Brutes : … sigma brut de l'annexe » est inchangée : l'exception se lit, mais après coup. |
| E2 (bandeau du σ saisi) | **Levé**, dans l'onglet Calibration (navigateur, σ saisi 0,05) et dans le rapport figé (`rapport_html()` exécuté) : « et non le parametre reglementaire (meme s'il en egale la valeur) ». |
| Aide en trois paragraphes | **Conforme** : objet, puis définitions une par ligne dans l'ordre des boutons, puis exigences. Les définitions se repèrent bien mieux. Le bloc fait 750 px à 1280 (720 avant) et 510 px à 1920 (480 avant), sans débordement. |
| Résumé replié, « entièrement » en XIV-1 | **Conforme** dans les trois méthodes, σ saisi compris : « 3 avertissements de validation du calcul, dont la déclaration de péréquation ». Bandeau toujours replié, sur une ligne de 19 px aux deux largeurs. |
| Résumé, « non soumise » | **Conforme** : « 2 avertissements de validation du calcul », dans les trois méthodes. |
| Résumé hors XIV-1 (XIV-2 et annexe II, choix « entièrement » resté dans le panneau masqué) | **Conforme** : aucune mention (primes). |
| Aucun calcul hors du moteur | **Conforme** : le résumé compare l'avertissement du moteur à la liste affichée, sans lire son texte ni porter de règle de segment. |
| Ligne de l'annexe dans la table (texte changé par le moteur) | « 0,0500 (remplace par l'ecart type de l'acte d'execution) », juste aussi avec σ saisi. |

Seule remarque, cosmétique (ADR 0018 : aucun) : « la déclaration de péréquation » porte des accents, alors que le début du même résumé et le panneau n'en portent pas.

Captures mises à jour (les deux premières remplacées) :
- `/tmp/claude-0/s/598891991756/scratchpad/captures-670/1-panneau-declaration-1280.png` (nouvelle aide)
- `/tmp/claude-0/s/598891991756/scratchpad/captures-670/2-resultat-entierement-bandeau-1920.png` (résumé replié)
- `/tmp/claude-0/s/598891991756/scratchpad/captures-670/3-table-parametre-standard-1280.png` (**ancienne** : la ligne de l'annexe y porte encore « remplace, non retenu dans le melange »)
