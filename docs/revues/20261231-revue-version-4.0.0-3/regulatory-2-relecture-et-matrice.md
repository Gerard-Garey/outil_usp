*Rédigé par l'agent `regulatory` (IA), troisième revue de version 4.0.0, étape 4, consultation « lectures réglementaires et matrice de conformité », le 31/12/2026.*

# Relecture de fond : lectures réglementaires et matrice de conformité moteur ↔ règlement

**L'outil calcule-t-il exactement ce que prescrit le texte ?** Oui, partout où le texte le fixe. Les tables, les barèmes et les fonctions qui portent les sections B, C, D et G n'ont pas changé depuis la revue précédente. Je les ai recalculés par une transcription neuve, faite sur les images des formules : 13 calculs de σ_USP, aucun écart au-delà de la précision numérique (8e-8 en relatif), et 8 640 combinaisons de déclarations, aucun écart. Les quatre constats réglementaires de la revue précédente sont soldés.

Aucun défaut bloquant ni majeur. Trois décisions à reconfirmer, toutes d'importance normale, sans effet sur le calcul du moteur :

- **G-1** (D-174) : en réserve, l'application ne dit pas avant le calcul que les montants doivent être nets de réassurance.
- **G-2** (D-110) : une limite connue de la péréquation en réserve n° 2 est écrite dans un ADR, mais pas dans le document remis.
- **G-3** (D-116) : la date de consultation des sources ne couvre pas le règlement délégué lui-même.

**Indépendance.** La fiche `regulatory` est l'auteur de plusieurs lectures relues ici (D-106, D-108, D-109, D-115 à D-117, D-174), dont le texte actuel du `.tex` sur l'article 149. J'ai lu d'abord l'inventaire et la matrice de la revue précédente, puis les textes officiels, et seulement ensuite ses rapports des dossiers C1, C2-5 et C3. `actuary` est second relecteur de ces lignes, sauf D-117 (`architect`).

---

## 1. Couverture

### 1.1 Ce qui a été lu

**En entier**

| Source | Lecture |
|---|---|
| JOUE L 12 du 17.1.2015 | p. 272 à 278 (annexe XVII, sections A à D), **en image** ; p. 95 et 96 (art. 149, § 2 à 5), p. 142 et 143 (art. 218, § 1 et § 2 à 4 ; art. 219, § 1) et art. 19, § 1 à 3, en texte |
| Règlement délégué (UE) 2016/467, JO L 85 du 1.4.2016 | p. 18, **en image** |
| Règlement délégué (UE) 2026/269 | p. 25, 26, 29 et 30, **en image** |
| Consolidations du 14.11.2024 et du 30.1.2027 | art. 19, 117, 147 à 149 et 218 à 220, annexes II, XIV et XVII : comparaison automatique du texte et des empreintes d'images ; section G en texte |
| Règlements d'exécution (UE) 2015/498 et 2015/2013 | 2015/2013 en entier ; 2015/498, art. 1er, 2, 5, 6 et 7. Office des publications, SHA-256 `048277ce…28df` et `f77b7b5d…3488`, inchangés depuis la revue précédente |
| Directive 2009/138/CE, consolidations du 17.1.2025 et du 30.1.2027 | art. 101, 104, 109 bis, 110 et 111 comparés ; art. 104(7), 109 bis (§ 4 et 5) et 110 lus |
| ADR 0019, 0022, 0024 | corps et annotations |
| `docs/latex/doc_tests_usp.tex` | l. 2690-3290 (`sec:segments`), 4180-4500 (notations, spécification lognormale), 5055-5205 (triangle, en-têtes), 6800-6860 (exigences non vérifiables), 7255-7285, 17195-17240 (trapèze), 13753-13785 (énoncé de H4), 22930-23130 (textes réglementaires de la bibliographie) ; les treize passages modifiés que relève une recherche de termes réglementaires |
| `CONTEXT.md` (diff, entrées des l. 12 et 242) ; `CONVENTIONS.md`, E11 ; `docs/exigences.md`, § 5.1 ; aide de saisie d'`app.R` | en entier |
| Matrice de la revue précédente ; dossier C1, `regulatory-1` ; dossier C2-5, `regulatory-1-aide-686` | en entier |

**En partie**

