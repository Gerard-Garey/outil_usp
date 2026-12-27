> *Note de la session (27/12/2026).* Plan **approuvé** par le mainteneur le 27/12/2026, avec les quatre options recommandées au § 5. Le texte est versé tel que rendu ; N1 à N31 sont les issues #706 à #736, dans l'ordre (N*k* = #(705 + *k*)).

*Rédigé par l'agent `architect-approfondi` (IA), le 27/12/2026. Proposition : rien n'est écrit dans le dépôt ni sur GitHub.*

# Plan de correction de la version 4.0.0, seconde revue : plan étendu (proposé)

Tête lue : `25f7587b`, branche `claude/revue-version-4.0.0-2`, PR #688. Le présent plan complète `architect-3-plan-de-correction.md`, approuvé le 26/12/2026, et le remplace là où il le dit.

**En bref**
- **Six branches nouvelles**, C2-1 à C2-6, entre C2 et C3. Le plan compte alors neuf branches de cinq issues, puis la revue `claude/revue-version-4.0.0-3`.
- **31 issues à créer** : 29 pour les corrections à faire, une pour CV-33 (remise), une pour les mineurs.
- **Neuf visas de votre part**, et non trois : CV-19, CV-24, CV-34, puis cinq pour la lecture des fichiers (CV-20 et CV-25 ensemble, CV-21, CV-27, CV-28, CV-29) et un pour CV-49, absent de la liste de la séance. En une séance par branche si vous l'acceptez, soit trois séances.
- **Aucune référence n'est régénérée.** Deux issues les corrigent par patch de texte.
- **115 mineurs** : 75 à corriger, 40 à écarter.
- **Quatre points à trancher** (§ 5).

**Sigles.** N1 à N31 : issues à créer, dont les numéros GitHub viendront à la création. « Patch » : correction des seuls textes d'une référence, sans recalcul (ADR 0006). « Branche éphémère » : `claude/regeneration-<issue>`, où un code qui change un résultat attend votre visa.

---

## 1. Couverture

### 1.1 Constats CV-19 à CV-55

| Constat | Issue | Branche | Résultat changé ? | Dépend de |
|---|---|---|---|---|
| CV-19, égalités de la p Monte-Carlo | N7 | C2-2 | **visa** (p, verdict) | N3, N4 |
| CV-20, guillemet isolé en CSV | N12 | C2-3 | **visa** (refus nouveau) | — |
| CV-21, triangle sans en-tête | N13 | C2-3 | **visa** (refus nouveau) | — |
| CV-22, valeur retirée | N17 | C2-4 | l'application refuse un clic (point 4 du § 5) | N12 (`lire_tableau()` sort d'`app.R`) |
| CV-23, changement d'annexe | N18 | C2-4 | même remarque | N17 |
| CV-24, suites sur ratios bruts | N8 | C2-2 | **visa** (verdict) | N7 |
| CV-25, `usp_lire_vecteur()` | N12, avec CV-20 | C2-3 | **visa** (refus nouveau) | — |
| CV-26, option `scipen` | N26, avec CV-48 | C2-6 | non | — |
| CV-27, classeur altéré | N14 | C2-3 | **visa** (refus nouveau) | — |
| CV-28, feuille masquée | N15 | C2-3 | **visa** (refus nouveau) | — |
| CV-29, note de deux lignes | N16 | C2-3 | **visa** (refus devenu lecture) | — |
| CV-30, cellule aberrante, texte | N28, avec CV-31 | C2-6 | non ; patch de 2 références | N4 (gardes du patch) |
| CV-31, cellule nommée | N28 | C2-6, document en C3 | non ; même patch | — |
| CV-32, « LR nul » | N10 | C2-2 | statistique et p d'un diagnostic : `actuary` valide | — |
| CV-33, profil en γ (remise) | N30 | **hors plan** ; phrase en C3, échec attendu en C2-1 | sans objet | première régénération |
| CV-34, Mann-Kendall au-delà de 12 ans | N9 | C2-2 | **visa** (p, verdict à T ≥ 13) | N8 |
| CV-35, marge arrondie | N11, avec CV-36 | C2-2 | non | — |
| CV-36, « test exact » | N11 | C2-2 | non | — |
| CV-37, quatre phrases du document | N29, avec CV-47 | C3 | non | — |
| CV-38, sélection instable | N19, avec CV-42 | C2-4 | non | — |
| CV-39, colonnes non tracées | N24 | C2-5, document en C3 | non | — |
| CV-40, résultat périmé | N20 | C2-4 | non | N18 |
| CV-41, impression du rapport | N22 | C2-5 | non | — |
| CV-42, base « ratios » | N19 | C2-4 | non | — |
| CV-43, surface tronquée | N23 | C2-5 | non | — |
| CV-44, statut d'import | N21 | C2-4 | non | N12, N15 |
| CV-45, deux bandes à 90 % | N25 | C2-5 | non | — |
| CV-46, gardes d'écriture | N6 | C2-1 | non | — |
| CV-47, écart à la formule (G5) de Mack | N29 | C3 | non | N7 (même fiche) |
| CV-48, empreinte du résultat | N26 | C2-6, document en C3 | non | — |
| CV-49, série `ts` | N27 | C2-6 | **visa** (refus devenu σ_USP) | — |
| CV-50, arguments transmis | N3 | C2-1 | non | — |
| CV-51, juge Windows et clone | N1, avec CV-52 | C2 | non | #701 |
| CV-52, bilan de la batterie | N1 | C2 | non | #701 |
| CV-53, filtre de la CI | N2 | C2-1 | non | avant la cible de l'étiquette |
| CV-54, gardes sans cas négatif | N4 | C2-1 | non | N1 (même script) |
| CV-55, `tableau_levee_mw04.R` | N5 | C2-1 | non | — |
| 115 mineurs | N31 | « Refs » de C1 à C2-6 ; ligne de fermeture en C3 | non | — |

**Regroupements, tous par cause ou code commun** : CV-20 et CV-25 (`read.csv()` replie une ligne trop longue) ; CV-26 et CV-48 (même promesse, l'empreinte stable) ; CV-30 et CV-31 (même ligne) ; CV-35 et CV-36 (marge d'équivalence) ; CV-37 et CV-47 (document) ; CV-38 et CV-42 (même panneau) ; CV-51 et CV-52 (même juge). CV-49 est à part de CV-26 et CV-48, dans la même branche, parce qu'il change un résultat.

### 1.2 Effet sur les issues ouvertes

| Issue | Effet |
|---|---|
| #673 | aucun |
| #674 | les contrôles 2 à 4 sont faits ; le reliquat reste au poste. L'impression avec carte graphique se fera après N22 et N23 |
| #675 | aucun |
| #676 | aucun ; la mesure portera sur le moteur corrigé |
| #677 | la mesure du 26/12 ne vaut plus pour l'état étiqueté : le bootstrap et les p de famille changent (N7, N8). **Relance complète, une fois, au gel**, comme décidé |
| #678 | attend aussi N1, N2 et la relance ; le message liste les visas et les refus nouveaux |
| #686 | **déplacée de C3 en C2-5** : `app.R` et `app-review` y sont déjà |
| #693 | **coupée** : la ligne de `CLAUDE.md` en C1, la phrase du document en C3 |
| #694 | **entre au plan**, en C2-6 : N28 est l'occasion attendue. La phrase d'avertissement prévue en C3 disparaît |
| #697 | reste en C2, valeurs visées verrouillées ; tableau de #670 relancé une seconde fois en C2-6 |
| #701 | complétée par N1 |
| #702 | **déplacée de C2 en C2-6**, dernière branche qui touche `R/` ; son texte demande déjà « après le dernier changement de `R/` » |
| #705 | reçoit le renvoi à N31 ; même mécanisme, soldée en C3 |

**Dépendances ajoutées** : #688 → C1 → C2 → C2-1 → C2-2 → C2-3 → C2-4 → C2-5 → C2-6 → C3 → revue `-3` → étiquette → #676 ; N1 → N4 ; N4 → N28 et #694 ; N28 → #694 → #702 ; toutes les corrections → relance de #677. **Retirées** : #702 → fin de C2 ; #694 « hors plan ».

---

## 2. Branches

### 2.1 Ordre, et pourquoi

1. **C1**, règles, dont celle des visas groupés.
2. **C2**, preuves et étiquette : seule à exiger l'empreinte du moteur inchangée, donc avant tout code.
3. **C2-1**, tests : le filet se répare avant de toucher au moteur. Quatre arguments peuvent aujourd'hui cesser d'être transmis sans alerte (CV-50), et les gardes du script de patch, employé en C2-6, ne sont pas éprouvées (CV-54).
4. **C2-2**, p-values, puis **C2-3**, lecture des fichiers : σ_USP et verdicts d'abord.
5. **C2-4** et **C2-5**, interface : après C2-3, qui déplace la lecture du CSV hors d'`app.R`.
6. **C2-6**, empreinte et textes : dernière à toucher `R/`, elle relance une fois le tableau de #670 et pose le test de fraîcheur (#702).
7. **C3**, document.

**Écart à signaler** : l'ADR 0018 (§ 5.1) placerait CV-19 à CV-23 avant tout le reste, puisqu'un σ_USP ou un verdict faux est possible dans `v4.0.0`. L'ordre proposé les fait passer après C1, C2 et C2-1. Motif : aucune étiquette ne sort avant la fin du plan, et ces trois branches fournissent les règles et les tests qu'elles emploient. **D'ici là, pour tout calcul du dossier** : importer un fichier avec en-tête et sans note, vérifier à l'écran le nombre d'années et la grille, laisser finir un calcul avant de modifier la saisie, et comparer au rapport figé, qui porte les données réellement employées.

