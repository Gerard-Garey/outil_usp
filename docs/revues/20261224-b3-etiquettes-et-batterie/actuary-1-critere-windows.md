> *Rédigé par l'agent actuary (IA), #656. Rapport intégral, versé par la session principale le 24/12/2026.*

# Avis `actuary` sur #656 : point 5 du critère de l'ADR 0006, codage sans jugement humain

**Verdict : codable, critère inchangé.** J'ai exécuté un prototype des règles ci-dessous. Il accepte les relevés de JS2, 3.1.1 et JS3 (aucun motif de refus). Celui de JS1 n'est refusé que parce qu'il lui manque `reserve2_trapeze`, cas postérieur. Trois lectures strictes (L1 à L3) sont à consigner dans l'ADR.

## 1. Feuilles admissibles au-delà de 1e-6

**R1.** Seul chemin admissible : `^bootstrap\$stats_boot\[[0-9]+\]$`. Tout autre chemin au-delà du seuil arrête la batterie, sans liste noire à tenir. Cela couvre :
- `sigma_boot`, `sigma_boot_restreint`, `delta_boot`, `gamma_boot`, `z_boot`, `z_boot_regime` ;
- `bootstrap$stats_obs$…`, `lr_delta$borne[01]$lr_boot[…]`, `ic_bootstrap*` ;
- toutes les copies de `plots_data`. Il n'y existe aucune copie de `stats_boot` : les copies sont `sigma_boot`, `delta_boot`, `sigma_usp_boot`, `regime_boot`.

**L1 (ambiguïté).** L'ADR dit « `stats_boot` ou tirages bootstrap », mais exige une « statistique observée correspondante ».
- `sigma_boot`, `delta_boot`, `gamma_boot` et `z_boot` n'en ont pas : la condition n'est pas vérifiable, donc arrêt.
- `lr_boot` est le seul autre tirage qui en ait une (`lr_delta$borneX$lr`, queue haute). Le texte peut donc l'admettre. La lecture stricte l'arrête, et aucun relevé accepté n'en a eu besoin. La note du 25/11 (« sans extension d'avance du point 5 ») va dans ce sens.

**R2 (L2).** Une colonne à statistique discrète arrête toujours. Elle se reconnaît à `extremes` non `NULL` dans `USP_CATALOGUE_MC` ou `MW_CATALOGUE_MC`.
- Lognormale : 8 colonnes (CoxStuart, Runs, Runsr, MK, SpearTps, SpearVol, Smirnov, Bartels).
- Merz-Wüthrich : 6 colonnes (Runs, Calendrier, CorrDev, HomogF, ExpVar, KruskalAcc).
- Motif : un écart de plus de 1e-6 y est un changement de rang ou de signe, non une dérive. C'est la logique déjà appliquée aux entiers au point 1.
- Lire ces listes au catalogue par `charger_moteur()`, sans les recopier.

## 2. Prédicat « ne franchit pas »

Le décompte du moteur est **exact, sans tolérance** : `sum(s >= obs)` et `sum(s <= obs)` dans `engine_p_mc()`. `TOL_DISPERSION_MC` ne sert qu'à la dégénérescence et à `p_min_mc`.

Notations : r, o = réplication et statistique observée de la référence (`.rds`, pleine précision) ; r', o' = celles du poste.

**R3.** La feuille est acceptée si et seulement si toutes ces conditions tiennent :
- o est fini et r ≠ o ;
- signe(r' − o') = signe(r − o) ;
- |r' − o'| > 1e-9 × (|r'| + |o'|).

**R4.** Le même prédicat vaut pour les queues « haut », « bas » et « deux ». Si le signe strict est conservé, les deux décomptes le sont aussi. Il est donc inutile de lire le sens du rejet.

**R5.** Égalité dans la référence (r = o) ou au poste à la marge près : arrêt. C'est plus strict que nécessaire dans un cas (queue haute, passage de l'égalité à « au-dessus »), et c'est assumé.

**R6.** o' est la valeur « obtenu » de `bootstrap$stats_obs$<nom>` si cette feuille figure dans la liste au seuil 0 ; sinon o' = o, au bit.

