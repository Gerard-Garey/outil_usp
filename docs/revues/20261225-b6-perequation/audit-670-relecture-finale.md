# Dernière relecture bornée de #670 : `e5a917c..2809539`, et report `4a5ffa7`

## Conclusion : conforme

C1 bis est levé, il ne reste aucun constat ouvert, et je n'en ai pas de nouveau. Tout a été exécuté sur des clones temporaires ; l'arbre est inchangé.

## 1. C1 bis : levé
Les comparaisons se font maintenant dans `juger_liees()`, sur les vraies tables, et les cas négatifs altèrent de vraies valeurs.

- **Les quatre comparaisons neutralisées ensemble dans le script réel :** `CONTROLES ECHEC`, code 1, 57 cas négatifs sur 63.
- **Une par une :** chacune est détectée (lignes 1 cas, verdicts 1, p-values 2, colonnes 6).
- **Fonctions amont figées :** `colonnes_changees()` (6 cas) et `motif_refus()` (7 cas) sont détectées aussi.
- **Jugements intacts :** 0 échec sur 63, aucun motif sans cas négatif.

## 2. Résumé du bandeau (`app.R`) : conforme
- **Aucune règle recopiée, aucun calcul statistique.** L'application redemande l'avertissement au moteur et le compare tel quel, sans nommer de segment ni lire le texte.
- **Condition d'affichage, exécutée** sur les trois méthodes, aux deux dates, σ saisi ou non :

| Cas | Mention |
|---|---|
| « Entièrement soumise » en XIV-1 | présente, 12 / 12 |
| Non soumise en XIV-1 | absente, 12 / 12 |
| « Entièrement » en XIV-2 | absente, 12 / 12 |
| « Entièrement » sans segment désigné (primes) | absente |
| Résultat refusé | aucun bandeau (par lecture : sortie `NULL` si `ok` n'est pas `TRUE`) |

- `test_application_partie_2.R` à `2809539` : 157 sur 157. Les deux assertions nouvelles couvrent le pluriel, le singulier et les absences.

## 3. Tableau : conforme
- **Lignes de résultats** (partie 1 jusqu'à « Feuilles par objet comparé ») : identiques à l'octet près à `e5a917c`.
- **Phrase du visa :** elle concorde avec la réponse « Visa accordé » transmise dans mon contexte, et les σ_USP sont ceux du tableau de `2d41b4a`. La question citait la branche, pas le commit : que `2d41b4a` ait été la version lue, je ne peux pas le vérifier. C'est à la session de le confirmer.
- **Texte modifié après le visa :** seule la phrase d'« En bref » sur le bandeau a changé. Elle décrit bien l'application actuelle et ne touche aucun chiffre.
- **Provenance :** les md5 du moteur, de `display_helpers.R` et du script concordent avec `2809539`. Je n'ai pas relancé le script intact de bout en bout à ce commit.

## 4. Report sur `claude/perequation` : conforme
- **`4a5ffa7` et `2809539` :** `R/engine.R`, le script et le tableau sont les mêmes fichiers (mêmes objets git). C'est vrai aussi au commit `app:` local, `b54e505`.
- **`b54e505` et `2809539` :** ils ne diffèrent que par des documents (`docs/`, `CONTEXT.md`). Tout le code et tous les tests sont identiques.
- **Tests à `4a5ffa7`, commit moteur seul :** `test_perequation.R` 52 sur 52, `test_application_partie_2.R` 147 sur 147. Le reste de la batterie n'y a pas été relancé.
- **À savoir, sans action :** à `4a5ffa7`, le tableau cite le md5 de `display_helpers.R` tel qu'il est après le commit `app:`. Il concorde dès `b54e505`.

## Limites
Batterie complète et contrôle au navigateur non faits. Aucune question pour `actuary`, aucun constat hors périmètre.
