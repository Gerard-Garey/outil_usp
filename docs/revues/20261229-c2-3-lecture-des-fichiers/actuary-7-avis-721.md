> *Rédigé par l'agent `actuary` (IA), le 29/12/2026. Branche C2-3 (PR #743), lecture seule. Rien n'a été écrit dans le dépôt ni dans les copies relues.*

# Avis d'`actuary` sur #721 : références `&#9;` et `&#10;`, et relecture de la phrase d'aide de l'import (#718)

Moteur lu et exécuté : `a9a5e74c`, `R/engine.R` md5 `9856af1a…` (le même à `9ecbefb2`). Marques : **[V]** mesuré par moi aujourd'hui, **[A]** repris d'autrui, **[NV]** non vérifié. Scripts et fichiers : `/tmp/claude-0/s/384839443229/scratchpad/actuary721/`.

## Résumé

| Question | Avis | Correction demandée |
|---|---|---|
| 1. Refus de `&#13;` | **le garder**, mais sa justification change : le mainteneur doit le **reconfirmer**, au moment du visa | aucune sur le code |
| 2. Fin du motif | juste et utile ; la cellule n'est pas nommée quand le texte est en table partagée | aucune (mineur) |
| 3. `<v>104.2&#10;</v>` refusé | acceptable | aucune |
| 4. Tableau | toutes les lignes sont expliquées, relevé rejoué à l'identique | **visa recommandé** |
| 5. Phrase d'aide de l'import | **validée** | aucune |

Aucun défaut bloquant ni majeur.

## 1. `&#13;` : garder le refus, le faire reconfirmer

**Mon avis `actuary-6` (§ 5) contenait une affirmation fausse.** « Aucun écrivain connu ne les produit » est infirmé deux fois pour `&#13;` :

| Écrivain | Retour chariot isolé | Retour chariot + saut de ligne (fin de ligne Windows) |
|---|---|---|
| LibreOffice 24.2 **[V]** | écrit `&#13;` | écrit `&#10;` seul : **lu** |
| openpyxl 3.1.5 **avec `lxml`** **[V], fait nouveau** | écrit `&#13;` : refusé | écrit `&#13;` puis un saut de ligne : **refusé** |
| openpyxl sans `lxml` **[V]** | en clair : lu | en clair : lu |
| XlsxWriter 3.3.5 **[V]** | `_x000D_` : lu tel quel dans une note | `_x000D_` et saut de ligne : lu tel quel dans une note |
| Excel | **[NV]** | **[NV]** |

Le cas le plus plausible n'est donc pas LibreOffice. C'est un commentaire à fins de ligne Windows, tiré d'une base de données et exporté par openpyxl.

**Le motif de fond ne tient qu'en partie.**

- Il reste vrai que les deux formes ne sont pas équivalentes : un retour chariot en clair est lu comme un saut de ligne, sa référence ne l'est pas.
- Cette différence ne crée pourtant aucun danger mesuré. J'ai admis `&#13;` en mémoire, sans rien écrire dans le dépôt, et comparé dix fichiers (retour chariot seul, ou suivi d'un saut de ligne) à leurs cinq témoins à saut de ligne. Les cinq places étaient : titre `xt` en fin et coupé, valeur en fin et coupée, titre de la note. L'issue est la même partout : σ_USP 0,1114524114, ou le même refus **[V]**.
- Le refus est donc une **précaution**, non une protection contre une valeur fausse connue.

**Pourquoi le garder quand même.**

- Il ne peut pas produire de résultat faux.
- Il a une issue simple, vérifiée. Les fins de ligne Windows écrites par openpyxl disparaissent en réenregistrant sous LibreOffice. Un retour chariot isolé disparaît en ressaisissant la cellule. Les deux classeurs sont ensuite lus, σ_USP inchangé **[V]**.
- L'admettre changerait le périmètre du tableau à viser, pour un cas rare.

**Question à poser au mainteneur, avec le visa.** Sa décision du 26/12 (CV-29) s'appuyait sur mon affirmation fausse ; il doit donc la reprendre en connaissance de cause.

> Le retour chariot écrit par code (`&#13;`) reste refusé. On vous avait dit qu'aucun logiciel ne l'écrivait : c'est faux. LibreOffice l'écrit pour un retour chariot isolé, et openpyxl (Python) peut l'écrire pour toute fin de ligne Windows. L'admettre n'a produit aucune valeur fausse dans nos essais. (a) Garder le refus : il est sans danger, et l'utilisateur peut corriger son fichier. (b) L'admettre comme le saut de ligne : un caractère de plus à admettre, un tableau et un visa à refaire. **Recommandation : (a).**

## 2. Nouvelle fin du motif de refus

