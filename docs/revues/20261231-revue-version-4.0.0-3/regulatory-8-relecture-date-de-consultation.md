*Rédigé par l'agent regulatory (IA), le 01/01/2027.*

# Relecture de `4ef459c7` : date de consultation au 1er janvier 2027

**Verdict : conforme, aucune réserve.** Aucune phrase fausse, trompeuse ou contradictoire ; aucune reprise à demander, aucune issue à proposer. Je n'ai rien écrit dans le dépôt.

## 1. Ce que j'ai refait

Les requêtes SPARQL de l'Office des publications, relancées de 16:53:25 à 16:53:37 UTC, ont toutes répondu HTTP 200.

| Objet | Résultat | Accord avec le relevé |
|---|---|---|
| Actes modificatifs de 2015/35 | 13, le dernier étant 2026/269. Aucun autre lien de modification parmi les actes datés d'après le 1.10.2025 | oui |
| Consolidations de 2015/35 | 12, la dernière étant celle du 30.1.2027 | oui |
| Rectificatifs de 2015/35 | 14. R(06) du 1.8.2018 et R(11) du 6.1.2022 existent en français et dans d'autres langues. **R(12) du 28.4.2022 n'existe qu'en français.** R(13) du 30.6.2022 : maltais seul. R(14) du 14.7.2026 : roumain et slovène | oui |
| 2015/2013 et 2015/498 | Ni acte modificatif, ni consolidation, ni rectificatif. Pour 2015/2013, les seuls actes liés ne font que le citer | oui |

Autres contrôles :
- **En-tête des deux consolidations du dépôt** : « C5 Rectificatif, JO L 125 du 28.4.2022, p. 5 (2015/35) » y figure. Des marques C5 sont aussi posées dans le corps des deux textes. SHA-256 du fichier du 30.1.2027 : `09ed8907…`, comme au relevé.
- **AEAPP** : page des orientations et question 2580 en HTTP 200, md5 identiques au relevé (`410c3a73…`, `852e7db1…`). J'y ai relu « Last updated on: 8 September 2026 », « Until then, the Guidelines issued in 2015 are applicable », le statut « Final » et la réponse au point 1.
- **Base LEGI** : la liste en ligne donne toujours 57 incréments depuis le stock, le dernier étant `LEGI_20261231-234256`. Dans `legi_scan.txt`, les totaux sont bien 57, 229 378 et 8 992, les 54 jours du 08/11 au 31/12 sont tous couverts, et il n'y a aucune occurrence.
- **Légifrance** : HTTP 403 pour moi aussi, ce qui confirme le motif du recours à la base LEGI.
- **`tests/controle_doc_nd.R`** : 0 occurrence de la liste A, 0 fiche en violation. L'exception E11 couvre donc la nouvelle date.

**Non refait :**
- La page et le PDF de l'ACPR m'ont répondu HTTP 403. Pour ces deux sources, je m'appuie sur le relevé (HTTP 200 à 15:43:51 et 15:43:52, PDF au même md5 qu'aux veilles précédentes).
- Je n'ai pas retéléchargé le stock ni les incréments LEGI. J'ai relu les scripts et les sorties versés.

## 2. Verdict par texte

| Texte | Verdict | Motif |
|---|---|---|
| `\dateconsultation`, l. 53 | **conforme** | Chaque source d'E11 a été consultée le même jour et le relevé est consigné dans `IV.md`. |
| Entrée 2015/35, l. 23138-23142 | **conforme** | Les trois négations sont vraies. « En français » est nécessaire, à cause de R(13) et de R(14). « Intégré aux deux versions consolidées » se rapporte sans ambiguïté au rectificatif du 28.4.2022, et c'est vérifié dans les deux fichiers. L'adaptation de `docwriter` (« du règlement délégué (UE) 2015/35 » au lieu de « de ce règlement ») est justifiée : 2026/269 est cité juste avant. |
| Entrée 2015/2013, l. 23209-23210 | **conforme** | Vraie, et de même forme que l'entrée 2015/498. Elle taît l'absence de rectificatif, ce qui ne trompe pas. |
| Code des assurances, l. 23287-23288 | **conforme** | La base lue est nommée, comme l'exige la condition (6) d'E11. « Relus sur Légifrance (LEGIARTI…) », l. 23302, ne contredit rien : cette phrase non datée décrit la lecture antérieure des mêmes versions d'articles. |
| Phrase d'E11 rédigée par `docwriter`, `CONVENTIONS.md`, l. 201 | **conforme** | Chacune des sources de la liste a au moins une mention ancrée. La phrase retirée était bien sans objet. Le critère qui suit reste cohérent : pour 2015/35, c'est l'absence d'acte postérieur qui est datée, non la consolidation citée. |
| `IV.md`, l. 257-264 | **conforme** | Concorde avec le relevé et les mesures versées. « `\dateconsultation` inchangée », à l'entrée précédente, décrit un passage antérieur du même jour : pas de contradiction. |

## 3. Les neuf mentions ancrées

Il y en a bien neuf, et elles sont **toutes vraies** au 01/01/2027.

| Ligne | Mention | Appui |
|---|---|---|
| 11662 | Introduction de la partie III (AEAPP ; « à la même date », avis de l'ACPR) | AEAPP relue ; ACPR d'après le relevé |
| 23139 | 2015/35 | refait |
| 23193 | 2015/498 | refait |
| 23210 | 2015/2013 | refait |
| 23245 | Page de l'AEAPP consultée | relue |
| 23251 | Date de publication des traductions non établie | relue |
| 23265 | Page et PDF de l'ACPR consultés | relevé |
| 23276 | Question 2580 | relue |
| 23288 | Code des assurances, base LEGI | relevé, mesures versées et liste en ligne |

Les phrases non datées des l. 2794 (« aucun acte postérieur au règlement délégué (UE) 2026/269 ») et 2973 (« ni acte qui modifie le règlement d'exécution (UE) 2015/2013 ») concordent avec ces entrées.

## 4. À savoir, sans réserve

- **Typographie.** La macro donne « le 1 janvier 2027 » et non « 1er ». Le motif est consigné dans `IV.md` et `\datedoc` suit la même forme. Critère ADR 0018 : aucun.
- **Gel.** E11 n'admet ce déplacement qu'au gel ou avant la remise. Si une correction du moteur rouvrait la version après la batterie Windows, les phrases resteraient vraies, puisqu'elles sont datées, mais la question du moment du déplacement se reposerait.
- **PDF.** Le dernier PDF versionné (`226da38a`, 31/12/2026) est antérieur à ce commit. Le commit du PDF de fin de branche reste à faire.