Le prédicat ne couvre pas les p de famille minP, qui dépendent aussi de l'ordre des réplications entre elles. Elles sont couvertes par le point 3, car elles sont stockées dans `tests[[i]]$p_mc`.

## 3. Indice, sources, précision

**R7.** `arrayInd(k, dim(M))` avec `M = ref$bootstrap$stats_boot` ; nom de la statistique = `colnames(M)[col]`. Ne jamais coder 999 en dur.
- En V3b (`premium_interieur`), la ligne est celle de `stats_boot` et de `z_boot_regime`, **pas** celle de `z_boot` ni le numéro de tirage b. L'écrire dans la sortie du script.

**R8.** r et o viennent du `.rds` ; r' et o' du relevé imprimé, sans recalcul.
- Dix chiffres suffisent : l'erreur d'arrondi relative est au plus de 5e-10 (maximum mesuré 4,8e-10), et la marge de R3 la double.
- La plus petite distance normalisée |r − o| / (|r| + |o|), sur les colonnes continues des sept cas, est de 1,6e-6 (`SF`, `premium_interieur`). La marge ne crée donc aucun faux refus sur les références actuelles.

**R9 (garde).** Pour **toute** ligne du relevé, le chemin existe dans `aplatir(ref)` et la référence imprimée est égale à `trimws(formatC(v, digits = 10, format = "g"))`. Sinon arrêt : le relevé et le `.rds` ne sont pas du même état.
- **`trimws()` est indispensable** : sans lui, `formatC` laisse une espace en tête et 264 lignes échouent à tort. Avec lui, 9 734 sur 9 734 concordent.
- Conséquence : après une régénération, un ancien relevé se juge avec les références de son SHA. Le test sur JS3 devra donc accepter un dossier de références en argument, ou un extrait figé.

**R10 (seuil).** L'écart n'est imprimé qu'à trois décimales.
- Traiter comme au-delà tout écart imprimé ≥ 1.000e-06.
- Exiger que leur nombre soit égal au « N au-delà du seuil » de la ligne `Synthese` ; sinon arrêt.
- Exiger aussi que le nombre de lignes lues soit égal à « part numérique N ».
- Exiger exactement les cas de `names(CAS)`, une fois chacun.

## 4. Point 3 : reconnaître une p Monte-Carlo

**R11.** Sont Monte-Carlo ; leur simple présence dans la liste au seuil 0 arrête, même à 1e-16 :
- `tests[[i]]$p_mc` et `tests[[i]]$p_min_mc` ;
- `bootstrap$p_mc["…"]` et `bootstrap$p_min_mc["…"]` ;
- `lr_delta$borne[01]$p_mc`. Ce chemin n'est pas énuméré par l'ADR, mais relève de « toute p Monte-Carlo ».

**R12.** `tests[[i]]$p_retenue` est Monte-Carlo si et seulement si `startsWith(ref$tests[[i]]$nature_p, "Monte-Carlo")`, lu dans le `.rds`.
- Le chemin seul ne suffit pas.
- Ne pas employer `p_retenue == p_mc` : les deux valent `NA` sur les diagnostics.
- Vérifié sur les sept références : toute ligne ainsi classée a `p_retenue` identique à `p_mc`.
- Un `nature_p` `NA` avec `p_retenue` listée : arrêt.

**R13.** Sont non simulées, donc tolérées sous le seuil : `p_exacte`, `p_asymptotique`, `p_min`, et `p_retenue` d'une autre nature.
- JS3 en contient trois : `tests[[1]]$p_asymptotique`, `tests[[2]]$p_asymptotique` et `tests[[2]]$p_retenue` (TOST, loi de Student).

**R14.** `metadata$permutation_pente$p_bilateral` n'est Monte-Carlo que si `methode` n'est pas `"enumeration"`. Elle vaut `"enumeration"` dans `premium_interieur`, seul cas où je l'ai lue. Coder la condition.

**R15.** `B_effectif` et `p_mc_regime` au-delà du seuil arrêtent déjà par R1.

## 5. Relevés altérés à tester

« Fait » = refus obtenu avec mon prototype, pour le motif attendu. Les autres cas n'ont pas été exécutés.

