# Routage du modèle et de l'effort des agents

Politique appliquée par la session principale quand elle consulte `architect` ou `actuary` (`regulatory`, toujours sur Opus, n'y figure que pour la revue de version, deux lignes du § 3 ; sinon § 10). Décision : ADR 0013. Les agents de réalisation et de vérification (`coder`, `docwriter`, `audit`, `app-review`) suivent une règle plus simple, au § 10 (ADR 0015).

**Critères propres à ce projet**, dérivés de la politique du dépôt modèle `Gerard-Garey/Modele_vibe_code` (ADR 0001 de ce dépôt-là, PR Gerard-Garey/Modele_vibe_code#1) et adaptés au dossier USP soumis à l'ACPR (§ 9). Ils se réévaluent à mesure que le projet évolue (§ 8), au plus tard avant la remise du dossier (JF).

## 1. Principes

1. **Opus par défaut, Fable rarement.** Fable est réservé aux cas du § 4.1, ou à l'accord du mainteneur ; il n'est jamais un réflexe devant une difficulté.
2. **L'effort se règle indépendamment du modèle** : `medium` pour la routine, `high` pour le jugement, `xhigh` pour la seule revue de version : relecture de fond (§ 3) et audit de version (§ 10).
3. **Les sous-agents rendent des constats, des preuves et des points ouverts ; la session principale applique la politique et décide de la suite.** Un agent signale les critères qu'il a rencontrés (§ 6), il ne décide pas de sa propre escalade, et il ne peut lancer aucun autre agent (l'outil `Agent` est absent de sa liste d'outils).
4. **Aucune escalade sans motif observable, aucune boucle** : plafonds du § 5.
5. **Aucun remplacement silencieux** d'un modèle par un autre (§ 5.3).

## 2. Mécanisme

Le paramètre `model` d'un appel `Agent` l'emporte sur le `model` de la fiche. L'effort vient de la fiche (champ `effort`), qui prime sur l'effort de la session (documentation Claude Code des sous-agents, champ `effort` : « Overrides the session effort level ») mais n'est pas observable dans le journal (§ 7). Quand l'ADR 0013 a été écrit, l'effort ne pouvait pas être passé à l'appel ; il le peut depuis Claude Code 2.1.292 (paramètre `effort` d'un sous-agent non-fork, qui l'emporte sur la fiche), possibilité employée au § 10 et, ici, pour la seule revue de version (dernière ligne du tableau). D'où deux fiches par rôle, au même corps :

| Fiche | Modèle servi | Effort | `maxTurns` | Usage |
|---|---|---|---|---|
| `architect` | `opus` | `medium` | 60 (40 jusqu'au 14/10/2026, Q-F-9) | routine (§ 3) |
| `actuary` | `opus` | `medium` | 60 (40 jusqu'au 11/10/2026, Q-A4-16) | routine (§ 3) |
| `architect-approfondi`, `actuary-approfondi` | `opus` | `high` | 80 | jugement (§ 3) |
| `architect-approfondi`, `actuary-approfondi` appelées avec `model: "fable"` | Fable (fiche : `opus`, l'appel l'emporte) | `high` | 80 | cas du § 4.1, ou accord du mainteneur |
| `architect-approfondi`, `actuary-approfondi` appelées avec `effort: "xhigh"` | `opus` ; Fable (`model: "fable"`) si le mainteneur l'accepte pour la revue | `xhigh` (fiche : `high`, l'appel l'emporte) | 80 | relecture de fond d'une revue de version (`docs/agents/revue-de-version.md`, étape 4) |

- Les fiches `-approfondi` sont **générées** par `bash .claude/outils/fiches_jumelles.sh` à partir de la fiche de base : seul le frontmatter diffère (nom, description, effort, `maxTurns` et, pour `coder`, le modèle). Ne jamais les modifier à la main ; la CI (job « Fiches d'agents ») vérifie la concordance (`--verifier`). La liste des rôles dédoublés est la variable `ROLES` du script ; elle comprend aussi `coder`, dont la fiche `-approfondi` a ses propres paramètres (fonction `parametres` du script, § 10).
- **Fenêtre de compactage automatique** : `autoCompactWindow: 1000000` (1 million de tokens) dans `.claude/settings.json` pour la session et dans chaque fiche de base ; le script reporte le champ dans les fiches `-approfondi`. `idleCompaction: false` dans `.claude/settings.json`. Mêmes valeurs que le dépôt modèle `Gerard-Garey/Modele_vibe_code` (décision du mainteneur du 24/12/2026).
- Fable en `xhigh` : dans la relecture de fond d'une revue de version quand le mainteneur y accepte Fable (l'effort est passé à l'appel, sans troisième fiche), sinon jamais sans son accord explicite ; Fable en `max` : jamais sans accord explicite. Fable en `medium` (fiche de base appelée avec `model: "fable"`) : sur indication explicite du mainteneur seulement.
- Les modèles sont désignés par **alias** (`opus`, `fable`), qui suivent les nouvelles versions ; le journal (§ 7) note la version effectivement servie.
- Une fiche modifiée se vérifie de préférence dans une **session neuve** : le constat 3 de `docs/agents/issue-tracker.md` (pas de rechargement en cours de session), annoté le 18/10/2026, est dépassé avec Claude Code 2.1.302, où le rechargement a été constaté, mais avec un délai (ADR 0015, fait 2 : en session cloud, le 18/10/2026, quelques minutes après la modification, `coder` restait servi par Opus et `coder-approfondi` était inconnu ; après le rechargement, modèles servis conformes aux fiches). Le modèle servi (§ 7) fait foi. Une fiche encore inconnue ne donne lieu à aucun repli silencieux sur une autre fiche (`CLAUDE.md` : aucun remplacement silencieux) ; pendant le délai, la session attend le rechargement (15 minutes au plus, puis arrêt), puis vérifie le modèle servi (décisions du mainteneur du 18/10/2026, ADR 0015, P7 ; § 10).
- **Sonde des fiches** : après un changement de branche ou une modification de fiche, et avant toute consultation réelle, la session fait citer à chaque agent concerné une ligne de sa fiche (de préférence une ligne modifiée), **sans lui permettre de la lire dans le dépôt**, et la compare au fichier de la tête. C'est le seul contrôle qui voie un corps de fiche périmé : le modèle servi ne change pas quand seul le corps a changé. Écart : attendre le rechargement (15 minutes au plus), refaire la sonde, puis arrêt et compte rendu, ou session neuve. Résultat noté d'une ligne dans la PR. Un appel court par fiche ; sonder aussi la jumelle `-approfondi`.

## 3. Matrice

« Routine » = fiche de base (Opus `medium`) ; « jugement » = fiche `-approfondi` (Opus `high`) ; « Fable » = fiche `-approfondi` avec `model: "fable"`.

| Rôle | Mission | Signaux observables | Départ | Preuves attendues | Suite | Arrêt |
|---|---|---|---|---|---|---|
| architect | Rattacher les nouvelles issues au point d'étape (lot) | aucun critère du § 4.2 | routine | tableau de couverture : chaque issue du lot → tâche → branche prévue, ou hors plan / doublon, avec la raison | un critère du § 4.2 → ligne « issue sensible » | toutes les issues du lot couvertes |
| architect | Point d'étape après fusion | lot ≥ 8 issues, plusieurs branches touchées, ou fin de période GPT | routine ; jugement si l'un des signaux | SHA cités, dépendances ajoutées / retirées explicites, décisions M-n | seuil « macro » (§ 4.3) atteint → Fable **proposé** au mainteneur | feuille de route à jour |
| architect | Point d'étape **hors branche**, entre deux branches, avec le plan de la suivante | — | jugement, en **deux consultations** : `architect-approfondi` rend le point et le plan sans rien écrire ; après décision du mainteneur, `architect` (routine) les consigne dans la feuille de route, premier commit `docs:` de la branche suivante | celles des lignes « Point d'étape » et « Plan de la branche suivante » | § 4.1 | plan décidé, puis consigné |
| architect | Plan de la branche suivante | — | jugement | cinq issues au plus (ADR 0007, annotation du 10/11/2026), ordre des commits, agent et circuit par tâche, critères d'acceptation | § 4.1 | plan complet |
| architect | Issue sensible : ADR, invariant de `CLAUDE.md` ou contrat partagé touché | § 4.2 | jugement | ADR et invariants cités, effet sur les contrats, branches touchées | § 4.1 ; sinon Fable **proposé** | avis rendu, ou décision du mainteneur |
| architect | Relecture d'une PR ou d'un diff de processus | — | jugement | constats par fichier et passage, texte proposé, motif, gravité | § 4.1 | relecture complète |
| architect | Rédaction d'un ADR **d'architecture** (couches, invariants, contrats) | — | **Fable** (routage initial) | contexte, options écartées, conséquences | décision du mainteneur | ADR proposé |
| architect | Rédaction d'un ADR d'organisation (Git, processus, outillage) | — | jugement | idem | idem | idem |
| actuary | Validation après audit, sans changement de résultat | — | routine | diff, rapport d'audit, verdict référencé | relance ciblée si une preuve manque | verdict |
| actuary | Validation avec tableau avant / après (hors résultat final ou verdict) ; conformité à une source ; spécification ou plan | — | jugement | citation précise (texte, article, paragraphe) ou mesure exécutée ; chaque conclusion marquée vérifiée / hypothèse / non vérifiée | § 4.1 ; deux lectures → § 4.4 | verdict, matrice ou plan complet |
| actuary | Validation du diff du `.tex` en fin de branche (règle 9) | — | jugement | passages relus, renvois au code et aux sources, constats marqués vérifié / hypothèse | § 4.1 | verdict |
| actuary | Revue périodique des tests | liste des tests notablement changée | jugement | tests revus, pertinence à T = 8 argumentée, constats sourcés | § 4.1 | avis rendu |
| actuary | Nouvelle approche, méthode ou test nouveau | au moins deux options sans preuve qui départage | jugement | options, apport de chacune, références retrouvées | **arbitrage du mainteneur** ; Fable seulement à sa demande ou par § 4.1 | options décrites |
| architect, actuary | Changement d'un résultat final ou d'un verdict | tableau avant / après | jugement | tableau avant / après, lignes expliquées | Fable **seulement sur décision du mainteneur** | visa du mainteneur |
| actuary, regulatory | Revue de version : inventaire des décisions (étape 2) | — | jugement (`regulatory` : sa fiche avec `effort: "high"`) | liste de ce qui a été lu ; une ligne par décision (auteur, date, où elle est consignée, domaine) | relance ciblée si une source manque | chaque source lue |
| actuary, regulatory, architect | Revue de version : relecture de fond (étape 4) | — | fiche `-approfondi` avec `effort: "xhigh"` (`regulatory` : sa fiche, même effort, sur Opus) ; Fable **proposé à chaque revue**, une réponse pour toute la relecture de fond (étape 3) | couverture, verdict par décision attribuée, constats de version avec leur preuve | relance ciblée ; un désaccord entre relecteurs va en séance (§ 4.1, cas 2) | chaque décision attribuée porte un verdict |
| architect | Revue de version : plan de correction | seuil de défauts dépassé, ou plan décidé après l'alerte | jugement | issues, branches de correction, nouvelle revue de version, ciblée, en dernier | décision du mainteneur | plan approuvé |

Mission absente de la matrice (par exemple révision globale, revue de fond avant la remise du dossier) : jugement par défaut ; la session principale propose de l'ajouter à la matrice au point d'étape suivant. Les étapes de la revue de version sont celles de `docs/agents/revue-de-version.md`.

## 4. Critères

### 4.1 Fable sans demander au mainteneur (liste fermée)

1. **Échec documenté d'Opus `high`** : après la consultation en jugement (et, s'il y a lieu, la relance ciblée), la preuve attendue manque encore **et** le blocage est de raisonnement — ni une information manquante, ni une exploration interrompue (§ 5.1).
2. **Désaccord entre agents** : expert contre `audit`, ou deux experts entre eux. Fable **instruit** le désaccord, par une consultation neuve de la fiche `-approfondi` du rôle dont relève la question (le fond à `actuary`, la forme du code et les ADR à `architect`), avec le dossier (§ 5.4) ; la décision reste au mainteneur quand `CLAUDE.md` la lui réserve. Exception : en revue de version, deux relecteurs en désaccord font un seul constat de version, porté tel quel au mainteneur en séance, sans consultation Fable d'office (ADR 0023). Un avis qui contredit un ADR accepté relève du § 4.2 (issue sensible : jugement, Fable proposé).
3. **Rédaction d'un ADR d'architecture** (routage initial, § 3).

Tout autre usage de Fable est **proposé** au mainteneur (un message, réponse oui / non), qui peut aussi le demander d'office. La relecture de fond d'une revue de version est le seul cas où la session le propose systématiquement (§ 3).

### 4.2 Issue sensible (revue plus forte, même pour une seule issue)

- un ADR accepté ou un invariant de `CLAUDE.md`, « Architecture », est contredit ou modifié ;
- un **contrat partagé** change : interface entre modules ou couches, format de données ou d'état, catalogue ou table utilisés par plusieurs branches ; dans ce projet : la structure d'un résultat de test (`add()` d'`engine_registre_tests()` : `stat` / `estim`, trois p-values, `p_retenue`, `nature_p`) ; les catalogues `USP_CATALOGUE_MC` et `MW_CATALOGUE_MC` ; l'objet `usp_engine` rendu par `run_engine()` et `res$plots_data` ; les données réglementaires en tête d'`engine.R` (`ANNEXE_II`, `ANNEXE_XIV`, `SEGMENTS`, barèmes) ; `GROUPES` de `display_helpers.R` ; le comparateur `comparer_objets()` et `TOLERANCE` ; `engine_sous_graine()` et les graines ;
- un résultat final ou un verdict change (Fable sur décision du mainteneur seulement).

Le nombre d'issues d'un lot n'est qu'un complément : un gros lot fait passer en jugement, il ne déclenche jamais Fable à lui seul ; une issue unique à fort impact est sensible quel que soit le lot.

### 4.3 Seuil « macro » du point d'étape (Fable proposé au mainteneur)

Un nouvel ADR d'architecture, ou le remplacement d'un ADR, est proposé ; **ou**, selon leur importance, au-dessus des seuils suivants :
- au moins deux des trois parties de l'architecture (moteur, affichage, application) ou les deux branches du moteur (lognormale, Merz-Wüthrich) dont les interfaces changent ;
- au moins deux branches suivantes redécoupées ou réordonnées ;
- un jalon (J…, JF : remise du dossier) dont le contenu change.

Sous le seuil : jugement, sans question au mainteneur.

### 4.4 Ni Fable ni effort : obtenir une information ou une preuve

- **Deux lectures d'une source** : vérifier d'abord qu'il ne s'agit pas d'un problème de documentation (version erronée, texte inaccessible, extraction défectueuse) ; si oui, obtenir la bonne source. Si les deux lectures subsistent, l'expert les décrit et le mainteneur tranche (`CLAUDE.md`) : Fable n'est pas requis.
- **Issue insuffisamment décrite** : question au mainteneur (libellé `needs-info`), pas d'escalade.
- **Source non retrouvée** par l'agent : décision du mainteneur, même si l'agent se dit sûr.
- **Question qu'aucun test ni aucune source ne tranche** : d'abord chercher la mesure ou la source ; si le blocage est de raisonnement, Fable est **proposé**.

## 5. Transitions, plafonds et arrêts

### 5.1 Cinq actions, choisies selon la nature du blocage

| Blocage constaté dans le retour | Action | Forme |
|---|---|---|
| statut `complet` sans les preuves prévues, sortie marquée partielle par Claude Code (plafond de tours atteint), ou retour sans bloc « Retour » | **relance ciblée** | reprise du même agent (`SendMessage`), contexte conservé, même fiche ; statut requalifié `partiel` |
| exploration incomplète (lectures non faites, périmètre non couvert) ou blocage de raisonnement, en routine | **hausse d'effort** | consultation neuve de la fiche `-approfondi`, avec le dossier (§ 5.4) |
| exploration incomplète en jugement | **relance ciblée** | reprise du même agent (`SendMessage`), même fiche ; ensuite arrêt (§ 5.2) |
| blocage de raisonnement en jugement, ou critère du § 4.1 | **changement de modèle** | consultation neuve de la fiche `-approfondi` avec `model: "fable"`, avec le dossier |
| information, source ou mesure manquante | **obtenir l'information ou la preuve** | lancer la mesure, retrouver la source, ou demander au mainteneur |
| décision réservée (visa, deux lectures, approche, source non retrouvée, Fable proposé) | **décision humaine** | question au mainteneur, avec les rapports |

Ordre selon la nature du blocage : information → preuve ; exploration → effort ; raisonnement → effort en routine, puis modèle en jugement. Pas de palier Opus `high` imposé avant Fable quand un critère du § 4.1 est présent d'emblée : § 4.1.3 (ADR d'architecture) dès le départ, § 4.1.2 (désaccord) dès qu'il est constaté, même entre consultations de routine.

### 5.2 Plafonds

- **Par question** : au plus une relance ciblée, une hausse d'effort et une consultation Fable ; ensuite arrêt et compte rendu au mainteneur, statut `revue requise` ; l'accord du mainteneur lève le plafond (§ 5.5).
- **Par branche de travail** : au-delà de **3 consultations Fable** (ADR compris), accord du mainteneur avant chaque nouvelle consultation. **Décompte par question** : la reprise (`SendMessage`) d'une consultation Fable sur une **question nouvelle** compte pour une consultation ; une relance ciblée sur la même question n'en compte pas une de plus. **Aucune consignation sur Fable**, ni par appel ni par reprise : elle va à la fiche de routine ou de jugement, sur Opus (ADR 0013, annotation du 27/12/2026). Les consultations de relecture de fond d'une revue de version, couvertes par la réponse du mainteneur à son étape 3, ne comptent pas. Hors de toute branche ouverte (point d'étape entre deux branches, par exemple), le même plafond court **par période entre deux points d'étape** ; ces consultations sont notées dans la feuille de route (§ 7).
- **Par consultation** : `maxTurns` de la fiche (60 ou 80). Ce plafond borne les tours, **pas les tokens** ; une réponse courte ne borne pas le raisonnement. Une reprise par `SendMessage` repart probablement avec un budget complet (à vérifier).

### 5.3 Modèle indisponible, plafond atteint

Arrêt et question au mainteneur : attendre, ou accepter une consultation Opus `high` (`xhigh` pour la relecture de fond d'une revue de version) dont l'avis porte la mention « rendu sans Fable, à revoir ». Jamais de remplacement silencieux : la session principale compare le modèle servi, relevé par le journal (§ 7), au modèle demandé (modèle de la fiche, ou `model` de l'appel, qu'elle note dans la ligne d'escalade de la PR) ; le journal ne voit pas le `model` passé à l'appel.

### 5.4 Dossier d'escalade

Une consultation neuve (hausse d'effort ou changement de modèle) reçoit un dossier court, et non une nouvelle revue globale :

```
Question résiduelle :
Contraintes (ADR, invariants, décisions M-n) :
Conclusions établies (avec leurs preuves) :
Sources et fichiers utiles (chemins, articles) :
Tentatives et résultats (fiche, modèle, statut, ce qui a manqué) :
Contradictions :
Preuve attendue pour conclure :
```

### 5.5 Priorité entre règles

1. `CLAUDE.md` (visa, décisions réservées au mainteneur, deux lectures d'une source) ;
2. indisponibilité d'un modèle ou plafond atteint (§ 5.2, § 5.3) : arrêt et question au mainteneur ; seul son accord, donné après l'arrêt, lève le plafond ;
3. décisions explicites du mainteneur ;
4. critères du § 4.1 ;
5. jugement de la session principale, appuyé sur les signaux du § 3.

Un signal auto-déclaré (difficulté ressentie, note de confiance) complète l'analyse sans la remplacer.

## 6. Retour structuré des agents

Chaque consultation se termine par un bloc « Retour » (fiches `architect`, `actuary`, section « Retour ») : statut (`complet`, `partiel`, `revue requise`), résultat, preuves (chaque conclusion vérifiée / hypothèse / non vérifiée), informations manquantes, décisions non résolues, critères déclenchés (§ 4), prochaine action recommandée. `architect` y ajoute le tableau de couverture du lot et les dépendances modifiées. `complet` exige toutes les preuves prévues au § 3 ; sinon la session principale requalifie en `partiel` (§ 5.1).

## 7. Traçabilité

- **Journal local** : le hook `SubagentStop` (`.claude/hooks/journal_agents.sh`, corps en Python `journal_agents.py`) ajoute une ligne JSON par sous-agent terminé (toutes fiches, pas seulement les consultations) à `.claude/journal-agents.jsonl` (non versionné) : date, agent, identifiant, modèles servis, nombre d'appels au modèle, contexte au dernier appel (tokens d'entrée, cache compris), durée. Il ne mesure ni l'effort (non exposé) ni les tokens de sortie (non fiables dans le transcript). Le transcript est écrit de façon asynchrone et peut ne pas contenir les derniers messages quand le hook s'exécute : appels et contexte au dernier appel sont des minorants possibles. En session cloud, il disparaît avec le conteneur : avant la fin d'une telle session, la session principale colle la sortie de `bash .claude/outils/bilan_journal.sh` dans un commentaire de la PR de la branche de travail.
- **Portée du contrôle** : le modèle servi est **vérifié quand le journal existe, sinon déclaré non vérifiable dans la PR**, jamais supposé conforme. Le bilan est collé dans la PR après chaque lot de consultations, sans attendre la fin de la session.
- **Bilan** : `bash .claude/outils/bilan_journal.sh` agrège le journal par agent et par modèle. Une reprise (`SendMessage`) ajoute pour le même sous-agent une ligne cumulative (appels, durée attente comprise) : le bilan ne garde que la dernière et compte les reprises.
- **Trace durable** : chaque escalade (hausse d'effort, Fable), relance ciblée ou arrêt est notée par la session principale dans la PR de la branche de travail, une ligne : `fiche / modèle / critère déclenché / statut obtenu / suite`. Hors de toute branche ouverte, la ligne va dans la section « Escalades, relances et arrêts hors branche » de `docs/feuille-de-route.md` ; une consultation Fable y compte pour le plafond de la période (§ 5.2).
- `/usage` (abonnement) attribue approximativement l'usage récent aux sous-agents (24 h ou 7 jours, poste courant seulement : une session cloud n'est vue que d'elle-même) ; l'export OpenTelemetry est l'autre source, que le dépôt ne configure pas.

## 8. Calibration et retour arrière

- **Calibration** : après les dix premières consultations `architect`, `actuary`, puis à chaque point d'étape d'`architect`, relire le bilan du journal et les lignes d'escalade des PR et de `docs/feuille-de-route.md`, § 7 : part des relances ciblées (fiches trop légères ?), escalades vers Fable et leur apport réel, contexte au dernier appel (lectures trop larges ?). Ajuster les seuils et efforts par un commit `claude:` motivé ; une réorientation durable s'annote dans l'ADR 0013. Pour les agents de réalisation et de vérification : § 10.
- **Retour au comportement antérieur** (Fable pour tout), sur décision du mainteneur : de préférence, annuler le commit de fusion de la PR qui a introduit la politique (`git revert -m 1 <sha>`), puis rétablir l'ADR 0013 (que l'annulation supprime) avec une annotation datée « Politique abandonnée le … » (ou `superseded by NNNN` si un nouvel ADR consigne le retour), rétablir de même la ligne M35 et le § 7 de la feuille de route, avec ses lignes (l'annulation les supprime aussi), en annotant M35, et annoter l'ADR 0010 ; à défaut, à la main : remettre `model: fable` dans `architect.md` et `actuary.md`, retirer `effort`, `maxTurns` et la phrase « Fiche de routine… » des descriptions, retirer `architect` et `actuary` de `ROLES`, supprimer leurs fiches `-approfondi` (le contrôle des orphelines l'exige) et le job CI « Fiches d'agents », puis retirer les renvois aux fiches `-approfondi` (`CLAUDE.md`, skills `audit-main-gpt` et `verifier-reproductibilite`), et annoter l'ADR 0013, l'ADR 0010 et la ligne M35.

## 9. Adapter la politique à un projet

Emplacements réellement lus :

| Emplacement | Ce qu'on y adapte |
|---|---|
| `docs/agents/routage.md` (ce fichier) | matrice (§ 3), seuils et contrats partagés (§ 4.2, § 4.3), plafonds (§ 5.2) |
| frontmatter de `architect.md` et `actuary.md` | effort et `maxTurns` de routine ; le script reprend leur modèle, leurs outils et leur corps dans les fiches `-approfondi` |
| `.claude/outils/fiches_jumelles.sh`, variables `ROLES`, `EFFORT_APPROFONDI`, `TOURS_APPROFONDI`, fonction `parametres` | rôles dédoublés (experts supplémentaires), effort et plafond de jugement ; paramètres propres à un rôle (`coder-approfondi`, § 10) |
| frontmatter de `coder.md`, `audit.md`, `docwriter.md`, `app-review.md` | modèle et effort des agents de réalisation et de vérification (§ 10) |
| `docs/agents/revue-de-version.md`, « Réglages » et « Seuil » | modèle et effort de chaque étape de la revue de version, seuil de défauts et seuil d'alerte |
| `CLAUDE.md`, « Sous-agents » | résumé et renvoi à ce fichier, qui fait foi ; règles qui priment (§ 5.5, rang 1) écrites en clair ; cas du § 4.1 et plafonds du § 5.2 rappelés en une ligne chacun, règles du § 10 résumées à la règle d'office : en cas d'écart, ce fichier l'emporte (ADR 0017 ; ancienne règle « recopiés : à tenir identiques » abandonnée le 09/11/2026, #515) |

Ces critères s'articulent avec `CLAUDE.md` sans le remplacer : les décisions qu'il réserve au mainteneur restent les siennes quel que soit le modèle. Vérification : `bash .claude/outils/fiches_jumelles.sh --verifier` (la CI), puis, de préférence dans une session neuve, une consultation de chaque fiche suivie de `bash .claude/outils/bilan_journal.sh` pour lire le modèle servi.

Adaptations retenues pour ce projet (30/09/2026) : seuls `architect` et `actuary` sont dédoublés pour le jugement (`coder` l'est aussi depuis le 18/10/2026, selon d'autres règles : § 10) ; `regulatory` reste sur Opus, sans fiche `-approfondi` (effort `medium` fixé dans sa fiche depuis le 18/10/2026, § 10) ; est **résultat final** tout changement de σ_USP ou d'un verdict (visa du mainteneur) ; une lecture du règlement à deux sens suit le circuit 2 de `CLAUDE.md` (`regulatory` établit, `actuary` éclaire, le mainteneur tranche) : Fable n'y est pas requis ; une question de validité à T = 8 part en jugement ; l'audit de `main-GPT`, plus exigeant qu'une revue finale, consulte `architect-approfondi` et `actuary-approfondi` (skill `audit-main-gpt`) ; les règles de modèle côté GPT (ADR 0012, annotation du 29/09, point 5) ne sont pas modifiées par cette politique.

## 10. Agents de réalisation et de vérification

Décision : ADR 0015 (portage de l'ADR 0002 du dépôt modèle, PR Gerard-Garey/Modele_vibe_code#3, commit de fusion `930b22186f2da8eac7b44f373c5de2a5771bcede`). Le modèle et l'effort sont fixés par la fiche ; la session choisit seulement entre `coder` et `coder-approfondi`, passe l'effort `high` à l'appel dans les cas du tableau, et `model: "opus"` à la revue finale complète d'`app-review` quand la branche touche l'interface ; s'y ajoutent les réglages de la revue de version (ADR 0023). Les décisions du mainteneur du 18/10/2026 sur l'évaluation de pertinence de l'ADR 0015 (P1 à P7) y sont intégrées.

| Fiche | Modèle | Effort | Emploi |
|---|---|---|---|
| `coder` | `sonnet` | `high` | par défaut |
| `coder-approfondi` | `opus` | `medium` (`high` à l'appel : d'office en circuits 1 et 2 et pour l'inventaire d'une revue de version, ailleurs sur accord du mainteneur) | d'office en circuits 1 et 2, et pour une tâche qui change un résultat ou touche un contrat partagé ; ailleurs sur accord du mainteneur |
| `audit` | `opus` | `medium` (`high` à l'appel pour la revue finale complète, règle 10 ; `xhigh` à l'appel pour l'audit de version) | l'audit léger renvoie à `actuary`, comme question, tout `detail` ou `reference` nouveau ou modifié qui porte une affirmation de fond |
| `docwriter` | `opus` | `medium` (`high` à l'appel pour le passage de fin de branche en circuits 1 et 2 ; pas pour un commit `docs:` minimal de concordance, M32) | — |
| `app-review` | `sonnet` (`opus` à l'appel pour la revue finale complète quand la branche touche `app.R` ou `R/display_helpers.R`, et pour l'audit de version) | `high` | — |
| `regulatory` | `opus` | `medium` (`high` à l'appel, décidé par la session au cas par cas — lecture d'une formule ou d'un barème, matrice complète — et tracé, § 7 ; en revue de version : `high` à l'inventaire, `xhigh` à la relecture de fond) | hors du § 3 : ni fiche `-approfondi` ni escalade Fable |

- **`coder-approfondi`** : même corps et mêmes outils que `coder`, générée par `bash .claude/outils/fiches_jumelles.sh` (fonction `parametres` : modèle Opus, effort `medium`, sans plafond de tours propre : celui de `coder.md`, aucun aujourd'hui) ; ne jamais la modifier à la main.
- **D'office** : chaque appel de `coder`, reprises comprises, va à `coder-approfondi` (1) en circuits 1 et 2 de `CLAUDE.md` (évolution méthodologique, correction de conformité réglementaire), avec `effort: "high"` ; (2) ailleurs, avec l'effort de la fiche, pour une tâche qui change un résultat (tableau avant / après attendu) ou touche un contrat partagé (liste du § 4.2). Le plan de branche d'`architect` désigne la fiche de chaque tâche.
- **Sur accord du mainteneur** (un message, réponse oui / non ; pas de plafond chiffré, chaque emploi est validé) : la session propose `coder-approfondi` pour une tâche de codage longue ou complexe — par exemple plusieurs fonctions du moteur touchées sans changement de résultat ni de contrat partagé (ces deux cas sont d'office, ci-dessus), un refactoring étendu de `R/engine.R`, un algorithme à concevoir — ou pour reprendre une issue de circuit 3 finie en `arrete` parce que `coder` n'a pas corrigé les constats après la reprise. Un arrêt pour une autre raison (question pour `actuary`, visa, contradiction entre vérificateurs) suit `CLAUDE.md`, sans changement de fiche. Hors circuits 1 et 2, l'effort `high` (paramètre `effort` de l'appel) se propose de même, en le motivant.
- **Workflow `circuit-technique`** (circuit 3) : `coder` par défaut ; le mainteneur, qui seul lance le workflow, y confie l'issue à `coder-approfondi` par l'option `--approfondi` (`--approfondi=high` pour l'effort `high`) : la donner vaut accord ; il la donne aussi quand le plan ou la règle d'office désigne `coder-approfondi`. Le rapport du workflow indique la fiche employée (champ `coder`) ; une option mal formée arrête le workflow. Les étapes mécaniques (état du dépôt, batteries) restent sur `audit` en effort `low`. Pour relancer avec `--approfondi` une issue finie en `arrete`, l'arbre de travail doit être propre (le workflow le vérifie au lancement) : la session sauvegarde d'abord hors du dépôt le travail du premier passage (`git diff` et les fichiers non suivis listés au rapport, `copie_temporaire`), puis, avec l'accord du mainteneur, remet l'arbre à la tête de lancement ; à défaut, elle reprend l'issue hors workflow (`coder-approfondi` sur l'arbre en l'état, puis `audit` léger).
- **Revue de version** (ADR 0023 ; `docs/agents/revue-de-version.md`, « Réglages ») : `coder-approfondi` y fait l'inventaire des décisions inscrites dans le code en effort `high`, la règle valant accord du mainteneur ; `audit` y relit tout le code (revue ciblée : voir la procédure) en effort `xhigh`, sur Opus, jamais sur Fable ; `app-review` y est appelé sur Opus (`model: "opus"`), effort de sa fiche ; `/code-review` y relit le diff des corrections.
- **Fiche modifiée pas encore rechargée** (§ 2) : attendre le rechargement, puis vérifier le modèle servi (`bash .claude/outils/bilan_journal.sh`) avant de reprendre ; jamais de repli sur une autre fiche ; au-delà de 15 minutes sans rechargement constaté, la fiche est traitée comme un modèle indisponible : arrêt et compte rendu au mainteneur (décisions du mainteneur du 18/10/2026, P7).
- **Trace** : chaque emploi de `coder-approfondi` hors des cas d'office, chaque passage à l'effort `high` sur accord du mainteneur et chaque appel de `regulatory` en `high` est noté d'une ligne dans la PR : `fiche / modèle / critère déclenché / statut obtenu / suite` (§ 7 ; hors branche : `docs/feuille-de-route.md`, § 7).
- **Motifs** : `coder` exécute des tâches délimitées par un plan ou une issue, et ses erreurs sont rattrapées par les batteries et par `audit` ; le fond (méthode statistique, formule réglementaire) et les tâches longues ou complexes gardent Opus ; `audit`, dernier filet, et `docwriter`, dont le livrable est relu par l'ACPR, restent sur Opus. Fixer l'effort dans chaque fiche évite qu'une session lancée en effort élevé y entraîne tous les agents.
- **Calibration** : comme au § 8, à chaque point d'étape d'`architect` : modèles servis (journal, § 7), reprises et arrêts du workflow, constats trouvés en revue finale complète, emplois de `coder-approfondi` notés dans les PR.
- **Retour arrière** : de préférence, annuler le commit de fusion de la PR qui a introduit l'ADR 0015 (`git revert -m 1 <sha>`), puis rétablir l'ADR 0015 et les annotations des ADR 0010 et 0013 et du constat 3 de `docs/agents/issue-tracker.md` (que l'annulation supprime) avec une annotation datée « Décision abandonnée le … » (ou `superseded by NNNN`). À la main : dans `coder.md`, remettre `model: opus` et retirer `effort`, la mention « Fiche de routine » et la consigne de périmètre ; retirer `effort` d'`audit.md`, `docwriter.md`, `app-review.md` et `regulatory.md` (l'effort redevient celui de la session), et la phrase sur `detail` et `reference` de l'audit léger d'`audit.md` ; retirer `coder` de `ROLES` et son cas de `parametres`, la désignation de la fiche de réalisation dans « Fin de mission » d'`architect.md` (puis régénérer), supprimer `coder-approfondi.md` et l'option `--approfondi` du workflow ; dans `CLAUDE.md`, « Sous-agents », retirer la ligne « Modèle et effort des agents de réalisation et de vérification », la mention « emploi du § 10 sur accord » et le renvoi au § 10 des lignes du routage, les efforts et modèles à l'appel de « Règle 9 » (« `high` en circuits 1 et 2 ») et de « Règle 10 » (« `audit` en `high`, `app-review` en `model: "opus"` si l'interface est touchée »), remettre `coder` dans les circuits 1 et 2 et retirer du circuit 3 la parenthèse « (`coder-approfondi` d'office selon le § 10) » (« Circuits types ») et rétablir le décompte des fiches ; le principe 8 des workflows, que `CLAUDE.md` ne recopie plus (ADR 0017), se rétablit par une annotation de l'ADR 0010 qui rend effet à son amendement du 24/09/2026 ; dans ce document, retirer ce § 10 et ses renvois (introduction, § 2, § 8, § 9) ; dans `CONTEXT.md`, retirer l'entrée « `coder` / `coder-approfondi` » et la phrase ajoutée à « Routine / jugement » ; retirer le paragraphe du README et les mentions de `coder-approfondi` et de `regulatory` en `high` du modèle de PR ; annoter les ADR 0010, 0013 et 0015 (l'annotation du constat 3 de `docs/agents/issue-tracker.md`, constat technique, reste). Un retour partiel (par exemple `coder` seul sur Opus) garde les efforts fixés des autres fiches.
