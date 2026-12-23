# Relecture de fond — organisation des branches A3, S8 à S11 et A5

*Rédigé par l'agent `architect-approfondi` (IA), revue de version 4.0.0, étape 4, consultation « organisation des branches A3, S8 à S11 et A5 », le 23/12/2026.*

Dépôt lu à la tête `749cb1e` de `claude/revue-version-4.0.0` (code et `.tex` identiques à `main` `3772147`). Les numéros de ligne de `docs/feuille-de-route.md` (« FdR ») sont ceux de cette tête. Aucun fichier du dépôt n'a été écrit ; les mesures ont tourné hors dépôt, sous `/tmp/claude-0/s/684373063455/scratchpad/gb/`.

## 1. Couverture

### 1.1 Ce qui a été lu

**En entier**

- le brief commun de l'étape 4 ; `docs/agents/revue-de-version.md` ; dans `docs/revue-de-version.md`, la rubrique 1, l'en-tête de la rubrique 2 et les 39 lignes du lot ;
- `docs/feuille-de-route.md`, § 3 : fiches A3 (l. 4658-4745), S8 (l. 4827-4922), S9 (l. 4924-5026), S10 (l. 5028-5105), S11 (l. 5107-5176), A5 (l. 5178-5223) ;
- `docs/feuille-de-route.md`, § 4 : lignes E-25/11 (Q-75) à E-23/12 (revue de version), l. 5656-5684 ; par suite d'un repère périmé (voir défaut mineur 7), aussi les lignes E-18/11 (JS1) à E-25/11 (PA-2), l. 5623-5648 ;
- `docs/feuille-de-route.md`, § 6 : calibration du 75e point, bilans d'A3, du jalon 3.1.1, de S8, S9, S10, S11 et A5, calibrations des 76e à 83e points, incident du 27/11 (l. 9908-10100) ;
- ADR 0007 (353 lignes, annotations comprises), ADR 0010 (141 lignes), ADR 0018 (114 lignes) ;
- `docs/agents/routage.md` (195 lignes) ; `CLAUDE.md`, « Git et GitHub » et « Sous-agents ».

**En partie**

- `docs/latex/CONVENTIONS.md` : l. 29-36 et 51-66 (plafond des fiches, exceptions), plus recherche ciblée ;
- export des PR : #632 (corps l. 40-91 ; handoffs 2 à 4, l. 178-365 ; premier handoff non lu) ; #633 (corps l. 39-76 ; handoffs 2 et 3, l. 157-246) ; #623 (l. 107-118 et 185-216, plus recherche ciblée) ; #626, #629, #638 : recherche ciblée seulement (escalades, routage, visas) ;
- export des issues : #388 (commentaire `7261787180`, l. 286-335, plus recherche ciblée), #620 et #634 (recherche ciblée) ; #636 et #637 : non ouvertes, connues par la fiche S11 et la PR #633 ;
- `docs/revues/` : synthèses de S8, d'A5 et de S11 (S11 : l. 1-70) ; `README.md` d'A3 (l. 1-40) ; synthèses de S9 et de S10 par recherche ciblée (tris ADR 0018, visas) ; `revue-finale-a5.md` (§ 4 et l. 16-17) ; `actuary-avis-634.md` (l. 81 et 149) ; matrice de `regulatory` de S11 (constat C-2) ; revue intégrale d'`app-review` de S11 (constat m1) ; `20261130-js3-jalon/README.md` (l. 7-17) ; `20261126-jalon-3.1.1/poste-windows/README.md` (l. 78-80) ; `20261114-passage-de-remise/README.md` (l. 35) ;
- `docs/references/inventaire-non-relu.md` (l. 52-70, 128-149) ; `docs/latex/doc_tests_usp.tex` : trois `\refl` et la bibliographie, par recherche ciblée (GB-1) ; `tests/unitaires/test_perequation.R` (l. 1-60, 175-200) ; `tests/controle_doc_nd.R` (règle du plafond) ; `.github/pull_request_template.md`.

**Non lu**

- le texte intégral des questions Q-79 à Q-82 (absent du dépôt, limite déclarée au brief) ; le journal des agents (absent) ;
- les rapports de fond des dossiers de revue (spécifications, lectures de mesure, visas du `.tex`) hors des passages cités : ils relèvent des consultations d'`actuary` et de `regulatory` ;
- `AGENTS.md`, `.codex/`, `docs/feuille-de-route-gpt.md` (interdits).

### 1.2 Verdict par décision

29 décisions confirmées, 10 renvoyées à un constat.

