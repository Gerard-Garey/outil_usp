*Rédigé par l'agent regulatory (IA), le 27/12/2026.*

# #700 (CV-14) : sources d'E11, base LEGI, règlement 2015/2013, directive

Lecture seule : rien n'est écrit dans le dépôt, aucune issue n'est créée. Relevés faits le 27/12/2026 de 08:37 à 08:58 UTC, en session cloud.

## Réponses en bref

1. **Un incrément seul : non. Une chaîne complète partant d'un texte lu : oui**, aux six conditions du § 1.3. La chaîne est continue à ce jour (vérifié). Cela **revient sur la lecture stricte du 30/11/2026** : le mainteneur doit le confirmer.
2. **Oui** : l'entrée 2015/2013 s'ancre au prochain déplacement, si l'acte est consulté dans la même séance.
3. **Non** : la directive entre dans la veille, pas dans la liste d'E11. Le document n'en constate pas l'état à une date.
4. Texte proposé au § 4.

**À ne pas manquer au gel**
- L'entrée du code des assurances dit « (Légifrance) » : elle deviendrait fausse si la séance lit la base LEGI.
- L'entrée de l'ACPR dit la **page** et le PDF consultés, alors que les quatre dernières veilles ne citent que le PDF.

## 1. La base LEGI vaut-elle consultation ?

### 1.1 Réponse

Un incrément ne contient que ce qui a changé. L'absence d'occurrence prouve l'absence de changement dans cet incrément, pas l'état du texte. Elle ne vaut donc que rattachée à une lecture du texte par une suite d'incréments sans trou.

### 1.2 Preuves

