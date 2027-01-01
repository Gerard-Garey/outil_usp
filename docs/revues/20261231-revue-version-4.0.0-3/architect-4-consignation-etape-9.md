# Consignation de l'étape 9, point 3 : faite

Sept commits dans `/tmp/claude-0/s/692004940939/scratchpad/clone-arch`, de `49598091` à `8d7de055`. Rien n'est poussé, l'arbre est propre et `R/engine.R` est inchangé (md5 `3a07c604…`).

## À porter au mainteneur

**Numéro 4.1.0 et #771.** `run_engine()` refuse maintenant `T`, `delta_equiv` et `theta_equiv` en `integer64`. Sous `v4.0.0`, ces appels étaient calculés.
- **Mesure** : sur `v4.0.0`, avec une classe simulée et `donnees_ln.csv`, une marge dans ce format rend un σ_USP juste (0,1114524114). `T` = 6, avec les méthodes de `bit64` simulées, est ignoré.
- **Règle** : l'ADR 0023 laisse ce cas (b) ouvert, et la question de CV-4 (31/12) lui est antérieure.
- **Lacune** : je n'ai trouvé dans les sources lues aucune question sur le numéro pour ce refus. Je l'ai écrit « non tranché, à poser au plus tard au gel » dans l'ADR 0023 et au § 8 de la feuille de route.

## Commits

| SHA | Objet |
|---|---|
| `ff10a488` | `CONTEXT.md` : #749, #764, #770, #771 |
| `1c4da715` | ADR 0020 : #749, #764 |
| `6776fd05` | ADR 0024 : #752, CV-4 |
| `dbdb4673` | ADR 0023 : CV-4, ordre des étapes 4 et 7 |
| `3bcb5456` | ADR 0018 : #758, #765 |
| `7d2cdd98` | ADR 0010 : #760, #766 |
| `8d7de055` | Feuille de route : § 4 (38 lignes), § 6 (une incise), § 8 |

## `CONTEXT.md`
- **« Refus motivé de lecture »** : lignes masquées, masquage de forme non lue, formules sans résultat. Le refus d'une colonne lue mais masquée y est dit motif « erreurs », et la phrase précède « Liste à jour », selon R2.
- **« Lecteur interne de classeur »** : règles R0 à R13. Seules les colonnes masquées **qui portent une valeur** sont transmises (R2). La règle des formules et la limite des formules matricielles y sont aussi.
- **« Contrôle de validité »** : les trois paramètres en `integer64`, et l'information « Aucune colonne t ».

J'ai vérifié ces phrases par lecture de `R/engine.R`. J'ai aussi exécuté les refus `integer64` (sans `bit64`) et l'information d'import.

## Annotations d'ADR, datées du 01/01/2027
- **0020** : R13 et le partage entre lecteur et interprétation. La règle de #764 revient, pour les seules formules, sur l'amendement Q5 du 15/11/2026 ; le motif, le coût et les limites sont écrits, formules matricielles comprises.
- **0024** : la preuve de compatibilité cesse à l'étiquette 4.1.0. Hors des 136 cas, il y a **deux** σ_USP corrigés, et non un seul.
- **0023** : 4.1.0 gardé, liste montrée, et deux précédents de rang. Le point 7 « Non tranché » du 31/12 est réglé par la réponse « Confirmer », avec un renvoi daté inséré à cet endroit.
- **0018** : consigne de sélectivité, plancher et fin. L'annotation dit que la consigne contredit pour un temps le § 2 et une option écartée.
- **0010** : seconde reprise de droit, et compte du rappel d'après la revue finale selon sa cause.

**Décisions consignées « nulle part »** : aucune sur les 203 de l'inventaire. Trois n'avaient pas de règle écrite (D-24, D-180, D-202) ; CV-15, CV-13 et CV-8 les couvrent.

## Constats et lignes du § 4

