*Rédigé par l'agent `architect-approfondi` (IA), troisième revue de version 4.0.0, étape 4, consultation « organisation du travail, visas, versions, branches (C1 à C3) », le 31/12/2026.*

# Relecture de fond, lot « organisation » (préfixe O-)

Revue ciblée après un plan de correction : diff `4c5423d2..f6c08ce5`, 56 décisions attribuées. Aucun fichier du dépôt n'a été écrit. Les mesures citées ont été exécutées le 31/12/2026 sur la branche `claude/revue-version-4.0.0-3` (tête `384957b3`, dont `R/`, `app.R` et `tests/` sont ceux de `main` `f6c08ce5`).

## 1. Couverture

### 1.1 Ce qui a été lu

**En entier**

- Le brief commun ; `docs/revue-de-version.md` (rubriques 1 et 2, D-1 à D-203) ; l'inventaire `regulatory-1-inventaire.md`, signalements compris.
- `CLAUDE.md` ; `docs/agents/revue-de-version.md` ; `docs/agents/handoff.md` ; `docs/agents/routage.md` ; la skill `verifier-reproductibilite`.
- ADR 0025 ; annotations du 27/12/2026 des ADR 0006, 0007, 0010, 0011, 0013 et 0021 ; annotations de l'ADR 0023 du 26/12, du 27/12 (deux) et du 31/12 (deux, dont « un seul report ») ; annotation du 31/12 de l'ADR 0024 sur la condition de la version 4.1.0.
- Feuille de route : § 4, lignes E-27/12 (plan étendu) à E-31/12 (un seul report), l. 6133-6177 ; § 8, l. 11017-11049 ; fiche « Plan de correction, seconde revue de la version 4.0.0 », l. 5546-5621.
- Diff `4c5423d2..f6c08ce5`, lu mot à mot (le contexte inchangé des lignes longues abrégé), de : `CLAUDE.md`, `.claude/agents/`, `.claude/skills/`, `.claude/workflows/`, `docs/agents/revue-de-version.md`, `docs/agents/routage.md`, `.github/pull_request_template.md`, `.github/workflows/ci.yml`, `README.md`.
- L'issue #678 (corps et unique commentaire), lue par l'API de GitHub le 31/12/2026 : elle est ouverte et absente de l'export.

**En partie**

- `.claude/hooks/preparer_r.sh` (début du diff) ; `.claude/outils/controle_handoff.sh` (en-tête, 40 lignes).
- ADR 0018 (tableau des critères, § 5) ; ADR 0023, annotation du 24/12 (point 4, tableau des rangs).
- État final de la revue précédente : lignes des constats relevés par `architect` (CV-3, CV-9 à CV-18) et décisions de CV-9, CV-10, CV-11, CV-13, CV-16 et CV-17.
- `docs/latex/CONVENTIONS.md` : l. 27, 60, 110, 148 et règle E11.
- Corps des PR #740 et #743 à #747 (rubriques « Résultats modifiés » et « Constats mineurs écartés ») ; issue #718.
- Handoffs `45c7afde`, `101ab2e8`, `22884e52` (lignes citées) et handoff courant (`9289f1f0`).
- `tests/unitaires/test_fraicheur_preuves.R` (l. 1-75) ; `tests/tableau_p_values_et_lois.R` (l. 1-60) ; lignes « moteur » des tableaux visés ; `docs/suivi-documentation/I.md` (l. 211-215) ; README des dossiers de C2-2, C2-3, C2-6 et C3 sous `docs/revues/`.
- `docs/latex/doc_tests_usp.tex` : six passages « sans script versionné » et l. 7344-7352.

**Non lu**

- Le dépôt modèle `Modele_vibe_code` : les décisions D-132 à D-139 ne sont pas confrontées à lui.
- `.github/scripts/poser_etiquette_repli.sh` et `.github/ruleset-main.json` (lot T- et étape 7).
- Le corps des ADR hors des annotations citées ; les inventaires `actuary-1`, `actuary-1b`, `coder-1` et `coder-1b` hors de la ligne A-31 (leurs décisions ont été lues dans la rubrique 2) ; les scripts de mesure versés ; le journal des agents.
- `AGENTS.md`, `.codex/`, `docs/feuille-de-route-gpt.md` (interdits par le brief).

### 1.2 Verdict par décision

43 décisions confirmées, 13 renvoyées à un constat.

