# Handoff — claude/revue-version-4.0.0-3 (1er janvier 2027, fin de branche, PR gardée en brouillon)

> *Rédigé par la session principale (IA), au poste Windows.* État mesuré : tête `097eaa2d` ; `R/engine.R` md5 `3a07c6041b1b2d42bb4a5df9c7d5c098`, `app.R` md5 `8d6c1c0e7fa84ea9a87206e6809c851d`, inchangés. **Batterie sous Windows jugée à cette tête : relevé REFUSÉ**, pour 2 échecs unitaires de `test_series_ts.R`. CI verte sur `8d4734b4` (53193668591) ; `097eaa2d` est poussé avec ce handoff, sa CI est à lire.

## 1. Suite prévue

Examiner les deux échecs de `tests/unitaires/test_series_ts.R` sous Windows, puis refaire la batterie. Le mainteneur a demandé de ne pas relancer la batterie dans cette session.

**Première action** : reproduire l'échec en une minute, sans la batterie, depuis la racine du dépôt :

```r
# Rscript -e "..." ; code 1, 93 ok sur 95. Sans la premiere ligne : 95 sur 95.
loadNamespace("zoo"); source("tests/unitaires/test_series_ts.R", encoding = "UTF-8")
```

Les deux assertions en échec, identiques dans la batterie et dans cette reproduction :

1. « #732 series zoo et xts, methodes des paquets posees… » : erreur `methode(s) deja inscrite(s) : [.zoo, c.zoo`, levée par la garde de `tests/outils_classes_simulees.R` (l. 101). Le test pose lui-même des méthodes que le vrai paquet `zoo` a déjà inscrites.
2. « #732 reserve2 : triangle xts, attributs poses sans paquet, objet de la matrice » : `FALSE`. **Cause non examinée, à traiter d'abord** : le moteur rend, pour un triangle de classe `xts` simulée et `zoo` chargé, autre chose que pour la matrice. Dire si c'est un refus, une erreur ou un autre σ_USP. Tant que ce n'est pas mesuré, ne pas conclure à un défaut du seul test.

**Ensuite**, selon le résultat :