- `R/engine.R` : diff des données réglementaires, des validateurs, de `run_engine()` et de l'en-tête de la section D ; comparaison objet par objet de tout le fichier. Le diff du lecteur de classeur et des p-values n'est pas de mon lot.
- ADR 0005 : contexte, décision, amendement du 22/09, annotations du 31/10 et du 8/11 (début), annotation du 31/12. Les autres annotations n'ont pas été rouvertes.
- Dossier C3, `regulatory-1` : § 1 et 2, début du § 3.
- Art. 219, § 2 : premières lignes.

**Non lu**

- Légifrance : HTTP 403. L'art. R. 352-5 n'est pas relu ; je m'appuie sur le relevé du 27/12 dans la base LEGI.
- Formules des art. 117, 148 et 149 dans les consolidations, et formules des sections E à F2 : non regardées en image ; celles des art. 117 et 148 l'ont été au JO de 2026.
- Batteries de tests : non lancées (étape 7).

### 1.2 Verdict par décision

| D-n | Verdict | Justification |
|---|---|---|
| D-56 | confirmée | Les trois refus d'en-tête ne contredisent aucun texte et ne changent aucun σ_USP rendu sur un triangle conforme. « Sans ancrage » est trop modeste pour l'année sautée : défaut mineur 1 |
| D-74 | confirmée | C(2)(e)(iv) et B(2)(g)(iv) disent seulement « l'estimation de la vraisemblance maximum est adéquate » (p. 275 et 273). Exécuté : le libellé sort avec « (lecture de l'outil) » dans les deux méthodes et dans la table exportée |
| D-106 | confirmée | C(1)(a) et (b) : y_t contient la provision de clôture des sinistres d'ouverture, que x_{t+1} reprend. Si tous sont éteints, ce terme est nul. « En général », avec cette exception, est exact |
| D-108 | confirmée | Citation de 2015/498, art. 6, a), mot pour mot. Le document dit que ce texte porte sur la révocation, que la conclusion est un raisonnement, et que l'objection retournerait les deux textes. Rien n'est prêté au règlement |
| D-109 | confirmée | B(2)(a), C(2)(a), D(2)(a), art. 19, § 2, b) et art. 219, § 1, a) : renvois exacts. Exercice mêlé : déduction juste de C(1). Triangle réduit : D(2)(b) à (e), exact. Une conclusion manque sur l'exercice mêlé : défaut mineur 2 |
| D-110 | → **G-2** | La réserve est fondée, mais le document remis ne la porte pas |
| D-115 | confirmée | Les six conditions suffisent à établir l'état du texte. La condition 3 est tenable : la liste de la DILA porte au moins un incrément par jour, dimanche et 25/12 compris (vérifié ce jour, dernier du 30/12 à 22 h 59). Limite non reprise : défaut mineur 4 |
| D-116 | → **G-3** | Le critère est bon, mais la liste omet le texte principal, dont le document affirme l'état sans le dater |
| D-117 | confirmée | Une seule date pour toutes les sources impose un seul jour. La règle d'E11 nomme la base réellement lue |
| D-173 | confirmée | Primes : B(1)(a), « de ces sinistres », avec la lecture déclarée comme telle. Réserve n° 1 : C(1)(a), « qui étaient à payer en début d'exercice ». Le défaut G-1 de la revue précédente est corrigé |
| D-174 | → **G-1** | La répartition entre texte et lecture est exacte ; le silence sur la réassurance en réserve mérite d'être reconfirmé |

**Décompte** : 8 décisions confirmées, 3 renvoyées à un constat.

### 1.3 Ce qui est repris de la matrice précédente

