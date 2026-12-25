*Rédigé par l'agent `audit` (IA), le 25/12/2026. Diff `ac924cd..87610ed` (`7a88b8c` #664, `9e9f526` #665, `87610ed` #668). Lecture seule.*

# Relecture des corrections postérieures à la revue finale de B5

**Conforme avec réserves** : m1 et m2 résolus ; un mineur nouveau (n1), dans le texte qui corrige m2. **Prête pour le PDF dès que n1 est corrigé ou écarté** ; comme il touche le `.tex`, le décider avant la compilation.

## n1, mineur (#665) : la condition ne suffit pas pour la p de famille de M1 ni pour la p globale
- **Lieu** : `docs/latex/doc_tests_usp.tex`, `sec:boot-mw` (« Il ne change aucun rang tant qu'aucune réplication n'a une statistique aussi proche de l'observée. Sous cette condition, […] les p de famille, la p globale […] ») ; `mw:m1d`, rubrique 6 ; ADR 0005, l. 405. `CONTEXT.md` ne borne la condition qu'à la famille α : rien de faux, à accorder si l'on veut.
- **Défaut** : `.engine_minp_rangs()` classe aussi les réplications **entre elles**. Deux réplications voisines l'une de l'autre, loin de l'observée, peuvent échanger leurs rangs : « aucun rang » est faux, et le compte minP peut changer d'une unité. La condition suffit pour la p de la ligne d'Alpha seule.
- **Mesure** (`audit-final/minp.R`, fonction du moteur, deux colonnes, 99 réplications, échange de deux rangs voisins hors de l'observée) : p de famille différente dans 11 essais sur 2 000, par exemple 0,93 contre 0,92.
- **Sur de vrais trapèzes** (`audit-final/relec.R`, s de 1e-8 à 1e-9, graines 1 à 8) : non observé en 24 cas (à s = 5e-10, la p d'Alpha n'est pas définie). Un essai plus long a dépassé le temps imparti, sans résultat.
- **Portée** : nulle en pratique, comme m2. ADR 0018 : aucun critère.
- **Correction** : « tant qu'aucune réplication n'a une statistique aussi proche de l'observée, **ni, pour les p de famille et la p globale, d'une autre réplication** » ; ôter « aucun rang » au profit de « aucune de ces p-values ». Dans `mw:m1d`, « à cet ordre de l'observée ni d'une autre » (12 714 caractères sur 12 800).
- **Qui** : `docwriter`, forme à confirmer par `actuary`.

## Vérifié
| Point | Résultat |
|---|---|
| m1 | résolu : l'encadré concorde avec la tête de `sec:biblio` |
| m2 | résolu : plus aucune borne relative de 1e-9 ; terme absolu et condition dans le `.tex`, l'ADR 0005, `CONTEXT.md`, le suivi et le commentaire du test |
| Terme additif | conforme à `mw_famille_alpha()` (moyenne pondérée d'amplitudes relatives, positives) ; ordre de 1e-12 cohérent avec les mesures d'`actuary` (3,5e-13 au plus) et les miennes |
| Contre-exemple | refait : s = 1e-9, graine 2, 0,012 contre 0,013 ; douze autres statistiques identiques. Un second à s = 1e-8, graine 7 : 0,019 contre 0,021 |
| F1 à F5 | appliquées dans la forme amendée ; F2 et F4 concordent avec `sec:t8` (b) et (c) |
| 14 retouches d'`actuary` | toutes présentes mot pour mot |
| Test | code R identique avant et après (comparaison des expressions) ; 166 sur 166 |
| `controle_doc_nd.R --bloquant`, après compilation en copie | code 0 ; 495 pages, 0 erreur, 0 renvoi indéfini |
| `concordance_doc_moteur.R --strict` | code 0, 0 écart |
| `R/`, `app.R`, `tests/reference/` | identiques à `main` |
| Messages de commit | aucun mot-clé de fermeture suivi d'un numéro ; auteur Claude |

Marges : `fiche:durbin-watson` 10 486 sur 10 500, `mw:m1d` 12 714 sur 12 800.

## À ne pas oublier (non commité)
- Quatre pièces non suivies dans `docs/revues/20261225-b5-document-et-mesures/` ; l'index `README.md` ne les cite pas.
- Feuille de route : le tableau « B5 au 25/12/2026 » ne porte pas `7a88b8c`, `9e9f526` et `87610ed`.
