# Avis d'`actuary` : #720, première feuille masquée (C2-3, PR #743)

Moteur lu : `R/engine.R` md5 `7c53152199843fb806d7e795c5d732e9`, tête `5efafe67` de la copie d'audit. Rien n'y a été écrit.
Essais sous R 4.3.3, LibreOffice et openpyxl 3.1.5, dans `/tmp/claude-0/s/384839443229/scratchpad/actuary720` (`q.R`, `q2.R`, `q3.R`, `mk.py`, `uno1.py`).

## Verdict

**#720 : validé. Je recommande au mainteneur de viser le tableau tel quel**, sans toucher au moteur.

**Une correction demandée, hors #720** : la phrase d'aide de l'import entrée avec #718 (`app.R`) est trompeuse (§ 4). Elle ne touche ni le moteur, ni un résultat, ni le tableau.

| Question | Réponse |
|---|---|
| 1. `state` inconnu, vide, répété ou préfixé : refus | cohérent avec l'ADR 0020 |
| 2. `TEXTE_REFUS_FEUILLE_MASQUEE` | exact, sûr ; un mieux-dire |
| 3. Deux parenthèses (4 m-5, chaîne partagée absente) | exactes |
| 4. Messages d'import qui nomment la feuille | justes |
| 4 bis. Phrase d'aide de #718 | **à corriger**, texte dicté |
| 5. Tableau | chaque ligne expliquée, tableau reproduit ; à viser |

## 1. `state` de forme non prévue

Le refus est la bonne réponse, et la mesure le confirme. Premier onglet `state="Hidden"`, puis `state=""` :

- **LibreOffice masque la feuille** dans les deux cas : l'utilisateur voit « Donnees », pas « Ancien » ;
- **openpyxl refuse** le classeur (`ValueError`) ;
- la lire comme visible aurait redonné le défaut de N4-4.

C'est le critère de l'ADR 0020 (décision, point 2) : une forme qu'un lecteur répandu lit autrement, mesure à l'appui. Un attribut répété est du XML mal formé. Un attribut préfixé n'est pas l'attribut de la norme. Tous deux suivent la règle déjà posée pour `Id` et `Type`.

Le conseil « Enregistrer de nouveau le classeur » fonctionne : réenregistré par LibreOffice, le classeur `Hidden` reçoit le motif clair de la feuille masquée.

## 2. Motif de la feuille masquée

**Exact et compréhensible** : il nomme la feuille, dit pourquoi, et couvre les deux situations (données ailleurs, données dans la feuille masquée).

**Conseils essayés**, sur « Ancien » masquée (`xt[1]` = 904,2) puis « Donnees » (104,2), actes faits par l'interface de programmation de LibreOffice :

| Acte | Lecture ensuite |
|---|---|
| placer « Donnees » en premier | 104,2 ; feuille nommée |
| supprimer « Ancien » | 104,2 |
| réenregistrer sans rien changer | même refus |
| afficher « Ancien » sans rien vérifier | 904,2 ; feuille « Ancien » nommée |

**Le risque de calculer une vieille version** n'existe que dans le dernier cas. Le motif le borne : il réserve l'affichage aux données voulues et demande de vérifier les valeurs. Le statut d'import nomme ensuite la feuille lue. C'est la règle conservée pour un brouillon visible. Aucun conseil mal suivi ne mène à un chiffre faux sans trace.

**Mieux-dire, sans correction demandée** : dans le cas central, l'utilisateur voit déjà sa feuille en première position ; « placer celle-ci en premier » peut lui sembler déjà fait. Le pire effet est un second refus identique, et la dernière phrase donne une issue. À reprendre seulement si le moteur est rouvert pour une autre raison. Le comportement d'Excel n'est pas vérifié.

## 3. Les deux parenthèses

Chaque contrôle a été neutralisé dans l'environnement du moteur, puis le classeur relu.