- La matrice du 26/12 portait sur `R/engine.R` au md5 `028bd6e0…`. C'est exactement le moteur de `4c5423d2`, départ du présent diff (*vérifié*).
- J'ai comparé, après analyse syntaxique, le moteur de `4c5423d2` à celui de `f6c08ce5` (md5 `628769146d46…`) : 490 objets avant, 514 après ; 24 ajoutés, 29 changés, aucun retiré.
- **Identiques** : `ANNEXE_II`, `ANNEXE_XIV`, `SEGMENTS`, `SYSTEMES_PEREQUATION`, `CRED_LONG`, `CRED_COURT`, `TEXTES_APPLICABLES`, `EXIGENCES_DONNEES_PEREQUATION`, `usp_pi`, `usp_noyau`, `usp_objectif`, `usp_ajuster`, `usp_parametre`, `usp_parametre_standard`, `usp_credibilite`, `usp_bareme_segment`, `mw_ajuster`, `mw_msep`, `mw_parametre`, `engine_valider_declarations`, `.engine_etat_perequation`.
- **Changés dans mon périmètre** : `run_engine`, `.run_engine_mw`, `engine_valider_donnees`, `engine_valider_serie_retenue`, `mw_valider_triangle` (formes admises des données), `engine_lire_triangle` (en-têtes), `usp_tests` (libellé de H4). Les commentaires d'en-tête de la section D et des exigences de péréquation ont aussi changé.
- **`.tex`** : aucune ligne modifiée dans la spécification lognormale (anciennes l. 4265-4400), dans les formules de Merz-Wüthrich (16454-16700), dans les sources et barèmes (2575-2700) ni dans les anomalies du texte (3100-3209).
- Les PDF et les deux consolidations de la racine n'ont pas changé.

### 1.4 Contrôles chiffrés (*vérifiés*)

