*Rapport de l'agent audit (IA), 25/12/2026, versé tel quel par la session principale.*

**Conclusion : conforme.** Aucun constat ouvert ; mon mineur sur T-1 est levé. Relecture bornée de la reprise de #660, diff non commité contre 75288a6. J'ai travaillé sur une copie ; les 9 fichiers de l'arbre lui étaient encore identiques en fin de contrôle (`cmp`).

| Contrôle | Résultat |
|---|---|
| Lettre des deux textes | `identical()` au bloc R de la dernière section d'`actuary-3-textes-660.md`, pour T-1 et T-2. |
| Portée dans `R/engine.R` | 484 expressions avant et après ; seules `DETAIL_P_FAMILLE` et `DETAIL_P_GLOBALE` diffèrent, le reste du diff est en commentaires. |
| Portée dans les sept `.rds` contre HEAD | Seules les lignes de lecture conjointe diffèrent (`tests[[50..54]]` en lognormale, `tests[[22..25]]` pour `reserve2` et le trapèze). L'ancien `detail` remis, l'objet entier est `identical()` au bit : aucun nombre changé. |
| `.rds` = moteur courant | `tests/test_reproductibilite.R` : 7 cas CONFORME, 0 feuille non strictement identique, écart maximal 0, code 0. |
| Longueurs, sept cas | p de famille : 397 au plus (M1 de `reserve2` et du trapèze), 396 pour F. de `premium_interieur`. p globale : 398. Ces valeurs sont celles d'`actuary`. |
| Longueurs hors références (B = 99) | Lognormale à T = 5, 6, 12, 20, 30, puis à volumes dispersés à T = 8, 10, 15 ; triangles 5 × 5, 12 × 12 et 15 × 15. Au plus 397 pour les familles et 398 pour la globale. |
| Deux phrases, plafond de 400 | `test_detail_deux_phrases.R` : 69 sur 69. |
| `test_p_famille.R` | 28 sur 28. |
| Mineur sur T-1 | T-1 est maintenant comparé à la lettre. « le plus souvent faible » changé en « toujours elevee » dans T-1 seul fait échouer l'assertion « textes a la lettre », ainsi que celle des références. |
| Commentaire ajouté | Exact : il reprend la formule dictée par `actuary` (faible sous la plupart des plans mesurés, non mesurée pour D. et M2 contre les écarts qu'elles visent) et la date du 25/12/2026. |

**Pour information** : la marge sous le plafond n'est plus que de 2 à 3 caractères. Un membre de plus dans M1 ou dans F., ou une clé `mc_nom` plus longue, le dépasserait. `test_detail_deux_phrases.R` contrôle ce plafond et le signalerait.

**Non exécuté** : `tests/concordance_doc_moteur.R`, à lancer avec le passage sur le `.tex`, et le reste de la batterie unitaire.

