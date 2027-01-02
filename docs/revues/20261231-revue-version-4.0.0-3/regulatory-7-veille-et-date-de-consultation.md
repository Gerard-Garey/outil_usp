*Rédigé par l'agent regulatory (IA), le 01/01/2027.*

# Veille réglementaire du 01/01/2027 et `\dateconsultation`

**Conclusions**
- **Aucun fait nouveau.** Toutes les sources ont été lues aujourd'hui, de 15:32 à 16:29 UTC. Légifrance est inaccessible (HTTP 403) ; la base LEGI l'a remplacée, aux six conditions d'E11.
- **`\dateconsultation` peut passer au 1er janvier 2027.** Les sept mentions ancrées restent vraies aujourd'hui.
- **Trois entrées de `sec:biblio` sont à changer en même temps** : les deux ancrages de #757, et l'entrée du code des assurances, dont « (Légifrance) » deviendrait faux.
- **Un constat hors périmètre** : la consolidation du 14.11.2024 versée à la racine est tronquée à l'annexe XXII, sans effet sur l'outil (§ 3).

## 1. Tableau de veille, prêt à publier

**Veille réglementaire du 01/01/2027**, de 15:32 à 16:29 UTC, jour du PDF de fin de branche et du gel de la version 4.1.0. **Aucun fait nouveau ; Légifrance non consultable, base LEGI lue à la place aux six conditions d'E11.**

SPARQL = `https://publications.europa.eu/webapi/rdf/sparql`, HTTP 200 pour les relevés cités. Le graphe porte des règlements datés jusqu'au 30/12/2026.

