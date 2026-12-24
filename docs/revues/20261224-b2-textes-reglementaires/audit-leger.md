# Audit léger de B2, textes réglementaires (PR #680) : `9fb02c8..01246fa`

Rédigé par l'agent `audit` (IA), le 24/12/2026, en lecture seule.

**Périmètre.** Les six commits `3585335`, `6ce8d92`, `368de0e`, `d6860c6`, `7036ff9` et `01246fa`. Pendant l'audit, `c146942` (attestation de `regulatory`, `docs/revues/` seulement) est devenu la tête locale. Il ne touche ni `R/`, ni `tests/`, ni les règles, ni les ADR, et je ne l'ai pas audité.

## Verdict : conforme avec réserves

Aucun constat bloquant ni majeur, quatre mineurs. Aucun résultat ne change : le code exécutable est identique et les sept références sont reproduites sans écart.

## Constats mineurs

**A-1. Commentaire m-2 : « exactement dégénérées » est contredit par le triangle T0.** `R/engine.R:14306-14309`, au-dessus de `.mw_simulation_sigma_direct()`.
- **Défaut** : le commentaire dit que le prédicat n'a été vrai dans chaque réplication « que pour des colonnes exactement degenerees ». Or T0, que le même commentaire donne avec un estimateur direct de 1,2e-28, donc non nul, l'est aussi.
- **Mesure** : mesure B de `mesure_am.R` rejouée, B = 999, graine 20260831.

| Triangle | Écart relatif max à f | Estimateur direct | Prédicat vrai |
|---|---|---|---|
| T0 | 2,03e-16 | 1,21e-28 | **999 / 999** |
| T1 | 0 | 0 | 999 / 999 |
| T2, premier volet | 5,13e-13 | 9,6e-22 | 918 / 999 |
| T1, premier volet | 9,35e-13 | 2,4e-21 | 582 / 999 |
| T2, second volet | 1,41e-12 | 3,9e-21 | 254 / 999 |

- **Ce qui est exact** : les chiffres 254 et 918, et « sans effet sur la p » (0 réplication discordante dans les cinq cas). Ils concordent avec `actuary-3-relecture-merz-wuthrich.md`, l. 53, 89 et 178.
- **Correction** : écrire « degenerees exactement ou a l'arrondi machine pres ». Préciser aussi « sur les trois triangles de la mesure » pour l'intervalle 254 à 918, et « la p de la famille alpha ». `docwriter` devrait reprendre la même nuance dans `mw:m1d`.

**A-2. Veille : la question 2580 semble attribuée à l'ACPR.** `CLAUDE.md:14`.
- **Défaut** : « question 2580 et avis de conformité de l'ACPR » se lit comme deux pièces de l'ACPR.
- **Preuve** : la question 2580 est une « Q&A on regulation » de l'AEAPP (`docs/suivi-documentation/IV.md:218`). L'avis de conformité de l'ACPR porte sur les orientations (`docs/latex/CONVENTIONS.md:198`, E11).
- **Correction** : « question 2580 de l'AEAPP, avis de conformité de l'ACPR à ces orientations ». La liste des sources couvre par ailleurs toutes celles d'E11.

**A-3. m-23 n'est pas traité dans B2, et seul un message de commit le dit.** `R/engine.R:7832`.
- **Attendu** : #672 (l. 17) prévoit que les commentaires de m-2, m-11 et m-23 partent avec le commit de commentaires de B2.
- **Fait** : la raison donnée par `7036ff9` est exacte. « enumeration des T! ordres » est une chaîne de `loi`, présente dans `premium.rds`, `premium_ii6.rds`, `premium_net.rds` et `reserve1.rds`. La changer demande un patch non numérique.
- **Manque** : ni la feuille de route ni le corps de la PR ne consignent ce report. Leur tranche « m-7, m-31, m-50 à m-53 » ne cite pas non plus m-2 et m-11, dont les commentaires sont faits.
- **Correction** : compléter le corps de la PR et #672, en rattachant le reliquat de m-23 à une branche. B4 (Bartels) paraît naturelle ; à trancher par la session ou `architect`.

**A-4. `--verifier` ne voit pas l'absence de `autoCompactWindow` dans une fiche de base.** `.claude/outils/fiches_jumelles.sh`, `controler_base()` et `generer()`.
- **Mesure** : dans une copie hors dépôt, champ retiré de `coder.md` puis régénération ; `--verifier` rend 0. Les fiches sans jumelle (`audit`, `app-review`, `docwriter`, `regulatory`) ne sont pas contrôlées du tout.
- **Portée** : `docs/agents/routage.md:28` dit que le champ est « dans chaque fiche de base ». C'est vrai aujourd'hui (10 fiches sur 10), mais rien ne le garantit ensuite.
- **Correction facultative** : ajouter le champ à `requis`. Cela ne couvre que les trois rôles dédoublés.

