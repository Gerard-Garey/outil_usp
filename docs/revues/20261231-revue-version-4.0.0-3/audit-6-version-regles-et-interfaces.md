*Rédigé par l'agent `audit` (IA), troisième revue de version 4.0.0, étape 7, lot MD (règles du projet ; interfaces entre modules), le 31/12/2026. Arbre audité : clone de `aud7` à `927a4400`, `R/engine.R` au md5 `24daec703d0d5fb699e14cceff8c266b`.*

# Audit de version, lot MD

**Conclusion : conforme avec réserves.** Interfaces : aucun défaut. Règles : trois défauts majeurs, qui viennent tous des textes écrits à l'étape 6 (#758 à #760). Ils se corrigent sur la branche par un commit `claude:`. Aucun ne touche σ_USP, un verdict ou une p-value.

| N° | Nature, gravité | Importance | Titre |
|---|---|---|---|
| MD-1 | défaut, majeur | normale | La consigne de sélectivité, décidée temporaire, est écrite comme permanente |
| MD-2 | défaut, majeur | normale | Les fiches contredisent la seconde reprise de `docwriter` (#760), dont le critère n'est pas tenu |
| MD-3 | défaut, majeur | normale | La règle des copies par `git clone` (#759) fait juger l'ancien code, sans message |

## 1. Couverture

### Lu en entier
- Les dix fiches de `.claude/agents/`, les jumelles par `diff`.
- Les skills `audit-main-gpt`, `periode-gpt`, `verifier-reproductibilite` et `compiler-doc` ; `.claude/rules/moteur.md`.
- `docs/agents/` : `revue-de-version.md`, `routage.md`, `handoff.md`, `domain.md`, `triage-labels.md`.
- `CLAUDE.md`, le modèle de PR, `fiches_jumelles.sh`, `controle_handoff.sh`, `.claude/settings.json`, `R/charger_moteur.R`.
- Diffs du périmètre, étape 6 comprise : `CLAUDE.md`, `CONTEXT.md` (mot à mot), `CONVENTIONS.md`, `exigences.md`, `R/display_helpers.R`, et `R/engine.R` pour l'étape 6.
- Annotations du périmètre des ADR 0007, 0010, 0011 et 0023.
- `docs/revue-de-version.md`, et les rubriques 3 et 4 de l'état final précédent.

### Lu en partie
- `app.R` : l. 215-470 et 880-1920, plus son diff de code.
- `R/engine.R` : l. 9404-9760, 13138-13225, 14395-14660 et 20180-20620.
- `CONVENTIONS.md`, l. 1-215, lignes longues tronquées ; ADR 0018, § 1 à 6.
- `ci.yml`, `references.yml` et `circuit-technique.js`, aux passages que les règles citent.
- Issues #758 à #761, par `gh api`.

### Non lu
- `AGENTS.md`, `.codex/` et `docs/feuille-de-route-gpt.md` (interdits). Les renvois des deux skills GPT vers `AGENTS.md` ne sont donc pas vérifiés.
- Le reste du diff du moteur (autres lots).

### Vérifications exécutées (`LC_ALL=C.UTF-8`)

| Contrôle | Résultat |
|---|---|
| `fiches_jumelles.sh --verifier` | code 0 |
| Chemins cités par toutes les règles (`renvois.py`) | aucun fichier manquant, hors `docs/feuille-de-route-gpt.md`, qui n'existe que sur `main-GPT` |
| `controle_handoff.sh` sur `93dee7ae`, puis `HEAD` | 0, puis 1 (cas négatif) |
| Champs de `plots_data`, `metadata`, objet et table lus par l'affichage et l'application, contre 5 objets (`contrats.R`) | aucun absent, hors `influence_motif` et `regime_boot_motif`, conditionnels ; aucune lecture par correspondance partielle de `$` |
| Familles de tests, contre `GROUPES` | toutes déclarées |
| `entrees_panneau()`, contre `formals(run_engine)` et `LIBELLES_ENTREES` | tous les noms couverts ; empreinte égale à celle de l'appel direct (primes et réserve n° 2), entiers contre doubles |
| Clé de segment | 16 clés uniques ; couple juste ; refus sous l'autre annexe ; 10 valeurs irrecevables rejetées |
| `colonnes_masquees`, par `lire_tableau()` (`masquees.R`) | t, xt, yt, première et dernière colonnes d'un triangle refusées et nommées ; colonne de notes admise ; positions justes quand les données commencent en colonne C ; ligne masquée refusée |
| Attributs restés dans l'objet `usp_engine` | aucun |
| Calcul hors du moteur (motifs statistiques, diff d'`app.R` et de `display_helpers.R`) | aucun ; `engine.R` ne demande que `zip`, facultatif |
| Constantes et derniers champs d'une ligne, contre `moteur.md` et `CONTEXT.md` | conformes |
| Lignes sur ratios bruts citées par l'aide de Personnalisation | les cinq du moteur, `INFO` au bord 1 |
| `test_transmission_arguments.R` ; `test_application_partie_2.R` | 83/83 ; 271/271 |

### Décisions attribuées

| D-n | Verdict |
|---|---|
| D-112 | **confirmée**, par l'autorisation expresse. La règle qui en est tirée (#760) laisse un cas ouvert : MD-2, point 3 |
| D-127 | **confirmée** : appliquée en C2-2. Son point 2 est contredit par une phrase de #761 : m-1 |
| D-128 | **confirmée** : aucun commit réécrit, groupe rejoué en entier, visa redemandé si une ligne change |
| D-143 | **confirmée** : tableau de #749 au md5 visé `df63f0d1…`, moteur à `24daec70…`, aucune mention de visa dans le fichier |
| D-163 | **confirmée** : `segment_recevable()` est la seule lecture de la clé (mesure ci-dessus) |
| D-168 | **confirmée** : une seule liste, deux `do.call()`, tenus par `test_application.R:1225` |
| D-183 | **confirmée** : la lecture intégrale a trouvé MD-2, MD-3 et plusieurs mineurs que le diff ne montrait pas |
| D-184 | **confirmée** : procédure, ADR 0023 et fiches `audit` et `app-review` concordent |
| D-202 | **confirmée** ; règle écrite par #759, mais pas suivie pour deux rapports de cette revue : m-3 |

## 2. Constats de version

### MD-1 — La consigne de sélectivité, décidée temporaire, est écrite comme permanente

- **Objet** : D-33, CV-12, #758 ; `CLAUDE.md:55`.
- **Constat et preuve**
  - `docs/feuille-de-route.md:6155`, portée « précisée par le mainteneur le même jour » : « mesure de fin de travaux […] serait **levée** si une nouvelle version de l'outil, avec de nouvelles caractéristiques, était lancée » ; état « **temporaire** ».
  - `CLAUDE.md:55` écrit la règle sans terme ni condition de levée. `grep temporaire CLAUDE.md docs/agents/*.md` n'en trouve aucune mention à ce sujet.
  - La fiche CV-12 et l'issue #758 ne rappellent pas ce caractère : il s'est perdu au passage.
- **Ce que cela change** : après l'étiquette 4.1.0, une session qui lit `CLAUDE.md` continuera d'écarter les mineurs qui remplissent un critère de l'ADR 0018. Le plancher ne couvre ni une p-value sans verdict (E3), ni une affirmation fausse de la documentation (E5), ni la reproductibilité (E6).
- **Solutions**
  1. Ajouter la condition : « temporaire : levée à l'ouverture d'une version qui ajoute des caractéristiques ». La reprendre dans l'annotation de l'ADR 0018, déjà prévue à l'étape 9.
  2. La rendre permanente, par décision expresse, et le dire dans l'ADR 0018.
  3. Maintenir.
- **Avis** : solution 1. Le choix entre 1 et 2 revient au mainteneur.

### MD-2 — Les fiches contredisent la seconde reprise de `docwriter`

- **Objet** : D-112, CV-14, #760 ; `CLAUDE.md:167-170`.
- **Constat et preuve**
  1. Le critère de #760 est « règle 9 de `CLAUDE.md` amendée, **fiches concernées accordées** ». Or `git diff f6c08ce5..HEAD -- .claude/agents` est vide.
  2. `actuary.md:38` et sa jumelle disent : « `docwriter` n'a droit qu'à une reprise plafonnée […] que tu relis sur son diff seul ». `regulatory.md:43` dit de même « qu'à une reprise plafonnée ». La règle donne désormais une seconde reprise de droit, relue par une **autre** consultation que celle qui a rendu la réserve.
  3. `docwriter.md:20` borne le rappel d'après la revue finale « aux passages que la correction rend faux », puis : « Toute autre retouche […] signale-la, ne l'écris pas ». `CLAUDE.md` admet maintenant ce rappel pour une faute de rédaction dans un passage déjà repris. Il ne dit rien d'une telle faute dans un passage **jamais** repris.
  - Précédent : une fiche `docwriter` qui ignorait deux exceptions de la règle 9 a été classée majeure (`docs/revues/20261223-b1-regles-de-travail/audit-revue-finale.md`, C1).
- **Ce que cela change** : `docwriter` passe à l'étape 9 de cette branche. Un expert qui suit sa fiche arrêtera le circuit à la seconde reprise, ou la relira lui-même. C'est la question par branche que CV-14 voulait supprimer.
- **Solutions**
  1. Accorder `actuary.md`, `regulatory.md` et `docwriter.md`, trancher le cas du passage jamais repris, régénérer les jumelles, puis sonder les fiches avant l'étape 9.
  2. Remplacer dans les trois fiches le détail du plafond par un renvoi à la règle 9.
  3. Maintenir et le dire dans chaque brief.
- **Avis** : solution 2, avec le cas du point 3 tranché dans `CLAUDE.md`. Une règle écrite à un seul endroit ne peut plus diverger.

### MD-3 — La règle des copies par `git clone` fait juger l'ancien code, sans message

- **Objet** : CV-13, D-180, #759 ; `CLAUDE.md:164`.
- **Constat et preuve**
  - Tout agent qui exécute du code doit le faire dans un `git clone`. Mais dans les circuits ordinaires, l'audit précède le commit : `coder.md:22`, « Ton travail s'arrête au répertoire de travail : la session principale commite après audit » ; `audit.md:24` et `:30`, diff « plus les fichiers non suivis », « par défaut `git diff` du répertoire de travail ».
  - Un clone ne prend que les commits. Essai (`clone.sh`) : défaut volontaire non commité dans le moteur, plus un fichier non suivi.

```
md5 moteur session c2be1548 ; copie 24daec70 ; fichier non suivi présent : non
test_lois_exactes.R dans la copie    : 144 ok, 0 échec
test_lois_exactes.R dans la session  : 122 ok, 22 échecs
git config --local user.name dans la copie : « »
```

  - La pratique de cette revue comble le trou sans que la règle le dise : `coder` a rendu des patchs (`coder-2` à `coder-5`) ; la présente copie n'existe que par un commit « copie d'audit ».
  - L'identité git locale n'est pas copiée non plus. Là où l'identité globale est celle du mainteneur, un `docwriter` qui commite dans son clone signerait de son nom, ce que `CLAUDE.md` interdit. *Hypothèse pour le poste ; en session cloud, l'identité globale est Claude.*
- **Ce que cela change** : une batterie verte peut porter sur le code d'avant. L'exception écrite pour les workflows ne couvre pas les circuits ordinaires.
- **Solutions**
  1. Compléter la règle : l'agent de réalisation rend un patch (fichiers non suivis compris) et les md5 des fichiers modifiés ; le vérificateur l'applique à son clone et contrôle les md5 avant toute batterie ; identité posée dans le clone. Accorder `coder.md` et `audit.md`.
  2. Faire commiter la modification par la session sur une copie, d'où part le clone.
  3. Le laisser au brief.
- **Avis** : solution 1.

## 3. Défauts mineurs

**Touchent la conformité ou la procédure du visa de σ_USP (plancher de #758)**

- **m-1** (visa). `verifier-reproductibilite/SKILL.md:46`, phrase de #761 : un script de tableau « ne lit **jamais** son moteur « avant » dans un commit de branche éphémère ». La l. 58 prescrit pour un groupe « « avant » : le commit qui le précède », donc un commit éphémère dès la deuxième issue. C'est ce qu'a fait C2-2 : `tableau-713.md:167` et `tableau-714.md:144` citent `5ecc3cb4` et `516bdd8f`. Texte proposé : « une fois l'issue précédente entrée, le script est recalé sur son commit d'entrée, au moteur de même md5 ».
- **m-2** (conformité). `regulatory.md`, « Périmètre de contrôle » : ni l'art. 149, ni le règlement d'exécution 2015/2013, ni le facteur NP conditionnel de 2026/269 n'y figurent. La matrice porte pourtant « sur tout ton périmètre de contrôle » et tient lieu de la revue d'avant remise. Les matrices des 26/12 et 31/12 les ont couverts, mais pas grâce à la fiche.
- **m-3** (conformité, **à faire avant la fin de la session**). Deux rapports s'appuient sur des scripts non versés, contre #759 : `regulatory-2` (transcription neuve, 8 640 cas : `compare.R`, `m1.R` à `m4.R`, `cons.py`, `dir.py`) et `architect-2` (`mesure1.R` à `mesure3.R`). Aucun md5 n'est retrouvé sous `docs/revues/20261231-revue-version-4.0.0-3`. Ils sont encore dans `/tmp/claude-0/s/250433500012/scratchpad/regulatory-2/` et `/tmp/claude-0/s/250433500012/scratchpad/architect-2/`, et disparaissent avec le conteneur.

**Touche la reproductibilité**

- **m-4** (E6). `coder.md:29` : pour un cas nouveau, « ajoute le cas […] **et sa référence** », sauf dans un workflow. `CLAUDE.md` et la skill interdisent toute création de référence hors de la CI.

**Autres**

- **m-5**. `CLAUDE.md:28` et `SKILL.md:20`, « batterie complète avant tout **push** de code » : inapplicable à la lettre sur la branche éphémère, poussée avant les batteries (`SKILL.md:51-52`) ou avec des références à régénérer (`:32`). Préciser « sur la branche de travail ».
- **m-6**. Modèle de PR, l. 17, et `triage-labels.md:13` : un mineur écarté y est dit « aucun critère », ce que #758 ne suppose plus.
- **m-7**. `CONTEXT.md:210` et `:214` : règles « R0 à R12 », attribut `feuille_lue` seul. R13 et `colonnes_masquees` (#749) y manquent, alors que `CONTEXT.md` relève de l'étape 6.
- **m-8**. `architect.md:29`, « le code, la documentation LaTeX et les tests restent à `coder` », et `CONVENTIONS.md:3`, qui cite `coder` : le `.tex` revient à `docwriter`.
- **m-9**. `app-review.md:35` contrôle « xt, yt et **t** visibles et modifiables » ; `docs/exigences.md`, § 5.2, ne demande de modifier que xt et yt, comme l'application.
- **m-10**. `architect.md`, « Architecture » : `Glob` sur `**/codebase-design/SKILL.md` ne trouve rien depuis le dépôt (exécuté) ; le fichier est sous `/root/.claude/plugins/cache/`.
- **m-11**. `CLAUDE.md`, tableau des sous-agents : `docwriter` écrit aussi dans `docs/suivi-documentation/`.
- **m-12**. `docs/revues/20261231-revue-version-4.0.0-3/mesures/README.md` : quatre dossiers décrits sur dix, et le seul md5 du moteur de l'étape 4.

MD-1 à MD-3, m-1, m-5, m-6 et m-7 portent sur les textes ou le code de cette branche : ils sont hors du tri de l'ADR 0018. m-2 remplit E4, m-4 E6, les autres « aucun ».

**Questions pour `actuary`** : aucune. **Pour `regulatory`** : la rédaction du périmètre de m-2.

## 4. Scripts à verser

Dossier `/tmp/claude-0/s/250433500012/scratchpad/aud7d-scripts/` : `contrats.R`, `masquees.R`, `context.R`, `moteur_md.R`, `clone.sh`, `renvois.py`. Ne pas verser `Rs.rds`, objets intermédiaires que `contrats.R` recrée. Rien n'a été écrit dans `/home/user/outil_usp` ni dans `aud7`.