| CV-n | Ligne | Décision portée |
|---|---|---|
| 1 | E-31/12 (CV-1) | refuser le classeur, #749 |
| 2 | E-31/12 (CV-2) | compléter #678 et règle, #750 |
| 3 | E-31/12 (CV-3) | sortir les deux chiffres, #751 |
| 4 | E-31/12 (CV-4) | garder 4.1.0 |
| 5 | E-31/12 (CV-5) | fin à l'étiquette, #752 |
| 6 | E-31/12 (CV-6) | maintenir, contre la recommandation d'`architect` |
| 7 | E-31/12 (CV-7) | garder la règle, écrire l'indication, #753 |
| 8 | E-31/12 (CV-8) | écrire la règle, #754 |
| 9 | E-31/12 (CV-9) | compléter l'aide, #755 |
| 10 | E-31/12 (CV-10) | l'écrire au document, #756 |
| 11 | E-31/12 (CV-11) | ajouter le règlement à E11, #757 |
| 12 | E-31/12 (CV-12) | l'écrire avec un plancher, #758 |
| 13 | E-31/12 (CV-13) | écrire les quatre pratiques, #759 |
| 14 | E-31/12 (CV-14) | seconde reprise bornée, #760 |
| 15 | E-31/12 (CV-15) | commit d'entrée et md5 entiers, #761 |
| 16 | E-31/12 (CV-16) | réparer, second script laissé, #762 |
| 17 | E-01/01 (CV-17) | refuser le classeur, #764 |
| 18 | E-01/01 (CV-18) | écrire la condition de levée, #765 |
| 19 | E-01/01 (CV-19) | renvoi à la règle 9, #766 |
| 20 | E-01/01 (CV-20) | patch et md5 contrôlés, #767 |
| 21 | E-01/01 (CV-21) | README au filtre, #768 |
| 22 | E-01/01 (CV-22) | imprimer les couleurs, #769 |
| 23 | E-01/01 (CV-23) | informer à l'import, #770 |
| 24 | E-01/01 (CV-24) | un essai avant le gel, #678 |

**Quatorze autres lignes** :
- étape 3, dont Fable ; conséquences d'« un seul report » ;
- les deux séances ; les deux refus du plan ; les deux lots de mineurs ;
- les trois visas (#749, #764, #771), avec date, tableau et md5, md5 du moteur, commit d'entrée ;
- l'aide des primes, l'extension à `theta_equiv`, la limite des formules matricielles.

**§ 8, « Versions »** : « revue faite (PR #748), close à la fusion ; gel et étiquette à faire ». Une note liste ce qui reste : document, revue finale, essai et batterie Windows, #677, #678, versement du fichier, PDF, handoff, étiquette. Rien de cela n'y est dit fait.

**§ 6** : la CI de `main` à `f6c08ce5` y est notée `success` (vérifié par `gh api`).

## Autres écarts trouvés dans les sources, non tranchés
1. **#678 incomplète** : son critère du 01/01/2027 cite « `T` ou `delta_equiv` » et omet `theta_equiv`. La règle de CV-2 demande un report le jour même.
2. **Titre et critères de #771** : même omission de `theta_equiv`.
3. **Qualificatifs de ma main** : le fichier de revue ne classe pas les « décisions à reconfirmer » en « renversée » ou « maintenue, avec complément ». J'ai suivi l'usage du § 4 ; à relire par la session.

## Vérifications exécutées
- Concordance stricte : 0 écart. Fiches jumelles conformes.
- Contrôle des mots-clés de fermeture, avec le corps actuel de la PR : 73 commits examinés, aucun hors des lignes prévues.
- 20 fichiers de tests unitaires qui citent ces documents : 2 287 assertions, 0 échec, 1 échec attendu.
- `git diff --check` propre ; fichiers `docs/…md` et SHA cités tous présents.
- **Non fait** : la batterie complète, aucun code n'ayant changé.

---

**Retour**
- **Statut** : `complet` pour la consignation.
- **Décision non résolue** (mainteneur) : rang du numéro pour #771.
- **Critères déclenchés** : ADR 0010, 0018, 0020, 0023 et 0024 touchés, sur décisions déjà prises. Aucun résultat changé.
- **Prochaine action** : reprendre les sept commits, compléter #678 de `theta_equiv`, puis poser la question du numéro pour #771 avant le gel.