### 2.2 Règles communes

- Une branche à la fois. Une ligne de fermeture par issue ; #705 et N31 en « Refs », cases cochées avec leur SHA.
- Tout contrôle ajouté a sa garde contre la comparaison vide et un cas négatif exécuté.
- **Point d'arrêt commun** : une σ_USP, une p-value ou un verdict qui bouge hors du tableau attendu.
- Les sept références au seuil 0 à chaque commit, hors patch annoncé.
- `audit` léger sur chaque commit de code ; revue finale : `audit` en `high` et `/code-review`, plus les agents indiqués.
- **Interface** : `coder` ; mesure au navigateur avec plotly.js 2.11.1, version du poste (celle de la session est 2.28.0).
- **Documentation** : C2-2 et C2-3 changent une méthode ou le contrat de lecture ; leur PR porte donc leur passage de `docwriter` et leur PDF, comme le veut la règle 9. C2-1, C2-4, C2-5 et C2-6 n'ont que des phrases isolées à reprendre : elles sont faites en C3. **Entre-temps, `main` porte quelques phrases en avance ou en retard**, sans effet sur un résultat.
- **Visas** (si vous acceptez le point 2 du § 5) : les corrections sans visa entrent d'abord ; puis une seule branche éphémère par branche de travail, un commit et un tableau par issue ; une séance ; puis chaque commit entre à son tour, CI verte. En attendant le visa, aucun autre commit sur le code.
- **Script des tableaux avant / après** : un par branche (C2-2, C2-3), moteur « avant » figé par SHA et md5, moteur « après » identifié par md5, une section et un cas négatif par issue. C'est la leçon de CV-11 et CV-55.

### 2.3 C1 à C3, mises à jour

