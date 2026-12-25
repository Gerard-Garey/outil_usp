**Relecture bornée de #669 (commit `e6381bc`) : m2 et m3 sont levés. Un constat nouveau, majeur par application de la règle Q-79-5 : trois contrôles du script n'ont pas de cas négatif dans le script. Les chiffres et les phrases du tableau sont exacts.**

J'ai comparé avec la version auditée : ma copie a bien le md5 `0f8b3e8e…`, la version commitée `b301b3c8…`. Rien n'est écrit dans le dépôt.

## Constats précédents

- **m2 : levé.** La phrase ajoutée est exacte.
  - Le commit de fusion est daté du 30/11/2026, et l'API GitHub donne `merged_at` 2026-11-30T06:04:30Z.
  - Le troisième moteur est bien `R/engine.R` de `1740d01`, md5 `4288b3a7…`, identique à celui de l'arbre de travail actuel.
  - Le figer par SHA est le bon choix : le tableau restera rejouable après #670.
- **m3 : levé.** Le facteur NP vaut 1 en XIV-1 sous les deux textes. Le contrôle lit un champ qui existe : `facteur_np` vaut 0,8 en II-1 et 1 en XIV-1. L'égalité entre les deux dates n'est pas expliquée pour la réserve ; je ne demande rien de plus.
- **m1 :** en attente du visa, comme convenu.

## Constat nouveau

**M1. Majeur (règle Q-79-5 de ma fiche) : trois contrôles qui certifient le tableau n'ont aucun cas négatif dans le script.**
- **Emplacement :** `/home/user/outil_usp/tests/tableau_refus_xiv1.R`. Sont concernés :
  - `juger_main()`, branche FALSE : σ_USP, déclaration et texte applicable ;
  - `brutes_nettes` et `facteur_np_1` ;
  - `ancrage`.
- **Mesure :** la liste `NEGATIFS` est inchangée, avec 6 entrées, et aucune ne porte sur ces trois contrôles. Les refus de `juger_main()` sont couverts indirectement, par `juger_refus()`.
- **Oubli de ma part :** `ancrage` figurait déjà dans la version que j'ai auditée. J'aurais dû le relever au premier passage.
- **Scénario :** une retouche ultérieure du script pourrait rendre l'un de ces contrôles toujours vrai, sans que le tableau « 6 / 6 » le montre.
- **Portée réelle :** aucune sur le tableau actuel. J'ai exécuté les cas négatifs manquants, et tous les contrôles échouent comme il faut :

| Altération | Résultat |
|---|---|
| Aucune (témoin) | OK = TRUE, 16/16, ancrage 4/4 |
| Moteur de `main`, FALSE : σ_USP décalé de deux écarts machine (réserve 2) | « FALSE : sigma_USP different » |
| Moteur de `main`, FALSE : champ `activite_perequation` retiré | « FALSE : declaration ou texte applicable inattendu » |
| Moteur de `main` : calcul rendu au lieu des refus | 8 motifs, dont « pas de refus » |
| Moteur de `main` : quatre résultats NULL | trois motifs, aucun succès à vide |
| Échec de `juger_main()` injecté sur un cas | 15/16, échec listé, OK = FALSE |
| Facteur NP à 0,9, puis champ absent | contrôle faux, OK = FALSE dans les deux cas |
| σ_USP des primes nettes décalé de deux écarts machine | contrôle faux, OK = FALSE |
| σ_USP d'ancrage décalé de 2e-6 (réserve 2) | ancrage 3/4, OK = FALSE |

- **Correction suggérée (`coder`) :**
  - ajouter ces cas à `NEGATIFS`, au moins un par contrôle ;
  - pour `ancrage` et `brutes_nettes`, extraire le jugement dans une petite fonction, pour que le cas négatif passe par le même code ;
  - relancer ensuite le script avec `--remplacer` : le md5 du script et le décompte « 6 / 6 » changent, les σ_USP ne doivent pas bouger.
- **Décision :** aucune sur le fond. Si la session veut garder le script en l'état en s'appuyant sur les cas négatifs exécutés ici, c'est l'acceptation d'un constat majeur, donc un choix du mainteneur.

## Autres vérifications

- **Relance du script commité :** code 0, `CONTROLES OK`. Seules diffèrent du tableau versé les lignes Commande, HEAD et Durée. HEAD perd la mention « (script non suivi) », le script étant désormais commité.
- **Isolement :** l'environnement du moteur de `main` est distinct de celui d'après et de celui de l'arbre de travail.
- **Gardes ajoutées :** l'ascendance de `5320788` par rapport à `1740d01` et le format de la date de fusion sont contrôlés, avec refus explicite sinon.
- **Limite dite honnêtement :** l'en-tête du script précise que le résultat complet n'est pas comparé pour le moteur de `main`, seulement σ_USP et les refus. La ligne du tableau n'affirme rien de plus.
- **Batteries :** non relancées, le commit ne touche que le script et le tableau. Aucune question pour `actuary`.

**Conclusion : non conforme au sens strict, à cause de M1.** La correction est courte. Le contenu soumis au visa est juste, et rien de ce que j'ai mesuré ne change ce que le mainteneur doit viser.
