# Audit léger, issue #721 (C2-3, PR #743)

**Objet** : `git diff 5efafe67 HEAD`, tête `a9a5e74c`, `R/engine.R` md5 `9856af1a5ff78912da4859c8cf736a16`. Relecture du 29/12/2026, R 4.3.3, LibreOffice 24.2.7.2.

**Verdict : conforme.** Aucun constat bloquant ni majeur, aucune correction demandée. Trois mineurs en une ligne.

## 1. Ce qui a été lu

- Diff du moteur, des tests et du script de tableau, en entier. `tableau-721.md` lu, puis rejoué.
- `.xlsx_controler_references()` avec ses trois appels : table des chaînes partagées, chaînes en ligne et `<v>` de `t="str"`.
- `.xml_decoder()`, `.xml_textes()`, `.xml_fins_de_ligne()`, `.xlsx_controler_ligne_entete()` et l'assemblage d'`engine_lire_xlsx()`.
- **Portée de la ligne changée** : `code %in% c(9, 10) & !startsWith(corps, "X")` ne touche que la règle des références. Le décodeur est inchangé.

## 2. Vérifications exécutées

Scripts dans `/tmp/claude-0/s/384839443229/scratchpad/audit721-essais/` (`e1.R`, `e2.R`, `g.py`, `lo.R`, `lo0.R`).

| Vérification | Résultat |
|---|---|
| Équivalence référence / caractère en clair : 5 contextes (partagée, `preserve`, enrichie, en ligne, `t="str"`), 3 cibles (note, titre `xt`, valeur), 23 textes, 8 formes (`&#10;`, `&#0010;`, `&#xA;`, `&#xa;`, `&#x000A;`, `&#9;`, `&#0009;`, `&#x9;`), sous `C.UTF-8` | 920 comparaisons `identical()` (tableau et interprétation, ou refus), **0 écart** (note 1) |
| Même essai sous `LC_ALL=C` | 808 comparaisons valides, 0 écart |
| Rognage des blancs et texte coupé (`xt@`, `@@xt`, `x@t`, `10@4.2`) | même lecture ou même refus qu'en clair |
| Refus maintenus : 18 formes, chacune placée à côté d'un `&#10;` admis, dans les 5 contextes : `&#13;`, `&#xD;`, `&#x0d;`, U+FEFF, blancs Unicode, `&#11;`, `&#12;`, `&#32;`, `&#48;`, `&#116;`, `&#X0A;`, `&#XA;`, `&#X9;`… | 90 sur 90 refusées, seule la référence fautive est citée |
| Valeurs énormes : `&#4294967306;` (2^32 + 10), `&#18446744073709551626;` (2^64 + 10), `&#x10000000A;`, `&#x7FFFFFFFFFFFFFFA;` | laissées telles quelles, jamais lues comme un saut de ligne |
| Double décodage : `&amp;#10;`, `&#38;#10;`, `&amp;amp;#10;` | une seule passe : `&#10;`, `&#10;`, `&amp;#10;` en texte |
| Cellule numérique `<v>104.2&#10;</v>`, `&#10;104.2`, `104.2&#9;` | refus de R8 inchangé |
| Attributs : `r="B2&#10;"`, `r="B&#9;2"`, `t="n&#10;"` | refusés |
| Classeurs écrits par `soffice` : note de deux lignes, tabulation, note dans une autre feuille, titre sur deux lignes, `xt` suivi d'un saut de ligne, `xt` coupé, témoin, deux classeurs réenregistrés | avant (`5efafe67`) : tous refusés, sauf le témoin ; après : lus, `xt` = 104,2 ; 118,41…, sauf `xt` coupé, refusé (« Colonne(s) manquante(s) : xt ») |
| `&#13;` relu et réécrit deux fois par LibreOffice | toujours `&#13;` : la fin nouvelle du motif dit vrai |
| Commentaire du moteur : LibreOffice écrit en clair U+00A0, U+2003, U+2028, U+3000, U+FEFF | confirmé |
| `test_controles_entree.R` | 553 assertions, 0 échec |
| Tableau rejoué (`--issue 721`) | contenu identique ; seules diffèrent les lignes de provenance « Commande », « HEAD » et « Processus, durée » |

Note 1 : au premier passage, 112 des 920 comparaisons étaient sans valeur (la cellule B2 n'était pas trouvée par mon script, pour la valeur en ligne et `t="str"`). Elles ont été refaites correctement par `e2.R`, avec 0 écart. Le passage sous `LC_ALL=C` n'a pas été refait pour ces 112 cas.

Non relancés, repris du codeur au même md5 : batterie unitaire complète, reproductibilité, concordance stricte, tableaux 717 à 720.

### Les contrôles peuvent échouer

Mutations de la seule ligne changée, `test_controles_entree.R` relancé à chaque fois :

| Mutation | Assertions en échec |
|---|---|
| `&#13;` admis aussi | 11 |
| `&#X0A;` admis aussi | 6 |
| `&#9;` seul admis | 27 |
| forme décimale seule admise | 21 |

Les 14 cas négatifs du tableau sont détectés au rejeu, et ses 10 motifs de jugement sont couverts.

## 3. Critères de l'issue

- **Même résultat que le caractère en clair, refus d'en-tête coupé compris** : tenu.
- **`&#13;`, U+FEFF, blancs Unicode et lettres refusés** : tenu.
- **Document, annotation de l'ADR 0020, visa** : hors de ce commit. La surface d'impact documentaire est donnée dans le message de commit.

## 4. Constats mineurs (sans correction)

- `R/engine.R:12186`, `.xlsx_controler_references()` : une référence coupée entre deux segments enrichis (`<t>a&#1</t>` puis `<t>0;b</t>`, XML mal formé) est recollée et lue comme un saut de ligne, alors qu'elle était refusée. Le recollage est antérieur, il vaut par lecture du code pour toute référence admise, et aucun écrivain connu ne produit cette forme. ADR 0018 : aucun critère.
- `R/engine.R:12068-12071` et `12103` : lignes de commentaire non recoupées après insertion. Forme seule.
- `tableau-721.md`, « le réenregistrer n'y changeait rien » : vrai pour LibreOffice, seul tableur mesuré. La phrase voisine le nomme.

## 5. Registre des tests et questions

- Aucun `detail` ni `reference` du registre n'est touché.
- Aucune question pour `actuary`. L'équivalence qu'il avait posée (`actuary-6`, § 5) est confirmée par exécution, sur un ensemble de cas plus large.

Clone audité laissé intact : `git status` vide, md5 du moteur inchangé.