Transcription neuve de B(4) à B(6), de D(3) à D(5) (formule de la p. 18 de l'acte de 2016) et de G ; `LC_ALL=C.UTF-8`, B = 99.

| Cas | Nombre | Écart relatif maximal |
|---|---|---|
| II-1, primes brutes et nettes, réassurance non proportionnelle présente ou absente au 30.1.2027 ; II-8, réserve n° 1 | 5 | 3,8e-8 (tolérance des deux optimiseurs) |
| XIV-1, primes et réserve n° 1, « non soumise » et « entièrement » | 4 | 8,0e-8 (même cause) |
| II-5 et XIV-1 « entièrement », réserve n° 2, carré 8 × 8 et trapèze 8 × 6 | 4 | 1,4e-16 |

- **Déclarations** : 16 segments × 3 dates × 3 méthodes × nature des données × réassurance non proportionnelle × couverture qualifiante × 5 états de péréquation, soit 8 640 cas ; écart-type standard et refus conformes partout.
- **Refus** : 4 exercices (B/C(2)(b)), 4 années de développement (D(2)(c)), date du 31.12.2019 : refusés avec le bon renvoi.
- **Formes** : série `ts` annuelle et matrice à une colonne, σ_USP identique à celui du vecteur ; série trimestrielle, périodes différentes, ordre inverse, matrice à deux colonnes : refus.

---

## 2. Constats de version

### G-1 — En réserve, l'application ne dit pas avant le calcul que les montants doivent être nets de réassurance

- **Nature** : décision à reconfirmer. **Importance** : normale.
- **Objet** : D-174 ; `app.R`, l. 1245-1267 (aide de saisie).
- **Constat et preuve**
  - Le règlement exige des données « ajustées pour tenir compte des montants recouvrables au titre des contrats de réassurance » : C(2)(c), p. 274, et D(2)(f), p. 276 (*vérifié*, en image).
  - Pour les primes, l'application pose la question (brutes ou nettes). Pour les deux méthodes de réserve, elle ne pose rien et l'aide n'en dit rien (*vérifié* : `app.R` ne parle de données nettes que dans le panneau des primes, l. 823-847).
  - Après le calcul, l'exigence se lit dans le tableau « Paramètre standard remplacé ». Sa première ligne, « Nature des donnees (exigence de la methode) », vaut « nettes : ajustees de la reassurance », alors que l'utilisateur n'a rien déclaré (exécuté).
  - Mesure sur un jeu construit (II-1, T = 8, réserve n° 1 ; l'excédent est simulé grossièrement, provision réduite de 5 % et montant final plafonné à 105 % de la provision brute) :

| Données saisies | σ_USP | Message sur la réassurance |
|---|---|---|
| brutes, à tort | 0,0933 | aucun |
| nettes d'une réassurance en excédent | 0,0731 | — |
| nettes d'une quote-part de 30 % | 0,0933 | — |

  - L'aide n'est pas fausse : elle se tait. La relecture du 30/12 l'avait classé mineur pour cette raison. Je le soumets parce que l'erreur me paraît facile à commettre (*hypothèse* : les triangles existent d'abord en brut) et qu'elle change σ_USP sans avertissement.
- **Ce que cela change** : un utilisateur peut calculer un paramètre de réserve sur des données que le règlement exclut. Ici l'erreur est prudente ; elle ne l'est pas forcément toujours (*hypothèse*, non mesurée).
- **Solutions**
  1. **Compléter l'aide** par une phrase pour chaque méthode de réserve (texte ci-dessous). `app.R` et un test d'affichage ; aucun résultat ne change ; relecture par `app-review`.
  2. **La même, et rappeler aussi pour les primes** les dépenses de gestion et les sinistres catastrophiques (B(2)(e) et (f)). Coût identique, aide plus longue.
  3. **Exiger une déclaration en réserve aussi.** Protection plus forte, mais des appels aujourd'hui valables seraient refusés : cela touche le numéro de version.
  4. **Maintenir** : le document porte l'exigence, et le tableau des résultats la rappelle.
- **Avis du relecteur** : solution 1.

**Texte proposé** (sans accents, comme le panneau ; `app-review` juge la longueur, une autre consultation relit le texte) :

> Réserve n° 1 : « Montants nets de reassurance et de titrisation, selon les contrats en place pour les douze mois a venir, depenses de gestion comprises (annexe XVII, C(2)(c) et (d)). »
>
> Réserve n° 2 : la même phrase, avec « (annexe XVII, D(2)(f) et (g)) ».

### G-2 — Péréquation en réserve n° 2 : la limite connue n'est pas dans le document remis

- **Nature** : décision à reconfirmer. **Importance** : normale.
- **Objet** : D-110 ; ADR 0024, « Limites connues » ; `.tex`, l. 2955-2982.
- **Constat et preuve**
  - L'ADR écrit depuis le 31/12 : « la forme sous laquelle les effets du système entrent dans le triangle n'est pas examinée. Les répartir par année de développement peut contredire D(2)(h) ».
  - Le document demande, pour les trois méthodes, des « montants […] pris après effets du système de péréquation ». Il ne signale pas cette réserve (*vérifié* : aucune mention de D(2)(h) dans `sec:segments`).
  - La réserve est fondée sur le texte (*vérifié*) :
    - D(1) demande des « montants de paiements cumulés relatifs aux sinistres », par année d'accident **et par année de développement des paiements** ; à la lettre, un flux de péréquation n'est pas un paiement de sinistre (*lecture*) ;
    - D(2) énumère les ajustements à faire : réassurance (f), dépenses (g) ; la péréquation n'y est pas ;
    - D(2)(h)(ii) à (iv) demande des incréments indépendants, une espérance et une variance proportionnelles au cumul précédent ; un règlement versé en une fois peut les mettre en défaut (*hypothèse*, non mesurée) ;
    - la directive rattache le mécanisme à une « période annuelle » (art. 109 bis, § 5, a)), ce qui aide à choisir l'année d'accident, mais aucun texte ne dit comment répartir par année de développement.
- **Ce que cela change** : aucun nombre. Une entreprise qui suit le document applique l'exigence sans savoir qu'elle peut mettre son triangle en défaut avec D(2)(h). L'ADR n'est pas le document remis. Population concernée non établie.
- **Solutions**
  1. **Ajouter deux phrases au `.tex`.** Aucun code. À joindre au prochain passage de `docwriter`.
  2. **Refuser la réserve n° 2 pour une activité entièrement soumise.** Protection maximale, mais un σ_USP visé le 25/12 (0,0271779) redevient un refus : nouveau visa, et changement de résultat.
  3. **Maintenir** : la limite reste dans l'ADR seul.
- **Avis du relecteur** : solution 1. Rédaction possible, après « rester mêlé. » (l. 2970), à faire relire par `actuary` : « En réserve n° 2, D(1) demande des paiements relatifs aux sinistres, par année d'accident et par année de développement ; aucun texte ne dit comment y répartir les effets du système, et cette répartition peut être incompatible avec les hypothèses de D(2)(h). L'outil n'a pas examiné ce point : il revient à l'entreprise de justifier la répartition retenue (article 219, paragraphe 1, point e) ii)). »