| Source | Requête, heure UTC, code | Relevé | Verdict |
|---|---|---|---|
| Règlement délégué (UE) 2015/35 | SPARQL : actes modificatifs et consolidations 15:42:51-52, rectificatifs 15:42:53 et 15:44:10. Consolidations téléchargées de l'Office des publications, 15:48:54-56, HTTP 200 | 13 actes modificatifs, le dernier étant 2026/269. 14 rectificatifs, le dernier étant R(14) du 14/07/2026 (roumain et slovène) ; dernier en français : R(12) du 28/04/2022. 12 consolidations, la dernière étant celle du 30.1.2027. Le fichier servi pour celle-ci est identique à celui du dépôt (SHA-256 `09ed8907a2a97cde8070600bfa28d4dfda271135f062d21d84ef70db39565241`) | inchangé |
| Rectificatifs de ses 13 actes modificatifs | SPARQL, par lien 15:42:53 et par numéro CELEX 15:46:37 à 15:47:07 | 16 rectificatifs. Derniers : 2016/467 R(03), 2018/1221 R(02) et 2019/981 R(04), du 14/07/2026 (slovène) ; 2026/269 R(03) du 16/06/2026 (allemand). Aucun rectificatif en français de 2016/467 ni de 2026/269 | inchangé |
| Directive 2009/138/CE, art. 101, 104, 109 bis et 110 | SPARQL 15:42:51-53 et 15:44:13. Consolidations du 17.1.2025 et du 30.1.2027 téléchargées 15:48:52-53, HTTP 200 (SHA-256 `cbacf9e2…`, `cb349b28…`) | Dernier acte modificatif 2025/2. Dernier rectificatif R(15) du 22/07/2026 (suédois). Dernière consolidation : 30.1.2027. Les quatre articles, comparés aujourd'hui entre les deux consolidations, sont identiques | inchangé |
| Règlement d'exécution (UE) 2015/498 | SPARQL 15:42:51-53, 15:45:46 et 15:47:10. Texte 15:48:51, HTTP 200, SHA-256 `048277ce834c63510d8d0fef7ffe0014edf3398bc217089cacb3245f174528df` | Ni acte modificatif, ni rectificatif, ni consolidation ; en vigueur. Les mêmes requêtes retrouvent les 13 actes modificatifs de 2015/35 | inchangé |
| Règlement d'exécution (UE) 2015/2013 | SPARQL 15:42:51-53, 15:46:35 et 15:47:12. Texte 15:48:50, HTTP 200, SHA-256 `f77b7b5d93d33966917a865344c9d8ca65edd672ecbad63abfcf7174874e3488` | Ni acte modificatif, ni rectificatif, ni consolidation ; en vigueur depuis le 2.12.2015. Article premier relu : 2,7 % et 5 % | inchangé |
| Orientations EIOPA-BoS-25/249 | `https://www.eiopa.europa.eu/publications/final-report-revised-guidelines-undertaking-specific-parameters_en`, 15:32:37, HTTP 200, md5 `410c3a73d2170c54e27d13cbddb4ed24` | « Last updated on: 8 September 2026 » ; « Until then, the Guidelines issued in 2015 are applicable. » Traductions non datées, dites « AI induced translations ». **Aucune date d'application** | inchangé |
| Question 2580 de l'AEAPP | `https://www.eiopa.europa.eu/qa-regulation/questions-and-answers-database/2580_en`, HTTP 429 à 15:32:38 et 15:43:51, puis HTTP 200 à 15:44:09, md5 `852e7db169a89c8485818cf708b4da62` | Statut « Final », soumise le 13 Feb 2023. Réponse au point 1 : mêmes mots que la citation du document | inchangé |
| Avis de conformité de l'ACPR, page | `https://acpr.banque-france.fr/fr/publications-et-statistiques/publications/mise-en-oeuvre-des-orientations-de-lautorite-europeenne-des-assurances-et-pensions-professionnelles-1`, HTTP 403 à 15:32:39, puis HTTP 200 à 15:43:51, md5 `64fb2930715548ac637755a06d154fe8` | « Mise à jour le 12 Novembre 2026 » ; déclaration de conformité, sans date d'application | inchangé |
| Avis de conformité de l'ACPR, PDF | `https://acpr.banque-france.fr/system/files/2026-11/20261110_avis_conformit%C3%A9_GLs_Specific_Parameters.pdf`, HTTP 403 à 15:32:39, puis HTTP 200 à 15:43:52 | 233 331 octets, md5 `c28d2311edd7d995f44bc8da77a77e6e` : même fichier qu'aux veilles précédentes ; relu | inchangé |
| Code des assurances, art. R. 352-5 et R. 356-19, Légifrance | Pages `LEGIARTI000030564441` et `LEGIARTI000036332133`, 15:32:40 et 16:29:28-29 | **Non consultable : HTTP 403**, quatre essais sur quatre | substitut ci-dessous |
| Mêmes articles, base LEGI (`https://echanges.dila.gouv.fr/OPENDATA/LEGI/`) | Liste 15:32:41, relue vers 16:29. Stock du 08/11/2026 : 1 260 809 118 octets, md5 `0124366ee7ca00898a50844fa0af06be`. 57 incréments, HTTP 200, de 15:42:51 à 16:05:41 | Les deux articles sont lus dans le stock, `VIGUEUR`, depuis le 2016-01-01 et le 2017-12-31, fin 2999-01-01, sans version à venir. Incréments du 08/11 au 31/12/2026, au moins un par jour : aucune occurrence, et aucun article R. 352-x ou R. 356-x du code touché | inchangé |

Contrôles ajoutés à la veille :
- **Journal officiel français.** La base LEGI peut avoir jusqu'à trois jours ouvrés de retard sur le JO. J'ai donc lu les 15 archives de la base JORF du 24/12/2026 au 01/01/2027 00:25. Aucun texte ne cite R. 352-5 ni R. 356-19. Les occurrences de « 352-5 » visent toutes un article L. 352-5.
- **Actes récents fondés sur la directive.** Les actes de 2026 relevés depuis le 1er mars (2026/911, 2026/1094, 2026/2041, 2026/2625, 2026/2736) ne modifient, d'après leur titre et leurs liens dans SPARQL, aucun texte suivi.

## 2. `\dateconsultation`

**Elle peut passer à `1~janvier 2027`.** Chaque source de la liste d'E11 a été consultée ce jour, et le code des assurances remplit les six conditions.

Deux conditions à respecter :
- **Motif du déplacement** : E11 ne l'admet qu'au gel ou avant la remise. Si le gel est reporté, la question se repose.
- **Forme** : écrire `1~janvier 2027`, sans `\textsuperscript{er}`, comme `\datedoc`. D'après `tests/controle_doc_nd.R` (l. 312), le motif d'E11 s'arrête à la première accolade fermante : avec l'exposant, la fin de la date sortirait de l'exception. Lu, non exécuté.