- **`TEXTE_REFUS_BALISE_RELATION`** : « la lecture pourrait ignorer cette relation, et lire une autre feuille » est exact. Avec `<Relation`, saut de ligne, `ship`, tabulation, ou avec `<RelationshipX`, la relation est ignorée et le moteur passe à la feuille « Ancien ». Avec une simple tabulation, la lecture resterait juste (104,2) : le conditionnel « pourrait » convient.
- **Chaîne partagée absente** : « la cellule serait lue comme vide » est exact. La cellule B2 devient `NA` ; en ligne 1, le titre de la colonne est perdu. Les mots « arreter l'application » ne valaient que pour `openxlsx`, retiré.

## 4. Messages d'`app.R`

**Feuille nommée** : juste dans les trois statuts d'import et dans les refus d'interprétation. Le nom est absent des refus de la lecture elle-même, comme le tableau le dit ; le motif de #720 la nomme de lui-même.

**Phrase d'aide de #718, à corriger (texte trompeur, majeur).** Texte actuel : « un triangle transpose n'est pas reconnu ».

- Pour un utilisateur, un fichier « non reconnu » est un fichier que l'outil **refuse**. Il attendra donc un message.
- C'est l'inverse pour un triangle carré. Le triangle du dépôt, transposé et titré j0 à j7, est importé avec `ok = TRUE`, sans avertissement de lecture. σ_USP vaut 0,07428244853 au lieu de 0,04977646129.
- Un trapèze transposé, lui, est refusé (D(2)(e)) : la phrase est trop générale.
- La même formule est claire dans `tableau-718.md`, où elle est expliquée. Elle ne l'est pas dans l'aide, où elle est seule.

Texte dicté, à la place de « Fichier importe : […] n'est pas reconnu. » :

> `Fichier importe : une ligne par annee d'accident, une colonne par annee de developpement. Un triangle carre transpose n'est pas detecte : il serait calcule, avec un resultat faux.`

À adapter : l'assertion de #718 dans `tests/unitaires/test_application_partie_2.R` (l. 654-658), qui fige l'ancienne phrase. Un commit `app:` suffit.

## 5. Tableau

**Reproduit** : relancé dans un clone à `5efafe67`, il donne `CONTROLES OK`. Seules trois lignes de provenance diffèrent (commande, HEAD, durée). Le md5 du moteur est le même.

| Paragraphe | Explication |
|---|---|
| 1 (3 lignes) | le défaut : σ_USP de 0,4757 au lieu de 0,1115 et de 0,1524 au lieu de 0,0498, maintenant refusés |
| 2, données masquées | refus voulu : l'outil ne peut pas savoir laquelle des feuilles est la bonne ; il suffit de l'afficher |
| 2, `state="Hidden"` | refus justifié par la mesure du § 1 |
| 3 | déjà refusé, motif plus utile |
| 4, 5 et 6 (49 lignes) | résultats identiques ; feuille nommée au paragraphe 4 |

**À dire au mainteneur au moment du visa** : deux classeurs lus justement sont maintenant refusés. Le premier se règle en affichant la feuille. Le second porte une forme qu'aucun tableur connu n'écrit, et que LibreOffice masque. Aucun σ_USP rendu ne change de valeur : les seuls changements sont des refus.

## Retour

- **Statut** : `complet` pour les cinq questions.
- **Vérifié** : mesures des § 1 à 5, tableau relancé.
- **Hypothèse** : lecture du mot « reconnu » par un utilisateur non informaticien (jugement).
- **Non vérifié** : Excel (forme `Hidden`, déplacement d'un onglet devant une feuille masquée) ; rendu à l'écran, qui relève d'`app-review` ; batteries complètes, qui relèvent d'`audit`.
- **Décisions non résolues** : visa du mainteneur sur `tableau-720.md`.
- **Critères déclenchés** : changement de résultat (σ_USP rendus qui deviennent des refus) ; désaccord avec la consultation d'`actuary` qui a dicté la phrase d'aide de #718.
- **Texte dicté** : la phrase d'aide du § 4. Une autre consultation doit la relire en place ; je ne la valide pas moi-même.
- **Hors périmètre** : aucun constat. Reste dû au titre de #720 : l'annotation de l'ADR 0020, absente du diff, et la règle de la feuille masquée au `.tex`, en fin de branche.
- **Prochaine action** : demander le visa de #720 ; poser la phrase corrigée dans `app.R` avec son test et la faire relire.
