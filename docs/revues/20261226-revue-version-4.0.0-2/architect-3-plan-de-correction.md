*Rédigé par l'agent `architect-approfondi` (IA), le 26/12/2026. Proposition : rien n'est écrit dans le dépôt ni sur GitHub.*

# Plan de correction de la version 4.0.0, seconde revue (proposé)

Tête lue : `5fd6632`, branche `claude/revue-version-4.0.0-2`, PR #688. `R/`, `app.R`, `tests/` et `DESCRIPTION` y sont identiques à `568f802` et à `66502ca` (*vérifié*, `git diff --quiet`).

**En bref**
- 17 corrections retenues ont une issue (#686, #689 à #704), plus le lot des mineurs (#705).
- **Trois branches de cinq issues**, C1 à C3, puis la revue `claude/revue-version-4.0.0-3`. #703 se solde sur la présente branche ; #694 reste hors plan.
- **Aucune issue ne change un résultat** : ni ordre de régénération, ni visa de tableau avant / après.
- Avis principal : **faire l'audit complet du code maintenant, sur la présente branche**, avant les corrections (§ 4 et point 1 du § 6).
- 44 défauts mineurs : 33 à corriger, 11 à écarter (§ 3).

**Numéros relevés dans les exports.** CV-10 est #696 (non #698) ; CV-11, tableaux visés, est #697 (non #703) ; CV-12 est #698 ; CV-16, test de fraîcheur, est #702 ; CV-17 est #703. Les cinq règles utiles aux branches suivantes sont donc #696, #698, #699, #700 et #704. #701 est un script, non une règle.

---

## 1. Couverture

| Constat | Issue | Branche | Dépend de |
|---|---|---|---|
| CV-1 | #689 | C3 | #698, #699 (règles du passage) |
| CV-2 | #686 | C3 | — |
| CV-3 | #690 | C2 | — ; avant l'étiquette |
| CV-4 | aucune : protocole en commentaire de #676 | hors plan | étiquette |
| CV-5 | #691 | C3 | — |
| CV-6 | #692 | C3 | — |
| CV-7 | #693 | C3 | — ; avant le 30.1.2027 |
| CV-8 | #694 | **hors plan** (voir plus bas) | premier commit qui touche `tests/reference/` |
| CV-9 | #695 | C2 | — ; second critère porté à #678 |
| CV-10 | #696 | C1 | — |
| CV-11 | #697 | C2 | commentaires du moteur (même branche, avant) |
| CV-12 | #698 | C1 | — |
| CV-13 | #699 | C1 | — |
| CV-14 | #700 | C1 (règle) ; date déplacée au gel de la revue `-3` | réponse de `regulatory` sur les incréments LEGI |
| CV-15 | #701 | C2 | — ; avant le gel |
| CV-16 | #702 | C2 | commentaires du moteur, puis #697 |
| CV-17 | #703 | **présente branche** (point 2 du § 6) | — |
| CV-18 | #704 | C1 | — |
| Mineurs | #705 | « Refs » en C1 et C2 ; ligne de fermeture en C3 | — |

**Autres issues ouvertes, hors branche de correction**

| Issue | Sort | Quand |
|---|---|---|
| #673 (« Fiches d'agents » obligatoire) | réglage du mainteneur, puis cas négatif | présente branche si le réglage est fait à temps ; sinon C1, qui modifie des fiches |
| #674 (cinq contrôles manuels) | tri par une question ; mesure au navigateur ; reliquat au poste | tri **avant l'audit** ; reliquat à la visite unique du gel |
| #675 (17 notices, deux vitesses) | lecture par le mainteneur, puis `docwriter` | avant la remise |
| #676 (niveau en réserve n° 1) | sa propre branche | première après l'étiquette, avant la remise |
| #677 (calibration) | versement ici ; document en C3 ; validité contrôlée au gel ; **reste ouverte jusque-là** | voir § 5 |
| #678 (gel, batterie, étiquette) | revue `-3`, si elle clôt la version | § 4 |

**Pourquoi #694 reste hors plan**
- Le plan **ne crée pas l'occasion** : aucune issue ne touche `tests/reference/`.
- La créer coûterait plus que le patch des références. Le champ `famille` est dans l'objet comparé, et le tableau de #670 exige l'objet complet `identical()` au moteur `e6381bc` (`tests/tableau_perequation_entiere.R:252` ; `nettoyer()` n'ôte que l'horodatage, la durée et la version de R). Les cas lognormaux de sa partie 3 échoueraient, sauf exception déclarée dans une pièce visée. *Lu, non exécuté.*
- L'empreinte sans commentaires du moteur changerait aussi : rejeu partiel de la calibration #677.
- **Conséquence à connaître** : si #676 ne touche pas les références, l'état remis garde l'ancien libellé dans l'export CSV (point 3 du § 6).

**Dépendances ajoutées** : #688 → C1 → C2 → C3 → revue `-3` → étiquette → #676 ; commentaires du moteur → #697 → #702 ; #698 et #699 → passage de `docwriter` en C3 ; #690, #701, #702 → #678 ; #677 versée → passage de `docwriter` en C3. **Retirée** : #694 → #678 (l'étiquette ne l'attend pas).

---

## 2. Branches

**Règles communes**
- Une branche à la fois, dans l'ordre. Une ligne de fermeture par issue ; #705 en « Refs », cases cochées avec leur SHA avant la sortie du brouillon.
- Tout contrôle ajouté a sa garde contre la comparaison vide et un cas négatif exécuté (Q-79-5).
- `coder` suffit (sonnet, `high`) : aucune tâche ne change un résultat ni un contrat partagé (`routage.md`, § 4.2).
- Annotations d'ADR et `CONTEXT.md` : `architect-approfondi`, Opus `high`. Aucun ADR nouveau, donc pas de Fable d'office.
- Revue finale de chaque branche : `audit` en `high` et `/code-review`, plus les agents indiqués.
- Point d'arrêt commun : si un σ_USP, une p-value ou un verdict bouge, arrêt et question au mainteneur.

### C1 — `claude/regles-de-travail-2` : #696, #704, #698, #699, #700

Premières, parce que C2 et C3 les emploient. Ni `.tex`, ni PDF, ni `docwriter`.

| Ordre | Tâche | Agent | Critères d'acceptation, en plus de l'issue |
|---|---|---|---|
| 1 | #696, portée du visa : skill `verifier-reproductibilite`, `CLAUDE.md` ; ADR 0011 | session ; `architect-approfondi` | les deux passages de la skill (points 1 et 4) disent la même règle ; le cas du test d'interface est écrit (mineurs O m-10, T m-7) |
| 2 | #704, plafond de Fable : `routage.md`, § 5.2 ; ligne de `CLAUDE.md` ; ADR 0013 | session ; `architect-approfondi` | le glossaire « consultation » ne contredit plus le § 5.2 |
| 3 | #698 et #699, règle 9 : deux commits ; `CLAUDE.md`, fiches `docwriter` et `actuary` ; ADR 0010 | session ; `architect-approfondi` | les fiches qui disent « une fois » renvoient aux exceptions ; plafond écrit une seule fois, renvoyé ailleurs |
| 4 | Question à `regulatory` (`medium`) : un incrément LEGI sans occurrence vaut-il consultation ? l'entrée 2015/2013 s'ancre-t-elle à `\dateconsultation` ? | `regulatory` | réponse versée **avant** l'écriture d'E11 |
| 5 | #700 : E11 et ligne `\versiondoc` dans `CONVENTIONS.md`, fiche `docwriter` | session, relue par `audit` | plus aucun « JS2, JS3, S11 » dans ces deux fichiers |
| 6 | Mineur O m-5 (ADR 0023) | `architect-approfondi` | précédent de B4 ajouté |
| 7 | Jumelles régénérées, puis **sonde des fiches, dernier acte** | session | `fiches_jumelles.sh --verifier` à 0 ; sonde de `docwriter`, `actuary`, `actuary-approfondi` |

Circuit : règles du projet, sans circuit type ; `audit` léger. Point d'arrêt : sonde non conforme après 15 minutes.

### C2 — `claude/preuves-et-etiquette` : #697, #702, #701, #690, #695

Circuit 3. Seule branche qui touche `R/`, par des commentaires. Pas de `.tex` ni de PDF : le document ne cite aucun de ces scripts (*vérifié*, `grep`).

| Ordre | Tâche | Agent | Critères d'acceptation, en plus de l'issue |
|---|---|---|---|
| 1 | **Un seul commit `moteur:` de commentaires** (AP m-1, G m-1, G m-7) | `coder` | empreinte sans commentaires toujours `bf572412fb07c7f6bfca3f2102b44b83` ; sept références conformes ; aucune chaîne affichée modifiée |
| 2 | #697 : tableau de `2d41b4a` versé tel quel, avec SHA et SHA-256 ; scripts de #669 et #670 comparés aux valeurs visées ; **les deux tableaux relancés une fois**, sur le moteur de l'étape 1 | `coder` | table attendue non vide et de longueur annoncée ; valeur décalée : phrase du visa absente et code 1 ; aucune ligne de σ_USP ne change ; ligne « Commande » complète (T m-1) |
| 3 | #702, test de fraîcheur | `coder` | un seul md5 lu par fichier ; cas négatif en mémoire ; l'en-tête dit qu'un commit qui touche `R/engine.R` ou `R/display_helpers.R` porte aussi le tableau relancé |
| 4 | #701, verdict unique ; `README.md` (l. 273-277) | `coder` | voir la réserve ci-dessous ; cas négatifs : ligne absente, code non nul, ligne en double |
| 5 | #690, script de repli et ses tests | `coder` | rien n'est poussé sur l'origine temporaire quand un contrôle échoue, y compris à gauche de `&&` ; `poser_etiquettes.sh` et `.github/workflows/` inchangés |
| 6 | Mineur G m-6 (commentaire de test) | `coder` | — |
| 7 | #695 et règle « un tableau visé entre tel quel » (#697) : `CLAUDE.md`, skill | session | la rubrique « Résultats modifiés » du gabarit de PR suit |
| 8 | ADR 0021 (#690), 0006 (#701), 0024 (réserve 3, T m-8) | `architect-approfondi` | le bloc à coller est retiré ou marqué remplacé |

- **Réserve sur #701.** Le format du relevé permet le verdict unique : chaque commande y a sa ligne et son code. Mais le relevé de JS3, sur lequel tout le test s'appuie, **ne contient pas** la batterie unitaire complète, seulement deux fichiers (*vérifié*). La règle le refuserait. Il faut une exemption fermée par SHA, sur le modèle de `SHA_SANS_FIN`, ou un relevé de test complété. `coder` choisit, `audit` vérifie que l'exemption ne peut pas servir au gel.
- **Ordre des étapes 1 à 3** : un seul relevé suffit pour toute la branche. Après #702, tout changement de `R/engine.R` ou de `R/display_helpers.R` impose de relancer le tableau de #670 dans le même commit, sinon la CI est rouge. C'est l'effet voulu.
- Ne pas modifier `tests/outils_tests.R` ni `tests/calibration_mc_t8.R` : la calibration #677 cite leurs md5.
- Historique complet requis (`git fetch --unshallow`).
- Après la fusion, le mainteneur peut supprimer `claude/regeneration-670`.

Vérificateurs : `audit` léger sur les étapes 1 à 6, puis revue finale.

### C3 — `claude/textes-et-document` : #686, #689, #691, #692, #693 (et fermeture de #705)

Seule branche avec `.tex`. Circuit 3 pour #686 et #691, circuit 4 pour le reste.

| Ordre | Tâche | Agent | Critères d'acceptation, en plus de l'issue |
|---|---|---|---|
| 1 | #693, ligne « Sources » de `CLAUDE.md` | session | la veille de fin de branche suit la ligne complétée |
| 2 | #686, aides de saisie : texte de G-1, **lu d'abord par `actuary`** (`regulatory` en est l'auteur) ; commit `app:` et tests d'affichage | `coder` | longueur vue par `app-review` ; rendu observé au navigateur |
| 3 | #691, cas ajouté au test du trapèze | `coder` | témoin 8 × 7 contre 8 × 6 ; la fonction existante `tz_reduction()` suffit |
| 4 | ADR 0005 (#691), 0024 (#692, AP m-3), 0001 (AB m-1) ; `CONTEXT.md` (AP m-1, G m-5) | `architect-approfondi` | — |
| 5 | Document : #689, #691, #692, #693, résultat de #677, mineurs ; un commit par issue | `docwriter`, `medium` | plafond de la fiche Durbin-Watson tenu ; #677 citée en « Refs » ; `\dateconsultation` inchangée |
| 6 | Validation du diff | `actuary-approfondi` ; `regulatory` sur les passages réglementaires | tout texte fourni par un agent est relu par un autre (#698) ; une reprise de `docwriter` au plus (#699) |
| 7 | Revue finale | `audit` `high`, `app-review` Opus, `regulatory`, `/code-review` | — |
| 8 | Veille du jour, puis **PDF seul**, dernier commit | session | — |

**Points d'arrêt** : texte de #686 non validé ; résultat de #677 qui montre une distorsion matérielle (décision du mainteneur avant d'écrire le document) ; plus d'une reprise de `docwriter`.

### Repère du 30.1.2027

- La veille du 30.1.2027 est due quel que soit l'état des branches ; elle couvre déjà la directive, par décision (CV-7).
- Cible : C3 fusionnée avant cette date, pour que la ligne « Sources » soit dans `main`. **Point de contrôle : 20.1.2027.** Si C3 n'est pas fusionnée, le signaler au mainteneur. Repli : la ligne de `CLAUDE.md` seule, par correctif rapide `claude:`.
- Aucun calcul n'en dépend : le moteur applique déjà le texte 2026/269 à partir de cette date.

---

## 3. Tri des 44 défauts mineurs

Critère : corriger ce qui est faux ou périmé, ou ce qui prête à un texte non lu ce qu'il ne dit pas (E5) ; écarter les renvois manquants et les améliorations. « Ici » : présente branche. Trois lignes s'écartent du critère strict, dit dans la ligne.

| Défaut | Sort | Où | Motif |
|---|---|---|---|
| AB m-1, ADR 0001:150, règle trop générale | corriger | C3 | la batterie la contredit (six tests de normalité) |
| AB m-2, fiche Durbin-Watson | corriger | C3 | critère de #689 |
| AB m-3, auteur de D-190 | corriger | ici | attribution fausse ; avant le versement de l'état final |
| AB m-4, `.tex` 8752 | corriger | C3 | prête une p de famille à C., G. et M4 |
| AP m-1, exigences « non du règlement » | corriger | C2 (moteur), C3 (`.tex`, `CONTEXT.md`) | faux pour la première exigence ; texte de `regulatory-2b` |
| AP m-2, remède sans renvoi | corriger, par exception | C3 | même paragraphe, déjà réécrit par AP m-1 |
| AP m-3, hypothèse sur la réserve n° 2 | corriger, par exception | C3 | une ligne aux « Limites connues » de l'ADR 0024, annoté de toute façon |
| AR m-1, titre `.tex` 8662 | corriger | C3 | le titre dit plus que ce qui est établi |
| AR m-2, R² compté parmi les niveaux | corriger | C3 | décompte faux |
| AR m-3, Dwass et Hope (deux endroits) | corriger | C3 | attribution à un texte non lu |
| AR m-4, fiches sans renvoi | écarter | — | renvoi manquant ; siège unique existant |
| AR m-5, borne de 10⁻¹² sans script | écarter | — | l'énoncé tient |
| AR m-6, `.tex` 16218, 10 % | écarter | — | vrai toutes courbes confondues ; règle de lecture en fin de fiche |
| AR m-7, Atkinson (quatre endroits) | corriger | C3 | attribution à un texte non lu |
| AR m-8, `.tex` 12657 | corriger | C3 | contredit la réserve posée vingt lignes plus haut |
| AR m-9, mention du moteur en réserve n° 1 | écarter | — | omission ; question du marquage renvoyée après #676 |
| O m-1, handoff périmé | corriger | ici | #703 |
| O m-2, textes qui disent le fichier absent | corriger | ici | redeviennent vrais avec #703 |
| O m-3, « jalons » | corriger | C1 | #700 |
| O m-4, `\versiondoc` sans règle | corriger | C1 | critère de #700 |
| O m-5, précédent de B4 absent de l'ADR 0023 | corriger | C1 | tableau périmé |
| O m-6, trois commits au lieu d'un (D-112) | corriger | ici | décision confirmée consignée « nulle part » : ligne datée due (étape 9, point 3) |
| O m-7, feuille de route § 8 | corriger | revue `-3` | ne peut s'écrire qu'à la clôture |
| O m-8, compte des relances de la PR #684 | écarter | — | PR fusionnée |
| O m-9, phrase du visa en dur | corriger | C2 | #697 |
| O m-10, skill contradictoire | corriger | C1 | #696 |
| O m-11, plafond muet sur les reprises | corriger | C1 | #704 |
| O m-12, incréments LEGI | corriger | C1 | critère de #700 |
| T m-1, ligne « Commande » | corriger | C2 | tableau relancé pour #697 |
| T m-2, phrase de fond dans `app.R` | écarter | — | phrase exacte ; à porter à `app-review` |
| T m-3, message d'un objet altéré | écarter | — | cas d'altération seulement |
| T m-4, étiquette déjà posée non comparée | écarter | — | amélioration ; à porter à `audit` |
| T m-5, test qui lit une archive | écarter | — | rien de faux |
| T m-6, extrait de JS3 non fixé par une empreinte | écarter | — | rien de faux ; à porter à `audit` |
| T m-7, même défaut que O m-10 | corriger | C1 | #696 |
| T m-8, réserve 3 de l'ADR 0024 | corriger | C2 | levée par #697 |
| T m-9, inventaire `coder-1`, l. 161 | écarter | — | rapport versé tel que rendu |
| G m-1, `R/engine.R:13690` | corriger | C2 | terme indéfini oublié |
| G m-2, `.tex` 2755 | corriger | C3 | inexact au regard de l'art. 219(1)(e)(ii) |
| G m-3, triangle réduit | corriger, par exception | C3 | même retouche que AP m-2 |
| G m-4, portée de la directive | corriger | C3 | périmée depuis B6 ; même notice que #693 |
| G m-5, « contredit cette indépendance » | corriger | C3 (`.tex`, `CONTEXT.md`) | catégorique, démenti plus loin |
| G m-6, commentaire de test | corriger | C2 | dit couvrir une liste qu'il ne couvre pas en entier |
| G m-7, `R/engine.R:19163` | corriger | C2 | même imprécision que #686 |

**Décompte** : 33 à corriger (4 ici, 7 en C1, 6 en C2, 15 en C3, 1 en revue `-3` ; AP m-1 est compté en C3, sa part du moteur allant en C2) ; 11 à écarter, une ligne chacun sous « Constats mineurs écartés » de la PR #688. O m-7 : #705 se ferme en C3, sa case renvoyant à #678.

---

## 4. Revue suivante et audit complet

### Le risque, franchement

- **L'audit complet n'a jamais eu lieu.** Il porte sur 26 842 lignes (`R/`, `app.R`) et environ 106 000 lignes de tests et de scripts. Les décisions de l'inventaire attribuées à `audit` et à `app-review` n'ont pas de verdict.
- **Il a été reporté deux fois par le même mécanisme** : la procédure le place après la première séance, et un plan décidé à cette séance le supprime. Rien n'empêche un troisième report dans la revue `-3`.
- Les relecteurs de fond ont confirmé la plupart des décisions et refait des calculs. Aucun n'a relu tout le code. On ne peut donc rien promettre sur ce que l'audit trouvera.
- S'il trouve un défaut qui change un résultat après C1 à C3, il faut un visa, de nouveaux passages du document et peut-être une nouvelle calibration, à la veille du gel.

### Avant ou après les corrections ?

| | Audit maintenant (présente branche) | Audit en revue `-3` (procédure) |
|---|---|---|
| Code relu | presque définitif : le plan ne change dans `R/` que des commentaires, dans `app.R` que l'aide de saisie | le même, à ces textes près |
| Suite d'un défaut trouvé | entre dans ce plan, avant le document et le gel | second passage du document, voire troisième plan |
| Calibration #677 | on sait tout de suite si elle reste valable | on l'apprend au gel |
| Revue `-3` | courte ; peut clore la version | porte à la fois l'audit, la séance et le gel |
| Coût | une exception à la procédure ; la présente branche reste ouverte plus longtemps ; seconde séance | aucun immédiat |

**Avis : le faire maintenant.** L'argument habituel pour attendre, auditer un code stabilisé, ne joue pas ici.

**Contenu, si le mainteneur l'accepte** : étape 7 telle qu'écrite, une fois les segments de #677 terminés (pas de calcul lourd en parallèle).
- `audit`, Opus, `xhigh`, jamais Fable, huit consultations. Chacune lit les tests de son module.
  1. `engine.R`, § 0, 1, 8 et 11, et le chargeur : données réglementaires, validation, orchestrateur.
  2. § 2 à 4 : ajustement, statistiques, p-values.
  3. § 5, 6 et 9 : robustesse, batterie de tests, graphiques.
  4. § 7 : lecture et écriture des fichiers.
  5. § 10 : Merz-Wüthrich.
  6. `display_helpers.R` et `app.R` : aucun calcul dans l'affichage.
  7. Scripts de `tests/` hors batterie, `.github/scripts/`, `.claude/outils/`.
  8. Interfaces entre modules, batteries complètes, scénarios adverses, reproductibilité.
- `app-review` sur Opus, avec la mesure au navigateur ; tri de #674 posé au mainteneur juste avant.
- Briefs : questions de la rubrique 5 de la première revue, et § 4 des six rapports de cette revue.
- **Défauts trouvés** : ils ont leur issue et leur branche, placée **entre C2 et C3**, pour que le document ne soit repris qu'une fois. Un défaut qui change un résultat suit son circuit, avec visa. Sans défaut, cette branche n'existe pas.

### `claude/revue-version-4.0.0-3`

- **Base** : départ de la version inchangé (`3dae8bb`) ; diff relu depuis la fusion de #688.
- **Inventaire** : décisions prises pendant C1 à C3.
- **Relecture de fond** : ces décisions et les passages modifiés ; matrice de `regulatory` limitée à #686, #692, #693 et aux mineurs réglementaires. Fable proposé au mainteneur ; `regulatory` sur Opus.
- **Étape 7** : diff des branches de correction si l'audit complet a été fait ici ; **sinon audit complet, placé avant la première séance**, pour qu'un plan ne puisse plus le supprimer.
- **Gel (#678)**, si la revue clôt la version, dans cet ordre : revue finale et corrections ; numéro confirmé (4.1.0 attendu : ni refus nouveau, ni résultat changé) ; séance de veille de **toutes** les sources, puis `\dateconsultation` déplacée (#700) ; validité de #677 ; **une seule visite au poste** (batterie des cas, batterie unitaire complète, reliquat de #674) ; verdict de `juger_batterie_windows.R` ; `git diff --quiet` ; PDF ; fusion ; PR d'étiquette, dont le message porte l'erratum de `v4.0.0` et la liste des visas (#695).
- **Date** : si le gel tombe près du 30.1.2027, une séance complète faite ce jour-là ou après sert à la fois de veille du 30.1 et de base à `\dateconsultation`.

---

## 5. Ce qui reste à faire sur la présente branche

1. **#677** : terminer les segments, combiner, comparer aux 4 000 réplications de #297 (identité attendue), `audit` léger, visa d'`actuary-approfondi`, versement dans `docs/tableaux/`. Supprimer ensuite la branche de sauvegarde. À l'heure de cette lecture, 8 tranches sur 40 sont terminées. Citer en « Refs ».
2. **Approbation du plan** et réponses au § 6.
3. Si le point 1 est accepté : tri de #674, étape 7, seconde séance, plan complété.
4. **#703** si le point 2 est accepté : `git rm docs/handoff.md`, ligne de `CLAUDE.md`, annotation de l'ADR 0023.
5. **Consignation par `architect`** (Opus) : § 4, une ligne E-26/12 par constat CV-1 à CV-18, plus le choix du plan et la ligne de D-112 ; § 3, fiche du plan ; § 5, couverture ; § 8, état « en correction (revue : PR #688) ». Les ADR dont la correction part dans le plan ne sont pas touchés.
6. **Issues** : un commentaire sur #686 et #689 à #705 donne la branche et remplace la « Place » (étapes 6 et 9), devenue fausse ; #700 : date déplacée au gel de la revue `-3`.
7. Corriger AB m-3 dans `docs/revue-de-version.md`.
8. **Corps de PR** : #703 seule en ligne de fermeture ; les 11 mineurs écartés ; bilan du journal.
9. **Revue finale** : `audit` en `high` et `/code-review`, sur tout le diff ; si l'audit complet a eu lieu, sur ce qui suit la tête auditée.
10. Verser l'état final, retirer `docs/revue-de-version.md`, sortir du brouillon, attendre la CI verte.

Pas de `docwriter`, pas de PDF, donc pas de veille ; ni gel, ni visite au poste, ni étiquette.

### Ce qui garde la calibration #677 valable

| Événement | Effet |
|---|---|
| C1, C3 | aucun : `R/engine.R` n'est pas touché |
| C2, commentaires | aucun si l'empreinte sans commentaires reste `bf572412…` (critère de l'étape 1) |
| Texte, champ ou refus changé dans le moteur (dont #694) | empreinte différente : rejeu de 50 réplications, identiques au bit près |
| Statistique, bootstrap, ajustement ou p de famille modifié (défaut trouvé par l'audit) | **relance complète**, sur nouvel accord |
| `tests/calibration_mc_t8.R`, `outils_tests.R` ou `premium.rds` modifié | le critère de l'issue ne le dit pas ; je propose le rejeu |
| Plateforme différente de R 4.3.3 et BLAS 3.12.0 | n'invalide pas la mesure, mais le rejeu n'y est pas concluant |

Garder #677 ouverte jusqu'au contrôle du gel : la fermer au versement laisserait son dernier critère sans support.

---

## 6. À trancher par le mainteneur

**1. Quand faire l'audit complet du code ?**
- **(a) Maintenant, sur la présente branche** — *recommandé*. Exception datée à la règle « plan décidé dès la première séance : pas d'étape 7 ». Les défauts trouvés entrent dans ce plan.
- (b) En revue `-3`, avant sa première séance. Conforme à l'esprit de la procédure ; le risque de troisième plan reste entier.
- (c) En revue `-3`, à la place prévue. Un plan décidé tôt pourrait le supprimer une troisième fois. Déconseillé.

**2. Solder #703 (retrait de `docs/handoff.md`) sur la présente branche ?**
- **(a) Oui** — *recommandé*. C'est votre décision d'origine, et la règle qu'elle pose (« retiré au premier commit de la branche suivante ») vise cette branche. Le plan tient alors en trois branches de cinq.
- (b) Sixième issue de C1, par dépassement exprès du plafond de cinq.
- (c) Une quatrième branche.

**3. Que faire de #694 (libellé de H4 dans l'export CSV), dont l'occasion peut ne pas venir avant la remise ?**
- **(a) Hors plan, et le document le dit** — *recommandé*. En C3, une phrase près du titre de la section H4 signale que l'export porte l'ancien libellé et que l'indépendance est une lecture de l'outil. Le libellé change au premier commit qui touche les références.
- (b) Le changer en C2 : patch des références lognormales, exception déclarée au tableau de #670, rejeu partiel de #677.
- (c) Hors plan, sans phrase : l'état remis peut garder le libellé sans avertissement.

**Actes attendus, sans question nouvelle** : réglage de #673 ; tri de #674 avant l'audit ; suppression de `claude/regeneration-670` après C2 ; une visite au poste au gel ; lecture de #675 avant la remise.

---

## 7. Retour

- **Statut** : `revue requise` (approbation du plan et trois points).
- **Résultat** : trois branches de cinq issues, une issue soldée ici, une hors plan ; audit complet conseillé maintenant ; 33 mineurs corrigés, 11 écartés.
- **Couverture du lot** : § 1, 24 issues ouvertes sur 24 (#673 à #678, #686, #689 à #705). Aucun doublon.
- **Règle d'entrée (ADR 0018)** : aucune issue nouvelle proposée. Les corrections découlent de décisions de séance. Indicateur de dette non recalculé : ce n'est pas un point d'étape.

| Conclusion | Preuve | Statut |
|---|---|---|
| Code identique à `568f802` et à `66502ca` | `git diff --quiet … -- R app.R tests DESCRIPTION` | *vérifié* |
| Le plan ne touche aucune référence | critères des 17 issues | *vérifié* par lecture |
| #694 ferait échouer des contrôles du tableau de #670 | `tableau_perequation_entiere.R:252` ; `outils_tests.R:153` | *lu, non exécuté* |
| Le relevé de JS3 ne porte pas la batterie unitaire complète | `codes_de_sortie.txt` de `20261130-js3-jalon` | *vérifié* |
| Le format permet le verdict unique de #701 | même fichier, une ligne par commande avec son code | *vérifié* par lecture |
| Des commentaires ne changent pas l'empreinte | `test_empreinte_moteur.R:71` ; `outils_tests.R:612-624` | *lu* ; à contrôler au commit |
| Le document ne cite aucun script de C2 | `grep` sur le `.tex` | *vérifié* |
| Volume à auditer | `wc -l` : 26 842 ; 54 305 et 52 084 | *vérifié* |
| L'audit trouvera peu ou beaucoup | — | **inconnu** |

- **Informations manquantes** : résultat de #677 ; état du réglage de #673, non consulté ; feuille de route lue par tranches seulement (fiche du premier plan, § 7 en partie, § 8).
- **Décisions non résolues** : les trois points du § 6, au mainteneur.
- **Critères déclenchés** (`routage.md`, § 4) : ADR annotés 0001, 0005, 0006, 0010, 0011, 0013, 0021, 0023, 0024 ; point 1 (a), exception à l'ADR 0023, à annoter. Ni invariant, ni contrat partagé, ni changement de résultat. Seuil « macro » non atteint.
- **Prochaine action** : poser les trois questions, puis, selon la réponse au point 1, le tri de #674 et l'audit dès la fin des segments de #677.