| # | Point | Altération | Attendu | Prototype |
|---|---|---|---|---|
| A0 | tous | JS3 intact | 0 | fait |
| A1 | 1 | une feuille non numérique ; un nœud de structure | 1 | non |
| A2 | 2 | `parametre_final$sigma_usp` à 1,5e-6 | 1 | non |
| A3 | 3 | `tests[[1]]$p_retenue` (Monte-Carlo) listée à 1e-16 | 1 | fait |
| A3 bis | 3 | `bootstrap$p_mc["BP"]` décalée de 1/1000 | 1 | non |
| A4 | 4 | message « deux appels a graine identique different » | 1 | non |
| A4 bis | 4 | sortie de `test_reproductibilite.R` vide ou tronquée (moins de sept lignes `sigma_USP`, ou ni `OK` ni `ECHEC` final) | 1 | non |
| A5a | 5 | `[13470]` : poste à 0,076 (observé 0,07499552) | 1 | fait |
| A5b | 5 | `[13470]` : poste égal à l'observé à 10 chiffres | 1 | fait |
| A5c | 5 | `bootstrap$sigma_boot[5]` à 1,5e-6 | 1 | fait |
| A5d | 5 | `lr_delta$borne0$lr_boot[1]` à 1,5e-6 | 1 | fait |
| A5e | 5 | colonne discrète : `stats_boot[20463]` (`Runs`, ligne 483) | 1 | fait |
| A5f | 5 | `stats_obs$BP` listée à 0,0158, sous la réplication | 1 | fait |
| G1 | garde | fichier vide ; un cas absent | 1 | cas absent seul (JS1) |
| G2 | garde | une ligne supprimée (décompte ≠ `Synthese`) | 1 | non |
| G3 | garde | valeur de référence imprimée modifiée | 1 | non |

Pour les altérations par remplacement (A5c, A5d, A5e), substituer une ligne de même rang et adapter la synthèse. Le test doit vérifier le **motif** du refus et pas seulement le code 1, sinon une garde masque la règle visée.

## Retour

- **Statut** : `partiel`. Les points 3 et 5 sont établis par exécution ; les cas « non » du tableau restent à exécuter par `coder`.
- **Résultat** : règles R1 à R15, codables telles quelles.
- **Vérifié** :
  - Feuille 13470 → ligne 483, `BP` : 0,0158362387 → 0,01583626742, observé 0,0749955153. La dérive vaut 4,9e-7 fois la distance à l'observé. Acceptée.
  - Feuille 14469 → ligne 483, `BP79` : 0,002375132188 → 0,002375136413, observé 0,0550691823. Rapport 8,0e-8. Acceptée.
  - Ces deux feuilles sont les seules au-delà du seuil dans les quatre relevés.
- **Hypothèse** : une feuille absente de la liste au seuil 0 est identique au bit (contrat de `comparer_objets()`, lu et non retesté).
- **Informations manquantes** : aucune.
- **Critères déclenchés** : deux lectures d'un texte (L1, L2, L3). C'est une ambiguïté de rédaction de l'ADR, pas un problème de documentation disponible.
- **Décisions non résolues** (mainteneur) :
  1. L1 et L2 : confirmer les lectures strictes, à consigner dans l'annotation de l'ADR 0006 que #656 prévoit déjà.
  2. **L3 : l'ADR ne borne pas l'ampleur de la dérive.** Une réplication continue passant de 0,01 à 0,05 sous un observé de 0,07 serait acceptée. Fixer une borne serait un changement du critère ; je ne la code donc pas. Je recommande que le script imprime l'écart et le rapport dérive / distance à l'observé.
- **Constats hors périmètre** (critère ADR 0018 : aucun) : pendant ma mission, `git status` a montré `.claude/rules/moteur.md` modifié et deux fichiers non suivis, `tests/unitaires/test_copies_fk.R` et `.github/scripts/poser_etiquettes.sh`. Je n'ai rien écrit dans le dépôt ; ils viennent sans doute d'un autre agent, à vérifier avant tout commit.
- **Prochaine action recommandée** : soumettre L1 à L3 au mainteneur, puis `coder` implémente R1 à R15. Prototype jetable, à ne pas reprendre tel quel : `/tmp/claude-0/s/967815350270/scratchpad/b.R`.