**Valeur de la source** (*vérifié*)
- La DILA présente LEGI comme « le texte intégral consolidé de la législation et de la réglementation nationale ». Les versions modifiées ou abrogées y figurent aussi (<https://www.data.gouv.fr/fr/datasets/legi-codes-lois-et-reglements-consolides/>).
- La même page dit que les données de l'**API** sont « celles du site Légifrance », et que le droit opposable n'est authentifié que sur Légifrance. L'identité entre les fichiers LEGI et Légifrance est donc très probable, mais la page ne l'écrit pas en ces termes (*hypothèse*).
- Mise à jour quotidienne, mais les textes sont consolidés « au plus tard dans les 3 jours ouvrés après publication au JORF », sauf textes volumineux ou complexes (`DILA_LEGI_Presentation_20170824.pdf`, dans <https://echanges.dila.gouv.fr/OPENDATA/LEGI/>). Une absence d'occurrence ne dit donc rien d'un décret paru depuis moins de trois jours ouvrés. Que Légifrance ait le même délai est une *hypothèse*.

**Ce qu'ont fait les veilles** (*vérifié*)

| Date | Où | Incréments lus | Base |
|---|---|---|---|
| 25/11 | `IV.md:228` | aucun : Légifrance lu directement (HTTP 200) | **dernière lecture directe sur Légifrance** |
| 30/11 | `IV.md:235` ; `docs/revues/20261130-js3-jalon/etape-3b-sources.md:43-54` | 24, du 08/11 au 29/11 | stock du 08/11, **les deux articles lus en XML** |
| 24/12 | PR #680, commentaire 8025243423 | 25, du 30/11 au 23/12 (95 644 fichiers) | suite du 30/11 |
| 25/12 | PR #682, commentaire 8061766230 | celui du 24/12 (6 442 fichiers) | suite |
| 26/12 | PR #684, commentaire 8088791714 | ceux des 24 et 25/12 | suite |
| 27/12 | PR #688, commentaire 8115520130 | celui du 26/12 (5 186 entrées), celui du 25/12 relu | suite |

Ces quatre derniers commentaires ne donnent ni le motif de recherche, ni un contrôle positif, ni le nom des archives.

**La chaîne est continue : rejouée en entier** (*vérifié*)
- La liste de la DILA porte le stock `Freemium_legi_global_20261108-140000` et 52 incréments, de `LEGI_20261108-210452` à `LEGI_20261226-212654`, avec au moins un par jour. Ils se répartissent en 24 + 25 + 3, sans trou entre les veilles.
- Les 52 archives ont été téléchargées et lues : 1 047 fichiers d'articles du code des assurances. **Aucun** ne porte le numéro R352-5 ou R356-19. Les identifiants `LEGIARTI000030564441`, `LEGIARTI000036332133` et `LEGIARTI000030582072` n'apparaissent dans aucun fichier.
- Les listes de suppression ne citent aucun des deux articles en vigueur.
- Contrôle positif sur le stock, relu ce jour : les mêmes motifs trouvent les deux articles. Ils sont `VIGUEUR`, depuis le 2016-01-01 et le 2017-12-31, fin 2999-01-01, sans version à venir. Le V de R. 352-5 correspond à ce qu'en dit le document.

**Piège du motif** (*vérifié*)
- La base écrit `R352-5`. La forme « R. 352-5 » donne **zéro occurrence, même dans les deux fichiers des articles eux-mêmes**. Une veille faite avec ce seul motif conclurait toujours « aucun changement ».
- À l'inverse, `R352-5` ressort dans 23 des 52 incréments, dont celui du 26/12. Ce sont tous des fichiers du code général de la fonction publique, qui a un article homonyme. Il faut donc filtrer sur `LEGITEXT000006073984`.
- « Aucune occurrence » dans les veilles est exact pour le code des assurances, mais pas à la lettre pour le motif nu.

**Légifrance** : HTTP 403 ce jour sur les deux articles. La session enfant du 30/11, en « Accès complet », avait reçu le même refus. En pratique, seul le poste du mainteneur a permis une lecture directe.

### 1.3 Conditions

1. **Base** : le texte des deux articles, lu dans le stock LEGI en ligne ou sur Légifrance, avec date et identifiants `LEGIARTI`.
2. **Continuité** : tous les incréments publiés depuis cette base, nommés du premier au dernier. Un trou, ou un stock renouvelé sans raccord, oblige à relire les deux articles dans le stock en ligne.
3. **Fraîcheur** : le dernier incrément lu est le dernier publié, daté du jour ou de la veille.
4. **Recherche** : par identifiants `LEGIARTI` (articles en vigueur) et par `NUM` égal à `R352-5` ou `R356-19`, dans `LEGITEXT000006073984`, listes de suppression comprises.
5. **Contrôle positif** : le même motif trouve les deux articles dans le stock.
6. **Consignation** : base, première et dernière archives, nombre d'archives, motif et résultat du contrôle, dans `IV.md`. Une occurrence impose de lire le texte nouveau.

**Date retenue : le jour de la consultation**, non celle du dernier incrément, qui se consigne dans `IV.md`. `\dateconsultation` date une consultation, et une seule date vaut pour toutes les sources. En contrepartie, le document doit nommer la base lue et ne pas affirmer plus qu'elle :

- Actuel (`doc_tests_usp.tex:22681-22682`) : « Versions en vigueur au \dateconsultation{} (Légifrance). »
- Proposé, **si la séance passe par LEGI** : « Versions en vigueur selon la base LEGI de la Direction de l'information légale et administrative, consultée le \dateconsultation{}. »
- « Relus sur Légifrance (LEGIARTI…) » (l. 22696-22697) reste vrai et ne change pas.

**Au gel**, je recommande de rejouer toute la chaîne depuis le stock plutôt que d'additionner les veilles. Mesuré ce jour : 277 Mo d'incréments téléchargés en moins d'une minute et lus en 30 s ; stock de 1,26 Go lu en 17 min.

### 1.4 Point à confirmer par le mainteneur

Le 30/11/2026, une séance presque conforme à ces conditions n'a **pas** déplacé la date : Légifrance et la page de l'ACPR avaient été lues par substitut, et E11 a été appliquée strictement (`etape-3b-sources.md`, « Suite »).
- **(a) Recommandé** : la chaîne LEGI vaut consultation aux six conditions. Elle est rejouable, et plus probante sur les versions à venir que les lectures de page, où le module des versions n'était pas ouvert.
- **(b)** Lecture directe exigée : le mainteneur ouvre les deux pages de Légifrance à chaque gel et avant la remise.

## 2. Entrée du règlement d'exécution (UE) 2015/2013

**Réponse : oui, au prochain déplacement**, l'acte étant consulté dans la même séance que les autres sources.

**Preuves** (*vérifié*)
- L'entrée (`doc_tests_usp.tex:22601-22616`) n'emploie pas la macro et ne dit rien de l'état de l'acte.
- Les sept passages qui l'emploient (l. 11181, 22589, 22639, 22645, 22659, 22670, 22681) datent tous un constat d'état. L'entrée jumelle 2015/498 (l. 22587-22589) donne la formule à reprendre.
- La décision du 30/11/2026 (point 3) l'a prévu : ancrage « au premier déplacement de la date ». Son seul motif d'attente était que l'acte n'avait pas été consulté le 25/11 (`docs/revues/20261130-js3-jalon/README.md:14` ; `CONVENTIONS.md:198`).
- L'enjeu a augmenté depuis : les écarts-types 2,7 % et 5 % de cet acte entrent dans un σ_USP (ADR 0024). La phrase « l'outil ne connaît ni acte qui modifie le règlement d'exécution (UE) 2015/2013… » (l. 2879-2880) n'est datée nulle part ; l'entrée ancrée lui donnera sa date.
- État ce jour (SPARQL) : ni acte modificatif, ni rectificatif, ni consolidation. Témoin : la même requête rend les 13 actes modificatifs de 2015/35.

**Texte proposé**, après « L~295 du 12.11.2015, p.~9 » :

> (ni version consolidée ni acte modificatif selon l'Office des publications, le \dateconsultation{})

Les passages ancrés passeront de sept à huit. Ne pas l'ajouter avant : au 25/11/2026, la mention serait fausse.

## 3. Directive 2009/138/CE

**Réponse : dans la veille, oui ; dans la liste d'E11, non.**

**Preuves** (*vérifié*)
- Le document cite une version nommée, la « version consolidée du 17 janvier 2025 » (l. 419-420 et 22521-22531). Il ne dit nulle part que c'est la dernière, ni « à telle date ». Les autres mentions des art. 101, 104, 109 bis et 110 (l. 439, 787, 2798, 2808-2809, 2813, 3193, 6588, 11158, 22595, 22609, 23563) ne datent rien non plus.
- La phrase prévue par #693 (art. 104(7) identique dans la consolidation du 30.1.2027) nommera elle aussi une version. Elle n'appelle pas d'ancrage, **à condition de ne pas écrire** « dernière consolidation » ni « à ce jour ».
- État ce jour (SPARQL) : dernière consolidation `02009L0138-20270130` ; dernier acte modificatif, 2025/2 ; 15 rectificatifs. Un seul est en français, R(01) du 25.7.2014 : il ne touche que l'annexe VII (relu).

**Règle proposée** : un critère général plutôt qu'un cas particulier (dernière phrase du premier alinéa d'E11 ci-dessous).

**Base de départ pour les rectificatifs des actes modificatifs** (*vérifié* par SPARQL pour les trois actes qui touchent au calcul)

| Acte | Rectificatifs | En français |
|---|---|---|
| 2016/467 | R(01) à R(03) | aucun |
| 2019/981 | R(01) à R(04) | R(01), JO L 168 du 25.6.2019, p. 16 : article 199 seul, sans effet sur l'outil (relu) |
| 2026/269 | R(01) à R(03) | aucun |

Les dix autres actes modificatifs n'ont pas été relevés de façon exhaustive.

## 4. Ligne « Sources » de `CLAUDE.md`

> - Sources : actes modificatifs, rectificatifs et consolidations du règlement 2015/35, et rectificatifs de ses actes modificatifs (Office des publications) ; directive 2009/138/CE, art. 101, 104, 109 bis et 110 (actes modificatifs, rectificatifs, consolidations) ; orientations EIOPA-BoS-25/249 (date d'application), question 2580 de l'AEAPP et avis de conformité de l'ACPR à ces orientations ; règlements d'exécution (UE) 2015/498 et 2015/2013 ; code des assurances, art. R. 352-5 et R. 356-19 (Légifrance, ou base LEGI aux conditions d'E11, `docs/latex/CONVENTIONS.md`).

Rien n'est retiré. La dernière parenthèse n'est à garder que si l'option (a) du § 1.4 est retenue.

## 5. Texte proposé pour E11 (option (a))

> - **E11** — *permanente* (motif A10) : la ligne de définition de `\dateconsultation` (préambule), date de la dernière consultation consignée des sources dont le document constate l'état, distincte de `\datedoc`, une seule occurrence ; la date n'est écrite nulle part ailleurs, les mentions s'y ancrent par la macro. Sources : règlements d'exécution (UE) 2015/498 et 2015/2013, orientations EIOPA-BoS-25/249, avis de conformité de l'ACPR à ces orientations (page et PDF), question 2580, code des assurances (art. R. 352-5 et R. 356-19). L'entrée de 2015/2013 s'ancre au premier déplacement de la date. Critère : une source entre dans la liste quand le document en constate l'état à une date (« ni acte modificatif », « en vigueur au ») ; une version citée par sa date (directive 2009/138/CE, consolidations du règlement délégué) n'y entre pas.
>   - **Quand** : au gel d'une version et avant la remise, jamais entre les deux ; la veille réglementaire continue sans la déplacer.
>   - **Condition** : chacune des sources consultée le même jour, relevé consigné dans `docs/suivi-documentation/IV.md` ; la date est ce jour. Une source que la session ne peut ouvrir est lue par le mainteneur ou une session enfant ; à défaut, la date ne bouge pas.
>   - **Code des assurances** : Légifrance ou, à défaut, la base LEGI de la DILA. Un incrément sans occurrence ne vaut pas consultation à lui seul ; il faut (1) le texte des deux articles lu dans le stock en ligne ou sur Légifrance ; (2) tous les incréments publiés depuis, sans trou ; (3) le dernier publié, daté du jour ou de la veille ; (4) une recherche par identifiants `LEGIARTI` et par `NUM` (`R352-5`, `R356-19`, sans point ni espace) dans `LEGITEXT000006073984`, listes de suppression comprises ; (5) le même motif trouvant les deux articles dans le stock ; (6) base, première et dernière archives, motif et contrôle consignés. L'entrée de `sec:biblio` nomme la base lue.

Les renvois aux décisions d'origine (#607, Q-70-3 (a), Q-82-5 (a), décision du 30/11/2026, CV-14) peuvent être gardés en fin de règle. La fiche `docwriter` (l. 67) porte la même mention « jalons (JS2, JS3, S11) », à remplacer par « gel d'une version, remise » avec renvoi à E11.

## 6. Limites et point pratique

- **Non consultable** : Légifrance (HTTP 403).
- **Non rouverts ce jour** : pages de l'AEAPP (orientations et question 2580) ; je reprends la veille du 27/12, 08:06-08:09 UTC. Texte des art. 101, 104, 109 bis et 110 de la directive : leur identité entre les deux consolidations vient de `regulatory-2-relecture-et-matrice.md:166`.
- **ACPR** : page et PDF ont répondu HTTP 200 ce jour en session cloud. La page affiche « Mise à jour le 12 Novembre 2026 » et le PDF a le md5 `c28d2311…`, inchangé. L'accès est intermittent (403 le 26/12) : au gel, réessayer avant de faire appel au mainteneur.
- **Ce relevé ne déplace pas la date** : toutes les sources n'y ont pas été consultées, et C1 n'est pas un gel.
- **Hors périmètre** : aucun constat à garder (ADR 0018 : aucun critère). Aucun résultat ni verdict n'est en cause.