- défaut du test seul : `coder`, puis `audit` ; `R/` ne bouge pas ;
- défaut du moteur : le soumettre au mainteneur avant toute correction (code gelé ; calibration #677, rubrique 2).

Puis la batterie du gel sous Windows au nouveau SHA (`README.md`, « Reproductibilité et tests »), jugée sans `--references` ni avertissement ; versement du relevé sous `docs/revues/` ; handoff ; « Sortir du brouillon » (`docs/agents/handoff.md`). Après la fusion : fermetures de #749 à #773 à vérifier, #677 à fermer à la main, PR d'étiquette `v4.1.0` (#678, ADR 0021).

## 2. En cours, et pourquoi

**Essai (CV-24)**, à `8d4734b4` : les 79 fichiers ont tourné, en plusieurs processus. Un seul échec, `test_integrite_classeur.R`, corrigé par `097eaa2d` : sous Windows, `utils::unzip()` lève une erreur R ordinaire quand un nom de partie est invalide en UTF-8 ; le fichier est rejeté, aucun tableau n'est rendu. Le mainteneur a choisi « Le test seul » (01/01/2027, outil de questions) ; `audit` / Opus : conforme, sans constat.

**Batterie du gel**, à `097eaa2d`, clone complet et propre, 21:10:35 à 22:47:03 UTC :

| Élément | Résultat |
|---|---|
| Cinq points de l'ADR 0006, sept cas | tous tenus, ou sans objet |
| Feuilles au-delà de 1e-6 | 2, `premium_interieur`, `BP` et `BP79`, 1,814e-06 et 1,779e-06 : dérive connue, admise par le juge |
| Batterie unitaire | 6 255 assertions, 6 252 ok, 2 échecs, 1 échec attendu (#735) ; 6 sauts, tous admis |
| Verdict de `tests/juger_batterie_windows.R` | refusé, code 1, pour les seuls échecs unitaires |

**Pourquoi l'essai ne l'avait pas vu** : `test_series_ts.R` y passait (95 sur 95). La batterie jugée joue les 79 fichiers dans un seul processus R ; un état laissé par un fichier antérieur y atteint les suivants. Lancer les fichiers par lots ou un à un ne révèle pas ce défaut.

**Ce qui charge `zoo` n'est pas trouvé** (recherche arrêtée à la demande du mainteneur). *Supposé* : un fichier joué avant `test_series_ts.R` charge `zoo`, ou un paquet qui l'importe (sur ce poste : `xts`, `lmtest`, `tseries`, `quantmod`, `sandwich`, entre autres). Déjà écartés :

- joués sans que `zoo` se charge : `test_application`, `test_application_partie_2`, `test_defauts_connus`, `test_enveloppe_qq`, `test_enveloppe_spread`, `test_incertitude_bootstrap`, `test_outdec`, `test_merz_wuthrich_trapeze` ;
- joués à l'essai dans le même processus, avant `test_series_ts.R`, qui passait : `test_juger_batterie_windows`, `test_lois_exactes`, `test_mk_spearman`, `test_outillage_mesure`, `test_p_mc_regime`, `test_plancher_mc`, `test_rapport_html`, `test_regenerer_et_rendre_compte`, `test_registre_add`, `test_regle_verdicts`, `test_sans_repli_p_non_simulee`, `test_sans_sigma_mw` ;
- le chargement seul de `shiny`, `plotly`, `htmltools`, `boot`, `openxlsx`, `zip`, `bit64`, `data.table`, `readxl`, `tibble`.

Moyen : `setHook(packageEvent("zoo", "onLoad"), ...)`, qui imprime `sys.calls()`, puis les fichiers dans l'ordre de la batterie.

**Garde des étiquettes (#678)** : lancé depuis Git Bash comme prévu, `test_garde_etiquettes.R` rend « OK » **en sautant ses cas sur dépôts git** (15 assertions). Sous Windows, `Sys.which("bash")` trouve le bash de WSL (`System32`) avant celui de Git, quel que soit le PATH. Rejoué à `8d4734b4`, fichier de test non modifié, avec le bash de Git imposé : **174 assertions, 174 ok**. Recette :

- par `Rscript -e`, placer `C:\Program Files\Git\usr\bin` et `C:\Program Files\Git\mingw64\bin` en tête de `PATH`, puis définir dans l'environnement global un `Sys.which()` qui rend `C:/PROGRA~1/Git/usr/bin/bash.exe` pour `bash`, puis `source()` du test ;
- sans le `PATH`, le bash de Rtools se mêle à celui de Git et perd les variables exportées : 90 échecs, sans rapport avec les scripts.

L'en-tête de `poser_etiquette_repli.sh` (« non vérifié sous Windows ») est donc dépassé.

**Durée et mémoire** : la batterie jugée dure 1 h 36 et doit être séquentielle. Une première batterie, à `8d4734b4`, a été arrêtée par manque de mémoire. `comparer_references.R` puis `test_reproductibilite.R` peuvent tourner pendant la batterie unitaire : le juge l'admet.

**Arbre du poste** : il porte des fichiers non suivis du mainteneur (`Approximation/`, `sorties-p/`, `prompt-poste-local.md`). Ne pas y toucher ; lancer la batterie dans un clone.

**Toujours valables** :

- Calibration #677 : vaut tant que l'empreinte sans commentaires du moteur reste `421aee616f48324fb9137d369fb60dfb` ; sinon, rejeu du § 5.2 de `actuary-677-specification.md` contre le brut du 01/01/2027.
- `\datedoc`, `\dateconsultation` et PDF au 1er janvier 2027 : si une correction touche le `.tex` un autre jour, nouveau PDF et veille à refaire ce jour-là.
- Garde avant la sortie du brouillon : `git diff --quiet <SHA de la batterie> HEAD -- R app.R tests DESCRIPTION` rend 0.
- Matière du message de l'étiquette : critères de #678, et #773, sans effet sur un résultat.

## 3. En attente du mainteneur

1. **#674, contrôles 1 et 5, non faits.** Contrôle 1 : ses données réelles ne sont pas dans le dossier. Contrôle 5 : Excel n'a pas été trouvé sur le poste, et l'impression avec carte graphique demande quelqu'un devant l'écran. Dire s'ils sont faits, ou abandonnés par une décision datée.
2. **Branches distantes à supprimer** : `claude/regeneration-732`, `claude/regeneration-749`, `claude/regeneration-764`, `claude/sauvegarde-677`.
3. **#673** : « Fiches d'agents » obligatoire sur `main`, puis `.github/ruleset-main.json`.
4. **Fusion** de la PR #748, après la sortie du brouillon ; elle vaut preuve des trois visas (#749, #764, #771).

Aucun visa en attente, aucune issue proposée non créée.

## 4. Renvois

- PR #748 : visas, escalades, mineurs écartés ; veille du 01/01/2027 en commentaire. Son corps ne dit encore rien de cette session : y ajouter la sonde des fiches (`coder`, `audit` : conformes), le choix « Le test seul », l'audit et le refus du relevé.
- Handoff précédent : `8d4734b4`. Commit de la session : `097eaa2d`.
- #678 (gel, critères de l'étiquette), #677, #674, #719 et #732 (origine des deux tests).
- Relevé refusé, **non versé** : seulement sur le poste, dans un dossier temporaire qui peut disparaître, `C:\Users\jerem\AppData\Local\Temp\claude\s\568625616717\scratchpad\` (`releve2\`, `jugement.txt`, `garde_etiquettes2.txt`, lanceurs sous `outils\`, dont `lancer_batterie.ps1`, qui écrit le relevé au format du juge).
- État de la version : feuille de route, § 8 ; décisions, § 4.

## 5. Skills, agents et workflows suggérés

- Sonde des fiches avant toute consultation (`docs/agents/routage.md`, § 2), puis `coder` et `audit` (circuit 3).
- Si le moteur est en cause : `actuary` sur la lecture d'un triangle `xts`, skill `verifier-reproductibilite`, `coder-approfondi`.
- Après la fusion : `architect`, point d'étape et section « Versions ».