- **Juste [V].** « Si le refus persiste (retour chariot, `&#13;`) » décrit le seul cas trouvé où LibreOffice garde une référence refusée : il écrit en clair les autres blancs essayés par le codeur **[A]**. « Effacer et ressaisir » fonctionne.
- **Compréhensible.** L'ordre des deux conseils est le bon.
- **Trouver la cellule : pas toujours.**
  - Texte écrit dans la cellule même (cas d'openpyxl) : le motif la nomme, « D2 : &#13; » **[V]**.
  - Table partagée (cas de LibreOffice) : le motif dit « chaine no 4 », numéro que l'utilisateur ne peut pas relier à une cellule. Celle-ci peut aussi être dans une autre feuille.
  - Il existe un moyen sous LibreOffice : une recherche par expression régulière de `\r` trouve la cellule (« Sheet1.D2 »), et son remplacement par une espace suffit à rendre le classeur lisible **[V]**.
- **Classement : mineur.** Le refus est sans danger et les classeurs concernés ont peu de textes. Aucune correction demandée.

## 3. Cellule nombre `<v>104.2&#10;</v>`

**Acceptable.** Mesuré **[V]** :

- 104.2 suivi d'un saut de ligne en clair, ou précédé d'une tabulation en clair : lu 104,2 ;
- `104.2&#10;`, `104.2&#9;` et `104.2&#13;` : refusés, et le motif nomme la cellule (« B2 : 104.2&#10; ») ;
- 10 et 4.2 séparés par un saut de ligne, en clair ou par référence : refusé.

L'écart de traitement est réel mais sans portée. Les écritures par code de #721 viennent du texte saisi par une personne, alors qu'une cellule nombre est écrite par le logiciel. Aucun des écrivains essayés ici n'y place de blanc. L'erreur éventuelle va vers le refus, jamais vers une valeur fausse. La décision du mainteneur porte sur le **texte** d'une cellule, et le commentaire du code dit que le nombre relève d'une autre règle (R8). Rien à changer.

## 4. Tableau `tableau-721.md`

**Relevé rejoué sur `a9a5e74c` [V]** : « CONTROLES OK ». Seules trois lignes de provenance diffèrent (commande, HEAD, durée). Toutes les lignes de résultat sont identiques.

| Paragraphe | Lignes | Explication |
|---|---|---|
| 1. Refusés, désormais lus | 10 | la référence est lue comme le caractère en clair, déjà admis ; σ_USP égal à celui du texte en clair (0,1114524114 ; triangle 0,04977646129) |
| 2. Refusés avant et après | 2 | titre ou valeur **coupés** : refus en aval, même motif qu'en clair |
| 3. Autres codes | 5 | toujours refusés ; pour `&#13;` à côté de `&#10;`, seul `&#13;` est désormais cité, ce qui est attendu |
| 4. Mêmes textes en clair | 12 | inchangés |
| 5. Exports de l'outil | 3 | inchangés |
| 6. Corpus du dépôt | 38 | inchangés ; les deux refusés le sont au même motif |
| 7. Texte du motif | 1 | conforme au code |

**Je recommande au mainteneur de viser ce tableau.** Le seul effet est que des classeurs refusés deviennent lus, avec le σ_USP du même fichier écrit en clair. Aucun σ_USP déjà rendu ne change.

Une précision de lecture, sans modifier le tableau : au § 3, « réenregistrer ne le retire pas » vaut pour un retour chariot **isolé**. Suivi d'un saut de ligne, il est retiré par LibreOffice **[V]**.

## 5. Phrase d'aide de l'import (relecture en place, autre consultation que son auteur)

Texte relu dans `app.R` à `9ecbefb2`, dans l'aide du triangle :

> « Fichier importe : une ligne par annee d'accident, une colonne par annee de developpement. Un triangle carre transpose n'est pas detecte : il serait calcule, avec un resultat faux. »

**Validée, sans réserve.**

- **Juste [V].** Triangle du dépôt transposé et importé : accepté, σ_USP 0,0742824 au lieu de 0,0497765.
- **« Carré » est le bon mot.** Le trapèze 8 × 6 transposé est refusé, motif D(2)(e).
- **Complète pour une aide.** Certaines formes transposées sont malgré tout arrêtées ou signalées **[V]** :
  - une colonne d'années nommée « dev » : refus, qui évoque la transposition ;
  - un fichier sans ligne d'en-têtes : refus ;
  - des colonnes titrées par des millésimes : calcul fait, avec l'avertissement « verifier que le triangle n'est pas transpose ».

  La phrase est donc un peu plus sévère que le code, du côté prudent. Détailler ces cas l'alourdirait sans aider.
- **Compréhensible.** La phrase précédente emploie déjà « triangle carre », et la conséquence est dite sans jargon. Elle s'accorde avec le commentaire du moteur (« rien ne distingue un triangle carre transpose »).

## Retour

- **Statut** : `complet`, sauf Excel, non mesurable ici.
- **Résultat** : refus de `&#13;` gardé, à reconfirmer par le mainteneur ; tableau à viser ; phrase d'aide validée.
- **Preuves** :
  - *vérifié* : les mesures marquées [V] (scripts `gen.py`, `w.py`, `v.py`, `mut.R`, `uno1.py`, `n.R`, `tr.R`, et relevé rejoué `t721.md`) ;
  - *repris du codeur* : blancs Unicode écrits en clair par LibreOffice ;
  - *non vérifié* : ce qu'écrit Excel ; la recommandation XML 1.0, que je n'ai pas relue aujourd'hui.
- **Informations manquantes** : un classeur Excel portant un retour chariot.
- **Décision non résolue** : reconfirmation du refus de `&#13;` (mainteneur, § 1).
- **Critères déclenchés** : changement de résultat (refus devenu lecture), visa du mainteneur requis. Aucun désaccord avec le codeur. Je corrige ma propre affirmation d'`actuary-6`.
- **Textes dictés par cette consultation** : la seule question au mainteneur du § 1. Aucun texte de l'application, du code ni du document.
- **Constats hors périmètre** : aucun.
- **Prochaine action recommandée** : présenter le tableau au visa avec la question du § 1. Au passage de `docwriter` en fin de branche, le document doit dire :
  - que `&#9;` et `&#10;` sont admis dans le texte d'une cellule ;
  - que `&#13;` reste refusé par précaution ;
  - que l'hypothèse « aucun écrivain n'écrit de référence à un blanc » est infirmée par la mesure, pour LibreOffice 24.2 et pour openpyxl avec `lxml`. L'annotation de l'ADR 0020 doit dire la même chose.
