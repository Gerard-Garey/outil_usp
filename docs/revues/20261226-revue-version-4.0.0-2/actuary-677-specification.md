*Rédigé par l'agent actuary (IA), le 26/12/2026. Lecture seule : aucune écriture dans le dépôt.*

# Spécification de la calibration complète (#677, CV-19)

Marques : **[V]** vérifié (commande exécutée ou source lue), **[H]** hypothèse, **[NV]** non vérifié.

## Résumé

1. **À relancer : `tests/calibration_mc_t8.R` seul**, jeux J1 et J2, R = 2 000 chacun, combinés par `--campagne 297 --niveau L0`. Aucun script n'est à modifier.
2. **Durée attendue : 2,4 à 3,3 h d'horloge à quatre processus**, soit 1,2 à 1,65 h par segment. L'accord (deux segments de 2 h) suffit. Le chiffre de 13 h est en fait une mesure : 46 649 s cumulées le 26/10/2026 (#297).
3. **La référence de comparaison est la mesure de #297, au bit près, et non « à l'erreur Monte-Carlo près »** : mêmes graines, mêmes jeux. Sur 10 réplications, le moteur courant redonne déjà les 1 920 cellules communes à l'identique.
4. **Piège à éviter : ne jamais écrire dans `docs/tableaux/` par la campagne 166** (option par défaut). Un fichier `<date>-issue166-…` plus récent deviendrait la « source de #221 » des deux scripts de #662 et les arrêterait.
5. Apport propre de la mesure : le niveau de la p Monte-Carlo de Bartels, et la preuve que les tableaux de #297 décrivent le moteur livré.

## 1. Quoi relancer

### 1.1 Identification du script [V]

« Calibration complète » vient de l'option (c) de CV-19 : « protocole de #166 et #221 : 2 000 jeux par jeu, `run_engine()` complet », 13 h cumulées (`docs/revues/20261223-revue-version-4.0.0/actuary-5-relecture-bartels.md`, l. 183). Seul `tests/calibration_mc_t8.R` répond à cette description et à ce coût :

| Script | Coût cumulé mesuré | Source |
|---|---|---|
| **`calibration_mc_t8.R`, J1 + J2** | **46 649 s = 13,0 h** (contrôles compris) | T0 de `20261026-issue297-calibration-famille-ln.md` |
| `p_conditionnelle_regime_t8.R`, J1 à J3 | 89 250 s = 24,8 h | T0 de `20261018-issue229-p-conditionnelle-regime.md` |
| idem, six scénarios de puissance | 59 623 s = 16,6 h | T0 de `20261010-issue229-p-conditionnelle-puissance.md` |
| `grille_regime_t8.R` | 1 587 s = 0,44 h | T0 de `20261010-issue229-grille.md` |

### 1.2 Protocole (constantes du script, sans option) [V]

| Élément | Valeur |
|---|---|
| Plans | J1 : `tests/donnees/donnees_ln.csv` (δ̂ = 1) ; J2 : `xi`, `yi` de `test_controles_numeriques.R` (δ̂ = 0,664) |
| Taille | T = 8 ; R = 2 000 par plan ; B = 999 ; α = 0,10 et 0,05 |
| Configuration | méthode prime, segment 1, annexe II, données brutes, `theta_equiv` = 0,10 |
| Jeux simulés | un seul flux, graine 20260927, `usp_simuler()` du modèle ajusté ; indépendants du découpage |
| Bootstrap de la réplication b | graine 20260831 + b ; J1 observé : 20260831 |
| Collisions de graines | réplications 70 et 96, déclarées au T0, effet borné à une réplication |
| Sorties | T1 (32 statistiques), T1 bis (par régime), T2 (48 lignes), T3, T-F1 à T-F4 (p de famille et globale) |

`--campagne 297` donne tout ce que donne la campagne 166, plus les familles, avec contrôle du JOURNAL et valeurs brutes versionnées. C'est donc la bonne combinaison.

### 1.3 Exclusions et déclarations

- **`grille_regime_t8.R` et `p_conditionnelle_regime_t8.R` : non relancés.** Leurs mesures (10 et 18/10/2026) restent celles d'états antérieurs du moteur. À déclarer tel quel.
- **Liste fermée de #662 (`STATS_APRES_221 <- "Bartels"`) : inchangée.** Ces deux scripts continuent de lire les valeurs brutes de #221, qui n'ont pas de colonne Bartels. La nouvelle mesure ne les remplace pas : à δ̂\* intérieur, le moteur rend depuis #240 la p conditionnelle au régime (V3h), alors que #221 porte la p marginale V1, que leurs contrôles exigent.
- **Colonne Bartels : couverte ici, et ici seulement.**
  - T1 et T1 bis : `p_mc` contre la taille **lissée** 0,0932 et 0,0447, non contre 0,10 et 0,05.
  - T2 : « sans objet (aucune p retenue) », la ligne étant un diagnostic depuis #659.
  - Hors de la famille E. et de la p globale.
- **Hors mesure** : ligne de Student sur la pente (#423), déclarée au T0 ; TOST et Pitman, sans niveau (hypothèse nulle fausse sous le modèle simulé) ; méthode Merz-Wüthrich.
- **Nature du résultat** : constat de simulation sous deux modèles ajustés, à T = 8. Pas un résultat général, ni une preuve d'exactitude.

## 2. Commandes et segments

### 2.1 Ce que le script permet réellement [V]

- `--tranche i/K` avec K libre : les réplications ne dépendent pas du découpage.
- `--sortie-tranche` **écrit le fichier d'un bloc, à la fin**. Ce script n'a pas de `--reprendre` : une tranche interrompue est perdue et recalculée. La reprise se fait donc **par tranche**. D'où des tranches de 100 réplications (environ 15 à 20 min) et non de 250.
- `lancer_tranches.sh` saute les sorties terminées, retire les verrous périmés et relance le reste avec la même commande. [V], sauf l'interruption réelle, non rejouée.
- Sans `--essai`, le script refuse un arbre modifié. Il faut donc un **worktree détaché** : l'arbre principal bouge pendant la revue.

### 2.2 Préparation

```bash
export LC_ALL=C.UTF-8
cd /home/user/outil_usp && git fetch origin
SHA=$(git rev-parse origin/claude/revue-version-4.0.0-2)      # commit mesure, deja pousse
BASE=<scratchpad de la session>/677; D=$BASE/sorties; WT=$BASE/wt; WS=$BASE/ws
mkdir -p "$D"
git worktree add --detach "$WT" "$SHA"
git worktree add -b claude/sauvegarde-677 "$WS" "$SHA"
md5sum "$WT/R/engine.R"          # attendu 028bd6e01248871ea0463f594504b4e1, sinon arret
for J in J1 J2; do for i in $(seq 1 20); do
  printf 'ln-%s-R2000-%04d-%04d.txt\t--jeu %s --R 2000 --tranche %d/20\ttests/calibration_mc_t8.R\n' \
    $J $(((i-1)*100+1)) $((i*100)) $J $i; done > "$BASE/plan-$J.tsv"; done
cat "$BASE/plan-J1.tsv" "$BASE/plan-J2.tsv" > "$BASE/plan-complet.tsv"      # 40 lignes
EMP=$(cd "$WT" && Rscript -e 'source("tests/outils_tests.R"); cat(empreinte_sans_commentaires("R/engine.R"))')
{ echo "# JOURNAL de la calibration complete (#677)"; echo
  echo "- Niveau : L0"; echo "- Commit : $SHA"; echo "- Empreinte sans commentaires : $EMP"; } > "$D/JOURNAL.md"
```

`EMP` attendue : `bf572412fb07c7f6bfca3f2102b44b83` [V]. Les trois lignes du JOURNAL sont lues par `--combiner` : une seule occurrence de chacune, format exact. Noter aussi au JOURNAL l'essai de durée, le début et la fin de chaque segment.

### 2.3 Segments

Chaque segment est une tâche de fond suivie, `timeout` de l'outil à 7 200 000 ms (M42) ; jamais de `nohup` ni de processus détaché. Le `timeout 7080` interne arrête proprement tout le groupe.

```bash
# Segment 1 : J1 (20 tranches)
cd "$WT" && LC_ALL=C.UTF-8 timeout 7080 bash tests/outillage/lancer_tranches.sh -p "$BASE/plan-J1.tsv" -d "$D" -j 4
# Segment 2 : reste eventuel de J1, puis J2
cd "$WT" && LC_ALL=C.UTF-8 timeout 7080 bash tests/outillage/lancer_tranches.sh -p "$BASE/plan-complet.tsv" -d "$D" -j 4
```

Sauvegarde, seconde tâche de fond suivie, en parallèle de chaque segment :

```bash
rm -f "$D/STOP"; cd "$WT" && bash tests/outillage/synchroniser_sauvegarde.sh -d "$D" -w "$WS" \
  -b claude/sauvegarde-677 -c sauvegarde/issue677 -i 600        # PIED_COMMIT : pied de commit de la session
# a la fin du segment : touch "$D/STOP"  (un dernier passage est fait, puis arret)
```

- **Parallélisme** : quatre processus. Aucun autre calcul R lourd pendant les segments (batterie, audit avec exécution) : il allongerait la mesure sans changer ses valeurs.
- **Reprise dans un conteneur neuf** : même SHA, recopier `sauvegarde/issue677/` de la branche dans `$D`, relancer la commande du segment. Même plateforme exigée ; `--combiner` refuse sinon.
- **`*.log` est ignoré par git** (`.gitignore`, l. 38) [V] : `lanceur.log` n'arrive pas sur la branche. Recopier son contenu dans le JOURNAL à la fin de chaque segment.

### 2.4 Combinaison et versement

```bash
cd "$WT" && bash tests/outillage/controler_md5.sh -d "$D"                    # code 0
LC_ALL=C.UTF-8 Rscript tests/calibration_mc_t8.R --combiner "$D" --campagne 297 --niveau L0 \
  --journal "$D/JOURNAL.md" --ecrire --brut "$BASE/brut-677.tsv" > "$BASE/combinaison.log"
```

Le JOURNAL n'est plus modifié après cette commande : son md5 est au T0. Fichiers à reprendre du worktree, tels quels, dans un commit unique `docs:` sur la branche de travail (`<date>` : jour de la combinaison) :

| Fichier sous `docs/tableaux/` | Origine |
|---|---|
| `<date>-issue297-calibration-famille-ln.md` | script |
| `<date>-issue297-calibration-famille-ln-brut.tsv` (environ 9 Mo) | script |
| `<date>-issue297-journal-combinaison-ln.md` | script |
| `<date>-issue677-journal-mesure.md` | copie de `$D/JOURNAL.md` |

Le nom `issue297` et le titre « Mesure #297 » sont écrits en dur : ils désignent le protocole. Ne pas renommer ni corriger les fichiers ; le JOURNAL et le message de commit portent « Refs #677 ». Le message cite le SHA mesuré et la tête de la branche de sauvegarde, supprimée une fois la CI verte (ADR 0007).

## 3. Essai de durée

### 3.1 Mesures faites (un processus, ce conteneur, 26/12/2026) [V]

- Tranches J1 et J2, b = 1 à 5 : 69,1 s et 37,6 s, contrôles d'environ 11 s par tranche, code 0, « Bilan : OK ».
- Unités b = 6 à 12 : bords 6,9 à 9,0 s ; J2 intérieur 12,6 et 12,7 s ; J1 intérieur (b = 5) environ 38 s, le flux V3b allant à son plafond de 25 000 tirages.

**La moyenne d'un petit échantillon trompe**, car la durée dépend du régime et J1 n'a que 3,75 % de réplications intérieures. L'extrapolation est donc stratifiée, avec le régime et le nombre de tirages V3b de chaque réplication (valeurs brutes du 18/10, mêmes graines) : 7,6 s, plus 1,25 ms par tirage au-delà de 999 à l'intérieur. **[H]**

| | J1 | J2 | Total |
|---|---|---|---|
| CPU estimé (moteur courant, sans concurrence) | 17 424 s | 17 305 s | 34 730 s, 9,6 h |
| Horloge à quatre processus | 1,2 h | 1,2 h | 2,4 h |
| Mesure de #297, quatre processus, contrôles compris | 23 038 s, 1,60 h | 23 611 s, 1,64 h | 46 649 s, 3,24 h |

### 3.2 Essai à faire par la session avant le segment 1 (environ 2 min, quatre processus)

```bash
cd "$WT" && export LC_ALL=C.UTF-8
for k in 1 2 3 4; do Rscript tests/calibration_mc_t8.R --prevol-unite --b 1:5 > "$BASE/unite-$k.txt" & done; wait
cat "$BASE"/unite-*.txt | awk -F'\t' '$1=="UNITE"{n++;s+=$4}END{m=s/n; printf "n=%d m=%.2f s ; segment=%.2f h\n", n, m, 1.1*(0.1135*m+0.02)}'
```

- `n` doit valoir 40. `m` se compare à 10,66 s (mêmes dix réplications, un seul processus).
- Règle : durée d'un segment = 1,1 × (17 424 × m / 10,66 / 14 400 + 0,02) h, le facteur 1,1 couvrant la queue d'ordonnancement.
- **Seuil : segment ≤ 1,85 h, soit m ≤ 14,6 s : lancer.** Au-delà, l'accord ne suffit plus avec une marge raisonnable : retour au mainteneur avant tout lancement.
- En cours de route : si moins de 20 sorties sont terminées à la fin du segment 1, prévoir le segment 2 = (tranches restantes) × (durée moyenne par tranche) / 4. S'il dépasse 1,85 h, retour au mainteneur avant le segment 2. Aucun troisième segment sans accord.

## 4. Contrôles, comparaison, conditions d'échec

### 4.1 Intégrité

Portée par le script : (a) J1 observé contre `premium.rds`, (b), (c), (d), (e1), (e2), (f), (k), (K-F3), (t297) dans chaque tranche ; (e3), (e4), couverture de 1..2 000, invariants, contexte et md5 du JOURNAL à la combinaison. À vérifier en plus : 40 sorties `INTEGRITE OK`, code 0 du lanceur, de `controler_md5.sh` et de `--combiner`, « Versionnable : oui », 4 000 lignes brutes, régimes 995 / 930 / 75 (J1 : bord 1, bord 0, intérieur) et 722 / 814 / 464 (J2).

### 4.2 Comparaison aux mesures antérieures

**L'erreur Monte-Carlo ne s'applique pas ici.** Les jeux et les graines sont ceux de #297 : à calcul inchangé, l'écart attendu est nul, pas petit. Tolérer « l'écart Monte-Carlo » masquerait un changement du moteur.

| Comparaison | Attendu | État |
|---|---|---|
| Contre `20261026-issue297-…-ln-brut.tsv` : 31 statistiques (p, erreur, B effectif), 47 p retenues, p de famille et globale | **Identité au bit près** ; seules colonnes nouvelles : les quatre de Bartels | **[V]** sur 10 réplications (1 920 cellules, dont 1 581 non NA) et trois régimes ; 4 000 à établir |
| Contre #221 (`20261008-issue166-brut-J*.tsv`), aux bords | Identité au bit près des `p_mc` | **[V]** entre #297 et #221 : 107 291 cellules, 0 écart |
| Contre #221, à l'intérieur | Différence voulue : V3h contre V1 (#240) | **[V]** : 2 209 cellules sur 2 325 (J1), 13 607 sur 14 384 (J2) |

```bash
Rscript comparer_brut_677.R docs/tableaux/20261026-issue297-calibration-famille-ln-brut.tsv 4000 "$BASE/brut-677.tsv"
```

Le comparateur, `/tmp/claude-0/s/677853716254/scratchpad/rapports/comparer_brut_677.R` (md5 `f19fb4a1235aba15013c319afe49bf36`), compare des chaînes `%.17g`, exige le nombre exact de réplications et une liste fermée de colonnes nouvelles.

**Si une cellule diffère** : bloquant tant que ce n'est pas expliqué. Trouver le commit de `7ff4725..SHA` en cause, dire quelles colonnes et quels régimes sont touchés, puis comparer les décisions par **McNemar exact apparié**, non par recouvrement d'intervalles : les deux mesures sont appariées. Porter à `actuary`.

### 4.3 Lecture du niveau

Là, l'erreur Monte-Carlo compte : elle est fonction de R, distincte de l'erreur d'approximation à T = 8.

- Règle inchangée de #166 : Clopper-Pearson à 95 %, quatre états, bande de Bradley (convention) ; ρ_F = 0,099 et 0,049 pour les familles. Demi-largeur d'environ 0,013 à 0,10 et 0,010 à 0,05.
- **Bartels** : compatible si le nombre de rejets sur 2 000 est entre 161 et 212 au seuil 0,10, entre 72 et 108 au seuil 0,05 [V, calcul exact].
- Multiplicité : 128 intervalles en T1, environ 6 exclusions attendues par hasard. Quatre seulement sont nouveaux ; les 124 autres redonneraient la lecture de #297, sans être une confirmation indépendante.
- T1 bis localise un écart et ne le juge pas : un taux conditionnel au régime n'a pas de référence exacte.

### 4.4 Conditions d'échec

| Cas | Suite |
|---|---|
| Tranche en `INTEGRITE ECHEC`, refus de `--combiner`, md5 discordant | Rien n'est versé. Diagnostic avant toute relance |
| Moteur ou empreinte différents de l'attendu avant lancement | Arrêt |
| Écart avec #297 non expliqué | Versement suspendu, `actuary` |
| Distorsion matérielle (intervalle disjoint de la bande) | Résultat versé ; décision du mainteneur |
| Deux segments épuisés sans 40 sorties | Sorties gardées, retour au mainteneur |

## 5. Empreintes et validité pour l'état étiqueté

### 5.1 À citer (JOURNAL, commit, PR)

| Objet | Valeur au 26/12/2026 [V] |
|---|---|
| Commit mesuré | `$SHA` ; `R/` et `tests/` identiques à `568f802` |
| `R/engine.R` | md5 `028bd6e01248871ea0463f594504b4e1` |
| Empreinte sans commentaires | `bf572412fb07c7f6bfca3f2102b44b83` |
| `tests/calibration_mc_t8.R` | md5 `e627eba5ae5a72ae0d24b61fe4aa1c2a` |
| `tests/outils_tests.R` | md5 `cd6f78dd811f125f1755acc55e1fd228` |
| `tests/taux_franchissement_reperes.R` | md5 `1cfea4c8f73673fbb4d2bcead6675168` |
| `tests/reference/premium.rds` | md5 `8c45a86057043ff233a9e7bd38d7dfd0` |
| Brut de #297 (référence) | md5 `17ee373ee1989d70e8afe5c1f8160928` |
| Plateforme | R 4.3.3, Ubuntu 24.04.5, BLAS et LAPACK 3.12.0 (la même que #297) |

### 5.2 Au gel

1. **Empreinte sans commentaires égale** à celle du SHA de la batterie : la mesure vaut, sans rejeu.
2. **Empreinte différente** (textes, champs, refus) : rejeu d'une tranche par script. Un seul script étant lancé, le rejeu porte sur ses deux plans, b = 1 à 25 :

```bash
# worktree detache au SHA de la batterie, meme plateforme ; environ 4 min par plan
for J in J1 J2; do LC_ALL=C.UTF-8 Rscript tests/calibration_mc_t8.R --jeu $J --R 2000 --tranche 1/80 --sortie-tranche "$BASE/rejeu-$J.txt"; done
Rscript comparer_brut_677.R docs/tableaux/<date>-issue297-calibration-famille-ln-brut.tsv 50 "$BASE/rejeu-J1.txt" "$BASE/rejeu-J2.txt"
```

- **Pourquoi cette tranche** : elle couvre les trois régimes sur les deux plans (J1 : 14 au bord 1, 10 au bord 0, 1 intérieur ; J2 : 9, 11 et 5) [V].
- **Garde contre la comparaison vide** : 50 réplications exigées, au moins 100 cellules non NA par réplication, colonnes disparues refusées.
- **Cas négatifs, exécutés à chaque appel** : une p décalée d'un ulp, une colonne retirée, une réplication manquante, une entrée vide. Tous quatre détectés sur l'essai ; un effectif attendu faux rend le code 1 [V].
- **Le nombre de colonnes « nouvelles » doit être nul** au rejeu : Bartels est alors des deux côtés. Le lire dans la sortie.
3. **Tout écart** : relance complète avant le gel, sur nouvel accord.

**Limite à écrire** : le rejeu établit l'identité sur 50 réplications, pas sur 4 000. Si le diff du moteur touche une statistique, le bootstrap, l'ajustement ou `engine_p_famille()`, relancer sans passer par le rejeu.

## 6. Modifications de script

**Aucune.** La chaîne complète (lanceur, reprise d'une sortie terminée, synchronisation à blanc, contrôle des md5, combinaison en campagne 297 avec JOURNAL, comparateur) a tourné à R = 1 par plan, code 0 partout [V]. Non rejoués : `--ecrire` et `--niveau L0`, qui exigent R = 2 000, et un arrêt réel par `timeout`.

- Le comparateur est un fichier hors dépôt. Le verser avec ce rapport dans `docs/revues/20261226-revue-version-4.0.0-2/`, pour que le rejeu au gel emploie la même pièce.
- Ne pas ajouter d'option de nom `issue677` : cela changerait le md5 du script juste avant la mesure, pour un gain de forme.

## 7. Suites documentaires (pour `docwriter`, au passage unique)

- `sec:calibration-mc` : ajouter le niveau de Bartels ; la phrase « n'y est pas mesurée » (l. 20747 et suivantes) reste vraie de #221, mais n'est plus la dernière mesure. L. 8218 : « sauf Bartels » à reprendre.
- `sec:lecture-conjointe` (l. 20265 et suivantes) : si l'identité tient sur 4 000, écrire que l'état mesuré par #297 et l'état livré donnent les mêmes p. Cela solde la réserve D-9 de l'inventaire et le **[NV]** de `actuary-1-specification.md` (B4, l. 216).
- Ne pas présenter la mesure comme une réplication indépendante : mêmes graines, mêmes jeux.

## 8. Retour

- **Statut** : `complet` pour la spécification ; la mesure reste à faire.
- **Décisions non résolues (mainteneur)** : les deux points du message de retour (lecture du périmètre ; option de la grille).
- **Critères déclenchés** : aucun changement de résultat ; aucune escalade demandée.
- **Constats hors périmètre** : (1) `derniere()` prend le fichier `issue166` le plus récent comme source de #221 (`grille_regime_t8.R` l. 510-515, `p_conditionnelle_regime_t8.R` l. 2031, `conservatisme_interieur_t8.R` l. 1013) ; critère E6 au plus, sans effet tant que la campagne 166 n'écrit pas dans `docs/tableaux/`. (2) `lanceur.log` ignoré par git ; aucun critère.
- **Prochaine action** : essai du § 3.2, puis segment 1 si m ≤ 14,6 s.
