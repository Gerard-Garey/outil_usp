> *Rédigé par l'agent `actuary` (IA), le 30/12/2026 ; consultation distincte de celle qui a dicté le texte.*

## Relecture en place de C-1 (texte dicté, l. 5838-5840) — tête `bf1dd3bc`, `R/engine.R` md5 `77ad0b9f…`

**Verdict : accepté.** Aucune affirmation fausse, aucune correction demandée.

**Phrase vraie.** `.xlsx_fichier_feuille()` passe à la balise suivante si `r:id` ne correspond à aucune relation (`if (!length(l)) next`, l. 11235) ou si le `Type` de la relation n'est pas celui d'une feuille de calcul. Mesuré sur mes propres classeurs forgés à deux feuilles (« Donnees », puis « Ancien »), B = 99 :

| Classeur | Feuille lue | σ_USP ou issue |
|---|---|---|
| Témoin | Donnees | 0,1114524114 |
| `r:id` sans relation | Ancien, sans refus | 0,4756915273 |
| `Type` en `/feuille` ou en `/chartsheet` | Ancien, sans refus | 0,4756915273 |
| Attribut `r:id` absent | aucune | refus, « attribut r:id absent… » |
| Une seule feuille, `r:id` sans relation | aucune | erreur « aucune feuille trouvee » |

**Renvoi juste.** La règle « Désignation de la feuille lue » existe (l. 5934) et porte la limite (l. 5977-5980), avec les mêmes valeurs arrondies (0,4757 et 0,1115).

**Paragraphe cohérent.** La contradiction entre la l. 5838 et la limite est levée. « Le contrat est fermé » (l. 5846) et « l'admission refuse toute forme hors du contrat » (l. 6262-6263) se lisent avec un contrat désormais défini limites comprises ; la l. 6263 renvoie en outre à la relecture des données affichées.

**Imprécisions relevées, non fausses, à laisser (E-29/12) :**
- Prise à la lettre, l'incise engloberait la balise sans attribut `r:id`, qui est refusée. La règle citée le dit expressément, et l'écart va dans le sens de la prudence.
- « Passée sans refus » vaut pour la balise. Si aucune autre feuille de calcul ne suit, le classeur n'est pas lu.
- La règle ne décrit que la relation absente et la feuille de graphique ; le `Type` inattendu n'est couvert que par l'incise.

**Retour.** Statut : `complet`. Vérifié : mesures ci-dessus, code et section lus, `concordance_doc_moteur.R --strict` à 0 écart. Non vérifié : rendu du PDF, classeurs écrits par Excel, batteries de tests (non relancées). Décisions non résolues, critères déclenchés, constats hors périmètre nouveaux : aucun. Prochaine action : compilation et commit du PDF de fin de branche.
