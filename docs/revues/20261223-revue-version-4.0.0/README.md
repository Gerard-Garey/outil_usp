# Revue de version 4.0.0 : pièces des relecteurs (ouverture le 23/12/2026)

Pièces de la revue de version 4.0.0 (ADR 0023, `docs/agents/revue-de-version.md`), PR #644, branche `claude/revue-version-4.0.0`. Version relue : de `3dae8bb` (fusion de JS2) à `3772147` (tête de `main` à l'ouverture).

Les rapports des agents sont versés tels qu'ils ont été rendus, sans retouche. Le fichier de travail de la revue, `docs/revue-de-version.md`, est temporaire : il est retiré avant la sortie du brouillon. Ce dossier reste.

## Étape 2 : inventaire des décisions structurantes (23/12/2026)

Cinq consultations de lecture seule, lancées dans le même message (Opus, effort `high`). Les consultations d'expert sont découpées par thème, le volume à lire hors code dépassant 1,3 Mo. L'inventaire recense, il ne juge pas.

| Fichier | Agent | Sources lues | Lignes |
|---|---|---|---|
| `actuary-1-inventaire-branches.md` | `actuary-approfondi` | branches A3, S8, S9 et S10 : PR, issues, feuille de route, ADR 0005 et 0014, dossiers de `docs/revues/` | A-1 à A-107 |
| `actuary-2-inventaire-documentation.md` | `actuary-approfondi` | diff de la documentation de fond, du suivi documentaire, des conventions et du README | T-1 à T-65 |
| `regulatory-1-inventaire-fond.md` | `regulatory` | fond réglementaire, S11, A5, JS3, correctif #641 : PR, issues, feuille de route, ADR 0022, dossiers de `docs/revues/` | R-1 à R-86 |
| `regulatory-2-inventaire-organisation.md` | `regulatory` | règles du projet (`CLAUDE.md`, `CONTEXT.md`, `.claude`, `docs/agents`, `.github`), ADR 0021 et 0023, jalon 3.1.1, étiquettes | O-1 à O-83 |
| `coder-1-inventaire-code.md` | `coder-approfondi` | diff de `R/`, `app.R`, `DESCRIPTION` et `tests/`, messages des commits `moteur:`, `app:` et `tests:` | C-1 à C-96 |

Chaque rapport ouvre sur la liste de ce qui a été lu, en entier, en partie ou pas du tout.

**Réunion des listes.** Les 437 lignes font 286 décisions, numérotées D-1 à D-286 dans la rubrique 2 de `docs/revue-de-version.md` : 250 lignes vues de plusieurs côtés sont réunies en 99 décisions, les 187 autres restent seules. Chaque décision cite entre parenthèses les lignes d'inventaire dont elle vient, ce qui permet de retrouver ici ce qu'elle engage. Aucune ligne n'est écartée.

**Ce que les inventaires ne disent pas.** Aucun agent n'a jugé une décision. Les relecteurs de l'étape 4 (fond) et de l'étape 7 (code, interface) rendent un verdict par décision.

## Étape 4 : relecture de fond (23/12/2026)