**C1 — `claude/regles-de-travail-2`** : #696, #704, #698, #699, #700, **inchangées**. Ajouts :
- ligne « Sources » de `CLAUDE.md` (#693, en « Refs ») ;
- avec #696, selon vos réponses : règle des visas groupés (ADR 0011 et 0007), rang du numéro (ADR 0023) ;
- mineur 8 m-6 (`.claude/workflows/circuit-technique.js`).

**C2 — `claude/preuves-et-etiquette`** : #697, #701, **N1**, #690, #695. #702 en sort, N1 prend sa place.

| Changement | Détail |
|---|---|
| Commit de commentaires du moteur | y joindre 2 m-2, 2 m-4, 3b m-15, 4 m-3, 4 m-6 ; empreinte toujours `bf572412…` |
| Après #701 : N1 | `coder` ; critères au § 3 |
| Mineurs avec N1 | 8 m-1, 4b m-15, 8 m-5 |
| ADR 0006 | une seule annotation pour #701 et N1 |

**C3 — `claude/textes-et-document`** : #689, #691, #692, #693, **N29** ; ferme aussi #705 et N31. #686 en sort. C3 ne touche plus ni `R/` ni `app.R` : `app-review` n'y est plus requis.
- Ordre : test de #691, ADR et `CONTEXT.md`, document, validation, revue finale, veille, PDF.
- Le document reprend en plus : les phrases rendues fausses ou vraies par C2-4 à C2-6 (CV-31, CV-39, CV-48), la phrase de CV-33, onze mineurs.
- **Attention pour #677** : les textes du visa disent « au moteur livré ». Ce ne sera plus vrai après C2-2. Écrire la date et l'empreinte du moteur mesuré ; la revue `-3` ajoutera le résultat de la relance.
- **La mention « seule branche avec `.tex` » ne vaut plus.** Trois passages de `docwriter` au lieu d'un.

### 2.4 C2-1 — `claude/filet-de-tests` : N2, N3, N4, N5, N6

Circuit 3. Tests et CI seuls : ni `R/`, ni `.tex`, ni référence. `coder` (sonnet, `high`).

| Ordre | Tâche | Critères, en plus de l'issue |
|---|---|---|
| 1 | Outils des tests : 9 m-2, 9 m-3 ; puis échec attendu de CV-33 | l'échec attendu échoue pour la bonne raison ; le juge de C2 l'admet |
| 2 | N3, arguments transmis, avec 1 m-3 | chacun des quatre mutants du rapport fait échouer un test |
| 3 | N4, gardes des cinq scripts, avec 8 m-2, 8 m-3, 8 m-4 | chaque garde retirée seule fait échouer un test |
| 4 | N6, sept scripts de mesure | durée ajoutée à la CI donnée dans la PR |
| 5 | N5, `tableau_levee_mw04.R` | tableau relancé : σ_USP inchangé |
| 6 | N2, filtre de la CI (`repo:`) | liste établie par recherche de ce que lisent les tests, non recopiée du rapport |
| 7 | Mineurs, deux commits : contrôles inopérants, puis textes | 37 mineurs |

- **Visas** : aucun. **Point d'arrêt** : un test nouveau qui échoue sur le moteur actuel révèle un défaut de plus.
- Ne pas toucher `calibration_regime_p_exactes_t8.R` ni `simulation_jm1_trapeze_t8.R`, dont le md5 est contrôlé ou figé.
- `outils_tests.R` peut changer (commentaires) : la relance de #677 citera les nouveaux md5.
- **Vérificateur** : `audit`.

### 2.5 C2-2 — `claude/p-values-et-lois` : N11, N10, N7, N8, N9

Circuit 1. La spécification existe (`actuary-6-questions-audit.md`, § 2, 3 et 7) ; `actuary-approfondi` n'est rappelé que sur une question neuve. `coder-approfondi`, `high`.

| Ordre | Tâche | Visa | Références |
|---|---|---|---|
| 1 | N11, marge (`moteur:`, puis `app:`) | non | inchangées |
| 2 | N10, LR nul, avec 3 m-4 | `actuary`, sur tableau | inchangées *(hypothèse)* |
| 3 | N7, égalités | **mainteneur** | **inchangées** *(vérifié, § 7)* |
| 4 | N8, suites | **mainteneur** | inchangées : aucune n'a d'ex aequo |
| 5 | N9, Mann-Kendall | **mainteneur** | inchangées : toutes à T = 8 |
| 6 | Annotation de l'ADR 0003 (`architect-approfondi`) | — | — |
| 7 | `docwriter`, `high` ; `actuary-approfondi` valide | — | — |
| 8 | Revue finale ; veille ; PDF seul | — | — |

- **Alerte précoce, sans valoir relance** : rejeu de 50 réplications de #677 après N9 (environ 4 min par plan). Attendu : aucune différence. Un écart arrête la branche.
- **Points d'arrêt** : la séance de visa ; une référence qui bouge ; un écart au rejeu.
- **Vérificateurs** : `audit`, `actuary-approfondi` ; `app-review` pour l'aide de saisie.

### 2.6 C2-3 — `claude/lecture-des-fichiers` : N12, N13, N14, N15, N16

Circuit 1, spécification faite (`actuary-6`, § 4, 5 et 8). `coder-approfondi`, `high`. L'interface de lecture entre moteur et application change.

| Ordre | Tâche | Visa | Références |
|---|---|---|---|
| 1 | N12, lecture du CSV dans le moteur ; puis `app.R` et `README.md` | **mainteneur** | inchangées |
| 2 | N13, en-têtes du triangle | **mainteneur** | inchangées |
| 3 | N14, somme de contrôle, avec 4 m-1 | **mainteneur** | inchangées |
| 4 | N15, feuille masquée ; message d'import (`app:`) | **mainteneur** | inchangées |
| 5 | N16, saut de ligne et tabulation | **mainteneur** | inchangées |
| 6 | Mineur 4 m-5 ; annotation de l'ADR 0020 (N14, N15, N16) | — | — |
| 7 | `docwriter`, `high` ; `actuary-approfondi` valide ; revue finale ; veille ; PDF | — | — |

- **Tableau** : une ligne par fichier essayé, σ_USP avant, refus ou σ_USP après, motif. Témoins : les fichiers du dépôt, les 38 classeurs, les exports de l'outil, tous lus à l'identique.
- **Points d'arrêt** : la séance de visa ; un témoin sain refusé.
- **Vérificateurs** : `audit`, `app-review` (Opus), `actuary-approfondi`.

### 2.7 C2-4 — `claude/saisie-et-etat` : N17, N18, N19, N20, N21

Circuit 3. `coder-approfondi` pour N17 et N18 (**accord inclus dans l'approbation du plan** ; précédent : #637), `coder` pour le reste.

| Ordre | Tâche | Mineurs joints |
|---|---|---|
| 1 | N17, « Ajouter » et « Retirer » | 6 m-8, 6 m-12 |
| 2 | N18, clé annexe-segment, bloc État | 6 m-9, I m-8 |
| 3 | N19, Personnalisation | — |
| 4 | N20, résultat périmé, nom des CSV | I m-2 |
| 5 | N21, statut d'import | — |
| 6 | ADR 0009, point 5 (N19) : `architect-approfondi` | — |

- **Visas** : selon le point 4 du § 5. **Références** : non touchées ; `R/engine.R` non touché.
- **Point d'arrêt** : `app-review` rejoue au navigateur les scénarios des rapports, au repos et pendant un calcul ; le refus ou l'état stable doit être observé.
- **Vérificateurs** : `audit`, `app-review` (Opus).

### 2.8 C2-5 — `claude/graphiques-et-rapport` : #686, N24, N23, N22, N25

Circuit 3. `coder` ; `coder-approfondi` d'office pour le mineur 5 m-1, qui touche `res$plots_data`.

| Ordre | Tâche | Critères, en plus de l'issue |
|---|---|---|
| 1 | #686, aides de saisie ; texte de `regulatory`, **lu d'abord par `actuary`** | inchangés |
| 2 | 5 m-1 (`moteur:`), puis N24, colonnes non tracées, avec I m-5 | triangle 15 × 15 ; colonne constante |
| 3 | N23, surface en pleine largeur | vue à 960, 1 280, 1 366 et 1 920 px |
| 4 | N22, impression du rapport | PDF A4 des trois méthodes ; règles écrites une seule fois pour l'application et le rapport |
| 5 | N25, phrases sous H2 et H3 | textes d'`actuary-6`, § 9.1, relus par une autre consultation (#698) |
| 6 | Mineurs 6 m-1, I m-3 | légende lisible après agrandissement |

- **Visas** : aucun. **Références** : inchangées, 5 m-1 ne jouant que sur une colonne constante *(hypothèse)*.
- **Point d'arrêt** : texte de #686 ou de N25 non validé.
- **Vérificateurs** : `audit`, `app-review` (Opus) avec mesure au navigateur, `regulatory` sur #686.

### 2.9 C2-6 — `claude/empreinte-et-textes` : N26, N28, #694, N27, #702

Circuit 3, `coder-approfondi` d'office : objet `usp_engine`, `GROUPES`, références. Dernière branche qui touche `R/`.

| Ordre | Tâche | Visa | Références |
|---|---|---|---|
| 1 | N26, empreinte et options d'affichage, avec 4 m-9 | non | inchangées |
| 2 | N28, cellule aberrante, avec 3 m-1 | non ; texte d'`actuary` | **patch** : `reserve2`, `reserve2_trapeze` |
| 3 | #694, libellé de H4 ; texte de l'amplitude ; 3b m-14, 3 m-2 | non ; textes d'`actuary` | **patch** : les cinq cas lognormaux |
| 4 | N27, série `ts`, avec 1 m-1, 9 m-7 | **mainteneur** | inchangées |
| 5 | **#702** : tableau de #670 relancé, puis test de fraîcheur | non : σ_USP identiques aux valeurs visées | — |
| 6 | ADR 0009 (N26), 0024 (condition de la 4.1.0) : `architect-approfondi` | — | — |

- **Ce que #702 impose.** Le tableau de #670 exige des objets *identiques* à ceux du moteur `e6381bc`. Les étapes 2 et 3 changent des textes dans toutes les références, donc cette partie échouerait. Remède : une **liste fermée de substitutions** (ancien texte, nouveau texte, champ), appliquée à l'ancien objet avant la comparaison ; chaque substitution doit servir ; cas négatif : tout autre texte changé est signalé. Aucun nombre n'y entre.
- **CV-19 n'exige aucune exception** : mesuré sur trois cas de ce tableau (§ 7).
- **Après C2-6**, tout changement de `R/engine.R` ou de `R/display_helpers.R` impose de relancer ce tableau dans le même commit. C'est voulu.
- **Points d'arrêt** : un nombre changé dans un patch ; σ_USP différent des valeurs visées ; le visa de N27.
- **Vérificateurs** : `audit`, `actuary-approfondi` (textes), `app-review` (libellé et rapport).

### 2.10 Références : le point en un tableau

| Sort | Issues |
|---|---|
| **Régénérées par la CI** | **aucune** |
| **Patch de texte** | N28 (2 références), #694 et textes joints (5 références) |
| Inchangées | toutes les autres |

**CV-33 : l'occasion ne se présente pas.** Un patch de texte ne recalcule rien, donc il ne corrige pas un profil numérique. *Recommandation* : garder la correction remise, avec l'issue N30, l'échec attendu et la phrase au document. Forcer l'occasion demanderait un ordre de régénération des cinq références lognormales, pour des valeurs que rien n'affiche.

### 2.11 Revue `claude/revue-version-4.0.0-3`

- **Base** : départ inchangé (`3dae8bb`), diff depuis la fusion de #688, décompte à zéro.
- **Relecture de fond** : décisions et visas de C1 à C3, passages modifiés, `actuary-6` appliqué ; matrice de `regulatory` limitée à #686, #692, #693. Fable proposé au mainteneur.
- **Étape 7** : `audit` en `xhigh` sur le diff, qui porte cette fois une vingtaine de corrections du moteur et de l'interface ; prévoir trois consultations (calculs, lecture, interface et tests) et `app-review`.
- **Gel, si la revue clôt la version**, dans cet ordre : revue finale et corrections ; numéro confirmé ; **relance complète de #677** (2 h 41 mesurées sur quatre processus), brut comparé à celui du 26/12, visa d'`actuary` ; veille de toutes les sources et `\dateconsultation` ; phrase au document ; une visite au poste ; verdict du juge ; `git diff --quiet` ; PDF ; fusion ; PR d'étiquette.
- **Si une correction de cette revue touche un calcul**, elle passe avant la relance : la relance reste unique.
- **Franchement** : trente défauts viennent d'être trouvés par le premier audit complet. Une nouvelle revue en trouvera sans doute d'autres, en moindre nombre ; je ne peux pas promettre qu'elle close la version.

### 2.12 Repère du 30.1.2027

- C3 ne sera probablement plus la branche qui tient ce repère, puisque six branches la précèdent. **Mieux que le repli** : la ligne « Sources » de `CLAUDE.md` entre dès C1.
- Le contrôle du 20.1.2027 porte alors sur la fusion de **C1**. Repli inchangé : correctif rapide `claude:` pour cette ligne.
- La phrase du document (art. 104(7)) n'a pas d'échéance. La veille du 30.1.2027 reste due quel que soit l'état des branches.
- Aucun calcul n'en dépend : le moteur applique déjà le texte 2026/269 à cette date.

---

## 3. Issues à créer (31)

**Forme commune**, à poser par la session.
- **En-tête** : `> *Rédigée par la session principale (IA), sur une décision du mainteneur prise en seconde séance de la seconde revue de version 4.0.0 (26/12/2026, PR #688).*`
- **Pied** : « Preuves et solutions : `docs/revues/20261226-revue-version-4.0.0-2/<rapport>`. Plan : `architect-4-plan-etendu.md`, même dossier. »
- **Libellés** : `ready-for-agent`, avec `bug` (défaut) ou `enhancement` (décision reconfirmée ou renversée).
- **« Visa »** : visa exprès du mainteneur sur un tableau avant / après, obtenu avant tout commit du code sur la branche de travail.
- Remplacer N1 à N31 par les numéros GitHub.

### Branche C2

**N1 — Batterie sous Windows : refuser un relevé non rattaché à ses références, et contrôler le bilan des tests (CV-51, CV-52)** · `enhancement` · `audit-8`, N8-1 et N8-2
- **Constat** : le même relevé est refusé avec l'historique complet et accepté avec un clone superficiel. La batterie unitaire rend le code 0 alors que des blocs n'ont pas tourné.
- **Correction** : refus si l'accord aux références n'est pas vérifiable ; bilan contrôlé par le juge ; échec du lanceur sans fichier de test ; paquets installés par le hook.
- **Critères**
  - [ ] SHA inconnu, git absent ou `git status` en échec : refus, remède dans le message (`git fetch --unshallow` ou `--references`) ; les tests qui attendent aujourd'hui l'acceptation sont repris
  - [ ] ligne TOTAL exigée, nombre d'assertions non nul, « [saute] » listés et refusés hors d'une liste admise ; cas négatif pour chacun
  - [ ] `test_unitaires.R` sans fichier de test : code non nul
  - [ ] `preparer_r.sh` installe `shiny` et `plotly` sous Linux, y compris quand R est déjà présent
  - [ ] ADR 0006 annoté
- **Dépend de** : #701. Aucun résultat ne change.

### Branche C2-1

**N2 — CI : lancer les tests quand une PR change un document qu'ils lisent (CV-53)** · `enhancement` · `audit-8`, N8-3
- **Constat** : une PR documentaire est verte, et casse après la fusion des tests qui lisent `docs/`.
- **Correction** : chemins lus par les tests ajoutés au filtre `moteur` de `ci.yml`.
- **Critères**
  - [ ] liste établie par recherche dans `tests/` ; au moins `docs/latex/`, `docs/tableaux/`, `docs/specifications/`, `docs/revues/`
  - [ ] les deux cas du rapport déclenchent les tests
- **Dépend de** : rien ; avant la cible de l'étiquette (ADR 0021). Aucun résultat ne change.

**N3 — Tests : vérifier que chaque argument de `run_engine()` est transmis (CV-50)** · `bug` · `audit-9`, N9-3 ; `audit-1`, m-3
- **Constat** : ordre des années, marge, barème du jackknife et graine du rapport de vraisemblance peuvent cesser d'être transmis sans qu'aucune batterie échoue. Le moteur livré est juste.
- **Correction** : un fichier de test de transmission.
- **Critères**
  - [ ] une valeur non par défaut par argument, comparée à l'appel direct de la fonction qui la reçoit
  - [ ] les quatre mutants du rapport font chacun échouer un test
  - [ ] l'ECHEC d'« Amplitude du volume » et celui des doublons sont testés
- **Dépend de** : rien. Aucun résultat ne change.

**N4 — Contrôles : un cas négatif par garde relevée, dans cinq scripts (CV-54)** · `enhancement` · `audit-8`, N8-4
- **Constat** : des gardes refusent bien, mais aucun test ne verrait leur disparition.
- **Correction** : un cas négatif par garde citée, dans `concordance_doc_moteur.R`, `juger_batterie_windows.R`, `patcher_reference.R`, `regenerer_et_rendre_compte.R` et `comparer_references.R`.
- **Critères**
  - [ ] chaque garde du rapport, neutralisée seule, fait échouer un test
  - [ ] les gardes que le rapport n'a pas éprouvées directement le sont
- **Dépend de** : N1. Aucun résultat ne change.

**N5 — `tableau_levee_mw04.R` : figer le moteur « après » et ajouter des cas négatifs (CV-55)** · `bug` · `audit-8`, N8-5
- **Constat** : le script certifie un tableau versé, cité par l'ADR 0005, sans cas négatif ; relancé à la tête, il échoue.
- **Correction** : moteur « après » figé à `f9eaff76`, cas négatifs ajoutés.
- **Critères**
  - [ ] moteurs extraits par SHA et contrôlés par md5
  - [ ] fichier écrit seulement si tous les contrôles passent
  - [ ] le tableau versé est retrouvé ; tout écart est expliqué
- **Dépend de** : rien. Aucun résultat ne change.

**N6 — Test des gardes d'écriture : couvrir les 27 scripts de mesure (CV-46)** · `bug` · `audit-7`, N7-1
- **Constat** : 20 scripts sur 27 sont contrôlés, et rien ne signale un oubli.
- **Correction** : sept scripts inscrits, assertion de complétude.
- **Critères**
  - [ ] balayage de `tests/*.R` comparé à la liste, deux exemptions nommées
  - [ ] garde neutralisée dans l'un des sept : le test échoue ; script fictif non inscrit : le test échoue
- **Dépend de** : rien. Aucun résultat ne change.

### Branche C2-2

**N7 — p-value Monte-Carlo : compter les simulations égales à l'observé à 1e-12 près (CV-19)** · `bug` · `audit-2`, N2-1 ; `audit-5`, N5-1 ; `actuary-6`, § 2
- **Constat** : une simulation égale à l'observé peut être manquée au dernier bit d'arrondi. La p est alors trop petite ; en réserve n° 2, un `ECHEC` peut remplacer une `ALERTE`.
- **Correction** : aplatir l'observé et les simulations par `engine_aplatir_ex_aequo()`, du même geste dans `engine_p_mc()` et `.engine_minp_rangs()`.
- **Critères**
  - [ ] coin 7 × 7, graine 12 : p = 0,050, `ALERTE` ; Smirnov à T = 11
  - [ ] rang de la famille divisé par N égal à la p, sur un cas à égalités perturbées
  - [ ] assertion de `test_plancher_mc.R` qui figeait le défaut réécrite (0,021)
  - [ ] à T = 8, énumération des valeurs des statistiques discrètes gardée en test : aucune égalité perdue
  - [ ] sept références inchangées ; tableau avant / après, visa d'`actuary` et **visa**
  - [ ] document : formule de la p, réserve sur les niveaux publiés de la corrélation
- **Dépend de** : N3, N4.

**N8 — Test des suites : pas de p Monte-Carlo quand des années sont à la médiane (CV-24)** · `bug` · `audit-2`, N2-2 ; `actuary-6`, § 3
- **Constat** : deux années au même ratio médian font compter l'observé sur 6 années et les simulations sur 8. Le taux de fausse alerte passe de 0,06 à 0,20 au seuil 0,10.
- **Correction** : statistique Monte-Carlo non définie, avec son motif, comme pour Cox-Stuart.
- **Critères**
  - [ ] condition `n1 + n2 < 2 * floor(T / 2)` pour les ratios, les résidus et la ligne de Merz-Wüthrich
  - [ ] une égalité loin de la médiane garde sa p ; la p exacte à π̂ constant reste attribuée
  - [ ] jeu du rapport : `ALERTE` devient `INFO` ; références inchangées ; tableau et **visa**
  - [ ] fiche des suites complétée
- **Dépend de** : N7.

**N9 — Mann-Kendall : loi exacte jusqu'à 49 années (CV-34)** · `bug` · `audit-3`, N3-3 ; `actuary-6`, § 7
- **Constat** : au-delà de 12 années, la ligne annonce une loi exacte alors que le verdict vient de la simulation. La borne n'a aucun motif statistique.
- **Correction** : borne portée à 49, à π̂ constant et sans ex aequo.
- **Critères**
  - [ ] égalité à `cor.test(method = "kendall", exact = TRUE)` à T = 8, 12, 13, 15, 20, 30 et 49
  - [ ] `loi` ne dit plus « exacte » avec ex aequo ni au-delà de 49 ; la raison est donnée
  - [ ] commentaire « cout combinatoire inutile » retiré ; tableau 1 du document à jour
  - [ ] références inchangées ; tableau à T ≥ 13 et **visa**
- **Dépend de** : N8.

**N10 — Rapport de vraisemblance : LR nul quand les volumes sont constants (CV-32)** · `bug` · `audit-3`, N3-1 ; `actuary-6`, § 7
- **Constat** : la ligne écrit « LR = 0 » pour une statistique non nulle, et peut y joindre une fausse incompatibilité du modèle.
- **Correction** : LR nul dans la bande des volumes constants, à l'observé et dans les simulations ; texte neutre ailleurs.
- **Critères**
  - [ ] « LR = 0 » seulement si LR vaut 0 ; test qui figeait le texte réécrit
  - [ ] graphique de la surface : plus de titre « au bord » à volumes constants
  - [ ] diagnostic sans verdict ; références inchangées ; tableau validé par `actuary`
- **Dépend de** : rien.

**N11 — Test d'équivalence : marge écrite telle que saisie, loi dite approchée (CV-35, CV-36)** · `bug` · `audit-3`, N3-4 et N3-5
- **Constat** : une marge de 12,5 % est écrite « 12 % » ; l'aide de saisie dit « test exact » quand le moteur dit « loi approchee ».
- **Correction** : marge écrite telle quelle ; aide réécrite.
- **Critères**
  - [ ] 10, 7, 12,5, 9,5 et 29 % écrits justes ; attendu du test écrit en dur
  - [ ] aide : loi approchée dans les deux cas ; texte lu par `actuary`
  - [ ] références inchangées
- **Dépend de** : rien. Aucun résultat ne change.

### Branche C2-3

**N12 — Lecture CSV : refuser un fichier dont les lignes ne se lisent pas une à une (CV-20, CV-25)** · `bug` · `audit-4`, N4-1 ; `audit-1`, N1-1
- **Constat** : un guillemet isolé dans une note fait disparaître des années ; dans `usp_lire_vecteur()`, une virgule décimale en ajoute. σ_USP est rendu sans message.
- **Correction** : contrôle unique dans le moteur, employé par l'application, le README et `usp_lire_vecteur()`.
- **Critères**
  - [ ] refus motivé : champ sur plusieurs lignes, nombre impair de guillemets, octet nul, ligne de longueur différente où qu'elle soit
  - [ ] le motif dit qu'une note de deux lignes se met dans un classeur (N16)
  - [ ] `lire_tableau()` et l'exemple du README ne portent plus de recette propre
  - [ ] fichiers du dépôt et exports lus à l'identique ; tableau et **visa**
- **Dépend de** : rien.

**N13 — Triangle : refuser un fichier sans ligne d'en-tête (CV-21)** · `bug` · `audit-4`, N4-2 ; `actuary-6`, § 4
- **Constat** : la première année d'accident est prise pour l'en-tête et perdue ; σ_USP est faux, sans signal.
- **Correction** : si tous les en-têtes de développement sont des nombres, leur pas doit être constant (à 1e-9 près) et strictement positif ; sinon refus.
- **Critères**
  - [ ] admis : 0…7, 1…8, 12, 24…, 0,5, 1,5…, `j0`…, « 3+ » ; refusés : montants, ordre décroissant, valeurs égales, année manquante
  - [ ] motif d'`actuary` ; CSV et classeur
  - [ ] en-têtes de 1900 à 2100 : avertissement de lecture, sans refus ; aide et document disent qu'un triangle transposé n'est pas reconnu
  - [ ] tableau et **visa**
- **Dépend de** : rien.

**N14 — Classeur altéré : vérifier la somme de contrôle à la lecture (CV-27)** · `bug` · `audit-4`, N4-3
- **Constat** : un octet altéré change une valeur lue, sans message.
- **Correction** : somme de contrôle CRC-32 et taille des parties lues vérifiées, en R de base.
- **Critères**
  - [ ] classeur altéré refusé ; les 38 classeurs et les exports admis ; durée sur le plus gros fichier donnée
  - [ ] partie présente deux fois, ou sous deux casses : refus
  - [ ] pas de `memDecompress()` ; tableau et **visa** ; ADR 0020 annoté
- **Dépend de** : rien.

**N15 — Classeur : refuser une première feuille masquée et nommer la feuille lue (CV-28)** · `bug` · `audit-4`, N4-4
- **Constat** : les données d'une feuille masquée sont calculées à la place de la feuille visible.
- **Correction** : refus qui nomme la feuille ; feuille lue nommée à l'import dès qu'il y en a plusieurs.
- **Critères**
  - [ ] `hidden` et `veryHidden` refusés quand la feuille est celle qui serait lue ; autre feuille masquée sans effet
  - [ ] message vu à l'écran ; tableau et **visa** ; ADR 0020 annoté
- **Dépend de** : N14.

**N16 — Classeur : admettre une note de deux lignes écrite par LibreOffice (CV-29)** · `bug` · `audit-4`, N4-5 ; `actuary-6`, § 5
- **Constat** : le saut de ligne est écrit `&#10;`, forme refusée dans tout le classeur ; le conseil affiché ne sert à rien.
- **Correction** : `&#9;` et `&#10;` admis et décodés ; toutes les autres références restent refusées.
- **Critères**
  - [ ] même résultat que le caractère écrit en clair, y compris pour les refus d'en-tête coupé
  - [ ] `&#13;`, U+FEFF, blancs Unicode et lettres refusés
  - [ ] document : l'hypothèse « aucun écrivain » remplacée par le fait mesuré ; ADR 0020 annoté ; tableau et **visa**
- **Dépend de** : N15.

### Branche C2-4

**N17 — Grille : une année retirée ne doit plus entrer dans le calcul (CV-22)** · `bug` · `audit-6`, N6-1
- **Constat** : après « Retirer » puis « Ajouter », la case est vide à l'écran et l'ancienne valeur entre dans σ_USP.
- **Correction** : `version_grille()` incrémentée par les deux boutons.
- **Critères**
  - [ ] retrait, ajout, clic sans liaison : refus, `run_engine()` non appelé
  - [ ] double ajout : ligne vide
  - [ ] scénarios du rapport rejoués au navigateur, au repos et pendant un calcul
- **Dépend de** : N12. Le moteur ne change pas.

**N18 — Changement d'annexe : ne plus calculer sur l'ancien segment (CV-23)** · `bug` · `audit-6`, N6-2
- **Constat** : l'écran montre XIV-1, σ_USP est celui de XIV-3, et le refus dû en XIV-1 n'a pas lieu.
- **Correction** : clé annexe-segment contrôlée au clic ; méthode, annexe et segment affichés dans l'État.
- **Critères**
  - [ ] clé d'une autre annexe, absente ou vide : refus motivé, moteur non appelé
  - [ ] scénarios du rapport rejoués au navigateur
  - [ ] l'État dit « calcul refusé » après un refus
- **Dépend de** : N17. Le moteur ne change pas.

**N19 — Personnalisation : une case par ligne et une sélection stable (CV-38, CV-42)** · `bug` · `audit-6`, N6-3 ; `app-review-1`, I-2
- **Constat** : deux cases décochées de suite font clignoter le panneau sans fin ; choisir « ratios » fait disparaître le test.
- **Correction** : sélection lue par `isolate()` ; bouton de base supprimé ; aide réécrite.
- **Critères**
  - [ ] deux clics à 60, 300 et 500 ms : état final juste, panneau stable
  - [ ] « Tout conserver » : 54 cases, 54 lignes
  - [ ] aide sans « p asymptotiques valides », avec la règle R15 ; texte lu par `actuary`
  - [ ] ADR 0009, point 5, annoté
- **Dépend de** : rien. Aucun résultat ne change.

**N20 — Signaler un résultat périmé, et identifier les exports CSV (CV-40)** · `enhancement` · `audit-6`, N6-5 ; `app-review-1`, I-6
- **Constat** : seul un α modifié est signalé. Un CSV isolé ne dit ni méthode, ni segment, ni date.
- **Correction** : signal étendu à toute entrée différente de celle du calcul ; CSV nommés comme le rapport figé (méthode, segment, horodatage), colonnes inchangées.
- **Critères**
  - [ ] signal pour données, méthode, segment, date, déclarations, T, B, graine et marge ; répété en tête des onglets ; levé si l'entrée revient à sa valeur
  - [ ] aucune comparaison vide ; aucun calcul dans `app.R`
- **Dépend de** : N18. Aucun résultat ne change.

**N21 — Statut d'import : ne dire que ce qui concerne la lecture du fichier (CV-44)** · `bug` · `app-review-1`, I-4
- **Constat** : un bandeau rouge dit les données non valides après un calcul abouti.
- **Correction** : statut limité à la lecture, attaché à sa méthode.
- **Critères**
  - [ ] import avant déclaration de la nature, puis calcul : aucun bandeau rouge
  - [ ] import d'un triangle, puis retour aux primes : statut absent
- **Dépend de** : N12, N15. Aucun résultat ne change.

### Branche C2-5 (avec #686)

**N22 — Rapport figé interactif : graphiques entiers à l'impression (CV-41)** · `bug` · `app-review-1`, I-1
- **Constat** : enregistré en PDF, le rapport perd le bord droit des graphiques, dont l'année la plus récente.
- **Correction** : règles d'impression de l'application portées dans le rapport ; avertissement près de la case.
- **Critères**
  - [ ] règles et script écrits une seule fois ; aucune ressource externe
  - [ ] PDF A4 des trois méthodes : rien de coupé, à droite ni entre deux pages
- **Dépend de** : N23. Aucun résultat ne change.

**N23 — Surface de l'objectif : pleine largeur (CV-43)** · `bug` · `app-review-1`, I-3
- **Constat** : jusqu'à 1 366 px, la graduation 150 se lit « 50 » et le titre de l'axe manque.
- **Correction** : pleine largeur, coupe et profil dessous.
- **Critères**
  - [ ] lisible à 960, 1 280, 1 366 et 1 920 px, à l'écran et imprimée
- **Dépend de** : rien. Aucun résultat ne change.

**N24 — Régressions par colonne : dire lesquelles ne sont pas tracées (CV-39)** · `bug` · `audit-6`, N6-4 ; `app-review-1`, I-5
- **Constat** : au-delà de neuf colonnes, des colonnes testées ne sont pas dessinées ; le document dit le contraire.
- **Correction** : mention à l'écran et au rapport ; phrase du document corrigée (en C3, avec N29).
- **Critères**
  - [ ] triangle 15 × 15 : colonnes non tracées nommées ; à T = 8, aucune mention
  - [ ] une colonne à montants constants ne fait plus perdre le graphique
- **Dépend de** : rien. Aucun résultat ne change.

**N25 — Bandes à 90 % : dire laquelle se lit (CV-45)** · `enhancement` · `app-review-1`, I-7 ; `actuary-6`, § 9.1
- **Constat** : deux bandes se contredisent sur un cas de référence ; l'écran ne tranche pas, le document oui.
- **Correction** : une phrase sous H2 et H3 et au rapport, selon le cas.
- **Critères**
  - [ ] trois textes d'`actuary`, relus par une autre consultation ; choix fait sur les champs du moteur, sans calcul
  - [ ] les trois cas vus à l'écran
- **Dépend de** : #698. Aucun résultat ne change.

### Branche C2-6 (avec #694 et #702)

**N26 — Empreinte du résultat : la même pour le même calcul (CV-26, CV-48)** · `bug` · `audit-1`, N1-2 ; `audit-9`, N9-1
- **Constat** : l'empreinte change selon l'option `scipen`, après l'affichage d'un graphique, ou selon qu'un argument est entier ou non.
- **Correction** : `scipen` et `digits` fixés dans `.engine_point_decimal()` ; empreinte calculée sur une forme canonique.
- **Critères**
  - [ ] même empreinte : après `plot_qqnorm()` à δ̂ intérieur, entiers ou doubles, `scipen` à 999 et −10, locales C et UTF-8, relecture d'un `.rds`
  - [ ] un nombre ou un texte changé change l'empreinte
  - [ ] options de l'appelant restaurées ; références inchangées ; objet du moteur inchangé
  - [ ] ADR 0009 annoté : les empreintes de résultat des rapports déjà produits ne sont plus comparables
- **Dépend de** : rien. Aucun résultat ne change.

**N27 — Série `ts` ou matrice à une colonne : la lire comme un vecteur (CV-49)** · `bug` · `audit-9`, N9-2 ; `audit-1`, m-1
- **Constat** : une série `ts` est refusée en session neuve, ou calculée avec une ligne de H1 perdue, selon ce qui a été calculé avant.
- **Correction** : classe et attributs retirés à l'entrée.
- **Critères**
  - [ ] `ts`, matrice à une colonne, triangle `mts` : objet identique à celui des valeurs simples, session neuve ou non
  - [ ] type entier ou double conservé, pour ne pas toucher `premium_interieur`
  - [ ] complexe ou liste : `ok = FALSE`, sans erreur R
  - [ ] références inchangées ; tableau et **visa** (un refus devient un σ_USP, une ligne retrouve son verdict)
- **Dépend de** : rien.

**N28 — Ligne « Cellule aberrante » : décrire la statistique à l'endroit et nommer la cellule (CV-30, CV-31)** · `bug` · `audit-5`, N5-2 et N5-3 ; `actuary-6`, § 6.1
- **Constat** : le commentaire dit « plus petit residu » quand il s'agit de la plus petite p-value ; la cellule n'est plus nommée, contrairement au document.
- **Correction** : texte d'`actuary`, qui nomme la cellule ; la décision Q-3 de #514 est renversée sur ce point.
- **Critères**
  - [ ] deux phrases, 400 caractères au plus ; `reserve2` : cellule (0, 2) ; proposition omise si la statistique n'est pas définie
  - [ ] patch de `reserve2` et `reserve2_trapeze`, aucun nombre changé
  - [ ] document en C3 : le graphique d'influence peut désigner une autre cellule
- **Dépend de** : N4. Aucun résultat ne change.

### Branche C3

**N29 — Document : quatre phrases fausses sur le moteur, et écart à la formule (G5) de Mack (CV-37, CV-47)** · `bug` · `audit-3b`, N3-6 ; `actuary-6`, § 6.2 et 7
- **Constat** : quatre phrases des fiches Grubbs, centrage, Spearman et variance unitaire sont fausses. La fiche de la corrélation cite (G5) sans dire que l'outil écarte la paire à deux facteurs.
- **Correction** : textes d'`actuary` ; calcul inchangé, écart déclaré et motivé.
- **Critères**
  - [ ] quatre phrases reprises, dont la tolérance du centrage, à contrôler
  - [ ] `mw:m3cor` : écart, motif, 0,359 au lieu de 0,269
  - [ ] phrases que C2-4 à C2-6 ont rendues fausses reprises : cellule aberrante, régressions, empreinte
  - [ ] phrase sur le profil en γ (N30)
- **Dépend de** : N7, N24, N26, N28. Aucun résultat ne change.

### Hors plan, et lot

**N30 — Profil de vraisemblance en γ : ajouter les deux bornes de δ (CV-33, correction remise)** · `bug` · `audit-3`, N3-2 ; `actuary-6`, § 7
- **Constat** : le profil en γ n'est pas toujours un minimum (écart jusqu'à 0,09 à T = 8). Rien ne l'affiche ni ne l'utilise.
- **Correction, remise au prochain commit qui régénère les références** : δ = 0 et δ = 1 ajoutés aux candidats.
- **Critères**
  - [ ] dès maintenant : test en échec attendu (C2-1), phrase au document (C3)
  - [ ] à la correction : test contre une grille, marque retirée, cinq références lognormales régénérées par la CI
- **Place** : hors plan. Un patch de texte n'est pas une régénération.

**N31 — Lot des défauts mineurs de l'audit complet (26/12)** · `bug`
- 75 défauts à corriger, 40 écartés : `architect-4-plan-etendu.md`, § 4.
- **Critères**
  - [ ] une case par branche, de C1 à C3, cochée avec son SHA
  - [ ] les commentaires de `R/engine.R` tiennent en un commit, avec ceux de #705
  - [ ] les 40 écartés ont leur ligne dans la PR #688
- **Répartition** : « Refs » dans chaque branche ; fermeture en C3. Aucun résultat ne change.

---

## 4. Tri des 115 défauts mineurs de l'étape 7

**Critère, celui de votre décision** : corriger ce qui est faux ou périmé, écarter le reste. J'y range aussi un contrôle qui ne peut pas échouer ou qui accepte une entrée vide : il annonce une vérification qu'il ne fait pas. Six lignes s'en écartent, marquées « par exception », parce que la correction voisine touche le même code.

**Lecture** : le numéro est celui du rapport (`audit-3b`, m-11 → « 3b m-11 »). « Écarter » : une ligne sous « Constats mineurs écartés (ADR 0018) » de la PR #688.

| Rapport | Relevés | Corriger | Écarter |
|---|---|---|---|
| `audit`, lot 1 | 10 | 4 | 6 |
| lot 2 | 5 | 2 | 3 |
| lot 3 (3 et 3b) | 15 | 12 | 3 |
| lot 4 (4 et 4b) | 17 | 13 | 4 |
| lot 5 (5 et 5b) | 13 | 9 | 4 |
| lot 6 | 12 | 8 | 4 |
| lot 7 (7 et 7b) | 14 | 8 | 6 |
| lot 8 | 11 | 8 | 3 |
| lot 9 | 7 | 6 | 1 |
| `app-review` | 11 | 5 | 6 |
| **Total** | **115** | **75** | **40** |
- **Par branche** : C1, 1 ; C2, 8 ; C2-1, 37 ; C2-2, 1 ; C2-3, 2 ; C2-4, 5 ; C2-5, 4 ; C2-6, 6 ; C3, 11. Total : 75.
- **Doublons entre rapports**, comptés chacun : 3 m-10 et 9 m-6 ; 6 m-4 et 8 m-9 ; 5 m-3 et 6 m-6 ; 8 m-10 et 9 m-5.
- **Hors décompte** : les quatre mineurs de l'audit de #677, déjà traités par le visa ou la consignation ; le texte de l'amplitude des volumes (question du lot 1, tranchée par `actuary`, faite avec #694) ; la borne haute de B (question du lot 6), à laisser.

| Défaut | Objet | Sort | Motif |
|---|---|---|---|
| 1 m-1 | `xt`, `yt` : matrice, `ts`, complexe → « défaut de calcul » ou erreur R | **C2-6** | contredit le contrat `ok = FALSE` sans erreur ; même geste que CV-49 |
| 1 m-2 | amplitude imprimée 10.00 avec OK pour 9,9996 | écarter | arrondi d'affichage au ras du seuil ; verdict juste |
| 1 m-3 | aucun test ne voit l'ECHEC d'« Amplitude » ni des doublons | **C2-1** | par exception : compris dans la décision CV-50 |
| 1 m-4 | `texte670()` ne décode pas `\uXXXX` | **C2-1** | le test annonce un contrôle qu'il ne fait pas sur 364 accents |
| 1 m-5 | « limites » du test de péréquation : seul l'alias est cité | écarter | aucune des formes absentes n'est dans le code |
| 1 m-6 | `m$sigma_standard` lu par `$` (l. 19717) | écarter | objet altéré seulement (même motif que T m-3) |
| 1 m-7 | arguments jamais lus (`alpha`, `Sj1`…) | écarter | rien de faux ; toucherait des signatures |
| 1 m-8 | en-têtes périmés de deux fichiers de test | **C2-1** | périmé |
| 1 m-9 | `test_anti_bruit.R` ne dit pas les cas non couverts | écarter | omission ; aucune chaîne ne change dans ces cas (mesuré) |
| 1 m-10 | « T = 1e+05 » dans un motif | écarter | valeur exacte, notation seulement |
| 2 m-1 | valeurs d'Anscombe-Glynn et de Rosner sans test | écarter | formules justes (recalculées) ; amélioration |
| 2 m-2 | `R/engine.R:4648-4657`, somme(z²) − T et décompte | **C2** | périmé |
| 2 m-3 | `verbose` d'`usp_ajuster()` jamais lu | écarter | comme 1 m-7 |
| 2 m-4 | `R/engine.R:3045`, « version Lilliefors » | **C2** | faux |
| 2 m-5 | `dw_p_exacte()` rend 0 sous 1e-10 environ | écarter | écart sous 1e-10 ; aucun verdict n'en dépend |
| 3 m-1 | D'Agostino : « T = 8 < 8 » | **C2-6** | texte faux (appel direct) |
| 3 m-2 | seuil de la constante imprimé « 0 % » (l. 6966) | **C2-6** | texte faux ; à faire avec les patchs, le format pouvant toucher les références |
| 3 m-3 | `.tex` 20386, famille E. absente à T = 6 et 7 | **C3** | ne vaut que pour α ≤ 0,20 |
| 3 m-4 | volumes constants : graphique titré « delta est AU BORD » | **C2-2** | faux ; même bande que CV-32 |
| 3 m-5 | `.tex` 12716, vraisemblance « monotone » | **C3** | contredit par la mesure |
| 3 m-6 | `T` d'`engine_contours_cook()`, deux champs non lus | écarter | comme 1 m-7 |
| 3 m-7 | listes de références incomplètes dans trois tests | **C2-1** | périmées depuis l'ajout de deux cas |
| 3 m-8 | trois commentaires de test | **C2-1** | périmés |
| 3 m-9 | « 1 - delta = … » imprime une valeur d'optimiseur | écarter | cas jamais observé |
| 3 m-10 | avertissements « NaNs produced », volumes de 1 à 10⁷ | écarter | résultat juste ; origine donnée par 9 m-6 |
| 3b m-11 | `.tex` 12859, σ_W « polynôme en ln T » | **C3** | c'est ln σ_W |
| 3b m-12 | `.tex` 14158-14160, t observés du centrage | **C3** | valeurs périmées, signe contredit |
| 3b m-13 | Smirnov : p dite exacte, asymptotique dès 100 par groupe | **C3** | limite à écrire au document (T ≥ 200, diagnostic) |
| 3b m-14 | `loi` : « hétéroscédastiques » à π̂ constant (l. 8235) | **C2-6** | texte restitué faux ; même patch que #694 |
| 3b m-15 | `R/engine.R:4121-4125` et `8015-8018` | **C2** | périmés depuis #514 |
| 4 m-1 | partie présente deux fois dans l'archive : la dernière est lue | **C2-3** | valeur lue à tort ; avec CV-27 |
| 4 m-2 | `engine_ecrire_xlsx()` supprime l'ancien fichier avant d'écrire | écarter | sans effet dans l'application ; amélioration |
| 4 m-3 | `engine_ecrire_csv()` : dates en jours, « égale à `write.csv()` » | **C2** | l'en-tête dit faux ; commentaire corrigé, code inchangé |
| 4 m-4 | colonne-matrice perdue ou lignes doublées | écarter | aucun export n'en porte |
| 4 m-5 | deux motifs : la lecture pourrait « figer » l'application | **C2-3** | faux depuis #604 ; texte affiché |
| 4 m-6 | trois commentaires et `LISEZMOI.md` des classeurs | **C2** | périmés |
| 4 m-7 | suites `_xHHHH_` non échappées | écarter | exports non concernés |
| 4 m-8 | motif citant toutes les années non consécutives | écarter | exact ; confort |
| 4 m-9 | deux résultats `identical()`, deux empreintes | **C2-6** | levé par CV-48 ; cas de test |
| 4b m-10 | `cook_calcule153()` cherche une minuscule | **C2-1** | condition toujours fausse |
| 4b m-11 | test « reserve2 sans triangle » : autre erreur | **C2-1** | ne contrôle pas ce qu'il annonce |
| 4b m-12 | « r >= 5 » essayé à 50 seulement | **C2-1** | ne contrôle pas ce qu'il annonce |
| 4b m-13 | `kkt_au_moins_un` absent ou `NA` jamais essayé | **C2-1** | par exception : garde sans cas négatif, même famille que CV-54 |
| 4b m-14 | clauses comparant la fonction à elle-même | **C2-1** | ne peuvent pas échouer |
| 4b m-15 | processus fils en erreur affiché « [saute] » ; quatre sauts muets | **C2** | le bilan de CV-52 lit ces lignes |
| 4b m-16 | trois libellés plus larges que le contrôle | **C2-1** | faux |
| 4b m-17 | six commentaires de test | **C2-1** | périmés |
| 5 m-1 | colonne à C(i,j) constant : tout le graphique des régressions perdu (l. 19094) | **C2-5** | test de code faux ; même graphique que CV-39 |
| 5 m-2 | assertion « sans T-1 » (l. 894-898) | **C2-1** | ne peut pas échouer |
| 5 m-3 | `r$parametre` lu par complétion, cinq endroits | **C2-1** | comparaison vide possible |
| 5 m-4 | `.tex` 19279, « chaque paire » | **C3** | même phrase que CV-47 |
| 5 m-5 | quatre fonctions sans appel hors des tests | écarter | rien de faux |
| 5 m-6 | champ `avertissements` absent d'un retour | écarter | aucun lecteur |
| 5 m-7 | un commentaire et deux titres de test | **C2-1** | périmés |
| 5 m-8 | motif imprimant une MSEP de bruit | écarter | choix déjà pris (#192) |
| 5 m-9 | assertion sur une durée d'une seconde | écarter | fragile, rien de faux |
| 5b m-10 | `.tex` 19203-19221, homogénéité | **C3** | condition du code non dite, contraire affirmé |
| 5b m-11 | `.tex` 19256 et 16275 | **C3** | vrai sur un carré seulement |
| 5b m-12 | `.tex` 17001 et 17443, trapèze 8 × 6 | **C3** | faux ; textes d'`actuary` (rapport 6, § 10) |
| 5b m-13 | `.tex` 19467, « au plus 0,04 » | **C3** | faux sur cinq cellules |
| 6 m-1 | ronds aux bouts des lignes de repère (Cook, σ) | **C2-5** | points affichés qui n'existent pas |
| 6 m-2 | valeurs tracées en plotly sans test (13 mutations sur 16) | écarter | valeurs justes ; le plus utile des écartés |
| 6 m-3 | contrôle de la virgule court-circuité si plotly est là (#236) | **C2-1** | sans effet en CI |
| 6 m-4 | « attendu en CI, issue #53 » | **C2-1** | périmé |
| 6 m-5 | « les 35 autres à leur valeur » | **C2-1** | 28 comparées |
| 6 m-6 | durée d'une seconde ; `$parametre` | **C2-1** | `$parametre` avec 5 m-3 ; la durée reste |
| 6 m-7 | `1e+05` et T « 8,0000 » dans le rapport figé | écarter | valeurs exactes, fixées par un test |
| 6 m-8 | valeur retirée annoncée à sept chiffres | **C2-4** | seule trace, inexacte ; même bouton que CV-22 |
| 6 m-9 | « Aucun calcul lance » après un refus | **C2-4** | faux ; bloc État (CV-23) |
| 6 m-10 | 30 classes en PNG, 40 en plotly | écarter | rien de faux |
| 6 m-11 | « 2k/T », « 4/T », « 2/n_j » en dur | écarter | exacts |
| 6 m-12 | commentaire d'`app.R:430` | **C2-4** | faux |
| 7 m1 | outils de tranches : bilan favorable sur zéro sortie | **C2-1** | comparaison vide ; servent à la relance de #677 |
| 7 m2 | `puissance_t8.R` : contrôle sur 0 réplication | écarter | rattrapé par un autre contrôle ; script cité par des relevés |
| 7 m3 | `constats_puissance_t8.R` : empreintes vides | écarter | amélioration |
| 7 m4 | renvoi à deux lignes du `.tex`, imprimé | **C2-1** | faux |
| 7 m5 | confirmation à 80 000 jeux sans option | écarter | déclaré ; le md5 du script est contrôlé par un autre script |
| 7 m6 | `mesure_courbure_delta_158.R` : sortie par défaut | écarter | un fichier existant est refusé |
| 7 m7 | `mesure_dw_rho_negatif_t8.R` : listes recopiées | écarter | rien de faux |
| 7b m8 | `mesure_b_dossier_t8.R` : « six cas » | **C2-1** | faux, imprimé |
| 7b m9 | `constats_puissance_t8.R:2461`, verdict d'ESD | **C2-1** | faux, imprimé |
| 7b m10 | même script, l. 1300, ligne Shapiro-Wilk retirée | **C2-1** | faux, imprimé |
| 7b m11 | `grille_regime_t8.R:1254`, « Holm (22) » | **C2-1** | faux, imprimé |
| 7b m12 | `taux_franchissement_reperes.R:71-73`, règle R4 | **C2-1** | périmé |
| 7b m13 | trois renvois à une ligne qui a bougé | **C2-1** | faux |
| 7b m14 | nom de fonction dans `simulation_jm1_trapeze_t8.R` | écarter | fichier figé par son md5 |
| 8 m-1 | juge : `fin` avant `debut`, état « apres » mal placé | **C2** | accepte à tort ; avec #701 |
| 8 m-2 | concordance : `--strcit` ignoré, code 0 | **C2-1** | faux succès ; avec CV-54 |
| 8 m-3 | concordance : 310 chemins lus peuvent tomber à 0 | **C2-1** | comparaison vide |
| 8 m-4 | `controle_doc_nd.R --bloquant` : journal vide, code 0 | **C2-1** | comparaison vide |
| 8 m-5 | mesure du remplissage non lancée, sans « [saute] » | **C2** | le bilan de CV-52 lit cette marque |
| 8 m-6 | `circuit-technique.js` : un lot pris pour la batterie | **C1** | faux succès ; domaine `claude:` |
| 8 m-7 | fiches non dédoublées : modèle et effort non contrôlés | écarter | amélioration |
| 8 m-8 | `controle_blas.R` sans cas négatif suivi | écarter | refuse (exécuté) ; hors des cinq scripts de CV-54 |
| 8 m-9 | trois messages de test | **C2-1** | faux |
| 8 m-10 | cinq commentaires d'outils de test | **C2-1** | périmés |
| 8 m-11 | `bilan_journal.sh` : ligne illisible ignorée | écarter | confort |
| 9 m-1 | `test_defauts_connus.R:699` | **C2-1** | ne peut pas échouer |
| 9 m-2 | `proche(NULL, NULL)` vrai | **C2-1** | comparaison vide |
| 9 m-3 | `echec_attendu()` compte toute erreur | **C2-1** | CV-33 crée un échec attendu |
| 9 m-4 | copie de `.ABREV_FIN_PHRASE` | **C2-1** | périmée |
| 9 m-5 | en-têtes de deux fichiers | **C2-1** | périmés |
| 9 m-6 | 720 avertissements de `usp_hessienne()` | écarter | résultat juste |
| 9 m-7 | triangle `mts` : graphique indisponible | **C2-6** | par exception : même geste que CV-49 |
| I m-1 | bouton « Relancer » loin du haut | écarter | conforme au § 5.1 ; confort |
| I m-2 | progression : « au régime intérieur » même au bord | **C2-4** | se lit comme un fait faux |
| I m-3 | titre d'axe sur la légende après agrandissement | **C2-5** | par exception : à la limite du majeur |
| I m-4 | panneaux bas, losange coupé à 0 | écarter | lisible |
| I m-5 | régressions sans titres d'axes en plotly | **C2-5** | par exception : même graphique que CV-39 |
| I m-6 | motifs « TRUE ou FALSE », écran « Oui / Non » | écarter | exact pour l'appel direct |
| I m-7 | vue Détail sans colonne Estimation | écarter | amélioration |
| I m-8 | segments coupés à 40 caractères | **C2-4** | par exception : même liste que CV-23 |
| I m-9 | avertissement sur une p élevée absent à T = 12 | écarter | exigences § 5.3 : exigé à T = 8, où il est |
| I m-10 | `docs/exigences.md`, § 5, muet sur la date et les déclarations | **C3** | périmé depuis les ADR 0019 et 0022 |
| I m-11 | données de démonstration sans mention | écarter | amélioration |
---

## 5. Points à trancher par le mainteneur

**1. Approuver le plan en neuf branches ?**
- **(a) Oui, neuf branches de cinq issues** — *recommandé*. Chaque PR reste relisible et l'interface se juge en deux fois.
- (b) Huit branches : C2-4 et C2-5 réunies, dix issues. Une revue finale de moins, mais une branche plus longue à relire, et un bilan obligatoire.
- (c) Huit branches : C2-4 réduite à N17 et N18, le reste de l'interface (N19 à N25) remis après l'étiquette, #686 revenant en C3. Plus court ; l'état étiqueté garde des défauts que vous avez décidé de corriger.

*L'approbation couvre* : les déplacements de #686, #693, #694 et #702 ; trois passages de `docwriter` au lieu d'un, et les phrases isolées remises à C3 ; `coder-approfondi` pour N17 et N18 ; l'ordre qui s'écarte de l'ADR 0018, § 5.1 ; l'avertissement sur les en-têtes en millésimes, conseillé par `actuary` et non tranché en séance (N13) ; le tri des mineurs.

**2. Viser les changements de résultats en une séance par branche ?**
- **(a) Oui** — *recommandé*. Une seule branche éphémère par branche de travail, un commit et un tableau par issue ; trois séances : C2-2 (trois tableaux), C2-3 (cinq), C2-6 (un). Chaque visa reste exprès, préalable et propre à son issue. Un tableau refusé fait refaire ceux qui le suivent. Demande une annotation des ADR 0007 et 0011, qui interdisent aujourd'hui « autre issue » sur cette branche.
- (b) Un par un, règle actuelle : neuf arrêts successifs, et neuf branches distantes à supprimer par vous.

**3. Quel numéro de version ?**
- *Ce que dit la règle* (ADR 0023, 24/12/2026). Le numéro se compare au dernier étiqueté, 4.0.0. Les p-values corrigées sur un domaine étroit relèvent du rang correctif ; les lectures nouvelles (N16, N27), du rang mineur ; le refus d'un fichier mal formé n'est pas une rupture.
- *Ce qu'elle ne tranche pas.* Quelques fichiers **bien formés** seront refusés, y compris quand leur lecture était juste : CSV avec un champ de deux lignes (cas que l'application admettait exprès dans l'en-tête, `app.R:349`), classeur dont la première feuille est masquée, triangle dont une colonne d'année manque. C'est le cas (b) de l'annotation, réservé à votre décision ; à la lettre, un refus d'entrée valable donnerait le rang majeur.
- **(a) Garder 4.1.0** — *recommandé*. Aucun appel de `run_engine()` valable sous 4.0.0 ni aucun objet `usp_engine` ne doit devenir refusé (attendu ; contrôlé par le tableau relancé en C2-6) ; seuls des lecteurs de fichiers refusent plus. Précédent : 3.1.0, rang mineur, comprenait déjà des refus nouveaux de classeurs (#606). L'ADR 0023 est annoté en ce sens et le message de l'étiquette liste ces refus.
- (b) Passer à 5.0.0, relevé en C2. Plus prudent à la lettre ; deux numéros majeurs de suite pour des cas rares.

*La question exacte* : « Un fichier bien formé, lu sous 4.0.0 et désormais refusé par prudence, est-il une rupture de compatibilité (5.0.0), ou un refus de rang mineur (4.1.0), `run_engine()` et ses objets restant compatibles ? »

**4. Faut-il un visa pour CV-22 et CV-23 ?** L'application rendait un σ_USP là où elle refusera le clic.
- **(a) Non** — *recommandé*. Le moteur rend le même résultat pour les mêmes entrées ; c'est la saisie transmise qui était fausse. Précédent : #637, même défaut à l'import, traité sans visa. Le relevé au navigateur, avant et après, est joint à la PR.
- (b) Oui, par la lettre de `CLAUDE.md` (« un σ_USP rendu qui devient un refus ») : un visa de plus, en C2-4, tableau de quelques lignes.

**Déjà réglé, sans question** : CV-33 reste remise (§ 2.10) ; relance de #677 une fois, au gel. **À reposer à l'ouverture de la revue `-3`** : la question laissée ouverte le 26/12 dans l'ADR 0023 (placer l'audit complet avant la première séance).

---

## 6. Ce qui reste à faire sur la présente branche

1. **Réponses au § 5**, notées dans `docs/revue-de-version.md` et dans la PR.
2. **Créer les 31 issues**, puis remplacer N1 à N31 par leurs numéros dans le plan versé.
3. **Commentaires de place** sur #686, #693, #694, #697, #701, #702, #705, et sur #677 et #678 (relance, visas, refus nouveaux).
4. **Colonne « Suite »** de CV-19 à CV-55, et rubrique 4 (tri).
5. **Consignation par `architect`** (Opus, routine) :
   - § 4 : une ligne E-26/12 par constat CV-19 à CV-55, plus les mineurs, l'extension du plan, la calibration ; lignes du 27/12 pour les quatre réponses. E-26/12 (plan, #694) est à annoter : la phrase au document n'a plus lieu d'être ;
   - § 3 : fiche du plan, neuf branches, cases ; repère du 20.1.2027 porté sur C1 ; cases des étapes 7 et 8, et de #677 (mineur m4 de son audit) ;
   - § 5 : couverture ; § 8 : note du jour, l'état restant « en correction » ;
   - ADR 0023, annotation du 26/12 : une ligne, « une branche placée entre C2 et C3 » étant devenue six. Les autres ADR attendent leur branche.
6. **Verser** le présent plan (`architect-4-plan-etendu.md`) et compléter le `README.md` du dossier.
7. **Sauver les scripts des auditeurs avant la fin du conteneur** : ils existent encore aujourd'hui, hors du dépôt, sous `/tmp/claude-0/s/343136038069/scratchpad/` (*vérifié*). À verser dans `mesures/` du dossier de la revue, parce qu'ils servent de cas de test aux branches :
   - C2-1 : `etape7/9/mes/mutants.R`, `mutants2.R`, `etape7/3/mut.R` ;
   - C2-3 : `etape7/4/forge.py`, `act6/r/forge.py` (classeurs forgés) ;
   - C2-4 : `etape7/6/nav.js`, `nav2.js`, `nav3.js`, `nav5.js` ;
   - C2-5 : `etape7/6/valeurs.R` et les scripts d'`etape7/I/scripts/`.
8. **Branches distantes** : suppression de `claude/sauvegarde-677` par vous (refusée à la session, HTTP 403) ; `claude/regeneration-670` attend C2.
9. **#673** : si le réglage est fait, cas négatif ici ; sinon C1.
10. **Corps de la PR** : une seule ligne de fermeture, #703 ; les autres numéros en « Refs » ; « Résultats modifiés : aucun » ; les 40 mineurs écartés ; bilan du journal.
11. **Revue finale** de `bc2c0a61..HEAD` : `audit` en `high` et `/code-review`. Le diff ne porte que sur `docs/`, mais il dépasse les deux fichiers qui en dispenseraient.
12. **Clôture** : état final versé, `docs/revue-de-version.md` retiré, sortie du brouillon, CI verte.

Ni `docwriter`, ni PDF, ni veille, ni gel, ni étiquette. **À la fusion**, C1 s'ouvre.

---

## 7. Retour

- **Statut** : `revue requise` (approbation du plan et trois points).
- **Résultat** : § 2. **Couverture** : 37 constats sur 37, 115 mineurs sur 115, 24 issues au plan précédent : dix dont le sort change ou se précise (§ 1.2), treize inchangées (#673, #675, #676, #689 à #692, #695, #696, #698 à #700, #704), #703 déjà faite. Aucun doublon.
- **Règle d'entrée (ADR 0018)** : les issues découlent de décisions de séance ; indicateur de dette non recalculé, ce n'est pas un point d'étape.

| Conclusion | Preuve | Statut |
|---|---|---|
| La correction de CV-19 ne change aucune des sept références | correction essayée sur une copie, `tests/test_reproductibilite.R` : 7 cas conformes, 0 feuille non identique | *vérifié* |
| Elle ne touche pas les objets du tableau de #670 | primes, réserve 1 et réserve 2 à B = 99 : objets identiques ; témoin 7 × 7 : 3 p changées | *vérifié* sur 3 cas de XIV-1 au 31.12.2026 ; *hypothèse* pour les autres |
| N28 et #694 rompent l'identité exigée par ce tableau | textes présents dans 2 et 5 références ; `juger_inchange()` | *vérifié* pour les textes ; échec *non exécuté* |
| Aucune autre issue ne touche les références | rapports et `actuary-6` | *lu* ; N10, 3 m-2 et 5 m-1 : *hypothèse* |
| Le tableau de #669 est figé par SHA, celui de #670 non | en-têtes des deux scripts | *vérifié* |
| La CI clone sans historique dans les jobs de tests | `ci.yml`, `fetch-depth` | *vérifié* ; à prévoir en N1 |
| Changer un script de mesure de C2-1 ne rompt aucun contrôle de md5 | recherche des empreintes dans `tests/` | *vérifié* pour six fichiers |
| Précédent des refus nouveaux en 3.1.0 | feuille de route, fiche JS2, étape 1 | *vérifié* |
| Précédent de #637 sans visa | feuille de route, fiche A5 | *vérifié* (« aucun résultat changé », pas de visa au plan) |
| CV-19 à CV-23 seraient « urgentes » à la lettre | ADR 0018, § 5.1 | *lu* ; écart déclaré au § 2.1 |

- **Informations manquantes**
  - GitHub n'a pas été consulté : état de #673, commentaires autres que ceux de l'export.
  - Feuille de route lue par recherche ciblée ; ADR 0006, 0007, 0011, 0020, 0021 et 0024 lus par sections.
  - Scripts des auditeurs : présents, non relus ni relancés.
  - Mineurs : une trentaine d'emplacements relus dans le code ou le `.tex` ; les autres repris des rapports.
  - Durées des branches : non estimées, faute de base.
- **Décisions non résolues** : § 5, au mainteneur.
- **Critères déclenchés** (`routage.md`, § 4)
  - Changement de résultat : N7, N8, N9, N12 à N16, N27 (visa) ; N10 (`actuary`).
  - Contrats partagés : `engine_p_mc()` et catalogue des suites, lecture entre moteur et application, `usp_engine` (textes), `GROUPES`, `plots_data`.
  - ADR à annoter : 0003, 0006, 0007, 0009, 0011, 0020, 0023, 0024, en plus de ceux de C1 à C3. Aucun ADR nouveau, donc pas de Fable d'office.
  - Seuil « macro » (§ 4.3) : **atteint**, plusieurs branches étant réordonnées et deux parties de l'architecture touchées. Fable peut vous être proposé pour relire ce plan ; je ne le crois pas nécessaire.
- **Prochaine action** : poser les quatre questions du § 5, puis créer les issues.