### G-3 — La date de consultation des sources ne couvre pas le règlement délégué lui-même

- **Nature** : décision à reconfirmer. **Importance** : normale.
- **Objet** : D-116 ; `docs/latex/CONVENTIONS.md`, l. 200 (E11) ; `.tex`, l. 2771-2772 et notice du règlement délégué à la bibliographie.
- **Constat et preuve** (*vérifié*)
  - Selon E11, une source entre dans la liste « quand le document en constate l'état à une date ». La liste comprend six sources, dont le règlement d'exécution 2015/2013, mais **pas le règlement délégué (UE) 2015/35**, exclu parce que ses consolidations sont citées par leur propre date.
  - Or le document affirme aussi que « l'outil ne connaît aucun acte postérieur au règlement délégué (UE) 2026/269 ». C'est un constat d'état, et rien ne le date.
  - Pour 2015/2013, la même phrase (« ne connaît ni acte qui modifie… ») a justifié l'ancrage : « n'est datée nulle part ; l'entrée ancrée lui donnera sa date » (dossier C1, `regulatory-1`, § 2). Le raisonnement vaut à plus forte raison pour le texte dont dépend tout le calcul : la table des textes applicables n'a pas de borne supérieure.
  - La veille réglementaire couvre bien ce règlement avant toute étiquette. Le contrôle est donc fait ; c'est sa date qui manque dans le document.
  - État ce jour (Office des publications, SPARQL, 18 h 04 UTC) : aucun acte modificatif après 2026/269 ; dernière consolidation, celle du 30.1.2027 ; aucun rectificatif nouveau.
- **Ce que cela change** : aucun nombre. Un lecteur de l'ACPR ne peut pas savoir à quelle date l'absence d'acte postérieur a été vérifiée, sauf à la supposer égale à la date du document.
- **Solutions**
  1. **Ajouter le règlement délégué à la liste d'E11** (actes modificatifs, rectificatifs, consolidations postérieurs à ceux cités) et ancrer sa notice au premier déplacement de la date, comme pour 2015/2013. Une ligne maintenant, une incise au gel ; la requête est déjà faite par la veille.
  2. **Dater seulement la phrase du document** par la macro, sans toucher à E11. Moins sûr : la règle ne dirait pas de consulter la source.
  3. **Maintenir** : la veille suffit, et le relevé est dans la PR.
