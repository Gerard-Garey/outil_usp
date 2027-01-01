Les deux gestes sont posés en deux commits dans `/tmp/claude-0/s/250433500012/scratchpad/clone-doc3`, branche `claude/revue-version-4.0.0-3`. Tous les contrôles passent. Rien n'est poussé, et rien n'est écrit dans `/home/user/outil_usp`. Arbre propre, PDF restauré ; `\versiondoc` (5.11) et `\datedoc` sont inchangés.

## Commits

| SHA | Objet | Fichiers |
|---|---|---|
| `a72e9737e469a1de89649cd42c344869e472d55f` | docs: classeurs LibreOffice lus avec un résultat faux, troisième cas ajouté (Refs #764, #772) | `docs/latex/doc_tests_usp.tex`, `docs/suivi-documentation/I.md` |
| `4ef459c7fde96a3f1e6a815d066b8b7c548d01fe` | docs: date de consultation des sources au 1er janvier 2027, règlements 2015/35 et 2015/2013 ancrés (Refs #757, #678) | `docs/latex/doc_tests_usp.tex`, `docs/latex/CONVENTIONS.md`, `docs/suivi-documentation/IV.md` |

## Geste 1 : seconde reprise, R6 (`.tex`, l. 6462-6466)

**Texte retiré** : « deux autres classeurs enregistrés par LibreOffice, l'un à ligne recouverte par une fusion, l'autre à montant recalculé sur un 0, ont au contraire été lus sans message avec un résultat faux (paragraphes « Valeurs invisibles » et « Formule sans résultat enregistré »). Aucun classeur écrit par Excel n'a été essayé. Hors de ces deux cas, l'absence de valeur lue ».

**Texte posé** : « trois autres classeurs enregistrés par LibreOffice ont au contraire été lus avec un résultat faux : deux sans message, l'un à ligne recouverte par une fusion, l'autre à montant recalculé sur un 0 ; le troisième, dont la dernière année était restée à 0, pour une série tronquée et avec la seule information de rangement (paragraphes « Valeurs invisibles » et « Formule sans résultat enregistré »). Aucun classeur écrit par Excel n'a été essayé. Hors de ces trois cas, l'absence de valeur lue ».

- **Adaptation** : aucune, le texte d'`actuary-13` est posé mot pour mot.
- **Remesure** :
  - moteur `3a07c6041b1b2d42bb4a5df9c7d5c098`, partie lecture et calcul de `mesures/actuary-13/m2.R`, classeur `lo/an.xlsx` de cette relecture (LibreOffice 24.2.7.2) ;
  - t lu 1 à 7 puis 0, avec l'information de rangement ;
  - σ_USP = 0,1060316 à T = 6 et 0,1114524 à T = 8 ;
  - la valeur juste à T = 6 (0,1178) n'a pas été refaite ; elle vient du passage de fin de branche.
- **Suivi** : une ligne ajoutée dans `I.md` (`sec:controles`), sous celle de la première reprise.
- **Autres passages** : recherche de « ces deux cas » et « deux (autres) classeurs » dans le `.tex`. Les deux occurrences restantes (l. 5446 et 6457) portent sur un autre sujet.

## Geste 2 : `\dateconsultation`

| Ligne | Texte posé | Adaptation |
|---|---|---|
| 53 | `\newcommand{\dateconsultation}{1~janvier 2027}` (avant : `25~novembre 2026`) | aucune |
| 23138-23142, règlement 2015/35 | « ; section 1.4 ; selon l'Office des publications, le `\dateconsultation{}`, ni acte modificatif postérieur au règlement délégué (UE) 2026/269, ni version consolidée postérieure à celle du 30.1.2027, ni rectificatif en français **du règlement délégué (UE) 2015/35** postérieur à celui du 28.4.2022, intégré aux deux versions consolidées). » | **une**, ci-dessous |
| 23209-23210, règlement 2015/2013 | « p. 9 (ni version consolidée ni acte modificatif selon l'Office des publications, le `\dateconsultation{}`). » | aucune |
| 23287-23288, code des assurances | « Versions en vigueur selon la base LEGI de la Direction de l'information légale et administrative, consultée le `\dateconsultation{}`. » (remplace « Versions en vigueur au `\dateconsultation{}` (Légifrance). ») | aucune |

**Adaptation unique, mot à mot** : « ni rectificatif en français **de ce règlement** » devient « ni rectificatif en français **du règlement délégué (UE) 2015/35** ». Le dernier règlement nommé étant le 2026/269, « ce règlement » pouvait le désigner.

**`docs/latex/CONVENTIONS.md`, E11**
- Retiré : « Les entrées du règlement 2015/2013 et du règlement délégué s'ancrent au premier déplacement de la date, pas avant (actes hors de la consultation du 25/11/2026). »
- Remplacé par : « Toutes ont au moins une mention ancrée, règlement délégué et règlement d'exécution (UE) 2015/2013 compris depuis la consultation du 01/01/2027 (#757). »
- **Cette phrase est de ma rédaction, non dictée** : à relire avec le reste.

**`docs/suivi-documentation/IV.md` (`sec:biblio`)** : le relevé du § 2.3 est posé mot pour mot. J'ai ajouté une ligne de passage : textes retirés, adaptation, forme de la date, phrase d'E11.

**Mentions ancrées : neuf**, lues dans la source et dans le PDF compilé (l. 11662, 23139, 23193, 23210, 23245, 23251, 23265, 23276, 23288). Confrontées une à une au relevé, toutes restent vraies.

**Vérifié par moi**
- « C5 Rectificatif, JO L 125 du 28.4.2022, p. 5 (2015/35) » figure en tête des deux consolidations du dépôt.
- Le SHA-256 de la consolidation du 30.1.2027 est bien `09ed8907…`.
- Requête SPARQL (HTTP 200) sur les langues des derniers rectificatifs : R(12) en français, R(13) en maltais, R(14) en roumain et slovène. « Ni rectificatif en français postérieur » est donc juste.
- 13 actes modificatifs, 14 rectificatifs, 12 consolidations et 57 incréments LEGI, d'après les fichiers de la veille.

Le reste du relevé (pages de l'AEAPP et de l'ACPR, stock LEGI) est repris de `regulatory-7`, sans nouvelle consultation.

## Contrôles

Un processus à la fois. Chaîne : pdfTeX-1.40.25 (TeX Live).

| | Avant | Commit 1 | Commit 2 |
|---|---|---|---|
| Passes, codes de sortie | 3 (0, 0, 0) | 1 (0) | 1 (0) |
| Lignes `!` / `undefined` / `Rerun to get` | 0 / 0 / 0 | 0 / 0 / 0 | 0 / 0 / 0 |
| `Overfull` | 1 (`\vbox`, 1,28 pt, toléré) | 1, le même (l. 17433) | 1, le même |
| `Underfull` | 1634 | 1634 | 1633 (un paragraphe recomposé) |
| Pages | 513 | 513 | 513 |

- **Table des matières** : identique octet pour octet, pagination comprise, aux deux étapes.
- **`tests/controle_doc_nd.R --bloquant`** : sortie 0. BILAN : 0 occurrence de la liste A, 0 fiche en violation du plafond, 0 débordement en violation, 0 avertissement de remplissage. La forme `1~janvier 2027` est admise par l'exception E11.
- **`LC_ALL=C.UTF-8 Rscript tests/concordance_doc_moteur.R --strict`** : sortie 0. BILAN : 0 écart (mode strict) ; formulations de décompte : 34 vérifiées, 16 exemptées, 0 non classée.
- **`tests/unitaires/test_controle_doc_nd.R`** (en plus) : 355 assertions, 355 ok.
- Ces trois contrôles ont été passés sur l'état final, qui contient les deux gestes. Le commit 1 seul n'a été contrôlé que par compilation.
- Aucun mot-clé de fermeture dans les messages.

## Surface d'impact

- **Parcourue et non concernée** : fiches, tableaux 1 et 2, index, table de traçabilité, synthèse. Aucune p-value, aucun nom de fonction et aucun décompte du moteur ne bouge.
- **Décomptes déplacés** : « deux » devient « trois » classeurs (`.tex`) ; les mentions ancrées passent de sept à neuf (suivi).
- **Deux phrases non datées** sur l'état des textes (`sec:segments`), « aucun acte postérieur au règlement délégué (UE) 2026/269 » et « ni acte qui modifie le règlement d'exécution (UE) 2015/2013 », sont laissées telles quelles. Elles trouvent leur date dans les deux entrées ancrées.

## À faire relire, et un point non corrigé

- **Textes dictés à relire par une autre consultation que leur auteur** : R6 (auteur : `actuary-13`) ; (b), (c) et (d) du geste 2 (auteur : `regulatory-7`), avec l'adaptation et la phrase d'E11.
- **Typographie** : le document imprime « 1 janvier 2027 » et non « 1er janvier 2027 », à la page de garde et aux neuf mentions. Les motifs E10 et E11 du contrôle n'admettent pas `\textsuperscript`. C'est conforme à la consigne ; le corriger relèverait de `tests/controle_doc_nd.R`, donc de `coder`. Critère de l'ADR 0018 : aucun.
- **Issue proposée** : aucune.