Onze consultations de lecture seule, lancées dans le même message, en effort `xhigh` passé à l'appel : cinq d'`actuary-approfondi` et quatre d'`architect-approfondi` avec le modèle Fable (réponse du mainteneur à l'étape 3), deux de `regulatory` sur Opus. Le document LaTeX (23 722 lignes) a été relu en entier, par partie. Modèles servis relevés dans les transcriptions des consultations (le journal des agents n'a pas été écrit par cette session) : `claude-fable-5-2` pour les neuf premières, `claude-opus-5-6` pour les deux de `regulatory` ; effort `xhigh` pour les onze.

| Fichier | Agent, modèle | Lot | Verdicts | Constats (numéros du rapport) | Défauts mineurs | Statut |
|---|---|---|---|---|---|---|
| `actuary-3-relecture-merz-wuthrich.md` | `actuary-approfondi`, Fable | D-1 à D-15 ; `.tex` l. 16051-19763 et 6709-7129 | 14 confirmées, 1 renvoyée | AM-1 | 8 | `complet` |
| `actuary-4-relecture-mesures-s9.md` | `actuary-approfondi`, Fable | D-16 à D-46 ; `.tex` l. 10781-14149 et 19764-20147 | 29 confirmées, 2 renvoyées | AS-1, AS-2 | 8 | `complet` |
| `actuary-5-relecture-bartels.md` | `actuary-approfondi`, Fable | D-47 à D-70, D-170, D-262 à D-264, D-267 ; `.tex` l. 6491-10780 | 23 confirmées, 6 renvoyées | AB-1 à AB-3 | 10 | `partiel` : sources annexes non lues (Bartels 1982 inaccessible, pièces de S10 lues par extraits), sans effet sur les verdicts ; pas de relance |
| `actuary-6-relecture-enveloppes.md` | `actuary-approfondi`, Fable | D-71 à D-77, D-269 ; `.tex` l. 14150-16050 et 3955-6490 | 7 confirmées, 1 renvoyée | AE-1, AE-2 | 6 | `complet` |
| `actuary-7-relecture-sources-validation.md` | `actuary-approfondi`, Fable | D-78 à D-86, D-106, D-143, D-274, D-275 ; `.tex` l. 20148-23087 et 717-2538 ; `docs/exigences.md` | 11 confirmées, 2 renvoyées | AV-1, AV-2 | 8 | `complet` |
| `regulatory-3-relecture-perequation.md` | `regulatory`, Opus | D-90 à D-106, D-187, D-271, D-282 ; art. 149 ; `.tex` l. 2539-3069 | 16 confirmées, 4 renvoyées | RP-1, RP-2 | 9 | `complet` |
| `regulatory-4-relecture-annexe-xvii.md` | `regulatory`, Opus | D-1, D-85, D-87 à D-89, D-107 à D-114 ; annexe XVII, art. 218 à 220, annexes II et XIV ; `.tex` l. 2539-3069, 3955-4706, 16051-16754 | 11 confirmées, 2 renvoyées | RX-1 à RX-5 | 6 | `complet` ; § 8 ajouté par relance ciblée (lecture de C(1) pour AE-2) |
| `architect-1-relecture-architecture.md` | `architect-approfondi`, Fable | 24 décisions d'architecture ; `.tex` l. 467-3954 et 23088-23722 | 21 confirmées, 3 renvoyées | GA-1 à GA-3 | 9 | `complet` |
| `architect-2-relecture-organisation-branches.md` | `architect-approfondi`, Fable | 39 décisions d'organisation des branches | 29 confirmées, 10 renvoyées | GB-1 à GB-7 | 10 | `complet` |
| `architect-3-relecture-jalons-etiquettes.md` | `architect-approfondi`, Fable | D-85, D-122 à D-147, D-195 à D-207 | 35 confirmées, 5 renvoyées | GJ-1 à GJ-6 | 9 | `complet` |
| `architect-4-relecture-revue-version-agents.md` | `architect-approfondi`, Fable | D-86, D-114, D-208 à D-249 | 26 confirmées, 18 renvoyées | GR-1 à GR-8 | 14 | `complet` |

Chaque rapport ouvre sur ce qui a été lu, en entier, en partie ou pas du tout, rend un verdict par décision de son lot, puis ses constats de version avec leur preuve, ses défauts mineurs et ses questions pour un autre relecteur. Les rapports sont versés tels qu'ils ont été rendus : les chemins sous `/tmp/…/scratchpad/` qu'ils citent sont ceux de la session ; leurs scripts et sorties sont versés dans `mesures/<lot>/`.

Le brief commun donné aux onze consultations (mission, « Ce que rend un relecteur », preuves, interdits) est versé tel quel : `brief-commun-etape-4.md` ; le lot de chaque consultation (décisions, lecture intégrale) est au tableau « Relecture de fond » de la rubrique 2 de `docs/revue-de-version.md`.

**Synthèse (session principale).**

- **Verdicts.** Les 276 verdicts attendus sont rendus (96 d'`actuary`, 33 de `regulatory`, 147 d'`architect`) : 222 confirmations, 54 renvois à un constat. Ils sont reportés dans la rubrique 2 de `docs/revue-de-version.md`, avec cinq rectifications de l'inventaire relevées par les relecteurs (D-34, D-64, D-164, D-170, D-245). Les décisions attribuées à `audit` et à `app-review` reçoivent leur verdict à l'étape 7.
- **Constats de version.** 41 constats dans les rapports, réunis en **38 constats de version**, CV-1 à CV-38 (rubrique 3) : 10 défauts, tous majeurs, aucun bloquant ; 28 décisions à reconfirmer ; 4 d'importance haute. Réunions : CV-4 (GJ-3 et GR-2), CV-23 (GB-4 et GJ-5), CV-37 (GB-6 et GR-7) ; CV-38 expose deux avis contraires (`architect`, `regulatory`). La table de correspondance entre CV-n et numéros des rapports est la dernière ligne de chaque fiche de la rubrique 3.
- **Ce que la relecture établit.** L'outil calcule ce que prescrit le règlement pour les trois méthodes : σ_USP recalculé par une transcription indépendante de l'annexe XVII (écart d'au plus 3,7e-8 en B et C, 2,2e-16 en D), annexes II et XIV et barèmes de crédibilité exacts valeur par valeur. Les invariants d'architecture tiennent à la tête, et la Partie I du document concorde avec le code. La loi exacte du test de Bartels est vérifiée contre l'énumération brute de T = 2 à 9 ; la démonstration de la limite de puissance de Durbin-Watson tient ligne à ligne. Aucun constat ne met en cause un σ_USP rendu.
- **Les quatre constats d'importance haute.** CV-1 : en réserve n° 1, les lois de référence des tests fondés sur le volume supposent des volumes fixes, que la définition des données contredit (lecture de C(1) confirmée par `regulatory`). CV-2 : l'acte qui a corrigé la formule de la MSEP de la réserve n° 2 est publié (règlement délégué (UE) 2016/467, JO L 85 du 1.4.2016, p. 18), alors que le document, l'ADR 0005 et le moteur le disent non identifié. CV-3 : les seuils de la revue de version n'ont pas été fixés pour ce dépôt. CV-4 : « version 4.0.0 » désignera deux états du dépôt.
- **Défauts mineurs.** 97 dans les rapports, 92 après réunion des doublons (rubrique 4).
- **Relance.** Une relance ciblée de `regulatory` (annexe XVII), à la demande d'`actuary` dans AE-2 : lecture de C(1) confirmée, § 8 de son rapport.
- **Limites.** Sources externes refusées par le réseau de la session pour plusieurs relecteurs (JSTOR, `actuaries.org.uk`, `projecteuclid.org`, `dnb.nl`, EUR-Lex remplacé par l'Office des publications) ; Bartels (1982) et Mack (1997) non relus sur pièce par les relecteurs de cette étape. Les fiches d'agents servies sont celles du commit où la session a démarré (`e52d7c3`, avant la PR #643) : le brief portait la mission (constat CV-34).

**Pièces de mesure** (`mesures/`, scripts et sorties tels qu'ils ont tourné, hors CI ; certains lisent des fichiers de travail de la session et ne se rejouent pas sans adaptation) : `actuary-merz-wuthrich/` (réduction au trapèze tronqué, AM-1) ; `actuary-mesures-s9/` (limites de Durbin-Watson) ; `actuary-bartels/` (loi exacte, recouvrement, effet de sélection) ; `actuary-enveloppes/` (niveau des bandes, illustration de la réserve n° 1) ; `actuary-sources-validation/` (D-106, vigilance V1) ; `regulatory-perequation/` ; `regulatory-annexe-xvii/` (recalcul indépendant de σ_USP ; règlement délégué (UE) 2016/467, PDF français de l'Office des publications, sha256 `05c520462026a15edca0a88eeb4e1e7b3e77a5c12d6ddd38da7ce090e0147736`, et image de sa page L 85/18) ; `architect-architecture/` ; `architect-organisation-branches/` (σ_USP avant et après A5 en XIV-1) ; `architect-jalons-etiquettes/` (message de l'étiquette tel que posé) ; `architect-revue-version-agents/` (comparaison des patchs de références).

## Étapes suivantes

Les rapports de l'audit de version (étape 7) sont versés ici à leur retour, avec leur synthèse.