| D-n | Verdict | Justification |
|---|---|---|
| D-3 | → GB-5 | Lecture du critère E2 « à α saisi » : écrite dans #620 seule, absente de l'ADR 0018 ; elle fait de toute erreur de p-value une urgence. |
| D-28 | confirmée | Phrase fausse du `.tex` corrigée dans la branche par `docwriter` (`f06c484`), revue sur son diff par `actuary` (`actuary-revue-f06c484.md`) ; le code était final, le motif de la règle 9 est respecté. L'écart à la lettre de la règle est compté en GB-7. |
| D-115 | confirmée | Conforme à `CONVENTIONS.md` : le document dit la propriété, la vie du dépôt va au suivi. |
| D-116 | confirmée | Mesuré à la tête : `mw:m1d` fait 12 479 caractères (l. 17595-17755) pour 12 800 accordés ; plafond tenu sans relèvement. |
| D-117 | confirmée | Décision expresse prévue par l'ADR 0018, § 5.1 ; créneau tenu en 11 h 46 de PR. Le coût induit vient de la lecture D-3 (GB-5). |
| D-118 | confirmée | Écart isolé, tracé (E-25/11 (Q-75)) ; seul `docs/feuille-de-route.md` a été écrit avant le plan ; aucun effet. |
| D-119 | confirmée | Critères écrits avant la mesure, un seul commit qui change un résultat, visa avant ce commit : plan suivi dans son ordre. |
| D-120 | → GB-3 | Règle du visa exprès et préalable écrite dans deux handoffs seulement, puis écartée deux fois dans les quatre jours suivants. |
| D-121 | → GB-4 | Tri conforme à l'ADR 0018, sauf la légende plotly du cas « degenere » : estimée, jamais mesurée, et le contrôle promis (Q-76-7 (ii)) n'a pas eu lieu. |
| D-150 | confirmée | La décision de ne pas juger le dépôt sur la vitesse des exécuteurs GitHub est fondée (cinq mesures de 19,5 % à 88 %). Réserve : le critère reformulé est vrai par construction (défaut mineur 1). |
| D-155 | confirmée | Invariant vérifié à la fusion (fiche S8, case 9 : `git diff b084e13 5c52a2d -- R/ app.R DESCRIPTION tests/reference/ tests/donnees/ tests/outils_tests.R` vide). |
| D-156 | confirmée | Écarts motivés par une mesure (gain du cache : 35 s cumulées) ; aucun effet sur les résultats. |
| D-157 | confirmée | Relevé fait le 27/11 au poste : `docs/revues/20261126-jalon-3.1.1/poste-windows/README.md` l. 78-80 (`controle_doc_nd.R`, code 0). Reliquat soldé. |
| D-159 | confirmée | Enveloppe de 10 h tenue (2,1 h et 4,1 h d'horloge, bilan de S9). |
| D-160 | confirmée | Table refaite par la PR #635 (`75209d2`). Le même défaut est revenu depuis (défaut mineur 2). |
| D-161 | confirmée | Décision du mainteneur sur une mesure de 4 h ; le risque était la perte du calcul, non un résultat. Consignée un jour après (défaut mineur 5). |
| D-162 | → GB-6 | Écart de routage réel (PR #629, « Escalades » : « une retouche (`coder`, m1 de l'audit léger) »), sans accord tracé, et invérifiable faute de journal. |
| D-165 | → GB-3 | Second « visa de session » suivi d'une reconfirmation en bloc, deux jours après la règle contraire. |
| D-166 | confirmée | Autorisation conditionnelle à des faits vérifiables (ni bloquant ni majeur, CI verte) ; devant le majeur 1 d'`app-review`, la session n'est sortie du brouillon que le 29/11, après la reconfirmation du mainteneur : la borne a joué. Citée en GB-3 comme la forme à garder. |
| D-167 | confirmée | Écarts d'ordre sans dépendance (avis de 3a, § 1.5), tracés ; le commit de l'étape 4 suit celui de 3b. |
| D-168 | confirmée | Passe des durées faite (PR #635) ; relevés faits le 29/11 (P3 d'A5). |
| D-169 | → GB-7 | Fiche écrite par la session avant `docwriter` : 90 lignes ajoutées au `.tex` (`a5f94f9`) au titre d'une exception qui dit « rien de plus » qu'un nom retiré ou renommé. |
| D-171 | confirmée | Reliquat soldé : mesure faite au poste le 29/11 (`ef0c248`, `docs/revues/20261129-s11-cloture/mesures/p1-chromium/`), défaut infirmé (`366ff1d`). La consigne qui en est née n'est écrite nulle part de durable (GB-6). |
| D-172 | confirmée | Mesuré à la tête : 9 416 caractères (l. 15720-15837), sous 10 500 ; selon `CONVENTIONS.md` l. 32, « à vérifier » désigne un effet de césure, non un dépassement : ni exception ni condensation n'étaient dues. |
| D-175 | confirmée | Le défaut du montage (fermeture suspendue à un préalable sans date butoir) a été reconnu (leçon (i) de S11) et corrigé dans A5. |
| D-176 | → GB-1 | Cinq sources de classe A lisibles sans frais n'ont pas été lues ; trois sont citées sans mention. |
| D-177 | confirmée | Classement fondé sur une preuve : OpenAlex répond `is_oa: false` pour chaque source (#388, commentaire `7261787180`) ; les deux sources réellement libres avaient été remises par le mainteneur le 07/11 (cas (2) appliqué). |
| D-178 | confirmée | Les relevés sont rejouables (requête, heure, réponse, SHA-256 en commentaire d'issue ; `docs/references/verifications-fl.md`). La pratique, employée trois fois, n'est écrite dans aucune règle (GB-6). |
| D-179 | confirmée | Tri conforme à l'ADR 0018, § 3 : l'agent a tout rapporté, le doute sur E5 a été présenté, le mainteneur a tranché. Deux points transmis à d'autres relecteurs (§ 4). |
| D-180 | → GB-1 | L'un des sept mineurs écartés est une omission dans le document remis, contraire à la décision de clôture de #388. |
| D-181 | confirmée | Plan adopté dans les formes ; plafond de cinq numéros tenu à l'ouverture. |
| D-182 | confirmée | Passage de quatre `Closes` en « Refs » contrôlé (Q-45-12) ; les quatre issues ont été fermées par A5 et JS3. |
| D-183 | confirmée | Écart à la règle 10, signalé par la session elle-même (handoff `7259401806`) et corrigé en 3 min 33 s, avant la fusion. Garde à écrire : GB-6. |
| D-184 | confirmée | C'est l'ordre du circuit 2 : lecture du texte, avis, décision, puis code. |
| D-185 | confirmée | Suppression constatée ce jour (`git ls-remote --heads origin` : `main`, `claude/revue-version-4.0.0`, une branche dependabot). Effet de bord : défaut mineur 3. |
| D-188 | → GB-3 | Seconde décision réservée par l'avis d'`actuary`, non posée au mainteneur et écrite comme « implicite ». |
| D-189 | → GB-2 | « Circuit 2 allégé » : circuit que `CLAUDE.md` ne définit pas ; ni tableau avant / après ni script versionné pour le seul changement cassant de la version. |
| D-193 | confirmée | Preuve de remplacement suffisante : seconde revue d'`app-review` sur onze scénarios, lot de l'application rejoué (639/639). |
| D-194 | confirmée | #637 fermée par A5 ; variante H1 traitée dans la même correction et mesurée (PA-3, 5 sur 5). |

### 1.3 Réponses aux trois points posés par la session

**a) Écarts aux règles écrites admis au cas par cas, et suite proposée**

| Règle | Écarts relevés dans le lot | Fréquence | Suite proposée |
|---|---|---|---|
| ADR 0007, plafond de cinq numéros | S11 à six numéros (#636), par décision expresse | 1 branche sur 6 | Aucune : c'est l'application de l'annotation du 10/11. |
| ADR 0007, ordre plan → décision → ouverture | A3 ouverte avant son plan (D-118) | 1 sur 6 | Aucune : isolé, sans effet. |
| ADR 0007, périmètre fixé par le plan | A5 étendue au moteur par décision « implicite » (D-188) | 1 sur 6 | Règle écrite sur le visa : GB-3. |
| Règle 9 (passage unique de `docwriter`) | S8 : deux rappels et un commit de README ; S9 : `f06c484` après le passage ; S10 : `a5f94f9` avant, `eb27340` avant deux commits de code | 3 sur 6 | Annotation de l'ADR 0010 : GB-7. |
| Règle 10 (revue finale avant la sortie du brouillon ; toute correction postérieure revue) | S11 sortie sans revue finale, corrigée en 3 min 33 s (D-183) ; S9 : `6f93a86` sans revue tracée ; S10 : majeur accepté sans correction, sur estimation | 3 sur 6 | Case au gabarit de PR : GB-6. La règle se garde. |
| Routage, § 10 (fiche d'office) et § 3 (ADR d'architecture) | S9 : retouche par `coder` en circuit 1 (D-162) ; A5 : ADR 0022 par `architect` en routine (bilan d'A5, écart (6)) | 2 sur 6 | Rendre l'écart vérifiable ou renoncer à le vérifier : GB-6. |
| Routage, § 7 (bilan du journal collé avant la fin de chaque session cloud) | A3, S8, S9 : non relu au point d'étape ; S10 : absent ; S11 : partiel ; tenu et relu sur A5 seule | 5 sur 6 | Idem : GB-6. |
| ADR 0018 (tri des mineurs) | Aucun écart de procédure ; une lacune de critère (documentation ↔ littérature) | — | Critère à préciser : GB-1, solution 3. |
| Visa exprès et préalable (handoffs de la PR #623) | 28/11 (visa de session), 29/11 (décision implicite) ; l'exception d'origine est du 25/11 | 2 dans les 4 jours qui suivent la règle | Règle écrite, ou abandon : GB-3. |

**b) Reliquats promis : état à la tête de `main`**

| Reliquat | État | Pièce |
|---|---|---|
| Mesure sous Chromium (S10, D-171) | soldé le 29/11 | `ef0c248` ; `docs/revues/20261129-s11-cloture/mesures/p1-chromium/` (`mesure_p1.R`, `mesures_p1.tsv`) ; avis `366ff1d` : défaut non confirmé |
| Relevé au poste des scripts changés par S8 (D-157) | soldé le 27/11 | `docs/revues/20261126-jalon-3.1.1/poste-windows/README.md` l. 78-80 |
| Durées unitaires (D-160, D-168) | soldé par #635, puis de nouveau incomplet | `75209d2` ; à la tête, `test_perequation.R` absent de `tests/durees_unitaires.tsv` (défaut mineur 2) |
| Relevés des sources de #377, #388, #501 (D-175 à D-178) | faits le 29/11 ; Mack (1997) [V] ; les autres non lues | commentaires `7261769706`, `7261778959`, `7261787180` ; `docs/references/inventaire-non-relu.md` l. 58-68 ; suite : GB-1 |
| Veille de #463 au PDF de S10 | rattrapée le 29/11 à 09:03 UTC | fiche S10, l. 5088 |
| Trois branches distantes (D-185) | supprimées | `git ls-remote --heads origin`, 23/12 |
| Contrôles manuels de KR, rapports figés sur données réelles (R1), rendu de R46 v3, barre de progression lognormale, légende du cas « degenere » | **non faits, sans issue** | FdR l. 9208 ; fiche JS3 (« Reliquats ») ; `docs/revues/20261130-js3-jalon/README.md` l. 13 ; suite : GB-4 |
| Calibration de la ligne Bartels dans `tests/calibration_mc_t8.R` ; piste Kruskal-Wallis par diagonale ; vigilance V1 de `regulatory` | renvoyés « après la phase » ou « au mainteneur », sans issue | synthèse de S11, mineurs `actuary` 1 et 5, `regulatory` V1 ; FdR l. 9208 ; cités en GB-4 |

**c) Une décision d'organisation a-t-elle laissé passer, sans contrôle, un changement de résultat ou une affirmation du dossier ?**

- **Changement de résultat : non.** Les trois changements de la période ont été contrôlés : A3 (visa des verdicts donné avant le commit `32d9895`, E-26/11) ; S10 (verdicts ajoutés par #48 visés à PM-2 ; le « visa de session » du 28/11 n'a couvert qu'une régénération à feuilles ajoutées et un patch non numérique, reconfirmés avant la fusion) ; A5 (identité de σ_USP hors refus vérifiée par `audit` sur 40 cas, et remesurée ici sur trois : GB-2). Ce qui manque pour A5 est la pièce versionnée, non le contrôle.
- **Affirmation du dossier : oui, une.** Trois sources de classe A sont citées dans le document étiqueté sans la mention de non-relecture que la décision de clôture supposait (GB-1).

## 2. Constats de version

Sept constats : un défaut majeur (GB-1) et six décisions à reconfirmer. Aucun n'est d'importance haute : aucun ne touche σ_USP, un verdict ou une p-value de la version.

### GB-1 — Trois sources qui fondent un test sont citées dans le document étiqueté sans dire qu'elles n'ont pas été lues

- **Nature** : défaut, **majeur** (contradiction entre la décision de clôture consignée et le document remis).
- **Importance** : normale.
- **Objet** : D-180 (tri des mineurs d'A5) et D-176 (compte JSTOR gratuit assimilé à un accès payant) ; décision de PA-2 d'A5 (E-29/11 (PL, P3, PA-2)).
- **Constat et preuve.**
  1. Le critère de clôture de #388 est écrit dans la fiche S11 (FdR l. 5171) : « pour chaque notice, le statut [V], ou [P] ou [NV] gardé par décision du mainteneur **avec sa mention datée dans le `.tex`** ». La décision de PA-2 (FdR l. 5205 et 5680) ferme #388 sur ce motif : « mention datée gardée, #388 et #501 fermées par la PR ». *Vérifié.*
  2. Trois notices de classe A, de statut [P] (texte non lu), n'ont **aucune mention** dans le document, ni dans la fiche, ni dans la bibliographie : *vérifié* à la tête.
     - `docs/latex/doc_tests_usp.tex:11657-11659`, `\refl` de `fiche:mann-kendall` : H. B. Mann (1945) ; la notice de Kendall et Gibbons (l. 21578-21587) dit « Ouvrages non relus par le projet » (l. 21585), rien de tel pour Mann ;
     - `docs/latex/doc_tests_usp.tex:11730-11731`, `\refl` de `fiche:cox-stuart` : D. R. Cox et A. Stuart (1955) ;
     - `docs/latex/doc_tests_usp.tex:11992-11993`, `\refl` de `fiche:breusch-pagan-1979` : T. S. Breusch et A. R. Pagan (1979).
     Le document porte par ailleurs 46 mentions de non-relecture (`grep -c -i -E 'non relue?s?\b|non relu sur pièce'`), dont celles de Pitman (l. 21627) et de Best et Roberts (l. 21619) : la convention existe, elle n'est pas appliquée à ces trois sources. La bibliographie (`sec:biblio`, à partir de la l. 21520) n'a aucune entrée `\item` qui nomme Mann, Stuart ou Breusch (recherche sur toutes les lignes `\item` qui suivent le label : vide).
  3. L'inventaire versionné classe pourtant les trois en A et les dit « cas (3), mention gardée (PA-2, 29/11) » : `docs/references/inventaire-non-relu.md` l. 58 (Mann : « loi exacte de S de Mann–Kendall, p-value exacte retenue »), l. 61 (Cox et Stuart : « p exacte binomiale du test de Cox–Stuart »), l. 68 (Breusch et Pagan : « statistique BP79 (p de Monte-Carlo retenue) »). *Vérifié.*
  4. `docwriter` l'avait relevé le 29/11, et la ligne a été écartée : `docs/revues/20261129-a5-cloture/revue-finale-a5.md`, § 4 : « fiches de Mann (1945), Cox et Stuart (1955), Breusch et Pagan (1979) — classe A [P] sans mention « non relu » dans le `\refl` — `docwriter`, 29/11 — aucun critère ». Le tri applique bien la lettre de l'ADR 0018 : sa liste fermée (§ 2) vise une affirmation fausse de la documentation **sur le code** (E5), pas sur une source. C'est une lacune du critère, non une erreur de procédure. *Vérifié.*
  5. Ces trois sources, avec Pitman (1937) et Best et Roberts (1975), sont celles qu'un compte JSTOR personnel gratuit ouvrirait, selon les deux relevés (#388, commentaire `6712838342` du 07/11, point « Comptes et achats » ; commentaire `7261787180` du 29/11, « Bilan »). La règle du mainteneur (Q-63-10, FdR l. 5172) ne réservait le cas (3) qu'à un accès « payant ou institutionnel » ; Q-81-6 (a) y a assimilé le compte gratuit, sur recommandation d'`architect-approfondi`. Le motif de cette recommandation n'est pas dans le dépôt : *non vérifié*. Que JSTOR ouvre aujourd'hui ces cinq titres à un compte gratuit est une affirmation des relevés : *hypothèse*.
- **Ce que cela change.** Un lecteur du dossier lit que la loi exacte de Mann–Kendall, la p exacte de Cox–Stuart et la statistique de Breusch–Pagan (1979) s'appuient sur des textes cités sans réserve, alors que le projet ne les a pas lus et le dit pour toutes ses autres sources non lues. Aucun chiffre n'en dépend : les lois sont recalculées par le moteur (`mk_p_exacte()`, loi binomiale, Monte-Carlo). C'est la sincérité de la bibliographie du dossier qui est en cause, et #388 est fermée `completed` sur un critère que trois notices ne remplissent pas.
- **Solutions.**
  1. **Ajouter la mention aux trois `\refl`** (« texte non relu par le projet », avec ce que la fiche en retient). Effet : le document dit vrai, le critère de #388 est rempli. Coût : une issue courte, un passage borné de `docwriter`, visa d'`actuary`, un PDF.
  2. **Lire les cinq sources** par un compte JSTOR gratuit (le mainteneur télécharge, une session relève hors dépôt, avec SHA-256, comme pour Mack (1997)), puis passer les notices en [V] ou corriger les écarts. Effet : cinq notices de classe A sur dix-sept sortent de l'inventaire ; Q-81-6 (a) est renversée. Coût : une à deux heures du mainteneur, un relevé, un passage de `docwriter`.
  3. **Compléter le critère E5 de l'ADR 0018** par une annotation : « ou sur une source : résultat, page ou propriété prêtés à un texte que le projet n'a pas lu, sans le dire ». Effet : un constat de ce type ne sera plus écarté faute de critère. Coût : une annotation d'ADR, une ligne de `CONTEXT.md`.
  4. **Maintenir** : l'inventaire versionné dit l'état réel ; le document reste muet sur trois sources.
- **Avis du relecteur.** Solution 1 dans cette branche (le défaut est dans le document étiqueté), et solution 3 avec elle. La solution 2 est la meilleure sur le fond, pour un coût faible ; elle revient au mainteneur, qui seul peut ouvrir le compte. Ce que les trois fiches prêtent exactement à ces sources est une question pour `actuary` (§ 4).

### GB-2 — Le seul changement cassant de la version (#634) n'a ni tableau avant / après ni script versionné, au titre d'un « circuit 2 allégé » que les règles ne définissent pas

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-189.
- **Constat et preuve.**
  1. Depuis A5, un calcul sur le segment 1 de l'annexe XIV sans la déclaration `activite_perequation` est refusé. C'est ce qui a fait passer la version de 3.1.1 à 4.0.0 (Q-82-3 (a), FdR l. 5681 : « un appel valable est refusé »). *Vérifié.*
  2. La fiche A5 (FdR l. 5204) et l'ADR 0022 (l. 109) posent : « pas de tableau avant / après numérique à viser ». Le corps de la PR #638 coche « aucun résultat changé » et « Changement de σ_USP ou d'un verdict : sans objet ». `docs/tableaux/` n'a aucun fichier pour #634 (`ls docs/tableaux | grep 634` : vide). *Vérifié.*
  3. Trois textes du projet lisent autrement un σ_USP rendu puis refusé : `CONTEXT.md` l. 330, « **E1** effet sur σ_USP (valeur changée, rendue à tort ou refusée à tort) » ; `CLAUDE.md`, « Un commit par issue qui change un résultat, avec son tableau avant / après […] et son visa » ; et le précédent d'A1, où le même cas a reçu un tableau et un visa (FdR l. 5628-5629 : « Visa du tableau avant / après à l'étape 6b (F1 et F4 : σ_USP rendu, puis refus) »). *Vérifié.*
  4. « Circuit 2 allégé » n'existe pas dans `CLAUDE.md`, qui connaît quatre circuits. Le terme vient de l'avis d'`actuary` (`docs/revues/20261129-a5-pl-634/actuary-avis-634.md` l. 81). Dans les faits, A5 a suivi le circuit 2 entier (lecture, avis, décision, `coder-approfondi`, audit léger, contrôle de `regulatory`, `docwriter`, revue finale complète) : l'allègement se réduit au tableau et au visa. *Vérifié* (fiche A5, cases 2 à 6).
  5. Le contrôle de fond a eu lieu : la revue finale d'`audit` compare l'ancien moteur et le nouveau sur 40 cas, « 40/40 `identical()` hors champ ajouté » (`revue-finale-a5.md` l. 17). Mais son script n'est pas versé : `docs/revues/20261129-a5-cloture/mesures/` ne contient que `pa3/`. *Vérifié.*
  6. Mesure refaite ici, hors dépôt (script en annexe, moteur de `46d4972` contre moteur de la tête, B = 99, segment 1 de l'annexe XIV, date de référence 2026-12-31) :

     ```
     premium   | avant (46d4972), sans declaration   : ok ; sigma_USP = 0.106222802122154
     premium   | apres (tete), sans declaration      : REFUS : Declaration d'activite soumise a un systeme de perequation exigee (activite_perequation absente) […]
     premium   | apres (tete), declaration FALSE     : ok ; sigma_USP = 0.106222802122154
     premium   | apres (tete), declaration TRUE      : REFUS : Activite soumise a un systeme de perequation declaree (activite_perequation = TRUE) […]
     reserve1  | avant : ok ; sigma_USP = 0.107552802122153 | apres, sans declaration : REFUS | apres, FALSE : ok ; sigma_USP = 0.107552802122153 | apres, TRUE : REFUS
     reserve2  | avant : ok ; sigma_USP = 0.0285078536343528 | apres, sans declaration : REFUS | apres, FALSE : ok ; sigma_USP = 0.0285078536343528 | apres, TRUE : REFUS
     ```

     Sur ces trois cas, la valeur déclarée « non soumise » est celle d'avant, à quinze chiffres : la décision n'a laissé passer aucun changement de valeur. *Vérifié*, constat sur trois cas, non une preuve générale.
- **Ce que cela change.** Rien pour les résultats. Pour le dossier : le changement qui justifie le numéro de version n'a pas sa pièce « avant / après », alors que tous les autres changements de la version l'ont. Pour l'organisation : la prochaine correction qui remplace un σ_USP par un refus n'a pas de règle, et deux précédents contraires (A1, A5).
- **Solutions.**
  1. **Verser la pièce et écrire la règle** : un tableau `docs/tableaux/<date>-issue634-…md` produit par un script suivi (celui de l'annexe peut servir de base), soumis au visa ; et une ligne de `CLAUDE.md`, « Approbation des changements de résultats » : « un σ_USP rendu qui devient un refus, ou l'inverse, est un changement de résultat ». Coût : une issue, un passage de `coder` (script sous `tests/` ou dans le dossier de revue), une minute de calcul, un visa.
  2. **Écrire la règle inverse** : un refus nouveau décidé par le mainteneur à la lecture du texte ne demande ni tableau ni visa, l'identité hors refus étant prouvée par un script versé. Définir alors « circuit 2 allégé » dans `CLAUDE.md`. Coût : un commit `claude:` ; le précédent d'A1 devient l'exception.
  3. **Maintenir** : la décision de lecture du mainteneur et la revue finale d'`audit` tiennent lieu de visa ; le terme « circuit 2 allégé » reste propre à A5.
- **Avis du relecteur.** Solution 1. Le glossaire range déjà le refus d'un σ_USP parmi les effets sur σ_USP ; la pièce coûte une minute, et son absence est la seule entorse de la version à « tout résultat changé est identifié, quantifié, expliqué ». Dans les trois cas, retirer « circuit 2 allégé » du vocabulaire ou le définir.

### GB-3 — La règle « visa exprès et préalable du mainteneur » n'est écrite que dans deux handoffs, et elle a été écartée deux fois dans les quatre jours suivants

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-120, D-165, D-188 ; D-166 à titre de contre-exemple.
- **Constat et preuve.**
  1. La règle est née du handoff `7176903328` de la PR #623 (25/11) : « À partir de la session suivante, l'exception ne vaut plus. Toute décision qui revient au mainteneur demande son visa **préalable** […]. Il n'y a ni visa implicite ni visa a posteriori. » Le handoff `7188890324` (26/11) la répète. Elle n'est ni dans `CLAUDE.md`, ni dans les fiches, ni dans `docs/agents/` : `grep -rn -i -E 'visa (exprès|préalable)|préalable exprès|a posteriori' CLAUDE.md .claude/agents .claude/rules .claude/skills docs/agents` ne rend rien. *Vérifié.*
  2. **28/11 au soir (S10)** : « Visas : tous accordés par le mainteneur pour la session du 28/11 au soir, à vérifier et réaccorder a posteriori » (PR #632, handoff `7246598572`). Ce visa de session a couvert la régénération des références de #386, le patch de références de `0881e33`, les tris ADR 0018 et l'acceptation d'un constat **majeur** d'`app-review` (« Accepté au titre du visa de session »). Le tout a été reconfirmé en bloc le 29/11 (`4aa2e53`), avant la fusion. *Vérifié.*
  3. **29/11 (A5)** : l'avis d'`actuary` réservait deux décisions au mainteneur (« la lecture, et l'entrée du moteur dans le périmètre d'A5 », `actuary-avis-634.md` l. 149, et l. 81 : « Il faut une décision expresse d'élargir le périmètre »). Une seule a été posée ; la seconde est écrite dans la fiche comme « **décision implicite** du mainteneur […] sans question séparée » (FdR l. 5183). *Vérifié.*
  4. Aucun visa de σ_USP ou de verdict n'a été donné sous ces régimes : celui d'A3 est préalable et exprès (E-26/11), celui de S10 (PM-2) a été donné dans la journée du 28/11, avant le visa de session. *Vérifié.*
  5. À l'inverse, l'autorisation donnée d'avance de sortir S10 du brouillon (D-166) portait des conditions vérifiables (handoff `7244887080`, « Reste à faire », point 6) ; un majeur étant apparu, la session a attendu la reconfirmation du mainteneur et n'est sortie du brouillon que le 29/11. *Vérifié* (handoffs `7246598572` et `7253293619`).
- **Ce que cela change.** Pour qui relit le dossier : savoir qui a approuvé quoi, et quand, demande de lire les handoffs un à un. Pour les sessions : la règle en vigueur dépend du dernier handoff lu ; une session qui part de `CLAUDE.md` ne la connaît pas.
- **Solutions.**
  1. **Écrire la règle dans `CLAUDE.md`**, en trois rangs : (a) toujours exprès et préalable, jamais délégable : visa de σ_USP ou de verdict, choix entre des options, extension de périmètre, acceptation d'un constat bloquant ou majeur, ordre de régénération des références ; (b) autorisation d'avance admise si ses conditions sont des faits vérifiables (sortie du brouillon) ; (c) « visa de session » admis sur décision du mainteneur, borné au rang hors (a), avec la liste des actes dans le handoff et leur reconfirmation avant la fusion. Coût : un commit `claude:`.
  2. **Écrire la règle stricte du 25/11 telle quelle** (ni implicite, ni a posteriori, sans exception). Effet : les sessions de soirée s'arrêtent à chaque décision. Coût : un commit `claude:` ; des branches plus lentes.
  3. **Abandonner la règle** : la retirer des handoffs, s'en tenir à `CLAUDE.md` actuel (visa de σ_USP et de verdict, création d'issue).
  4. **Maintenir** : la règle reste portée par les handoffs.
- **Avis du relecteur.** Solution 1 : elle décrit ce que le mainteneur a fait de lui-même les 28 et 29/11, et elle met hors délégation les actes qui comptent. La décision « implicite » du 29/11 ne se reproduirait pas : une décision que l'expert réserve au mainteneur lui est posée.

### GB-4 — Cinq contrôles au poste, promis entre la remise (15/11) et A3 (26/11), n'ont jamais été faits ; la version est étiquetée sans eux et aucune issue ne les porte

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-121 ; décision du mainteneur du 30/11 au soir (E-01/12 (fin de JS3), (ii)).
- **Constat et preuve.**
  1. À la clôture du passage de remise (15/11), la fiche KR écrit (FdR l. 3894) : « **Restent ouverts** : les contrôles manuels de l'étape 3 sur le poste, l'étiquette annotée et les rapports figés sur données réelles avec la date de référence du calcul (R1) ; ils sont repris comme conditions de la phase S ». Les contrôles manuels sont « classeurs Excel, md5 du rapport figé, impressions GPU de #566 et #576 » (`docs/revues/20261114-passage-de-remise/README.md` l. 35). *Vérifié.*
  2. S'y sont ajoutés : le rendu du correctif R46 sous plotly 4.10.4 (« non vérifié par la session », FdR l. 147) ; la barre de progression lognormale « vérifiée au poste local, issue seulement si défaut » (Q-73-5 (a), FdR l. 5640) ; la légende plotly du cas « degenere », « observée à la revue périodique d'`app-review` » (Q-76-7 (a), (ii), FdR l. 5662), écartée dans A3 sur une estimation (« rognage estimé sous environ 330 px, non mesuré dans un navigateur », corps de la PR #623). *Vérifié.*
  3. La revue intégrale d'`app-review` de S11 n'a pas observé cette légende : `grep -i -E 'degenere|dégénér'` ne rend rien dans `app-review-integral-s11.md` ni dans la synthèse de S11. *Vérifié.*
  4. Les cinq points sont rappelés à trois points d'étape successifs (FdR l. 9054, 9097, 9143), proposés « sans condition » à la visite au poste de JS3 (Q-82-8 (a)), puis : « rappels du 78e point : non faits » (`docs/revues/20261130-js3-jalon/README.md` l. 13), « laissés au mainteneur » (fiche JS3, « Reliquats »), « à votre charge, hors branche » (FdR l. 9208). Aucune issue : l'export des 26 issues de la version n'en contient pas. *Vérifié* pour l'export ; l'absence d'une issue ouverte plus ancienne est *non vérifiée* (GitHub non interrogé).
  5. Deux autres engagements sont dans le même état : la calibration de la ligne Bartels de `tests/calibration_mc_t8.R` (« à inclure à la prochaine relance de la campagne », synthèse de S11) et la vigilance V1 de `regulatory`. *Vérifié.*
- **Ce que cela change.** Ce sont des contrôles de l'application sur un vrai poste : impression, rapport figé sur données réelles, rendu de graphiques. Aucun ne touche le moteur. Mais le premier était une condition de la phase S, la phase est close et étiquetée, et la condition s'est éteinte sans décision qui la lève. L'ADR 0018 ne les rattrape pas : ce ne sont pas des problèmes constatés, ce sont des vérifications non faites.
- **Solutions.**
  1. **Une issue `ready-for-human` pour le lot**, sur le modèle de #625 (créée le 26/11, faite et fermée le 27/11) : liste des cinq contrôles, ce que chacun doit montrer, où verser le relevé. Coût : une issue ; une visite au poste.
  2. **Les faire dans cette revue**, à l'étape 7 : `app-review` relit l'interface en entier, et la mesure au navigateur est possible en session depuis A5 (PA-3). Restent au poste l'impression et les données réelles. Coût : un brief plus large pour `app-review`.
  3. **Les abandonner par une décision datée** (M-n), point par point, avec le motif ; par exemple les classeurs Excel, sans objet depuis la décision du 18/11 « pas de corpus Excel ni LibreOffice ». Coût : une ligne de la feuille de route.
  4. **Maintenir** : ils restent une ligne « à votre charge » du § 5.
- **Avis du relecteur.** Solutions 2 et 3 ensemble, puis 1 pour ce qui reste : trier d'abord ce qui est devenu sans objet, mesurer en session ce qui peut l'être, et porter le reliquat par une issue. Une promesse reconduite quatre fois sans date est une dette que la feuille de route ne sait pas faire tomber.

### GB-5 — La lecture « un verdict est faux dès qu'il change pour un seuil α saisi » n'est écrite dans aucune règle, et elle rend urgente toute erreur de p-value

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-3 (relecteur principal : `actuary`) ; conséquence sur D-117.
- **Constat et preuve.**
  1. La lecture est du mainteneur, le 25/11, à la création de #620 : « E2 retenu par le mainteneur (lecture « toute entrée admissible » de l'ADR 0018, α saisi compris) » (#620, en-tête). Elle n'est ni dans l'ADR 0018, ni dans `CONTEXT.md` : `grep -n -i -E 'α saisi|alpha saisi|seuil saisi' CONTEXT.md docs/adr/0018*.md` ne rend rien. *Vérifié.*
  2. L'ADR 0018 distingue E2 (effet sur un verdict) et E3 (effet sur une p-value), et ne rend **urgent** (§ 5.1) qu'un « σ_USP, verdict ou conformité faux sur une entrée admissible de l'état en service ». Or une p-value qui passe de p₁ à p₂ change le verdict pour tout α compris entre les deux. Avec la lecture D-3, tout E3 est donc aussi un E2, et relève du § 5.1. La distinction de l'ADR disparaît. *Raisonnement, vérifié sur #620* : p d'Alpha de 0,023 à 0,010, verdict changé pour α ∈ ]0,010 ; 0,046] (#620, l. 42).
  3. Effet mesuré de cette lecture sur la version : #620 urgente, seule dans A3 (11 h 46 de PR) ; un jalon court 3.1.1 par la règle de Q-75-5 ; une batterie sous Windows (#625) ; une étiquette `v3.1.1` dont la pose échoue (#628, #630), puis l'abandon des étiquettes intermédiaires (E-27/11 (étiquettes)). *Vérifié* (FdR l. 5656-5672).
- **Ce que cela change.** Au prochain défaut de p-value sur une entrée admissible, la session qui lit l'ADR 0018 le classera courant (§ 5.2) ; celle qui connaît #620 le dira urgent. Le classement décide de l'ordre des branches.
- **Solutions.**
  1. **Annoter l'ADR 0018** : un verdict changé à un α saisi suffit à garder le problème (ce que E3 fait déjà) ; l'urgence du § 5.1 se juge au seuil par défaut 0,10, sauf décision expresse du mainteneur, comme pour #620. Coût : une annotation, une ligne de `CONTEXT.md`.
  2. **Annoter l'ADR 0018 avec la lecture D-3 entière** : toute erreur de p-value sur une entrée admissible de l'état étiqueté est urgente. Effet : règle cohérente, branches interrompues plus souvent.
  3. **Maintenir** : lecture au cas par cas, portée par #620.
- **Avis du relecteur.** Solution 1 pour la forme ; le fond (un α saisi est-il une entrée au même titre qu'une donnée, à T = 8 ?) revient à `actuary`, relecteur principal de D-3.

### GB-6 — Les consignes tirées des bilans ne sont écrites que dans la feuille de route, et le contrôle du modèle servi n'a été possible que sur une branche sur six

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-162, D-171, D-178, D-183.
- **Constat et preuve.**
  1. **Modèle servi.** `docs/agents/routage.md`, § 5.3 : « la session principale compare le modèle servi, relevé par le journal (§ 7), au modèle demandé » ; § 7 : en session cloud, la sortie de `bilan_journal.sh` est collée dans la PR avant la fin de la session. Or : S9, journal « non relu » (FdR l. 10007) ; S10, journal absent, « troisième occurrence connue (E1e, S9, S10) : les modèles servis ne sont pas vérifiables » (l. 10031) ; S11, bilan de la seule dernière session (l. 10048) ; JS3, « aucun bilan de la session cloud du 30/11 » (l. 10098) ; pour A3 et S8, journal « non relu ici » aux calibrations (l. 9929, 9981). Seule A5 a un bilan collé et relu (l. 10081). *Vérifié.*
  2. Conséquence : les deux écarts de routage connus restent des hypothèses. La retouche `6f93a86` de S9, faite par `coder` en circuit 1 où le § 10 impose `coder-approfondi`, est tracée dans la PR #629 mais « non vérifiée » au bilan (FdR l. 9999, 10013) ; l'ADR 0022, ADR d'architecture rédigé en routine au lieu de Fable, est « consigné sans reprise » (l. 10073).
  3. **Mesure au navigateur.** La consigne « mesure sous Chromium au poste pour toute branche d'affichage, placée comme point d'arrêt avant la sortie du brouillon, non comme condition levable » (FdR l. 10038) est née de S10, où un majeur d'`app-review` reposait sur une estimation que la mesure a infirmée (l. 10054). Elle n'est dans aucune règle : `grep -rn -i -E 'chromium|navigateur|headless' CLAUDE.md .claude/agents .claude/rules docs/agents docs/exigences.md` ne rend rien. *Vérifié.*
  4. **Revue finale avant la sortie du brouillon.** La règle 10 l'impose ; S11 est sortie du brouillon sans elle, sur ordre, la session le signalant (« Étape 6, revue finale complète […] : **non faite** », handoff `7259401806`). Le gabarit de PR (`.github/pull_request_template.md`) n'a de case ni pour la revue finale, ni pour le bilan du journal, ni pour la mesure au navigateur. *Vérifié.*
  5. **Sessions enfants à accès complet.** Employées trois fois (S10 le 28/11, A5 le 29/11, JS3 le 30/11), sur accord du mainteneur, sans écriture dans le dépôt ; leur journal « reste dans son conteneur archivé » (PR #638). Aucune règle ne les décrit. *Vérifié.*
- **Ce que cela change.** Rien pour les résultats. Les règles de routage (ADR 0013, ADR 0015) promettent une preuve du modèle servi que le dépôt n'a produite que pour une branche sur six ; et quatre pratiques qui ont fait leurs preuves dépendent de la mémoire de la feuille de route, qui pèse 4,2 Mo.
- **Solutions.**
  1. **Outiller par le gabarit de PR et une ligne de règle** : trois cases (« revue finale complète versée avant la sortie du brouillon » ; « bilan du journal collé, une fois par session cloud » ; « mesure au navigateur faite, si l'affichage change ») ; une puce de `CLAUDE.md` sur les sessions enfants (accord du mainteneur, lecture seule, relevé avec requête, heure, réponse et SHA-256, bilan du journal collé avant archivage). Coût : un commit `repo:`, un commit `claude:`.
  2. **Renoncer à vérifier le modèle servi en session cloud** : annoter le § 5.3 du routage (« vérifié quand le journal existe ; sinon déclaré non vérifiable dans la PR ») ; garder le reste de la solution 1. Coût : un commit `docs:`.
  3. **Automatiser** : le hook `SubagentStop` écrit le bilan dans un commentaire de la PR. Coût : outillage et droits de la session, à instruire.
  4. **Maintenir** : consignes reconduites de bilan en bilan.
- **Avis du relecteur.** Solution 1, avec la franchise de la solution 2 tant que la 3 n'existe pas : une règle que cinq branches sur six n'ont pas pu prouver vaut mieux écrite pour ce qu'elle est.

### GB-7 — Le passage unique de `docwriter` a été dérogé sur trois branches sur six, chaque fois au cas par cas

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-169 ; D-28 et l'écart (3) de S8 à l'appui.
- **Constat et preuve.**
  1. **S10** : pour rétablir la concordance après l'ajout du test de Bartels, la session a écrit elle-même une « fiche minimale » : `a5f94f9`, 90 lignes ajoutées et 17 retirées dans le `.tex` (`git show --numstat`). L'exception invoquée (M32) borne ce commit à « retirer ou renommer le nom cité, rien de plus » (ADR 0010, l. 121). La fiche a été reprise par `docwriter` (`5d806f7`) et tout le diff visé par `actuary` (`646d3ca`) : rien d'invalidé n'est resté. *Vérifié.*
  2. **S10 encore** : le commit `docs:` `eb27340` précède deux commits de code (bilan de S10, écart (4), FdR l. 10021).
  3. **S9** : `f06c484`, commit `docs:` après le passage, « exception de la règle 9 […] au titre du constat d'un vérificateur » (FdR l. 5673).
  4. **S8** : « `docwriter` rappelé deux fois » après des corrections de revue finale, et un commit de README hors plan (FdR l. 9973) ; la leçon (iii) du bilan propose de « prévoir ce rappel borné plutôt que de le subir » (l. 9979).
- **Ce que cela change.** Le but de la règle 9 (ne pas réécrire des fiches que la suite rendra fausses, une validation d'`actuary` sur le diff entier) a été tenu chaque fois. Mais deux cas reviendront à coup sûr : tout test nouveau fait tomber la concordance avant `docwriter`, et toute correction de revue finale qui touche un texte documenté appelle un rappel.
- **Solutions.**
  1. **Annoter l'ADR 0010** : (a) M32 couvre, pour un test nouveau, une fiche d'attente aux rubriques vides qui renvoie à la spécification versée, écrite par `docwriter` sur consigne bornée, jamais par la session ; (b) après la revue finale, un rappel borné de `docwriter` est de droit, revu sur son diff. Coût : une annotation, une ligne de `CLAUDE.md`, « Règle 9 ».
  2. **Rendre la concordance tolérante** à un test sans fiche pendant la vie d'une PR brouillon (échec à la sortie du brouillon seulement). Effet : plus de fiche d'attente. Coût : `tests/concordance_doc_moteur.R` et la CI ; à instruire par `audit`.
  3. **Maintenir** : exceptions au cas par cas, tracées au bilan.
- **Avis du relecteur.** Solution 1 : elle écrit ce qui se fait déjà et retire à la session l'écriture de fond dans le `.tex`, qui n'est pas son rôle (« ceux qui écrivent ne vérifient pas »).

## 3. Défauts mineurs

1. `docs/feuille-de-route.md:4881`, `:5668` et `:9977` — le critère d'équilibre de #561 est dit « tenu : 1145 / 1146 / 1145 s, 0,1 % ». Les lots sont répartis par l'algorithme LPT à partir de la même table (`tests/durees_unitaires.tsv:2`) : leurs charges estimées sont équilibrées par construction, le critère ne peut pas échouer. Il fallait l'écrire « abandonné, non mesurable sur des exécuteurs partagés ». La leçon (i) du bilan de S8 (« à écrire ainsi d'emblée dans les plans ») généralise ce critère sans portée ; elle heurte la leçon CR1 tirée deux jours plus tard (« un contrôle qui ne peut pas échouer ne certifie rien », l. 10002).
2. `tests/durees_unitaires.tsv:7-8` — l'en-tête annonce « Une ligne par fichier `tests/unitaires/test_*.R` » ; à la tête, `test_perequation.R` (ajouté par A5) n'y est pas et prend 60 s par défaut (67 fichiers, 66 lignes utiles). Même défaut que celui que #635 venait de solder.
3. `docs/revues/20261128-s10-bartels-enveloppes/synthese.md:52-53` — cite le commit `4826b49`, devenu inaccessible depuis la suppression de `claude/regeneration-48` (`git cat-file -t 4826b49` : « Not a valid object name » ; de même `927aadd`). La note d'avertissement est dans la fiche S10 de la feuille de route (l. 5090), pas dans la synthèse.
4. Commit `6f93a86` (S9, `tests/unitaires/test_outillage_mesure.R`, 13 lignes) — correction postérieure à la revue finale, sans revue tracée sur son diff (règle 10 : `grep -rn 6f93a86 docs/revues/20261127-s9-mesures/` vide), et confiée à `coder` en circuit 1 (routage, § 10). Deux cas négatifs ajoutés, essai de mutation décrit au message ; aucun effet.
5. `docs/feuille-de-route.md:5673`, `:5678`, `:5682` — décisions consignées après coup : PM-2 de S9 (27/11) portée le 28/11 ; décisions de l'après-midi du 29/11 portées sur A5 ; décisions du 30/11 et du 01/12 portées le 23/12. Toutes tracées comme telles.
6. `docs/feuille-de-route.md:5088` — la fiche S10, « close », garde deux cases non cochées (mesure sous Chromium, veille de #463) alors que les deux actes ont été faits le 29/11 ; seule l'annotation le dit.
7. `docs/revue-de-version.md:16` — renvoie aux « l. 5623 à 5648 à l'ouverture » pour les lignes E-25/11 (Q-75) à E-30/11 (Q-82) ; à la tête `749cb1e` elles sont aux l. 5656-5681 (le quatre-vingt-troisième point a décalé le § 4).
8. `CLAUDE.md:98` — « Document unique (~20 500 lignes) » ; le `.tex` en compte 23 722 (`wc -l`).
9. `docs/revues/20261129-a5-cloture/revue-finale-a5.md:17` — la comparaison « 40/40 `identical()` » de l'ancien moteur et du nouveau n'a pas son script dans `mesures/` (qui ne contient que `pa3/`), alors que les revues de S11 versent les leurs (`mesures/revue-finale/`). Repris en GB-2.
10. `.claude/hooks/preparer_r.sh` — le hook n'installe ni shiny ni plotly (constaté dans cette session : `requireNamespace("shiny")` et `("plotly")` rendent `FALSE`). Une batterie lancée en session cloud ne joue donc pas les blocs de l'application qui en dépendent ; `tests/unitaires/test_application.R` le dit (« note : shiny absent […] non exercés (attendu en CI) », 109 assertions). Deux effets relevés : deux régénérations perdues dans S10 (bilan, écart (2)), deux fichiers rejoués dans S11 après une installation par `apt`. Une ligne du hook (`r-cran-shiny`) l'éviterait.

## 4. Questions pour un autre relecteur

- **`actuary`** — GB-1 : que prêtent exactement les fiches `fiche:mann-kendall` (`doc_tests_usp.tex:11656` et suivantes), `fiche:cox-stuart` (`:11729`) et `fiche:breusch-pagan-1979` (`:11991` ; même source citée par `fiche:breusch-pagan-koenker`, `:11883`) à Mann (1945), Cox et Stuart (1955), Breusch et Pagan (1979) : la seule définition, ou une loi, une propriété, une page ? La mention à ajouter en dépend.
- **`actuary`** — GB-5 (D-3) : à T = 8, un seuil α saisi est-il une « entrée admissible » au sens de l'ADR 0018, au même titre qu'une donnée ? La réponse fixe la solution à retenir.
- **`actuary`** — synthèse de S11, mineur `actuary` 1 : la calibration de la ligne Bartels de `tests/calibration_mc_t8.R` n'a pas été exécutée ; elle est « déclarée au `.tex` » et promise « à la prochaine relance de la campagne », sans issue. À confirmer comme mineur ou à porter.
- **`regulatory`** — `docs/revues/20261129-s11-cloture/regulatory-matrice-cloture-s11.md:194`, constat C-2, écarté le 29/11 : les barèmes de crédibilité G(1) et G(2) de l'annexe XVII ne sont pas transcrits dans `sec:segments`, alors que les annexes II et XIV le sont et que le facteur c entre dans σ_USP. La matrice dit elle-même « même nature que l'E1 du lot 2, traité en S2 ». À reconsidérer : traité dans un cas, écarté dans l'autre.
- **`architect`** (consultation sur l'architecture) — ADR 0022 : rédigé en routine alors que le routage (§ 3, § 4.1.3) confie à Fable un ADR qui change des contrats partagés (bilan d'A5, écart (6) ; Q-82-10 (a) : « sans reprise »). La relecture de cet ADR doit avoir la profondeur que sa rédaction n'a pas eue.
- **`app-review`** — `docs/revues/20261129-s11-cloture/app-review-integral-s11.md:93-98`, constat m1 : l'aide de l'onglet Personnalisation (`app.R` l. 816-826 à `da45348`) dit valides sur z les p exactes et asymptotiques sans la réserve de la règle R15, que le `.tex` porte ; le mainteneur n'a pas retenu E5. À relire à la tête.
- **`app-review`** — GB-4 : la légende plotly du cas « degenere » et le rendu de R46 n'ont jamais été observés au navigateur ; un navigateur est-il disponible à l'étape 7 de cette revue ?
- **`audit`** — défauts mineurs 4 et 10 ; et le libellé « les 35 autres » d'une assertion qui en vérifie 28, laissé dans les tests de #636 sur décision (PR #633, mineurs écartés, `app-review` sur le diff de #636).

## 5. Retour

- **Statut** : `complet`. Les 39 décisions portent un verdict ; chaque constat porte sa preuve.
- **Résultat** : 29 décisions confirmées, 10 renvoyées à sept constats (GB-1 à GB-7) ; un défaut majeur (GB-1), six décisions à reconfirmer ; aucune importance haute ; dix défauts mineurs ; huit questions pour d'autres relecteurs.
- **Preuves** : citées dans chaque constat, marquées *vérifié*, *hypothèse* ou *non vérifié*. Commandes exécutées, toutes en lecture seule ou hors dépôt, sous `LC_ALL=C.UTF-8` pour R :
  - `git ls-remote --heads origin` ; `git cat-file -t 4826b49` et `927aadd` ; `git show --stat` de `6f93a86` et `--numstat` de `a5f94f9` ;
  - `grep` sur `CLAUDE.md`, `.claude/`, `docs/agents/`, `docs/exigences.md`, `CONTEXT.md`, l'ADR 0018, le gabarit de PR, `docs/revues/`, le `.tex` (commandes citées dans les constats) ;
  - comparaison des fichiers de `tests/unitaires/` et de `tests/durees_unitaires.tsv` ;
  - taille des fiches `mw:m1d` et `fiche:spread-location` comptée en caractères par R (`nchar(type = "chars")`, fins de ligne comprises) : 12 479 et 9 416 ;
  - `Rscript tests/unitaires/test_application.R` sans shiny (109 assertions, code 0) ;
  - mesure de GB-2 (annexe), environ une minute.
- **Informations manquantes** :
  - le texte des questions Q-79 à Q-82 et de leurs recommandations (comptes rendus d'`architect-approfondi` non versés) : le motif de Q-81-6 (a) n'a pas pu être lu ;
  - le journal des agents des branches de la version : fiche et modèle réellement servis non vérifiables (D-162) ;
  - GitHub non interrogé : l'absence d'issue pour les contrôles au poste (GB-4) est établie sur l'export de la version seulement.
- **Décisions non résolues** (au mainteneur, en séance) : les sept constats. GB-1 et GB-5 gagnent à être présentés après l'avis d'`actuary` sur les questions du § 4.
- **Critères déclenchés** (`docs/agents/routage.md`, § 4) : ADR à annoter si les solutions recommandées sont retenues (0010 : GB-7 ; 0018 : GB-1 et GB-5) ; règles de `CLAUDE.md` à compléter (GB-2, GB-3, GB-6) ; aucun contrat partagé, aucun résultat changé ; seuil « macro » non atteint. Aucun désaccord avec un autre relecteur connu à ce stade.
- **Prochaine action recommandée** : porter à `actuary` les deux premières questions du § 4, puis présenter GB-1 en premier (seul défaut) ; les corrections retenues pour GB-2, GB-3, GB-6 et GB-7 tiennent en commits `claude:`, `repo:` et `docs:` de l'étape 6, celles de GB-1 et des ADR attendent l'étape 9.

## Annexe — script de la mesure de GB-2

Exécuté hors dépôt (`/tmp/claude-0/s/684373063455/scratchpad/gb/mesure_634.R`), après `git show 46d4972:R/engine.R > engine_46d4972.R` (md5 `16432601f4a6fb292e46e77f1de9e691` ; moteur de la tête : `393cfe9d2ff8b4c1f355baf681a83740`). Commande : `LC_ALL=C.UTF-8 Rscript mesure_634.R /home/user/outil_usp <chemin>/engine_46d4972.R`.

```r
args <- commandArgs(TRUE); racine <- args[1]; avant <- args[2]
ln <- utils::read.csv(file.path(racine, "tests", "donnees", "donnees_ln.csv"))
tri <- local({ df <- utils::read.csv(file.path(racine, "tests", "donnees", "triangle_mw.csv"))
  m <- as.matrix(df[, setdiff(names(df), "i")]); storage.mode(m) <- "double"; unname(m) })
source(file.path(racine, "R", "charger_moteur.R"))
appel <- function(re, methode, ...) {
  base <- switch(methode,
    premium  = list(xt = ln$xt, yt = ln$yt, methode = "premium", nature_donnees = "brutes", B = 99),
    reserve1 = list(xt = ln$xt, yt = ln$yt, methode = "reserve1", B = 99),
    reserve2 = list(methode = "reserve2", triangle = tri, B = 99))
  r <- tryCatch(do.call(re, c(base, list(segment = 1, annexe = "XIV", date_reference = "2026-12-31"), list(...))),
                error = function(e) e)
  if (inherits(r, "error")) return(sprintf("ERREUR R : %s", conditionMessage(r)))
  s <- tryCatch(r$parametre$sigma_usp, error = function(e) NULL)
  if (isTRUE(r$ok)) sprintf("ok ; sigma_USP = %.15g", if (is.null(s)) NA_real_ else s) else
    sprintf("REFUS : %s", substr(paste(unlist(r$validation$erreurs), collapse = " | "), 1, 150))
}
e_av <- new.env(); charger_moteur(fichier = avant, dans = e_av); re_av <- get("run_engine", envir = e_av)
e_ap <- new.env(); charger_moteur(fichier = file.path(racine, "R", "engine.R"), dans = e_ap)
re_ap <- get("run_engine", envir = e_ap)
for (m in c("premium", "reserve1", "reserve2")) {
  cat(sprintf("%-9s | avant (46d4972), sans declaration   : %s\n", m, appel(re_av, m)))
  cat(sprintf("%-9s | apres (tete), sans declaration      : %s\n", m, appel(re_ap, m)))
  cat(sprintf("%-9s | apres (tete), declaration FALSE     : %s\n", m, appel(re_ap, m, activite_perequation = FALSE)))
  cat(sprintf("%-9s | apres (tete), declaration TRUE      : %s\n", m, appel(re_ap, m, activite_perequation = TRUE)))
}
```

Limite de la mesure : trois cas, un segment, une date, B = 99 ; elle recoupe la comparaison d'`audit` sur 40 cas, elle ne la remplace pas. Le chargeur employé est celui de la tête, appliqué aux deux moteurs.