**Tri ADR 0018.** Les quatre constats sont dans le périmètre de la branche ; aucun critère G ni E1 à E6 n'est atteint.

## Contrôles exécutés

**1. Commit `moteur:`**
- `parse(keep.source = FALSE)` contre `9fb02c8` : **116 fichiers R sur 116 identiques** (`R/`, `app.R`, `tests/`, y compris `tests/unitaires/`), dont `R/engine.R` avec 484 expressions.
- Garde contre le vide : un fichier sans expression rend `NA`, pas `TRUE`. Cas négatif : `FACTEUR_B_MAX_MW` passé de 25 à 26, la comparaison rend `FALSE`.
- `LC_ALL=C.UTF-8 Rscript tests/test_reproductibilite.R` : code 0, sept cas conformes, 0 feuille non strictement identique, écart maximal 0.
- Commentaires relus :
  - **2016/467** : annexe I, point 2), JO L 85 du 1.4.2016, p. 18, lu à l'image ; entrée en vigueur p. 17.
  - **Marqueur** : aucun marqueur M1 en section D, dans les deux consolidations.
  - **m-31** : 29/400 = 7,25 %.
  - **m-11, m-52, m-53** : corrigés. Aucun « presque sûrement » ne reste dans `R/`, `app.R` ni `tests/`.
- Aucun `detail` ni `reference` du registre des tests n'est modifié.

**2. Compactage automatique (`3585335`)**
- `settings.json` se lit bien : `autoCompactWindow` = 1000000, `idleCompaction` = false. Le champ est dans les dix fiches.
- Le CLI installé (2.1.358) contient les deux clés, et un message d'erreur propre à `autoCompactWindow` dans une fiche d'agent.
- `--verifier` sur le dépôt : code 0. Cas négatifs en copie, tous refusés (code 1) : champ retiré de chacune des trois fiches jumelles, valeur changée dans `coder.md` sans régénération. Après régénération, la valeur est bien reportée.
- **Non vérifié** : l'égalité avec `Modele_vibe_code` (`227cf59`), dépôt inaccessible depuis cette session (HTTP 403).

**3. Textes versés (`6ce8d92`)**
- sha256 du fichier et du blob git égaux au message de commit : `05c52046…7736` et `09ed8907…5241`.

**4. Critères d'acceptation**

| Issue | Critère | État |
|---|---|---|
| #653 | consolidation versée, avec adresse, date et sha256 | tenu |
| #653 | règle par date dans `CLAUDE.md` | tenu (l. 12) |
| #653 | occurrences de `14.11.2024` désignant la référence de lecture (`CLAUDE.md`, `.claude/agents/`, `R/engine.R`) | tenu ; les autres désignent la source d'une transcription ou d'une vérification |
| #653 | attestation et sonde de `regulatory` | hors de cet audit |
| #654 | quand, sources, où consigner, 30.1.2027 | tenu, sous A-2 |
| #654 | veille avant toute étiquette | tenu (`CLAUDE.md:13`) |
| #654 | `grep -rn '#463' CLAUDE.md .claude docs/agents docs/adr R/engine.R` | tenu : sept lignes, toutes dans les ADR 0018 et 0019, annotées ou disant l'issue fermée |
| #654 | sonde de `docwriter` | hors de cet audit |

**5. ADR, feuille de route, messages**
- Les annotations des ADR 0005, 0018 et 0019 concordent avec `CLAUDE.md`, `CONTEXT.md`, la feuille de route et `TEXTES_APPLICABLES` (coupure au 30.1.2027).
- Vérifié par l'API : #463 et #504 fermées, #642 ouverte, 29 issues ouvertes (#650 à #678).
- La phrase remplacée de D(5) est bien identique à celle de 2015 (JO L 12, p. 277).
- Remarque : l'annotation de l'ADR 0019, point 3 (« Reste à établir »), était juste à sa date. `c146942` verse l'attestation : y ajouter un renvoi.
- Aucun mot-clé de fermeture suivi d'un numéro dans les six messages ; le motif détecte bien un témoin positif.
- Auteur `Claude <noreply@anthropic.com>` sur les six commits.

**6. `DESCRIPTION` 4.1.0**
- Rien d'autre à aligner : aucune autre occurrence active de 4.0.0 hors historique et `v4.0.0.txt`. L'application lit la version dans `DESCRIPTION`.

**7. CI de `01246fa`**
- Tous les jobs exécutés sont verts, dont les trois lots unitaires, la reproductibilité et concordance, et le témoin openxlsx. Sautés : compilation LaTeX, contrôle du PDF, et relevé des écarts aux références (lancé seulement après un échec).
- `c146942` n'était pas encore sur GitHub à ma lecture (HTTP 422) : sa CI reste à lire.

## Questions renvoyées à `actuary`

Aucune question de méthode. La reformulation de A-1 est à couvrir par son visa du passage de `docwriter` sur m-2.

L'arbre de travail est resté propre ; mes essais sont hors du dépôt.