- **Avis du relecteur** : solution 1. Incise possible : « (aucun acte modificatif postérieur au règlement délégué (UE) 2026/269 selon l'Office des publications, le \dateconsultation{}) ». Ne pas l'ancrer avant le premier déplacement : la date vaut encore le 25/11/2026.

---

## 3. Défauts mineurs

1. `doc_tests_usp.tex:5161-5162` : « sans ancrage dans le texte » est inexact pour l'année de développement sautée. Le même paragraphe rattache une colonne vide intercalée à D(1) et D(4)(c), et D(2)(c) demande des années consécutives.
2. `doc_tests_usp.tex:2968-2970` : l'exercice « mêlé » de la réserve n° 1 est décrit, mais le document ne dit pas s'il satisfait la première exigence. À la lettre (« relèvent toutes de ce régime »), il ne la satisfait pas.
3. `R/engine.R:9296` et `doc_tests_usp.tex:5131-5136` : des en-têtes 3, 6, 9… (mois) sont admis sans message (exécuté), alors qu'une série trimestrielle est refusée au nom de l'année exigée. L'indexation annuelle du triangle reste une exigence non vérifiable, déclarée comme telle (l. 6843-6845).
4. `CONVENTIONS.md`, E11 : le délai de consolidation de la base LEGI (jusqu'à trois jours ouvrés après le Journal officiel), relevé en C1, n'y est pas repris. Un décret de la veille du gel échapperait aux six conditions.
5. `docs/exigences.md:120` : la liste des déclarations « dont dépend le paramètre standard » omet la nature des données (brutes ou nettes), obligatoire en primes, sans présélection, et qui désigne le paramètre remplacé.
6. `doc_tests_usp.tex:2892-2896` : les trois raisons de la lecture « entièrement soumise » ne reprennent pas le lien le plus direct, écrit dans l'ADR 0024 (E3) : l'art. 149(5) renvoie à l'art. 104(7) de la directive, qui exige des « méthodes standardisées ».

---

## 4. Questions pour un autre relecteur

- **`actuary`** (G-2) : la phrase proposée sur D(2)(h) est-elle juste statistiquement ? L'hypothèse d'origine est la sienne (25/12/2026).
- **`actuary`** (G-1) : des données brutes en réserve donnent-elles toujours un σ_USP plus élevé ? Je n'ai mesuré qu'un jeu construit.
- **`app-review`** (G-1) : longueur de l'aide avec la phrase ajoutée, pour les séries et pour le triangle.
- **`architect`** (G-3) : forme de l'ajout à E11, et effet sur #678.

---

## 5. Matrice de conformité moteur ↔ règlement

Tête `f6c08ce5`, md5 du moteur `628769146d46e15757a2a46365c1a0d4`. Numéros de ligne à cette tête.

### 5.1 Ce qui a changé

| Texte | Moteur ou application | `.tex` | Verdict |
|---|---|---|---|
| C(1)(a) et (b), p. 274, à la saisie | `app.R`, l. 1257-1265 | 4293-4310, 6822-6826 | **conforme** (l'écart G-1 du 26/12 est soldé) |
| B(1)(a), p. 272, à la saisie | `app.R`, l. 1257-1261 | 4340-4368 | **interprétation** déclarée à l'écran, identique au document |
| C(2)(c), (d) ; D(2)(f), (g), à la saisie | rien avant le calcul ; tableau du paramètre standard après | 6826, 6829 | exigences **conformes** au document ; absence à l'écran : **G-1** |
| B(2)(g)(iv), C(2)(e)(iv) | libellé de H4 (`R/engine.R`, l. 6765) | 13759-13785 | **conforme** (l'écart G-4 du 26/12 est soldé) |
| B/C(2)(b), B/C(3)(c) et (d) : une valeur annuelle | refus d'une série `ts` non annuelle (l. 13291) | 5211-5222 | **conforme** ; lecture de `ts` propre à l'outil |
| Même rang, même exercice | refus de périodes différentes ou d'ordre contraire aux dates | 5211-5222 | **conforme** (B/C(3)(c) et (d) indexent x_t et y_t par le même t) |
| B/C(4) à (6), toutes formes admises | σ_USP identique à celui du vecteur | 5211-5222 | **conforme** |
| D(1), D(2)(b) et (c), en-têtes du triangle | `.entetes_developpement()`, `.motif_colonne_annees()`, `.motif_colonne_en_plus()` | 5128-5175 | **précaution de l'outil**, déclarée ; ne refuse aucun triangle conforme sans donner le remède. Mineurs 1 et 3 |
| D(2)(e), trapèze transposé | refus | 5174-5175 | **conforme** |
| D(4) et D(5) quand I > J | convention (B), inchangée ; en-tête complété de S_(I−i) (l. 14457) | 17198-17223 | **interprétation** déclarée ; les trois termes indéfinis sont exacts |
| D(5)(d)(ii), première ligne | inchangé | 7262-7277 | **conforme** : la colonne J−2 du carré relève bien de la première ligne |
| Art. 149(3)-(5), motivation de la lecture | aucun code | 2889-2908 | **interprétation** déclarée, citations exactes, objection écrite (G-2 du 26/12 soldé) |
| B(2)(a), C(2)(a), D(2)(a) ; art. 19, § 2, b) ; art. 219, § 1, a), appliqués à la péréquation | commentaire l. 845-850 ; constante inchangée | 2955-2982 | renvois **conformes** ; règle stricte déclarée comme celle de l'outil |
| D(1), D(2)(h), effets de la péréquation dans le triangle | non vérifié | silence | non examiné : **G-2** |
| Art. 117(3) et 219(1)(e)(ii), description de la couverture | `reassurance_np`, inchangé | 2813-2820 | **conforme** ; citation exacte |
| Volumes prédéterminés, C(1)(a) et (b) | sans effet sur C(4) à C(6) | 4257-4262, 4293-4318 | **conforme** ; déduction déclarée |
| Art. 101, 104, 109 bis et 110 de la directive | citations | 22951-22955 | **conforme** : identiques dans les deux consolidations (comparées ce jour) |
| 2015/498, art. 6, a) | citation | 2896-2900, 23021-23022 | **conforme** |
| R. 352-5 (V) | citation | 2900-2901, 23102-23115 | **conforme au relevé du 27/12**, non relu |
| Date de l'état du règlement délégué | table sans borne supérieure | 2771-2772 | exact ce jour ; non daté : **G-3** |

### 5.2 Ce qui est repris du 26/12, code identique (§ 1.3)

| Texte | Verdict | Contrôle de ce jour |
|---|---|---|
| Annexes II et XIV, 32 écarts-types | **conforme** | 8 640 déclarations ; annexes identiques entre consolidations |
| Art. 117(3), 148(3), facteur de réassurance non proportionnelle, deux textes | **conforme** | p. 25 et 29 de 2026/269 en image ; 4 calculs |
| Art. 117(4)-(5), 148(4)-(5), couverture qualifiante | refus : **interprétation** déclarée | p. 25, 26, 29 et 30 en image ; refus exécuté |
| Art. 117(3), « pour ce segment précis » | **interprétation** déclarée | texte relu |
| Art. 149(3)-(4), 2015/2013, art. 1er | **conforme** : 2,7 % et 5 % | acte relu ; calcul refait |
| Art. 149(5) rattaché à l'art. 218(1)(c) | **interprétation** déclarée | texte relu |
| Activité soumise en partie (σ′) | refus : choix de périmètre déclaré | refus exécuté |
| Art. 149(2), bornes | **conforme** : non appliquées à σ_USP | texte relu |
| Art. 218 à 220 | **conforme** ; hors périmètre déclaré pour a) iii), b), c) iii) et d) | identiques entre consolidations |
| B(1) à B(6), C(1) à C(6) | **conforme** ; C(4)(e), anomalie déclarée | p. 272 à 276 en image ; 9 calculs |
| B(2)(c) et (d), rétablis par 2016/467 | **conforme** | p. 18 en image ; inversion de 2015 vue p. 272 |
| D(1) à D(5), MSEP de 2016/467 | **conforme** | p. 276 à 278 et p. 18 en image ; 4 calculs |
| D(5)(d)(ii), borne imprimée I − i − 1 | **conforme**, lecture I − j − 1 déclarée | vu p. 278 |
| D(4), réserve ≤ 0 et triangle totalement dégénéré | **interprétation** déclarée | texte du document relu ; refus non réexécutés |
| G(1), G(2), G(3) | **conforme** | barèmes relus ; employés dans la transcription |
| Référence de lecture selon la date ; 2026/269, art. 2 | **conforme** | annexe XVII : une seule différence, le « v » isolé de 2027 |