### 2.1 Mentions ancrées (numéros de ligne à `a0659b04`)

| Ligne | Mention | Vraie le 01/01/2027 ? |
|---|---|---|
| 11661 | Introduction de la partie III : traductions présentées comme produites par IA, non datées ; orientations de 2015 applicables jusqu'à l'échéance ; « à la même date », avis de l'ACPR sans date d'application | oui |
| 23188 | 2015/498 : ni version consolidée ni acte modificatif | oui |
| 23239 | Page de l'AEAPP consultée | oui |
| 23245 | Date de publication des traductions non établie | oui |
| 23259 | Page et PDF de l'ACPR consultés ; mise à jour affichée du 12.11.2026 | oui, les deux ont été ouverts |
| 23270 | Question 2580 consultée | oui |
| 23281-23282 | Code des assurances : « Versions en vigueur au `\dateconsultation{}` (Légifrance). » | le fond oui, **« (Légifrance) » non** : à remplacer |

Les mentions ancrées passent de sept à neuf. Deux phrases non datées trouveront leur date dans ces entrées :
- l. 2794 : « aucun acte postérieur au règlement délégué (UE) 2026/269 » ;
- l. 2973 : « ni acte qui modifie le règlement d'exécution (UE) 2015/2013 ».

### 2.2 Textes proposés

**(a) Préambule, l. 53**
```latex
\newcommand{\dateconsultation}{1~janvier 2027}
```

