Les deux passages sont corrigés, en deux commits dans `/tmp/claude-0/s/250433500012/scratchpad/clone-doc4`. Rien n'est poussé, rien n'est écrit dans `/home/user/outil_usp`, et tous les contrôles sont verts.

| Issue | SHA | Fichiers |
|---|---|---|
| #677 | `ef8b5ac97db2fbe7f475f1425c0532ba961a28c3` | `.tex`, `IV.md`, `III-H.md`, `III-M.md` |
| #773 | `e88ec74776d72ee96f8bcb6d3a9bd27617d596fc` | `.tex`, `I.md` |

Lignes ci-dessous : à la tête `e88ec747`.

## 1. #677, textes dictés par `actuary`
**Posés mot pour mot dans le `.tex`, sans adaptation** (extraits du rapport par script) :
- **A, `sec:calibration-mc`, l. 21394-21404** : « Une troisième exécution, de même protocole, au moteur courant […] Ces deux dernières exécutions ajoutent la statistique de Bartels, dont la p-value est restituée sans être retenue. »
  - Retiré, périmé : « Cette preuve ne porte ni sur le moteur courant, postérieur, ni sur les méthodes de réserve. L'exécution ajoute la statistique de Bartels, dont la p-value est restituée sans être retenue. »
- **B, `sec:lecture-conjointe`, l. 20865-20867** : « En méthode lognormale, une nouvelle exécution, aux mêmes graines et au moteur courant, donne les mêmes taux […] Cette vérification n'est pas faite pour la méthode Merz--Wüthrich. »
  - Retiré, périmé : « En méthode lognormale, une seconde exécution, aux mêmes graines et à un état ultérieur du moteur, a rendu les mêmes p-values au bit près sur les 4\,000 jeux (section~\ref{sec:calibration-mc})~; l'égalité n'est établie ni pour la méthode Merz--Wüthrich, ni avec le moteur courant. »

**D, suivi** :
- `IV.md` l. 121 et `III-M.md` l. 482 : mot pour mot.
- `III-H.md` l. 526, **seule adaptation** : « **Contrôle fait (#677, 01/01/2027).** Taux de faux… » devient « **Historique (#677, 01/01/2027).** Contrôle fait. Taux de faux… ». Le README du suivi impose des titres de rubrique fixes.

**A, B et D restent à relire en place par une autre consultation que leur auteur** (règle 9).

**Chiffres vérifiés** :

| Affirmation | Contrôle |
|---|---|
| 3 999 jeux sur 4 000 identiques ; seul le jeu de rang 96 de J1 change | Comparaison par mon script des deux fichiers bruts (26/12 et 01/01) : 4 000 lignes, 196 colonnes, 22 cellules différentes |
| Sept p de Monte-Carlo et la p de famille E. augmentent de 0,001 ou 0,002 | Même script : +0,002 pour DW et GQ ; +0,001 pour Grubbs, BP, BP79, White, LB2 et E. |
| Aucun franchissement de 0,10 ni de 0,05 | Même script : aucun |
| Taux de lecture conjointe inchangés | Tableaux T-F du 26/10 et du 01/01, hors lignes de Bartels : mêmes valeurs, seule une phrase d'introduction est reformulée |
| Contrôles de la famille H `OK` partout | Fichier du 01/01 : 2 000 `OK` et 0 `ECHEC` par jeu, pour les deux contrôles |
| « Moteur courant » | md5 de `R/engine.R` à la tête : `3a07c6041b1b2d42bb4a5df9c7d5c098`, celui du T0 |
| Graine, résidus reproduits, tolérance | Lus dans `mesures/actuary-14/mecanisme_677.txt`, non rejoués |

Les md5 des fichiers `20270101-issue297-calibration-famille-ln.md`, de son brut et du journal de mesure sont ceux du visa.

## 2. #773, interface
**`.tex`, l. 5480-5482**, demi-phrase de ma main, après « les données courantes n'étant pas modifiées » :

> et, pour les séries comme pour le triangle, les avertissements de lecture de leur dernier import abouti, s'il y en a, restant affichés sous le motif («~\code{Avertissements sur les donnees conservees :}~»)

J'ai écrit « dernier import abouti » et non « données conservées ». Les avertissements d'un fichier lu au démarrage restent au statut de démarrage et ne sont pas repris sous le refus (`app.R` ; test du bloc #773, lu).

**Vérification** : `refuser_import()` et `statut_ui()` lus dans `app.R`. L'application, exécutée sous `testServer()`, affiche le titre et l'avertissement sous le motif, pour les séries et pour le triangle. Une réinitialisation les efface.

**Suivi** : `I.md` l. 232, une ligne « Historique (#773, 01/01/2027, rappel borné…) ».

## 3. Contrôles

| Contrôle | Avant | Après #677 | Après #773 |
|---|---|---|---|
| Passes (code de sortie) | 3 (0, 0, 0) | 1 (0) | 1 (0) |
| Lignes `!` / `undefined` / `Rerun to get` | 0 / 0 / 0 | 0 / 0 / 0 | 0 / 0 / 0 |
| `Overfull` | 1 (`\vbox`, 1,28 pt) | 1, le même | 1, le même |
| `Underfull` | 1 633 | 1 633 | 1 633 |
| Pages | 513 | 513 | 513 |

- **Table des matières** : identique, pagination neutralisée.
- **Chaîne de composition** : TeX Live 2023/Debian, pdfTeX-1.40.25.
- **PDF** : restauré après chaque compilation, non indexé.
- **`controle_doc_nd.R --bloquant`** : code 0 ; liste A à 0, aucune violation de plafond ni de débordement.
- **`concordance_doc_moteur.R --strict`** sous `LC_ALL=C.UTF-8` : code 0, « BILAN : 0 ecart(s) (mode strict) ».
- **Inchangés** : `\versiondoc`, `\datedoc` et `\dateconsultation`. Aucun mot-clé de fermeture dans les messages.

## 4. Surface d'impact
- **Fiches** : aucune modifiée. `fiche:foc` et `fiche:bartels` restent exactes, leurs taux étant ceux du fichier du 01/01.
- **Tableaux 1 et 2, index, traçabilité, annexe, décomptes, synthèse, encadrés** : non concernés, car aucun taux ni aucun nom ne change.
- **`sec:calibration-mc`** : le titre « Seconde exécution… » et le renvoi « seconde exécution ci-dessus » restent justes.
- **`sec:controles`** : aucun autre passage ne décrit un refus d'import. « Sous le statut du fichier, au démarrage et à l'import » (l. 5910) reste exact.

## 5. Écarts non corrigés
- **Aide sur la virgule décimale** sous le champ σ standard (même commit `eed775d0`) : le guide ne décrit cette aide sous aucun champ. Rien n'y est donc faux, et l'ajouter sortait du brief. Critère ADR 0018 : aucun.
- Rien à renvoyer à `actuary` sur le fond, aucune issue proposée, aucune référence bibliographique ajoutée ou retirée.
- **Le PDF versionné ne suit plus le `.tex`** : il reste à recompiler et à commiter en mode « fin de branche ».
