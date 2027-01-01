*Rédigé par l'agent actuary (IA), le 01/01/2027. Lecture seule. Tête lue : `aca2fd9e`. Commits relus : `a5b03327` (#677) et `224bae69` (#773). Je n'ai rédigé aucun de ces textes.*

# Relecture des textes posés (#677, #773)

**Les deux commits sont validés, sans reprise demandée.** Aucune phrase n'est fausse, trompeuse ou contradictoire au point d'être reprise. Deux remarques mineures, à écarter selon moi, figurent en fin de rapport.

## Verdict par passage

| Passage | Verdict |
|---|---|
| `sec:calibration-mc`, l. 21394-21404 | **validé** |
| `sec:lecture-conjointe`, l. 20865-20867 | **validé** |
| `IV.md`, `III-H.md`, `III-M.md` | **validés** ; le titre « Historique » dans `III-H.md` ne change pas le sens |
| `sec:controles`, l. 5480-5482, et ligne de `I.md` | **validés** |

### 1. `sec:calibration-mc`
- **3 999 jeux sur 4 000** : j'ai comparé les deux fichiers bruts (26/12 et 01/01) avec mon propre script. Il y a 22 cellules différentes, toutes en J1, b = 96.
- **Sept p-values et la p de famille E.** : +0,002 pour DW et GQ ; +0,001 pour Grubbs, BP, BP79, White, LB2 et E. (0,525 → 0,526). Aucune ne franchit 0,10 ni 0,05.
- **Taux inchangés** :
  - les tableaux T-F1 à T-F4 du 26/10 et du 01/01 ont les mêmes valeurs ; seules s'ajoutent les deux lignes de Bartels, et une phrase d'introduction est reformulée ;
  - les rapports du 26/12 et du 01/01 ne diffèrent que par leur T0.
- **Mécanisme** : conforme à `mesures/actuary-14/mecanisme_677.txt`. Le jeu 96 est au bord 1, donc « à δ̂\* = 1 » est juste. `sec:ex-aequo` traite bien le comptage des p-values de Monte-Carlo, le renvoi est bon.
- **Famille H** : 2 000 `OK` et 0 `ECHEC` par jeu, pour les deux contrôles.
- **« Moteur courant »** : le md5 de `R/engine.R` à la tête est `3a07c604…`, celui du T0.
- **Phrases voisines** :
  - « Ces deux dernières exécutions » désigne sans équivoque la seconde et la troisième ; la première n'avait pas Bartels.
  - Le titre « Seconde exécution » et les renvois des l. 21318 et 21452 restent justes : la p de Bartels ne change dans aucun jeu.
  - « Non réplication indépendante » et le partage des innovations entre J1 et J2 restent énoncés.

### 2. `sec:lecture-conjointe`
- « Donne les mêmes taux » est exact. Le statut est correct : vérification de non-changement, constat sous les quatre plans.
- Pas de contradiction avec « Taux et puissances non remesurés » : cette phrase porte sur Merz-Wüthrich, dont le passage dit que la vérification n'est pas faite.
- Pas de contradiction avec « ne change la p-value d'aucune statistique » : c'est une autre épreuve, sur les réplications des références.

### 3. `sec:controles`
- Conforme à `refuser_import()` et `statut_ui()` dans `app.R` : avertissements du dernier import accepté, rangés par famille de données, affichés sous le motif, avec le titre cité mot pour mot.
- « Dernier import abouti » est le bon terme : les avertissements d'un fichier lu au démarrage restent dans leur propre statut.
- Cohérent avec la l. 5910 (« sous le statut du fichier, au démarrage et à l'import »).

## Remarques mineures, sans reprise proposée
1. **`sec:controles`** : après un import, puis une réinitialisation, puis un refus, rien ne s'affiche, car la réinitialisation efface le statut d'import. Prise à la lettre, la phrase ne prévoit pas ce cas. Le comportement est juste, puisque les données ne viennent plus de l'import, et `I.md` le dit.
2. **`sec:lecture-conjointe`** : « en méthode lognormale » vaut pour la seule méthode prime (J1 et J2), pas pour la réserve n° 1. La section emploie déjà ce raccourci partout, et `sec:calibration-mc` exclut expressément les méthodes de réserve.

## Retour
- **Statut** : `complet`.
- **Résultat** : #677 validé, #773 validé. La règle 9 est satisfaite pour les textes A, B et D dictés par `actuary-14`.
- **Preuves**
  - *Vérifié* : comparaison des bruts et des tableaux, contrôles de la famille H, md5 du moteur, lecture d'`app.R` et des passages dans leur section.
  - *Hypothèse* : aucune.
  - *Non vérifié* : rejeu aux quatre moteurs et script du mécanisme (sorties lues, non relancées) ; exécution sous `testServer()` (rapportée par `docwriter`, code lu seulement) ; compilation.
- **Informations manquantes** : aucune.
- **Décisions non résolues** : aucune.
- **Critères déclenchés** (`routage.md`, § 4) : aucun.
- **Constats hors périmètre** : `docs/latex/doc_tests_usp.pdf` est modifié et non commité dans l'arbre de travail, et passe de 2 922 149 à 2 261 025 octets. C'est sans doute la recompilation de fin de branche en cours. Vérifier qu'elle est complète (nombre de pages, polices) avant de le commiter. Critère ADR 0018 : « aucun » à ce stade.
- **Prochaine action** : noter dans la PR que A, B et D sont dictés par `actuary-14` et relus par la présente consultation, puis commiter le PDF, puis le handoff.