| D-n | Verdict | Justification |
|---|---|---|
| D-19 | confirmée | `docs/revues/20261228-c2-2-p-values-et-lois/tableau-715.md:7` : les lignes du LR sont des diagnostics sans verdict ni p retenue, σ_USP et verdicts inchangés ; la validation par `actuary` seul suit `CLAUDE.md` |
| D-24 | → O-5 | Bonne décision, écrite dans le seul en-tête d'un script ; même cause que la perte des SHA visés |
| D-26 | → O-4 | |
| D-27 | confirmée | Les trois critères sont dans #678, datés du 28/12/2026 (lu le 31/12) |
| D-28 | confirmée | Exception écrite à `CLAUDE.md` (règle 9) et à l'ADR 0010 (annotation du 27/12, point 3), cohérente avec E11, « Quand » |
| D-29 | confirmée | Après l'étiquette, aucun renvoi n'est déplacé pendant la revue ; l'ordre avec #676 reste à fixer au point d'étape |
| D-30 | confirmée | Seule voie tant que la suppression est refusée aux sessions ; conséquence en O-5 ; `claude/regeneration-732` reste à supprimer |
| D-31 | confirmée | Tests seuls, références identiques : conditions du correctif rapide remplies ; la PR #742 ne change que deux fichiers de `tests/` (mesuré) |
| D-33 | → O-2 | |
| D-43 | confirmée | Extension expresse, rang (a), visa donné à part (E-29/12) ; l'issue ne la mentionne pas (mineur 5) |
| D-49 | confirmée | `docs/agents/routage.md`, § 4.4 : chercher d'abord la mesure ; elle a tranché, aucune escalade n'était due |
| D-50 | confirmée | Défaut trouvé par la revue finale, corrigé avant la fusion avec son tableau et son visa propres (E-30/12) |
| D-65 | confirmée | Plus strict que la séance groupée ; la confirmation au moteur final est consignée (PR #743 : « tableaux 717 à 721 relancés à ce moteur, aucune ligne de résultat changée ») ; mineur 7 |
| D-66 | → O-4 | |
| D-87 | confirmée ; report au gel : → O-1 | Le contrat documenté de 4.0.0 nommait des « vecteurs `xt`, `yt` » (README de `v4.0.0`, l. 19-20) et son moteur ignorait `ts`, `zoo` et `xts` (recherche vide) : refuser ces entrées ne rompt pas ce contrat |
| D-90 | → O-3 | |
| D-91 | → O-1 | |
| D-92 | confirmée | Sept fermetures par décision expresse (E-31/12 (ouverture de C3)), comme l'exige l'ADR 0007 au-delà de cinq |
| D-112 | → O-4 | |
| D-113 | → O-6 | |
| D-114 | confirmée | Conforme à `docs/latex/CONVENTIONS.md:110` (SHA et conditions de mesure) et à « pas de vie du dépôt » |
| D-117 | confirmée (organisation) | E11, « Condition », prévoit le repli (mainteneur ou session enfant ; à défaut la date ne bouge pas) : une source inaccessible ne bloque pas le gel |
| D-118 | confirmée | Règle écrite (`docs/latex/CONVENTIONS.md:148`) ; mineur 10 |
| D-119 | confirmée | Exception bornée aux deux tableaux du 25/12, dite dans la PR #738 ; depuis `85093939`, relevé daté distinct, conforme à « une relance écrit un autre fichier » |
| D-121 | confirmée | Portée élargie par le mainteneur ; la limite (34 remplacements non relus) est écrite à l'ADR 0010 |
| D-122 | confirmée | `CLAUDE.md` (règle 9) et les fiches `actuary`, `regulatory` et `docwriter` disent la même chose (diff lu) |
| D-123 | → O-4 | |
| D-124 | confirmée | Appliquée : md5 du moteur identique à celui du visa aux onze commits d'entrée (mesuré) |
| D-125 | confirmée | Cas de C2-3 : défaut trouvé par la revue finale après cinq visas, traité par un visa propre ; la règle a tenu |
| D-126 | confirmée | Garde la CI verte à chaque commit ; la version intermédiaire est annoncée dans le message de commit |
| D-127 | confirmée | Appliquée en C2-2 (PR #740 : tableaux rejoués au moteur final, ligne de plus du tableau de #713 montrée avec le visa de #714) |
| D-128 | confirmée | Aucun commit réécrit, conforme à `CLAUDE.md:49` |
| D-129 | confirmée | Cohérent avec `docs/agents/routage.md`, § 5.1 : une relance ciblée reprend la même question |
| D-130 | confirmée | Tableau des quatre cas clair ; le cas (b) a depuis reçu l'annotation du 31/12 |
| D-131 | confirmée | Prudent : une batterie partielle ne vaut jamais la complète (`estPartielle()`) |
| D-132 | confirmée | Extension expresse (ADR 0007), cinq commits identifiés ; non confrontée au dépôt modèle |
| D-133 | confirmée | Écart borné : les actions tierces sont épinglées par SHA complet (`.github/workflows/ci.yml`, lignes `uses:`) |
| D-134 | confirmée | Verrou tenu sur les huit branches fusionnées depuis (dernier commit : `docs/handoff.md` seul, mesuré) ; coût : seize commits de handoff en quatre jours ; effet de bord en O-3 |
| D-135 | confirmée | Le contrôle par script a suffi huit fois sur huit ; points 1 à 7 non confrontés au modèle |
| D-136 | confirmée | Confirmés par le mainteneur le 28/12 ; handoff en dernier commit dans les huit branches (mesuré) |
| D-137 | confirmée | Mineur 2 (trois listes de chemins) |
| D-138 | confirmée | Règles présentes dans `CLAUDE.md` (diff lu) ; elles fondent O-6 |
| D-139 | confirmée | Gabarit en place, cité par la fiche `architect` |
| D-142 | → O-5 | |
| D-143 | confirmée | Les dix tableaux visés ont, à la tête, le md5 de leur ligne de visa (mesuré) |
| D-145 | confirmée | Ne pas rejuger des acceptations passées selon une règle postérieure ; confirmé par le mainteneur le 28/12 |
| D-148 | confirmée | Le hook n'installe que pour le R d'apt et le dit ; la CI reste la référence des versions |
| D-149 | confirmée | Conforme à « un ADR accepté ne se réécrit pas » ; le bloc porte un avertissement daté |
| D-161 | confirmée | Sans effet sur un résultat ; écart de 30 s entre lots |
| D-180 | → O-3 | |
| D-181 | → O-3 | |
| D-182 | confirmée sur le principe | Mesurer avec la version du poste est le bon choix ; l'étendue (« tout ou partie ») est une question pour `app-review` (§ 4) |
| D-183 | confirmée | Comble la couverture partielle de la revue précédente |
| D-184 | confirmée | Écrite à l'ADR 0023 (annotation du 31/12) et à la procédure (`docs/agents/revue-de-version.md:196-201`) ; mineur 3 |
| D-201 | confirmée | La phrase dit sur quel tableau le visa a porté et n'est imprimée que si les 14 valeurs concordent (skill, « Tableau visé ») ; le commit qu'elle cite a disparu (O-5) |
| D-202 | → O-3 et O-6 | |

## 2. Constats de version

Un défaut majeur (O-1) et cinq décisions à reconfirmer (O-2 à O-6). Aucun ne touche σ_USP, un verdict ou une p-value.

### O-1 — Ce que les décisions du 31/12 renvoient au gel de la version n'est pas inscrit dans l'issue du gel

- **Nature** : défaut, majeur.
- **Importance** : normale.
- **Objet** : D-87, D-91 ; issue #678 ; `CLAUDE.md:56` ; `docs/agents/revue-de-version.md:126`. D-88 (lots T- et AL-) est concernée.
- **Constat et preuve**
  1. #678 est la liste de contrôle du gel. Son corps et son unique commentaire (27/12/2026) disent du numéro : « 4.1.0 confirmé par le mainteneur le 27/12/2026, `run_engine()` et ses objets devant rester compatibles. […] son message liste les visas et les refus nouveaux de fichiers. » Recherche dans le corps et le commentaire (API, le 31/12/2026 ; `updated_at` 2026-12-31T16:19:54Z) : `integer64`, 0 ligne ; `#732`, 0 ; `#702`, 0 ; « fraîcheur » ou `perequation_entiere`, 0. *Vérifiée.*
  2. Trois décisions du 31/12 renvoient pourtant au gel :
     - ADR 0024, annotation du 31/12, point 5 : « Numéro 4.1.0 gardé, à confirmer au gel (#678), où cette exception est à montrer » ; l'exception est le σ_USP corrigé de #732 (0,1106439252 → 0,1112067739, `xt` en `integer64`), dont le point 4 dit : « la question posée sur le numéro ne la nommait pas » ;
     - ADR 0023, annotation du 31/12, points 2 à 4 : quatorze appels que 4.0.0 calculait sont refusés par `run_engine()`. Ce ne sont pas des « fichiers » ; les lignes E-31/12 (numéro) et (numéro, suite) de la feuille de route citent #678 ;
     - feuille de route, l. 5621 : « étiquette (#678 ; 31/12 : au gel, dire quand et par qui la preuve de #702 cesse d'être exigée ».
     *Vérifiée.*
  3. Les deux textes que suivra la session au gel renvoient aux annotations antérieures : `CLAUDE.md:56` et `docs/agents/revue-de-version.md:126` citent l'ADR 0023, « annotations du 24/12/2026 et du 27/12/2026 ». Dans celle du 27/12, le cas d'une entrée que `run_engine()` acceptait est encore « ouvert ». *Vérifiée.*
  4. L'en-tête de `tests/unitaires/test_fraicheur_preuves.R:5-6` énonce la condition sans ses exceptions : « tout appel et tout objet valables sous 4.0.0 le restent, avec le meme sigma_USP ». *Vérifiée.*
  5. Sur le fond, le numéro 4.1.0 reste défendable (D-87 confirmée). Le README de `v4.0.0`, l. 19-20, donne pour entrées des « vecteurs `xt`, `yt` », et le moteur de `v4.0.0` ne contient ni `is.ts`, ni `zoo`, ni `xts`, ni `integer64`. *Vérifiée.*
- **Ce que cela change** : si cette revue clôt la version, le gel a lieu sur cette branche. Le numéro serait confirmé, et le message de l'étiquette rédigé, à partir d'une issue qui ignore les refus de #732, le σ_USP corrigé et la fin de vie de la preuve de #702. Une étiquette ne se réécrit pas : le message de `v4.0.0` a déjà demandé un erratum (m-38, CV-26). Le renvoi sur la preuve de #702 n'est écrit que dans la liste d'avancement de la feuille de route et dans les mineurs de la PR #746.
- **Solutions**
  1. Compléter #678 maintenant, avec l'accord du mainteneur, par des critères datés : liste, pour le message, des refus de fichiers (#717 à #721) et des refus de `run_engine()` (#732) ; σ_USP corrigé montré au mainteneur dans la question qui confirme le numéro ; décision sur la fin de vie de la preuve de #702 ; renvois de `CLAUDE.md:56` et de la procédure portés à l'annotation du 31/12. Coût : une édition d'issue et deux lignes de règles, aucun code.
  2. La même chose, plus une ligne dans la procédure (« Étiquette ») : toute décision renvoyée au gel est reportée le jour même dans l'issue du gel. Coût : une ligne de plus ; évite la répétition à la version suivante.
  3. Maintenir : s'en remettre aux annotations des ADR et à la liste d'avancement de la feuille de route. Coût nul, risque décrit ci-dessus.
- **Avis du relecteur** : solution 2.

### O-2 — La consigne de sélectivité s'applique selon une lecture de la session, et n'est écrite dans aucune règle

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-33.
- **Constat et preuve**
  1. La consigne du mainteneur (feuille de route, l. 6155) : « Seules les issues majeures méritent d'être faites, et de préférence dans la branche de correction. Pour les issues mineures, elles sont ignorées. » Son articulation avec l'ADR 0018 y est donnée pour une « lecture de la session » : « un critère E1 à E6 ne suffit plus, seul, à garder un constat mineur ». *Vérifiée.*
  2. La règle permanente place au contraire certains de ces constats en tête : ADR 0018, § 5, point 1, « Urgente — bloquante, ou σ_USP, verdict ou conformité faux sur une entrée admissible de l'état en service […] : traitée avant tout le reste ». Selon la lecture de la session, le même constat, classé mineur par son vérificateur, est écarté sans question propre. *Vérifiée.*
  3. Effet mesuré. Les rubriques « Constats mineurs écartés » des PR #743 à #747 comptent 53 lignes (5, 8, 14, 20, 6 ; comptage des lignes de liste sous ce titre). Six citent un critère de l'ADR 0018 :
     - E1, une fois (PR #743) : « Feuille dont le `r:id` ne correspond à aucune relation, passée sans refus (H-1, fichier forgé) — remplit le critère E1, écartée du code par la règle temporaire E-29/12 (sélectivité) ; limite écrite au document » ;
     - E6, une fois (PR #743) : deux scripts de mesure qui ne se relancent plus (§ 4, question à `architect` et `actuary`) ;
     - E5, quatre fois (PR #746 et #747) : texte `loi` du test des suites sur ratios bruts, « majorant au-dela » de Grubbs (deux fois), ligne Smirnov du tableau 1.
     *Vérifiée.*
  4. La consigne n'est écrite ni dans `CLAUDE.md`, ni dans `.claude/`, ni dans `docs/agents/`, ni dans l'ADR 0018 (`git grep -i -E 'sélectivité|selectivite'` : aucune ligne). `CLAUDE.md:51` énonce toujours la règle permanente. Le handoff courant (`9289f1f0`) ne la mentionne pas (recherche de « majeur », « bloquant », « E-29/12 » : aucune ligne). *Vérifiée.*
  5. Le mainteneur a confirmé le 31/12 qu'elle vaut pour cette revue (`docs/revue-de-version.md`, rubrique 1, étape 3, réponse 4). Le principe n'est pas en cause ; restent sa lecture et l'endroit où elle s'écrit.
- **Ce que cela change** : un chemin connu vers un σ_USP faux, sur un fichier forgé, reste dans le code, dit comme limite au document ; trois textes inexacts restent. Une session qui ne lit ni le § 4 de la feuille de route ni un ancien handoff applique `CLAUDE.md`, donc la règle permanente.
- **Solutions**
  1. Maintenir la lecture de la session et l'écrire : annotation datée de l'ADR 0018 et une ligne de `CLAUDE.md` (mesure temporaire du 29/12/2026, avec sa condition de levée). Coût : un commit de règles.
  2. Maintenir avec un plancher, écrit de même : un constat mineur qui remplit E1, E2 ou E4 (σ_USP, verdict, conformité) n'est pas écarté par la session seule ; il fait une ligne de la question de fin de branche. Depuis le 29/12, un seul des 53 constats écartés aurait été concerné.
  3. Maintenir sans l'écrire (état actuel) : la consigne dépend de la mémoire des sessions.
  4. Lever la mesure à l'étiquette 4.1.0 et revenir à l'ADR 0018.
- **Avis du relecteur** : solution 2.

### O-3 — Quatre règles de travail suivies ne sont écrites que dans d'anciens handoffs ou dans un ADR de fond

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-90, D-180, D-181, D-202.
- **Constat et preuve**

  | Pratique | Où elle est écrite | Où elle manque |
  |---|---|---|
  | Tout commit qui change `R/engine.R` ou `R/display_helpers.R` verse un nouveau relevé de `tests/tableau_perequation_entiere.R` (D-90) | ADR 0024, annotation du 31/12, point 3 ; message d'échec de `tests/unitaires/test_fraicheur_preuves.R` (l. 60-75) ; handoff courant, l. 20 | `CLAUDE.md`, skill `verifier-reproductibilite` (« à utiliser après toute modification de R/engine.R »), `docs/agents/` : `git grep` vide |
  | Copies de travail des agents par `git clone`, jamais par `cp -r` (D-180) | handoffs `45c7afde` (l. 27) et `101ab2e8` (l. 18) | handoff courant et toutes les règles : `git grep -i -E 'git clone\|worktree\|cp -r'` vide |
  | Batterie complète avant tout push de code (D-181) | handoff `22884e52` (l. 17), après la CI rouge de `72e0027` | handoff courant et toutes les règles |
  | Scripts de mesure des agents versés « tels qu'exécutés » (D-202) | README des dossiers de C2-2 (l. 23-25) et de C2-3 (l. 29-31) | aucune règle ; en C2-6, seuls ceux d'`app-review` ; en C3, aucun (dossier sans sous-dossier de scripts) |

  *Vérifiée* pour les quatre lignes.
  - Le handoff est réécrit en entier à chaque passation (ADR 0025, point 1). Une pratique notée dans un handoff ne dure que si la session suivante la recopie : deux des quatre ont déjà quitté le handoff courant. *Vérifiée.*
  - La pratique des copies a deux versions. Le handoff `101ab2e8` admet « un `git worktree` détaché par agent » pour deux réalisations simultanées ; le brief de la présente étape dit « jamais `git worktree` ni `cp -r` ». *Vérifiée.*
  - L'incident d'origine : `docs/revues/20261229-c2-3-lecture-des-fichiers/audit-1-issue-717.md:100-104`. Un `git checkout` lancé dans une copie `cp -r` a déplacé le HEAD et l'index du worktree de la session ; l'agent l'a réparé et signalé. *Vérifiée.*
  - Pour le relevé de #702, la règle absente a un coût propre. Une session qui l'ignore commite le moteur sans relevé, et la CI de ce commit est rouge. Le commit ne se réécrit pas (`CLAUDE.md:49`), alors que « la CI reste verte à chaque commit » (`CLAUDE.md:186`). *Hypothèse* : le cas ne s'est pas produit.
- **Ce que cela change** : organisation seulement. La prochaine session, ou un agent nouveau, ignore ces pratiques ; le prix est un incident répété ou un commit rouge qui reste dans l'historique.
- **Solutions**
  1. Les écrire à l'étape 6 : relevé de #702 dans la skill `verifier-reproductibilite` et en une ligne de `CLAUDE.md`, « Commandes » ; copies de travail dans `CLAUDE.md`, « Sous-agents », ou dans `docs/agents/routage.md`, en tranchant le cas du worktree ; batterie complète avant tout push de code dans `CLAUDE.md`, « Commandes » ; scripts de mesure selon O-6. Coût : un commit `claude:`, relu avec les corrections de la revue.
  2. Une ligne datée au § 4 de la feuille de route seulement (minimum de l'étape 9) : consigné, mais là où une session ne lit pas ses règles.
  3. Ne rien écrire : les pratiques tiennent tant que les sessions se les transmettent.
- **Avis du relecteur** : solution 1. Pour les copies : `git clone` hors du dépôt pour tout agent, le worktree détaché restant un geste de la session principale.

### O-4 — Le plafond d'une reprise de la documentation a été dépassé dans les trois branches qui ont touché le document

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-26, D-66, D-112, D-123.
- **Constat et preuve**
  1. La règle, écrite le 27/12 en application de CV-13 (`CLAUDE.md`, règle 9, l. 163) : « au plus une reprise par vérification (la relecture du diff d'une reprise n'en est pas une nouvelle), au-delà arrêt et compte rendu au mainteneur ».
  2. Trois branches ont eu depuis un passage de `docwriter` : C2-2, C2-3 et C3. Les trois ont dépassé le plafond, chaque fois sur autorisation expresse, « portée : ce cas seul, la règle 9 ne change pas » :
     - C2-2, feuille de route l. 6153 : quatre retouches de rédaction trouvées à la relecture des textes de la première reprise ;
     - C2-3, l. 6165 : une phrase fausse trouvée à la validation de la première reprise ;
     - C3, l. 6174 : la phrase R1, « déjà reprise une fois », corrigée dans le rappel borné de la revue finale.
     *Vérifiée.*
  3. Dans les trois cas, la seconde reprise corrige une faute écrite par la première, et non une réserve nouvelle sur le texte d'origine. *Vérifiée* sur le libellé des trois lignes.
  4. En C3, deux agents ont lu la règle différemment : `audit` tenait le rappel borné pour de droit, `actuary` le soumettait au mainteneur (feuille de route, l. 6174, qui cite `audit-2-revue-finale.md`, M-1, et `actuary-3-relecture-de-la-reprise.md`, § 2.1). *Non vérifiée* dans ces deux rapports, non ouverts.
- **Ce que cela change** : une question au mainteneur par branche qui touche le document. L'arrêt joue son rôle, mais à chaque fois ; l'ambiguïté du point 4 reviendra.
- **Solutions**
  1. Maintenir le plafond à une reprise : chaque dépassement informe le mainteneur.
  2. Seconde reprise de droit, bornée aux phrases écrites par la première et relue par une autre consultation que celle qui a rendu la réserve ; au-delà, arrêt. C'est ce qui a été autorisé trois fois. Coût : ADR 0010 annoté, une ligne de `CLAUDE.md` ; la PR note chaque seconde reprise.
  3. Dans les deux cas, dire si le rappel borné de la revue finale compte dans le plafond quand il touche un passage déjà repris.
- **Avis du relecteur** : solutions 2 et 3 ensemble. Le rappel borné reste hors plafond pour un passage qu'une correction de la revue finale rend faux ; une faute de rédaction dans un passage déjà repris compte comme une reprise.

### O-5 — La trace d'un visa nomme un commit qui disparaît avec la branche temporaire

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-142, D-24 ; D-30 et D-201 pour leurs conséquences.
- **Constat et preuve**
  1. La règle (`CLAUDE.md:190`) : la trace d'un visa de résultat est « la ligne du § 4 de la feuille de route et la rubrique « Résultats modifiés » de la PR (tableau, SHA du commit visé, date du visa) ».
  2. `git ls-remote --heads origin` rend trois branches : `main`, `claude/revue-version-4.0.0-3` et `claude/regeneration-732`. Des quinze SHA visés cités au § 4 (lignes E-28/12 à E-31/12), quatorze sont absents du dépôt, historique complet (`git cat-file -e` en échec) ; le quinzième, `7dc0aed7`, n'existe que parce que sa branche n'est pas encore supprimée. `2d41b4a`, commit du tableau visé de #670, est absent aussi. *Vérifiée.*
  3. GitHub sert encore ces commits par son API (trois essayés, datés des 28 et 29/12/2026). *Vérifiée* ; leur durée de conservation, une fois orphelins, est une *hypothèse*.
  4. Les visas eux-mêmes restent prouvables, par un autre chemin. Le md5 de `R/engine.R` aux onze commits d'entrée (`74543865`, `68a0e9ef`, `ab9661df`, `a2116ea1`, `5be84b8a`, `036e05a8`, `0aebc9ec`, `f21f3485`, `5ed6f573`, `d028dd34`, `e74c134e`) est celui de la ligne de visa correspondante, et les dix tableaux visés ont à la tête le md5 de leur ligne de visa. *Vérifiée.* La décision CV-10 l'avait dit : le visa lie le md5 et les lignes de résultat, « non le commit ».
  5. Des pièces versionnées gardent des renvois désormais sans cible :
     - `docs/revues/20261228-c2-2-p-values-et-lois/tableau-713.md:167` et `tableau-714.md:144` : « Moteur avant : `R/engine.R` de `5ecc3cb4…` (`git show`) » ;
     - `tableau-718.md:151`, `tableau-719.md:169`, `tableau-720.md:146` et `tableau-721.md:167` (dossier de C2-3) : « HEAD à l'exécution » ;
     - `docs/suivi-documentation/I.md:211-215` : « moteur `3b7134e4` », et quatre lignes semblables, dont `c9107f03`, absent lui aussi ;
     - `docs/tableaux/20261231-issue702-perequation-entiere.md:3`, phrase réimprimée dans chaque relevé : « sur le tableau du commit `2d41b4a` ».
     *Vérifiée.*
  6. La revue finale de C2-2 a corrigé le script (`9bf0f1bd`, D-24), dont l'en-tête donne la correspondance (`tests/tableau_p_values_et_lois.R:23-31`). Aucune règle générale ne le demande aux scripts suivants. Dans la PR #743, les md5 sont abrégés à huit caractères ; ils ne sont entiers qu'au § 4. *Vérifiée.*
- **Ce que cela change** : pour le dossier, un lecteur qui suit la trace décrite par la règle cherche un commit qui n'existe plus. La preuve existe, par le commit d'entrée et les md5, que la règle ne nomme pas. Aucun résultat n'est en cause.
- **Solutions**
  1. Amender la règle : la trace nomme le commit d'entrée sur la branche de travail, le md5 du moteur et celui du tableau, en entier ; le SHA de la branche temporaire est une indication périssable. Ajouter à la skill la règle de D-24 (un script de tableau ne lit jamais son moteur « avant » dans un commit de branche temporaire), et citer au suivi les commits d'entrée. Coût : deux lignes de règles ; cinq lignes du suivi à reprendre au prochain passage de `docwriter`.
  2. Garder les commits visés atteignables : ne supprimer les branches temporaires qu'à l'étiquette. Coût : branches qui s'accumulent, contre « supprimer aussitôt » (skill `verifier-reproductibilite`, l. 34 ; ADR 0007, annotation du 27/12), et suppression qui reste à la charge du mainteneur.
  3. Maintenir : la règle reste telle, et les md5 du § 4 tiennent lieu de preuve par usage.
- **Avis du relecteur** : solution 1.

### O-6 — Six chiffres du document viennent de mesures sans script versionné, trois de plus qu'avant, sans règle qui l'encadre

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-113 (partagée avec `actuary`), D-202.
- **Constat et preuve**
  1. `docs/latex/doc_tests_usp.tex` porte six fois la mention « sans script versionné » : l. 13030, 13717, 14115, 15952, 19702 et 20669. Le diff de l'intervalle en ajoute trois et n'en retire aucune (l. 13030, 19702, 20669). *Vérifiée.*
  2. Le motif retenu en C2-2 (`docs/revues/20261228-c2-2-p-values-et-lois/`, rapport `actuary-8`, « Traçabilité du passage E », l. 109-112) : « la mesure est annexe et ne fonde aucun verdict. Ses conditions suffisent à la refaire ». *Vérifiée.*
  3. Un passage antérieur à l'intervalle fonde pourtant une lecture, l. 14114-14116 : « (constat de simulation sur une grille de 36 modèles, B = 5 000 par modèle, sans script versionné) : c'est ce qui fonde la lecture de la règle R1 sur la loi bootstrap ». *Vérifiée* ; sa portée est une question pour `actuary` (§ 4).
  4. Aucune règle ne dit quand la mention est admise. `docs/latex/CONVENTIONS.md:27` n'exige une « source exécutable » que pour les puissances de la rubrique 7 ; la l. 110 renvoie les SHA et les conditions de mesure à un fichier de `docs/tableaux/`. *Vérifiée.*
  5. Les scripts sont versés « tels qu'exécutés », non relançables sans adaptation, en C2-2 et C2-3. En C3, aucun n'est versé, alors que ses pièces citent des mesures (`docs/revues/20261231-c3-textes-et-document/actuary-1-avis-amont.md:100` : « Rejeu de 40 réplications […] (sans script versionné) »). *Vérifiée.* Ces scripts ont probablement disparu avec le conteneur de la session : *hypothèse*.
- **Ce que cela change** : pour le dossier, six constats chiffrés du document ne se rejouent pas depuis le dépôt ; le document le dit à chaque fois. Aucun σ_USP ni verdict n'en dépend, sous réserve de la réponse d'`actuary` sur la l. 14115.
- **Solutions**
  1. Maintenir et encadrer, par un paragraphe de `docs/latex/CONVENTIONS.md` : la mention est admise pour une mesure annexe, qui ne fonde ni verdict, ni règle, ni p retenue ; ses conditions sont dans le texte ; son script est versé dans le dossier de la branche et cité au suivi ; une mesure qui fonde une règle reçoit un script de `tests/` et un fichier de résultats. Coût : un paragraphe ; rien à refaire, sauf la l. 14115 si `actuary` la juge fondatrice.
  2. Exiger un script versionné pour tout chiffre du document. Coût élevé : six mesures à refaire en scripts suivis, avec leurs gardes et leurs contrôles.
  3. Maintenir sans règle : la pratique reste au jugement de chaque branche, comme de C2-2 à C3.
- **Avis du relecteur** : solution 1.

## 3. Défauts mineurs

1. `CLAUDE.md:56` et `docs/agents/revue-de-version.md:126` : renvoi aux annotations du 24/12 et du 27/12 de l'ADR 0023, sans celle du 31/12 (repris en O-1).
2. `docs/agents/handoff.md:22`, `docs/adr/0025-handoff-en-fichier.md:38` et `.github/workflows/ci.yml:73` : trois listes de chemins différentes pour dire qu'une batterie reste valable ; `docs/revues/` et `docs/specifications/`, lus par des tests, manquent aux deux premières. La CI rattrape.
3. `docs/adr/0023-revue-de-version.md:371` : point 7, « Non tranché », alors que `docs/agents/revue-de-version.md:197` dit « lancées ensemble » ; déjà noté pour l'étape 9.
4. `docs/suivi-documentation/I.md:211-215` : SHA de branches temporaires donnés pour « moteur », dont `c9107f03`, absent du dépôt (O-5).
5. Issue #718 : titre et corps (1 410 caractères, aucun commentaire) ne disent rien des deux extensions visées ; trace dans la PR #743 et au § 4 seulement.
6. 39 des 49 issues fermées de l'export gardent au moins une case de critère non cochée (signalement 10 de `regulatory-1`).
7. `.claude/skills/verifier-reproductibilite/SKILL.md:53` : « une séance par branche » ; la variante suivie en C2-3, des visas un par un à la demande du mainteneur (D-65), n'y est pas prévue.
8. `origin/claude/regeneration-732` existe encore, son visa étant entré en `e74c134e` : suppression à faire par le mainteneur (D-30).
9. `tests/unitaires/test_fraicheur_preuves.R:5-6` : condition énoncée sans les exceptions de #732 (O-1).
10. `docs/latex/doc_tests_usp.tex:49` : `\versiondoc` vaut 5.10, qui se lit aussi 5,1 ; `docs/latex/CONVENTIONS.md:148` ne dit pas que le second nombre est un rang.
11. PR #743, « Résultats modifiés » : md5 du moteur abrégés à huit caractères (O-5).

## 4. Questions pour un autre relecteur

- **`architect` (lot T-) et `actuary` (lot AP-), D-34.** Mesure faite en instruisant O-2, dans un clone de la tête : `LC_ALL=C.UTF-8 Rscript tests/couverture_ic_sigma_mw_t8.R --essai` rend le code 1 et finit par « INTEGRITE ECHEC : 10 » (contrôle des plages de graines, avant tout tirage). Or `docs/latex/doc_tests_usp.tex:7348-7351` nomme ce script pour la « Couverture de l'intervalle bootstrap à T = 8 », et `docs/latex/CONVENTIONS.md:60` qualifie la fiche correspondante de « seule mesure de la validité du bootstrap paramétrique pour σ_USP à T = 8 ». Les valeurs publiées restent dans `docs/tableaux/20261119-issue387-couverture-ic-sigma-mw.md`. Le défaut de même nature de #741 a été corrigé la veille de la consigne de sélectivité (PR #742). Faut-il réparer ce contrôle, ou écrire dans l'en-tête du script et au suivi qu'il ne se relance plus ? La cause (littéraux d'autres fichiers dans la plage du script) est une *hypothèse* ; le second script (#567) n'a pas été essayé.
- **`architect` (lot T-) et `actuary` (lot AL-), D-88.** Le σ_USP corrigé « à montrer au gel » n'est pas dans #678 (O-1).
- **`architect` (lot T-), D-70 et D-151.** Les empreintes des rapports antérieurs ne sont plus comparables : est-ce à dire dans le message de l'étiquette, donc à porter à #678 ? La liste du filtre « moteur » de la CI et celle de `docs/agents/handoff.md:22` diffèrent (mineur 2).
- **`actuary`, D-64 et l. 14114-14116 du `.tex`.** D-64 est le seul constat remplissant E1 écarté par la sélectivité (O-2). La mesure « sans script versionné » qui « fonde la lecture de la règle R1 » entre-t-elle dans « ne fonde aucun verdict » (O-6) ?
- **`audit`.** `.claude/outils/controle_handoff.sh` n'a été lu qu'en en-tête ; cause de l'échec du contrôle 10 du script ci-dessus ; en-tête de `tests/unitaires/test_fraicheur_preuves.R` (mineur 9).
- **`app-review`, D-182.** Quelles mesures ont été faites sous plotly.js 2.11.1, et lesquelles sous 2.28.0 ?

## 5. Retour

- **Statut** : `complet` pour le lot : les 56 décisions portent un verdict. Les lectures non faites sont listées au § 1.1.
- **Résultat** : 43 décisions confirmées, 13 renvoyées ; six constats (un défaut majeur, cinq décisions à reconfirmer, tous d'importance normale) ; onze défauts mineurs.
- **Preuves** (commandes exécutées le 31/12/2026, toutes *vérifiées*)
  - `git ls-remote --heads origin` : trois branches.
  - `git cat-file -e <sha>^{commit}` sur les quinze SHA visés du § 4, sur `2d41b4a` et sur `c9107f03` : seul `7dc0aed7` est présent.
  - `gh api repos/<dépôt>/commits/<sha>` sur trois SHA complets relevés dans les tableaux : servis.
  - `git show <commit d'entrée>:R/engine.R | md5sum` sur onze commits, et `md5sum` des dix tableaux visés : égaux aux md5 des lignes de visa.
  - Dernier commit de chaque branche fusionnée de #738 à #747, hors #742 (`git show --stat <fusion>^2`) : `docs/handoff.md` seul, huit fois sur huit ; seize commits du handoff dans l'intervalle.
  - `git grep` sur `CLAUDE.md`, `.claude/`, `docs/agents/` : aucune ligne pour le relevé de #702, la sélectivité, les copies de travail, la batterie avant push.
  - Corps des PR #743 à #747 (`jq`) : 53 lignes de mineurs écartés, six avec un critère E.
  - `git show v4.0.0:README.md` (l. 19-20) et recherche de `is\.ts|inherits\(.*"ts"|zoo|xts|integer64` dans `R/engine.R` de `v4.0.0` : aucune ligne.
  - `grep -c 'sans script versionn'` sur le `.tex` : 6 ; lignes ajoutées par le diff : 3.
  - Script de #387 en mode `--essai`, dans un clone hors du dépôt : code 1, « INTEGRITE ECHEC : 10 ».
  - Issue #678 par l'API : corps de 4 276 caractères, un commentaire du 27/12/2026.
- **Informations manquantes** : le dépôt modèle n'a pas été lu ; les deux rapports de C3 cités en O-4, point 4, non plus ; la durée de conservation des commits orphelins par GitHub n'est pas connue.
- **Décisions non résolues**, toutes au mainteneur : O-1 à O-6. O-6 dépend aussi de la réponse d'`actuary` sur la l. 14115.
- **Critères déclenchés** (`docs/agents/routage.md`, § 4) : ADR à annoter si les solutions recommandées sont retenues, 0018 (O-2), 0010 (O-4), 0011 (O-5) ; `CLAUDE.md` modifié hors de « Architecture » (O-1 à O-5). Aucun contrat partagé, aucun changement de résultat, aucun seuil « macro ». Un désaccord entre `audit` et `actuary` sur la lecture de la règle 9 (O-4, point 4), déjà tranché pour son cas par le mainteneur.
- **Prochaine action recommandée** : porter O-1 en séance en premier, puisqu'il conditionne le gel si cette revue clôt la version ; transmettre la mesure du script de #387 aux relecteurs de D-34 avant la séance.