**Où cette matrice s'écarte de celle du 26/12** : les écarts G-1 et G-4 sont soldés, la motivation de l'art. 149(5) est complétée, la veille couvre la directive (G-3). Les sept défauts mineurs d'alors sont corrigés. Trois lignes nouvelles renvoient à un constat.

---

## 6. Retour

- **Statut** : `complet` pour les 11 décisions et la matrice ; réserves de lecture au § 1.1.
- **Preuves** : pages du JOUE citées ; scripts hors dépôt, `/tmp/claude-0/s/250433500012/scratchpad/regulatory-2/` (`compare.R`, `m2.R`, `m3.R`, `m4.R`, `cons.py`, `dir.py`, `q.rq`). Aucune écriture dans le dépôt.
- **Informations manquantes** : art. R. 352-5 non relu sur Légifrance ; orientations de l'AEAPP sur l'art. 149 non cherchées ; existence d'une entreprise concernée par la péréquation non établie.
- **Point levé** : les rectificatifs du 14/7/2026 et du 16/6/2026 (R(14) de 2015/35, R(03) de 2016/467, R(04) de 2019/981, R(03) de 2026/269) n'existent pas en français (Office des publications). Leur contenu n'a pas été lu.
- **Décisions non résolues** : G-1 à G-3, au mainteneur.
- **Critères déclenchés** : aucun changement de σ_USP, de p-value ni de verdict ; aucun désaccord entre agents. Tri selon l'ADR 0018, si un constat sortait de la branche : G-1, G-2 et G-3, « aucun » (rien n'est faux).
- **Issues** : aucune proposée ; les trois constats se décident en séance.