**(b) Entrée du règlement délégué (UE) 2015/35 (#757)**, dans la parenthèse, après « version consolidée du 30.1.2027 à partir de cette date » :
```latex
~; section~\ref{sec:segments}~; selon l'Office des publications, le \dateconsultation{}, ni acte
modificatif postérieur au règlement délégué (UE)~2026/269, ni version consolidée postérieure à celle
du 30.1.2027, ni rectificatif en français de ce règlement postérieur à celui du 28.4.2022, intégré
aux deux versions consolidées).
```
- **Étayé par** les requêtes SPARQL de 15:42:51 à 15:44:10, les langues de chaque rectificatif (16:13:38) et l'en-tête des deux consolidations, qui liste « C5 Rectificatif, JO L 125 du 28.4.2022, p. 5 (2015/35) ».
- **À ne pas écrire** : « ni rectificatif postérieur » sans préciser la langue. Ce serait faux, à cause de R(14) du 14/07/2026.

**(c) Entrée du règlement d'exécution (UE) 2015/2013 (#757)**, après « L~295 du 12.11.2015, p.~9 » (l. 23204) :
```latex
 (ni version consolidée ni acte modificatif selon l'Office des publications, le \dateconsultation{}).
```
- **Étayé par** les requêtes SPARQL de 15:42:51 à 15:47:12 et le texte relu (SHA-256 `f77b7b5d…`). Même formule que l'entrée 2015/498.

**(d) Code des assurances (l. 23281-23282)**, exigé par E11, condition (6) :
```latex
Versions en vigueur selon la base LEGI de la Direction de l'information légale et administrative,
consultée le \dateconsultation{}.
```
- « Relus sur Légifrance (LEGIARTI…) », en fin d'entrée, reste vrai : c'est la lecture du 25/11/2026. Ne pas le changer.

Ces textes sont dictés : `docwriter` les pose, puis une autre consultation de `regulatory` les relit dans leur contexte.

### 2.3 À consigner dans `docs/suivi-documentation/IV.md`

> **Consultation des sources d'E11 du 01/01/2027** (gel de la version 4.1.0, #678 ; Refs #757), séance unique de 15:32 à 16:29 UTC, par `regulatory` en session cloud. `\dateconsultation` : « 25~novembre 2026 » → « 1~janvier 2027 ».
> - Règlement délégué (UE) 2015/35 : 13 actes modificatifs (dernier : 2026/269), 14 rectificatifs (dernier : R(14) du 14/07/2026, roumain et slovène ; dernier en français : R(12) du 28/04/2022), 12 consolidations (dernière : 30.1.2027, SHA-256 `09ed8907…`, identique au fichier du dépôt).
> - Règlements d'exécution (UE) 2015/498 et 2015/2013 : ni acte modificatif, ni rectificatif, ni consolidation (SHA-256 `048277ce…` et `f77b7b5d…`) ; témoin : les mêmes requêtes rendent les 13 actes modificatifs de 2015/35.
> - AEAPP : page mise à jour le 8 septembre 2026, orientations de 2015 toujours applicables, aucune date d'application. Question 2580 : « Final », réponse 1 aux mêmes mots.
> - ACPR : page (HTTP 200, mise à jour du 12/11/2026) et PDF (md5 `c28d2311edd7d995f44bc8da77a77e6e`), après un premier refus HTTP 403.
> - Code des assurances : Légifrance HTTP 403 ; base LEGI. Base : stock `Freemium_legi_global_20261108-140000` (md5 `0124366ee7ca00898a50844fa0af06be`, 5 881 106 entrées). Incréments : 57, de `LEGI_20261108-210452` à `LEGI_20261231-234256` (229 378 entrées, 8 992 articles du code), au moins un par jour, le dernier publié étant celui de la veille. Motif : `LEGIARTI000030564441`, `LEGIARTI000036332133`, `LEGIARTI000030582072`, et `NUM` égal à `R352-5` ou `R356-19` dans `LEGITEXT000006073984`, listes de suppression comprises : aucune occurrence. Contrôle positif : le même motif trouve les deux articles et l'ancienne version de R. 356-19 dans le stock. Complément : 15 archives JORF du 24/12/2026 au 01/01/2027, sans occurrence.
> - Entrées : règlement délégué et 2015/2013 ancrées (#757) ; code des assurances, « (Légifrance) » remplacé par la base LEGI. Mentions ancrées : neuf.

**E11 à mettre à jour** après ce déplacement : la phrase « Les entrées du règlement 2015/2013 et du règlement délégué s'ancrent au premier déplacement de la date, pas avant (actes hors de la consultation du 25/11/2026) » devient sans objet.

## 3. Constat hors périmètre : consolidation du 14.11.2024 tronquée dans le dépôt

- **Constat.** `/home/user/outil_usp/TEXTE consolidé_ 32015R0035 — FR — 14.11.2024.xhtml` fait 10 041 273 octets, contre 45 740 465 pour le fichier de l'Office des publications. Il s'arrête dans l'annexe XXII ; la fin de cette annexe et les annexes XXIII à XXVI manquent.
- **Preuve.** Après extraction, les 32 675 blocs du fichier (texte et 233 images) sont identiques aux premiers blocs du fichier officiel, qui en compte 282 568. Le fichier du dépôt date du commit `1af25bad` (22/09/2026).
- **Effet.** Aucun sur le périmètre : les articles et les annexes I à XXI, dont II, XIV et XVII, sont complets et conformes.
- **Critère de l'ADR 0018** : aucun. Remplacer le fichier, ou noter la troncature, est au choix de la session.

## 4. Limites

- **Légifrance n'a pas été lu directement.** L'état du code repose sur la base LEGI, comme E11 l'admet.
- **Échecs SPARQL.** Une première série de requêtes (15:32 à 15:41) a expiré sur la directive (HTTP 504, puis délai dépassé). Une requête groupée sur les rectificatifs a été refusée trois fois (HTTP 403). Les relevés cités viennent des requêtes suivantes, plus courtes, toutes en HTTP 200.
- **Stock LEGI** : téléchargé en trois segments, réassemblé à la taille annoncée par le serveur et lu jusqu'au bout. Je l'ai supprimé après lecture, sauf les trois fichiers d'articles.
- **Prochaine échéance** : veille du 30.1.2027. Le code des assurances sera à surveiller, la directive 2025/2 étant à transposer ; je n'ai pas vérifié sa date limite aujourd'hui.

Je n'ai rien écrit dans le dépôt ni sur GitHub. Scripts : `/tmp/claude-0/s/250433500012/scratchpad/veille/scripts/`. Pages et sorties : `/tmp/claude-0/s/250433500012/scratchpad/veille/pages/`, dont `legi.log` (md5 de chaque incrément), `legi_scan.txt`, `sp2.txt` et `sp3.txt`. Ces dossiers sont temporaires : si le relevé doit être versé dans `docs/revues/`, les y copier avant la fin de la session.
